//! Modified nodal DAE: C*x' + f(x,t) = 0. Ground is not an unknown.
use crate::{Result, config::*, models::*};
use nalgebra::{DMatrix, DVector};
use serde::Serialize;
use std::collections::BTreeMap;

pub const GROUND: usize = usize::MAX;
#[derive(Clone, Copy, Debug)]
pub enum Kind {
    Voltage,
    Current,
    Flux,
    LogConductance,
}
#[derive(Clone, Debug)]
pub enum Element {
    Resistor {
        a: usize,
        b: usize,
        r: f64,
    },
    Capacitor {
        a: usize,
        b: usize,
        c: f64,
    },
    Inductor {
        a: usize,
        b: usize,
        i: usize,
        l: f64,
        r: f64,
    },
    Mutual {
        i: usize,
        j: usize,
        m: f64,
    },
    Transformer {
        p: usize,
        s: usize,
        i: usize,
        ratio: f64,
    },
    Magnet {
        p: usize,
        psi: usize,
        law: Magnetization,
    },
    Source {
        p: usize,
        i: usize,
        supply: Supply,
    },
    Diode {
        a: usize,
        b: usize,
        ron: f64,
        roff: f64,
        vf: f64,
    },
}
#[derive(Clone, Debug)]
pub enum DeviceLaw {
    Prescribed { ron: f64, roff: f64, threshold: f64 },
    Mayr(Mayr),
}
#[derive(Clone, Debug)]
pub struct Device {
    pub name: String,
    pub a: usize,
    pub b: usize,
    pub q: Option<usize>,
    pub rotor: Option<Rotor>,
    pub law: DeviceLaw,
}
#[derive(Clone, Debug)]
pub struct DeviceState {
    pub active: bool,
    pub window: Option<u64>,
    pub recover_until: f64,
}
#[derive(Debug, Serialize)]
pub struct Ignition {
    pub device: String,
    pub time_s: f64,
    pub voltage_before_v: f64,
    pub cp_before_j: f64,
}
#[derive(Clone, Debug)]
pub enum Signal {
    Difference(usize, usize),
    Variable(usize),
    ResistorCurrent(usize, usize, f64),
    InputCurrent(usize),
}
impl Signal {
    pub fn value(&self, x: &DVector<f64>) -> f64 {
        match *self {
            Self::Difference(a, b) => voltage(x, a, b),
            Self::Variable(i) => x[i],
            Self::ResistorCurrent(a, b, r) => voltage(x, a, b) / r,
            Self::InputCurrent(i) => -x[i],
        }
    }
}

pub fn voltage(x: &DVector<f64>, a: usize, b: usize) -> f64 {
    node(x, a) - node(x, b)
}
fn node(x: &DVector<f64>, a: usize) -> f64 {
    if a == GROUND { 0.0 } else { x[a] }
}
fn add(m: &mut DMatrix<f64>, r: usize, c: usize, v: f64) {
    if r != GROUND && c != GROUND {
        m[(r, c)] += v;
    }
}
fn rhs_add(y: &mut DVector<f64>, r: usize, v: f64) {
    if r != GROUND {
        y[r] += v;
    }
}
fn passive(m: &mut DMatrix<f64>, a: usize, b: usize, g: f64) {
    add(m, a, a, g);
    add(m, b, b, g);
    add(m, a, b, -g);
    add(m, b, a, -g);
}
fn branch(m: &mut DMatrix<f64>, a: usize, b: usize, i: usize) {
    add(m, a, i, 1.0);
    add(m, b, i, -1.0);
}
fn nonlinear_current(
    f: &mut DVector<f64>,
    j: &mut DMatrix<f64>,
    a: usize,
    b: usize,
    current: f64,
    slope: f64,
) {
    rhs_add(f, a, current);
    rhs_add(f, b, -current);
    passive(j, a, b, slope);
}

pub struct Circuit {
    pub names: Vec<String>,
    pub kinds: Vec<Kind>,
    pub elements: Vec<(String, Element)>,
    pub devices: Vec<Device>,
    pub c: DMatrix<f64>,
    pub g: DMatrix<f64>,
    pub signals: BTreeMap<String, Signal>,
    pub nonlinear: bool,
}
#[derive(Default)]
pub struct Builder {
    pub names: Vec<String>,
    pub kinds: Vec<Kind>,
    pub elements: Vec<(String, Element)>,
    pub devices: Vec<Device>,
    pub signals: BTreeMap<String, Signal>,
}
impl Builder {
    pub fn unknown(&mut self, name: &str, kind: Kind) -> usize {
        let n = self.names.len();
        self.names.push(name.into());
        self.kinds.push(kind);
        n
    }
    pub fn node(&mut self, name: &str) -> usize {
        self.unknown(name, Kind::Voltage)
    }
    pub fn add(&mut self, name: &str, e: Element) {
        self.elements.push((name.into(), e));
    }
    pub fn cap(&mut self, name: &str, a: usize, b: usize, c: f64) {
        if c > 0.0 {
            self.add(name, Element::Capacitor { a, b, c });
        }
    }
    pub fn resistor(&mut self, name: &str, a: usize, b: usize, r: f64) {
        self.add(name, Element::Resistor { a, b, r });
    }
    pub fn inductor(&mut self, name: &str, a: usize, b: usize, l: f64, r: f64) -> usize {
        let i = self.unknown(&format!("i_{name}"), Kind::Current);
        self.add(name, Element::Inductor { a, b, i, l, r });
        i
    }
    pub fn finish(self) -> Circuit {
        let n = self.names.len();
        let mut c = DMatrix::zeros(n, n);
        let mut g = c.clone();
        let mut nonlinear = false;
        for (_, e) in &self.elements {
            match e {
                Element::Resistor { a, b, r } => passive(&mut g, *a, *b, 1.0 / r),
                Element::Capacitor { a, b, c: cap } => passive(&mut c, *a, *b, *cap),
                Element::Inductor { a, b, i, l, r } => {
                    branch(&mut g, *a, *b, *i);
                    add(&mut g, *i, *a, -1.0);
                    add(&mut g, *i, *b, 1.0);
                    g[(*i, *i)] += r;
                    c[(*i, *i)] += l;
                }
                Element::Mutual { i, j, m } => {
                    c[(*i, *j)] += m;
                    c[(*j, *i)] += m;
                }
                Element::Transformer { p, s, i, ratio } => {
                    add(&mut g, *s, *i, 1.0);
                    add(&mut g, *p, *i, -ratio);
                    add(&mut g, *i, *s, 1.0);
                    add(&mut g, *i, *p, -ratio);
                }
                Element::Magnet { p, psi, law } => {
                    c[(*psi, *psi)] = 1.0;
                    add(&mut g, *psi, *p, -1.0);
                    if let Magnetization::Linear { inductance_h, .. } = law {
                        add(&mut g, *p, *psi, 1.0 / inductance_h);
                    } else {
                        nonlinear = true;
                    }
                }
                Element::Source { p, i, .. } => {
                    branch(&mut g, *p, GROUND, *i);
                    add(&mut g, *i, *p, 1.0);
                }
                Element::Diode { .. } => nonlinear = true,
            }
        }
        for d in &self.devices {
            if let DeviceLaw::Mayr(m) = &d.law {
                c[(d.q.unwrap(), d.q.unwrap())] = m.tau_s;
                nonlinear = true;
            }
        }
        Circuit {
            names: self.names,
            kinds: self.kinds,
            elements: self.elements,
            devices: self.devices,
            c,
            g,
            signals: self.signals,
            nonlinear,
        }
    }
}

impl Circuit {
    pub fn from_config(cfg: &Config) -> Result<Self> {
        cfg.validate()?;
        for t in &cfg.transformers {
            if matches!(t.magnetization, Magnetization::Missing) {
                return Err(
                    "missing magnetization: inspect is allowed, integration/build is blocked"
                        .into(),
                );
            }
        }
        let mut b = Builder::default();
        let src = b.node("src");
        let si = b.unknown("i_grid_source", Kind::Current);
        b.add(
            "mains",
            Element::Source {
                p: src,
                i: si,
                supply: cfg.supply.clone(),
            },
        );
        b.signals.insert("input_a".into(), Signal::InputCurrent(si));
        let sr = &cfg.supply;
        let grid_bus = if sr.grid_r_ohm > 0.0 {
            let p = b.node("grid_bus");
            b.resistor("grid_resistance", src, p, sr.grid_r_ohm);
            p
        } else {
            src
        };
        let common = if sr.ballast_l_h > 0.0 {
            let p = b.node("primary_bus");
            b.inductor("ballast", grid_bus, p, sr.ballast_l_h, sr.ballast_r_ohm);
            p
        } else if sr.ballast_r_ohm > 0.0 {
            let p = b.node("primary_bus");
            b.resistor("ballast_resistance", grid_bus, p, sr.ballast_r_ohm);
            p
        } else {
            grid_bus
        };
        let mut outputs = Vec::new();
        for (idx, t) in cfg.transformers.iter().enumerate() {
            let n = idx + 1;
            let p = b.node(&format!("core{n}"));
            b.resistor(&format!("primary_winding{n}"), common, p, t.primary_r_ohm);
            b.signals.insert(
                format!("primary{n}_a"),
                Signal::ResistorCurrent(common, p, t.primary_r_ohm),
            );
            if let Some(r) = t.core_loss_r_primary_ohm {
                b.resistor(&format!("core_loss{n}"), p, GROUND, r);
            }
            let psi = b.unknown(&format!("linkage{n}"), Kind::Flux);
            b.add(
                &format!("magnet{n}"),
                Element::Magnet {
                    p,
                    psi,
                    law: t.magnetization.clone(),
                },
            );
            let sec = b.node(&format!("ideal_secondary{n}"));
            let it = b.unknown(&format!("i_ideal_transformer{n}"), Kind::Current);
            b.add(
                &format!("transformer{n}"),
                Element::Transformer {
                    p,
                    s: sec,
                    i: it,
                    ratio: t.ratio_at_to_primary * if idx == 0 { 1.0 } else { -1.0 },
                },
            );
            let raw = b.node(&format!("raw{n}"));
            let rrest =
                t.series_r_referred_at_ohm - t.ratio_at_to_primary.powi(2) * t.primary_r_ohm;
            let isec = b.inductor(
                &format!("leakage{n}"),
                sec,
                raw,
                t.leakage_referred_at_h,
                rrest,
            );
            b.signals
                .insert(format!("secondary{n}_a"), Signal::Variable(isec));
            b.cap(
                &format!("raw_parasitic{n}"),
                raw,
                GROUND,
                cfg.filter.each_source_node_to_ground_f,
            );
            let z = if let Some(d) = &cfg.doubler {
                let z = b.node(&format!("doubled{n}"));
                b.cap(&format!("cm{n}"), raw, z, d.cm_per_branch_f);
                let (a, bb) = if idx == 0 { (GROUND, z) } else { (z, GROUND) };
                b.add(
                    &format!("diode{n}"),
                    Element::Diode {
                        a,
                        b: bb,
                        ron: d.diode_on_ohm,
                        roff: d.diode_off_ohm,
                        vf: d.diode_forward_v,
                    },
                );
                b.cap(&format!("diode_cap{n}"), a, bb, d.diode_parallel_f);
                z
            } else {
                raw
            };
            b.cap(
                &format!("conditioned_parasitic{n}"),
                z,
                GROUND,
                cfg.filter.each_source_node_to_ground_f,
            );
            outputs.push(z);
        }
        b.cap(
            "filter_differential",
            outputs[0],
            outputs[1],
            cfg.filter.differential_f,
        );
        let mut ports = Vec::new();
        for (idx, &z) in outputs.iter().enumerate() {
            let p = if cfg.filter.per_line_r_ohm > 0.0 {
                let p = b.node(&format!("port{}", idx + 1));
                b.resistor(
                    &format!("filter_line{}", idx + 1),
                    z,
                    p,
                    cfg.filter.per_line_r_ohm,
                );
                p
            } else {
                z
            };
            b.cap(
                &format!("port_cap{}", idx + 1),
                p,
                GROUND,
                cfg.filter.each_tank_port_to_ground_f,
            );
            ports.push(p);
        }
        let (pa, pb) = (ports[0], ports[1]);
        let mid = b.node("primary_mid");
        let top = b.node("top");
        let rf = &cfg.rf;
        b.cap("tank", pa, mid, rf.cp_f);
        b.cap("primary_self", mid, pb, rf.primary_self_f);
        b.cap("gap_cap", pa, pb, rf.gap_parallel_f);
        let ip = b.inductor("rf_primary", mid, pb, rf.lp_h(), rf.primary_r_ohm);
        let is = b.inductor("rf_secondary", top, GROUND, rf.ls_h, rf.secondary_r_ohm);
        b.add(
            "rf_mutual",
            Element::Mutual {
                i: ip,
                j: is,
                m: rf.k * (rf.lp_h() * rf.ls_h).sqrt(),
            },
        );
        b.cap("secondary", top, GROUND, rf.cs_f);
        for (name, signal) in [
            ("vcp_v", Signal::Difference(pa, mid)),
            ("vgap_v", Signal::Difference(pa, pb)),
            ("vsec_v", Signal::Difference(top, GROUND)),
            ("iprf_a", Signal::Variable(ip)),
            ("isrf_a", Signal::Variable(is)),
        ] {
            b.signals.insert(name.into(), signal);
        }
        let gap_law = match &cfg.gap {
            Gap::Prescribed {
                on_ohm,
                off_ohm,
                breakdown_v,
                ..
            } => DeviceLaw::Prescribed {
                ron: *on_ohm,
                roff: *off_ohm,
                threshold: *breakdown_v,
            },
            Gap::Mayr { model } => DeviceLaw::Mayr(model.clone()),
        };
        let q = if matches!(gap_law, DeviceLaw::Mayr(_)) {
            Some(b.unknown("log_gap_g", Kind::LogConductance))
        } else {
            None
        };
        b.devices.push(Device {
            name: "gap".into(),
            a: pa,
            b: pb,
            q,
            rotor: Some(cfg.rotor.clone()),
            law: gap_law,
        });
        match &cfg.load {
            Load::Open => (),
            Load::FixedRc {
                resistance_ohm,
                extra_capacitance_f,
                ..
            } => {
                if let Some(r) = resistance_ohm {
                    b.resistor("output_load", top, GROUND, *r);
                }
                b.cap("output_load_cap", top, GROUND, *extra_capacitance_f);
            }
            Load::GroundedArc {
                model,
                extra_capacitance_f,
            } => {
                let q = b.unknown("log_output_arc_g", Kind::LogConductance);
                b.devices.push(Device {
                    name: "output_arc".into(),
                    a: top,
                    b: GROUND,
                    q: Some(q),
                    rotor: None,
                    law: DeviceLaw::Mayr(model.clone()),
                });
                b.cap("output_arc_cap", top, GROUND, *extra_capacitance_f);
            }
        }
        Ok(b.finish())
    }

    pub fn initial_state(&self) -> DVector<f64> {
        DVector::zeros(self.names.len())
    }
    pub fn initial_devices(&self) -> Vec<DeviceState> {
        self.devices
            .iter()
            .map(|_| DeviceState {
                active: false,
                window: None,
                recover_until: 0.0,
            })
            .collect()
    }
    pub fn values(&self, x: &DVector<f64>) -> BTreeMap<String, f64> {
        self.signals
            .iter()
            .map(|(s, v)| (s.clone(), v.value(x)))
            .collect()
    }

    pub fn evaluate(
        &self,
        t: f64,
        x: &DVector<f64>,
        states: &[DeviceState],
    ) -> Result<(DVector<f64>, DMatrix<f64>)> {
        if x.len() != self.names.len() || states.len() != self.devices.len() {
            return Err("device/state dimension mismatch".into());
        }
        let mut f = &self.g * x;
        let mut j = self.g.clone();
        for (_, e) in &self.elements {
            match e {
                Element::Source { i, supply, .. } => f[*i] -= supply.voltage(t),
                Element::Magnet { p, psi, law } if !matches!(law, Magnetization::Linear { .. }) => {
                    let (i, slope) = law.current_slope(x[*psi])?;
                    rhs_add(&mut f, *p, i);
                    add(&mut j, *p, *psi, slope);
                }
                Element::Diode {
                    a,
                    b,
                    ron,
                    roff,
                    vf,
                } => {
                    let v = voltage(x, *a, *b);
                    let (i, slope) = diode(v, *ron, *roff, *vf);
                    nonlinear_current(&mut f, &mut j, *a, *b, i, slope);
                }
                _ => (),
            }
        }
        for (d, s) in self.devices.iter().zip(states) {
            let v = voltage(x, d.a, d.b);
            match &d.law {
                DeviceLaw::Prescribed { ron, roff, .. } => nonlinear_current(
                    &mut f,
                    &mut j,
                    d.a,
                    d.b,
                    v / if s.active { *ron } else { *roff },
                    1.0 / if s.active { *ron } else { *roff },
                ),
                DeviceLaw::Mayr(m) => {
                    let q = d.q.unwrap();
                    let (g, dg) = m.conductance(x[q]);
                    nonlinear_current(&mut f, &mut j, d.a, d.b, v * g, g);
                    add(&mut j, d.a, q, v * dg);
                    add(&mut j, d.b, q, -v * dg);
                    let (rate, dq, dv) = m.rate_and_partials(x[q], v, s.active, s.window.is_some());
                    f[q] -= rate;
                    j[(q, q)] -= dq;
                    add(&mut j, q, d.a, -dv);
                    add(&mut j, q, d.b, dv);
                }
            }
        }
        if f.iter().chain(j.iter()).any(|v| !v.is_finite()) {
            return Err("nonfinite device evaluation".into());
        }
        Ok((f, j))
    }

    pub fn accepted_state_is_admissible(&self, x: &DVector<f64>) -> bool {
        x.iter().all(|v| v.is_finite())
            && self.devices.iter().all(|d| {
                if let DeviceLaw::Mayr(m) = &d.law {
                    let q = x[d.q.unwrap()];
                    q >= -1e-10 && q <= (m.g_max_s / m.g_min_s).ln() + 1e-10
                } else {
                    true
                }
            })
    }

    /// Updates only device states. Never resets electrical capacitor/inductor states.
    pub fn update_devices(
        &self,
        t: f64,
        x: &mut DVector<f64>,
        states: &mut [DeviceState],
        cp_f: f64,
    ) -> Vec<Ignition> {
        let mut events = Vec::new();
        for (d, s) in self.devices.iter().zip(states) {
            let w = d.rotor.as_ref().map_or(Some(0), |r| r.window(t + 1e-14));
            let v = voltage(x, d.a, d.b);
            match &d.law {
                DeviceLaw::Prescribed { threshold, .. } => {
                    if s.window != w {
                        s.active = false;
                    }
                    if w.is_some() && !s.active && v.abs() >= *threshold {
                        s.active = true;
                        events.push(self.ignition(d, t, v, x, cp_f));
                    }
                }
                DeviceLaw::Mayr(m) => {
                    let q = d.q.unwrap();
                    if s.active && m.conductance(x[q]).0 <= m.extinction_s {
                        s.active = false;
                        s.recover_until = t + m.recovery_s;
                    }
                    if !s.active && w.is_some() && t >= s.recover_until && v.abs() >= m.breakdown_v
                    {
                        s.active = true;
                        x[q] = (m.seed_s / m.g_min_s).ln();
                        events.push(self.ignition(d, t, v, x, cp_f));
                    }
                }
            }
            s.window = w;
        }
        events
    }
    fn ignition(&self, d: &Device, t: f64, v: f64, x: &DVector<f64>, cp: f64) -> Ignition {
        let vc = self.signals.get("vcp_v").map_or(0.0, |s| s.value(x));
        Ignition {
            device: d.name.clone(),
            time_s: t,
            voltage_before_v: v,
            cp_before_j: 0.5 * cp * vc * vc,
        }
    }
    pub fn crossing(
        &self,
        t: f64,
        old: &DVector<f64>,
        new: &DVector<f64>,
        states: &[DeviceState],
    ) -> bool {
        self.devices.iter().zip(states).any(|(d, s)| {
            if s.active {
                if let DeviceLaw::Mayr(m) = &d.law {
                    let q = d.q.unwrap();
                    return m.conductance(old[q]).0 > m.extinction_s
                        && m.conductance(new[q]).0 <= m.extinction_s;
                }
                return false;
            }
            let threshold = match &d.law {
                DeviceLaw::Prescribed { threshold, .. } => *threshold,
                DeviceLaw::Mayr(m) => m.breakdown_v,
            };
            s.window.is_some()
                && t >= s.recover_until
                && voltage(old, d.a, d.b).abs() < threshold
                && voltage(new, d.a, d.b).abs() >= threshold
        })
    }
    pub fn energy(&self, x: &DVector<f64>) -> Result<f64> {
        let mut w = 0.0;
        for (_, e) in &self.elements {
            w += match e {
                Element::Capacitor { a, b, c } => 0.5 * c * voltage(x, *a, *b).powi(2),
                Element::Inductor { i, l, .. } => 0.5 * l * x[*i] * x[*i],
                Element::Mutual { i, j, m } => m * x[*i] * x[*j],
                Element::Magnet { psi, law, .. } => law.energy(x[*psi])?,
                _ => 0.0,
            };
        }
        Ok(w)
    }
    pub fn powers(
        &self,
        t: f64,
        x: &DVector<f64>,
        states: &[DeviceState],
    ) -> BTreeMap<String, f64> {
        let mut p = BTreeMap::new();
        for (name, e) in &self.elements {
            let value = match e {
                Element::Resistor { a, b, r } => voltage(x, *a, *b).powi(2) / r,
                Element::Inductor { i, r, .. } => r * x[*i] * x[*i],
                Element::Source { i, supply, .. } => {
                    p.insert("input_w".into(), -supply.voltage(t) * x[*i]);
                    continue;
                }
                Element::Diode {
                    a,
                    b,
                    ron,
                    roff,
                    vf,
                } => {
                    let v = voltage(x, *a, *b);
                    v * diode(v, *ron, *roff, *vf).0
                }
                _ => continue,
            };
            p.insert(name.clone(), value);
        }
        for (d, s) in self.devices.iter().zip(states) {
            let g = match &d.law {
                DeviceLaw::Prescribed { ron, roff, .. } => {
                    1.0 / if s.active { *ron } else { *roff }
                }
                DeviceLaw::Mayr(m) => m.conductance(x[d.q.unwrap()]).0,
            };
            p.insert(d.name.clone(), g * voltage(x, d.a, d.b).powi(2));
        }
        p
    }
}

/// Continuous piecewise-linear diode; includes reverse leakage, no avalanche/recovery.
pub fn diode(v: f64, ron: f64, roff: f64, vf: f64) -> (f64, f64) {
    if v <= vf {
        (v / roff, 1.0 / roff)
    } else {
        (vf / roff + (v - vf) / ron, 1.0 / ron)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    fn cfg() -> Config {
        Config::parse(include_str!("../examples/baseline-direct.json")).unwrap()
    }
    #[test]
    fn source_windings_are_additive_with_grounded_midpoint() {
        let c = Circuit::from_config(&cfg()).unwrap();
        let ratios: Vec<_> = c
            .elements
            .iter()
            .filter_map(|(_, e)| {
                if let Element::Transformer { ratio, .. } = e {
                    Some(*ratio)
                } else {
                    None
                }
            })
            .collect();
        assert!(ratios[0] > 0.0 && ratios[1] < 0.0);
    }
    #[test]
    fn missing_core_model_is_not_replaced_silently() {
        let mut c = cfg();
        c.transformers[0].magnetization = Magnetization::Missing;
        assert!(Circuit::from_config(&c).is_err());
    }
    #[test]
    fn zero_state_has_zero_energy_and_source_power() {
        let c = Circuit::from_config(&cfg()).unwrap();
        let x = c.initial_state();
        assert_eq!(c.energy(&x).unwrap(), 0.0);
        assert_eq!(c.powers(0.0, &x, &c.initial_devices())["input_w"], 0.0);
    }
    #[test]
    fn diode_is_continuous_passive_and_has_correct_derivative() {
        for v in [-10.0, 0.0, 0.7, 1.0] {
            let (i, g) = diode(v, 2.0, 1e9, 0.7);
            assert!(i * v >= 0.0);
            if v != 0.7 {
                let num =
                    (diode(v + 1e-6, 2.0, 1e9, 0.7).0 - diode(v - 1e-6, 2.0, 1e9, 0.7).0) / 2e-6;
                assert!((num - g).abs() < 1e-9);
            }
        }
    }
    #[test]
    fn analytical_jacobian_matches_finite_differences() {
        let mut cfg = cfg();
        cfg.transformers[0].magnetization = Magnetization::FluxCurrent {
            points_vs_a: vec![
                [-1.0, -10.0],
                [-0.1, -0.5],
                [0.0, 0.0],
                [0.1, 0.5],
                [1.0, 10.0],
            ],
            provenance: "synthetic Jacobian test only".into(),
        };
        cfg.gap = Gap::Mayr {
            model: crate::models::tests::test_arc(),
        };
        let c = Circuit::from_config(&cfg).unwrap();
        let mut x = c.initial_state();
        for (i, k) in c.kinds.iter().enumerate() {
            x[i] = match k {
                Kind::Voltage => 10.0,
                Kind::Current => 0.03,
                Kind::Flux => 0.001,
                Kind::LogConductance => 5.0,
            };
        }
        let mut states = c.initial_devices();
        states[0].active = true;
        states[0].window = Some(0);
        let (_, j) = c.evaluate(0.0, &x, &states).unwrap();
        for col in 0..x.len() {
            let mut a = x.clone();
            let mut b = x.clone();
            let h = 1e-6;
            a[col] += h;
            b[col] -= h;
            let num = (c.evaluate(0.0, &a, &states).unwrap().0
                - c.evaluate(0.0, &b, &states).unwrap().0)
                / (2.0 * h);
            for row in 0..x.len() {
                assert!(
                    (num[row] - j[(row, col)]).abs() < 1e-5 * (1.0 + j[(row, col)].abs()),
                    "{row},{col}"
                );
            }
        }
    }
    #[test]
    fn mutual_energy_is_present() {
        let mut b = Builder::default();
        let a = b.node("a");
        let i = b.inductor("a", a, GROUND, 2.0, 0.0);
        let j = b.inductor("b", a, GROUND, 3.0, 0.0);
        b.add("mutual", Element::Mutual { i, j, m: 0.5 });
        let c = b.finish();
        let mut x = c.initial_state();
        x[i] = 1.0;
        x[j] = 2.0;
        assert_eq!(c.energy(&x).unwrap(), 8.0);
    }

    #[test]
    fn gap_ignition_and_geometric_exit_do_not_reset_electrical_energy() {
        let mut cfg = cfg();
        cfg.gap = Gap::Mayr {
            model: crate::models::tests::test_arc(),
        };
        let c = Circuit::from_config(&cfg).unwrap();
        let mut x = c.initial_state();
        let mut states = c.initial_devices();
        x[c.devices[0].a] = 6000.0;
        let before = c.energy(&x).unwrap();
        let events = c.update_devices(
            cfg.rotor.first_presentation_s + 1e-6,
            &mut x,
            &mut states,
            cfg.rf.cp_f,
        );
        assert_eq!(events.len(), 1);
        assert!(states[0].active);
        assert_eq!(c.energy(&x).unwrap(), before);
        c.update_devices(
            cfg.rotor.first_presentation_s + cfg.rotor.width() + 1e-6,
            &mut x,
            &mut states,
            cfg.rf.cp_f,
        );
        assert!(
            states[0].active,
            "rotor separation must not forcibly quench a Mayr channel"
        );
        assert_eq!(states[0].window, None);
        assert_eq!(c.energy(&x).unwrap(), before);
    }

    #[test]
    fn prescribed_gap_respects_breakdown_and_window() {
        let cfg = cfg();
        let c = Circuit::from_config(&cfg).unwrap();
        let mut x = c.initial_state();
        let mut states = c.initial_devices();
        let t = cfg.rotor.first_presentation_s + 1e-6;
        assert!(
            c.update_devices(t, &mut x, &mut states, cfg.rf.cp_f)
                .is_empty()
        );
        x[c.devices[0].a] = 6000.0;
        assert_eq!(
            c.update_devices(t, &mut x, &mut states, cfg.rf.cp_f).len(),
            1
        );
        c.update_devices(t + cfg.rotor.width(), &mut x, &mut states, cfg.rf.cp_f);
        assert!(!states[0].active);
        assert_eq!(x[c.devices[0].a], 6000.0);
    }

    #[test]
    fn coupled_rlc_instantaneous_energy_balance() {
        let mut b = Builder::default();
        let a = b.node("a");
        let z = b.node("z");
        b.cap("ca", a, GROUND, 2.0);
        b.cap("cz", z, GROUND, 3.0);
        b.resistor("load", z, GROUND, 7.0);
        let i = b.inductor("la", a, GROUND, 4.0, 0.3);
        let j = b.inductor("lz", z, GROUND, 5.0, 0.7);
        b.add("m", Element::Mutual { i, j, m: 1.0 });
        let c = b.finish();
        let x = DVector::from_vec(vec![1.1, -0.7, 0.3, -0.4]);
        let (f, _) = c.evaluate(0.0, &x, &[]).unwrap();
        let dx = c.c.clone().lu().solve(&(-f)).unwrap();
        let derivative = x.dot(&(&c.c * &dx));
        let loss: f64 = c.powers(0.0, &x, &[]).values().sum();
        assert!((derivative + loss).abs() < 1e-14);
    }

    #[test]
    fn ballast_and_grid_losses_are_separate() {
        let mut cfg = cfg();
        cfg.supply.ballast_l_h = 0.05;
        cfg.supply.ballast_r_ohm = 0.2;
        let c = Circuit::from_config(&cfg).unwrap();
        let p = c.powers(0.0, &c.initial_state(), &c.initial_devices());
        assert!(p.contains_key("ballast"));
        assert!(p.contains_key("grid_resistance"));
    }

    #[test]
    fn doubler_and_output_arc_are_explicit_optional_elements() {
        let mut cfg = cfg();
        cfg.doubler = Some(Doubler {
            cm_per_branch_f: 0.5e-6,
            diode_forward_v: 0.7,
            diode_on_ohm: 1.0,
            diode_off_ohm: 1e9,
            diode_parallel_f: 1e-12,
            provenance: "synthetic structure test".into(),
        });
        cfg.load = Load::GroundedArc {
            model: crate::models::tests::test_arc(),
            extra_capacitance_f: 1e-12,
        };
        let c = Circuit::from_config(&cfg).unwrap();
        assert_eq!(c.devices.len(), 2);
        assert_eq!(
            c.elements
                .iter()
                .filter(|(_, e)| matches!(e, Element::Diode { .. }))
                .count(),
            2
        );
        assert!(c.nonlinear);
    }
}
