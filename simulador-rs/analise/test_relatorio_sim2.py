import argparse
import importlib.util
from pathlib import Path
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("relatorio", HERE / "relatorio_sim2.py")
report = importlib.util.module_from_spec(spec)
spec.loader.exec_module(report)


class ReportTest(unittest.TestCase):
    def test_separation_is_not_an_observed_beat_in_uncoupled_unexcited_secondary(self):
        r = {"case": {"k": 0}, "predicted_beat_period_s": 0.01,
             "identification": {engine: {"secondary_modes_observed": False, "modes": [{"fd_hz": 198000}]} for engine in ["native", "ngspice"]}}
        report.beat_metrics(r)
        self.assertEqual(r["mode_separation_period_s"], 0.01)
        self.assertIsNone(r["predicted_excited_beat_period_s"])
        self.assertIsNone(r["identification"]["native"]["observed_beat_period_s"])

    def test_observed_beat_uses_identified_frequencies(self):
        r = {"case": {"k": 0.15}, "predicted_beat_period_s": 1/30000,
             "identification": {engine: {"secondary_modes_observed": True, "modes": [{"fd_hz": 185000}, {"fd_hz": 215000}]} for engine in ["native", "ngspice"]}}
        report.beat_metrics(r)
        self.assertEqual(r["identification"]["native"]["observed_beat_period_s"], 1/30000)
        self.assertEqual(r["identification"]["native"]["beat_period_relative_error"], 0)

    def test_partial_campaign_cannot_be_labeled_complete(self):
        with tempfile.TemporaryDirectory(dir="/tmp/opencode") as temp:
            root = Path(temp)
            campaign, pilot = root / "campaign", root / "pilot"
            campaign.mkdir()
            pilot.mkdir()
            report.sim.save(campaign / "summary.json", {"passed": True, "case_count": 47})
            report.sim.save(pilot / "summary.json", {"passed": True})
            args = argparse.Namespace(campaign=campaign, pilot=pilot, out=root / "output")
            with self.assertRaisesRegex(ValueError, "incomplete"):
                report.consolidate(args)
            self.assertFalse(args.out.exists())

    def test_failed_pilot_blocks_completion_even_with_48_cases(self):
        with tempfile.TemporaryDirectory(dir="/tmp/opencode") as temp:
            root = Path(temp)
            campaign, pilot = root / "campaign", root / "pilot"
            campaign.mkdir()
            pilot.mkdir()
            report.sim.save(campaign / "summary.json", {"passed": True, "case_count": 48})
            report.sim.save(pilot / "summary.json", {"passed": False})
            args = argparse.Namespace(campaign=campaign, pilot=pilot, out=root / "output")
            with self.assertRaises(ValueError):
                report.consolidate(args)
            self.assertFalse(args.out.exists())


if __name__ == "__main__":
    unittest.main()
