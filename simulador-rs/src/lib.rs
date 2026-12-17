//! Electrical models with explicit provenance. No length/diameter predictor.
pub mod circuit;
pub mod config;
pub mod diagnostics;
pub mod models;
pub mod solver;
pub mod spice;
pub mod tank;
pub mod tank_spice;

pub type Result<T> = std::result::Result<T, String>;

/// Embedded at compile time: identifies this implementation even without a Git commit.
pub fn implementation_sha256() -> String {
    use sha2::{Digest, Sha256};
    let mut h = Sha256::new();
    for text in [
        include_str!("lib.rs"),
        include_str!("main.rs"),
        include_str!("models.rs"),
        include_str!("config.rs"),
        include_str!("circuit.rs"),
        include_str!("solver.rs"),
        include_str!("diagnostics.rs"),
        include_str!("spice.rs"),
        include_str!("tank.rs"),
        include_str!("tank_spice.rs"),
        include_str!("bin/sim21.rs"),
        include_str!("../Cargo.toml"),
        include_str!("../Cargo.lock"),
    ] {
        h.update((text.len() as u64).to_le_bytes());
        h.update(text.as_bytes());
    }
    format!("{:x}", h.finalize())
}

pub fn positive(name: &str, x: f64) -> Result<()> {
    if x.is_finite() && x > 0.0 {
        Ok(())
    } else {
        Err(format!("{name}: expected finite positive value"))
    }
}

pub fn nonnegative(name: &str, x: f64) -> Result<()> {
    if x.is_finite() && x >= 0.0 {
        Ok(())
    } else {
        Err(format!("{name}: expected finite nonnegative value"))
    }
}
