#!/usr/bin/env python3
"""What the shard walk returns under log.follow=true (repository-local setting)."""
import importlib.util, re, sys, tempfile
sys.dont_write_bytecode = True
repo, tool, tmp = sys.argv[1:4]
spec = importlib.util.spec_from_file_location("t", repo + "/tools/test_methodology_trim.py")
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
t.TRIM_PY = t.Path(tool)
for maker, led, extra in (("handoff", "HANDOFFS.md", ["--cut", "2"]), ("changelog", "CHANGELOG.md", [])):
    for lossy in (False, True):
        with tempfile.TemporaryDirectory(dir=tmp) as d:
            p = t.make_handoff_repo(d) if maker == "handoff" else t.make_repo(d)
            r = t.run_trim(p, "--file", led, "--write", "--today", "2026-02-01", *extra); assert "[WROTE]" in r.stdout
            rel = sorted((p / "docs" / "archive").glob("*-through-*.md"))[0].relative_to(p).as_posix()
            if lossy:
                f = p / rel; s = f.read_text()
                pat = r"(?s)```handoff\nsession: S3\n.*?(?=```handoff\n)" if maker == "handoff" else r"(?s)### \S+ · \[ad hoc\] entry 20\n.*?(?=### )"
                s2 = re.sub(pat, "", s, count=1); assert s2 != s; f.write_text(s2)
            t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", "trim")
            for follow in ("false", "true"):
                t.sh(p, "git", "config", "log.follow", follow)
                walk = t.sh(p, "git", "log", "--diff-filter=A", "-1", "--format=%H", "--", rel).stdout.split()
                stat = t.sh(p, "git", "log", "--name-status", "--format=", "-1", "--", rel).stdout.strip().replace("\n", " / ")
                v = t.sh(p, "bash", rel + ".verify.sh")
                src = [l for l in v.stdout.splitlines() if l.startswith(("source", "records"))]
                print("%-12s lossy=%-5s log.follow=%-5s walk finds %d | %-60s | exit %d | %s" % (led, lossy, follow, len(walk), stat[:60], v.returncode, " | ".join(src)))
