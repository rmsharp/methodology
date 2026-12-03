#!/usr/bin/env python3
"""BL-117 target 2 on a blob-less partial clone (git clone --filter=blob:none), a checkout `--source=local` can
be pointed at: same answers, and how many blobs each method had to fetch to give them.

Usage: python3 partial_clone.py SCRATCH_DIR        works only on clones it makes in SCRATCH_DIR
"""
import subprocess
import sys
from pathlib import Path

import walks as W


def blobs_held(repo):
    out = subprocess.run(["git", "-C", str(repo), "cat-file", "--batch-all-objects", "--unordered",
                          "--batch-check=%(objecttype)"], capture_output=True, text=True, check=True).stdout
    return out.split().count("blob")


def partial(scratch, name, origin):
    repo = scratch / name
    subprocess.run(["git", "clone", "--quiet", "--filter=blob:none", "--no-checkout", origin.as_uri(), str(repo)],
                   check=True)
    return repo


def main():
    scratch = Path(sys.argv[1]).resolve()
    scratch.mkdir(parents=True, exist_ok=True)
    W.hermetic()
    print(subprocess.run(["git", "--version"], capture_output=True, text=True).stdout.strip())
    origin = scratch / "origin.git"
    subprocess.run(["git", "clone", "--quiet", "--no-local", "--bare", str(W.REPO), str(origin)], check=True)
    subprocess.run(["git", "-C", str(origin), "config", "uploadpack.allowFilter", "true"], check=True)
    one, two = partial(scratch, "for-batched", origin), partial(scratch, "for-tools", origin)
    sources = W.HERE_SOURCES
    start = blobs_held(one)
    cand = W.batched(one, sources)
    after_batched = blobs_held(one)
    ref = W.reference(two, sources)
    after_tools = blobs_held(two)
    diffs = W.differences(ref, cand)
    pairs = sum(len(v["mainline"]) + len(v["full"]) for v in ref[0].values())
    print(f"{len(sources)} sources, (commit, blob) pairs {pairs}, differences {len(diffs)}")
    print(f"blobs held: a fresh partial clone {start}; after the batched walk {after_batched}; after the tools' "
          f"own walks (a second fresh partial clone) {after_tools}")
    return 1 if diffs else 0


if __name__ == "__main__":
    sys.exit(main())
