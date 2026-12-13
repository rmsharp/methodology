"""Reproduce the maintainer's smaller claim: a ledger's front-matter link to a moved file is left at the old path.

Usage:  python3 repro_links.py <a clone of the pull request's head>

The pull request's own test project has a CHANGELOG.md header that links `docs/methodology/HOW_TO_USE.md`, a file
bin/migrate-layout moves. The script counts the old-path links in each ledger before and after `--apply`, and prints
whether the tool's report lists the ledger's links on a line of their own. Temporary directory; nothing in the clone
is written.
"""
import re
import sys
import unittest
from pathlib import Path

CLONE = Path(sys.argv[1]).resolve()
sys.argv = sys.argv[:1]
sys.path.insert(0, str(CLONE / "tools"))
sys.dont_write_bytecode = True
import test_migrate_layout as T  # noqa: E402


class Repro(T.Adopter):
    def test_repro(self):
        p = self.project
        old = re.compile(r"\]\(docs/methodology/HOW_TO_USE\.md\)")
        before = {n: len(old.findall((p / n).read_text(encoding="utf-8"))) for n in ("CHANGELOG.md", "HANDOFFS.md")}
        text = T.run_migrate(p, json_out=False).out
        m = T.run_migrate(p, "--apply")
        after = {n: len(old.findall((p / "methodology" / n).read_text(encoding="utf-8")))
                 for n in ("CHANGELOG.md", "HANDOFFS.md")}
        print("links to docs/methodology/HOW_TO_USE.md in the ledgers, before:", before, " after:", after)
        print("migrated: exit", m.returncode, m.report["status"], "| HOW_TO_USE.md moved:",
              (p / "methodology" / "HOW_TO_USE.md").exists())
        for ln in text.splitlines():
            if ln.strip().startswith("ledger:"):
                print("the dry run's only line about ledger links:", ln.strip()[:200])
        print("report['live_links'] (the project's own documents, ledgers excluded):", m.report["live_links"])


if __name__ == "__main__":
    unittest.main(argv=["x", "Repro.test_repro"], verbosity=0)
