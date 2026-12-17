#!/usr/bin/env python3
"""Negative controls for the S488 prototype, in a SCRATCH clone of the prototype commit (never the repository).
Usage: controls.py <proto-clone-root>
C1  a suite with one injected failing test: suite_run returns non-zero, Test 18 reads FAIL, and the count line
    still prints (55 + 1): the colour is carried by tests-sh-failed exactly as before, the count by the gate.
C2  the ratchet reads the nine gates from a CANNED output of `bash bin/tests.sh`: a missing line, a line that
    says `none`, a count under the floor, and a good line.
C3  a suite that crashes before it prints a count: exit non-zero and `none`."""
import json, os, re, subprocess, sys, importlib.util

root = sys.argv[1]
env = dict(os.environ, METHODOLOGY_REMOTE_CHECK="0")

def sh(script, **kw):
    return subprocess.run(["bash", "-c", script], cwd=root, env=env, capture_output=True, text=True,
                          stdin=subprocess.DEVNULL, **kw)

# ---- C1
suite = os.path.join(root, "tools", "test_upstream_news.py")
src = open(suite, encoding="utf-8").read()
guard = 'if __name__ == "__main__":'
assert src.count(guard) == 1
open(suite, "w", encoding="utf-8").write(src.replace(
    guard, "class TestInjected(unittest.TestCase):\n    def test_injected_failure(self):\n        self.fail('injected')\n\n\n" + guard))
body = r'''
set -uo pipefail
BIN=bin; METHODOLOGY="$PWD"; PASS=0; FAIL=0; SKIP=0
pass() { echo "  PASS: $*"; PASS=$((PASS+1)); }
fail() { echo "  FAIL: $*"; FAIL=$((FAIL+1)); }
eval "$(sed -n '/^suite_run() {/,/^}/p' bin/tests.sh)"
if suite_run upstream-news-unit-tests python3 "$METHODOLOGY/tools/test_upstream_news.py"; then
    pass "upstream read-back (bin/upstream-news) unit tests green"
else
    fail "upstream read-back (bin/upstream-news) unit tests failed"
fi
echo "== Summary: $PASS passed, $FAIL failed, $SKIP skipped =="
'''
r = sh(body)
print("C1 (one injected failing test in test_upstream_news.py):")
print("\n".join("   " + l for l in r.stdout.splitlines()))
open(suite, "w", encoding="utf-8").write(src)  # restore

# ---- C2 / C3
spec = importlib.util.spec_from_file_location("qr", os.path.join(root, "starter-kit", "quality_ratchet.py"))
qr = importlib.util.module_from_spec(spec); sys.modules["qr"] = qr; spec.loader.exec_module(qr)
cfg = json.load(open(os.path.join(root, ".quality-gates.json")))
gates = {g["name"]: g for g in cfg["gates"]}
g = gates["dashboard-unit-tests"]
cmd = g["command"]
print(f"\nC2 gate dashboard-unit-tests: command {cmd!r}, extract {g['extract']!r}, floor {g['threshold']}")
def read(label, text, rc=0):
    r = qr.measure_gate(root, g, 600, memo={cmd: (rc, text, "", False, 600)})
    print(f"   {label:62s} -> {r['status']:10s} measured={r['measured']} {r['note']}")
read("the line present, 397", "x\n  suite-count: dashboard-unit-tests 397\ny\n")
read("the line absent", "x\n  suite-count: trimmer-unit-tests 337\ny\n")
read("the line says none (no 'Ran N tests' line)", "  suite-count: dashboard-unit-tests none\n", rc=1)
read("the count under the floor (396 < 397)", "  suite-count: dashboard-unit-tests 396\n")
read("the line of ANOTHER gate with the number 397", "  suite-count: trimmer-unit-tests 397\n")
print("\nC3 a suite that crashes before it prints a count:")
r = sh(r'''eval "$(sed -n '/^suite_run() {/,/^}/p' bin/tests.sh)"; suite_run demo python3 -c "import sys; sys.stderr.write('ImportError\n'); sys.exit(1)"; echo "exit $?"''')
print("\n".join("   " + l for l in r.stdout.splitlines()))
