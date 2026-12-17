use crate::{Result, circuit::*, config::Rating};
use nalgebra::DVector;
use serde::Serialize;
use std::collections::BTreeMap;
use std::io::Read;

#[derive(Default, Debug, Serialize)]
pub struct SignalMetric {
    pub rms: f64,
    pub peak_abs: f64,
    pub min: f64,
    pub max: f64,
    #[serde(skip)]
    square_integral: f64,
    #[serde(skip)]
    initialized: bool,
}
impl SignalMetric {
    pub fn add(&mut self, dt: f64, a: f64, b: f64) {
        self.square_integral += dt * (a * a + a * b + b * b) / 3.0;
        self.peak_abs = self.peak_abs.max(a.abs()).max(b.abs());
        if !self.initialized {
            self.min = a.min(b);
            self.max = a.max(b);
            self.initialized = true;
        } else {
            self.min = self.min.min(a).min(b);
            self.max = self.max.max(a).max(b);
        }
    }
    fn finish(&mut self, span: f64) {
        self.rms = (self.square_integral / span).max(0.0).sqrt();
    }
}

#[derive(Debug, Serialize)]
pub struct RatingCheck {
    pub signal: String,
    pub supplied_rms_a: Option<f64>,
    pub supplied_peak_a: Option<f64>,
    pub result: String,
    pub provenance: String,
}
#[derive(Default, Debug, Serialize)]
pub struct Metrics {
    pub observation_start_s: f64,
    pub observation_end_s: f64,
    pub observation_span_s: f64,
    pub signals: BTreeMap<String, SignalMetric>,
    pub average_power_w: BTreeMap<String, f64>,
    pub initial_stored_j: f64,
    pub final_stored_j: f64,
    pub energy_residual_j: f64,
    pub energy_residual_relative: Option<f64>,
    pub input_apparent_va: f64,
    pub input_power_factor: Option<f64>,
    pub input_crest_factor: Option<f64>,
    pub current_rating_checks: Vec<RatingCheck>,
    pub current_limit_status: String,
    #[serde(skip)]
    energy_start: Option<f64>,
    #[serde(skip)]
    power_integrals: BTreeMap<String, f64>,
}
impl Metrics {
    pub fn new(start: f64, end: f64) -> Self {
        Self {
            observation_start_s: start,
            observation_end_s: end,
            ..Self::default()
        }
    }
    pub fn observe(
        &mut self,
        c: &Circuit,
        t0: f64,
        x0: &DVector<f64>,
        t1: f64,
        x1: &DVector<f64>,
        states: &[DeviceState],
    ) -> Result<()> {
        if t1 <= self.observation_start_s {
            return Ok(());
        }
        // The integrator lands exactly on the observation boundary; never mix warm-up with the window.
        if t0 < self.observation_start_s - 1e-13 {
            return Err("observer segment straddles observation start".into());
        }
        let dt = t1 - t0;
        if self.energy_start.is_none() {
            self.energy_start = Some(c.energy(x0)?);
        }
        self.final_stored_j = c.energy(x1)?;
        self.observation_span_s += dt;
        let a = c.values(x0);
        let b = c.values(x1);
        for (name, va) in a {
            self.signals
                .entry(name.clone())
                .or_default()
                .add(dt, va, b[&name]);
        }
        let mut p0 = c.powers(t0, x0, states);
        let p1 = c.powers(t1, x1, states);
        // RMS supply voltage for true PF, including a configured startup ramp if present.
        let supply = c.elements.iter().find_map(|(_, e)| {
            if let Element::Source { supply, .. } = e {
                Some(supply)
            } else {
                None
            }
        });
        if let Some(s) = supply {
            self.signals.entry("source_v".into()).or_default().add(
                dt,
                s.voltage(t0),
                s.voltage(t1),
            );
        }
        for (name, pa) in &mut p0 {
            *self.power_integrals.entry(name.clone()).or_default() += 0.5 * dt * (*pa + p1[name]);
        }
        Ok(())
    }
    pub fn finish(&mut self, ratings: &[Rating]) -> Result<()> {
        if self.observation_span_s <= 0.0 {
            return Err("empty observation window".into());
        }
        self.initial_stored_j = self.energy_start.ok_or("no energy observation")?;
        for m in self.signals.values_mut() {
            m.finish(self.observation_span_s);
        }
        self.average_power_w = self
            .power_integrals
            .iter()
            .map(|(k, v)| (k.clone(), v / self.observation_span_s))
            .collect();
        let input = *self.power_integrals.get("input_w").unwrap_or(&0.0);
        let loss: f64 = self
            .power_integrals
            .iter()
            .filter(|(k, _)| k.as_str() != "input_w")
            .map(|(_, v)| v)
            .sum();
        self.energy_residual_j = input - loss - (self.final_stored_j - self.initial_stored_j);
        let scale = input
            .abs()
            .max(loss.abs())
            .max((self.final_stored_j - self.initial_stored_j).abs());
        self.energy_residual_relative = if scale > 0.0 {
            Some(self.energy_residual_j / scale)
        } else {
            None
        };
        if let (Some(v), Some(i)) = (self.signals.get("source_v"), self.signals.get("input_a")) {
            self.input_apparent_va = v.rms * i.rms;
            self.input_power_factor = if self.input_apparent_va > 0.0 {
                Some(input / self.observation_span_s / self.input_apparent_va)
            } else {
                None
            };
            self.input_crest_factor = if i.rms > 0.0 {
                Some(i.peak_abs / i.rms)
            } else {
                None
            };
        }
        for rating in ratings {
            let m = self
                .signals
                .get(&rating.signal)
                .ok_or("rating signal not collected")?;
            let result = if self.observation_end_s > rating.applicable_duration_s {
                "duration_outside_supplied_rating"
            } else if rating.rms_a.is_some_and(|r| m.rms > r)
                || rating.peak_a.is_some_and(|r| m.peak_abs > r)
            {
                "exceeds_supplied_rating"
            } else {
                "within_supplied_electrical_rating_not_safety_approval"
            };
            self.current_rating_checks.push(RatingCheck {
                signal: rating.signal.clone(),
                supplied_rms_a: rating.rms_a,
                supplied_peak_a: rating.peak_a,
                result: result.into(),
                provenance: rating.provenance.clone(),
            });
        }
        self.current_limit_status = if ratings.is_empty() {
            "undetermined_no_ratings_supplied"
        } else {
            "partial_comparison_only_thermal_insulation_and_protection_not_qualified"
        }
        .into();
        Ok(())
    }
}

/// Offline comparison only. Parsing files never launches a solver.
pub struct Trace {
    pub times: Vec<f64>,
    pub columns: BTreeMap<String, Vec<f64>>,
}
impl Trace {
    /// Explicitly requested comparison window only; never extrapolate missing samples.
    pub fn window(&self, start: f64, end: f64) -> Result<Self> {
        if !start.is_finite()
            || !end.is_finite()
            || start >= end
            || start < self.times[0]
            || end > *self.times.last().unwrap()
        {
            return Err("comparison window outside recorded data".into());
        }
        let mut times = vec![start];
        times.extend(
            self.times
                .iter()
                .copied()
                .filter(|t| *t > start && *t < end),
        );
        times.push(end);
        let columns = self
            .columns
            .keys()
            .map(|name| {
                (
                    name.clone(),
                    times.iter().map(|t| self.at(name, *t)).collect(),
                )
            })
            .collect();
        Ok(Self { times, columns })
    }
    pub fn read(reader: impl Read) -> Result<Self> {
        let mut csv = csv::Reader::from_reader(reader);
        let headers = csv.headers().map_err(|e| e.to_string())?.clone();
        if headers.get(0) != Some("time_s") || headers.len() < 2 {
            return Err("CSV needs time_s followed by named signals".into());
        }
        let mut columns = BTreeMap::new();
        for name in headers.iter().skip(1) {
            if name.is_empty() || columns.insert(name.into(), Vec::new()).is_some() {
                return Err("empty/duplicate CSV signal".into());
            }
        }
        let mut times = Vec::new();
        for row in csv.records() {
            let row = row.map_err(|e| e.to_string())?;
            let values: Vec<f64> = row
                .iter()
                .map(|s| s.parse::<f64>().map_err(|e| e.to_string()))
                .collect::<Result<_>>()?;
            if values.iter().any(|v| !v.is_finite()) || values.len() != headers.len() {
                return Err("nonfinite/ragged trace".into());
            }
            if times.last().is_some_and(|&t| values[0] <= t) {
                return Err("CSV times must be strictly increasing".into());
            }
            times.push(values[0]);
            for (name, &v) in headers.iter().skip(1).zip(values.iter().skip(1)) {
                columns.get_mut(name).unwrap().push(v);
            }
        }
        if times.len() < 2 {
            return Err("trace needs at least two samples".into());
        }
        Ok(Self { times, columns })
    }
    fn at(&self, name: &str, t: f64) -> f64 {
        let j = self
            .times
            .partition_point(|v| *v < t)
            .clamp(1, self.times.len() - 1);
        let weight = (t - self.times[j - 1]) / (self.times[j] - self.times[j - 1]);
        self.columns[name][j - 1] + weight * (self.columns[name][j] - self.columns[name][j - 1])
    }
}
#[derive(Serialize)]
pub struct Comparison {
    pub signal: String,
    pub reference_peak: f64,
    pub max_abs_difference: f64,
    pub time_weighted_rmse: f64,
    pub rmse_over_reference_peak: Option<f64>,
}
pub fn compare(a: &Trace, b: &Trace) -> Result<Vec<Comparison>> {
    if (a.times[0] - b.times[0]).abs() > 1e-12
        || (a.times.last().unwrap() - b.times.last().unwrap()).abs() > 1e-12
    {
        return Err("trace windows differ; truncation/extrapolation refused".into());
    }
    let mut times = a.times.clone();
    times.extend_from_slice(&b.times);
    times.sort_by(f64::total_cmp);
    times.dedup();
    let mut report = Vec::new();
    for name in a.columns.keys().filter(|k| b.columns.contains_key(*k)) {
        let mut integral = 0.0;
        let mut max = 0.0_f64;
        for w in times.windows(2) {
            let ea = a.at(name, w[0]) - b.at(name, w[0]);
            let eb = a.at(name, w[1]) - b.at(name, w[1]);
            integral += (w[1] - w[0]) * (ea * ea + ea * eb + eb * eb) / 3.0;
            max = max.max(ea.abs()).max(eb.abs());
        }
        let rms = (integral / (times[times.len() - 1] - times[0])).sqrt();
        let peak = b.columns[name].iter().fold(0.0_f64, |p, v| p.max(v.abs()));
        report.push(Comparison {
            signal: name.clone(),
            reference_peak: peak,
            max_abs_difference: max,
            time_weighted_rmse: rms,
            rmse_over_reference_peak: if peak > 0.0 { Some(rms / peak) } else { None },
        });
    }
    if report.is_empty() {
        return Err("no common signals".into());
    }
    Ok(report)
}

/// Optical profile diagnostic, NOT a prediction from electrical energy.
/// x is a calibrated spatial coordinate; baseline and saturation status are supplied explicitly.
pub fn optical_fwhm(profile: &[[f64; 2]], baseline: f64, saturated: bool) -> Result<f64> {
    if saturated
        || !baseline.is_finite()
        || profile.len() < 8
        || profile.iter().flatten().any(|v| !v.is_finite())
        || profile.windows(2).any(|w| w[1][0] <= w[0][0])
    {
        return Err("invalid, saturated or undersampled optical profile".into());
    }
    let peak = profile
        .iter()
        .enumerate()
        .max_by(|a, b| a.1[1].total_cmp(&b.1[1]))
        .unwrap()
        .0;
    let half = baseline + (profile[peak][1] - baseline) / 2.0;
    if profile[peak][1] <= baseline {
        return Err("no signal above baseline".into());
    }
    let left = (0..peak)
        .rev()
        .find(|&i| profile[i][1] <= half)
        .ok_or("left half-maximum crossing missing")?;
    let right = (peak + 1..profile.len())
        .find(|&i| profile[i][1] <= half)
        .ok_or("right half-maximum crossing missing")?;
    if right - left < 6 {
        return Err("fewer than six sample intervals across FWHM; resolution insufficient".into());
    }
    let cross = |a: [f64; 2], b: [f64; 2]| a[0] + (half - a[1]) * (b[0] - a[0]) / (b[1] - a[1]);
    Ok(cross(profile[right - 1], profile[right]) - cross(profile[left], profile[left + 1]))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn rms_is_not_mean_or_arithmetic_sum() {
        let mut m = SignalMetric::default();
        m.add(1.0, -1.0, 1.0);
        m.finish(1.0);
        assert!((m.rms - 1.0 / 3.0_f64.sqrt()).abs() < 1e-15);
    }
    #[test]
    fn identical_traces_on_different_grids_compare_equal() {
        let a = Trace::read("time_s,v\n0,0\n1,2\n".as_bytes()).unwrap();
        let b = Trace::read("time_s,v\n0,0\n0.5,1\n1,2\n".as_bytes()).unwrap();
        assert_eq!(compare(&a, &b).unwrap()[0].max_abs_difference, 0.0);
    }
    #[test]
    fn malformed_traces_are_rejected() {
        for text in [
            "time_s,v\n0,NaN\n1,1\n",
            "time_s,v\n1,0\n0,1\n",
            "time_s,v,v\n0,0,0\n1,1,1\n",
        ] {
            assert!(Trace::read(text.as_bytes()).is_err());
        }
    }
    #[test]
    fn comparison_refuses_different_windows() {
        let a = Trace::read("time_s,v\n0,0\n1,1\n".as_bytes()).unwrap();
        let b = Trace::read("time_s,v\n0,0\n2,2\n".as_bytes()).unwrap();
        assert!(compare(&a, &b).is_err());
    }
    #[test]
    fn optical_width_of_synthetic_gaussian() {
        let p: Vec<_> = (0..101)
            .map(|i| {
                let x = (i as f64 - 50.0) / 10.0;
                [x, (-x * x / 2.0).exp()]
            })
            .collect();
        let w = optical_fwhm(&p, 0.0, false).unwrap();
        assert!((w - 2.0 * (2.0 * 2.0_f64.ln()).sqrt()).abs() < 0.003);
        assert!(optical_fwhm(&p, 0.0, true).is_err());
    }

    #[test]
    fn ratings_are_optional_and_do_not_impose_eleven_amperes() {
        let mut m = Metrics {
            observation_span_s: 1.0,
            observation_end_s: 1.0,
            energy_start: Some(0.0),
            ..Metrics::default()
        };
        m.signals
            .entry("input_a".into())
            .or_default()
            .add(1.0, 20.0, 20.0);
        m.finish(&[]).unwrap();
        assert_eq!(m.signals["input_a"].rms, 20.0);
        assert!(m.current_limit_status.starts_with("undetermined"));
    }

    #[test]
    fn supplied_ratings_check_peak_and_duration_separately() {
        let make = || {
            let mut m = Metrics {
                observation_span_s: 1.0,
                observation_end_s: 2.0,
                energy_start: Some(0.0),
                ..Metrics::default()
            };
            m.signals
                .entry("input_a".into())
                .or_default()
                .add(1.0, 4.0, 4.0);
            m
        };
        let mut m = make();
        let mut r = Rating {
            signal: "input_a".into(),
            rms_a: Some(30.0),
            peak_a: Some(3.0),
            applicable_duration_s: 3.0,
            provenance: "synthetic rating".into(),
        };
        m.finish(&[r.clone()]).unwrap();
        assert_eq!(m.current_rating_checks[0].result, "exceeds_supplied_rating");
        let mut m = make();
        r.applicable_duration_s = 0.5;
        m.finish(&[r]).unwrap();
        assert_eq!(
            m.current_rating_checks[0].result,
            "duration_outside_supplied_rating"
        );
    }

    #[test]
    fn explicit_comparison_window_has_interpolated_boundaries_but_no_extrapolation() {
        let a = Trace::read("time_s,v\n0,0\n1,2\n".as_bytes()).unwrap();
        let b = Trace::read("time_s,v\n0.1,0.2\n1.1,2.2\n".as_bytes()).unwrap();
        assert!(compare(&a, &b).is_err());
        let aw = a.window(0.2, 0.9).unwrap();
        let bw = b.window(0.2, 0.9).unwrap();
        assert!(compare(&aw, &bw).unwrap()[0].max_abs_difference < 1e-14);
        assert!(a.window(-0.1, 0.9).is_err());
    }
}
