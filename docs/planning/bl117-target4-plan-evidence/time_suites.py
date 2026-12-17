#!/usr/bin/env python3
"""Time the ten commands of bin/tests.sh Test 18 one at a time, serially, in <clone>, as that test runs them
(`METHODOLOGY_REMOTE_CHECK=0`, stdin closed), and read each suite's first "Ran N tests" line.
Then time Test 18 itself: bin/tests.sh lines 1-24 (the header) plus the Test 18 block, as one script.
Usage: time_suites.py <clone-root>"""
import os, re, subprocess, sys, time

root = sys.argv[1]
env = dict(os.environ, METHODOLOGY_REMOTE_CHECK="0")
SUITES = ["test_methodology_dashboard.py", "test_methodology_trim.py", "test_context_budget.py",
          "test_quality_ratchet.py", "test_close_out_report.py", "test_upstream_news.py",
          "test_layout_resolver.py", "test_checker_layouts.py", "test_sync_layouts.py"]

def run(argv):
    t = time.time()
    p = subprocess.run(argv, cwd=root, env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True)
    return time.time() - t, p.returncode, p.stdout + p.stderr

print(f"load at start: {os.getloadavg()}")
rows, total = [], 0.0
for s in SUITES:
    sec, rc, out = run(["python3", os.path.join("tools", s)])
    m = re.search(r"^Ran (\d+) tests", out, re.M)
    rows.append((s, sec, rc, m.group(1) if m else "none"))
    total += sec
sec, rc, out = run(["python3", "tools/test_migrate_layout.py", "TestThePureRules", "TestUsageAndNothingToDo"])
m = re.search(r"^Ran (\d+) tests", out, re.M)
rows.append(("test_migrate_layout.py (two fast classes)", sec, rc, m.group(1) if m else "none"))
total_ten = total + sec
print(f"{'suite':44s} {'seconds':>8s} {'exit':>5s} {'Ran N tests':>12s}")
for s, sec, rc, n in rows:
    print(f"{s:44s} {sec:8.1f} {rc:5d} {n:>12s}")
print(f"{'the nine full suites':44s} {total:8.1f}")
print(f"{'the ten commands':44s} {total_ten:8.1f}")
print(f"load at end of the ten: {os.getloadavg()}")

# Test 18 as bin/tests.sh runs it: the header (lines 1-24) and the block from its echo to its last fi.
lines = open(os.path.join(root, "bin", "tests.sh"), encoding="utf-8").read().split("\n")
start = next(i for i, l in enumerate(lines) if l.startswith('echo "== Test 18:'))
end = next(i for i, l in enumerate(lines) if l.startswith('echo "== Test 19:'))
# the proto defines suite_run just above the Test 18 echo: keep it when present
fn = next((i for i, l in enumerate(lines[:start]) if l.startswith("suite_run()")), None)
body = lines[:24] + (lines[fn - 4:start] if fn is not None else []) + lines[start:end]
path = os.path.join(root, "bin", "_t18_only.sh")
open(path, "w", encoding="utf-8").write("\n".join(body) + '\necho "== Summary: $PASS passed, $FAIL failed, $SKIP skipped =="\n')
sec, rc, out = run(["bash", path])
os.unlink(path)
print(f"\nTest 18 as bin/tests.sh runs it: {sec:.1f} s, exit {rc}")
print("\n".join(l for l in out.splitlines() if l.startswith(("==", "  PASS", "  FAIL", "  SKIP", "  suite-count"))))
print(f"load at end: {os.getloadavg()}")
