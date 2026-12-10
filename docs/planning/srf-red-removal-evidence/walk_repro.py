"""The DROPPED deliverable, kept so it can be resumed: reproduce the trigger's and the dashboard's lost archive
event after a shard is deleted and restored, and under log.follow=true (both read the newest add of a shard).
Run: python3 -I walk_repro.py <methodology checkout>   (uses the suite's own fixture builders)"""
import importlib.util, subprocess, sys, tempfile
from pathlib import Path

root = Path(sys.argv[1]).resolve()
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("t", root / "tools" / "test_methodology_trim.py")
t = importlib.util.module_from_spec(spec); sys.path.insert(0, str(root / "tools")); spec.loader.exec_module(t)
mod, sh = t.mod, t.sh
dspec = importlib.util.spec_from_file_location("md", root / "tools" / "methodology_dashboard.py")
md = importlib.util.module_from_spec(dspec); dspec.loader.exec_module(md)

def commit(p, m):
    sh(p, "git", "add", "-A"); sh(p, "git", "commit", "-qm", m)
    return sh(p, "git", "rev-parse", "HEAD").stdout.strip()

def srf_line(p):
    out = t.run_trim(p, "--file", "HANDOFFS.md", "--check").stdout
    return [l.strip()[:110] for l in out.splitlines() if "SRF" in l][0]

with tempfile.TemporaryDirectory() as tmp:
    p = t.make_handoff_repo(tmp)
    r = t.run_trim(p, "--file", "HANDOFFS.md", "--write", "--today", "2026-02-01", "--cut", "2")
    rel = [f for f in sh(p, "git", "ls-files", "--others", "--exclude-standard", "docs/archive").stdout.split() if f.endswith(".md")][0]
    trim = commit(p, "trim")
    print("trim commit       ", trim[:7])
    print("after the trim    : events", [(e[0][:7], e[1] > e[2]) for e in mod.archive_events(p, mod.LEDGERS["HANDOFFS.md"])],
          "| dashboard", (md._newest_archive_sha(p, "HANDOFFS.md") or "None")[:7])
    print("                    ", srf_line(p))
    held = (p / rel).read_bytes()
    sh(p, "git", "rm", "-q", rel); commit(p, "delete the shard")
    (p / rel).write_bytes(held); restore = commit(p, "restore the shard")
    print("restore commit    ", restore[:7])
    spec_hf = mod.LEDGERS["HANDOFFS.md"]
    print("after restore     : events", [(e[0][:7]) for e in mod.archive_events(p, spec_hf)],
          "| dashboard", md._newest_archive_sha(p, "HANDOFFS.md"))
    print("                    ", srf_line(p))

with tempfile.TemporaryDirectory() as tmp:
    # log.follow=true: the ledger added in a non-root commit (S476's fixture shape)
    p = t.make_handoff_repo(tmp)
    empty = sh(p, "git", "hash-object", "-t", "tree", "-w", "--stdin").stdout.strip()
    rootc = sh(p, "git", "commit-tree", empty, "-m", "root").stdout.strip()
    seed = sh(p, "git", "commit-tree", "HEAD^{tree}", "-p", rootc, "-m", "seed").stdout.strip()
    sh(p, "git", "reset", "-q", "--soft", seed)
    t.run_trim(p, "--file", "HANDOFFS.md", "--write", "--today", "2026-02-01", "--cut", "2")
    trim = commit(p, "trim")
    spec_hf = mod.LEDGERS["HANDOFFS.md"]
    print("log.follow unset  : events", [e[0][:7] for e in mod.archive_events(p, spec_hf)], "trim", trim[:7],
          "| dashboard", (md._newest_archive_sha(p, "HANDOFFS.md") or "None")[:7])
    sh(p, "git", "config", "log.follow", "true")
    print("log.follow=true   : events", [e[0][:7] for e in mod.archive_events(p, spec_hf)],
          "| dashboard", md._newest_archive_sha(p, "HANDOFFS.md"))
    print("                    ", srf_line(p))
