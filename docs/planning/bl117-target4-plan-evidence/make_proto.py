#!/usr/bin/env python3
"""Make the S488 prototype of BL-117 target 4 in a SCRATCH clone (never in the repository).

Usage: make_proto.py <clone-root>
Edits two files of that clone and nothing else:
  bin/tests.sh         Test 18 runs each of nine suites through `suite_run`, which prints
                       `  suite-count: <gate> <N>` and returns the suite's own exit status.
  .quality-gates.json  the nine gates over those suites take `bash bin/tests.sh` as their command and
                       read their count from that line, so the ratchet's memo runs the suite once.
Every replacement is asserted to match exactly once; the pass/fail text of Test 18 is not touched."""
import json, pathlib, sys

root = pathlib.Path(sys.argv[1])
SUITES = [  # (gate name, suite file)
    ("dashboard-unit-tests", "test_methodology_dashboard.py"),
    ("trimmer-unit-tests", "test_methodology_trim.py"),
    ("context-budget-unit-tests", "test_context_budget.py"),
    ("ratchet-unit-tests", "test_quality_ratchet.py"),
    ("close-out-report-unit-tests", "test_close_out_report.py"),
    ("upstream-news-unit-tests", "test_upstream_news.py"),
    ("layout-unit-tests", "test_layout_resolver.py"),
    ("checker-layout-unit-tests", "test_checker_layouts.py"),
    ("sync-layout-unit-tests", "test_sync_layouts.py"),
]

FUNC = '''# Runs one test suite, prints its test count on a line of its own for a gate to read, and returns the
# suite's own exit status. The count is the FIRST "Ran N tests" line, the one a gate's `extract` reads
# when it runs the suite itself. A here-string, not `echo | sed`: a pipe under pipefail can read as a
# failure when the reader exits early (the BL-97 / BL-133 flake).
suite_run() {
    local gate="$1" out rc n
    shift
    out="$("$@" 2>&1 < /dev/null)"
    rc=$?
    n="$(sed -n 's/^Ran \\([0-9][0-9]*\\) tests.*/\\1/p;/^Ran [0-9]/q' <<<"$out")"
    echo "  suite-count: $gate ${n:-none}"
    return "$rc"
}
'''

p = root / "bin" / "tests.sh"
t = p.read_text(encoding="utf-8")
head = 'echo "== Test 18: dashboard scoring unit tests (BL-5 doc-only reshape) =="\n'
assert t.count(head) == 1
t = t.replace(head, FUNC + head)
for gate, fname in SUITES:
    old = f'if python3 "$METHODOLOGY/tools/{fname}" >/dev/null 2>&1; then\n'
    new = f'if suite_run {gate} python3 "$METHODOLOGY/tools/{fname}"; then\n'
    assert t.count(old) == 1, (fname, t.count(old))
    t = t.replace(old, new)
p.write_text(t, encoding="utf-8")

q = root / ".quality-gates.json"
raw = q.read_text(encoding="utf-8")
cfg = json.loads(raw)
names = {g: f for g, f in SUITES}
n = 0
for g in cfg["gates"]:
    if g["name"] in names:
        assert g["command"] == f"python3 tools/{names[g['name']]}", g
        g["command"] = "bash bin/tests.sh"
        g["extract"] = f"suite-count: {g['name']} (\\d+)"
        n += 1
assert n == 9, n
out = json.dumps(cfg, indent=2, ensure_ascii=False) + ("\n" if raw.endswith("\n") else "")
q.write_text(out, encoding="utf-8")
print("prototype made: 9 suites in bin/tests.sh, 9 gates in .quality-gates.json")
