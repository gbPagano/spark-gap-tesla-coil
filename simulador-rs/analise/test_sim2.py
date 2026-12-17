import copy
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

import numpy as np

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("sim2", HERE / "sim2.py")
sim = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sim)


class AnalysisTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.case = sim.load(HERE.parent / "examples/sim21-four-mmc.json")["cases"][6]

    def test_hash_covers_the_sources_embedded_by_rust(self):
        import hashlib
        import re
        h = hashlib.sha256()
        rust = (sim.CRATE / "src/lib.rs").read_text()
        paths = re.findall(r'include_str!\("([^"]+)"\)', rust)
        self.assertEqual(len(paths), len(sim.SOURCES))
        for name in paths:
            data = (sim.CRATE / "src" / name).read_bytes()
            h.update(len(data).to_bytes(8, "little"))
            h.update(data)
        self.assertEqual(h.hexdigest(), sim.implementation_hash())

    def test_reference_initial_energy_and_two_mode_closed_form(self):
        c = copy.deepcopy(self.case)
        c["rp_ohm"] = c["rs_ohm"] = 0
        ref = sim.Reference(c)
        np.testing.assert_allclose(ref.at(np.array([0.]))[0], c["initial"], atol=1e-12)
        self.assertAlmostEqual(ref.e0, c["cp_f"]/2)
        t = np.linspace(0, 100e-6, 1001)
        f0 = 1/(2*np.pi*np.sqrt(c["lp_h"]*c["cp_f"]))
        low, high = f0/np.sqrt(1+c["k"]), f0/np.sqrt(1-c["k"])
        vp = (np.cos(2*np.pi*low*t)+np.cos(2*np.pi*high*t))/2
        np.testing.assert_allclose(ref.at(t)[:, 0], vp, atol=1e-11)

    def test_pencil_identifies_frequencies_and_decays_without_fixing_poles(self):
        c = copy.deepcopy(self.case)
        c["rp_ohm"] = 0.3
        c["rs_ohm"] = 200
        ref = sim.Reference(c)
        t = np.linspace(0, 150e-6, 10001)
        fit = sim.identify(t, ref.at(t), c, ref)
        self.assertEqual(fit["observable_state_rank"], 4)
        for m in fit["modes"]:
            self.assertLess(m["frequency_relative_error"], 1e-10)
            self.assertLess(m["alpha_relative_error"], 1e-9)

    def test_uncoupled_secondary_is_not_claimed_observable(self):
        c = copy.deepcopy(self.case)
        c["k"] = 0
        ref = sim.Reference(c)
        t = np.linspace(0, 100e-6, 10001)
        x = ref.at(t)
        np.testing.assert_array_equal(x[:, [1, 3]], 0)
        fit = sim.identify(t, x, c, ref)
        self.assertEqual(fit["observable_state_rank"], 2)
        self.assertFalse(fit["secondary_modes_observed"])
        self.assertEqual(len(fit["modes"]), 1)

    def test_signed_mutual_energy_and_flux_balance(self):
        c = copy.deepcopy(self.case)
        c["eta"] = -1
        ref = sim.Reference(c)
        t = np.linspace(0, 100e-6, 20001)
        metrics, parts = sim.energy_metrics(t, ref.at(t), ref)
        self.assertTrue(np.any(parts[:, 2] < 0))
        np.testing.assert_allclose(parts[:, 3], 1, atol=1e-12)
        self.assertLess(metrics["secondary_subsystem_flux_balance_error"], 1e-5)
        self.assertGreater(metrics["reverse_exchange_over_e0"], 0)

    def test_policy_does_not_accept_coarse_trajectory_by_energy_alone(self):
        ref = sim.Reference(self.case)
        t = np.linspace(0, 100e-6, 10001)
        fit = sim.identify(t, ref.at(t), self.case, ref)
        m = {"native_state_error": 0.001, "ngspice_state_error": 0.001,
             "native_internal_energy_error": 1e-14, "ngspice_energy_error": 1e-10,
             "maximum_cross_signal_error_over_peak": 1e-7,
             "identification": {"native": fit, "ngspice": fit}}
        checks = sim.assess(m, sim.policy())
        self.assertFalse(checks["native_state"])
        self.assertFalse(checks["ngspice_state"])
        self.assertTrue(checks["native_energy"])

    def test_hashed_compressed_read_and_corruption_rejection(self):
        import gzip
        import hashlib
        with tempfile.TemporaryDirectory(dir="/tmp/opencode") as temp:
            p = Path(temp) / "trace.dat"
            b = b"time vcp_v vsec_v iprf_a isrf_a\n0 1 0 0 0\n"
            with gzip.open(str(p)+".gz", "wb") as f:
                f.write(b)
            sim.verify_file(p, hashlib.sha256(b).hexdigest())
            with sim.text_file(p) as f:
                self.assertTrue(f.read().startswith("time"))
            with self.assertRaises(ValueError):
                sim.verify_file(p, "0"*64)

    def test_refinement_does_not_retune_or_change_duration(self):
        c = sim.refined(self.case, 4)
        self.assertEqual(c["steps_per_fast_period"], 8192)
        self.assertEqual(c["output_stride"], 32)
        for key in self.case:
            if key not in ["steps_per_fast_period", "output_stride"]:
                self.assertEqual(c[key], self.case[key])

    def test_revision_two_expands_coverage_without_relaxing_numerical_limits(self):
        p = sim.policy()
        self.assertEqual(p["revision"], 2)
        self.assertEqual(len(p["pilot_ids"]), 9)
        self.assertIn("MMC-16S5P-k030-lossless", p["pilot_ids"])
        self.assertEqual(p["resolutions"], [1, 2, 4])
        self.assertEqual(p["selected_resolution"], 4)
        for key, expected in {"maximum_scaled_state_error": 1e-4,
                              "maximum_energy_balance_error": 1e-5,
                              "maximum_cross_signal_error_over_peak": 1e-4,
                              "maximum_identified_frequency_relative_error": 1e-4,
                              "maximum_identified_alpha_relative_error": 1e-3,
                              "maximum_lossless_spurious_alpha_per_s": 1.0}.items():
            self.assertEqual(p[key], expected)

    def test_local_source_snapshots_match_original_and_current_implementations(self):
        import hashlib
        root = sim.CRATE / "resultados/sim2-fontes-r2"
        if not root.is_dir():
            self.skipTest("local historical source snapshots not distributed")
        expected = sim.load(root / "sha256-verificado.json")
        for version in ["previous", "current"]:
            h = hashlib.sha256()
            for name in sim.SOURCES:
                b = (root / version / name).read_bytes()
                h.update(len(b).to_bytes(8, "little"))
                h.update(b)
            self.assertEqual(h.hexdigest(), expected[version])
        self.assertTrue(expected["previous_matches_original_implementation"])
        self.assertEqual(expected["current"], sim.implementation_hash())


if __name__ == "__main__":
    unittest.main()
