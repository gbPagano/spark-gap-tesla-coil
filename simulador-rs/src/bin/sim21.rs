//! Explicit reduced-tank workflow. Does not enable or change the full MOT/SGTC run.
use sgtc_sim::{
    Result, diagnostics,
    tank::{self, Campaign, Sample},
    tank_spice::{self, write_new},
};
use std::{fs, path::Path, time::Duration};

const HELP: &str = "SIM.2.1: conditional free-tank workflow (no MOT/gap campaign)
  sim21 prepare REPOSITORY_ROOT NEW_CAMPAIGN.json
  sim21 inspect CAMPAIGN.json
  sim21 export-spice CAMPAIGN.json CASE_ID NEW.cir
  sim21 run CAMPAIGN.json NEW_OUTPUT_DIRECTORY (--case CASE_ID | --all) [--ngspice] [--refinement N]

prepare verifies existing MOD.3 source hashes and freezes all four MMCs.
run explicitly integrates the selected cases; --ngspice ALSO starts bounded ngspice batch children.
N is an explicit 1..8 multiplier of native resolution and ngspice maximum-step resolution.
Output paths must not exist. No automatic retries, full source campaign, or physical validation.
";

fn load(path: &str) -> Result<(Campaign, String)> {
    let bytes = fs::read(path).map_err(|e| e.to_string())?;
    let c = Campaign::parse(std::str::from_utf8(&bytes).map_err(|e| e.to_string())?)?;
    Ok((c, tank::sha256(&bytes)))
}
fn json(path: impl AsRef<Path>, value: &impl serde::Serialize) -> Result<()> {
    write_new(
        path,
        &serde_json::to_vec_pretty(value).map_err(|e| e.to_string())?,
    )
}
fn csv(path: impl AsRef<Path>, samples: &[Sample]) -> Result<()> {
    let mut writer = csv::Writer::from_writer(Vec::new());
    for s in samples {
        writer.serialize(s).map_err(|e| e.to_string())?;
    }
    write_new(path, &writer.into_inner().map_err(|e| e.to_string())?)
}
fn run(path: &str, out: &str, options: &[String]) -> Result<()> {
    let (campaign, hash) = load(path)?;
    let mut selected = None;
    let mut all = false;
    let mut ngspice = false;
    let mut refinement = 1_u32;
    let mut i = 0;
    while i < options.len() {
        match options[i].as_str() {
            "--all" if !all => {
                all = true;
                i += 1;
            }
            "--ngspice" if !ngspice => {
                ngspice = true;
                i += 1;
            }
            "--case" if selected.is_none() && i + 1 < options.len() => {
                selected = Some(options[i + 1].as_str());
                i += 2;
            }
            "--refinement" if i + 1 < options.len() => {
                refinement = options[i + 1].parse().map_err(|_| "invalid refinement")?;
                i += 2;
            }
            _ => return Err(format!("invalid/duplicate run option: {}", options[i])),
        }
    }
    if (selected.is_some() && all) || (selected.is_none() && !all) {
        return Err("select exactly one of --case CASE_ID or --all; nothing started".into());
    }
    if !(1..=8).contains(&refinement) {
        return Err("refinement must be 1..8".into());
    }
    let mut cases: Vec<_> = campaign
        .cases
        .iter()
        .filter(|c| selected.is_none_or(|id| c.id == id))
        .cloned()
        .collect();
    if cases.is_empty() {
        return Err("unknown case id; nothing started".into());
    }
    for c in &mut cases {
        c.steps_per_fast_period = c
            .steps_per_fast_period
            .checked_mul(refinement)
            .ok_or("resolution overflow")?;
        c.output_stride = c
            .output_stride
            .checked_mul(refinement)
            .ok_or("output stride overflow")?;
        c.validate()?;
    }
    let out = Path::new(out);
    fs::create_dir(out)
        .map_err(|e| format!("refusing existing/uncreatable output directory: {e}"))?;
    let result = (|| {
        json(out.join("campaign.json"), &campaign)?;
        let version = if ngspice {
            let output = std::process::Command::new("ngspice")
                .args(["-n", "--version"])
                .output()
                .map_err(|e| e.to_string())?;
            if !output.status.success() {
                return Err("ngspice version command failed".into());
            }
            Some(String::from_utf8_lossy(&output.stdout).into_owned())
        } else {
            None
        };
        let mut reports = Vec::new();
        for c in &cases {
            eprintln!(
                "SIM.2.1: {}{}",
                c.id,
                if ngspice {
                    " (native + ngspice)"
                } else {
                    " (native only)"
                }
            );
            let dir = out.join(&c.id);
            fs::create_dir(&dir).map_err(|e| e.to_string())?;
            let case_result = (|| {
                json(dir.join("case.json"), c)?;
                let (native, native_report) = tank::simulate(c)?;
                csv(dir.join("native.csv"), &native)?;
                let spice_report = if ngspice {
                    let trace = tank_spice::run(c, &dir, Duration::from_secs(60))?;
                    let spice = tank_spice::samples(c, &trace)?;
                    let comparisons = diagnostics::compare(&tank::trace(&native), &trace)?;
                    csv(dir.join("ngspice.csv"), &spice)?;
                    Some(
                        serde_json::json!({"method":"ngspice_adaptive_trapezoid_maxord_2", "relative_tolerance":1e-9,
                        "current_abs_a":1e-15,"voltage_abs_v":1e-12,"maximum_internal_step_s":c.max_step_s(),
                        "requested_output_interval_s":c.max_step_s()*f64::from(c.output_stride),
                        "initial_boundary":"t=0 is the prescribed state when UIC output starts after zero; no extrapolation",
                        "comparison":"piecewise_linear_union_of_times; no time alignment, phase correction or truncation",
                        "samples":spice.len(),"maximum_energy_balance_error_at_spice_times":spice.iter().map(|s| s.balance_relative_error).fold(0.0_f64,f64::max),
                        "signals":comparisons,"netlist_sha256":tank::sha256(&fs::read(dir.join("circuit.cir")).map_err(|e| e.to_string())?),
                        "raw_trace_sha256":tank::sha256(&fs::read(dir.join("reference.dat")).map_err(|e| e.to_string())?)}),
                    )
                } else {
                    None
                };
                let report = serde_json::json!({"status":"completed_conditional_not_general_convergence_or_physical_validation", "case":c,
                    "native":native_report,"ngspice":spice_report,"native_trace_sha256":tank::sha256(&fs::read(dir.join("native.csv")).map_err(|e| e.to_string())?)});
                json(dir.join("summary.json"), &report)?;
                Ok(report)
            })();
            match case_result {
                Ok(report) => reports.push(report),
                Err(e) => {
                    json(
                        dir.join("failure.json"),
                        &serde_json::json!({"status":"failed_not_a_completed_result","error":e}),
                    )?;
                    return Err(e);
                }
            }
        }
        json(
            out.join("summary.json"),
            &serde_json::json!({"schema_version":1,
            "status":"completed_conditional_not_SIM2_completion_or_physical_validation",
            "campaign_sha256":hash,"implementation_sha256":sgtc_sim::implementation_sha256(),
            "package_version":env!("CARGO_PKG_VERSION"),"release_optimizations":!cfg!(debug_assertions),
            "ngspice_version":version,"refinement_multiplier":refinement,"case_count":reports.len(),"cases":reports,
            "primary_reference":campaign.primary_reference,"assumptions":campaign.assumptions,
            "convergence_status":"finite comparisons only; systematic SIM.2.3 acceptance remains separate"}),
        )?;
        println!(
            "SIM.2.1: {} case(s) completed in {}",
            cases.len(),
            out.display()
        );
        Ok(())
    })();
    if let Err(e) = &result {
        let _ = json(
            out.join("failure.json"),
            &serde_json::json!({"status":"failed_campaign_not_complete","error":e}),
        );
    }
    result
}

fn execute(args: &[String]) -> Result<()> {
    match args {
        [] => {
            print!("{HELP}");
            Ok(())
        }
        [s] if ["help", "--help", "-h"].contains(&s.as_str()) => {
            print!("{HELP}");
            Ok(())
        }
        [cmd, root, out] if cmd == "prepare" => json(out, &tank::prepare(Path::new(root))?),
        [cmd, path] if cmd == "inspect" => {
            let (c, hash) = load(path)?;
            println!("{}",serde_json::to_string_pretty(&serde_json::json!({"status":"checked_no_time_integration", "campaign_sha256":hash,"cases":c.cases,"primary_reference":c.primary_reference,"assumptions":c.assumptions})).map_err(|e| e.to_string())?);
            Ok(())
        }
        [cmd, path, id, out] if cmd == "export-spice" => {
            let (c, _) = load(path)?;
            let case = c
                .cases
                .iter()
                .find(|c| c.id == *id)
                .ok_or("unknown case id")?;
            write_new(out, tank_spice::export(case)?.as_bytes())
        }
        [cmd, path, out, options @ ..] if cmd == "run" => run(path, out, options),
        _ => Err(format!("invalid command; nothing started\n{HELP}")),
    }
}
fn main() {
    if let Err(e) = execute(&std::env::args().skip(1).collect::<Vec<_>>()) {
        eprintln!("{e}");
        std::process::exit(1);
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn unknown_commands_and_incomplete_run_do_not_launch_anything() {
        assert!(execute(&["sweep".into()]).is_err());
        assert!(execute(&["run".into(), "missing.json".into()]).is_err());
    }
    #[test]
    fn native_cli_writes_complete_outputs_and_never_overwrites_them() {
        let mut campaign =
            Campaign::parse(include_str!("../../examples/sim21-four-mmc.json")).unwrap();
        campaign.cases.truncate(1);
        campaign.cases[0].duration_s = 20e-6;
        campaign.cases[0].steps_per_fast_period = 128;
        campaign.cases[0].output_stride = 2;
        campaign
            .assumptions
            .push("Short CLI regression fixture, not the 1 ms campaign.".into());
        let root = std::env::temp_dir().join(format!(
            "sim21-cli-test-{}-{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_nanos()
        ));
        fs::create_dir(&root).unwrap();
        let input = root.join("input.json");
        json(&input, &campaign).unwrap();
        let out = root.join("output");
        let args = vec![
            "run".into(),
            input.to_str().unwrap().into(),
            out.to_str().unwrap().into(),
            "--all".into(),
        ];
        execute(&args).unwrap();
        let summary = fs::read(out.join("summary.json")).unwrap();
        let report: serde_json::Value = serde_json::from_slice(&summary).unwrap();
        assert_eq!(report["case_count"], 1);
        assert!(report["ngspice_version"].is_null());
        assert!(out.join(&campaign.cases[0].id).join("native.csv").is_file());
        assert!(execute(&args).is_err());
        assert_eq!(fs::read(out.join("summary.json")).unwrap(), summary);
        assert!(!out.join("failure.json").exists());
        assert!(
            run(
                input.to_str().unwrap(),
                root.join("unselected").to_str().unwrap(),
                &[]
            )
            .is_err()
        );
        assert!(!root.join("unselected").exists());
    }
}
