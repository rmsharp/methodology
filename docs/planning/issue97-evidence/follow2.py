import importlib.util, sys, tempfile
sys.dont_write_bytecode = True
repo, tool, tmp = sys.argv[1:4]
spec = importlib.util.spec_from_file_location("t", repo + "/tools/test_methodology_trim.py")
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
t.TRIM_PY = t.Path(tool)
with tempfile.TemporaryDirectory(dir=tmp) as d:
    p = t.make_handoff_repo(d)
    first = t.sh(p, "git", "branch", "--show-current").stdout.strip()
    (p / "later.txt").write_text("x\n"); t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "a second commit, so the seed is not the parent")
    # make the ledger's own add a non-root commit
    t.sh(p, "git", "checkout", "-q", "--orphan", "o"); t.sh(p, "git", "rm", "-rqf", "."); (p / "root.txt").write_text("r\n"); t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "root")
    t.sh(p, "git", "checkout", "-q", first, "--", "HANDOFFS.md", "CHANGELOG.md")
    t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "add the ledgers (not a root commit)")
    r = t.run_trim(p, "--file", "HANDOFFS.md", "--write", "--today", "2026-02-01", "--cut", "2"); assert "[WROTE]" in r.stdout, r.stdout
    rel = sorted((p / "docs" / "archive").glob("*-through-*.md"))[0].relative_to(p).as_posix()
    t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "trim")
    for follow in ("false", "true"):
        t.sh(p, "git", "config", "log.follow", follow)
        v = t.sh(p, "bash", rel + ".verify.sh")
        print("log.follow=%s exit %d :: %s" % (follow, v.returncode, v.stdout.strip()[:330].replace("\n", " | ")))
