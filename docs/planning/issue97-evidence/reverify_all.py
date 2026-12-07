#!/usr/bin/env python3
"""Run `<tool> --reverify` over every docs/archive proof of a repository. Read-only.
usage: reverify_all.py <tool.py> <repo> <out.tsv>"""
import re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
tool, repo, out = sys.argv[1:4]
proofs = subprocess.run(["git", "-C", repo, "ls-files", "docs/archive/*.verify.sh"],
                        capture_output=True, text=True, check=True).stdout.split()
def one(p):
    r = subprocess.run([sys.executable, "-I", "-B", tool, "--reverify", p], cwd=repo,
                       capture_output=True, text=True)
    m = re.search(r"records: (\d+) before = (\d+) retained \+ (\d+) archived; added by the trim commit: (\d+)", r.stdout)
    src = re.search(r"source : (.*)", r.stdout)
    fails = re.findall(r"FAIL: (.*)", r.stdout)
    return (p, r.returncode, "\t".join(m.groups()) if m else "-\t-\t-\t-",
            src.group(1).strip() if src else "-", " ;; ".join(f[:90] for f in fails))
with ThreadPoolExecutor(4) as ex:
    rows = list(ex.map(one, proofs))
with open(out, "w") as fh:
    fh.write("proof\texit\tbefore\tretained\tarchived\tadded\tsource\tfails\n")
    for r in rows:
        fh.write("%s\t%d\t%s\t%s\t%s\n" % r)
print("proofs", len(rows), "exit counts", {c: sum(1 for r in rows if r[1] == c) for c in sorted({r[1] for r in rows})})
print("zero archived:", [r[0] for r in rows if r[2].split("\t")[2] == "0"])
print("no records line:", [r[0] for r in rows if r[2].startswith("-")])
