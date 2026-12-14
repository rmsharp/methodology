#!/usr/bin/env bash
# Controls that pr4c-why-effective.sh left out, so that "the check fails with the fix taken away" is shown
# under the tools where each fault lives and, for the faults that do not depend on the tools, under both:
#   points 1 to 3 are faults of bash 3.2 and Python 3.9: with the fix taken away they should fail under macOS's
#     tools and NOT under bash 5 / Python 3.12;
#   point 2 also names four new tests: which of them fail with the old head's scanner, under each set;
#   points 4 and 5 are faults of the migration: the controls should fail under BOTH sets.
# Usage: bash pr4c-why-effective-4.sh <clean clone of a90490c> <clean clone of upstream 85b8d40> <repo with the old head>
CAND=$1; UP=$2; REPO=$3; OLD=feat/methodology-directory-before-s485
MAC=/usr/bin:/bin:/usr/sbin:/sbin
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
lim() { perl -e 'alarm 600; exec @ARGV' -- "$@" < /dev/null; }
run() { local label=$1; shift; local out; out=$(lim "$@" 2>&1); local rc=$?
  printf '%-90s exit %s\n' "$label" "$rc"; printf '%s\n' "$out" | tail -n 3 | sed 's/^/      /'; }
runv() { local label=$1; shift; local out; out=$(lim "$@" 2>&1); local rc=$?   # which tests failed or errored, the same on every Python
  printf '%-90s exit %s\n' "$label" "$rc"
  printf '%s\n' "$out" | grep -E "^(Ran [0-9]+ tests|OK|FAILED)" | sed 's/^/      /'
  printf '%s\n' "$out" | grep -E "^(FAIL|ERROR): " | sed -E 's/ \(.*$//; s/^/      /'; }
echo "head: $(git -C "$CAND" rev-parse --short HEAD); upstream: $(git -C "$UP" rev-parse --short HEAD); old head: $(git -C "$REPO" rev-parse --short "$OLD")"
echo "standard set: $(bash --version | head -1 | cut -c1-40); $(python3 --version)"
echo "macOS set:    $(PATH=$MAC /bin/bash --version | head -1 | cut -c1-40); $(PATH=$MAC python3 --version)"

echo; echo "=== POINT 1, fix taken away: the old head's bin/tests.sh under each bash"
git -C "$REPO" show "$OLD:bin/tests.sh" > "$T/old-tests.sh"
run "old head's bin/tests.sh, bash -n under bash 3.2 (fails)" env PATH=$MAC /bin/bash -n "$T/old-tests.sh"
run "old head's bin/tests.sh, bash -n under bash 5 (parses)" bash -n "$T/old-tests.sh"

echo; echo "=== POINT 3, fix taken away: the old head's test class under each Python"
git -C "$REPO" show "$OLD:tools/test_methodology_dashboard.py" > "$CAND/tools/test_dash_oldhead.py"
run "old head's test class under Python 3.9 (fails)" env PATH=$MAC python3 "$CAND/tools/test_dash_oldhead.py" -k TestBL88P2TrimmerSourceProbe
run "old head's test class under Python 3.12 (passes)" python3 "$CAND/tools/test_dash_oldhead.py" -k TestBL88P2TrimmerSourceProbe
rm -f "$CAND/tools/test_dash_oldhead.py"

echo; echo "=== POINT 2, the four new tests, with this head's scanner and with the old head's scanner"
cp -R "$CAND" "$T/oldscan" && git -C "$REPO" show "$OLD:bin/check-layout-literals" > "$T/oldscan/bin/check-layout-literals"
K="-k test_no_fstring_is_a_problem -k test_exactly_the_fstrings_that_name_a_file_are_sites -k test_a_path_fstring_and_a_message_fstring_keep_their_shapes -k test_an_older_python_reads_the_fixture_and_this_repository_the_same"
for set in "standard:$PATH" "macOS:$MAC"; do n=${set%%:*}; p=${set#*:}
  runv "[$n] this head's scanner" env PATH=$p python3 "$CAND/tools/test_layout_resolver.py" -v $K
  runv "[$n] the old head's scanner" env PATH=$p python3 "$T/oldscan/tools/test_layout_resolver.py" -v $K
done

echo; echo "=== POINTS 4 and 5, fix taken away, under BOTH sets"
cp -R "$CAND" "$T/ctrl4" && git -C "$REPO" show "$OLD:starter-kit/methodology_trim.py" > "$T/ctrl4/starter-kit/methodology_trim.py"
cp -R "$CAND" "$T/ctrl5" && cp "$UP/starter-kit/close_out_report.py" "$T/ctrl5/starter-kit/close_out_report.py"
for set in "standard:$PATH" "macOS:$MAC"; do n=${set%%:*}; p=${set#*:}
  run "[$n] CONTROL trimmer test with the OLD HEAD's trimmer (fails)" env PATH=$p python3 "$T/ctrl4/tools/test_methodology_trim.py" -k test_a_shard_moved_into_methodology_archive
  run "[$n] CONTROL real migration then --reverify, OLD HEAD's trimmer (fails)" env PATH=$p python3 "$T/ctrl4/tools/test_migrate_layout.py" -k test_reverify_reads_the_moved_real_shard
  run "[$n] CONTROL hook test with UPSTREAM MAIN's close_out_report.py (fails)" env PATH=$p python3 "$T/ctrl5/tools/test_migrate_layout.py" -k TestTheCloseOutHookAfterTheMove
done
echo; echo "done"
