#!/usr/bin/env bash
# Facts quoted in draft 15 of the description of pull request 99 that no earlier script saved.
# Run from the root of the repository that holds the branch:  bash pr4c-draft15-facts.sh > pr4c-draft15-facts-output.txt
set -u
B=feat/methodology-directory
echo "== commits on the branch, and its head"
echo "commits: $(git rev-list --count 85b8d40..$B)   head: $(git rev-parse --short=7 $B)"
echo
echo "== 518ac08: lines added and removed per file (git show --numstat)"
git show --numstat --format= 518ac08 | awk '{printf "%s added, %s removed  %s\n",$1,$2,$3; a[$3]=$1; r[$3]=$2}
  END{printf "dashboard, one copy: %d changed lines (%d + %d)\n", a["tools/methodology_dashboard.py"]+r["tools/methodology_dashboard.py"], a["tools/methodology_dashboard.py"], r["tools/methodology_dashboard.py"];
      printf "dashboard tests:     %d changed lines (%d + %d)\n", a["tools/test_methodology_dashboard.py"]+r["tools/test_methodology_dashboard.py"], a["tools/test_methodology_dashboard.py"], r["tools/test_methodology_dashboard.py"]}'
echo
echo "== the head differs from the commit before the time-budget commit only here"
git diff --stat 8750d2bf a90490cc | tail -3
echo
echo "== the runner's token ceiling in .context-budget.json at the head"
git show a90490cc:.context-budget.json | grep -n '"max_tokens": 18900'
echo
echo "== thresholds the two readings compare (head's .quality-gates.json)"
git show a90490cc:.quality-gates.json | python3 -I -c "
import json,sys
g=json.load(sys.stdin)['gates']
items = g if isinstance(g, list) else [dict(name=k, **v) for k, v in g.items()]
for x in items:
    if x.get('name') in ('tests-sh-passed','dashboard-unit-tests','context-budget-unit-tests','trimmer-unit-tests','ratchet-unit-tests','close-out-report-unit-tests','layout-unit-tests','migrate-layout-unit-tests'):
        print('%-32s min %s' % (x['name'], x.get('min', x.get('threshold'))))"
echo
echo "== line 823 of the old head's starter-kit/context_budget.py (the f-string the scanner cut)"
git show 47637be:starter-kit/context_budget.py | sed -n 823p
echo
echo "== bin/check-links on upstream's tip (85b8d40), in a plain export of it"
T="$(mktemp -d)"; git archive 85b8d40 | tar -x -C "$T"
( cd "$T" && python3 bin/check-links 2>&1 | tail -1 )
rm -rf "$T"
