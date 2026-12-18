#!/usr/bin/env bash
# Facts quoted in draft 16 of the description of pull request 99 that no earlier script saved (draft 15's script, with the
# branch's head moved to f1fa1d2 and the four commits after a90490c described by their own numbers).
# Run from the root of the repository that holds the branch:  bash pr4c-draft16-facts.sh > pr4c-draft16-facts-output.txt
set -u
B=feat/methodology-directory
echo "== commits on the branch, and its head"
echo "commits: $(git rev-list --count 85b8d40..$B)   head: $(git rev-parse --short=7 $B)"
echo
echo "== the commits after the time-budget commit a90490c: number on the branch, hash, what each changes (git show --shortstat)"
n=$(git rev-list --count 85b8d40..a90490cc)
for c in $(git rev-list --reverse a90490cc..$B); do
  n=$((n + 1)); printf '%s  %s  %s\n' "$n" "$(git rev-parse --short=7 $c)" "$(git show --shortstat --format=%s $c | tr '\n' ' ' | sed 's/  */ /g')"
done
echo
echo "== the head differs from a90490c in these files only"
git diff --stat a90490cc $B | cat
echo
echo "== bin/migrate-layout at the head: its length, and the line of RENAME_FLOOR"
echo "bin/migrate-layout: $(git show $B:bin/migrate-layout | wc -l | tr -d ' ') lines; tools/test_migrate_layout.py: $(git show $B:tools/test_migrate_layout.py | wc -l | tr -d ' ') lines"
git show $B:bin/migrate-layout | grep -n '^RENAME_FLOOR = '
echo
echo "== 518ac08: lines added and removed per file (git show --numstat)"
git show --numstat --format= 518ac08 | awk '{printf "%s added, %s removed  %s\n",$1,$2,$3; a[$3]=$1; r[$3]=$2}
  END{printf "dashboard, one copy: %d changed lines (%d + %d)\n", a["tools/methodology_dashboard.py"]+r["tools/methodology_dashboard.py"], a["tools/methodology_dashboard.py"], r["tools/methodology_dashboard.py"];
      printf "dashboard tests:     %d changed lines (%d + %d)\n", a["tools/test_methodology_dashboard.py"]+r["tools/test_methodology_dashboard.py"], a["tools/test_methodology_dashboard.py"], r["tools/test_methodology_dashboard.py"]}'
echo
echo "== the head differs from the commit before the time-budget commit only here"
git diff --stat 8750d2bf a90490cc | tail -3
echo
echo "== the runner's token ceiling in .context-budget.json at the head (f1fa1d2)"
git show $B:.context-budget.json | grep -n '"max_tokens": 18900'
echo
echo "== thresholds the two readings compare (head's .quality-gates.json)"
git show $B:.quality-gates.json | python3 -I -c "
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
