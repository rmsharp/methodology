#!/usr/bin/env bash
# For each of the five fixes in the refreshed description of pull request 99: does the check that
# holds it pass on the head (a90490c) under BOTH interpreter sets, and does the SAME check fail when
# the fix is taken away (the old head's file, or upstream main's copy)? A fix described as effective
# needs both halves. Usage: bash pr4c-why-effective.sh <clean clone of a90490c> <clean clone of upstream 85b8d40> <repo with the old head>
# Standard set: this shell's PATH (bash 5, Python 3.12). macOS set: PATH=/usr/bin:/bin:/usr/sbin:/sbin
# (bash 3.2.57, Python 3.9.6, Apple git). Every command has a 600 s alarm and reads no stdin.
CAND=$1; UP=$2; REPO=$3; OLD=feat/methodology-directory-before-s485
MAC=/usr/bin:/bin:/usr/sbin:/sbin
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
lim() { perl -e 'alarm 600; exec @ARGV' -- "$@" < /dev/null; }
run() { # label, then the command; prints the last 3 lines and the exit code
  local label=$1; shift
  local out; out=$(lim "$@" 2>&1); local rc=$?
  printf '%-86s exit %s\n' "$label" "$rc"
  printf '%s\n' "$out" | tail -n 3 | sed 's/^/      /'
}
echo "head: $(git -C "$CAND" rev-parse --short HEAD); upstream: $(git -C "$UP" rev-parse --short HEAD); old head: $(git -C "$REPO" rev-parse --short "$OLD")"
echo "standard set: $(bash --version | head -1 | cut -c1-40); $(python3 --version)"
echo "macOS set:    $(PATH=$MAC /bin/bash --version | head -1 | cut -c1-40); $(PATH=$MAC python3 --version)"

echo; echo "=== POINT 1: bin/tests.sh parses under bash 3.2"
git -C "$REPO" show "$OLD:bin/tests.sh" > "$T/old-tests.sh"
run "old head's bin/tests.sh, bash -n under bash 3.2 (expect 2)" env PATH=$MAC /bin/bash -n "$T/old-tests.sh"
run "head's bin/tests.sh, bash -n under bash 3.2 (expect 0)" env PATH=$MAC /bin/bash -n "$CAND/bin/tests.sh"
run "head's bin/tests.sh, bash -n under bash 5 (expect 0)" bash -n "$CAND/bin/tests.sh"

echo; echo "=== POINT 2: the layout scanner finishes under Python 3.9 and reads the same as under 3.12"
git -C "$REPO" show "$OLD:bin/check-layout-literals" > "$CAND/bin/check-layout-literals-oldhead"
run "old head's scanner under Python 3.9 (expect 2, the decoding error)" env PATH=$MAC python3 "$CAND/bin/check-layout-literals-oldhead"
rm -f "$CAND/bin/check-layout-literals-oldhead"
( cd "$CAND" && env PATH=$MAC python3 bin/check-layout-literals > "$T/lit39.txt" 2>&1 < /dev/null; echo "      3.9 exit $?" ;
  python3 bin/check-layout-literals > "$T/lit312.txt" 2>&1 < /dev/null; echo "      3.12 exit $?" )
cmp "$T/lit39.txt" "$T/lit312.txt" && echo "      head's scanner report: byte-identical under 3.9 and 3.12 ($(wc -c < "$T/lit39.txt") B)"
tail -n 2 "$T/lit39.txt" | sed 's/^/      /'

echo; echo "=== POINT 3: the dashboard's deep-input test passes on 3.9 and 3.12 (and failed on 3.9 before)"
git -C "$REPO" show "$OLD:tools/test_methodology_dashboard.py" > "$CAND/tools/test_dash_oldhead.py"
run "old head's test class under Python 3.9 (expect failure)" env PATH=$MAC python3 "$CAND/tools/test_dash_oldhead.py" -k TestBL88P2TrimmerSourceProbe
rm -f "$CAND/tools/test_dash_oldhead.py"
run "head's test class under Python 3.9 (expect OK)" env PATH=$MAC python3 "$CAND/tools/test_methodology_dashboard.py" -k TestBL88P2TrimmerSourceProbe
run "head's test class under Python 3.12 (expect OK)" python3 "$CAND/tools/test_methodology_dashboard.py" -k TestBL88P2TrimmerSourceProbe
echo "      which answer the dashboard gives for the 100,000-deep file:"
for p in "$MAC:$PATH" "$PATH"; do
  env PATH=$p python3 -c "
import sys; sys.dont_write_bytecode=True; sys.path.insert(0,'$CAND/starter-kit')
import methodology_dashboard as md
print('        Python', sys.version.split()[0], '->', md._parse_trim_ledgers('LEDGERS = {\"SESSION_NOTES.md\": None}\nX = ' + 'not '*100000 + '1\n'))" < /dev/null
done 2>&1 | grep -v "^$"

echo; echo "=== POINT 4: --reverify of a shard the migration moved"
cp -R "$CAND" "$T/ctrl4" && git -C "$REPO" show "$OLD:starter-kit/methodology_trim.py" > "$T/ctrl4/starter-kit/methodology_trim.py"
for set in "standard:$PATH" "macOS:$MAC"; do
  n=${set%%:*}; p=${set#*:}
  run "[$n] trimmer test, head (expect OK)" env PATH=$p python3 "$CAND/tools/test_methodology_trim.py" -k test_a_shard_moved_into_methodology_archive
  run "[$n] real migration then --reverify, head (expect OK)" env PATH=$p python3 "$CAND/tools/test_migrate_layout.py" -k test_reverify_reads_the_moved_real_shard
done
run "CONTROL trimmer test with the OLD HEAD's trimmer (expect failure)" python3 "$T/ctrl4/tools/test_methodology_trim.py" -k test_a_shard_moved_into_methodology_archive
run "CONTROL real migration then --reverify with the OLD HEAD's trimmer (expect failure)" python3 "$T/ctrl4/tools/test_migrate_layout.py" -k test_reverify_reads_the_moved_real_shard

echo; echo "=== POINT 5: the close-out hook after a migration"
cp -R "$CAND" "$T/ctrl5" && cp "$UP/starter-kit/close_out_report.py" "$T/ctrl5/starter-kit/close_out_report.py"
for set in "standard:$PATH" "macOS:$MAC"; do
  n=${set%%:*}; p=${set#*:}
  run "[$n] hook test in a really migrated project, head (expect OK)" env PATH=$p python3 "$CAND/tools/test_migrate_layout.py" -k TestTheCloseOutHookAfterTheMove
done
run "CONTROL the same test with UPSTREAM MAIN's close_out_report.py (expect failure)" python3 "$T/ctrl5/tools/test_migrate_layout.py" -k TestTheCloseOutHookAfterTheMove
echo; echo "done"
