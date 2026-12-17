//! SIM.2: free coupled tank, without MOTs, switches, load or extra parasitics.
//! The native path reuses circuit::Builder and solver::Stepper (implicit trapezoid).
use crate::{
    Result, circuit::*, config::Numerics, diagnostics::Trace, nonnegative, positive,
    solver::Stepper,
};
use nalgebra::{DVector, Matrix4, Vector4};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::{collections::BTreeMap, fs, path::Path};

pub const SIGNALS: [&str; 4] = ["vcp_v", "vsec_v", "iprf_a", "isrf_a"];

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct TankCase {
    pub id: String,
    pub configuration_id: String,
    pub loss_assumption: String,
    pub lp_h: f64,
    pub ls_h: f64,
    pub cp_f: f64,
    pub cs_f: f64,
    pub rp_ohm: f64,
    pub rs_ohm: f64,
    pub k: f64,
    pub eta: i8,
    /// [Vp, Vs, ip, is]; currents follow MOD.1: dq/dt = i, not SPICE coil arrows.
    pub initial: [f64; 4],
    pub duration_s: f64,
    /// Native fixed step = fastest lossless period / this value.
    pub steps_per_fast_period: u32,
    /// Keep one sample per this many native steps, plus both boundaries.
    pub output_stride: u32,
}

impl TankCase {
    pub fn validate(&self) -> Result<()> {
        for s in [&self.id, &self.configuration_id, &self.loss_assumption] {
            if s.is_empty()
                || s.len() > 120
                || !s
                    .bytes()
                    .all(|b| b.is_ascii_alphanumeric() || b"-_.".contains(&b))
            {
                return Err("case labels must be nonempty safe ASCII identifiers".into());
            }
        }
        for (n, v) in [
            ("Lp", self.lp_h),
            ("Ls", self.ls_h),
            ("Cp", self.cp_f),
            ("Cs", self.cs_f),
            ("duration", self.duration_s),
        ] {
            positive(n, v)?;
        }
        nonnegative("Rp", self.rp_ohm)?;
        nonnegative("Rs", self.rs_ohm)?;
        if !self.k.is_finite()
            || !(0.0..1.0).contains(&self.k)
            || ![-1, 1].contains(&self.eta)
            || self.initial.iter().any(|x| !x.is_finite())
            || self.steps_per_fast_period < 32
            || self.output_stride == 0
            || self.output_stride > self.steps_per_fast_period / 32
        {
            return Err("invalid coupling, polarity, initial state or temporal resolution".into());
        }
        positive("initial stored energy", self.energy(&self.initial))?;
        let steps = self.duration_s / self.max_step_s();
        if !steps.is_finite() || !(1.0..=2_000_000.0).contains(&steps) {
            return Err("free-tank integration must contain 1..=2000000 steps".into());
        }
        Ok(())
    }
    pub fn mutual_h(&self) -> f64 {
        f64::from(self.eta) * self.k * (self.lp_h * self.ls_h).sqrt()
    }
    pub fn modes_hz(&self) -> [f64; 2] {
        // Symmetric LC eigenproblem, not the MNA time-step matrix.
        let a = self.lp_h * self.cp_f;
        let d = self.ls_h * self.cs_f;
        let b = self.mutual_h() * (self.cp_f * self.cs_f).sqrt();
        let split = (a - d).hypot(2.0 * b);
        let large = (a + d + split) / 2.0;
        let small = (a * d - b * b) / large;
        [
            1.0 / large.sqrt() / std::f64::consts::TAU,
            1.0 / small.sqrt() / std::f64::consts::TAU,
        ]
    }
    pub fn max_step_s(&self) -> f64 {
        1.0 / self.modes_hz()[1] / f64::from(self.steps_per_fast_period)
    }
    pub fn energy_parts(&self, x: &[f64; 4]) -> [f64; 3] {
        [
            0.5 * (self.cp_f * x[0].powi(2) + self.lp_h * x[2].powi(2)),
            0.5 * (self.cs_f * x[1].powi(2) + self.ls_h * x[3].powi(2)),
            self.mutual_h() * x[2] * x[3],
        ]
    }
    pub fn energy(&self, x: &[f64; 4]) -> f64 {
        self.energy_parts(x).iter().sum()
    }
    pub fn power(&self, x: &[f64; 4]) -> f64 {
        self.rp_ohm * x[2].powi(2) + self.rs_ohm * x[3].powi(2)
    }
    pub fn scales(&self) -> Vector4<f64> {
        Vector4::new(
            self.cp_f.sqrt(),
            self.cs_f.sqrt(),
            self.lp_h.sqrt(),
            self.ls_h.sqrt(),
        )
    }
    /// Independent charge/current equations in energy-scaled coordinates.
    /// exp(B*t) is the analytical matrix solution, evaluated numerically by nalgebra.
    pub fn reference_matrix(&self) -> Matrix4<f64> {
        let wp = 1.0 / (self.lp_h * self.cp_f).sqrt();
        let ws = 1.0 / (self.ls_h * self.cs_f).sqrt();
        let gp = self.rp_ohm / self.lp_h;
        let gs = self.rs_ohm / self.ls_h;
        let k = f64::from(self.eta) * self.k;
        let d = 1.0 - k * k;
        Matrix4::new(
            0.0,
            0.0,
            wp,
            0.0,
            0.0,
            0.0,
            0.0,
            ws,
            -wp / d,
            k * ws / d,
            -gp / d,
            k * gs / d,
            k * wp / d,
            -ws / d,
            k * gp / d,
            -gs / d,
        )
    }
    pub fn reference(&self, t: f64) -> [f64; 4] {
        let scale = self.scales();
        let z =
            (self.reference_matrix() * t).exp() * Vector4::from(self.initial).component_mul(&scale);
        z.component_div(&scale).into()
    }
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Campaign {
    pub schema_version: u32,
    pub assumptions: Vec<String>,
    pub source_sha256: BTreeMap<String, String>,
    /// Preserved MOD.3.1 geometry, active lengths and purchase budget; not legacy turn rounding.
    pub primary_reference: serde_json::Value,
    pub cases: Vec<TankCase>,
}
impl Campaign {
    pub fn parse(text: &str) -> Result<Self> {
        let c: Self = serde_json::from_str(text).map_err(|e| e.to_string())?;
        if c.schema_version != 1
            || c.cases.is_empty()
            || c.cases.len() > 128
            || c.assumptions.is_empty()
            || c.source_sha256.is_empty()
        {
            return Err("invalid campaign version, case count or missing provenance".into());
        }
        let mut ids = std::collections::BTreeSet::new();
        for case in &c.cases {
            case.validate()?;
            if !ids.insert(&case.id) {
                return Err("duplicate case id".into());
            }
        }
        Ok(c)
    }
}

pub fn sha256(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn checked_artifact(
    root: &Path,
    relative: &str,
    sources: &mut BTreeMap<String, String>,
) -> Result<serde_json::Value> {
    let bytes = fs::read(root.join(relative)).map_err(|e| format!("{relative}: {e}"))?;
    let value: serde_json::Value = serde_json::from_slice(&bytes).map_err(|e| e.to_string())?;
    let hashes = value["source_sha256"]
        .as_object()
        .filter(|m| !m.is_empty())
        .ok_or("artifact has no source hashes")?;
    for (name, hash) in hashes {
        let p = root.join(name).canonicalize().map_err(|e| e.to_string())?;
        if !p.starts_with(root)
            || sha256(&fs::read(p).map_err(|e| e.to_string())?)
                != hash.as_str().ok_or("invalid source hash")?
        {
            return Err(format!("stale or out-of-repository source: {name}"));
        }
        sources.insert(name.clone(), hash.as_str().unwrap().into());
    }
    sources.insert(relative.into(), sha256(&bytes));
    Ok(value)
}

/// Freeze all four MMCs from existing artifacts; no Python, regeneration or silent retuning.
pub fn prepare(root: &Path) -> Result<Campaign> {
    let root = root.canonicalize().map_err(|e| e.to_string())?;
    let mut sources = BTreeMap::new();
    let reference = checked_artifact(
        &root,
        "docs/calculos/resultados-mod31/resultados.json",
        &mut sources,
    )?;
    let verified = checked_artifact(
        &root,
        "docs/calculos/resultados-mod32-mmc/resultados.json",
        &mut sources,
    )?;
    let mod33 = checked_artifact(
        &root,
        "docs/calculos/resultados-mod33/resultados.json",
        &mut sources,
    )?;
    if verified["mmc_campaign"]["configuration_parameters_from_mod31"]
        != reference["configurations"]
        || mod33["source_configurations"] != reference["configurations"]
    {
        return Err("MOD.3 artifacts disagree on the four configurations; review required".into());
    }
    let losses = &mod33["inputs"]["losses"];
    let number = |v: &serde_json::Value| {
        v.as_f64()
            .ok_or_else(|| "missing numerical reference field".to_string())
    };
    let qp = number(&losses["reference_qp"])?;
    let qs = number(&losses["reference_qs"])?;
    positive("reference Qp", qp)?;
    positive("reference Qs", qs)?;
    let rows = reference["configurations"]
        .as_array()
        .filter(|r| r.len() == 4)
        .ok_or("expected four MOD.3.1 configurations")?;
    let ls = number(&reference["secondary"]["ls_h"])?;
    let cs = number(&reference["secondary"]["cs_f_not_identified_modal"])?;
    let fixed_rp = (number(&rows[0]["tuned_lp_h"])? / number(&rows[0]["cp_f"])?).sqrt() / qp;
    let fixed_rs = (ls / cs).sqrt() / qs;
    let mut cases = Vec::new();
    for (index, row) in rows.iter().enumerate() {
        let id = row["configuration_id"]
            .as_str()
            .ok_or("missing configuration id")?;
        let cp = number(&row["cp_f"])?;
        let lp = number(&row["tuned_lp_h"])?;
        let expected_cp = 0.33e-6 * (index + 2) as f64 / 16.0;
        if id != format!("MMC-16S{}P", index + 2)
            || (cp / expected_cp - 1.0).abs() > 1e-12
            || (lp * cp / (ls * cs) - 1.0).abs() > 1e-12
        {
            return Err("MOD.3.1 association or tuning differs; explicit review required".into());
        }
        for (tag, k) in [
            ("k000", 0.0),
            ("k005", 0.05),
            ("k015", 0.15),
            ("k030", 0.30),
        ] {
            for (loss, rp, rs) in [
                ("lossless", 0.0, 0.0),
                ("same-q", (lp / cp).sqrt() / qp, fixed_rs),
                ("same-ohms", fixed_rp, fixed_rs),
            ] {
                cases.push(TankCase {
                    id: format!("{id}-{tag}-{loss}"),
                    configuration_id: id.into(),
                    loss_assumption: loss.into(),
                    lp_h: lp,
                    ls_h: ls,
                    cp_f: cp,
                    cs_f: cs,
                    rp_ohm: rp,
                    rs_ohm: rs,
                    k,
                    eta: 1,
                    initial: [1.0, 0.0, 0.0, 0.0],
                    duration_s: 1e-3,
                    steps_per_fast_period: 2048,
                    output_stride: 8,
                });
            }
        }
    }
    let campaign = Campaign { schema_version: 1,
        assumptions: vec![
            "Free tank: primary closed, supply disconnected, no switching, extra parasitics, load or active discharge.".into(),
            "V0=1 V is mathematical normalization, not an assay voltage. Currents follow MOD.1 dq/dt=i; both SPICE coil arrows are reversed in exported signals.".into(),
            "All four MMCs use their frozen MOD.3.1 estimated taps. Cs and k are not measured; Qp/Qs from MOD.3.3 are hypothetical isolated-branch factors, not modal Q.".into(),
            format!("same-q: Qp={qp}, Qs={qs} per configuration; same-ohms: retain resistances derived from the first configuration. No physical RF losses identified."),
            "Common 1 ms window: about ten lossless beat cycles at k=0.05 and about six isolated secondary amplitude time constants for Qs=100. This finite selection is not a general convergence claim.".into(),
            "Native fixed-step implicit trapezoid reuses Stepper with theta=0.5 from t=0; no backward-Euler startup or artificial regularization. ngspice uses its own adaptive trapezoid.".into(),
            "No experimental validation, operational approval, streamer prediction or completion of SIM.2.2/SIM.2.3.".into(),
        ], source_sha256: sources,
        primary_reference: serde_json::json!({"geometry":reference["inputs"]["primary"], "budget":reference["tube_budget"], "configurations":rows}), cases };
    Campaign::parse(&serde_json::to_string(&campaign).map_err(|e| e.to_string())?)
}

pub struct TankCircuit {
    pub circuit: Circuit,
    pub indices: [usize; 4],
}
impl TankCircuit {
    pub fn new(case: &TankCase) -> Result<Self> {
        case.validate()?;
        let mut b = Builder::default();
        let p = b.node("tank_primary");
        let s = b.node("tank_secondary");
        b.cap("cp", p, GROUND, case.cp_f);
        b.cap("cs", s, GROUND, case.cs_f);
        let ip = b.inductor("lp", p, GROUND, case.lp_h, case.rp_ohm);
        let is = b.inductor("ls", s, GROUND, case.ls_h, case.rs_ohm);
        b.add(
            "mutual",
            Element::Mutual {
                i: ip,
                j: is,
                m: case.mutual_h(),
            },
        );
        Ok(Self {
            circuit: b.finish(),
            indices: [p, s, ip, is],
        })
    }
    pub fn initial(&self, case: &TankCase) -> DVector<f64> {
        let mut x = self.circuit.initial_state();
        for (j, &i) in self.indices.iter().enumerate() {
            x[i] = case.initial[j] * if j < 2 { 1.0 } else { -1.0 };
        }
        x
    }
    fn physical(&self, x: &DVector<f64>) -> [f64; 4] {
        std::array::from_fn(|j| x[self.indices[j]] * if j < 2 { 1.0 } else { -1.0 })
    }
}

#[derive(Serialize)]
pub struct Sample {
    pub time_s: f64,
    pub vcp_v: f64,
    pub vsec_v: f64,
    pub iprf_a: f64,
    pub isrf_a: f64,
    pub primary_own_j: f64,
    pub secondary_own_j: f64,
    pub mutual_j: f64,
    pub total_j: f64,
    pub dissipated_j: f64,
    pub balance_relative_error: f64,
}
impl Sample {
    pub fn new(case: &TankCase, t: f64, x: [f64; 4], dissipated: f64) -> Self {
        let parts = case.energy_parts(&x);
        let total: f64 = parts.iter().sum();
        let e0 = case.energy(&case.initial);
        Self {
            time_s: t,
            vcp_v: x[0],
            vsec_v: x[1],
            iprf_a: x[2],
            isrf_a: x[3],
            primary_own_j: parts[0],
            secondary_own_j: parts[1],
            mutual_j: parts[2],
            total_j: total,
            dissipated_j: dissipated,
            balance_relative_error: (total + dissipated - e0).abs() / e0,
        }
    }
    pub fn state(&self) -> [f64; 4] {
        [self.vcp_v, self.vsec_v, self.iprf_a, self.isrf_a]
    }
}
#[derive(Serialize)]
pub struct NativeReport {
    pub method: &'static str,
    pub internal_steps: usize,
    pub actual_step_s: f64,
    pub factorizations: usize,
    pub newton_iterations: usize,
    pub newton_relative: f64,
    pub kcl_abs_a: f64,
    pub kvl_abs_v: f64,
    pub roundoff_limited_linear_acceptances: usize,
    pub maximum_energy_balance_error_all_internal_steps: f64,
    pub reference_method: &'static str,
    pub maximum_scaled_state_error_at_output_times: f64,
    pub initial_energy_j: f64,
    pub lossless_modes_hz: [f64; 2],
}

/// Bounded fixed-step integration; initial conditions are explicit, with no source startup.
pub fn simulate(case: &TankCase) -> Result<(Vec<Sample>, NativeReport)> {
    let tank = TankCircuit::new(case)?;
    let steps = (case.duration_s / case.max_step_s()).ceil() as usize;
    let h = case.duration_s / steps as f64;
    let n = Numerics {
        duration_s: case.duration_s,
        observation_start_s: 0.0,
        initial_step_s: h,
        min_step_s: h,
        max_step_s: h,
        event_tolerance_s: h,
        relative_tolerance: 1e-9,
        voltage_abs_v: 1e-12,
        current_abs_a: 1e-15,
        flux_abs_vs: 1e-15,
        log_g_abs: 1e-9,
        // Residual floors must exceed cancellation in C*(x1-x0)/h at RF steps.
        // These are linear-solve controls, not temporal error acceptance criteria.
        newton_relative: 1e-10,
        kcl_abs_a: 1e-14,
        kvl_abs_v: 1e-10,
        max_newton_iterations: 8,
        max_attempts: steps + 1,
        trace_every_s: h * f64::from(case.output_stride),
    };
    n.validate()?;
    let mut stepper = Stepper::new(&tank.circuit, &n);
    let mut x = tank.initial(case);
    let mut old = case.initial;
    let mut dissipated = 0.0;
    let mut max_balance = 0.0_f64;
    let mut samples = vec![Sample::new(case, 0.0, old, 0.0)];
    for index in 1..=steps {
        x = stepper
            .step((index - 1) as f64 * h, &x, h, &[], 0.5)
            .map_err(|e| {
                format!(
                    "{}: step={index}, t0_s={:.17e}, h_s={h:.17e}, previous_mna_state={:?}: {e}",
                    case.id,
                    (index - 1) as f64 * h,
                    x.as_slice()
                )
            })?;
        let physical = tank.physical(&x);
        // Endpoint trapezoidal quadrature, NOT a forced residual-closing midpoint identity.
        dissipated += h * (case.power(&old) + case.power(&physical)) / 2.0;
        let t = if index == steps {
            case.duration_s
        } else {
            index as f64 * h
        };
        let sample = Sample::new(case, t, physical, dissipated);
        if physical.iter().any(|v| !v.is_finite()) || !sample.balance_relative_error.is_finite() {
            return Err("nonfinite native trajectory".into());
        }
        max_balance = max_balance.max(sample.balance_relative_error);
        if index % case.output_stride as usize == 0 || index == steps {
            samples.push(sample);
        }
        old = physical;
    }
    let scale = case.scales();
    let norm = (2.0 * case.energy(&case.initial)).sqrt();
    // Matrix exponential evaluated per interval of a uniform output grid; independent of Stepper.
    let mut zref = Vector4::from(case.initial).component_mul(&scale);
    let b = case.reference_matrix();
    let transition = (b * (h * f64::from(case.output_stride))).exp();
    let mut max_error = 0.0_f64;
    for (index, sample) in samples.iter().enumerate() {
        if index > 0 {
            let dt = sample.time_s - samples[index - 1].time_s;
            zref = if index + 1 == samples.len() {
                (b * dt).exp() * zref
            } else {
                transition * zref
            };
        }
        let error = (Vector4::from(sample.state()).component_mul(&scale) - zref).norm() / norm;
        if !error.is_finite() {
            return Err("nonfinite matrix-exponential reference".into());
        }
        max_error = max_error.max(error);
    }
    if !max_error.is_finite() {
        return Err("nonfinite matrix-exponential reference".into());
    }
    Ok((
        samples,
        NativeReport {
            method: "fixed_step_implicit_trapezoid_theta_0.5_no_BE_startup",
            internal_steps: steps,
            actual_step_s: h,
            factorizations: stepper.factorizations,
            newton_iterations: stepper.newton_iterations,
            newton_relative: n.newton_relative,
            kcl_abs_a: n.kcl_abs_a,
            kvl_abs_v: n.kvl_abs_v,
            roundoff_limited_linear_acceptances: stepper.roundoff_limited_acceptances,
            maximum_energy_balance_error_all_internal_steps: max_balance,
            reference_method: "independent_energy_scaled_charge_current_matrix_exponential_nalgebra",
            maximum_scaled_state_error_at_output_times: max_error,
            initial_energy_j: case.energy(&case.initial),
            lossless_modes_hz: case.modes_hz(),
        },
    ))
}

pub fn trace(samples: &[Sample]) -> Trace {
    Trace {
        times: samples.iter().map(|s| s.time_s).collect(),
        columns: SIGNALS
            .iter()
            .enumerate()
            .map(|(j, name)| {
                (
                    (*name).into(),
                    samples.iter().map(|s| s.state()[j]).collect(),
                )
            })
            .collect(),
    }
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    pub fn case() -> TankCase {
        TankCase {
            id: "synthetic".into(),
            configuration_id: "synthetic".into(),
            loss_assumption: "lossless".into(),
            lp_h: 16e-6,
            ls_h: 22e-3,
            cp_f: 40e-9,
            cs_f: 29e-12,
            rp_ohm: 0.0,
            rs_ohm: 0.0,
            k: 0.15,
            eta: 1,
            initial: [1.0, 0.0, 0.0, 0.0],
            duration_s: 40e-6,
            steps_per_fast_period: 256,
            output_stride: 1,
        }
    }
    #[test]
    fn validation_rejects_bad_inputs_and_unbounded_runs() {
        for mutate in [
            |c: &mut TankCase| c.k = 1.0,
            |c: &mut TankCase| c.rp_ohm = -1.0,
            |c: &mut TankCase| c.initial = [0.0; 4],
            |c: &mut TankCase| c.duration_s = 1.0,
            |c: &mut TankCase| c.id = "../escape".into(),
            |c: &mut TankCase| c.eta = 0,
        ] {
            let mut c = case();
            mutate(&mut c);
            assert!(c.validate().is_err());
        }
    }
    #[test]
    fn source_floats_are_not_changed_by_json_parsing() {
        // Previously the default serde_json parser changed the 16S5P Lp by one ULP.
        // A JSON spelling change is fine; changing the binary f64 value is not.
        for text in [
            "6.2373045079700636e-06",
            "185050.71061691266",
            "22.043034487919826",
        ] {
            let expected = text.parse::<f64>().unwrap();
            let value: serde_json::Value = serde_json::from_str(text).unwrap();
            assert_eq!(value.as_f64().unwrap().to_bits(), expected.to_bits());
            let encoded = serde_json::to_string(&value).unwrap();
            assert_eq!(
                serde_json::from_str::<f64>(&encoded).unwrap().to_bits(),
                expected.to_bits()
            );
        }
    }
    #[test]
    fn mna_matches_independent_charge_current_equations_and_initial_energy() {
        for eta in [-1, 1] {
            let mut c = case();
            c.eta = eta;
            c.rp_ohm = 0.2;
            c.rs_ohm = 150.0;
            c.initial = [1.0, -2.0, 0.02, -0.0003];
            let t = TankCircuit::new(&c).unwrap();
            let x = t.initial(&c);
            let dx = t
                .circuit
                .c
                .clone()
                .lu()
                .solve(&(-&t.circuit.g * &x))
                .unwrap();
            let actual = Vector4::from(t.physical(&dx)).component_mul(&c.scales());
            let expected =
                c.reference_matrix() * Vector4::from(c.initial).component_mul(&c.scales());
            assert!((actual - expected).norm() / expected.norm() < 1e-13);
            assert!((t.circuit.energy(&x).unwrap() / c.energy(&c.initial) - 1.0).abs() < 1e-14);
        }
    }
    #[test]
    fn uncoupled_exact_lc_and_zero_secondary() {
        let mut c = case();
        c.k = 0.0;
        let (samples, report) = simulate(&c).unwrap();
        let t = c.duration_s;
        let w = 1.0 / (c.lp_h * c.cp_f).sqrt();
        let exact = c.reference(t);
        assert!((exact[0] - (w * t).cos()).abs() < 1e-12);
        assert!((exact[2] + (c.cp_f / c.lp_h).sqrt() * (w * t).sin()).abs() < 1e-13);
        assert!(samples.iter().all(|s| s.vsec_v == 0.0 && s.isrf_a == 0.0));
        assert!(report.maximum_energy_balance_error_all_internal_steps < 1e-11);
    }
    #[test]
    fn refinement_is_second_order_with_and_without_losses() {
        for losses in [false, true] {
            let mut errors = Vec::new();
            for resolution in [128, 256, 512] {
                let mut c = case();
                c.steps_per_fast_period = resolution;
                if losses {
                    c.rp_ohm = 0.2;
                    c.rs_ohm = 150.0;
                }
                let (s, r) = simulate(&c).unwrap();
                assert_eq!(s.last().unwrap().time_s, c.duration_s);
                assert!(r.maximum_energy_balance_error_all_internal_steps < 0.001);
                errors.push(r.maximum_scaled_state_error_at_output_times);
            }
            for w in errors.windows(2) {
                assert!((3.8..4.2).contains(&(w[0] / w[1])), "{errors:?}");
            }
        }
    }
    #[test]
    fn lossy_uncoupled_reference_matches_closed_form() {
        let mut c = case();
        c.k = 0.0;
        c.rp_ohm = 0.4;
        let alpha = c.rp_ohm / (2.0 * c.lp_h);
        let wd = (1.0 / (c.lp_h * c.cp_f) - alpha * alpha).sqrt();
        let t = c.duration_s;
        let exact = (-alpha * t).exp() * ((wd * t).cos() + alpha / wd * (wd * t).sin());
        assert!((c.reference(t)[0] - exact).abs() < 1e-12);
    }
    #[test]
    fn tuned_lossless_reference_matches_two_mode_closed_form() {
        let mut c = case();
        c.lp_h = c.ls_h * c.cs_f / c.cp_f;
        for eta in [-1, 1] {
            c.eta = eta;
            let [fm, fp] = c.modes_hz();
            for t in [0.0, 7e-6, 30e-6] {
                let minus = (std::f64::consts::TAU * fm * t).cos();
                let plus = (std::f64::consts::TAU * fp * t).cos();
                let x = c.reference(t);
                assert!((x[0] - (minus + plus) / 2.0).abs() < 1e-12);
                assert!(
                    (x[1] - f64::from(eta) * (c.cp_f / c.cs_f).sqrt() * (minus - plus) / 2.0).abs()
                        < 1e-10
                );
            }
        }
    }
    #[test]
    fn critically_damped_reference_does_not_need_distinct_eigenvectors() {
        let mut c = case();
        c.k = 0.0;
        c.rp_ohm = 2.0 * (c.lp_h / c.cp_f).sqrt();
        let alpha = c.rp_ohm / (2.0 * c.lp_h);
        let t = 4e-6;
        assert!((c.reference(t)[0] - (1.0 + alpha * t) * (-alpha * t).exp()).abs() < 1e-12);
    }
    #[test]
    fn preparation_freezes_four_mmc_and_rejects_stale_sources() {
        let temporary = if Path::new("/tmp/opencode").is_dir() {
            Path::new("/tmp/opencode").to_path_buf()
        } else {
            std::env::temp_dir()
        };
        let root = temporary.join(format!(
            "sim21-fixture-{}-{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_nanos()
        ));
        fs::create_dir(&root).unwrap();
        fs::write(root.join("source.txt"), b"synthetic source").unwrap();
        let hashes = serde_json::json!({"source.txt": sha256(b"synthetic source")});
        let ls = 0.022;
        let cs = 29e-12;
        let configs: Vec<_> = (2..=5).map(|p| {
            let cp = 0.33e-6 * f64::from(p) / 16.0;
            serde_json::json!({"configuration_id":format!("MMC-16S{p}P"), "cp_f":cp, "tuned_lp_h":ls*cs/cp})
        }).collect();
        let artifacts = [
            (
                "resultados-mod31",
                serde_json::json!({"source_sha256":hashes,"configurations":configs,
                "secondary":{"ls_h":ls,"cs_f_not_identified_modal":cs},"inputs":{"primary":{}},"tube_budget":{}}),
            ),
            (
                "resultados-mod32-mmc",
                serde_json::json!({"source_sha256":hashes,"mmc_campaign":{"configuration_parameters_from_mod31":configs}}),
            ),
            (
                "resultados-mod33",
                serde_json::json!({"source_sha256":hashes,"source_configurations":configs,
                "inputs":{"losses":{"reference_qp":20.0,"reference_qs":100.0}}}),
            ),
        ];
        for (name, data) in &artifacts {
            let dir = root.join("docs/calculos").join(name);
            fs::create_dir_all(&dir).unwrap();
            fs::write(
                dir.join("resultados.json"),
                serde_json::to_vec(data).unwrap(),
            )
            .unwrap();
        }
        let prepared = prepare(&root).unwrap();
        assert_eq!(prepared.cases.len(), 48);
        assert_eq!(
            prepared
                .cases
                .iter()
                .filter(|c| c.loss_assumption == "same-q")
                .count(),
            16
        );
        let primary: Vec<_> = prepared
            .cases
            .iter()
            .filter(|c| c.k == 0.15 && c.loss_assumption == "same-ohms")
            .collect();
        assert!(primary.iter().all(|c| c.rp_ohm == primary[0].rp_ohm));
        fs::write(root.join("source.txt"), b"changed").unwrap();
        assert!(prepare(&root).is_err());
        // Remove only this test's known files and directories, never a shared parent.
        for (name, _) in &artifacts {
            let dir = root.join("docs/calculos").join(name);
            fs::remove_file(dir.join("resultados.json")).unwrap();
            fs::remove_dir(dir).unwrap();
        }
        fs::remove_file(root.join("source.txt")).unwrap();
        fs::remove_dir(root.join("docs/calculos")).unwrap();
        fs::remove_dir(root.join("docs")).unwrap();
        fs::remove_dir(root).unwrap();
    }
    #[test]
    fn polarity_voltage_and_energy_scaling_are_preserved() {
        let c = case();
        let (a, _) = simulate(&c).unwrap();
        let mut opposite = c.clone();
        opposite.eta = -1;
        let (b, _) = simulate(&opposite).unwrap();
        let mut doubled = c.clone();
        doubled.initial[0] = 2.0;
        let (d, _) = simulate(&doubled).unwrap();
        for ((a, b), d) in a.iter().zip(&b).zip(&d) {
            assert!((a.vcp_v - b.vcp_v).abs() < 1e-10);
            assert!((a.vsec_v + b.vsec_v).abs() < 1e-8);
            assert!((a.total_j - b.total_j).abs() < 1e-17);
            assert!((d.total_j / a.total_j - 4.0).abs() < 1e-9);
        }
    }
    #[test]
    fn regression_captured_linear_roundoff_stagnation() {
        let mut c = Campaign::parse(include_str!("../examples/sim21-four-mmc.json"))
            .unwrap()
            .cases
            .into_iter()
            .find(|c| c.id == "MMC-16S5P-k030-lossless")
            .unwrap();
        let tank = TankCircuit::new(&c).unwrap();
        let old = DVector::from_vec(vec![
            -0.552543620336953,
            10.67562114501646,
            2.4600340298833215e-5,
            -0.0017605664910837556,
        ]);
        let mut n = crate::config::Config::parse(include_str!("../examples/baseline-direct.json"))
            .unwrap()
            .numerics;
        n.newton_relative = 1e-10;
        n.kcl_abs_a = 1e-14;
        n.kvl_abs_v = 1e-10;
        n.max_newton_iterations = 8;
        let mut stepper = Stepper::new(&tank.circuit, &n);
        let h = 5.146587683701015e-10;
        let result = stepper
            .step(9.014299793879164e-5, &old, h, &[], 0.5)
            .unwrap();
        assert_eq!(stepper.roundoff_limited_acceptances, 1);
        c.initial = tank.physical(&old);
        let exact = Vector4::from(c.reference(h));
        let actual = Vector4::from(tank.physical(&result));
        assert!(
            (actual - exact).component_mul(&c.scales()).norm()
                / (2.0 * c.energy(&c.initial)).sqrt()
                < 1e-9
        );
        assert!(
            (tank.circuit.energy(&result).unwrap() / tank.circuit.energy(&old).unwrap() - 1.0)
                .abs()
                < 1e-13
        );
    }
}
