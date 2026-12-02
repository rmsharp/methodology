#!/usr/bin/env python3
"""BL-117 probes on the per-file history walks `bin/status` and `bin/sync` run (bin/status:114-128).

Usage: python3 probe_walks.py REPO [MANIFEST_SOURCES_FILE]      (REPO is a git checkout of this repository)

Probe 1: what one `git log --full-history -- <file>` costs against the number of commits reachable, at four
         depths of the same history (10 runs each, median). A cost that follows the history is a cost that grows.
Probe 2: what ONE batched `git log --full-history --name-only -- <every distributed source>` costs against one
         walk per source. A datum about the cost only: the tool is NOT changed, and the batched output is not
         shown equivalent here (merge commits are why the 'full' walk exists; that is for the session that
         would change the tool to prove).
Reads only; changes nothing in REPO.
"""
import os, statistics, subprocess, sys, time

repo = sys.argv[1]
os.chdir(repo)


def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True)


print("probe 1: ms per `git log --full-history --format=%H <rev> -- starter-kit/SESSION_RUNNER.md`, median of 10")
head_n = int(git("rev-list", "--count", "HEAD").stdout)
for back in (0, 800, 1600, 2400):
    rev = git("rev-parse", f"HEAD~{back}").stdout.strip()
    n = int(git("rev-list", "--count", rev).stdout)
    ts = []
    for _ in range(10):
        t = time.monotonic()
        git("log", "--full-history", "--format=%H", rev, "--", "starter-kit/SESSION_RUNNER.md")
        ts.append((time.monotonic() - t) * 1000)
    print(f"  commits reachable {n:5d}: median {statistics.median(ts):5.1f} ms (min {min(ts):.1f}, max {max(ts):.1f})")
t = time.monotonic()
git("--version")
print(f"  (a `git --version` costs {(time.monotonic() - t) * 1000:.1f} ms here: process start is the floor)")

srcs = [l.strip() for l in open(sys.argv[2]) if l.strip()] if len(sys.argv) > 2 else []
if srcs:
    print(f"\nprobe 2: {len(srcs)} distributed sources (bin/_manifest.py DISTRIBUTION), median of 5")
    many, one = [], []
    for _ in range(5):
        t = time.monotonic()
        for s in srcs:
            git("log", "--full-history", "--format=%H", "--", s)
        many.append((time.monotonic() - t) * 1000)
        t = time.monotonic()
        out = git("log", "--full-history", "--format=%H", "--name-only", "--", *srcs).stdout
        one.append((time.monotonic() - t) * 1000)
    print(f"  {len(srcs)} walks, one process each:  {statistics.median(many):7.1f} ms")
    print(f"  one batched walk, same paths:  {statistics.median(one):7.1f} ms   ({len(out.splitlines())} output lines)")
