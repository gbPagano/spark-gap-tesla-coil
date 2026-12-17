//! Independent reference netlist export. Never invokes ngspice.
use crate::{Result, circuit::*, config::Config, models::Magnetization};
use std::fmt::Write;

pub fn export(cfg: &Config) -> Result<String> {
    let c = Circuit::from_config(cfg)?;
    // Refuse silently different ignition/extinction physics in the reference engine.
    if c.devices
        .iter()
        .any(|d| !matches!(d.law, DeviceLaw::Prescribed { threshold: 0.0, .. }))
    {
        return Err("SPICE export supports only prescribed zero-threshold switches; use a separate explicit reference configuration, not the physical candidate".into());
    }
    if c.elements.iter().any(|(_, e)| {
        matches!(
            e,
            Element::Magnet {
                law: Magnetization::FluxCurrent { .. },
                ..
            }
        )
    }) {
        return Err("SPICE export of nonlinear flux tables is not implemented; refusing linear substitution".into());
    }
    let node = |i: usize| {
        if i == GROUND {
            "0".into()
        } else {
            format!("n{i}")
        }
    };
    let mut text = String::from(
        "Rust SGTC independent reference: conditional circuit, not plasma or safety validation\n",
    );
    for warning in cfg.warnings() {
        writeln!(text, "* {}", warning.replace(['\n', '\r'], " ")).unwrap();
    }
    writeln!(text,"* Switch edges: 1 fs in SPICE versus ideal transitions in native code.\n* Zero initial stored energy; all source and ballast elements retained.").unwrap();
    let inductors: std::collections::HashMap<_, _> = c
        .elements
        .iter()
        .enumerate()
        .filter_map(|(k, (_, e))| {
            if let Element::Inductor { i, l, .. } = e {
                Some((*i, (k, *l)))
            } else {
                None
            }
        })
        .collect();
    let mut source_id = String::new();
    for (k, (name, e)) in c.elements.iter().enumerate() {
        writeln!(text, "* {name}").unwrap();
        match e {
            Element::Resistor{a,b,r}=>writeln!(text,"R{k} {} {} {r:.17e}",node(*a),node(*b)).unwrap(),
            Element::Capacitor{a,b,c}=>writeln!(text,"C{k} {} {} {c:.17e} ic=0",node(*a),node(*b)).unwrap(),
            Element::Inductor{a,b,l,r,..}=>{
                if *r>0.0{writeln!(text,"Rw{k} {} coil{k} {r:.17e}\nL{k} coil{k} {} {l:.17e} ic=0",node(*a),node(*b)).unwrap();}
                else{writeln!(text,"L{k} {} {} {l:.17e} ic=0",node(*a),node(*b)).unwrap();}
            },
            Element::Mutual{i,j,m}=>{let(a,l1)=inductors[i];let(b,l2)=inductors[j];if *m!=0.0{writeln!(text,"K{k} L{a} L{b} {:.17e}",m/(l1*l2).sqrt()).unwrap();}},
            Element::Transformer{p,s,ratio,..}=>writeln!(text,"E{k} {} 0 {} 0 {ratio:.17e}\nF{k} {} 0 E{k} {:.17e}",node(*s),node(*p),node(*p),-ratio).unwrap(),
            Element::Magnet{p,law:Magnetization::Linear{inductance_h,..},..}=>writeln!(text,"Lm{k} {} 0 {inductance_h:.17e} ic=0",node(*p)).unwrap(),
            Element::Magnet{..}=>return Err("unsupported magnetic model".into()),
            Element::Source{p,supply,..}=>{
                source_id=format!("B{k}");let amplitude=2.0_f64.sqrt()*supply.rms_v;let omega=std::f64::consts::TAU*supply.frequency_hz;
                let ramp=if supply.startup_ramp_s>0.0{format!("min(time/{:.17e},1)",supply.startup_ramp_s)}else{"1".into()};
                writeln!(text,"B{k} {} 0 V={{ {amplitude:.17e}*{ramp}*sin({omega:.17e}*time+{:.17e}) }}",node(*p),supply.phase_deg.to_radians()).unwrap();
            },
            Element::Diode{a,b,ron,roff,vf}=>writeln!(text,"Bdiode{k} {} {} I={{ (v({},{})<={vf:.17e}) ? v({},{})/{roff:.17e} : {vf:.17e}/{roff:.17e}+(v({},{})-{vf:.17e})/{ron:.17e} }}",node(*a),node(*b),node(*a),node(*b),node(*a),node(*b),node(*a),node(*b)).unwrap(),
        }
    }
    for (k, d) in c.devices.iter().enumerate() {
        let DeviceLaw::Prescribed { ron, roff, .. } = d.law else {
            unreachable!()
        };
        let rotor = d.rotor.as_ref().ok_or("reference switch needs rotor")?;
        writeln!(text,"Vclock{k} clock{k} 0 PULSE(0 1 {:.17e} 1e-15 1e-15 {:.17e} {:.17e})\nBgap{k} {} {} I={{v({},{})*({:.17e}+v(clock{k})*({:.17e}-{:.17e}))}}",rotor.first_presentation_s,rotor.width(),1.0/rotor.rate(),node(d.a),node(d.b),node(d.a),node(d.b),1.0/roff,1.0/ron,1.0/roff).unwrap();
    }
    let mut expressions = Vec::new();
    for (name, signal) in &c.signals {
        let expression = match signal {
            Signal::Difference(a, b) => format!("v({},{})", node(*a), node(*b)),
            Signal::InputCurrent(_) => format!("-i({source_id})"),
            Signal::Variable(i) => format!("i(L{})", inductors[i].0),
            Signal::ResistorCurrent(a, b, r) => format!("v({},{})/{r:.17e}", node(*a), node(*b)),
        };
        expressions.push((name, expression));
    }
    writeln!(text,".options method=trap reltol={:.17e} abstol={:.17e}\n.control\nset wr_singlescale\nset wr_vecnames\nset numdgt=17\ntran {:.17e} {:.17e} 0 {:.17e} uic",cfg.numerics.relative_tolerance,cfg.numerics.current_abs_a,cfg.numerics.max_step_s,cfg.numerics.duration_s,cfg.numerics.max_step_s).unwrap();
    for (name, expression) in &expressions {
        writeln!(text, "let {name}={expression}").unwrap();
    }
    writeln!(
        text,
        "wrdata reference.dat {}\nquit\n.endc\n.end",
        expressions
            .iter()
            .map(|(s, _)| s.as_str())
            .collect::<Vec<_>>()
            .join(" ")
    )
    .unwrap();
    Ok(text)
}

#[cfg(test)]
mod tests {
    use super::*;
    fn cfg() -> Config {
        Config::parse(include_str!("../examples/baseline-direct.json")).unwrap()
    }
    #[test]
    fn refuses_unsupported_reference_physics() {
        assert!(export(&cfg()).is_err());
    }
    #[test]
    fn exports_full_linear_circuit_without_executing() {
        let mut c = cfg();
        if let crate::config::Gap::Prescribed { breakdown_v, .. } = &mut c.gap {
            *breakdown_v = 0.0;
        }
        let text = export(&c).unwrap();
        assert!(text.contains("F"));
        assert!(text.contains("ic=0"));
        assert!(text.contains("rf_mutual"));
        assert!(text.contains("let input_a=-i(B"));
        assert!(text.contains("reference.dat"));
    }
}
