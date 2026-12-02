#!/usr/bin/env python3
"""BL-117 suite profiler: run one unittest file exactly as `python3 tools/test_x.py` runs it, and record, WITHOUT
changing the file, (1) each test's wall time and (2) every subprocess a test (or its fixtures) starts directly:
a signature, a count and a time, attributed to the test that was running. The hooks only read the clock.

Usage: profile_suite.py SUITE_FILE OUT_JSON
"""
import atexit, collections, json, os, re, runpy, subprocess, sys, time, unittest

suite = os.path.abspath(sys.argv[1])
out = sys.argv[2]
cur = [None]
tests = collections.OrderedDict()   # id -> {"wall": s, "calls": [(sig, secs)]}
outside = []                        # calls made while no test was running (module and class fixtures)


def sig_of(args):
    if isinstance(args, (list, tuple)):
        a = [str(x) for x in args]
    else:
        return "shell: " + str(args)[:50]
    if not a:
        return "?"
    exe = os.path.basename(a[0])
    if exe == "git":
        i = 1
        while i < len(a):
            if a[i] == "-C":
                i += 2
            elif a[i] == "-c":
                i += 2
            elif a[i].startswith("-"):
                i += 1
            else:
                break
        return "git " + (a[i] if i < len(a) else "")
    if exe.startswith("python"):
        for x in a[1:]:
            if not x.startswith("-"):
                rest = [y for y in a[a.index(x) + 1:] if y.startswith("--")][:1]
                return "python " + os.path.basename(x) + (" " + rest[0] if rest else "")
        return "python"
    if exe in ("bash", "sh"):
        return exe + " " + " ".join(os.path.basename(x) for x in a[1:3])
    return exe


_init = subprocess.Popen.__init__
_wait = subprocess.Popen.wait


def init(self, args, *a, **k):
    self._prof_t0 = time.monotonic()
    self._prof_sig = sig_of(args)
    self._prof_done = False
    _init(self, args, *a, **k)


def wait(self, *a, **k):
    rc = _wait(self, *a, **k)
    if not getattr(self, "_prof_done", True):
        self._prof_done = True
        rec = (self._prof_sig, time.monotonic() - self._prof_t0)
        (tests[cur[0]]["calls"] if cur[0] in tests else outside).append(rec)
    return rc


subprocess.Popen.__init__ = init
subprocess.Popen.wait = wait

_start = unittest.TextTestResult.startTest
_stop = unittest.TextTestResult.stopTest


def start(self, test):
    cur[0] = test.id()
    tests[cur[0]] = {"t0": time.monotonic(), "calls": []}
    _start(self, test)


def stop(self, test):
    _stop(self, test)
    t = tests[cur[0]]
    t["wall"] = time.monotonic() - t.pop("t0")
    cur[0] = None


unittest.TextTestResult.startTest = start
unittest.TextTestResult.stopTest = stop


def dump():
    sigs = collections.defaultdict(lambda: [0, 0.0, 0.0])
    classes = collections.defaultdict(lambda: [0, 0.0, 0, 0.0])  # n tests, wall, calls, call secs
    for tid, t in tests.items():
        cls = ".".join(tid.split(".")[:-1]).replace("__main__.", "")
        c = classes[cls]
        c[0] += 1
        c[1] += t.get("wall", 0.0)
        for s, secs in t["calls"]:
            c[2] += 1
            c[3] += secs
            e = sigs[s]
            e[0] += 1
            e[1] += secs
            e[2] = max(e[2], secs)
    osigs = collections.defaultdict(lambda: [0, 0.0])
    for s, secs in outside:
        osigs[s][0] += 1
        osigs[s][1] += secs
    json.dump({
        "suite": os.path.basename(suite),
        "tests": {k: {"wall": round(v.get("wall", 0), 4), "calls": len(v["calls"]),
                      "call_s": round(sum(x[1] for x in v["calls"]), 4)} for k, v in tests.items()},
        "classes": {k: {"tests": v[0], "wall": round(v[1], 3), "calls": v[2], "call_s": round(v[3], 3)}
                    for k, v in classes.items()},
        "signatures": {k: {"n": v[0], "total_s": round(v[1], 3), "mean_s": round(v[1] / v[0], 4), "max_s": round(v[2], 3)}
                       for k, v in sigs.items()},
        "outside_tests": {k: {"n": v[0], "total_s": round(v[1], 3)} for k, v in osigs.items()},
    }, open(out, "w"), indent=1)


atexit.register(dump)
sys.argv = [suite]
sys.path.insert(0, os.path.dirname(suite))
runpy.run_path(suite, run_name="__main__")
