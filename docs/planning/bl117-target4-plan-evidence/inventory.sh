#!/usr/bin/env bash
# The grep inventory behind docs/planning/bl117-target4-plan.md section 2. Run from the repository root:
#   bash docs/planning/bl117-target4-plan-evidence/inventory.sh > docs/planning/bl117-target4-plan-evidence/inventory-output.txt
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"
EXC=(':!docs/archive' ':!docs/planning/*evidence*' ':!CHANGELOG.md' ':!HANDOFFS.md' ':!dashboard.html' ':!dashboard_history.jsonl' ':!docs/planning/pr*' ':!docs/planning/*plan*.md' ':!docs/planning/BACKLOG*' ':!docs/HANDOFFS_ARCHIVE_INDEX.md' ':!.context-budget-history.jsonl')
echo "HEAD $(git rev-parse --short=12 HEAD)"
echo
echo "== 1. Test 18's block in bin/tests.sh: its echo line, the ten commands, the pass lines"
S=$(grep -n '^echo "== Test 18:' bin/tests.sh | cut -d: -f1); E=$(grep -n '^echo "== Test 19:' bin/tests.sh | cut -d: -f1)
echo "block: lines $S to $((E-1))"
sed -n "${S},$((E-1))p" bin/tests.sh | grep -n '^if python3' | sed 's/ >\/dev\/null 2>&1; then//'
echo "pass lines in the block: $(sed -n "${S},$((E-1))p" bin/tests.sh | grep -c '^[[:space:]]*pass ')"
echo
echo "== 2. the gates over the same nine suite commands, and the gates that share one command (the ratchet's memo)"
python3 - <<'PY'
import json, collections
g = json.load(open('.quality-gates.json'))['gates']
print(len(g), "gates declared")
for x in g:
    if x.get('command', '').startswith('python3 tools/test_') or x['name'].startswith('tests-sh'):
        print(f"  {x['name']:30s} {x['direction']} {x['threshold']:<6} {x['command']}   extract={x.get('extract')!r}")
by = collections.defaultdict(list)
for x in g:
    if x.get('command'): by[x['command']].append(x['name'])
print("commands shared by two gates:", {c: n for c, n in by.items() if len(n) > 1})
PY
echo
echo "== 3. live files that name each of the nine suite files (archives, evidence, ledgers, plans and backlog excluded)"
for s in test_methodology_dashboard test_methodology_trim test_context_budget test_quality_ratchet test_close_out_report test_upstream_news test_layout_resolver test_checker_layouts test_sync_layouts; do
  printf '%-28s ' "$s"; git grep -l "$s" -- . "${EXC[@]}" | tr '\n' ' '; echo
done
echo
echo "== 4. code that reads bin/tests.sh as text or by its Test 18 lines"
git grep -nE 'tests\.sh.*read_text|read_text.*tests\.sh|"tests\.sh"|Test 18' -- 'bin/*' 'tools/*.py' 'starter-kit/*.py' '.githooks/*' ':!bin/tests.sh' | cut -c1-200
echo "(the test at tools/test_context_budget.py:1455 reads bin/tests.sh text for ONE line: the export of METHODOLOGY_REMOTE_CHECK=0)"
echo
echo "== 5. is the line token 'suite-count:' used by any live file"
git grep -n 'suite-count:' -- . ':!docs/archive' ':!docs/planning/bl117-target4-plan-evidence' | cut -c1-120 || true
echo "(end)"
echo
echo "== 6. the ratchet: a changed command or extract is a WARNING, a lowered floor or a removed gate is REFUSED; one run per command"
grep -n 'for k in ("command", "extract", "timeout_seconds")' starter-kit/quality_ratchet.py
grep -n 'if memo is not None and cmd in memo' starter-kit/quality_ratchet.py
grep -n 'def test_two_gates_over_one_command_run_it_once' tools/test_quality_ratchet.py
grep -n 'a gate that did not pass keeps its output' starter-kit/quality_ratchet.py
echo
echo "== 7. upstream/main ($(git rev-parse --short=8 upstream/main)): the same duplication, for which suites"
echo "tests.sh Test 18 lines:"; git show upstream/main:bin/tests.sh | grep -n 'python3 "$METHODOLOGY/tools/test_' | sed 's/ >\/dev\/null 2>&1; then//' | cut -c1-120
echo "gates:"; git show upstream/main:.quality-gates.json | python3 -c "
import json, sys
for x in json.load(sys.stdin)['gates']:
    if x.get('command', '').startswith('python3 tools/test_') or x['name'].startswith('tests-sh'): print('  ', x['name'], '|', x['command'])"
