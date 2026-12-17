#!/usr/bin/env python3
"""SIM.2 analysis/campaign driver. All time integration stays in Rust/ngspice.

No command defaults to running a solver. NumPy/Matplotlib only; no SciPy needed.
Outputs are new directories; old trajectories are read-only. Acceptance criteria
are fixed in criterios-sim2.json, not inferred from the batch under assessment.
"""
import argparse
import copy
import csv
from datetime import datetime, timezone
from functools import lru_cache
import gzip
import hashlib
import json
import math
import os
from pathlib import Path
import platform
import runpy
import shutil
import subprocess

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
import numpy as np

HERE = Path(__file__).resolve().parent
CRATE = HERE.parent
REPO = CRATE.parent
POLICY = HERE / "criterios-sim2.json"
SIGNALS = ["vcp_v", "vsec_v", "iprf_a", "isrf_a"]
SOURCES = ["src/lib.rs", "src/main.rs", "src/models.rs", "src/config.rs",
           "src/circuit.rs", "src/solver.rs", "src/diagnostics.rs", "src/spice.rs",
           "src/tank.rs", "src/tank_spice.rs", "src/bin/sim21.rs", "Cargo.toml", "Cargo.lock"]


def digest(path):
    h = hashlib.sha256()
    with Path(path).open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def implementation_hash():
    h = hashlib.sha256()
    for name in SOURCES:
        data = (CRATE / name).read_bytes()
        h.update(len(data).to_bytes(8, "little"))
        h.update(data)
    return h.hexdigest()


def save(path, value):
    with Path(path).open("x") as f:
        json.dump(value, f, indent=2, ensure_ascii=False, allow_nan=False)
        f.write("\n")


def load(path):
    return json.loads(Path(path).read_text())


def policy():
    p = load(POLICY)
    if p["schema_version"] != 1 or p["resolutions"] != [1, 2, 4]:
        raise ValueError("unsupported acceptance policy")
    return p


def text_file(path):
    path = Path(path)
    if path.is_file():
        return path.open("rt")
    return gzip.open(str(path) + ".gz", "rt")


def verify_file(path, expected):
    h = hashlib.sha256()
    path = Path(path)
    opener = path.open if path.is_file() else lambda mode: gzip.open(str(path) + ".gz", mode)
    with opener("rb") as f:
        for b in iter(lambda: f.read(1024 * 1024), b""):
            h.update(b)
    if h.hexdigest() != expected:
        raise ValueError(f"trajectory hash differs: {path}")


def result(run, identifier, expected=None):
    run = Path(run).resolve()
    global_report = load(run / "summary.json")
    if (run / "failure.json").exists():
        raise ValueError(f"incomplete run: {run}")
    directory = run / identifier
    report = load(directory / "summary.json")
    if report["case"]["id"] != identifier or report["ngspice"] is None:
        raise ValueError("missing case or independent circuit output")
    if expected is not None and report["case"] != expected:
        raise ValueError("reuse refused: effective case differs")
    if global_report["implementation_sha256"] != implementation_hash():
        raise ValueError("reuse refused: Rust implementation differs")
    verify_file(directory / "native.csv", report["native_trace_sha256"])
    verify_file(directory / "reference.dat", report["ngspice"]["raw_trace_sha256"])
    if digest(directory / "circuit.cir") != report["ngspice"]["netlist_sha256"]:
        raise ValueError("netlist differs")
    return directory, report


def refined(case, multiplier):
    c = copy.deepcopy(case)
    c["steps_per_fast_period"] *= multiplier
    c["output_stride"] *= multiplier
    return c


@lru_cache(maxsize=1)
def model_tools():
    mod32 = runpy.run_path(str(REPO / "docs/calculos/consistencia-mod32.py"))
    reference, _ = mod32["load_reference"]()
    exponential = runpy.run_path(str(REPO / "docs/calculos/recarga-mots-rc-xm.py"))["matrix_exp"]
    return mod32, reference["modelo_rlc"], exponential


class Reference:
    """Independent MOD.1 charge-current matrix; no Rust MNA or time integrator."""
    def __init__(self, case):
        self.case = case
        self.p = {name: case[key] for name, key in
                  [("Lp", "lp_h"), ("Ls", "ls_h"), ("Cp", "cp_f"), ("Cs", "cs_f"),
                   ("Rp", "rp_ohm"), ("Rs", "rs_ohm"), ("k", "k"), ("eta", "eta")]}
        mod, model, self.expm = model_tools()
        _, _, _, self.b, self.g = mod["scaled"](model, self.p)
        self.scale = np.sqrt([case[k] for k in ("cp_f", "cs_f", "lp_h", "ls_h")])
        self.initial = np.array(case["initial"])
        self.z0 = self.initial * self.scale
        self.e0 = float(self.z0 @ self.g @ self.z0 / 2)
        self.values, self.vectors = np.linalg.eig(self.b)
        self.condition = float(np.linalg.cond(self.vectors))
        if self.condition > policy()["reference_eigenvector_condition_limit"]:
            raise ValueError("modal reference ill-conditioned; no automatic physical regularization")
        self.coefficients = np.linalg.solve(self.vectors, self.z0)
        self.lossless = case["rp_ohm"] == case["rs_ohm"] == 0
        self.positive = sorted(np.flatnonzero(self.values.imag > 1e-6), key=lambda i: self.values[i].imag)
        self.modes = [{"fd_hz": float(self.values[i].imag / (2 * np.pi)),
                       "alpha_per_s": 0.0 if self.lossless else float(-self.values[i].real),
                       "amplitude_tau_s": None if self.lossless else float(-1 / self.values[i].real)}
                      for i in self.positive]
        # Independent scaling/squaring Taylor exponential already verified in the repository.
        for t in [0.0, case["duration_s"] / 3, case["duration_s"]]:
            if np.linalg.norm(self.at(np.array([t]))[0] * self.scale - self.expm(self.b * t) @ self.z0) / math.sqrt(2*self.e0) > 1e-9:
                raise ArithmeticError("eigenreference disagrees with independent matrix exponential")
        if self.lossless:
            t = np.linspace(0, case["duration_s"], 29)
            x0 = self.initial * np.array([case["cp_f"], case["cs_f"], 1, 1])
            lc = mod["lossless_exact"](t, self.p, x0)
            lc[:, :2] /= [case["cp_f"], case["cs_f"]]
            if self.error(self.at(t), lc) > 1e-9:
                raise ArithmeticError("modal reference disagrees with independent symmetric LC solution")

    def at(self, times):
        modes = np.exp(np.outer(times, self.values)) * self.coefficients
        z = modes @ self.vectors.T
        if np.max(np.abs(z.imag)) / math.sqrt(2*self.e0) > 1e-9:
            raise ArithmeticError("non-real reconstructed state")
        return z.real / self.scale

    def envelope(self, times, signal=1):
        ids = self.positive
        coefficients = self.vectors[signal, ids] * self.coefficients[ids] / self.scale[signal]
        return 2 * abs(np.exp(np.outer(times, self.values[ids])) @ coefficients)

    def error(self, actual, expected):
        return float(np.max(np.linalg.norm((actual-expected)*self.scale, axis=1)) / math.sqrt(2*self.e0))


def read_traces(directory, c):
    with text_file(directory / "native.csv") as f:
        header = f.readline().strip().split(",")
        if header[:5] != ["time_s", *SIGNALS]:
            raise ValueError("unexpected native signals")
        native = np.loadtxt(f, delimiter=",", ndmin=2)
    with text_file(directory / "reference.dat") as f:
        if f.readline().split() != ["time", *SIGNALS]:
            raise ValueError("unexpected ngspice signals")
        spice = np.loadtxt(f, ndmin=2)
    if spice[0, 0] > 0:
        spice = np.vstack(([0.0, *c["initial"]], spice))
    for data in (native, spice):
        if not np.all(np.isfinite(data)) or np.any(np.diff(data[:, 0]) <= 0):
            raise ValueError("nonfinite or unordered trajectory")
        if data[0, 0] != 0 or abs(data[-1, 0]-c["duration_s"]) > c["duration_s"]*1e-12:
            raise ValueError("incomplete trajectory; extrapolation forbidden")
        data[-1, 0] = c["duration_s"]
    return native, spice


def identify(times, states, c, reference):
    """Multi-output discrete-time matrix pencil, then log(eigenvalues)/dt.

    Frequencies/decays are inferred from the trajectory, not fixed to analytic poles.
    No mode is claimed observable in an unexcited secondary at k=0.
    """
    dt = float(np.median(np.diff(times)))
    valid = (times[1:] <= min(c["duration_s"], 150e-6)) & (abs(np.diff(times)-dt) < dt*1e-6)
    columns = [0, 2] if c["k"] == 0 and c["initial"][1] == c["initial"][3] == 0 else [0, 1, 2, 3]
    z = states * reference.scale
    a, b = z[:-1][valid][:, columns], z[1:][valid][:, columns]
    transition, _, rank, singular = np.linalg.lstsq(a, b, rcond=1e-10)
    if rank != len(columns):
        raise ArithmeticError("observed modal subspace is rank deficient")
    poles = np.log(np.linalg.eigvals(transition).astype(complex)) / dt
    positive = sorted((s for s in poles if s.imag > 1e-6), key=lambda s: s.imag)
    if len(columns) == 2:
        p = reference.p
        alpha = p["Rp"] / (2*p["Lp"])
        targets = [{"fd_hz": math.sqrt(1/(p["Lp"]*p["Cp"])-alpha**2)/(2*np.pi), "alpha_per_s": alpha}]
    else:
        targets = reference.modes
    if len(positive) != len(targets):
        raise ArithmeticError("observed modal count differs")
    modes = []
    for pole, target in zip(positive, targets):
        frequency = float(pole.imag/(2*np.pi))
        alpha = float(-pole.real)
        modes.append({"fd_hz": frequency, "alpha_per_s": alpha,
                      "frequency_relative_error": abs(frequency/target["fd_hz"]-1),
                      "alpha_relative_error": None if target["alpha_per_s"] == 0 else abs(alpha/target["alpha_per_s"]-1)})
    return {"method": "multi_output_discrete_matrix_pencil_no_fixed_reference_poles",
            "observable_state_rank": int(rank), "design_condition": float(singular[0]/singular[-1]),
            "secondary_modes_observed": len(columns) == 4, "modes": modes}


def energy_metrics(times, x, reference, internal_dissipated=None):
    c = reference.case
    z = x * reference.scale
    primary = np.sum(z[:, [0, 2]]**2, axis=1)/2
    secondary = np.sum(z[:, [1, 3]]**2, axis=1)/2
    mutual = c["eta"]*c["k"]*z[:, 2]*z[:, 3]
    total = primary+secondary+mutual
    power = c["rp_ohm"]*x[:, 2]**2+c["rs_ohm"]*x[:, 3]**2
    def cumulative(y):
        return np.r_[0.0, np.cumsum(np.diff(times)*(y[1:]+y[:-1])/2)]
    dissipated = cumulative(power) if internal_dissipated is None else internal_dissipated
    derivative = (z @ reference.b.T)/reference.scale
    flux = -c["eta"]*c["k"]*math.sqrt(c["lp_h"]*c["ls_h"])*x[:, 3]*derivative[:, 2]
    forward = cumulative(np.maximum(flux, 0))
    backward = cumulative(np.maximum(-flux, 0))
    secondary_losses = cumulative(c["rs_ohm"]*x[:, 3]**2)
    flux_error = float(np.max(abs(secondary-secondary[0]+secondary_losses-forward+backward))/reference.e0)
    peak = int(np.argmax(secondary))
    return {"maximum_secondary_own_energy_over_e0": float(secondary[peak]/reference.e0),
            "time_of_maximum_secondary_own_energy_s": float(times[peak]),
            "final_secondary_own_energy_over_e0": float(secondary[-1]/reference.e0),
            "final_stored_energy_over_e0": float(total[-1]/reference.e0),
            "final_dissipated_energy_over_e0": float(dissipated[-1]/reference.e0),
            "forward_exchange_over_e0": float(forward[-1]/reference.e0),
            "reverse_exchange_over_e0": float(backward[-1]/reference.e0),
            "secondary_subsystem_flux_balance_error": flux_error,
            "energy_balance_error_on_analysis_grid": float(np.max(abs(total+dissipated-reference.e0))/reference.e0),
            "maximum_absolute_mutual_energy_over_e0": float(np.max(abs(mutual))/reference.e0)}, np.column_stack((primary, secondary, mutual, total, dissipated))/reference.e0


def assess(metrics, p):
    checks = {"native_state": metrics["native_state_error"] <= p["maximum_scaled_state_error"],
              "ngspice_state": metrics["ngspice_state_error"] <= p["maximum_scaled_state_error"],
              "native_energy": metrics["native_internal_energy_error"] <= p["maximum_energy_balance_error"],
              "ngspice_energy": metrics["ngspice_energy_error"] <= p["maximum_energy_balance_error"],
              "cross_signals": metrics["maximum_cross_signal_error_over_peak"] <= p["maximum_cross_signal_error_over_peak"]}
    modes = [m for engine in ["native", "ngspice"] for m in metrics["identification"][engine]["modes"]]
    checks["identified_frequencies"] = all(m["frequency_relative_error"] <= p["maximum_identified_frequency_relative_error"] for m in modes)
    checks["identified_decay"] = all(abs(m["alpha_per_s"]) <= p["maximum_lossless_spurious_alpha_per_s"] if m["alpha_relative_error"] is None else m["alpha_relative_error"] <= p["maximum_identified_alpha_relative_error"] for m in modes)
    return checks


def analyse(run, identifier, out=None, expected=None):
    directory, report = result(run, identifier, expected)
    c = report["case"]
    reference = Reference(c)
    native, spice = read_traces(directory, c)
    t, x = native[:, 0], native[:, 1:5]
    exact = reference.at(t)
    interpolated = np.column_stack([np.interp(t, spice[:, 0], spice[:, i]) for i in range(1, 5)])
    spice_error = 0.0
    for start in range(0, len(spice), 65536):
        chunk = spice[start:start+65536]
        spice_error = max(spice_error, reference.error(chunk[:, 1:5], reference.at(chunk[:, 0])))
    energy, parts = energy_metrics(t, x, reference, native[:, 9])
    separation = reference.modes[-1]["fd_hz"]-reference.modes[0]["fd_hz"]
    metrics = {"id": identifier, "case": c, "run_directory": str(Path(run).resolve()),
               "source_summary_sha256": digest(directory / "summary.json"),
               "native_state_error": reference.error(x, exact), "ngspice_state_error": spice_error,
               "native_internal_energy_error": report["native"]["maximum_energy_balance_error_all_internal_steps"],
               "ngspice_energy_error": report["ngspice"]["maximum_energy_balance_error_at_spice_times"],
               "maximum_cross_signal_error_over_peak": max((s["max_abs_difference"]/s["reference_peak"] if s["reference_peak"] else s["max_abs_difference"]) for s in report["ngspice"]["signals"]),
               "predicted_modes": reference.modes,
               "predicted_beat_period_s": None if abs(separation)<1e-6 else 1/separation,
               "identification": {"native": identify(t, x, c, reference), "ngspice": identify(t, interpolated, c, reference)},
               "energy": energy}
    metrics["acceptance"] = assess(metrics, policy())
    metrics["passed"] = all(metrics["acceptance"].values())
    if out is not None:
        out = Path(out)
        out.mkdir()
        save(out / "metrics.json", metrics)
        plot_case(out, c, t, x, interpolated, exact, parts, reference)
    return metrics


def plot_case(out, c, t, native, spice, exact, parts, reference):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, axes = plt.subplots(4, 2, figsize=(14, 12), constrained_layout=True)
    stop = min(100e-6, t[-1])
    near = t <= stop
    for j, ax in enumerate(axes.flat[:4]):
        ax.plot(t[near]*1e6, native[near, j], label="Rust", lw=1.15)
        ax.plot(t[near]*1e6, spice[near, j], label="ngspice", lw=0.9, ls="--")
        ax.plot(t[near]*1e6, exact[near, j], label="Analítica", lw=0.8, ls=":")
        ax.set(title=SIGNALS[j], xlabel="Tempo (µs)", ylabel="V" if j<2 else "A")
    for j, name in enumerate(["Primária própria", "Secundária própria", "Mútua assinada", "Total", "Dissipada"]):
        axes[2, 0].plot(t*1e6, parts[:, j], label=name, lw=0.9)
    axes[2, 0].set(title="Balanço — parcelas não são eficiências", xlabel="Tempo (µs)", ylabel="Energia / E₀")
    axes[2, 0].legend(fontsize=7)
    envelope = reference.envelope(t)
    axes[2, 1].plot(t*1e6, native[:, 1], lw=0.4, color="0.7", label="Vs Rust")
    axes[2, 1].plot(t*1e6, envelope, lw=1, label="Envoltória modal analítica")
    axes[2, 1].plot(t*1e6, -envelope, lw=1)
    axes[2, 1].set(title="Batimentos e decaimento modal", xlabel="Tempo (µs)", ylabel="Vs / V₀ (V₀=1 V matemático)")
    axes[2, 1].legend(fontsize=7)
    errors = np.linalg.norm((native-exact)*reference.scale, axis=1)/math.sqrt(2*reference.e0)
    other = np.linalg.norm((spice-exact)*reference.scale, axis=1)/math.sqrt(2*reference.e0)
    axes[3, 0].plot(t*1e6, errors, label="Rust / analítica")
    axes[3, 0].plot(t*1e6, other, label="ngspice / analítica")
    axes[3, 0].set(title="Erro de estado — sem alinhamento de fase", xlabel="Tempo (µs)", ylabel="Norma escalonada / √(2E₀)")
    axes[3, 0].legend(fontsize=7)
    late = t >= t[-1]-min(20e-6, t[-1])
    axes[3, 1].plot(t[late]*1e6, native[late, 0], label="Rust")
    axes[3, 1].plot(t[late]*1e6, spice[late, 0], label="ngspice", ls="--")
    axes[3, 1].plot(t[late]*1e6, exact[late, 0], label="Analítica", ls=":")
    axes[3, 1].set(title="Fim da janela — conferir fase", xlabel="Tempo (µs)", ylabel="Vp (V)")
    axes[0, 0].legend(fontsize=7)
    for ax in axes.flat:
        ax.grid(alpha=0.2)
    fig.suptitle(c["id"]+" · tanque livre condicional · não é ensaio físico", fontsize=13)
    fig.savefig(out / "transitorio.png", dpi=130)
    fig.savefig(out / "transitorio.svg")
    plt.close(fig)


def compact(run, identifier):
    """Archive ONLY freshly generated files. Hash original/decompressed bytes before unlink."""
    directory, _ = result(run, identifier)
    records = []
    for name in ["native.csv", "ngspice.csv", "reference.dat"]:
        original = directory / name
        before = digest(original)
        dest = Path(str(original)+".gz")
        with original.open("rb") as source, dest.open("xb") as raw:
            with gzip.GzipFile(filename="", mode="wb", fileobj=raw, compresslevel=1, mtime=0) as archive:
                shutil.copyfileobj(source, archive, 1024*1024)
        verify_file(dest.with_suffix(""), before)  # check original first; archive independently below
        h = hashlib.sha256()
        with gzip.open(dest, "rb") as archive:
            for block in iter(lambda: archive.read(1024*1024), b""):
                h.update(block)
        if h.hexdigest() != before:
            raise ValueError("compressed archive differs; original retained")
        records.append({"file": name, "original_sha256": before, "gzip_sha256": digest(dest), "original_bytes": original.stat().st_size, "gzip_bytes": dest.stat().st_size})
        original.unlink()
    save(directory / "archives.json", records)


def provenance():
    return {"created_at_utc": datetime.now(timezone.utc).isoformat(), "python": platform.python_version(),
            "numpy": np.__version__, "analysis_sha256": digest(__file__), "criteria_sha256": digest(POLICY),
            "rust_implementation_sha256": implementation_hash(), "integration": "Rust Stepper and Rust ngspice batch adapter; Python does not integrate"}


def execute_case(manifest, case, multiplier, root, reuse=None):
    effective = refined(case, multiplier)
    if reuse:
        try:
            _, old = result(reuse, case["id"], effective)
            return Path(reuse).resolve(), True
        except (FileNotFoundError, KeyError):
            pass
    if shutil.disk_usage(root).free < 3*1024**3:
        raise RuntimeError("less than 3 GiB free; no solver started")
    directory = root / f"{case['id']}-r{multiplier}"
    command = [str(CRATE / "target/release/sim21"), "run", str(manifest), str(directory),
               "--case", case["id"], "--ngspice", "--refinement", str(multiplier)]
    print("EXEC", case["id"], "refinement", multiplier, flush=True)
    subprocess.run(command, check=True, timeout=180, stdin=subprocess.DEVNULL)
    result(directory, case["id"], effective)
    return directory, False


def inspect(args):
    out = Path(args.out).resolve()
    out.mkdir()
    reports = load(Path(args.run) / "summary.json")["cases"]
    results = [analyse(args.run, r["case"]["id"], out / r["case"]["id"]) for r in reports]
    save(out / "summary.json", {"provenance": provenance(), "scope": "read-only inspection of existing coarse smoke; failures under new fine policy are expected, not revised historical results", "cases": results})


def pilot(args):
    out = Path(args.out).resolve()
    out.mkdir()
    p = policy()
    save(out / "criteria.json", p)
    campaign = load(args.manifest)
    cases = {c["id"]: c for c in campaign["cases"]}
    runs = out / "runs"
    runs.mkdir()
    rows, convergence = [], []
    for identifier in p["pilot_ids"]:
        series = []
        for multiplier in p["resolutions"]:
            run, reused = execute_case(Path(args.manifest).resolve(), cases[identifier], multiplier, runs, args.reuse if multiplier==1 else None)
            metrics = analyse(run, identifier, expected=refined(cases[identifier], multiplier))
            metrics.update({"refinement": multiplier, "reused": reused})
            series.append(metrics)
            rows.append(metrics)
            save(out / f"{identifier}-r{multiplier}.json", metrics)
            if not reused:
                compact(run, identifier)
        ratios = {}
        for engine in ["native", "ngspice"]:
            errors = [m[f"{engine}_state_error"] for m in series]
            ratios[engine] = [errors[j]/errors[j+1] for j in range(2)]
        checks = {engine: all(p[f"{engine}_refinement_ratio_bounds"][0] <= r <= p[f"{engine}_refinement_ratio_bounds"][1] for r in ratios[engine]) for engine in ratios}
        convergence.append({"id": identifier, "error_reduction_ratios": ratios, "checks": checks, "fine_passed": series[-1]["passed"]})
    passed = all(r["fine_passed"] and all(r["checks"].values()) for r in convergence)
    save(out / "summary.json", {"provenance": provenance(), "criteria": p, "passed": passed, "cases": rows, "convergence": convergence})
    if not passed:
        raise ArithmeticError("pilot criteria failed; inspect outputs, no automatic extension or tolerance relaxation")


def campaign(args):
    out = Path(args.out).resolve()
    out.mkdir()
    p = policy()
    pilot_result = load(Path(args.pilot) / "summary.json")
    if not pilot_result["passed"] or pilot_result["provenance"]["criteria_sha256"] != digest(POLICY):
        raise ValueError("campaign blocked: pilot not accepted under current criteria")
    save(out / "criteria.json", p)
    runs = out / "runs"
    runs.mkdir()
    cases = load(args.manifest)["cases"]
    if len(cases)!=48 or len({c["id"] for c in cases})!=48:
        raise ValueError("expected frozen 48-case campaign")
    fine = {r["id"]: r for r in pilot_result["cases"] if r["refinement"]==p["selected_resolution"]}
    rows = []
    for c in cases:
        reused = c["id"] in fine
        if reused:
            run = Path(fine[c["id"]]["run_directory"])
        else:
            run, _ = execute_case(Path(args.manifest).resolve(), c, p["selected_resolution"], runs)
        metrics = analyse(run, c["id"], expected=refined(c, p["selected_resolution"]))
        metrics["reused_pilot"] = reused
        save(out / (c["id"]+".json"), metrics)
        rows.append(metrics)
        if not reused:
            compact(run, c["id"])
        if not metrics["passed"]:
            save(out / "failure.json", {"case": c["id"], "acceptance": metrics["acceptance"]})
            raise ArithmeticError("campaign criterion failed; no automatic retries or changed criteria")
    save(out / "summary.json", {"provenance": provenance(), "criteria": p, "passed": all(r["passed"] for r in rows), "case_count": len(rows), "cases": rows, "pilot_summary_sha256": digest(Path(args.pilot) / "summary.json")})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    p = sub.add_parser("inspect")
    p.add_argument("--run", required=True)
    p.add_argument("--out", required=True)
    p.set_defaults(function=inspect)
    p = sub.add_parser("pilot")
    p.add_argument("--manifest", required=True)
    p.add_argument("--reuse")
    p.add_argument("--out", required=True)
    p.set_defaults(function=pilot)
    p = sub.add_parser("campaign")
    p.add_argument("--manifest", required=True)
    p.add_argument("--pilot", required=True)
    p.add_argument("--out", required=True)
    p.set_defaults(function=campaign)
    args = parser.parse_args()
    args.function(args)


if __name__ == "__main__":
    main()
