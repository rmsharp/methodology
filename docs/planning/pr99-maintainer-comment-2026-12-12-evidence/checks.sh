#!/bin/bash
# The checks behind docs/planning/pr99-maintainer-comment-2026-12-12.md, as one re-runnable script.
#
#   bash checks.sh <a clone of pull request #99's head, 47637be2> <this repository> <a scratch directory>
#
# Read-only on both repositories: every write goes to the scratch directory. It needs macOS's own
# /bin/bash (3.2.57) and /usr/bin/python3 (3.9.6) to reproduce the maintainer's interpreters; the
# comparison runs use `python3` from PATH (3.12 here). The two longer reproductions are separate scripts
# (repro_reverify.py, repro_links.py) and the whole-suite runs are run_suite_under_his_interpreters.sh
# and run_gates_under_his_interpreters.py.
set -u
CLONE=$(cd "$1" && pwd); REPO=$(cd "$2" && pwd); SCR=$(cd "$3" && pwd)
HEAD99=47637be2; MAIN_NEW=85b8d403; MAIN_OLD=d50ce290
cd "$CLONE" || exit 9

echo "### interpreters"
/bin/bash --version | head -1; /usr/bin/python3 --version; python3 --version; /usr/bin/git --version

echo; echo "### (1) bash 3.2 parse of bin/tests.sh -- 0 parses, 2 is a syntax error"
for rev in $MAIN_OLD $MAIN_NEW $HEAD99; do
  git -C "$REPO" show $rev:bin/tests.sh > "$SCR/tests.$rev.sh"
  /bin/bash -n "$SCR/tests.$rev.sh" > "$SCR/parse.out" 2>&1; rc=$?
  echo "$rev: exit $rc $(head -1 "$SCR/parse.out" | sed 's#.*/##' | cut -c1-90)"
done
echo "fork main (this checkout): exit $(/bin/bash -n "$REPO/bin/tests.sh" >/dev/null 2>&1; echo $?)"
echo "the construct at the PR head, line 1669 (a heredoc inside \$( ), its body holding \\'):"
sed -n '1669p;1673p' "$SCR/tests.$HEAD99.sh" | cut -c1-120
echo "the maintainer's remedy (the script goes to a temp file first), applied to a COPY:"
python3 - "$SCR/tests.$HEAD99.sh" "$SCR/tests.patched.sh" <<'PY'
import sys
s = open(sys.argv[1], encoding="utf-8").read()
head = 'LINE45="$(python3 - "$BIN/tests.sh" "$M45" <<\'PYM45\'\n'
tail = "PYM45\n)\"\n"
a = s.index(head); b = s.index(tail, a) + len(tail)
body = s[a + len(head):b - len(tail)]
new = ('MUT45PY="$(mktemp)"\ncat > "$MUT45PY" <<\'PYM45\'\n' + body + 'PYM45\n'
       'LINE45="$(python3 "$MUT45PY" "$BIN/tests.sh" "$M45")"\nrm -f "$MUT45PY"\n')
open(sys.argv[2], "w", encoding="utf-8").write(s[:a] + new + s[b:])
print("patched: %d bytes of the block become %d" % (b - a, len(new)))
PY
/bin/bash -n "$SCR/tests.patched.sh" >/dev/null 2>&1; echo "bash 3.2 parse of the patched copy: exit $?"

echo; echo "### (2) bin/check-layout-literals under the two interpreters"
/usr/bin/python3 bin/check-layout-literals 2>&1 | grep -E 'error|scanned [0-9]+ files' | cut -c1-160; echo "python 3.9.6: exit ${PIPESTATUS[0]}"
python3 bin/check-layout-literals 2>&1 | grep -E 'error|scanned [0-9]+ files' | cut -c1-160; echo "python 3.12: exit ${PIPESTATUS[0]}"
echo "the line it refuses (starter-kit/context_budget.py:823):"; sed -n '823p' starter-kit/context_budget.py | cut -c1-90

echo; echo "### (3) the 'pathologically deep' dashboard test"
N=test_methodology_dashboard.TestBL88P2TrimmerSourceProbe.test_the_reading_ABSTAINS_rather_than_guesses
( cd tools && /usr/bin/python3 -m unittest $N 2>&1 | grep -E 'AssertionError|^OK|^FAILED|case=' | cut -c1-140 ); echo "(python 3.9.6 above)"
( cd tools && python3 -m unittest $N 2>&1 | grep -E 'AssertionError|^OK|^FAILED' | cut -c1-140 ); echo "(python 3.12 above)"
for rev in $MAIN_OLD $MAIN_NEW $HEAD99; do
  echo "$rev: the case in tools/test_methodology_dashboard.py: $(git -C "$REPO" show $rev:tools/test_methodology_dashboard.py | grep -c 'pathologically deep'); _parse_trim_ledgers in the dashboard: $(git -C "$REPO" show $rev:starter-kit/methodology_dashboard.py | grep -c 'def _parse_trim_ledgers')"
done
echo "the commit that added both: $(git -C "$REPO" log --format='%h %s' -S'pathologically deep' $HEAD99 -- tools/test_methodology_dashboard.py | cut -c1-90)"

echo; echo "### (5) close_out_report.py"
for rev in $MAIN_OLD $MAIN_NEW $HEAD99; do
  echo "$rev: starter-kit/close_out_report.py present: $(git -C "$REPO" ls-tree -r --name-only $rev | grep -c 'starter-kit/close_out_report.py')"
done
echo "code sites naming HANDOFFS.md by its root path, upstream main $MAIN_NEW:"
git -C "$REPO" show $MAIN_NEW:starter-kit/close_out_report.py | grep -nE 'ledger="HANDOFFS.md"|join\(top, "HANDOFFS.md"\)|default="HANDOFFS.md"' | cut -c1-110
echo "the hook opens the ledger without a guard (line 217-218), and its docstring says 'May raise: the CLI swallows it':"
git -C "$REPO" show $MAIN_NEW:starter-kit/close_out_report.py | grep -nE 'May raise: the CLI swallows it|ledger = os.path.join\(top' | cut -c1-120

echo; echo "### rebase: a trial merge of the PR head into upstream main $MAIN_NEW (git merge-tree, nothing written to a ref)"
T=$(git -C "$REPO" merge-tree --write-tree --name-only $MAIN_NEW $HEAD99 2>/dev/null | head -1)
git -C "$REPO" merge-tree --write-tree --name-only $MAIN_NEW $HEAD99 2>/dev/null | sed -n '2,/^$/p' | grep -v '^$'
for f in .quality-gates.json bin/tests.sh starter-kit/methodology_trim.py tools/test_methodology_trim.py; do
  echo "  $f: $(git -C "$REPO" show $T:$f | grep -c '^<<<<<<<') conflict hunk(s)"
done
echo "commits on the PR branch over its old base: $(git -C "$REPO" rev-list --count $MAIN_OLD..$HEAD99); over upstream main now: $(git -C "$REPO" rev-list --count $MAIN_NEW..$HEAD99)"
echo "gates in .quality-gates.json at the PR head: $(python3 -c "import json,subprocess;print(len(json.loads(subprocess.check_output(['git','-C','$REPO','show','$HEAD99:.quality-gates.json']))['gates']))"); at upstream main now: $(python3 -c "import json,subprocess;print(len(json.loads(subprocess.check_output(['git','-C','$REPO','show','$MAIN_NEW:.quality-gates.json']))['gates']))")"
echo ".githooks/commit-msg at the PR head: $(git -C "$REPO" ls-tree -r --name-only $HEAD99 | grep -c '.githooks/commit-msg$'); at upstream main now: $(git -C "$REPO" ls-tree -r --name-only $MAIN_NEW | grep -c '.githooks/commit-msg$')"
echo "the trimmer's version line: PR head $(git -C "$REPO" show $HEAD99:starter-kit/methodology_trim.py | grep -m1 '^TRIM_VERSION'); upstream main $(git -C "$REPO" show $MAIN_NEW:starter-kit/methodology_trim.py | grep -m1 '^TRIM_VERSION')"

echo; echo "### the 90% rename floor (bin/migrate-layout)"
grep -n 'score < 90' bin/migrate-layout | cut -c1-120
echo "is it checked before --apply? lines naming the floor: $(grep -c '90' bin/migrate-layout) ; any similarity computation outside the apply path: $(grep -n 'renames_in_index' bin/migrate-layout | cut -c1-80 | tr '\n' ' ')"
W=$(mktemp -d "$SCR/follow.XXXX"); cd "$W" || exit 9
git init -q . && git config user.email a@b && git config user.name a
python3 -c "open('L.md','w').write(''.join('line %03d of a ledger entry with some words to make each line distinct\n' % i for i in range(60)))"
git add L.md && git commit -q -m "add L"
mkdir m && git mv L.md m/L.md
python3 - <<'PY'
s = open("m/L.md").read().split("\n")
for i in range(0, 60, 8):
    s[i] = "CHANGED " + s[i]
open("m/L.md", "w").write("\n".join(s))
PY
git add -A && git commit -q -m "move and edit"
echo "a move that edits 8 of 60 lines: git reports $(git show -M --format= --name-status HEAD | cut -c1-12 | head -1), git log --follow reaches: $(git log --follow --format=%s -- m/L.md | tr '\n' ',')"
