//! Independent reduced-tank netlist and an explicit, bounded ngspice batch adapter.
//! No shared-library ABI or Python dependency; no subprocess during export or normal tests.
use crate::{
    Result,
    diagnostics::Trace,
    tank::{SIGNALS, Sample, TankCase},
};
use std::{
    collections::BTreeMap,
    fs::{self, File, OpenOptions},
    io::Write,
    path::Path,
    process::{Command, Stdio},
    time::{Duration, Instant},
};

pub fn export(case: &TankCase) -> Result<String> {
    case.validate()?;
    let branch = |name: &str, node: &str, l: f64, r: f64, current: f64| {
        if r == 0.0 {
            format!("L{name} {node} 0 {l:.17e} ic={:.17e}\n", -current)
        } else {
            format!(
                "R{name} {node} {node}coil {r:.17e}\nL{name} {node}coil 0 {l:.17e} ic={:.17e}\n",
                -current
            )
        }
    };
    let mut text = format!(
        "SIM21 free tank: conditional equivalent, not operational validation\n\
        * No supply, gap, load, shunt regularization or extra parasitics.\n\
        * Current outputs match MOD.1 dq/dt=i: negative of both coil arrows.\n\
        Cp p 0 {:.17e} ic={:.17e}\nCs s 0 {:.17e} ic={:.17e}\n",
        case.cp_f, case.initial[0], case.cs_f, case.initial[1]
    );
    text.push_str(&branch("p", "p", case.lp_h, case.rp_ohm, case.initial[2]));
    text.push_str(&branch("s", "s", case.ls_h, case.rs_ohm, case.initial[3]));
    if case.k != 0.0 {
        text.push_str(&format!(
            "Ktank Lp Ls {:.17e}\n",
            f64::from(case.eta) * case.k
        ));
    }
    // Output spacing and maximum INTERNAL step are separate, explicitly recorded controls.
    text.push_str(&format!(
        ".options method=trap maxord=2 reltol=1e-9 abstol=1e-15 vntol=1e-12\n\
        .control\nset wr_singlescale\nset wr_vecnames\nset numdgt=17\n\
        tran {:.17e} {:.17e} 0 {:.17e} uic\n\
        let vcp_v=v(p)\nlet vsec_v=v(s)\nlet iprf_a=-i(Lp)\nlet isrf_a=-i(Ls)\n\
        wrdata reference.dat vcp_v vsec_v iprf_a isrf_a\nquit\n.endc\n.end\n",
        case.max_step_s() * f64::from(case.output_stride),
        case.duration_s,
        case.max_step_s()
    ));
    Ok(text)
}

/// Reject malformed, partial or unexpected data. UIC starts after zero: prepend only
/// the prescribed exact boundary condition, never an extrapolated solver sample.
pub fn parse(case: &TankCase, content: &str) -> Result<Trace> {
    case.validate()?;
    let mut lines = content.lines().filter(|s| !s.trim().is_empty());
    let header: Vec<_> = lines
        .next()
        .ok_or("empty ngspice data")?
        .split_whitespace()
        .collect();
    if header != ["time", SIGNALS[0], SIGNALS[1], SIGNALS[2], SIGNALS[3]] {
        return Err(format!("unexpected ngspice header: {header:?}"));
    }
    let mut times = Vec::new();
    let mut columns: BTreeMap<String, Vec<f64>> =
        SIGNALS.iter().map(|s| ((*s).into(), Vec::new())).collect();
    for line in lines {
        let values: Vec<f64> = line
            .split_whitespace()
            .map(|s| s.parse().map_err(|_| "invalid ngspice number".to_string()))
            .collect::<Result<_>>()?;
        if values.len() != 5
            || values.iter().any(|v| !v.is_finite())
            || values[0] < 0.0
            || times.last().is_some_and(|t| values[0] <= *t)
        {
            return Err("nonfinite, ragged or unordered ngspice trace".into());
        }
        times.push(values[0]);
        for (name, value) in SIGNALS.iter().zip(&values[1..]) {
            columns.get_mut(*name).unwrap().push(*value);
        }
    }
    if times.len() < 2
        || times[0] > case.max_step_s()
        || times.last().unwrap() - case.duration_s > case.duration_s * 1e-12
        || (times.last().unwrap() - case.duration_s).abs() > case.duration_s * 1e-12
    {
        return Err("incomplete ngspice window; no truncation or extrapolation allowed".into());
    }
    if times[0] > 0.0 {
        times.insert(0, 0.0);
        for (j, name) in SIGNALS.iter().enumerate() {
            columns.get_mut(*name).unwrap().insert(0, case.initial[j]);
        }
    } else {
        let scale = case.scales();
        let initial = nalgebra::Vector4::from_fn(|j, _| columns[SIGNALS[j]][0]);
        let error = (initial - nalgebra::Vector4::from(case.initial))
            .component_mul(&scale)
            .norm();
        if error / (2.0 * case.energy(&case.initial)).sqrt() > 1e-8 {
            return Err("ngspice initial state differs".into());
        }
    }
    // Snap only the final timestamp within the roundoff tolerance checked above.
    *times.last_mut().unwrap() = case.duration_s;
    Ok(Trace { times, columns })
}

pub fn samples(case: &TankCase, trace: &Trace) -> Result<Vec<Sample>> {
    let mut dissipated = 0.0;
    let mut old = case.initial;
    trace
        .times
        .iter()
        .enumerate()
        .map(|(index, &t)| {
            let x = std::array::from_fn(|j| trace.columns[SIGNALS[j]][index]);
            if index > 0 {
                dissipated +=
                    (t - trace.times[index - 1]) * (case.power(&old) + case.power(&x)) / 2.0;
            }
            old = x;
            let sample = Sample::new(case, t, x, dissipated);
            if !sample.balance_relative_error.is_finite() {
                return Err("nonfinite ngspice energy balance".into());
            }
            Ok(sample)
        })
        .collect()
}

pub fn write_new(path: impl AsRef<Path>, bytes: &[u8]) -> Result<()> {
    let mut f = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(path)
        .map_err(|e| e.to_string())?;
    f.write_all(bytes).map_err(|e| e.to_string())
}

/// Caller must create a NEW dedicated directory. Output/logs remain on failure.
/// Kill and reap only the child we started when the explicit wall-clock budget expires.
pub fn run(case: &TankCase, directory: &Path, timeout: Duration) -> Result<Trace> {
    if timeout.is_zero() || timeout.as_secs() > 300 {
        return Err("ngspice timeout must be in (0,300] seconds".into());
    }
    let directory = directory.canonicalize().map_err(|e| e.to_string())?;
    write_new(directory.join("circuit.cir"), export(case)?.as_bytes())?;
    // Prevent accepting a leftover data file even if the new subprocess fails.
    if directory.join("reference.dat").exists() {
        return Err("refusing preexisting ngspice data".into());
    }
    let stdout = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(directory.join("ngspice.stdout.log"))
        .map_err(|e| e.to_string())?;
    let stderr = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(directory.join("ngspice.stderr.log"))
        .map_err(|e| e.to_string())?;
    let mut child = Command::new("ngspice")
        .args(["-n", "-b", "circuit.cir"])
        .current_dir(&directory)
        .stdin(Stdio::null())
        .stdout(Stdio::from(stdout))
        .stderr(Stdio::from(stderr))
        .spawn()
        .map_err(|e| format!("cannot start ngspice: {e}"))?;
    let start = Instant::now();
    let status = loop {
        match child.try_wait() {
            Ok(Some(status)) => break status,
            Ok(None) => {}
            Err(e) => {
                let _ = child.kill();
                let _ = child.wait();
                return Err(e.to_string());
            }
        }
        if start.elapsed() >= timeout {
            let _ = child.kill();
            let _ = child.wait();
            return Err("ngspice wall-clock budget exhausted; logs preserved, no retry".into());
        }
        std::thread::sleep(Duration::from_millis(20));
    };
    let log = format!(
        "{}\n{}",
        fs::read_to_string(directory.join("ngspice.stdout.log")).map_err(|e| e.to_string())?,
        fs::read_to_string(directory.join("ngspice.stderr.log")).map_err(|e| e.to_string())?
    );
    if !status.success()
        || ["aborted", "fatal", "error:"]
            .iter()
            .any(|s| log.to_lowercase().contains(s))
    {
        return Err(format!("ngspice failed ({status}); inspect preserved logs"));
    }
    let size = File::open(directory.join("reference.dat"))
        .and_then(|f| f.metadata())
        .map_err(|e| e.to_string())?
        .len();
    if size > 256 * 1024 * 1024 {
        return Err("ngspice trace exceeds 256 MiB import budget".into());
    }
    parse(
        case,
        &fs::read_to_string(directory.join("reference.dat")).map_err(|e| e.to_string())?,
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::tank::tests::case;
    #[test]
    fn netlist_is_the_same_reduced_circuit_not_the_old_source_model() {
        let c = case();
        let text = export(&c).unwrap();
        assert!(text.contains("Cp p 0"));
        assert!(text.contains("ic=1.00000000000000000e0"));
        assert!(text.contains("iprf_a=-i(Lp)"));
        assert!(!text.contains("PULSE"));
        assert!(!text.contains("Rp "));
        let mut c = c;
        c.k = 0.0;
        c.rs_ohm = 200.0;
        let text = export(&c).unwrap();
        assert!(!text.contains("Ktank"));
        assert!(text.contains("Rs s scoil"));
    }
    #[test]
    fn partial_nonfinite_duplicate_and_wrong_header_data_fail() {
        let c = case();
        for data in [
            "time wrong\n0 1\n1 2",
            "time vcp_v vsec_v iprf_a isrf_a\n0 1 0 0 0\n1e-9 NaN 0 0 0",
            "time vcp_v vsec_v iprf_a isrf_a\n0 1 0 0 0\n0 1 0 0 0",
        ] {
            assert!(parse(&c, data).is_err());
        }
    }
    #[test]
    #[ignore = "explicit bounded integration test: requires installed ngspice"]
    fn native_and_ngspice_agree_for_both_signs_and_losses() {
        for eta in [-1, 1] {
            for lossy in [false, true] {
                let mut c = case();
                c.eta = eta;
                c.steps_per_fast_period = 1024;
                c.output_stride = 4;
                if lossy {
                    c.rp_ohm = 0.2;
                    c.rs_ohm = 150.0;
                }
                let root = Path::new("/tmp/opencode");
                let dir = root.join(format!(
                    "sim21-ngspice-test-{}-{}-{eta}-{lossy}",
                    std::process::id(),
                    std::time::SystemTime::now()
                        .duration_since(std::time::UNIX_EPOCH)
                        .unwrap()
                        .as_nanos()
                ));
                fs::create_dir(&dir).unwrap();
                let spice = run(&c, &dir, Duration::from_secs(30)).unwrap();
                let (native, report) = crate::tank::simulate(&c).unwrap();
                let comparisons =
                    crate::diagnostics::compare(&crate::tank::trace(&native), &spice).unwrap();
                assert_eq!(comparisons.len(), 4);
                for signal in comparisons {
                    assert!(
                        signal.max_abs_difference / signal.reference_peak < 0.001,
                        "{}",
                        signal.signal
                    );
                }
                assert!(report.maximum_scaled_state_error_at_output_times < 0.001);
                assert!(
                    samples(&c, &spice)
                        .unwrap()
                        .iter()
                        .all(|s| s.balance_relative_error < 0.0001)
                );
            }
        }
    }
}
