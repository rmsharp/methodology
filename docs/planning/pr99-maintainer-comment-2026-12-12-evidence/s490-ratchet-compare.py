#!/usr/bin/env python3
"""No gate threshold loosens at any commit of the branch: the candidate's own ratchet compares each commit with its parent.

  python3 -I s490-ratchet-compare.py <repository> <upstream sha> <candidate sha>

The same check as section 7 of `docs/planning/pr-composition-evidence/pr4-claims.sh`, without the clones: the ratchet
(`starter-kit/quality_ratchet.py`) is read from the CANDIDATE's tree (`git show`), loaded as a module, and used to
compare `.quality-gates.json` at each commit of `<upstream>..<candidate>` with the one at its parent. Reads git
objects only; writes nothing into the repository. Prints the number of commits compared, the refusals and warnings
(each with its commit and text), the gates at both ends, and each threshold that changed.
"""
import importlib.util
import os
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
repo, up, cand = sys.argv[1:4]


def git(*a):
    r = subprocess.run(["git", "-C", repo, *a], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit("refused: git %s: %s" % (" ".join(a), r.stderr.strip()))
    return r.stdout


up, cand = git("rev-parse", up).strip(), git("rev-parse", cand).strip()
with tempfile.TemporaryDirectory() as d:
    path = os.path.join(d, "quality_ratchet.py")
    open(path, "w", encoding="utf-8").write(git("show", "%s:starter-kit/quality_ratchet.py" % cand))
    spec = importlib.util.spec_from_file_location("qr", path)
    qr = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(qr)


def cfg(rev):
    c, defects = qr.load_manifest_text(git("show", "%s:.quality-gates.json" % rev), rev[:9])
    return c, defects


revs = git("rev-list", "--reverse", "%s..%s" % (up, cand)).split()
prev, refusals, warnings, defects = up, [], [], 0
for r in revs:
    old, _ = cfg(prev)
    new, dfs = cfg(r)
    defects += len(dfs or [])
    ref, warn = qr.compare(old, new)
    refusals += [(r[:7], x) for x in ref]
    warnings += [(r[:7], x) for x in warn]
    prev = r
print("ratchet used: starter-kit/quality_ratchet.py at %s" % cand[:7])
print("commits compared: %d; refusals: %d; warnings: %d; manifest defects: %d" % (len(revs), len(refusals), len(warnings), defects))
for c, x in refusals:
    print("  refusal %s: %s" % (c, x))
for c, x in warnings:
    print("  warning %s: %s" % (c, x))
o, _ = cfg(up)
n, _ = cfg(cand)
go, gn = qr.gate_map(o), qr.gate_map(n)
print("gates at upstream tip: %d; at candidate tip: %d; removed: %s" % (len(go), len(gn), sorted(set(go) - set(gn))))
print("thresholds changed (upstream -> candidate):")
for k in sorted(k for k in go if k in gn and go[k] != gn[k]):
    a, b = go[k], gn[k]
    print("  %s: %s %s -> %s %s" % (k, a.get("direction"), a.get("threshold"), b.get("direction"), b.get("threshold")))
print("added gates:", sorted(set(gn) - set(go)))
