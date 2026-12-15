"""Regression checks for the audit corrections. No compiler or PySCF needed."""
import copy
import unittest
from unittest.mock import patch
from pathlib import Path
import re

import run
from scripts.lean_evidence import verify


class ReleaseTests(unittest.TestCase):
    def test_same_name_weaker_statement_rejected(self):
        target = run.ROOT / "three/Triad/Result.lean"
        read_bytes = Path.read_bytes
        original = read_bytes(target)
        changed = re.sub(rb"theorem not_fixedFieldLaw : .*?end Triad",
                         b"theorem not_fixedFieldLaw : True := by trivial\\nend Triad",
                         original, flags=re.S)
        self.assertNotEqual(changed, original)
        with patch.object(Path, "read_bytes", lambda f: changed if f == target else read_bytes(f)):
            with self.assertRaisesRegex(ValueError, "three/Triad/Result.lean"):
                verify()

    def test_uhf_gradient_selected_from_two_orbitals(self):
        rows = run.read("coulomb3d_check.json")["rows"]
        self.assertTrue(any(r["UHF_selected_start"] for r in rows))
        row = copy.deepcopy(next(r for r in rows if r["label"] == "HeHH Yang"))
        self.assertEqual(row["UHF_selected_start"], 0)
        run.check_diagnostics(row)
        row["UHF_selected_gradient"] = row["RHF_residual"]
        with self.assertRaisesRegex(RuntimeError, "wrong UHF gradient"):
            run.check_diagnostics(row)

    def test_convergence_flag_and_bound_are_separate(self):
        row = copy.deepcopy(run.read("coulomb3d_check.json")["rows"][0])
        diag = row["Davidson"]["singlet"]
        diag["conv"] = False
        diag["residual"] = row["singlet_residual"] = 0.
        self.assertGreaterEqual(run.check_diagnostics(row)[1], 1)
        diag["conv"] = True
        diag["lower_bound_fp"] = diag["ritz"] + 1.
        with self.assertRaisesRegex(RuntimeError, "inconsistent Davidson"):
            run.check_diagnostics(row)

    def test_release_links(self):
        files = [*run.ROOT.glob("*.md"), run.ROOT / "three/NOTICE.md"]
        for f in files:
            for url in re.findall(r"\]\(([^)]+)\)", f.read_text(encoding="utf8")):
                if url.startswith(("https://", "http://", "#")):
                    continue
                dest = (f.parent / url.split("#")[0]).resolve()
                self.assertTrue(dest.is_relative_to(run.ROOT) and dest.exists(), (f.name, url))


if __name__ == "__main__":
    unittest.main()
