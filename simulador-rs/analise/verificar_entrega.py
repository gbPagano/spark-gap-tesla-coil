#!/usr/bin/env python3
"""Read-only final SIM.2 audit, including stored gzip bytes and reuse provenance."""
import argparse
import importlib.util
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("sim2", HERE / "sim2.py")
sim = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sim)


def check_delivery(args):
    out = Path(args.consolidated)
    final = sim.load(out / "resultados.json")
    pilot = sim.load(Path(args.pilot) / "summary.json")
    campaign = sim.load(Path(args.campaign) / "summary.json")
    manifest = sim.load(args.manifest)
    originals = {c["id"]: c for c in manifest["cases"]}
    expected_ids = set(originals)
    if len(expected_ids) != 48 or {r["id"] for r in final["cases"]} != expected_ids or len(final["cases"]) != 48:
        raise ValueError("missing or duplicated final cases")
    for report in [final, pilot, campaign]:
        if report["criteria"] != sim.policy() or report["provenance"]["criteria_sha256"] != sim.digest(sim.POLICY):
            raise ValueError("criteria drift")
        if report["provenance"]["rust_implementation_sha256"] != sim.implementation_hash():
            raise ValueError("implementation drift")
    if final["manifest_sha256"] != sim.digest(args.manifest):
        raise ValueError("input manifest drift")
    if final["source_campaign_summary_sha256"] != sim.digest(Path(args.campaign) / "summary.json") or final["source_pilot_summary_sha256"] != sim.digest(Path(args.pilot) / "summary.json"):
        raise ValueError("campaign/pilot summary drift")
    for r in final["cases"]:
        if not all(sim.assess(r, sim.policy()).values()):
            raise ValueError(f"numerical acceptance failed: {r['id']}")
        if r["case"] != sim.refined(originals[r["id"]], 4):
            raise ValueError("silent parameter or temporal-window change")
        if r["case"]["k"] == 0:
            if r["energy"]["maximum_secondary_own_energy_over_e0"] != 0:
                raise ValueError("uncoupled initially null secondary was excited")
            for engine in ["native", "ngspice"]:
                identification = r["identification"][engine]
                if identification["observable_state_rank"] != 2 or identification["secondary_modes_observed"] or identification["observed_beat_period_s"] is not None:
                    raise ValueError("unexcited secondary mode falsely claimed observed")
    for c in pilot["convergence"]:
        series = sorted((r for r in pilot["cases"] if r["id"] == c["id"]), key=lambda r: r["refinement"])
        if [r["refinement"] for r in series] != [1, 2, 4]:
            raise ValueError("pilot lacks three resolutions")
        for engine in ["native", "ngspice"]:
            lo, hi = sim.policy()[f"{engine}_refinement_ratio_bounds"]
            ratios = [series[i][f"{engine}_state_error"]/series[i+1][f"{engine}_state_error"] for i in range(2)]
            if not all(lo <= ratio <= hi for ratio in ratios):
                raise ValueError("convergence ratio failed")
    runs = {(r["run_directory"], r["id"]): r for r in [*pilot["cases"], *campaign["cases"]]}
    checked_files, archived_runs = 0, 0
    for (run, identifier), metrics in runs.items():
        directory = Path(run) / identifier
        global_report = sim.load(Path(run) / "summary.json")
        report = sim.load(directory / "summary.json")
        if global_report["implementation_sha256"] != sim.implementation_hash():
            raise ValueError("reused executable differs")
        if sim.digest(directory / "summary.json") != metrics["source_summary_sha256"] or report["case"] != metrics["case"]:
            raise ValueError("source result metadata drift")
        if sim.digest(directory / "circuit.cir") != report["ngspice"]["netlist_sha256"]:
            raise ValueError("netlist drift")
        hashes = {"native.csv": report["native_trace_sha256"], "reference.dat": report["ngspice"]["raw_trace_sha256"]}
        if (directory / "archives.json").is_file():
            archives = sim.load(directory / "archives.json")
            if {a["file"] for a in archives} != {"native.csv", "ngspice.csv", "reference.dat"}:
                raise ValueError("incomplete archive manifest")
            for a in archives:
                path = directory / (a["file"]+".gz")
                if sim.digest(path) != a["gzip_sha256"] or path.stat().st_size != a["gzip_bytes"]:
                    raise ValueError("gzip archive drift")
                if a["file"] in hashes and hashes[a["file"]] != a["original_sha256"]:
                    raise ValueError("archive original hash differs from source summary")
                checked_files += 1
            archived_runs += 1
        else:
            for name, expected in hashes.items():
                sim.verify_file(directory / name, expected)
                checked_files += 1
    for name in ["modos-identificados.csv", "energia.csv", "erros.csv", "convergencia.csv"]:
        import csv
        with (out / name).open() as f:
            rows = list(csv.DictReader(f))
        expected = {"modos-identificados.csv": 168, "energia.csv": 48, "erros.csv": 48, "convergencia.csv": 3*len(sim.policy()["pilot_ids"])}[name]
        if len(rows) != expected:
            raise ValueError(f"incomplete export: {name}")
    figures = list(out.rglob("*.png"))
    if len(figures) != 9 or len(list(out.rglob("*.svg"))) != 9:
        raise ValueError("missing final figures")
    audit = {"status": "passed_read_only_audit", "provenance": sim.provenance(), "auditor_sha256": sim.digest(__file__),
             "final_cases": 48, "pilot_trajectories": 3*len(sim.policy()["pilot_ids"]), "distinct_source_executions": len(runs),
             "verified_trace_files": checked_files, "archived_executions": archived_runs,
             "final_png_figures": len(figures), "final_svg_figures": 9,
             "figure_sha256": {str(p.relative_to(out)): sim.digest(p) for p in [*figures, *out.rglob("*.svg")]},
             "result_sha256": sim.digest(out / "resultados.json"), "report_sha256": sim.digest(out / "relatorio.md")}
    sim.save(args.output, audit)
    print(audit)


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--consolidated", required=True)
    p.add_argument("--pilot", required=True)
    p.add_argument("--campaign", required=True)
    p.add_argument("--manifest", required=True)
    p.add_argument("--output", required=True)
    check_delivery(p.parse_args())
