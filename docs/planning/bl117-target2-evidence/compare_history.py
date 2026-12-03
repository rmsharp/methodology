#!/usr/bin/env python3
"""BL-117 target 2 on the real history: is the batched walk's answer the tools' answer?

Usage: python3 compare_history.py SCRATCH_DIR [--git /usr/bin/git] [--skip-all-paths]

Works on a --mirror clone made in SCRATCH_DIR, whose HEAD it moves; the repository it clones is only read.
Sections: named tips; every merge commit on any ref as a tip; every path any commit ever touched; the broken
forms (positive controls); a commit-graph file, without and with changed-path filters; a shallow clone; user
git settings.  It exits 1 today: under `log.follow=true` the TOOLS' own answer changes (follow_setting.py), so
that one row of section 7 differs.
"""
import argparse
import os
import subprocess
import sys
from pathlib import Path

import walks as W

# upstream main and the six open pull request heads, as read live on 2026-12-03
UPSTREAM_TIPS = {"upstream main": "d50ce290", "#104": "f9af858f", "#103": "30cfc3d5", "#102": "c93f1feb",
                 "#99": "47637be2", "#98": "63f8cf28", "#96": "b4af3293"}

SETTINGS = (("log.follow", "true"), ("diff.renames", "copies"), ("log.showRoot", "false"),
            ("log.diffMerges", "off"), ("log.showSignature", "true"), ("diff.relative", "true"),
            ("core.quotePath", "false"), ("log.decorate", "full"), ("diff.noRenames", "true"))


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True, check=True).stdout


def at(repo, rev):
    git(repo, "update-ref", "--no-deref", "HEAD", rev)


def compare(repo, sources):
    ref = W.reference(repo, sources)
    diffs = W.differences(ref, W.batched(repo, sources))
    entries = sum(len(v["mainline"]) + len(v["full"]) for v in ref[0].values())
    return diffs, entries, ref


def line(label, repo, sources):
    diffs, entries, _ref = compare(repo, sources)
    commits = git(repo, "rev-list", "--count", "HEAD").strip()
    merges = git(repo, "rev-list", "--count", "--merges", "HEAD").strip()
    print(f"  {label:<34} commits {commits:>5}  merges {merges:>3}  sources {len(sources):>4}  "
          f"(commit, blob) pairs {entries:>6}  differences {len(diffs)}", flush=True)
    for source, what in diffs[:5]:
        print(f"      DIFFERS: {source} [{what}]")
    return len(diffs), entries


def main():
    p = argparse.ArgumentParser()
    p.add_argument("scratch")
    p.add_argument("--git", help="run every git command with this binary")
    p.add_argument("--skip-all-paths", action="store_true")
    args = p.parse_args()
    scratch = Path(args.scratch).resolve()
    scratch.mkdir(parents=True, exist_ok=True)
    if args.git:
        shim = scratch / "shim"
        shim.mkdir(exist_ok=True)
        (shim / "git").unlink(missing_ok=True)
        (shim / "git").symlink_to(args.git)
        os.environ["PATH"] = f"{shim}{os.pathsep}{os.environ['PATH']}"
    W.hermetic()
    print(subprocess.run(["git", "--version"], capture_output=True, text=True).stdout.strip())

    fork = git(W.REPO, "rev-parse", "HEAD").strip()
    mirror = scratch / "mirror.git"
    subprocess.run(["git", "clone", "--quiet", "--no-local", "--mirror", str(W.REPO), str(mirror)], check=True)
    print(f"mirror of {W.REPO.name} at {fork[:12]}; commit-graph file present: "
          f"{(mirror / 'objects/info/commit-graph').exists()}")

    tips = {"fork main": fork, **UPSTREAM_TIPS}
    sources = sorted(set(W.HERE_SOURCES).union(*(W.sources_at(mirror, r) for r in tips.values())))
    total = 0

    print(f"\n1. named tips ({len(sources)} sources: every one any of these tips' manifests distributes)")
    for label, rev in tips.items():
        at(mirror, rev)
        total += line(f"{label} {rev[:8]}", mirror, sources)[0]

    merges = git(mirror, "rev-list", "--merges", "--all").split()
    print(f"\n2. every merge commit on any ref, as the tip ({len(merges)} tips)")
    bad = pairs = 0
    for merge in merges:
        at(mirror, merge)
        diffs, entries, _ = compare(mirror, sources)
        bad += len(diffs)
        pairs += entries
        if diffs:
            print(f"  DIFFERS at {merge[:12]}: {diffs[:3]}")
    total += bad
    print(f"  tips {len(merges)}  (commit, blob) pairs {pairs}  differences {bad}", flush=True)

    if not args.skip_all_paths:
        every = sorted({s for s in git(mirror, "-c", "core.quotePath=false", "log", "--all", "--no-renames",
                                       "--pretty=format:", "--name-only").split("\n") if s})
        odd = [s for s in every if any(c in s for c in '*?[\\"')]
        print(f"\n3. every path any commit on any ref ever touched ({len(every)} paths; {len(odd)} with a "
              f"wildcard or quote character; pathspecs read literally)")
        os.environ["GIT_LITERAL_PATHSPECS"] = "1"
        for label in ("fork main", "upstream main"):
            at(mirror, tips[label])
            total += line(label, mirror, every)[0]
        del os.environ["GIT_LITERAL_PATHSPECS"]

    print("\n4. positive controls: forms that leave a flag out, against the same reference "
          "(each differing pair is the comparison catching it)")
    for label in ("fork main", "upstream main"):
        at(mirror, tips[label])
        ref = W.reference(mirror, sources)
        for name, change in W.BROKEN.items():
            diffs = W.differences(ref, W.batched(mirror, sources, **change))
            print(f"  {label:<14} {name:<44} differing (source, walk) pairs {len(diffs):>3} of {3 * len(sources)}")

    print("\n5. with a commit-graph file")
    for graph in (("--reachable",), ("--reachable", "--changed-paths")):
        git(mirror, "commit-graph", "write", *graph)
        for label in ("fork main", "upstream main"):
            at(mirror, tips[label])
            total += line(f"{label}, graph {' '.join(graph)}", mirror, sources)[0]
    (mirror / "objects/info/commit-graph").unlink(missing_ok=True)

    print("\n6. shallow clones")
    at(mirror, fork)
    for depth in (1, 40, 400):
        shallow = scratch / f"shallow{depth}"
        subprocess.run(["git", "clone", "--quiet", "--depth", str(depth), "--branch", "main",
                        mirror.as_uri(), str(shallow)], check=False, capture_output=True)
        if not (shallow / ".git").exists():       # the mirror's HEAD is detached: no default branch to name
            subprocess.run(["git", "clone", "--quiet", "--depth", str(depth), W.REPO.as_uri(), str(shallow)],
                           check=True)
        total += line(f"depth {depth}", shallow, sources)[0]

    print("\n7. one user git setting at a time, fork main")
    at(mirror, fork)
    clean = W.reference(mirror, sources)
    for key, value in SETTINGS:
        os.environ.update({"GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": key, "GIT_CONFIG_VALUE_0": value})
        ref = W.reference(mirror, sources)
        diffs = W.differences(ref, W.batched(mirror, sources))
        moved = len(W.differences(clean, {s: ref[0][s] for s in sources}))
        extra = ""
        if key == "log.showRoot":
            unrooted = tuple(a for a in W.COMMON if a != "--root")
            extra = f"   without --root: {len(W.differences(ref, W.batched(mirror, sources, common=unrooted)))}"
        print(f"  {key + '=' + value:<26} batched vs tools: {len(diffs):>2}   the setting moves the tools' own "
              f"answer: {moved:>2}{extra}", flush=True)
        total += len(diffs)
        for k in ("GIT_CONFIG_COUNT", "GIT_CONFIG_KEY_0", "GIT_CONFIG_VALUE_0"):
            del os.environ[k]

    print(f"\ntotal differences between the batched walk and the tools (sections 1, 2, 3, 5, 6, 7): {total}")
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
