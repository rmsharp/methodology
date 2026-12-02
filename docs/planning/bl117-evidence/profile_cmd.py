#!/usr/bin/env python3
"""BL-117: one command, broken down by the subprocesses it starts directly.
Usage: profile_cmd.py SCRIPT [ARGS...]   (SCRIPT is a Python file; run as __main__ with ARGS; its stdout is kept)
Prints, to stderr, the wall time and a table: signature, count, total seconds, mean, max. Reads the clock only."""
import collections, os, runpy, subprocess, sys, time

sys.path.insert(0, os.path.dirname(os.path.abspath(sys.argv[1])))
rec = []
_init, _wait = subprocess.Popen.__init__, subprocess.Popen.wait


def sig_of(args):
    if not isinstance(args, (list, tuple)):
        return "shell: " + str(args)[:50]
    a = [str(x) for x in args]
    exe = os.path.basename(a[0])
    if exe == "git":
        i = 1
        while i < len(a) and (a[i] in ("-C", "-c") or a[i].startswith("-")):
            i += 2 if a[i] in ("-C", "-c") else 1
        return "git " + (a[i] if i < len(a) else "")
    return exe + " " + " ".join(os.path.basename(x) for x in a[1:3])


def init(self, args, *a, **k):
    self._t0, self._sig, self._done = time.monotonic(), sig_of(args), False
    _init(self, args, *a, **k)


def wait(self, *a, **k):
    rc = _wait(self, *a, **k)
    if not getattr(self, "_done", True):
        self._done = True
        rec.append((self._sig, time.monotonic() - self._t0))
    return rc


subprocess.Popen.__init__, subprocess.Popen.wait = init, wait
script = os.path.abspath(sys.argv[1])
sys.argv = [script] + sys.argv[2:]
t0 = time.monotonic()
code = 0
try:
    runpy.run_path(script, run_name="__main__")
except SystemExit as e:
    code = e.code or 0
wall = time.monotonic() - t0
agg = collections.defaultdict(lambda: [0, 0.0, 0.0])
for s, secs in rec:
    e = agg[s]
    e[0] += 1
    e[1] += secs
    e[2] = max(e[2], secs)
sys.stderr.write(f"\nWALL {wall:.2f}s, exit {code}, {len(rec)} direct subprocesses, {sum(x[1] for x in rec):.2f}s in them\n")
for s, (n, tot, mx) in sorted(agg.items(), key=lambda kv: -kv[1][1])[:10]:
    sys.stderr.write(f"  {tot:6.2f}s  n={n:4d}  mean {tot/n:6.3f}  max {mx:5.2f}  {s}\n")
sys.exit(code)
