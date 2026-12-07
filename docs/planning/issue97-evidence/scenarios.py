#!/usr/bin/env python3
"""Reproduce the history shapes around upstream issue 97 with the UNCHANGED trimmer."""
import importlib.util, re, sys, tempfile
sys.dont_write_bytecode = True
repo = sys.argv[1]; tool = sys.argv[2]
spec = importlib.util.spec_from_file_location("t", repo + "/tools/test_methodology_trim.py")
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
t.TRIM_PY = t.Path(tool)

def commit(p, msg):
    t.sh(p, "git", "add", "-A"); t.sh(p, "git", "commit", "-qm", msg)
def trim(p):
    r = t.run_trim(p, "--file", "HANDOFFS.md", "--cut", "2", "--write", "--today", "2026-02-01")
    assert "[WROTE]" in r.stdout, r.stdout
    return sorted((p / "docs" / "archive").glob("HANDOFFS-through-*.md"))[-1].relative_to(p).as_posix()
def lose(p, rel, n=3):
    f = p / rel; s = f.read_text()
    s2 = re.sub(r"(?s)```handoff\nsession: S%d\n.*?(?=```handoff\n)" % n, "", s, count=1)
    assert s2 != s, "fixture: nothing dropped"; f.write_text(s2)
def proof(p, rel, label, oldest=False):
    script = (p / (rel + ".verify.sh")).read_text()
    if oldest:
        a = 'git log --diff-filter=A -1 --format=%H -- "$SHARD" 2>/dev/null'
        assert a in script
        script = script.replace(a, 'git log --diff-filter=A --format=%H -- "$SHARD" 2>/dev/null | tail -1')
    r = t.subprocess.run(["bash", "-c", script], cwd=str(p), capture_output=True, text=True)
    keep = [l for l in r.stdout.splitlines() if re.match(r"(source|records|FAIL|OK)", l.strip())]
    print("%-58s exit %d | %s" % (label + (" [oldest-add variant]" if oldest else ""), r.returncode, " | ".join(k[:95] for k in keep)))
def delete_restore(p, rel):
    keep = (p / rel).read_text(); vk = (p / (rel + ".verify.sh")).read_text()
    t.sh(p, "git", "rm", "-q", rel); commit(p, "delete the shard")
    (p / rel).write_text(keep); commit(p, "restore the shard")

for lossy in (True, False):
    with tempfile.TemporaryDirectory(dir=sys.argv[3]) as d:
        p = t.make_handoff_repo(d); rel = trim(p)
        if lossy: lose(p, rel)
        commit(p, "trim")
        kind = "lossy" if lossy else "lossless"
        proof(p, rel, "A. %s trim, as committed" % kind)
        delete_restore(p, rel)
        proof(p, rel, "A. %s trim, shard deleted and restored" % kind)
        proof(p, rel, "A. %s trim, shard deleted and restored" % kind, oldest=True)

# B: revert a good trim, trim again, lose a record the second time
for committed in (True, False):
    with tempfile.TemporaryDirectory(dir=sys.argv[3]) as d:
        p = t.make_handoff_repo(d); rel = trim(p); commit(p, "trim 1 (good)")
        r = t.sh(p, "git", "revert", "--no-edit", "HEAD"); assert r.returncode == 0, r.stdout
        rel2 = trim(p)
        lose(p, rel2)
        if committed: commit(p, "trim 2 (lossy)")
        tag = "B. revert + re-trim (lossy), %s; same shard name: %s" % ("committed" if committed else "not committed", rel2 == rel)
        proof(p, rel2, tag)
        proof(p, rel2, tag, oldest=True)

# C: the shard first appears in a merge commit
with tempfile.TemporaryDirectory(dir=sys.argv[3]) as d:
    p = t.make_handoff_repo(d)
    base = t.sh(p, "git", "branch", "--show-current").stdout.strip()
    t.sh(p, "git", "checkout", "-qb", "side"); (p / "side.txt").write_text("s\n"); commit(p, "side")
    t.sh(p, "git", "checkout", "-q", base)
    r = t.sh(p, "git", "merge", "--no-ff", "--no-commit", "-q", "side"); 
    rr = t.run_trim(p, "--file", "HANDOFFS.md", "--cut", "2", "--write", "--today", "2026-02-01", "--force")
    if "[WROTE]" not in rr.stdout:
        t.sh(p, "git", "merge", "--abort")
        rel = trim(p); lose(p, rel)
        keep = {n: (p / n).read_text() for n in (rel, rel + ".verify.sh", "HANDOFFS.md", "CHANGELOG.md")}
        t.sh(p, "git", "checkout", "-q", "--", "."); t.sh(p, "git", "clean", "-qfd")
        r = t.sh(p, "git", "merge", "--no-ff", "--no-commit", "-q", "side")
        (p / "docs" / "archive").mkdir(parents=True, exist_ok=True)
        for n, v in keep.items(): (p / n).write_text(v)
    else:
        rel = sorted((p / "docs" / "archive").glob("HANDOFFS-through-*.md"))[-1].relative_to(p).as_posix(); lose(p, rel)
    commit(p, "merge that also trims, lossily")
    print("C. merge commit parents:", len(t.sh(p, "git", "log", "-1", "--format=%P").stdout.split()),
          "| add commits the walk sees:", len(t.sh(p, "git", "log", "--diff-filter=A", "--format=%H", "--", rel).stdout.split()))
    proof(p, rel, "C. lossy trim whose only add is a merge commit")
