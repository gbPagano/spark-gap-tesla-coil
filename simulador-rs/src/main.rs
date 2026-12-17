use serde::Serialize;
use sgtc_sim::{
    Result,
    circuit::Circuit,
    config::Config,
    diagnostics::{Metrics, Trace, compare},
    solver, spice,
};
use sha2::{Digest, Sha256};
use std::{
    fs::{self, File, OpenOptions},
    io::{BufWriter, Write},
    path::Path,
};

const HELP: &str = "sgtc-sim: conditional MOT/SGTC model, not operating approval

Commands (no command runs a simulation by default):
  inspect CONFIG.json
  reference-config CONFIG.json NEW.json
  export-spice CONFIG.json NEW.cir
  convert-spice REFERENCE.dat NEW.csv
  compare NATIVE.csv REFERENCE.csv [START_s END_s]
  run CONFIG.json NEW_OUTPUT_DIRECTORY --acknowledge-unvalidated-models

Only 'run' integrates in time. No ngspice subprocess, automatic sweep, 11 A ceiling,
or arc length/diameter prediction. Output paths must not already exist.
";

fn config(path: &str) -> Result<(Config, String)> {
    let bytes = fs::read(path).map_err(|e| e.to_string())?;
    let c = Config::parse(std::str::from_utf8(&bytes).map_err(|e| e.to_string())?)?;
    Ok((c, format!("{:x}", Sha256::digest(&bytes))))
}
fn print_json(value: &impl Serialize) -> Result<()> {
    serde_json::to_writer_pretty(std::io::stdout().lock(), value).map_err(|e| e.to_string())?;
    println!();
    Ok(())
}
fn write_new(path: impl AsRef<Path>, bytes: &[u8]) -> Result<()> {
    let mut f = OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(path)
        .map_err(|e| e.to_string())?;
    f.write_all(bytes).map_err(|e| e.to_string())
}

fn run(cfg: Config, hash: String, out: &str) -> Result<()> {
    let circuit = Circuit::from_config(&cfg)?;
    let path = Path::new(out);
    fs::create_dir(path)
        .map_err(|e| format!("refusing existing/uncreatable output directory: {e}"))?;
    let result = (|| {
        write_new(
            path.join("config.json"),
            &serde_json::to_vec_pretty(&cfg).map_err(|e| e.to_string())?,
        )?;
        let file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(path.join("trace.csv.partial"))
            .map_err(|e| e.to_string())?;
        let mut trace = csv::Writer::from_writer(BufWriter::new(file));
        let names: Vec<_> = circuit.signals.keys().cloned().collect();
        let header: Vec<_> = std::iter::once("time_s".to_string())
            .chain(names.iter().cloned())
            .collect();
        trace.write_record(header).map_err(|e| e.to_string())?;
        let mut write_sample = |t: f64, x: &nalgebra::DVector<f64>| -> Result<()> {
            let values = circuit.values(x);
            let row: Vec<_> = std::iter::once(format!("{t:.17e}"))
                .chain(names.iter().map(|s| format!("{:.17e}", values[s])))
                .collect();
            trace.write_record(row).map_err(|e| e.to_string())
        };
        write_sample(0.0, &circuit.initial_state())?;
        let n = &cfg.numerics;
        let mut next_trace = n.trace_every_s;
        let mut metrics = Metrics::new(n.observation_start_s, n.duration_s);
        let mut whole_run = Metrics::new(0.0, n.duration_s);
        let started = std::time::Instant::now();
        let integration = solver::integrate(&circuit, n, cfg.rf.cp_f, |t0, x0, t1, x1, states| {
            metrics.observe(&circuit, t0, x0, t1, x1, states)?;
            whole_run.observe(&circuit, t0, x0, t1, x1, states)?;
            if t1 >= next_trace || t1 >= n.duration_s {
                write_sample(t1, x1)?;
                next_trace = t1 + n.trace_every_s;
            }
            Ok(())
        })?;
        trace.flush().map_err(|e| e.to_string())?;
        drop(trace);
        metrics.finish(&cfg.current_ratings)?;
        whole_run.finish(&cfg.current_ratings)?;
        let report = serde_json::json!({
            "schema_version":1,"status":"completed_conditional_not_physically_validated",
            "package_version":env!("CARGO_PKG_VERSION"),"release_optimizations":!cfg!(debug_assertions),
            "input_sha256":hash,"implementation_sha256":sgtc_sim::implementation_sha256(),"elapsed_seconds":started.elapsed().as_secs_f64(),
            "assumptions_and_warnings":cfg.warnings(),"cres_pair_f":cfg.cres_pair_f()?,
            "cp_over_cres_direct_ac_reference":cfg.rf.cp_f/cfg.cres_pair_f()?,
            "cres_reference_not_full_doubler_resonance":true,
            "primary_geometry":cfg.primary_budget,"primary_copper_budget":cfg.primary_budget.budget(cfg.rf.lp_h())?,
            "integration":integration,"metrics":metrics,"whole_run_including_startup_metrics":whole_run,
            "numerical_crosscheck_status":"pending_step_refinement_and_independent_spice_comparison",
            "arc_length_m":null,"optical_diameter_m":null,"safe_current_limit_a":null
        });
        write_new(
            path.join("summary.json"),
            &serde_json::to_vec_pretty(&report).map_err(|e| e.to_string())?,
        )?;
        fs::rename(path.join("trace.csv.partial"), path.join("trace.csv"))
            .map_err(|e| e.to_string())?;
        print_json(&serde_json::json!({"status":"completed_conditional","output_directory":out}))
    })();
    if let Err(error) = &result {
        let failure = serde_json::json!({"status":"failed_not_a_result","error":error});
        let _ = write_new(
            path.join("failure.json"),
            &serde_json::to_vec_pretty(&failure).unwrap(),
        );
    }
    result
}

fn main_result(args: &[String]) -> Result<()> {
    match args {
        []=>{print!("{HELP}");Ok(())},
        [a] if a=="help" || a=="--help" || a=="-h"=>{print!("{HELP}");Ok(())},
        [cmd,path] if cmd=="inspect"=>{
            let(c,hash)=config(path)?;
            print_json(&serde_json::json!({"status":"configuration_checked_no_time_integration","input_sha256":hash,"implementation_sha256":sgtc_sim::implementation_sha256(),
                "warnings":c.warnings(),"cres_pair_f":c.cres_pair_f()?,"cp_over_cres_direct_ac_reference":c.rf.cp_f/c.cres_pair_f()?,
                "presentations_per_s":c.rotor.rate(),"commanded_window_s":c.rotor.width(),
                "primary_geometry":c.primary_budget,"primary_copper_budget":c.primary_budget.budget(c.rf.lp_h())?,
                "current_ratings":c.current_ratings,"safe_current_limit_a":null}))
        },
        [cmd,path,out] if cmd=="reference-config"=>{
            let(mut c,_)=config(path)?;
            match &mut c.gap {sgtc_sim::config::Gap::Prescribed{breakdown_v,..}=>*breakdown_v=0.0,_=>return Err("reference-config does not replace a Mayr gap with an ideal switch".into())};
            c.name=format!("{}-zero-threshold-reference-only",c.name);
            c.assumptions.push("REFERENCE ONLY: threshold explicitly set to zero for identical prescribed timing in independent native/SPICE comparison; not the original candidate.".into());
            c.validate()?;spice::export(&c)?;
            write_new(out,&serde_json::to_vec_pretty(&c).map_err(|e|e.to_string())?)
        },
        [cmd,path,out] if cmd=="export-spice"=>{let(c,_)=config(path)?;write_new(out,spice::export(&c)?.as_bytes())},
        [cmd,path,out] if cmd=="convert-spice"=>{
            let content=fs::read_to_string(path).map_err(|e|e.to_string())?;let mut lines=content.lines().filter(|l|!l.trim().is_empty());
            let mut header:Vec<_>=lines.next().ok_or("empty SPICE data")?.split_whitespace().map(String::from).collect();
            if header.first().map(String::as_str)!=Some("time"){return Err("expected ngspice wr_singlescale/wr_vecnames header beginning with time".into());}
            header[0]="time_s".into();let mut csv=csv::Writer::from_writer(Vec::new());csv.write_record(header).map_err(|e|e.to_string())?;
            for line in lines{csv.write_record(line.split_whitespace()).map_err(|e|e.to_string())?;}
            let bytes=csv.into_inner().map_err(|e|e.to_string())?;Trace::read(bytes.as_slice())?;write_new(out,&bytes)
        },
        [cmd,a,b] if cmd=="compare"=>{
            let a=Trace::read(File::open(a).map_err(|e|e.to_string())?)?;let b=Trace::read(File::open(b).map_err(|e|e.to_string())?)?;
            print_json(&serde_json::json!({"status":"offline_trace_comparison_not_physical_validation","interpolation":"piecewise_linear_union_of_sample_times_no_extrapolation","configuration_equivalence_must_be_verified_separately":true,"signals":compare(&a,&b)?}))
        },
        [cmd,a,b,start,end] if cmd=="compare"=>{
            let start:f64=start.parse().map_err(|_|"invalid comparison start")?;let end:f64=end.parse().map_err(|_|"invalid comparison end")?;
            let a=Trace::read(File::open(a).map_err(|e|e.to_string())?)?.window(start,end)?;
            let b=Trace::read(File::open(b).map_err(|e|e.to_string())?)?.window(start,end)?;
            print_json(&serde_json::json!({"status":"offline_trace_comparison_not_physical_validation","explicit_window_s":[start,end],"configuration_equivalence_must_be_verified_separately":true,"signals":compare(&a,&b)?}))
        },
        [cmd,path,out,ack] if cmd=="run" && ack=="--acknowledge-unvalidated-models"=>{let(c,hash)=config(path)?;run(c,hash,out)},
        [cmd,..] if cmd=="run"=>Err("run requires CONFIG NEW_OUTPUT_DIRECTORY --acknowledge-unvalidated-models; no simulation started".into()),
        _=>Err(format!("invalid command\n{HELP}")),
    }
}
fn main() {
    let args: Vec<_> = std::env::args().skip(1).collect();
    if let Err(e) = main_result(&args) {
        eprintln!("{e}");
        std::process::exit(1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn run_requires_explicit_ack_before_reading_any_config() {
        let args = ["run", "does-not-exist.json", "unused"].map(String::from);
        assert!(
            main_result(&args)
                .unwrap_err()
                .contains("no simulation started")
        );
    }
    #[test]
    fn unknown_commands_are_not_default_simulations() {
        assert!(main_result(&["sweep".into()]).is_err());
    }
}
