"""Reproduce the maintainer's blocker 4: `--reverify` on a shard that bin/migrate-layout moved.

Usage:  python3 repro_reverify.py <a clone of the pull request's head>

It builds the pull request's own test project (tools/test_migrate_layout.py, class Adopter), trims its ledger
with the project's own trimmer so a real shard with a real proof exists, runs `--reverify` on each shard,
migrates the project with bin/migrate-layout --apply, and runs `--reverify` again, with the project's copy of the
trimmer (now under methodology/) and with the clone's starter-kit copy. Last, it changes ONE comparison in the
project's copy of the trimmer (the shard path compared by file name) and runs `--reverify` on the migrated
shard the current trimmer wrote, to show whether that one change is enough. The project is a temporary
directory; nothing in the clone is written.
"""
import subprocess
import sys
import unittest
from pathlib import Path

CLONE = Path(sys.argv[1]).resolve()
sys.argv = sys.argv[:1]
sys.path.insert(0, str(CLONE / "tools"))
sys.dont_write_bytecode = True
import test_migrate_layout as T  # noqa: E402

KIT = CLONE / "starter-kit" / "methodology_trim.py"


class Repro(T.Adopter):
    def test_repro(self):
        p = self.project
        r = subprocess.run([sys.executable, "-B", "methodology_trim.py", "--file", "CHANGELOG.md", "--cut", "25",
                            "--force", "--write"], cwd=p, capture_output=True, text=True)
        assert r.returncode == 0, r.stdout + r.stderr
        self.commit("trim the ledger")
        shards = sorted((p / "docs" / "archive").glob("*-through-*.md"))
        print("shards before the move:", [str(x.relative_to(p)) for x in shards])

        def reverify(tool, shard):
            q = subprocess.run([sys.executable, "-B", str(tool), "--reverify", str(shard)], cwd=p,
                               capture_output=True, text=True)
            lines = (q.stdout + q.stderr).strip().splitlines()
            code = [x.strip().split("]")[0].lstrip("[") for x in lines if x.strip().startswith("[REVERIFY_")]
            return q.returncode, code[-1:] or lines[-1:]

        for s in shards:
            print("  BEFORE the move, the project's trimmer :", s.name, reverify(p / "methodology_trim.py", s))
        m = T.run_migrate(p, "--apply")
        print("bin/migrate-layout --apply: exit", m.returncode, m.report["status"])
        moved = sorted((p / "methodology" / "archive").glob("*-through-*.md"))
        print("shards after the move:", [str(x.relative_to(p)) for x in moved])
        for s in moved:
            print("  AFTER  the move, the project's trimmer :", s.name, reverify(p / "methodology" / "methodology_trim.py", s))
            print("  AFTER  the move, the starter-kit copy  :", s.name, reverify(KIT, s))

        tool = p / "methodology" / "methodology_trim.py"
        src = tool.read_text(encoding="utf-8")
        old = 'if g["shard"] != shard_rel:'
        assert src.count(old) == 1, "the comparison moved: this script needs updating"
        tool.write_text(src.replace(old, 'if Path(g["shard"]).name != Path(shard_rel).name:'), encoding="utf-8")
        for s in moved:
            if reverify(KIT, s)[0] == 3 and "09-28" in s.name:  # the one shard the current trimmer wrote
                q = subprocess.run([sys.executable, "-B", str(tool), "--reverify", str(s)], cwd=p,
                                   capture_output=True, text=True)
                print("ONE COMPARISON CHANGED (shard compared by file name), the moved shard:", s.name,
                      "-> exit", q.returncode)
                for ln in (q.stdout + q.stderr).strip().splitlines():
                    if "checked:" in ln or ln.strip().startswith("| OK") or "REVERIFY_VERDICT" in ln:
                        print("    ", ln.strip()[:170])


if __name__ == "__main__":
    unittest.main(argv=["x", "Repro.test_repro"], verbosity=0)
