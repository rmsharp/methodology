#!/usr/bin/env python3
"""BL-117 profile harness: time every gate command of a project's .quality-gates.json, serially, the way
quality_ratchet.py runs one (cwd = project root, shell=True, stdout and stderr captured by pipes, its own
process group), WITHOUT changing a command and without a kill at the gate's budget (so a gate that outlives
its `timeout_seconds` is measured and flagged, not cut). The ratchet's per-run memo is reproduced: a command
string already run is not run again (tests.sh once, the migration suite once).

Usage: profile_gates.py ROOT OUTDIR [--only name,name] [--tag LABEL]

Writes OUTDIR/profile.json (rewritten after every gate), OUTDIR/<n>-<slug>.out|.err, and OUTDIR/done at the end.
For `bash bin/tests.sh` it stamps the elapsed second of every `== Test` header line, so the time of each test
section is recoverable without touching the script.
"""
import json, os, platform, re, subprocess, sys, threading, time

root, outdir = sys.argv[1], sys.argv[2]
only = None
tag = ""
args = sys.argv[3:]
while args:
    a = args.pop(0)
    if a == "--only":
        only = set(args.pop(0).split(","))
    elif a == "--tag":
        tag = args.pop(0)
os.makedirs(outdir, exist_ok=True)
cfg = json.load(open(os.path.join(root, ".quality-gates.json")))
DEFAULT_TIMEOUT = 600


def sh(cmd):
    try:
        return subprocess.run(cmd, shell=True, capture_output=True, text=True).stdout.strip()
    except Exception as e:  # noqa
        return f"?{e}"


env = {
    "tag": tag,
    "started": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
    "head": sh(f"git -C '{root}' rev-parse --short=12 HEAD"),
    "python": platform.python_version(),
    "cpu": sh("sysctl -n machdep.cpu.brand_string"),
    "cores": os.cpu_count(),
    "os": sh("sw_vers -productVersion"),
    "load_at_start": os.getloadavg(),
}


def slug(s):
    return re.sub(r"[^A-Za-z0-9]+", "-", s).strip("-")[:48]


def run_once(cmd, n):
    marks = []  # (elapsed seconds, '== ...' header line)
    t0 = time.monotonic()
    p = subprocess.Popen(cmd, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
                         shell=True, start_new_session=True)
    errbuf = []
    th = threading.Thread(target=lambda: errbuf.append(p.stderr.read()), daemon=True)
    th.start()
    outlines = []
    for line in p.stdout:
        outlines.append(line)
        if line.startswith("== "):
            marks.append((round(time.monotonic() - t0, 3), line.rstrip("\n")))
    rc = p.wait()
    th.join()
    wall = time.monotonic() - t0
    base = os.path.join(outdir, f"{n:02d}-{slug(cmd)}")
    open(base + ".out", "w").write("".join(outlines))
    open(base + ".err", "w").write("".join(errbuf))
    return rc, wall, marks, "".join(outlines), "".join(errbuf)


rows = []
memo = {}
n = 0
for g in cfg["gates"]:
    n += 1
    if only and g["name"] not in only:
        continue
    cmd = g["command"]
    budget = g.get("timeout_seconds", DEFAULT_TIMEOUT)
    row = {"n": n, "gate": g["name"], "command": cmd, "budget_s": budget}
    if cmd in memo:
        row.update({"shared_with": memo[cmd], "wall_s": 0.0, "ran": False})
        rows.append(row)
        continue
    la0 = os.getloadavg()[0]
    started = time.strftime("%H:%M:%S")
    rc, wall, marks, out, err = run_once(cmd, n)
    la1 = os.getloadavg()[0]
    memo[cmd] = g["name"]
    row.update({"ran": True, "rc": rc, "wall_s": round(wall, 3), "load_before": round(la0, 2),
                "load_after": round(la1, 2), "clock_start": started,
                "over_budget": wall > budget, "budget_used_pct": round(100 * wall / budget, 1)})
    m = re.search(r"Ran (\d+) tests? in ([0-9.]+)s", err)
    if m:
        row["unittest_n"] = int(m.group(1))
        row["unittest_s"] = float(m.group(2))
    if marks:
        row["sections"] = marks
    rows.append(row)
    json.dump({"env": env, "rows": rows}, open(os.path.join(outdir, "profile.json"), "w"), indent=1)
    print(f"{n:2d} {g['name']:<34} {wall:9.2f}s  rc={rc}  load {la0:.1f}->{la1:.1f}", flush=True)

env["finished"] = time.strftime("%Y-%m-%dT%H:%M:%S%z")
env["load_at_end"] = os.getloadavg()
json.dump({"env": env, "rows": rows}, open(os.path.join(outdir, "profile.json"), "w"), indent=1)
total = sum(r["wall_s"] for r in rows)
print(f"TOTAL serial wall (memo applied): {total:.1f}s = {total/60:.2f} min", flush=True)
open(os.path.join(outdir, "done"), "w").write(str(total) + "\n")
