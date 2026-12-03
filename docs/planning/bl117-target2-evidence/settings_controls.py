#!/usr/bin/env python3
"""BL-117 target 2: two checks compare_history.py's section 7 does not make.

1. `--no-show-signature` is needed: with it left out, under `log.showSignature=true`, the batched walk differs
   from the tools (this repository holds signed commits; the tools' own answer does not move).
2. What `log.follow=true` takes from the tools' own walks (which commits, on which walk), and whether it moves
   the batched walk when that is given one path only.

Usage: python3 settings_controls.py        reads this checkout; the settings are given through the environment
"""
import os
import subprocess

import walks as W


def setting(key, value):
    os.environ.update({"GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": key, "GIT_CONFIG_VALUE_0": value})


def revs(*args):
    return subprocess.run(["git", "-C", str(W.REPO), *args], capture_output=True, text=True, check=True).stdout


def main():
    W.hermetic()
    print(revs("--version").strip())
    signed = {line.split()[0] for line in revs("log", "--all", "--format=%H %G?").splitlines()
              if len(line.split()) == 2 and len(line.split()[0]) == 40 and line.split()[1] != "N"}
    clean = W.reference(W.REPO, W.HERE_SOURCES)
    listed = {commit for walks in W.batched(W.REPO, W.HERE_SOURCES).values() for commit, _blob in walks["full"]}
    print(f"signed commits on any ref: {len(signed)}; of them listed by the full walk from HEAD: {len(listed & signed)}")
    without = tuple(flag for flag in W.COMMON if flag != "--no-show-signature")
    for value in ("false", "true"):
        setting("log.showSignature", value)
        tools = W.reference(W.REPO, W.HERE_SOURCES)
        print(f"log.showSignature={value:<5}  the tools' own answer moved: {tools != clean}; batched walk differs: "
              f"{len(W.differences(tools, W.batched(W.REPO, W.HERE_SOURCES)))} with --no-show-signature, "
              f"{len(W.differences(tools, W.batched(W.REPO, W.HERE_SOURCES, common=without)))} without it")
    setting("log.follow", "false")
    before = W.reference(W.REPO, W.TRACKED_SOURCES)[0]
    setting("log.follow", "true")
    after = W.reference(W.REPO, W.TRACKED_SOURCES)[0]
    merges = set(revs("rev-list", "--all", "--min-parents=2").split())
    print(f"the tools' walks over {len(W.TRACKED_SOURCES)} tracked sources, log.follow=true against false, "
          f"counting (commit, source) entries:")
    for walk in ("mainline", "full"):
        pairs = [({c for c, _ in before[s][walk]}, {c for c, _ in after[s][walk]}) for s in W.TRACKED_SOURCES]
        lost = sum(len(b - a) for b, a in pairs)
        print(f"  {walk:<8}  lost {lost:>4} (merge commits: {sum(len((b - a) & merges) for b, a in pairs)}); "
              f"gained {sum(len(a - b) for b, a in pairs)}; merge entries before {sum(len(b & merges) for b, _ in pairs)}, "
              f"after {sum(len(a & merges) for _, a in pairs)}")
    one = ["starter-kit/SESSION_RUNNER.md"]
    counts = {}
    for value in ("false", "true"):
        setting("log.follow", value)
        counts[value] = len(W.batched(W.REPO, one)[one[0]]["full"])
    print(f"the batched walk given ONE path ({one[0]}), full-walk commits: setting off {counts['false']}, "
          f"on {counts['true']}")


if __name__ == "__main__":
    main()
