#!/usr/bin/env python3
"""BL-117: condense a git trace2 event file (GIT_TRACE2_EVENT, one JSON object per line, every git process of a
run at every nesting level) into per-signature counts and wall time. Streams the file; stdlib only.

Usage: summarize_trace.py TRACE.jsonl OUT.json

A process's time is `exit.t_abs - start.t_abs` (git's own clock). A signature is `git <subcommand> <its flags>`,
with every path, revision and flag VALUE dropped, so the same walk over two files is one signature.
`inclusive` marks subcommands that start other processes (hooks, clones, merges): their time contains
the time of what they ran, so it is reported but never added to a leaf total.
"""
import collections, json, sys

INCLUSIVE = {"commit", "clone", "merge", "rebase", "pull", "fetch", "push", "gc", "maintenance", "cherry-pick",
             "checkout", "switch", "am", "bisect", "submodule", "worktree", "upload-pack", "receive-pack"}
start = {}      # sid -> (t_abs, argv)
name = {}       # sid -> cmd_name
agg = collections.defaultdict(lambda: [0, 0.0, 0.0])
nproc = 0


def sig(argv, cmd):
    flags = []
    for a in argv[1:]:
        if a == "--":
            break
        if a.startswith("--"):
            flags.append(a.split("=", 1)[0])
        elif a.startswith("-") and len(a) > 1 and not a.startswith("-C") and a != "-c":
            flags.append(a)
    # drop the global options the argv carries before the subcommand
    flags = [f for f in flags if f not in ("--no-pager", "--no-optional-locks", "--no-replace-objects")]
    return "git " + cmd + (" " + " ".join(sorted(set(flags))[:5]) if flags else "")


for line in open(sys.argv[1], errors="replace"):
    try:
        e = json.loads(line)
    except ValueError:
        continue
    ev = e.get("event")
    sid = e.get("sid")
    if ev == "start":
        start[sid] = (e.get("t_abs", 0.0), e.get("argv", []))
    elif ev == "cmd_name":
        name[sid] = e.get("name", "?")
    elif ev == "exit" and sid in start:
        t0, argv = start.pop(sid)
        dur = max(0.0, e.get("t_abs", 0.0) - t0) if "t_abs" in e else 0.0
        cmd = name.pop(sid, "?")
        s = sig(argv, cmd)
        a = agg[s]
        a[0] += 1
        a[1] += dur
        a[2] = max(a[2], dur)
        nproc += 1

by_cmd = collections.defaultdict(lambda: [0, 0.0])
for s, (n, tot, mx) in agg.items():
    c = s.split(" ")[1]
    by_cmd[c][0] += n
    by_cmd[c][1] += tot
leaf = sum(v[1] for c, v in by_cmd.items() if c not in INCLUSIVE)
json.dump({
    "git_processes": nproc,
    "leaf_seconds": round(leaf, 2),
    "by_subcommand": {c: {"n": v[0], "total_s": round(v[1], 2), "inclusive": c in INCLUSIVE}
                      for c, v in sorted(by_cmd.items(), key=lambda kv: -kv[1][1])},
    "signatures": {s: {"n": n, "total_s": round(t, 2), "mean_s": round(t / n, 4), "max_s": round(m, 3)}
                   for s, (n, t, m) in sorted(agg.items(), key=lambda kv: -kv[1][1])[:60]},
}, open(sys.argv[2], "w"), indent=1)
print(f"{nproc} git processes; leaf (non-inclusive) git seconds {leaf:.1f}")
