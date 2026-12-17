use crate::models::{Magnetization, Mayr, Rotor, provenance_check, resonant_capacitance};
use crate::{Result, nonnegative, positive};
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Config {
    pub schema_version: u32,
    pub name: String,
    pub assumptions: Vec<String>,
    pub supply: Supply,
    pub transformers: [Transformer; 2],
    pub doubler: Option<Doubler>,
    pub filter: Filter,
    pub rf: Rf,
    pub rotor: Rotor,
    pub gap: Gap,
    pub load: Load,
    pub numerics: Numerics,
    pub primary_budget: PrimaryGeometry,
    pub current_ratings: Vec<Rating>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Supply {
    pub rms_v: f64,
    pub frequency_hz: f64,
    pub phase_deg: f64,
    pub startup_ramp_s: f64,
    pub grid_r_ohm: f64,
    pub ballast_r_ohm: f64,
    pub ballast_l_h: f64,
    pub provenance: String,
}
impl Supply {
    pub fn voltage(&self, t: f64) -> f64 {
        let ramp = if self.startup_ramp_s > 0.0 {
            (t / self.startup_ramp_s).clamp(0.0, 1.0)
        } else {
            1.0
        };
        ramp * 2.0_f64.sqrt()
            * self.rms_v
            * (std::f64::consts::TAU * self.frequency_hz * t + self.phase_deg.to_radians()).sin()
    }
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Transformer {
    pub ratio_at_to_primary: f64,
    pub primary_r_ohm: f64,
    pub series_r_referred_at_ohm: f64,
    pub leakage_referred_at_h: f64,
    pub core_loss_r_primary_ohm: Option<f64>,
    pub magnetization: Magnetization,
    pub provenance: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Doubler {
    pub cm_per_branch_f: f64,
    pub diode_forward_v: f64,
    pub diode_on_ohm: f64,
    pub diode_off_ohm: f64,
    pub diode_parallel_f: f64,
    pub provenance: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Filter {
    pub per_line_r_ohm: f64,
    pub differential_f: f64,
    pub each_source_node_to_ground_f: f64,
    pub each_tank_port_to_ground_f: f64,
    pub provenance: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Rf {
    pub cp_f: f64,
    pub ls_h: f64,
    pub cs_f: f64,
    pub k: f64,
    pub primary_r_ohm: f64,
    pub secondary_r_ohm: f64,
    pub primary_self_f: f64,
    pub gap_parallel_f: f64,
    pub primary_to_secondary_frequency_ratio: f64,
    pub provenance: String,
}
impl Rf {
    pub fn lp_h(&self) -> f64 {
        self.ls_h * self.cs_f / (self.cp_f * self.primary_to_secondary_frequency_ratio.powi(2))
    }
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum Gap {
    Prescribed {
        on_ohm: f64,
        off_ohm: f64,
        breakdown_v: f64,
        provenance: String,
    },
    Mayr {
        model: Mayr,
    },
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum Load {
    Open,
    FixedRc {
        resistance_ohm: Option<f64>,
        extra_capacitance_f: f64,
        provenance: String,
    },
    GroundedArc {
        model: Mayr,
        extra_capacitance_f: f64,
    },
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Numerics {
    pub duration_s: f64,
    pub observation_start_s: f64,
    pub initial_step_s: f64,
    pub min_step_s: f64,
    pub max_step_s: f64,
    pub event_tolerance_s: f64,
    pub relative_tolerance: f64,
    pub voltage_abs_v: f64,
    pub current_abs_a: f64,
    pub flux_abs_vs: f64,
    pub log_g_abs: f64,
    pub newton_relative: f64,
    pub kcl_abs_a: f64,
    pub kvl_abs_v: f64,
    pub max_newton_iterations: usize,
    pub max_attempts: usize,
    pub trace_every_s: f64,
}
impl Numerics {
    pub fn validate(&self) -> Result<()> {
        for (n, v) in [
            ("duration", self.duration_s),
            ("initial step", self.initial_step_s),
            ("min step", self.min_step_s),
            ("max step", self.max_step_s),
            ("event tolerance", self.event_tolerance_s),
            ("relative tolerance", self.relative_tolerance),
            ("voltage atol", self.voltage_abs_v),
            ("current atol", self.current_abs_a),
            ("flux atol", self.flux_abs_vs),
            ("log g atol", self.log_g_abs),
            ("Newton relative", self.newton_relative),
            ("KCL atol", self.kcl_abs_a),
            ("KVL atol", self.kvl_abs_v),
            ("trace interval", self.trace_every_s),
        ] {
            positive(n, v)?;
        }
        nonnegative("observation start", self.observation_start_s)?;
        if self.observation_start_s >= self.duration_s
            || self.min_step_s > self.initial_step_s
            || self.initial_step_s > self.max_step_s
            || self.event_tolerance_s < self.min_step_s
            || self.max_newton_iterations < 2
            || self.max_attempts == 0
        {
            return Err(
                "invalid time window, step range, event tolerance or iteration budget".into(),
            );
        }
        Ok(())
    }
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Rating {
    pub signal: String,
    pub rms_a: Option<f64>,
    pub peak_a: Option<f64>,
    pub applicable_duration_s: f64,
    pub provenance: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct PrimaryGeometry {
    pub inside_free_m: f64,
    pub tube_outside_m: f64,
    pub free_gap_m: f64,
    pub tuning_reserve_turns: u32,
    pub leads_and_reserve_m: f64,
    pub tube_price_per_m_brl: Option<f64>,
    pub provenance: String,
}
#[derive(Debug, Serialize)]
pub struct CopperBudget {
    pub lp_target_h: f64,
    pub first_full_turns: u32,
    pub full_turns_including_tuning: u32,
    pub coiled_to_first_full_turn_m: f64,
    pub tuning_tube_m: f64,
    pub connections_and_reserve_m: f64,
    pub purchase_quantity_m: f64,
    pub tube_subtotal_brl: Option<f64>,
    pub accessories_freight_and_quote_pending: bool,
    pub purchase_approved: bool,
}
impl PrimaryGeometry {
    fn coil(&self, n: u32) -> (f64, f64) {
        let width =
            (f64::from(n) - 1.0) * (self.tube_outside_m + self.free_gap_m) + self.tube_outside_m;
        let r = (self.inside_free_m + width) / 2.0;
        let l = 1e-6 / 0.0254 * r * r * f64::from(n).powi(2) / (8.0 * r + 11.0 * width);
        (l, std::f64::consts::TAU * r * f64::from(n))
    }
    pub fn budget(&self, target: f64) -> Result<CopperBudget> {
        positive("target inductance", target)?;
        let n = (3..=100)
            .find(|&n| self.coil(n).0 >= target)
            .ok_or("primary geometry search exhausted")?;
        let extra = n
            .checked_add(self.tuning_reserve_turns)
            .ok_or("turn count overflow")?;
        let base = self.coil(n).1;
        let full = self.coil(extra).1;
        let quantity = (full + self.leads_and_reserve_m).ceil();
        Ok(CopperBudget {
            lp_target_h: target,
            first_full_turns: n,
            full_turns_including_tuning: extra,
            coiled_to_first_full_turn_m: base,
            tuning_tube_m: full - base,
            connections_and_reserve_m: self.leads_and_reserve_m,
            purchase_quantity_m: quantity,
            tube_subtotal_brl: self.tube_price_per_m_brl.map(|p| p * quantity),
            accessories_freight_and_quote_pending: true,
            purchase_approved: false,
        })
    }
}

impl Config {
    pub fn parse(text: &str) -> Result<Self> {
        let c: Self = serde_json::from_str(text).map_err(|e| e.to_string())?;
        c.validate()?;
        Ok(c)
    }
    pub fn validate(&self) -> Result<()> {
        if self.schema_version != 1 {
            return Err("unsupported schema_version".into());
        }
        provenance_check(&self.name)?;
        if self.assumptions.is_empty() {
            return Err("explicit assumptions required".into());
        }
        for s in &self.assumptions {
            provenance_check(s)?;
        }
        let s = &self.supply;
        nonnegative("supply voltage", s.rms_v)?;
        positive("mains frequency", s.frequency_hz)?;
        if !s.phase_deg.is_finite() {
            return Err("nonfinite mains phase".into());
        }
        nonnegative("startup ramp", s.startup_ramp_s)?;
        if s.startup_ramp_s == 0.0 && s.phase_deg != 0.0 {
            return Err(
                "nonzero initial phase requires a startup ramp for zero-energy initialization"
                    .into(),
            );
        }
        for (n, v) in [
            ("grid R", s.grid_r_ohm),
            ("ballast R", s.ballast_r_ohm),
            ("ballast L", s.ballast_l_h),
        ] {
            nonnegative(n, v)?;
        }
        provenance_check(&s.provenance)?;
        for t in &self.transformers {
            positive("transformer ratio", t.ratio_at_to_primary)?;
            positive("primary R", t.primary_r_ohm)?;
            positive("series R AT", t.series_r_referred_at_ohm)?;
            positive("leakage AT", t.leakage_referred_at_h)?;
            if t.series_r_referred_at_ohm < t.ratio_at_to_primary.powi(2) * t.primary_r_ohm {
                return Err("total AT series R smaller than referred primary R".into());
            }
            if let Some(r) = t.core_loss_r_primary_ohm {
                positive("core loss R", r)?;
            }
            t.magnetization.validate()?;
            provenance_check(&t.provenance)?;
        }
        if let Some(d) = &self.doubler {
            positive("Cm", d.cm_per_branch_f)?;
            nonnegative("diode forward drop", d.diode_forward_v)?;
            positive("diode Ron", d.diode_on_ohm)?;
            positive("diode Roff", d.diode_off_ohm)?;
            if d.diode_off_ohm <= d.diode_on_ohm {
                return Err("diode Roff must exceed Ron".into());
            }
            nonnegative("diode C", d.diode_parallel_f)?;
            provenance_check(&d.provenance)?;
        }
        let f = &self.filter;
        for (n, v) in [
            ("line filter R", f.per_line_r_ohm),
            ("filter C", f.differential_f),
            ("source parasitic C", f.each_source_node_to_ground_f),
            ("port parasitic C", f.each_tank_port_to_ground_f),
        ] {
            nonnegative(n, v)?;
        }
        provenance_check(&f.provenance)?;
        let r = &self.rf;
        for (n, v) in [
            ("Cp", r.cp_f),
            ("Ls", r.ls_h),
            ("Cs", r.cs_f),
            ("frequency ratio", r.primary_to_secondary_frequency_ratio),
        ] {
            positive(n, v)?;
        }
        for (n, v) in [
            ("primary RF R", r.primary_r_ohm),
            ("secondary RF R", r.secondary_r_ohm),
            ("self C", r.primary_self_f),
            ("gap C", r.gap_parallel_f),
        ] {
            nonnegative(n, v)?;
        }
        if !r.k.is_finite() || !(0.0..1.0).contains(&r.k) {
            return Err("coupling k must satisfy 0 <= k < 1".into());
        }
        // These capacitors preserve voltage states through gap opening. No hidden gmin is stamped.
        positive("primary self C", r.primary_self_f)?;
        positive("gap parallel C", r.gap_parallel_f)?;
        provenance_check(&r.provenance)?;
        self.rotor.validate()?;
        self.numerics.validate()?;
        match &self.gap {
            Gap::Prescribed {
                on_ohm,
                off_ohm,
                breakdown_v,
                provenance,
            } => {
                positive("gap Ron", *on_ohm)?;
                positive("gap Roff", *off_ohm)?;
                nonnegative("gap breakdown", *breakdown_v)?;
                if off_ohm <= on_ohm {
                    return Err("gap Roff must exceed Ron".into());
                }
                provenance_check(provenance)?;
            }
            Gap::Mayr { model } => model.validate()?,
        }
        match &self.load {
            Load::Open => (),
            Load::FixedRc {
                resistance_ohm,
                extra_capacitance_f,
                provenance,
            } => {
                if let Some(r) = resistance_ohm {
                    positive("load R", *r)?;
                }
                nonnegative("load C", *extra_capacitance_f)?;
                provenance_check(provenance)?;
            }
            Load::GroundedArc {
                model,
                extra_capacitance_f,
            } => {
                model.validate()?;
                nonnegative("arc C", *extra_capacitance_f)?;
            }
        }
        let g = &self.primary_budget;
        positive("primary inside diameter", g.inside_free_m)?;
        positive("tube diameter", g.tube_outside_m)?;
        nonnegative("free gap", g.free_gap_m)?;
        nonnegative("tube leads/reserve", g.leads_and_reserve_m)?;
        if g.tuning_reserve_turns > 100 {
            return Err("excessive tuning reserve".into());
        }
        if let Some(p) = g.tube_price_per_m_brl {
            positive("tube price", p)?;
        }
        provenance_check(&g.provenance)?;
        g.budget(r.lp_h())?;
        let mut seen = std::collections::HashSet::new();
        for rating in &self.current_ratings {
            if ![
                "input_a",
                "primary1_a",
                "primary2_a",
                "secondary1_a",
                "secondary2_a",
                "iprf_a",
                "isrf_a",
            ]
            .contains(&rating.signal.as_str())
                || !seen.insert(&rating.signal)
            {
                return Err("unknown or duplicate current rating signal".into());
            }
            if rating.rms_a.is_none() && rating.peak_a.is_none() {
                return Err("empty rating".into());
            }
            if let Some(x) = rating.rms_a {
                positive("rating RMS", x)?;
            }
            if let Some(x) = rating.peak_a {
                positive("rating peak", x)?;
            }
            positive("rating applicable duration", rating.applicable_duration_s)?;
            provenance_check(&rating.provenance)?;
        }
        Ok(())
    }
    pub fn warnings(&self) -> Vec<String> {
        let mut w = self.assumptions.clone();
        w.push("No validated thermal, insulation, mains protection or optical plasma model; ratings are not operating authorization.".into());
        for (i, t) in self.transformers.iter().enumerate() {
            w.push(format!("T{}: leakage kept constant and entirely on AT side; core loss resistor is frequency independent; no hysteresis/remanence.",i+1));
            w.push(match t.magnetization {Magnetization::Missing=>format!("T{}: missing magnetization blocks time integration.",i+1),Magnetization::Linear{..}=>format!("T{}: conditional linear magnetization; repeated I0 does not identify saturation.",i+1),_=>format!("T{}: supplied single-valued flux/current curve; no extrapolation or hysteresis.",i+1)});
        }
        w.push(match self.gap {Gap::Prescribed{..}=>"Gap extinction is prescribed, not predicted.".into(),Gap::Mayr{..}=>"Regularized Mayr gap: cooling, seed, bounds and dielectric recovery require calibration; not a physical RF plasma solver.".into()});
        if self.doubler.is_some() {
            w.push("Piecewise-linear diodes plus fixed capacitance: no reverse recovery, avalanche, dynamic capacitance or real part qualification.".into());
        }
        if matches!(self.load, Load::GroundedArc { .. }) {
            w.push("Grounded-arc surrogate only: no free-streamer growth, branching, optical diameter or arc length prediction.".into());
        }
        if self.current_ratings.is_empty() {
            w.push(
                "No current limit selected; 10–11 A is not imposed or used to prune candidates."
                    .into(),
            );
        }
        w
    }
    pub fn cres_pair_f(&self) -> Result<f64> {
        resonant_capacitance(
            self.supply.frequency_hz,
            self.transformers
                .iter()
                .map(|t| t.leakage_referred_at_h)
                .sum(),
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    pub fn example() -> Config {
        Config::parse(include_str!("../examples/baseline-direct.json")).unwrap()
    }
    #[test]
    fn baseline_valid_and_no_invented_current_ceiling() {
        let c = example();
        assert!(c.current_ratings.is_empty());
        assert!(c.warnings().iter().any(|x| x.contains("not imposed")));
    }
    #[test]
    fn refuses_typos() {
        assert!(
            Config::parse(
                &include_str!("../examples/baseline-direct.json").replace("\"cp_f\"", "\"cp_nf\"")
            )
            .is_err()
        );
    }
    #[test]
    fn rejects_nonphysical_coupling() {
        let mut c = example();
        c.rf.k = 1.0;
        assert!(c.validate().is_err());
    }
    #[test]
    fn explicit_ballast_is_allowed() {
        let mut c = example();
        c.supply.ballast_l_h = 0.05;
        c.supply.ballast_r_ohm = 0.2;
        c.validate().unwrap();
    }
    #[test]
    fn budget_separates_tuning_and_connections() {
        let c = example();
        let b = c.primary_budget.budget(c.rf.lp_h()).unwrap();
        assert!(b.tuning_tube_m > 0.0);
        assert!(
            b.purchase_quantity_m
                >= b.coiled_to_first_full_turn_m + b.tuning_tube_m + b.connections_and_reserve_m
        );
        assert_eq!(b.tube_subtotal_brl, None);
        assert!(!b.purchase_approved);
    }
}
