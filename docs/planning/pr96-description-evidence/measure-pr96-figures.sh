#!/usr/bin/env bash
# measure-pr96-figures.sh -- every figure the corrected PR #96 description states, measured at the PR head.
#
# Fork only; not distributed. Usage, from the repository root:
#   bash docs/planning/pr96-description-evidence/measure-pr96-figures.sh [HEAD-SHA] [RATCHET-OUTPUT-FILE] > figures-output.txt
#   HEAD-SHA     the head of PR #96 (default b4af3293448c9ba3fb4cc0f92650fb8607ce3c29)
#   RATCHET-OUTPUT-FILE  the saved output of `python3 starter-kit/quality_ratchet.py --run` on that head
#                (that run is the whole suite and takes minutes: it is made once, serially, and quoted here)
# The static figures are read from git objects, not from a working tree. The three suites run in throwaway
# `--no-local` clones, one after another (parallel suites trip GitHub's rate limit). RUN_SLOW=0 skips the
# two slow ones (`bin/tests.sh`, the dashboard tests with a manifest row).
set -u
cd "$(git rev-parse --show-toplevel)" || exit 2
H=${1:-b4af3293448c9ba3fb4cc0f92650fb8607ce3c29}
RATCHET=${2:-}
O=ad5c980f   # the PR's second commit: the head the description was written against
B=f34769f3   # the PR's merge base with the head the description was written against
EMPTY=4b825dc642cb6eb9a060e54bf8d69288fbee4904
TOOL=starter-kit/close_out_report.py; TESTS=tools/test_close_out_report.py
git cat-file -e "$H^{commit}" || { echo "no such commit: $H" >&2; exit 2; }
sec() { printf '\n===== %s\n' "$1"; }

sec "head, second commit, base"
git log --format='%h %s' -1 "$H" | cut -c1-110; git log --format='%h %s' -1 "$O" | cut -c1-110; git log --format='%h %s' -1 "$B" | cut -c1-110
echo "commits past the base: $(git rev-list --count "$B..$H")"

sec "lines, tool and tests: head | second commit"
for p in $TOOL $TESTS; do printf '%s: %s | %s\n' "$p" "$(git show "$H:$p" | wc -l | tr -d ' ')" "$(git show "$O:$p" | wc -l | tr -d ' ')"; done

sec "gate floors: base | second commit | head"
for r in "$B" "$O" "$H"; do
  git show "$r:.quality-gates.json" | python3 -c "
import json, sys
g = json.load(sys.stdin); g = g.get('gates', g)
print('$r'[:8], len(g), 'gates', [(x['name'], x.get('threshold')) for x in g if x['name'] in ('tests-sh-passed', 'close-out-report-unit-tests')])"
done

sec "files the three commits change, and which commit touched each"
git diff --stat "$B" "$H" | cat
for p in starter-kit/SAFEGUARDS.md starter-kit/BOOTSTRAP.md README.md CLAUDE.md CHANGELOG.md bin/tests.sh .quality-gates.json; do
  printf '%-30s' "$p"; git log --format=%h "$B..$H" -- "$p" | tr '\n' ' '; echo; done

sec "byte and line deltas: base -> head"
a=$(git show "$B:starter-kit/SAFEGUARDS.md" | wc -c); b=$(git show "$H:starter-kit/SAFEGUARDS.md" | wc -c); echo "SAFEGUARDS.md bytes $a -> $b (+$((b - a)))"
a=$(git show "$B:starter-kit/BOOTSTRAP.md" | wc -l); b=$(git show "$H:starter-kit/BOOTSTRAP.md" | wc -l); echo "BOOTSTRAP.md lines $a -> $b (+$((b - a)))"
git show "$H:starter-kit/BOOTSTRAP.md" | python3 -c "
import sys, re, json
for m in re.finditer(r'\`\`\`json\n(.*?)\`\`\`', sys.stdin.read(), re.S):
    if 'close_out_report' in m.group(1): print('BOOTSTRAP snippet parses as JSON; hooks:', sorted(json.loads(m.group(1))['hooks']))"

sec "CHANGELOG entries the PR adds"
git diff "$B" "$H" -- CHANGELOG.md | grep -c '^+### '
git diff "$B" "$H" -- CHANGELOG.md | grep '^+### ' | cut -c1-120

sec "the tool at the head: version, lint rules, exit codes, first-session text, FIELD_MAX"
git show "$H:$TOOL" | grep -n '^__version__\|^FIRST =\|^FIELD_MAX\|^TOTAL_MAX\|errs.append("R\|errs.append(f"R\|return 1 if errs' | cut -c1-130

sec "the tests at the head: twelve parity ledgers, mutants"
git show "$H:$TESTS" | python3 -c "
import sys, re
s = sys.stdin.read()
i = s.index('fixtures = {'); j = s.index('\n        }', i)
print('parity fixtures:', len(re.findall(r'^            \"', s[i:j], re.M)))
i = s.index('HOOK_MUTANTS = ['); j = s.index('\n]\n', i)
print('hook mutants at the head:', len(re.findall(r'^    \(\"', s[i:j], re.M)))"
git show "$O:$TESTS" | python3 -c "
import sys, re
s = sys.stdin.read(); i = s.index('HOOK_MUTANTS = ['); j = s.index('\n]\n', i)
print('hook mutants at the second commit:', len(re.findall(r'^    \(\"', s[i:j], re.M)))"

W=$(mktemp -d)
git clone -q --no-local . "$W/head" && git -C "$W/head" checkout -q "$H" || exit 2
sec "close-out suite on a clean clone of the head: tests, mutant tests, complete receipts the property test reads"
( cd "$W/head" && python3 -I -B "$TESTS" -v > "$W/suite.txt" 2>&1; tail -3 "$W/suite.txt"; echo "test_mutant tests: $(grep -c 'test_mutant' "$W/suite.txt")"
  python3 -I - <<'PY'
import glob, sys, importlib.util
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("cor", "starter-kit/close_out_report.py")
cor = importlib.util.module_from_spec(spec); spec.loader.exec_module(cor)
n = 0
for p in ["HANDOFFS.md"] + sorted(glob.glob("docs/archive/HANDOFFS*.md")):
    n += sum(1 for r in cor.parse_receipts(open(p, encoding="utf-8").read()) if r.get("status") == "complete")
print("complete receipts in the head's ledger and archives:", n)
PY
)

if [ "${RUN_SLOW:-1}" = 1 ]; then
  sec "bin/tests.sh on a clean clone of the head (summary)"
  ( cd "$W/head" && bash bin/tests.sh > "$W/tests-sh.txt" 2>&1; echo "exit $?"; tail -2 "$W/tests-sh.txt" )
  sec "a manifest row for the tool: tools/test_methodology_dashboard.py without it, then with it"
  ( cd "$W/head" && python3 -I -B tools/test_methodology_dashboard.py 2>&1 | tail -3
    python3 - <<'PY'
p = "bin/_manifest.py"; s = open(p).read()
a = '    ("starter-kit/quality_ratchet.py", "quality_ratchet.py", TRACKED),\n'
assert s.count(a) == 1
open(p, "w").write(s.replace(a, a + '    ("starter-kit/close_out_report.py", "close_out_report.py", TRACKED),\n'))
PY
    python3 -I -B tools/test_methodology_dashboard.py > "$W/dash.txt" 2>&1
    tail -3 "$W/dash.txt"; grep -E '^(FAIL|ERROR):' "$W/dash.txt" | sed 's/ (.*//' | sort | uniq -c )
fi

if [ -n "$RATCHET" ]; then
  sec "quality_ratchet.py --run on a clean clone of the head (quoted from $RATCHET)"
  grep -E 'quality_ratchet:|pass|fail|unmeasured' "$RATCHET" | tail -6 | sed $'s/\x1b\\[[0-9;]*m//g' | cut -c1-160
fi

sec "merge trials, each ours + the head: GitHub's view (no merge=union)"
measure() {   # <ours> <theirs>: exit, conflict regions, files
  local out rc tree total=0 n f detail=""
  out=$(git --attr-source=$EMPTY merge-tree --write-tree --name-only "$1" "$2" 2>&1); rc=$?
  tree=$(printf '%s\n' "$out" | head -1)
  if [ "$rc" -eq 1 ]; then
    for f in $(printf '%s\n' "$out" | sed -n '2,/^$/p' | grep -v '^$'); do
      n=$(git show "$tree:$f" | grep -c '^<<<<<<<'); total=$((total + n)); detail="$detail $f:$n"; done
  fi
  echo "exit=$rc regions=$total${detail:+ [$detail ]}"
}
echo "upstream/main $(git rev-parse --short upstream/main): $(measure upstream/main "$H")"
for n in 98 99 102 103; do
  sha=$(gh pr view "$n" --repo KJ5HST/methodology --json headRefOid --jq .headRefOid)
  git cat-file -e "$sha^{commit}" 2>/dev/null || git fetch -q upstream "pull/$n/head"
  echo "#$n ${sha:0:8}: $(measure "$sha" "$H")"
done
sec "the maintainer's view: a real merge of the head into upstream/main, upstream's own .gitattributes"
git init -q "$W/trial" && git -C "$W/trial" fetch -q "$PWD" refs/remotes/upstream/main:refs/heads/um refs/heads/feat/close-out-report-tool:refs/heads/h96
[ "$(git -C "$W/trial" rev-parse h96)" = "$H" ] || { echo "branch feat/close-out-report-tool is not at $H" >&2; exit 2; }
git -C "$W/trial" checkout -q um && git -C "$W/trial" -c user.email=t@example.invalid -c user.name=trial merge --no-edit h96 > "$W/merge.txt" 2>&1
echo "merge exit $?"; tail -2 "$W/merge.txt"
git -C "$W/trial" show um:.gitattributes | grep -v '^#' | grep .
rm -rf "$W"
