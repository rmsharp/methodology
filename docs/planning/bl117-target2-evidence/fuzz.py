#!/usr/bin/env python3
"""BL-117 target 2 on generated histories: the shapes the real history holds few of, or none.

Usage: python3 fuzz.py SCRATCH_DIR [--seeds N] [--first N] [--jobs N]

Each seed writes one random repository with `git fast-import`: merges that keep one side, the other, or neither,
three-parent merges, extra roots, files deleted and re-added, one source's content moved to another's name, mode
changes, symlinks, submodule entries, a file replaced by a directory, and commit dates that run forward, tie, or
run backwards. The tools' own walk functions are the reference; the broken forms are run too, as controls.
"""
import argparse
import os
import random
import shutil
import subprocess
import sys
from collections import Counter
from multiprocessing import Pool
from pathlib import Path

import walks as W

SOURCES = ["a.md", "b.md", "dir/c.md", "d.md"]
# bodies long enough, and alike enough, for git to call a move a rename
BODIES = ["".join(f"line {n} of a body\n" for n in range(12)) + f"variant {v}\n" for v in range(7)]
GITLINK = "1" * 40


def derive(r, tree, older, seen):
    """A child tree of one parent: up to three changes."""
    tree = dict(tree)
    for _ in range(r.choice((0, 1, 1, 1, 2, 3))):
        path = r.choice(SOURCES)
        held = tree.get(path)
        op = r.choice(("write", "write", "write", "delete", "move", "chmod", "link", "sub", "dir", "revert", "noise"))
        if op == "write":
            tree[path] = ("100644", r.choice(BODIES))
        elif op == "delete" and held:
            del tree[path]
            seen["deletion"] += 1
        elif op == "move" and held:
            other = r.choice([s for s in SOURCES if s != path])
            tree[other] = tree.pop(path)
            seen["move of one source onto another name"] += 1
        elif op == "chmod" and held and held[0] in ("100644", "100755"):
            tree[path] = ("100755" if held[0] == "100644" else "100644", held[1])
            seen["mode change"] += 1
        elif op == "link":
            tree[path] = ("120000", r.choice(SOURCES))
            seen["symlink"] += 1
        elif op == "sub":
            tree[path] = ("160000", GITLINK)
            seen["submodule entry"] += 1
        elif op == "dir":
            tree.pop(path, None)
            tree[path + "/inner"] = ("100644", r.choice(BODIES))
            seen["file replaced by a directory"] += 1
        elif op == "revert" and older:
            back = r.choice(older)
            if path in back:
                tree[path] = back[path]
        else:
            tree["noise.txt"] = ("100644", f"noise {r.random()}\n")
        for s in SOURCES:                                   # a name is a file or a directory, never both
            if s in tree:
                tree.pop(s + "/inner", None)
    return tree


def combine(r, parents):
    """A merge's tree: for each path, one parent's version, a new one, or none."""
    tree = {}
    for path in sorted(set(SOURCES) | {p for t in parents for p in t}):
        roll = r.random()
        if roll < 0.40:
            pick = parents[0].get(path)
        elif roll < 0.82:
            pick = r.choice(parents[1:]).get(path)
        elif roll < 0.93:
            pick = ("100644", r.choice(BODIES))
        else:
            pick = None
        if pick:
            tree[path] = pick
    for s in SOURCES:
        if s in tree:
            tree.pop(s + "/inner", None)
    return tree


def history(seed, seen):
    r = random.Random(seed)
    dates = r.choice(("forward", "forward", "tied", "backwards or forwards"))
    commits = []                                             # (parents, tree, date)

    def add(parents):
        i = len(commits)
        if not parents:
            tree = derive(r, {s: ("100644", r.choice(BODIES)) for s in SOURCES if r.random() < 0.7}, [], seen)
        elif len(parents) == 1:
            tree = derive(r, commits[parents[0]][1], [c[1] for c in commits], seen)
        else:
            tree = combine(r, [commits[p][1] for p in parents])
        date = {"forward": 1_700_000_000 + 60 * i, "tied": 1_700_000_000,
                "backwards or forwards": 1_700_000_000 + r.randrange(-5000, 5000)}[dates]
        commits.append((parents, tree, date))

    add([])
    for i in range(1, r.randint(5, 32)):
        roll = r.random()
        recent = list(range(max(0, i - 8), i))
        if roll < 0.03:
            add([])
        elif roll < 0.32 and len(recent) >= 2:
            add(r.sample(recent, 3 if len(recent) >= 3 and r.random() < 0.15 else 2))
        else:
            add([r.choice(recent)])
    while True:                                              # join every leaf, so HEAD reaches the whole history
        used = {p for c in commits for p in c[0]}
        leaves = [i for i in range(len(commits)) if i not in used]
        if len(leaves) == 1:
            return commits, dates
        add(r.sample(leaves, 2))


def shapes(commits, dates, seen):
    seen["histories with " + dates + " dates"] += 1
    seen["commits"] += len(commits)
    seen["extra root"] += sum(1 for p, _t, _d in commits[1:] if not p)
    for parents, tree, date in commits:
        seen["commit dated before a parent"] += any(commits[p][2] > date for p in parents)
        if len(parents) < 2:
            continue
        seen["merge"] += 1
        seen["merge of three"] += len(parents) > 2
        for s in SOURCES:
            same = [commits[p][1].get(s) == tree.get(s) for p in parents]
            if all(same):
                seen["merge x source: equals every parent"] += 1
            elif same[0]:
                seen["merge x source: equals the first parent only"] += 1
            elif any(same):
                seen["merge x source: equals a later parent, not the first"] += 1
            else:
                seen["merge x source: equals no parent"] += 1


def stream(commits):
    out = []
    for i, (parents, tree, date) in enumerate(commits):
        out.append(f"commit refs/heads/c{i}\nmark :{i + 1}\ncommitter F <f@example.invalid> {date} +0000\n"
                   f"data 2\nc\n")
        for n, p in enumerate(parents):
            out.append(f"{'from' if n == 0 else 'merge'} :{p + 1}\n")
        out.append("deleteall\n")
        for path, (mode, body) in sorted(tree.items()):
            if mode == "160000":
                out.append(f"M 160000 {body} {path}\n")
            else:
                out.append(f"M {mode} inline {path}\ndata {len(body.encode())}\n{body}\n")
        out.append("\n")
    return "".join(out)


def one(job):
    seed, scratch = job
    seen = Counter()
    commits, dates = history(seed, seen)
    shapes(commits, dates, seen)
    repo = Path(scratch) / f"seed{seed}.git"
    shutil.rmtree(repo, ignore_errors=True)
    subprocess.run(["git", "init", "--quiet", "--bare", str(repo)], check=True)
    subprocess.run(["git", "-C", str(repo), "fast-import", "--quiet"], input=stream(commits), text=True, check=True)
    subprocess.run(["git", "-C", str(repo), "symbolic-ref", "HEAD", f"refs/heads/c{len(commits) - 1}"], check=True)
    ref = W.reference(repo, SOURCES)
    diffs = W.differences(ref, W.batched(repo, SOURCES))
    caught = [name for name, change in W.BROKEN.items() if W.differences(ref, W.batched(repo, SOURCES, **change))]
    seen["(commit, blob) pairs compared"] = sum(len(v["mainline"]) + len(v["full"]) for v in ref[0].values())
    if not diffs:
        shutil.rmtree(repo)
    return seed, diffs, caught, seen


def main():
    p = argparse.ArgumentParser()
    p.add_argument("scratch")
    p.add_argument("--seeds", type=int, default=4000)
    p.add_argument("--first", type=int, default=0)
    p.add_argument("--jobs", type=int, default=8)
    args = p.parse_args()
    scratch = Path(args.scratch).resolve()
    scratch.mkdir(parents=True, exist_ok=True)
    W.hermetic()
    print(subprocess.run(["git", "--version"], capture_output=True, text=True).stdout.strip())
    seen, caught, failed = Counter(), Counter(), []
    jobs = [(s, str(scratch)) for s in range(args.first, args.first + args.seeds)]
    with Pool(args.jobs) as pool:
        for seed, diffs, names, counts in pool.imap_unordered(one, jobs, chunksize=4):
            seen.update(counts)
            caught.update(names)
            if diffs:
                failed.append((seed, diffs[:4]))
    print(f"seeds {args.first} to {args.first + args.seeds - 1}: {args.seeds} histories, {len(SOURCES)} sources each")
    for key in sorted(seen):
        print(f"  {key:<58} {seen[key]:>8}")
    print(f"histories where the batched walk differs from the tools: {len(failed)}")
    for seed, diffs in sorted(failed)[:10]:
        print(f"  seed {seed}: {diffs}")
    print("positive controls (histories in which each broken form is caught):")
    for name in W.BROKEN:
        print(f"  {name:<46} {caught[name]:>6} of {args.seeds}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
