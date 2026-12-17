use crate::{Result, nonnegative, positive};
use serde::{Deserialize, Serialize};
use std::f64::consts::TAU;

/// Flux LINKAGE in V.s = turn.Wb, not bare core flux in Wb.
#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum Magnetization {
    Missing,
    Linear {
        inductance_h: f64,
        provenance: String,
    },
    FluxCurrent {
        points_vs_a: Vec<[f64; 2]>,
        provenance: String,
    },
}

impl Magnetization {
    pub fn validate(&self) -> Result<()> {
        match self {
            Self::Missing => Ok(()),
            Self::Linear {
                inductance_h,
                provenance,
            } => {
                positive("magnetizing inductance", *inductance_h)?;
                provenance_check(provenance)
            }
            Self::FluxCurrent {
                points_vs_a: p,
                provenance,
            } => {
                provenance_check(provenance)?;
                if p.len() < 3
                    || !p.contains(&[0.0, 0.0])
                    || p[0][0] >= 0.0
                    || p[p.len() - 1][0] <= 0.0
                {
                    return Err(
                        "flux/current curve needs negative and positive points and [0,0]".into(),
                    );
                }
                if p.iter().flatten().any(|v| !v.is_finite())
                    || p.windows(2)
                        .any(|w| w[1][0] <= w[0][0] || w[1][1] <= w[0][1])
                {
                    return Err("flux/current curve must be finite and strictly increasing in both coordinates".into());
                }
                Ok(())
            }
        }
    }

    /// Returns current and differential di/d(linkage). Never extrapolates a curve.
    pub fn current_slope(&self, linkage: f64) -> Result<(f64, f64)> {
        if !linkage.is_finite() {
            return Err("nonfinite flux linkage".into());
        }
        match self {
            Self::Missing => Err("magnetization not identified; supply a curve or explicitly choose a conditional linear model".into()),
            Self::Linear { inductance_h, .. } => Ok((linkage/inductance_h, 1.0/inductance_h)),
            Self::FluxCurrent { points_vs_a: p, .. } => {
                if linkage < p[0][0] || linkage > p[p.len()-1][0] { return Err("flux outside supplied curve; extrapolation refused".into()); }
                let j = p.partition_point(|x| x[0] < linkage).clamp(1, p.len()-1);
                let slope = (p[j][1]-p[j-1][1])/(p[j][0]-p[j-1][0]);
                Ok((p[j-1][1]+slope*(linkage-p[j-1][0]), slope))
            }
        }
    }

    pub fn energy(&self, linkage: f64) -> Result<f64> {
        self.current_slope(linkage)?;
        match self {
            Self::Linear { inductance_h, .. } => Ok(linkage * linkage / (2.0 * inductance_h)),
            Self::FluxCurrent { points_vs_a: p, .. } => {
                let (lo, hi, sign) = if linkage >= 0.0 {
                    (0.0, linkage, 1.0)
                } else {
                    (linkage, 0.0, -1.0)
                };
                let mut energy = 0.0;
                for w in p.windows(2) {
                    let a = lo.max(w[0][0]);
                    let b = hi.min(w[1][0]);
                    if b > a {
                        energy +=
                            0.5 * (self.current_slope(a)?.0 + self.current_slope(b)?.0) * (b - a);
                    }
                }
                Ok(sign * energy)
            }
            Self::Missing => unreachable!(),
        }
    }
}

pub fn provenance_check(s: &str) -> Result<()> {
    if s.trim().is_empty() {
        Err("provenance must not be empty".into())
    } else {
        Ok(())
    }
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Rotor {
    pub rpm: f64,
    pub effective_presentations_per_turn: u32,
    pub first_presentation_s: f64,
    pub window_angle_deg: f64,
    pub provenance: String,
}

impl Rotor {
    pub fn validate(&self) -> Result<()> {
        positive("rpm", self.rpm)?;
        nonnegative("first presentation", self.first_presentation_s)?;
        provenance_check(&self.provenance)?;
        if self.effective_presentations_per_turn == 0 {
            return Err("zero presentations per turn".into());
        }
        positive("window angle", self.window_angle_deg)?;
        if self.window_angle_deg >= 360.0 / f64::from(self.effective_presentations_per_turn) {
            return Err("overlapping presentation windows".into());
        }
        Ok(())
    }
    pub fn rate(&self) -> f64 {
        self.rpm * f64::from(self.effective_presentations_per_turn) / 60.0
    }
    pub fn width(&self) -> f64 {
        self.window_angle_deg / (6.0 * self.rpm)
    }
    pub fn window(&self, t: f64) -> Option<u64> {
        if t < self.first_presentation_s {
            return None;
        }
        let cycles = (t - self.first_presentation_s) * self.rate();
        let n = cycles.floor();
        if (cycles - n) / self.rate() < self.width() {
            Some(n as u64)
        } else {
            None
        }
    }
    pub fn next_edge(&self, t: f64) -> f64 {
        if t < self.first_presentation_s {
            return self.first_presentation_s;
        }
        let n = ((t - self.first_presentation_s) * self.rate()).floor();
        let start = self.first_presentation_s + n / self.rate();
        let end = start + self.width();
        // Tolerance only skips roundoff-sized edges, not physical dwell.
        if end > t + 1e-14 {
            end
        } else {
            self.first_presentation_s + (n + 1.0) / self.rate()
        }
    }
}

/// Regularized Mayr surrogate. Parameters are NOT borrowed from a circuit breaker.
#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Mayr {
    pub tau_s: f64,
    pub cooling_w: f64,
    #[serde(rename = "g_min_siemens")]
    pub g_min_s: f64,
    #[serde(rename = "g_max_siemens")]
    pub g_max_s: f64,
    #[serde(rename = "seed_siemens")]
    pub seed_s: f64,
    #[serde(rename = "extinction_siemens")]
    pub extinction_s: f64,
    pub recovery_s: f64,
    pub breakdown_v: f64,
    pub outside_cooling_factor: f64,
    pub provenance: String,
}

impl Mayr {
    pub fn validate(&self) -> Result<()> {
        for (name, v) in [
            ("tau", self.tau_s),
            ("cooling", self.cooling_w),
            ("g_min", self.g_min_s),
            ("g_max", self.g_max_s),
            ("seed", self.seed_s),
            ("extinction", self.extinction_s),
            ("breakdown", self.breakdown_v),
            ("outside cooling", self.outside_cooling_factor),
        ] {
            positive(name, v)?;
        }
        nonnegative("recovery", self.recovery_s)?;
        provenance_check(&self.provenance)?;
        if !(self.g_min_s < self.extinction_s
            && self.extinction_s < self.seed_s
            && self.seed_s < self.g_max_s)
            || self.outside_cooling_factor < 1.0
        {
            return Err(
                "require g_min < extinction < seed < g_max and outside_cooling_factor >= 1".into(),
            );
        }
        Ok(())
    }
    /// q = ln(g/g_min). Bounded exponent protects Newton trial evaluations.
    pub fn conductance(&self, q: f64) -> (f64, f64) {
        let max = (self.g_max_s / self.g_min_s).ln();
        let g = self.g_min_s * q.clamp(0.0, max).exp();
        (g, if q >= 0.0 && q <= max { g } else { 0.0 })
    }
    /// tau*dq/dt = (1-g/gmax)*v²*g/P - (1-gmin/g).
    /// Boundary factors regularize the classic Mayr equation and must be disclosed.
    pub fn rate_and_partials(
        &self,
        q: f64,
        v: f64,
        active: bool,
        in_window: bool,
    ) -> (f64, f64, f64) {
        let (g, dg) = self.conductance(q);
        let p = self.cooling_w
            * if in_window {
                1.0
            } else {
                self.outside_cooling_factor
            };
        let h = if active { v * v / p } else { 0.0 };
        let rate = (1.0 - g / self.g_max_s) * h * g - (1.0 - self.g_min_s / g);
        let dq = (h * (1.0 - 2.0 * g / self.g_max_s) - self.g_min_s / (g * g)) * dg;
        let dv = if active {
            (1.0 - g / self.g_max_s) * 2.0 * v * g / p
        } else {
            0.0
        };
        (rate, dq, dv)
    }
}

pub fn resonant_capacitance(f_hz: f64, leakage_h: f64) -> Result<f64> {
    positive("frequency", f_hz)?;
    positive("leakage", leakage_h)?;
    Ok(1.0 / ((TAU * f_hz).powi(2) * leakage_h))
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    #[test]
    fn curve_energy_and_derivative() {
        let m = Magnetization::FluxCurrent {
            points_vs_a: vec![
                [-2.0, -5.0],
                [-1.0, -1.0],
                [0.0, 0.0],
                [1.0, 1.0],
                [2.0, 5.0],
            ],
            provenance: "synthetic test only".into(),
        };
        m.validate().unwrap();
        assert_eq!(m.current_slope(1.5).unwrap(), (3.0, 4.0));
        assert_eq!(m.energy(2.0).unwrap(), 3.5);
        assert_eq!(m.energy(-2.0).unwrap(), 3.5);
        assert!(m.current_slope(2.001).is_err());
    }
    #[test]
    fn invalid_curve_and_missing_fail() {
        let m = Magnetization::FluxCurrent {
            points_vs_a: vec![[-1.0, -1.0], [0.0, 0.0], [1.0, -1.0]],
            provenance: "test".into(),
        };
        assert!(m.validate().is_err());
        assert!(Magnetization::Missing.current_slope(0.0).is_err());
    }
    #[test]
    fn cres_uses_series_leakage() {
        let a = resonant_capacitance(60.0, 3.308687062267195).unwrap();
        let b = resonant_capacitance(60.0, 3.357801528).unwrap();
        let pair = resonant_capacitance(60.0, 6.666488590267195).unwrap();
        assert!((pair - 1.055457189e-6).abs() < 1e-15);
        assert!((pair - 1.0 / (1.0 / a + 1.0 / b)).abs() < 1e-18);
    }
    #[test]
    fn rotor_counts_complete_presentations_not_two_series_gaps() {
        let r = Rotor {
            rpm: 6000.0,
            effective_presentations_per_turn: 8,
            first_presentation_s: 0.00125,
            window_angle_deg: 2.16,
            provenance: "hypothesis".into(),
        };
        r.validate().unwrap();
        assert_eq!(r.rate(), 800.0);
        assert!((r.width() - 60e-6).abs() < 1e-18);
        assert_eq!(r.window(0.00126), Some(0));
        assert_eq!(r.window(0.0014), None);
        assert!((r.next_edge(0.0014) - 0.0025).abs() < 1e-15);
    }
    #[test]
    fn mayr_is_passive_and_cools_without_current() {
        let m = test_arc();
        m.validate().unwrap();
        let q = (m.seed_s / m.g_min_s).ln();
        assert!(m.rate_and_partials(q, 0.0, true, true).0 < 0.0);
        assert!(m.rate_and_partials(0.0, 1e4, true, true).0 >= 0.0);
        assert!(
            m.rate_and_partials((m.g_max_s / m.g_min_s).ln(), 1e4, true, true)
                .0
                < 0.0
        );
        for v in [-100.0, 0.0, 100.0] {
            assert!(v * v * m.conductance(q).0 >= 0.0);
        }
    }
    pub(crate) fn test_arc() -> Mayr {
        Mayr {
            tau_s: 1e-6,
            cooling_w: 100.0,
            g_min_s: 1e-9,
            g_max_s: 10.0,
            seed_s: 0.1,
            extinction_s: 1e-6,
            recovery_s: 1e-5,
            breakdown_v: 5000.0,
            outside_cooling_factor: 2.0,
            provenance: "synthetic unit test, not fitted".into(),
        }
    }
}
