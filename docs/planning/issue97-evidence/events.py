"""Does the trigger's own walk (archive_events, same newest-add shape) lose an archive after a restore?"""
import importlib.util, sys, tempfile
sys.dont_write_bytecode = True
repo, tool, tmp = sys.argv[1:4]
spec = importlib.util.spec_from_file_location("t", repo + "/tools/test_methodology_trim.py")
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
t.TRIM_PY = t.Path(tool)
m = importlib.util.spec_from_file_location("b", tool); b = importlib.util.module_from_spec(m); m.loader.exec_module(b)
with tempfile.TemporaryDirectory(dir=tmp) as d:
    p = t.make_handoff_repo(d)
    r = t.run_trim(p, "--file", "HANDOFFS.md", "--write", "--today", "2026-02-01", "--cut", "2"); assert "[WROTE]" in r.stdout
    t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "trim")
    rel = sorted((p / "docs" / "archive").glob("*.md"))[0].relative_to(p).as_posix()
    spec_hf = b.LEDGERS["HANDOFFS.md"]
    print("archive events after the trim:      ", len(b.archive_events(t.Path(d).resolve(), spec_hf)))
    held = (p / rel).read_bytes(); t.sh(p, "git", "rm", "-q", rel); t.sh(p, "git", "commit", "-qm", "delete")
    (p / rel).write_bytes(held); t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "restore")
    print("archive events after delete+restore:", len(b.archive_events(t.Path(d).resolve(), spec_hf)))
