#!/usr/bin/env python3
"""merge-matrix.py -- conflicts between every pair of open KJ5HST/methodology pull request heads, as GitHub sees them
(attributes off, so no merge=union), counted in files and conflict regions. Fork only.
Usage: python3 merge-matrix.py <bare mirror of KJ5HST/methodology> [extra-label=sha ...]"""
import subprocess, sys, itertools
R = sys.argv[1]
EMPTY = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"
def git(*a, attr=True):
    pre = ["git", "-C", R] + ([f"--attr-source={EMPTY}"] if attr else [])
    return subprocess.run(pre + list(a), capture_output=True, text=True, errors="replace")
heads = {"main": "refs/heads/main"}
for n in (96, 98, 99, 102, 103, 104):
    heads[f"#{n}"] = f"refs/pull/{n}/head"
for extra in sys.argv[2:]:
    k, v = extra.split("=", 1); heads[k] = v
sha = {k: git("rev-parse", v).stdout.strip() for k, v in heads.items()}
for k in sha: print(f"{k:12} {sha[k][:8]}")
def merge(a, b, attr=True):
    p = git("merge-tree", "--write-tree", "--name-only", sha[a], sha[b], attr=attr)
    if p.returncode == 0: return "clean"
    if p.returncode != 1: return f"ERROR {p.returncode} {p.stderr.strip()}"
    lines = p.stdout.split("\n"); tree = lines[0]; files = []
    for l in lines[1:]:
        if not l: break
        files.append(l)
    out = []
    for f in files:
        blob = git("show", f"{tree}:{f}").stdout
        out.append(f"{f} {sum(1 for x in blob.split(chr(10)) if x.startswith('<<<<<<< '))}")
    return f"CONFLICT {len(files)} file(s): " + ", ".join(out)
print("\n-- control, main + #96, attributes off (GitHub's view):", merge("main", "#96"))
print("-- control, main + #96, the bare repository's own attributes:", merge("main", "#96", attr=False))
print("\n-- every pair, attributes off")
keys = [k for k in sha if k != "main"]
for a, b in itertools.combinations(keys, 2):
    if a.startswith("old") and b.startswith("old"): continue
    print(f"{a:8} + {b:12} {merge(a, b)}")
for k in keys: print(f"main     + {k:12} {merge('main', k)}")
