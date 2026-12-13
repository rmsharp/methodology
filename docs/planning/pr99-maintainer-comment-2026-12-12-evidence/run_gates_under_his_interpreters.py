"""Every gate command of #99's head except the shell suite, one at a time, under macOS's own Python.

Usage:  /usr/bin/python3 run_gates_under_his_interpreters.py <clone of #99's head> <scratch directory>

Reads `.quality-gates.json` in the clone, runs each distinct gate command (the two shell-suite gates are
skipped: run_suite_under_his_interpreters.sh does that, and bin/tests.sh does not parse under bash 3.2 at
this head) with PATH=/usr/bin:/bin:/usr/sbin:/sbin and a limit of the gate's timeout_seconds (1,500 s when
it declares none), and writes <scratch>/gates.tsv: name, command, exit code, seconds, the last three output
lines. <scratch>/gates.done appears at the end. Nothing in the clone is edited.
"""
import json
import os
import subprocess
import sys
import time

clone, scratch = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
os.chdir(clone)
env = dict(os.environ, PATH="/usr/bin:/bin:/usr/sbin:/sbin", PYTHONDONTWRITEBYTECODE="1")
gates = json.load(open(".quality-gates.json"))["gates"]
seen = set()
if os.path.exists(scratch + "/gates.done"):
    os.remove(scratch + "/gates.done")
with open(scratch + "/gates.tsv", "w") as out:
    for g in gates:
        cmd = g["command"]
        if cmd == "bash bin/tests.sh" or cmd in seen:
            continue
        seen.add(cmd)
        t0 = time.time()
        try:
            r = subprocess.run(cmd, shell=True, capture_output=True, text=True, env=env,
                               timeout=g.get("timeout_seconds", 1500))
            rc, tail = r.returncode, (r.stdout + r.stderr).strip().splitlines()[-3:]
        except subprocess.TimeoutExpired:
            rc, tail = "TIMEOUT", []
        out.write("%s\t%s\t%s\t%.0fs\t%s\n" % (g["name"], cmd, rc, time.time() - t0,
                                              " | ".join(x[:140] for x in tail)))
        out.flush()
open(scratch + "/gates.done", "w").write("done\n")
