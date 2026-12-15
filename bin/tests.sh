#!/usr/bin/env bash
# Smoke tests for the bin/ tooling: sync, status, check-links, check-handoff,
# check-learnings.
# Run: ./bin/tests.sh  (from methodology repo root)
set -uo pipefail

BIN="$(cd "$(dirname "$0")" && pwd)"
METHODOLOGY="$(dirname "$BIN")"
STARTER="$METHODOLOGY/starter-kit"
# bin/status asks the remote for the newest release by default; this suite calls it about twenty
# times from this checkout, and a test run must not depend on the network.
export METHODOLOGY_REMOTE_CHECK=0
PASS=0
FAIL=0
SKIP=0

pass() { echo "  PASS: $*"; PASS=$((PASS+1)); }
fail() { echo "  FAIL: $*"; FAIL=$((FAIL+1)); }
# An assertion that could not be BUILT, as distinct from one that ran and held. It is counted
# and named in the summary, never folded into PASS: routing an unbuildable assertion to pass()
# converts a real check into a green no-op, which is the failure this primitive exists to
# prevent (BL-40). A skip does not fail the suite -- it states what was not exercised.
skip() { echo "  SKIP: $*"; SKIP=$((SKIP+1)); }

mktemp_project() {
    local dir
    dir="$(mktemp -d)"
    git -C "$dir" init -q
    echo "$dir"
}

echo "== Test 1: commit mode + local source (baseline) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit --source=local >/dev/null
diff -q "$P/SESSION_RUNNER.md" "$STARTER/SESSION_RUNNER.md" >/dev/null && pass "SESSION_RUNNER matches canonical" || fail "SESSION_RUNNER drift"
diff -q "$P/SAFEGUARDS.md" "$STARTER/SAFEGUARDS.md" >/dev/null && pass "SAFEGUARDS matches canonical" || fail "SAFEGUARDS drift"
diff -q "$P/methodology_dashboard.py" "$STARTER/methodology_dashboard.py" >/dev/null && pass "dashboard matches canonical" || fail "dashboard drift"
# Exec bit, DERIVED from the manifest rather than named. This assertion was hardcoded to
# methodology_dashboard.py and was the only exec-bit check over a synced file in the suite, so
# the trimmer would have shipped with zero coverage (S39'). Proven by mutation: narrowing
# bin/sync's `if dest.endswith(".py")` to `if dest == "methodology_dashboard.py"` leaves the old
# single-name assertion PASSING while the trimmer lands 0644. Derived, so a third executable is
# covered with no edit.
PY_DESTS="$(python3 -c "import sys; sys.path.insert(0, '$BIN'); import _manifest; \
print('\n'.join(d for _s, d, _x in _manifest.DISTRIBUTION if d.endswith('.py')))")"
[ -n "$PY_DESTS" ] && pass "manifest declares at least one executable dest" || fail "no .py dests in manifest"
for dest in $PY_DESTS; do
    [ -x "$P/$dest" ] && pass "$dest is executable" || fail "$dest not executable"
done
[ ! -f "$P/.gitignore" ] && pass "commit mode leaves .gitignore alone" || fail "commit mode created .gitignore"
rm -rf "$P"

echo "== Test 2: dry-run doesn't modify =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --dry-run >/dev/null
[ ! -f "$P/SESSION_RUNNER.md" ] && pass "dry-run skipped SESSION_RUNNER" || fail "dry-run wrote SESSION_RUNNER"
[ ! -f "$P/.gitignore" ] && pass "dry-run skipped .gitignore" || fail "dry-run wrote .gitignore"
rm -rf "$P"

echo "== Test 3: ignore mode adds .gitignore + warns on tracked files =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit --source=local >/dev/null
(cd "$P" && git add -A && git -c user.email=t@t -c user.name=t commit -q -m "baseline")
OUTPUT="$("$BIN/sync" "$P" --mode=ignore 2>&1)"
grep -q "^/SESSION_RUNNER.md$" "$P/.gitignore" && pass "gitignore has SESSION_RUNNER" || fail "gitignore missing SESSION_RUNNER"
grep -q "^/SAFEGUARDS.md$" "$P/.gitignore" && pass "gitignore has SAFEGUARDS" || fail "gitignore missing SAFEGUARDS"
grep -q "^/methodology_dashboard.py$" "$P/.gitignore" && pass "gitignore has dashboard" || fail "gitignore missing dashboard"
grep -q "WARNING" <<< "$OUTPUT" && pass "ignore mode warns on tracked files" || fail "ignore mode silent on tracked files"
grep -q "git -C .* rm --cached" <<< "$OUTPUT" && pass "warning includes rm --cached command" || fail "warning missing rm command"
# Idempotent on second run
"$BIN/sync" "$P" --mode=ignore >/dev/null
[ "$(grep -c '^/SESSION_RUNNER.md$' "$P/.gitignore")" = "1" ] && pass "idempotent gitignore" || fail "gitignore duplicated"
rm -rf "$P"

echo "== Test 4: auto-detect mode from .gitignore =="
P="$(mktemp_project)"
printf "/SESSION_RUNNER.md\n/SAFEGUARDS.md\n/methodology_dashboard.py\n" > "$P/.gitignore"
OUTPUT="$("$BIN/sync" "$P" 2>&1)"
grep -q "mode:    ignore" <<< "$OUTPUT" && pass "auto-detected ignore mode" || fail "mode auto-detect wrong: $OUTPUT"
rm -rf "$P"

echo "== Test 5: auto-detect source prefers local sibling =="
P="$(mktemp_project)"
OUTPUT="$("$BIN/sync" "$P" --dry-run 2>&1)"
grep -q "source:  local" <<< "$OUTPUT" && pass "auto-detected local source" || fail "source auto-detect wrong"
rm -rf "$P"

echo "== Test 6: status reports current / modified / N-behind / missing =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit >/dev/null
OUT="$("$BIN/status" "$P")"
grep -q "current" <<< "$OUT" && pass "status: current" || fail "status: current missing"

echo "# local edit" >> "$P/SESSION_RUNNER.md"
OUT="$("$BIN/status" "$P")"
grep -q "locally modified" <<< "$OUT" && pass "status: locally modified" || fail "status: locally modified missing"

# Revert to an older blob from methodology history
OLDER_COMMIT="$(git -C "$METHODOLOGY" log --format=%H -- starter-kit/SESSION_RUNNER.md | sed -n '2p')"
if [ -n "$OLDER_COMMIT" ]; then
    git -C "$METHODOLOGY" show "$OLDER_COMMIT:starter-kit/SESSION_RUNNER.md" > "$P/SESSION_RUNNER.md"
    OUT="$("$BIN/status" "$P")"
    grep -Eq "[0-9]+ version" <<< "$OUT" && pass "status: N versions behind detected" || fail "status: N-behind not detected"
fi

rm "$P/SAFEGUARDS.md"
OUT="$("$BIN/status" "$P")"
grep -q "missing" <<< "$OUT" && pass "status: missing" || fail "status: missing not detected"
rm -rf "$P"

echo "== Test 7: sync refuses to overwrite locally-modified files without --force =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit >/dev/null
echo "# LOCAL CUSTOMIZATION" >> "$P/SESSION_RUNNER.md"
BEFORE="$(cat "$P/SESSION_RUNNER.md")"
OUTPUT="$("$BIN/sync" "$P" 2>&1)"; RC=$?
[ "$RC" != "0" ] && pass "sync exits non-zero when local drift present" || fail "sync exited 0 despite local drift"
grep -q "ERROR" <<< "$OUTPUT" && pass "sync prints ERROR on local drift" || fail "no ERROR printed"
grep -q -- "--force" <<< "$OUTPUT" && pass "ERROR mentions --force" || fail "ERROR missing --force hint"
grep -q "local modifications" <<< "$OUTPUT" && pass "a full-history source blames local modifications" || fail "ERROR no longer names local modifications"
[ "$(cat "$P/SESSION_RUNNER.md")" = "$BEFORE" ] && pass "file unchanged when blocked" || fail "file modified despite block"

# --force proceeds
"$BIN/sync" "$P" --force >/dev/null && pass "--force overrides block" || fail "--force did not override"
diff -q "$P/SESSION_RUNNER.md" "$STARTER/SESSION_RUNNER.md" >/dev/null && pass "--force restores canonical" || fail "--force did not restore canonical"
rm -rf "$P"

echo "== Test 8: sync upgrades N-versions-behind without --force =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit >/dev/null
OLDER_COMMIT="$(git -C "$METHODOLOGY" log --format=%H -- starter-kit/SESSION_RUNNER.md | sed -n '2p')"
if [ -n "$OLDER_COMMIT" ]; then
    git -C "$METHODOLOGY" show "$OLDER_COMMIT:starter-kit/SESSION_RUNNER.md" > "$P/SESSION_RUNNER.md"
    "$BIN/sync" "$P" >/dev/null && pass "upgrade from older version proceeds without --force" || fail "upgrade blocked incorrectly"
    diff -q "$P/SESSION_RUNNER.md" "$STARTER/SESSION_RUNNER.md" >/dev/null && pass "upgraded to canonical" || fail "not upgraded"
fi
rm -rf "$P"

echo "== Test 9: github source (needs the network; skipped if the repository is unreachable) =="
# --source=github clones the repository over HTTPS, so the guard is reachability, not gh auth. The
# timeout keeps a machine with no route to GitHub from hanging the suite.
URL="${METHODOLOGY_SOURCE_URL:-https://github.com/KJ5HST/methodology.git}"
if python3 -c 'import subprocess, sys; sys.exit(subprocess.run(["git", "ls-remote", "--exit-code", "-h", sys.argv[1]], capture_output=True, timeout=30).returncode)' "$URL" >/dev/null 2>&1; then
    P="$(mktemp_project)"
    "$BIN/sync" "$P" --source=github --dry-run >/dev/null && pass "github source dry-run works" || fail "github source dry-run failed"
    rm -rf "$P"
else
    skip "$URL unreachable"
fi

echo "== Test 10: distributed-file links resolve in the simulated adopter tree =="
if "$BIN/check-links" >/dev/null 2>&1; then
    pass "check-links: all relative links resolve in adopter layout"
else
    "$BIN/check-links" 2>&1 | sed 's/^/    /'
    fail "check-links: dangling link(s) in adopter layout (see above)"
fi
# BL-101 P9: the documents resolve in BOTH layouts. A reference that cannot be a relative link in both is a bare
# name in a code span, so one new docs/methodology/ link turns this red (it read exit 1, 36 dangling, before P9).
if "$BIN/check-links" --layout both >/dev/null 2>&1; then
    pass "check-links --layout both: the distributed documents resolve in the legacy and the methodology/ layout"
else
    "$BIN/check-links" --layout both 2>&1 | sed 's/^/    /'
    fail "check-links --layout both: dangling link(s) in one of the layouts (see above)"
fi

echo "== Test 11: sync produces the full manifest tree (faithful, per-file) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit >/dev/null
MANIFEST_OK=1
COUNT=0
while IFS='|' read -r src dest disp; do
    [ -z "$dest" ] && continue
    COUNT=$((COUNT+1))
    if [ ! -f "$P/$dest" ]; then MANIFEST_OK=0; echo "    MISSING: $dest"; continue; fi
    if [ "$disp" = "tracked" ]; then
        diff -q "$P/$dest" "$METHODOLOGY/$src" >/dev/null || { MANIFEST_OK=0; echo "    DRIFT: $dest"; }
    fi
done < <(python3 -c "import sys; sys.path.insert(0, '$BIN'); import _manifest; [print('%s|%s|%s' % (s, d, x)) for s, d, x in _manifest.DISTRIBUTION]")
[ "$MANIFEST_OK" = "1" ] && pass "all $COUNT manifest files present; tracked files match canonical" || fail "manifest tree incomplete/drifted"
# subdir dest spot-check (the multi-dir tree, not just root files)
[ -f "$P/docs/methodology/ITERATIVE_METHODOLOGY.md" ] && pass "framework doc landed under docs/methodology/" || fail "docs/methodology/ doc missing"
[ -f "$P/docs/methodology/workstreams/AUDIT_WORKSTREAM.md" ] && pass "workstream landed under docs/methodology/workstreams/" || fail "workstreams/ doc missing"
rm -rf "$P"

echo "== Test 12: seed files created once, never clobbered (even --force) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" >/dev/null
[ -f "$P/SESSION_NOTES.md" ] && pass "seed SESSION_NOTES created when absent" || fail "seed not created"
echo "ADOPTER LOG ENTRY" > "$P/SESSION_NOTES.md"
"$BIN/sync" "$P" >/dev/null
grep -q "ADOPTER LOG ENTRY" "$P/SESSION_NOTES.md" && pass "seed not overwritten on normal sync" || fail "seed overwritten on sync"
"$BIN/sync" "$P" --force >/dev/null
grep -q "ADOPTER LOG ENTRY" "$P/SESSION_NOTES.md" && pass "seed not overwritten even with --force" || fail "seed overwritten by --force"
rm -rf "$P"

echo "== Test 13: adopter-owned instances are never sync targets =="
P="$(mktemp_project)"
"$BIN/sync" "$P" >/dev/null
[ ! -f "$P/CONTEXT.md" ] && pass "sync did not create instance CONTEXT.md" || fail "sync created instance CONTEXT.md"
[ ! -f "$P/CLAUDE.md" ] && pass "sync did not create instance CLAUDE.md" || fail "sync created instance CLAUDE.md"
[ -f "$P/CONTEXT_TEMPLATE.md" ] && pass "template CONTEXT_TEMPLATE.md is present" || fail "template CONTEXT_TEMPLATE.md missing"
rm -rf "$P"

echo "== Test 14: check-links validates the sync-produced tree without mutating it (issue #36) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" >/dev/null
BEFORE="$(cd "$P" && find . -type f | sort)"
if "$BIN/check-links" --tree "$P" >/dev/null 2>&1; then
    pass "check-links --tree: links resolve in the sync-produced tree"
else
    "$BIN/check-links" --tree "$P" 2>&1 | sed 's/^/    /'
    fail "check-links --tree: dangling link(s) in sync-produced tree"
fi
# A checker must not write to the tree it validates (issue #36): it must not
# fabricate the adopter-owned placeholder files (CONTEXT.md, CLAUDE.md, …) that a
# sync-produced tree legitimately lacks.
AFTER="$(cd "$P" && find . -type f | sort)"
if [ "$BEFORE" = "$AFTER" ]; then
    pass "check-links --tree: left the validated tree unmodified (issue #36)"
else
    fail "check-links --tree: mutated the tree it validated (issue #36)"
    diff <(printf '%s\n' "$BEFORE") <(printf '%s\n' "$AFTER") | sed 's/^/    /'
fi
rm -rf "$P"

echo "== Test 15: status emits per-file rows with a disposition column (Phase 4) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit >/dev/null
OUT="$("$BIN/status" "$P")"
grep -q "Disposition" <<< "$OUT" && pass "status: Disposition column present" || fail "status: no Disposition column"
grep -q "tracked" <<< "$OUT" && pass "status: tracked disposition shown" || fail "status: no tracked rows"
grep -q "seed" <<< "$OUT" && pass "status: seed disposition shown" || fail "status: no seed rows"
# One data row per manifest entry (full Option-B corpus, not a fixed three)
EXPECTED="$(python3 -c "import sys; sys.path.insert(0, '$BIN'); import _manifest; print(len(_manifest.DISTRIBUTION))")"
# A table row STARTS with the project's name; the `layout: <name>  <kind>` line P6 added before the table names it too,
# and is not a row (counting every line that mentions the name read 31 for 30 files).
GOT="$(echo "$OUT" | grep -c "^$(basename "$P") ")"
[ "$GOT" = "$EXPECTED" ] && pass "status: one row per manifest file ($GOT == $EXPECTED)" || fail "status: row count $GOT != manifest $EXPECTED"
# Freshly-synced tree: every tracked file current, nothing flagged as drift
grep -q "current" <<< "$OUT" && pass "status: fresh tree shows current" || fail "status: fresh tree missing current"
if grep -Eq "locally modified|versions? behind" <<< "$OUT"; then fail "status: fresh tree shows spurious drift"; else pass "status: fresh tree shows no drift"; fi
rm -rf "$P"

echo "== Test 16: an absent seed file is reported, never flagged as drift (Phase 4 DONE) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" >/dev/null
rm -f "$P/CHANGELOG.md"   # CHANGELOG.md is a SEED file (adopter-owned)
SEEDLINE="$("$BIN/status" "$P" | grep "CHANGELOG.md")"
grep -q "seed" <<< "$SEEDLINE" && pass "status: CHANGELOG shown with seed disposition" || fail "status: CHANGELOG not marked seed"
grep -q "absent" <<< "$SEEDLINE" && pass "status: absent seed shown as 'absent'" || fail "status: absent seed not 'absent'"
if grep -q "missing" <<< "$SEEDLINE"; then fail "status: absent seed mislabeled as drift (missing)"; else pass "status: absent seed NOT flagged as drift"; fi
rm -rf "$P"

echo "== Test 17: a partially-stale tree flags only the stale file (Phase 4) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" >/dev/null
echo "# local edit" >> "$P/SESSION_RUNNER.md"
OUT="$("$BIN/status" "$P")"
NMOD="$(echo "$OUT" | grep -c "locally modified")"
[ "$NMOD" = "1" ] && pass "status: exactly one file locally modified" || fail "status: expected 1 modified, got $NMOD"
echo "$OUT" | grep "SESSION_RUNNER.md" | grep -q "locally modified" && pass "status: the stale file is SESSION_RUNNER" || fail "status: wrong file flagged stale"
rm -rf "$P"

echo "== Test 18: dashboard scoring unit tests (BL-5 doc-only reshape) =="
if python3 "$METHODOLOGY/tools/test_methodology_dashboard.py" >/dev/null 2>&1; then
    pass "dashboard scoring unit tests green"
else
    fail "dashboard scoring unit tests failed"
fi
# The trimmer's own 66 tests ran in NOTHING here until S39'. That was tolerable while the tool was
# canonical-only; it is not once `bin/sync` installs it at adopter roots, because `bash bin/tests.sh`
# would stay green with a shipped executable arbitrarily broken. (Test 18 above is not cover for
# this: it loads the real trimmer only for the S38 trim-row couplings, not for the tool's behaviour.)
if python3 "$METHODOLOGY/tools/test_methodology_trim.py" >/dev/null 2>&1; then
    pass "ledger trimmer unit tests green"
else
    fail "ledger trimmer unit tests failed"
fi
# Same argument as the trimmer's, one tool over (BL-38). Test 35 below covers the budget
# gate's install/sync/selftest surface; until this line its `calibrate()` had no test of
# its ARITHMETIC at all, and returned noise on any repo that had merged another lineage of
# its regressor while every row here stayed green.
if python3 "$METHODOLOGY/tools/test_context_budget.py" >/dev/null 2>&1; then
    pass "context budget gate unit tests green"
else
    fail "context budget gate unit tests failed"
fi
# The ratchet is the third shipped executable; same argument. Its --selftest below covers the
# install/hook surface in a scratch repo; the unit suite covers the arithmetic every rule rests on.
if python3 "$METHODOLOGY/tools/test_quality_ratchet.py" >/dev/null 2>&1; then
    pass "quality ratchet unit tests green"
else
    fail "quality ratchet unit tests failed"
fi
# The close-out report generator (BL-79 P1). Canonical-only until P3 gives it a manifest row; its
# property test renders a report for every complete receipt in the ledger and its shards.
if python3 "$METHODOLOGY/tools/test_close_out_report.py" >/dev/null 2>&1; then
    pass "close-out report generator unit tests green"
else
    fail "close-out report generator unit tests failed"
fi
# The dated read-back of the upstream repository (BL-135 part 1). Canonical-only, like the checkers. It reads
# GitHub, so the suite replays the REST and GraphQL shapes from fixtures and never touches the network.
if python3 "$METHODOLOGY/tools/test_upstream_news.py" >/dev/null 2>&1; then
    pass "upstream read-back (bin/upstream-news) unit tests green"
else
    fail "upstream read-back (bin/upstream-news) unit tests failed"
fi
# The methodology/ directory move (BL-101 P1): the layout resolver, the fixture trees in both layouts and the
# literal scanner's own behaviour, on scratch trees. Canonical-only. It tests the scanner; it does NOT run the
# scanner over this repository (tools/test_sync_layouts.py does, and the gate layout-literals measures it).
if python3 "$METHODOLOGY/tools/test_layout_resolver.py" >/dev/null 2>&1; then
    pass "layout resolver, fixture trees and literal scanner unit tests green"
else
    fail "layout resolver, fixture trees and literal scanner unit tests failed"
fi
# The canonical checkers in both layouts (BL-101 P4): check-ledger, check-handoff, check-overhead and
# model-report, each run as a command in a scratch project with its file at the root, under methodology/, in a
# tie the runner decides and in a half-migrated tree. Canonical-only, like the checkers. It drives the tools;
# it does not run them over this repository (the real-tree check is the evidence script of the P4 session).
if python3 "$METHODOLOGY/tools/test_checker_layouts.py" >/dev/null 2>&1; then
    pass "canonical checkers (ledger, receipts, overhead, model report) in both layouts unit tests green"
else
    fail "canonical checkers in both layouts unit tests failed"
fi
# The sync layer in both layouts (BL-101 P6): the manifest's second table and its reader, bin/sync, bin/status and
# bin/check-links, each run as a command in scratch projects (a legacy tree, a migrated one, an empty one, a
# half-migrated one, and --source=github against sources with and without the table), and the literal scanner over
# this repository at zero. Canonical-only. Test 53 still holds the reader's refusals of a source's manifest.
if python3 "$METHODOLOGY/tools/test_sync_layouts.py" >/dev/null 2>&1; then
    pass "sync layer (manifest table, bin/sync, bin/status, bin/check-links) in both layouts unit tests green"
else
    fail "sync layer in both layouts unit tests failed"
fi
# The migration tool (BL-101 P7): only its FAST classes run here, the rules as functions and the usage shapes (about
# 2 s). The command-level suite (bin/migrate-layout run in scratch git projects the real bin/sync wrote: about 265 s) is
# the gate migrate-layout-unit-tests and is NOT wired in: with it this suite took 10.7 minutes, past the 600 s the gate
# runner gives a gate, and a gate that times out reads "unmeasured (exit 127)", so tests-sh-passed and tests-sh-failed
# silently measured nothing (found by the first full `quality_ratchet.py --run` at S280; this suite took 5.5 minutes before).
if python3 "$METHODOLOGY/tools/test_migrate_layout.py" TestThePureRules TestUsageAndNothingToDo >/dev/null 2>&1; then
    pass "migration tool (bin/migrate-layout) rules and usage unit tests green (the command-level suite is the gate migrate-layout-unit-tests)"
else
    fail "migration tool (bin/migrate-layout) rules and usage unit tests failed"
fi

echo "== Test 19: dashboard twins byte-identical + same DASHBOARD_VERSION =="
diff -q "$METHODOLOGY/tools/methodology_dashboard.py" "$STARTER/methodology_dashboard.py" >/dev/null \
    && pass "dashboard twins byte-identical" || fail "dashboard twins differ"
TV="$(grep -E '^DASHBOARD_VERSION' "$METHODOLOGY/tools/methodology_dashboard.py")"
SV="$(grep -E '^DASHBOARD_VERSION' "$STARTER/methodology_dashboard.py")"
[ "$TV" = "$SV" ] && pass "dashboard twins carry the same DASHBOARD_VERSION" || fail "DASHBOARD_VERSION mismatch across twins"

echo "== Test 20: a seed whose format predates canonical is flagged advisory-only (BL-6 item 2) =="
P="$(mktemp_project)"
"$BIN/sync" "$P" >/dev/null
# Row-vs-note isolation: the migration note also names CHANGELOG.md and contains the tokens 'seed'
# and 'stale format', so any row-specific assertion must exclude the note line (`grep -v '^note:'`)
# or it is vacuous — it would pass on the prose note regardless of the table row (adversarial-review fix).
# (a) Freshly-seeded CHANGELOG carries the current action-ledger format → plain 'present', no note.
OUT="$("$BIN/status" "$P")"
grep "CHANGELOG.md" <<< "$OUT" | grep -v '^note:' | grep "stale format" >/dev/null && fail "status: current-format (fresh) seed mis-flagged stale" || pass "status: current-format (fresh) seed not flagged"
grep -q "^note:" <<< "$OUT" && fail "status: spurious stale-format note on fresh tree" || pass "status: no stale-format note on fresh tree"
# (b) In-use current-format ledger: the METHODOLOGY-SEED-SENTINEL is deleted (as the adopter does on its
# first real entry) and a dated entry appended, but the seed's marker line is retained. This is the exact
# case the marker choice is engineered around (key on a lifetime-stable line the seed tells adopters to
# keep, NOT the deletable sentinel); it must NOT be flagged, or binding constraint #2 (no false positive
# on a current-format seed) breaks.
printf '# Changelog — Authoritative Action Ledger\n\nThe action ledger. ledger-format: 2 — keep this marker.\n\n---\n\n### 2026-01-01 · [ad hoc] a real entry\n- Change: something real.\n' > "$P/CHANGELOG.md"
grep -q "METHODOLOGY-SEED-SENTINEL" "$P/CHANGELOG.md" && fail "test-bug: in-use fixture still carries the sentinel" || pass "test: in-use fixture is current-format with the sentinel deleted"
OUT="$("$BIN/status" "$P")"
grep "CHANGELOG.md" <<< "$OUT" | grep -v '^note:' | grep "stale format" >/dev/null && fail "status: in-use current-format ledger mis-flagged stale (constraint #2)" || pass "status: in-use current-format ledger not flagged"
grep -q "^note:" <<< "$OUT" && fail "status: spurious note on in-use current-format ledger" || pass "status: no note on in-use current-format ledger"
# (b2) The seed as shipped before ledger-format 2, frozen in tools/fixtures/: it carries the current TITLE
# and the full rules text, and must still read stale. BOOTSTRAP.md ("Updating an existing project…") promises status "flags any seed
# whose format predates the current methodology"; a marker present in any earlier format can never keep
# that promise. Driven RED against the title-keyed marker before the marker moved.
SEED1="$METHODOLOGY/tools/fixtures/seed-CHANGELOG-ledger-format-1.md"
grep -q "Authoritative Action Ledger" "$SEED1" && pass "test: the frozen pre-ledger-format-2 seed carries the current title" || fail "test-bug: the frozen seed lacks the title it stands for"
cp "$SEED1" "$P/CHANGELOG.md"
ROW="$("$BIN/status" "$P" | grep "CHANGELOG.md" | grep -v '^note:')"
grep -q "stale format" <<< "$ROW" && pass "status: the pre-ledger-format-2 seed flagged 'present (stale format)'" || fail "status: the pre-ledger-format-2 seed NOT flagged — BOOTSTRAP.md's "Updating an existing project" paragraph promises it is"
# (c) Replace the seed with a pre-v3.1 (Keep-a-Changelog) shape lacking the ledger-title marker.
printf '# Changelog\n\nAll notable changes to this project.\n\n## [Unreleased]\n' > "$P/CHANGELOG.md"
OUT="$("$BIN/status" "$P")"
ROW="$(echo "$OUT" | grep "CHANGELOG.md" | grep -v '^note:')"   # table row only, note excluded
grep -q "seed" <<< "$ROW" && pass "status: stale seed keeps its seed disposition" || fail "status: stale seed lost seed disposition"
grep -q "stale format" <<< "$ROW" && pass "status: pre-v3.1 seed flagged 'present (stale format)'" || fail "status: stale seed not flagged"
# Advisory only — never reclassified as drift.
if grep -Eq "missing|locally modified|versions? behind" <<< "$ROW"; then fail "status: stale seed mislabeled as drift"; else pass "status: stale seed NOT treated as drift"; fi
grep -q "^note:" <<< "$OUT" && pass "status: emits the migration note beneath the table" || fail "status: no migration note for stale seed"
# (d) A seed without a format marker (SESSION_NOTES.md) is never format-checked → never stale.
echo "arbitrary adopter content" > "$P/SESSION_NOTES.md"
grep "SESSION_NOTES.md" <<< "$("$BIN/status" "$P")" | grep -v '^note:' | grep "stale format" >/dev/null && fail "status: markerless seed mis-flagged" || pass "status: markerless seed never flagged stale"
# (e) The flag never triggers an overwrite: sync leaves the adopter-owned stale seed untouched.
"$BIN/sync" "$P" >/dev/null
grep -q "\[Unreleased\]" "$P/CHANGELOG.md" && pass "sync: stale seed left untouched (still adopter-owned)" || fail "sync: stale seed was overwritten"
"$BIN/status" "$P" | grep "CHANGELOG.md" | grep -v '^note:' | grep -q "stale format" && pass "status: still flags stale after a re-sync" || fail "status: stale flag lost after re-sync"
# (f) Multi-project scan: the note headline counts stale INSTANCES (one per project), matching the number
# of flagged table rows — not distinct file types (adversarial-review fix). P is still stale from (c/e).
P2="$(mktemp_project)"
"$BIN/sync" "$P2" >/dev/null
printf '# Changelog\n\n## [Unreleased]\n' > "$P2/CHANGELOG.md"
MULTI="$("$BIN/status" "$P" "$P2")"
NROWS="$(echo "$MULTI" | grep -v '^note:' | grep -c "stale format")"
[ "$NROWS" = "2" ] && pass "status: two stale rows across two projects" || fail "status: expected 2 stale rows, got $NROWS"
echo "$MULTI" | grep '^note:' | grep -q "2 seeds predate" && pass "status: note count matches flagged rows (2), not deduped file types" || fail "status: note count != flagged rows"
# (g) Each flagged file gets ITS OWN migration route. A stale CHANGELOG.md replaces its
# header with the seed's; a stale HANDOFFS.md only lacks the seed's size section, and replacing its front
# matter would delete what a trimmer wrote there (a pointer block, a count sentence). The note once gave
# the replace route for both. P is stale in CHANGELOG.md only (c/e); P2 gets a stale HANDOFFS.md alone.
NOTE="$("$BIN/status" "$P" | grep '^note:')"
grep -q "for CHANGELOG.md, replace the rules text or old header above the first entry" <<< "$NOTE" && pass "status: a stale CHANGELOG.md gets the replace-the-header route" || fail "status: the note lacks CHANGELOG.md's route"
# The trimmer writes an archive-pointer block and a month heading above the first entry; a route that
# replaced everything there would delete them (an adopter's migration hit exactly this).
grep -q "keeping any archive-pointer block and month heading" <<< "$NOTE" && pass "status: the CHANGELOG.md route keeps what the trimmer wrote" || fail "status: the CHANGELOG.md route would delete the trimmer's pointer block"
grep -q "Size, and when to archive" <<< "$NOTE" && fail "status: the note gives HANDOFFS.md's route when only CHANGELOG.md is stale" || pass "status: no HANDOFFS.md route when only CHANGELOG.md is stale"
cp "$STARTER/CHANGELOG.md" "$P2/CHANGELOG.md"   # P2's CHANGELOG.md was stale from (f): current seed again
printf '# Handoff Receipts\n\nNewest on top; prepend-only.\n\n```handoff\nsession: S1\ndate: 2026-01-01\nstatus: complete\n```\n' > "$P2/HANDOFFS.md"
OUT="$("$BIN/status" "$P2")"
echo "$OUT" | grep "HANDOFFS.md" | grep -v '^note:' | grep -q "stale format" && pass "status: a HANDOFFS.md without the size section flagged 'present (stale format)'" || fail "status: the stale HANDOFFS.md NOT flagged"
NOTE="$(echo "$OUT" | grep '^note:')"
grep -q "1 seed predates the current format (HANDOFFS.md," <<< "$NOTE" && pass "test: HANDOFFS.md is the only stale seed in P2" || fail "test-bug: P2 is not stale in HANDOFFS.md alone"
grep -q "for HANDOFFS.md, bring across the current starter-kit seed's '## Size, and when to archive' section" <<< "$NOTE" && pass "status: a stale HANDOFFS.md gets the bring-across-the-section route" || fail "status: the note lacks HANDOFFS.md's own route"
grep -qi "replace" <<< "$NOTE" && fail "status: the note tells a stale HANDOFFS.md to replace its front matter" || pass "status: no replace route for a stale HANDOFFS.md"
# The HANDOFFS.md seed as shipped before handoffs-format 2 already had the size section's heading, but
# with the old premise in it (a 65,536 B byte row priced as a "context tax"). Keyed on that heading, it read
# current in two of six real adopters that carry exactly that text. Keyed on the versioned marker, it is stale.
grep -q "handoffs-format: 2" "$STARTER/HANDOFFS.md" && pass "test: the shipped HANDOFFS.md seed carries its format marker" || fail "the shipped HANDOFFS.md seed lacks 'handoffs-format: 2'"
cp "$STARTER/CHANGELOG.md" "$P2/CHANGELOG.md"
printf '# Handoff Receipts\n\n## Size, and when to archive\n\n| **Bytes** — a per-file budget, default **65,536 B** (64 KB) | **context tax**: every session pays for the whole file |\n\n```handoff\nsession: S1\ndate: 2026-01-01\nstatus: complete\n```\n' > "$P2/HANDOFFS.md"
ROW="$("$BIN/status" "$P2" | grep "HANDOFFS.md" | grep -v '^note:')"
grep -q "stale format" <<< "$ROW" && pass "status: a HANDOFFS.md with the old size section but no format marker flagged stale" || fail "status: the pre-handoffs-format-2 seed read current — its heading alone is not a format marker"
# Both stale in one project: both routes, one each.
cp "$SEED1" "$P2/CHANGELOG.md"
NOTE="$("$BIN/status" "$P2" | grep '^note:')"
grep -q "for CHANGELOG.md, replace" <<< "$NOTE" && grep -q "for HANDOFFS.md, bring across" <<< "$NOTE" && pass "status: two stale seeds in one project get both routes" || fail "status: the note lacks a route when both seeds are stale"
# The section the note points to gives the same HANDOFFS.md route, so following the pointer cannot
# contradict the note (the note cites BOOTSTRAP.md's "Updating an existing project from an earlier
# methodology version" paragraph).
grep '^\*\*Updating an existing project from an earlier methodology version:\*\*' "$STARTER/BOOTSTRAP.md" | grep -q "Size, and when to archive" && pass "BOOTSTRAP.md: the paragraph the note cites gives HANDOFFS.md's route too" || fail "BOOTSTRAP.md: the paragraph the note cites has no HANDOFFS.md route"
grep '^\*\*Updating an existing project from an earlier methodology version:\*\*' "$STARTER/BOOTSTRAP.md" | grep -q "keeping any archive-pointer block and month heading" && pass "BOOTSTRAP.md: the paragraph the note cites keeps the trimmer's lines in CHANGELOG.md's route too" || fail "BOOTSTRAP.md: the cited paragraph's CHANGELOG.md route would delete the trimmer's pointer block"
rm -rf "$P" "$P2"

# Shared fixture builder for Tests 21-22: a fully well-formed, status: complete
# `handoff` receipt (starter-kit/HANDOFFS.md field list). Each variant below pipes
# this through sed/grep to break exactly one thing.
good_handoff() {
    cat <<'EOF'
```handoff
session: S12
date: 2026-07-08
status: complete
self_score: 8
predecessor_score: 7
active_task: Implementing bin/check-handoff (Phase P2)
what_was_done: Wrote bin/check-handoff and Tests 21-22; commit a1b2c3d
next_steps: Wire bin/check-handoff into SESSION_RUNNER.md Phase 3D close-out gate
key_files: bin/check-handoff:1, bin/tests.sh:230
gotchas: A bare-backtick wrapper around an example must not parse as a real block
runtime_smoke: n/a — docs-only
changelog_ref: PR #52
commit: a1b2c3d
```
Free-text prose: implemented the checker end to end, self-score +8/-2 (docstring could be tighter).
EOF
}

echo "== Test 21: check-handoff — well-formed receipt passes; field/value defects are caught =="
F="$(mktemp)"
good_handoff > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && pass "well-formed complete receipt passes" || fail "well-formed complete receipt should pass"
rm -f "$F"

F="$(mktemp)"
good_handoff | grep -v '^gotchas:' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "missing required key (gotchas) not caught" || pass "missing required key (gotchas) caught"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^next_steps:.*/next_steps: /' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "empty required field (next_steps) not caught" || pass "empty required field (next_steps) caught"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^self_score:.*/self_score: 11/' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "self_score out of 1..10 not caught" || pass "self_score out of 1..10 caught"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's#^key_files:.*#key_files: bin/check-handoff, bin/tests.sh#' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "key_files missing path:line token not caught" || pass "key_files missing path:line token caught"
rm -f "$F"

# Regression (final-review C1): an incidental colon-digit run in prose (a scripture
# ref, a time, a ratio) must NOT satisfy key_files — the pre-colon token must be path-like.
F="$(mktemp)"
good_handoff | sed 's#^key_files:.*#key_files: reviewed the citation John 3:16, no files edited#' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "key_files incidental colon-digit (John 3:16) wrongly passed" || pass "key_files incidental colon-digit (no path) caught"
rm -f "$F"

# Regression (final-review C2): a bare 7+ digit decimal (a count/timestamp) must NOT
# satisfy what_was_done's sha-shape check — a real sha carries a hex letter.
F="$(mktemp)"
good_handoff | sed 's#^what_was_done:.*#what_was_done: processed 12345678 records, forgot to note the sha#' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "what_was_done decimal-only (12345678, no sha) wrongly passed" || pass "what_was_done decimal-only (no hex letter) caught"
rm -f "$F"

echo "== Test 22: check-handoff — anti-pattern lints, modes (--allow-pending), fresh-seed, block isolation =="
F="$(mktemp)"
good_handoff | sed 's/^next_steps:.*/next_steps: pick next from backlog/' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "'pick next from backlog' not caught" || pass "'pick next from backlog' caught"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^gotchas:.*/gotchas: need to verify this later/' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "'need to verify' placeholder not caught" || pass "'need to verify' placeholder caught"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^commit:.*/commit: pending/' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && pass "commit: pending is accepted" || fail "commit: pending should be accepted"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^session:.*/session: S1/' | grep -v '^predecessor_score:' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && pass "Session-1 fixture without predecessor_score passes" || fail "Session-1 exemption not honored"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^status:.*/status: pending/' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "status: pending should fail by default" || pass "status: pending fails by default"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 && pass "status: pending passes with --allow-pending" || fail "--allow-pending did not accept status: pending"
rm -f "$F"

F="$(mktemp)"
good_handoff | sed 's/^status:.*/status: reconciled/' > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && pass "status: reconciled (Phase 0 backfill) is accepted" || fail "status: reconciled should be accepted"
rm -f "$F"

F="$(mktemp)"
cat > "$F" <<'EOF'
# Handoff Receipts

<!-- METHODOLOGY-SEED-SENTINEL: fresh receipt ledger, no receipts yet. -->

Receipts go below, newest on top.
EOF
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && pass "fresh-seed fixture (sentinel, no blocks) passes" || fail "fresh-seed fixture should pass"
rm -f "$F"

# Block isolation: a prose line OUTSIDE the fenced block contains the exact
# anti-pattern text, and does not satisfy any field either — the real block below
# it is well-formed, so the outside noise must not affect the verdict either way.
F="$(mktemp)"
{
    echo 'NOTE: a bad example looks like "next_steps: pick next from backlog" - avoid it.'
    echo
    good_handoff
} > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && pass "prose outside the fenced block does not trigger the lint (block isolation)" || fail "block isolation: outside prose leaked into the check"
rm -f "$F"

# Fences with an info string. CommonMark opens a fence with three or more backticks and an
# optional info string (```sh), and closes it only with a bare run at least as long. The
# seed's "Size, and when to archive" section carries a ```sh block, so an adopter's ledger
# has one above its receipts. Read as prose, that block's closing fence was taken for a
# wrapper opener: everything up to the next bare fence was skipped, the newest receipt with
# it, and the check still reported OK. Most fixtures below put a receipt with a defect where
# a skip would hide it; the first assertion is the control that shows the defect is caught
# whenever the receipt is read.
receipt() {  # receipt SESSION [KEY] — good_handoff as SESSION, without KEY's line if given
    good_handoff | sed "s/^session:.*/session: $1/" | grep -v "^${2:-no-such-key}:"
}
seed_front() {  # the seed as an adopter keeps it: sentinel comment deleted, receipts to follow
    python3 - "$STARTER/HANDOFFS.md" <<'PY'
import re, sys
s = open(sys.argv[1], encoding="utf-8").read()
new = re.sub(r"<!-- METHODOLOGY-SEED-SENTINEL.*?-->\n", "", s, count=1, flags=re.S)
if new == s or not re.search(r"^```(?!handoff)[^`\s]", new, flags=re.M):
    sys.exit(2)  # no sentinel to delete, or no info-string fence left: the fixture is vacuous
sys.stdout.write(new)
PY
}
all_reads_two() {  # all_reads_two FILE — --all exits 0 and counts exactly two receipts
    local out rc
    out="$("$BIN/check-handoff" --file "$1" --all 2>&1)"; rc=$?
    [ "$rc" = 0 ] && [[ "$out" == *"— 2 receipt(s) in"* ]]
}

F="$(mktemp)"
{ receipt S13 gotchas; receipt S12; } > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "control: a newest receipt missing gotchas passed" || pass "control: a newest receipt missing gotchas is caught"

{ printf 'Run this:\n\n```sh\npython3 methodology_trim.py --file HANDOFFS.md --check\n```\n\n'; receipt S13 gotchas; receipt S12; } > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "a \`\`\`sh block above the receipts hid the newest one" || pass "a \`\`\`sh block above the receipts does not hide the newest"

if seed_front > "$F"; then
    { receipt S13 gotchas; receipt S12; } >> "$F"
    "$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "the seed's own front matter hid the newest receipt" || pass "the seed's front matter does not hide the newest receipt"
    seed_front > "$F"; { receipt S13; receipt S12; } >> "$F"
    all_reads_two "$F" && pass "--all reads both receipts below the seed's front matter" || fail "--all under the seed's front matter did not read exactly two receipts"
else
    fail "fixture: the seed has no sentinel comment or no info-string fence — the seed cases would test nothing"
fi

{ receipt S13; printf '\n```sh\nbin/check-handoff --all\n```\n\n'; receipt S12 gotchas; } > "$F"
"$BIN/check-handoff" --file "$F" --all >/dev/null 2>&1 && fail "a \`\`\`sh block in a receipt's prose hid the receipt below it from --all" || pass "a \`\`\`sh block in a receipt's prose does not hide the receipt below it"

{ printf '````\n```sh\necho example\n```\n```handoff\nsession: S0\n```\n````\n\n'; receipt S13 gotchas; receipt S12; } > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 && fail "a \`\`\`sh block inside a 4-backtick wrapper hid the newest receipt" || pass "a \`\`\`sh block inside a 4-backtick wrapper stays inert"

# A line that starts with inline code quoting a fence is prose: an info string may not
# contain a backtick, so this line opens nothing.
{ printf '```` ```sh ```` is the fence the seed carries; this line is prose, not a fence.\n\n'; receipt S13; receipt S12; } > "$F"
all_reads_two "$F" && pass "a prose line quoting a fence in inline code opens no fence" || fail "a prose line quoting a fence in inline code was read as a fence"

# A longer fence closes only on a run at least as long: its inner ``` is content.
{ printf '````sh\n```\n````\n\n'; receipt S13; receipt S12; } > "$F"
all_reads_two "$F" && pass "a \`\`\`\`sh fence is closed only by a run of four" || fail "a \`\`\`\`sh fence was closed by a shorter run"

{ receipt S13; receipt S12; printf '\n```sh\necho never closed\n'; } > "$F"
"$BIN/check-handoff" --file "$F" --all >/dev/null 2>&1 && fail "an unclosed \`\`\`sh fence not caught by --all" || pass "an unclosed \`\`\`sh fence caught by --all"

# A receipt whose fence tag is misspelled is not a receipt, and its fields are still
# reported as orphaned, from its first field's own line: skipping the block must not
# hide what it holds.
{ receipt S13 | sed 's/^```handoff$/```handof/'; receipt S12; } > "$F"
out="$("$BIN/check-handoff" --file "$F" --all 2>&1)"; rc=$?
[ "$rc" != 0 ] && [[ "$out" == *"line 2: receipt field outside"* ]] && pass "a receipt under a misspelled fence tag is reported as orphaned, at its own line" || fail "a receipt under a misspelled fence tag went unreported, or was reported at the wrong line"
rm -f "$F"

echo "== Test 23: model-report — three sources stay visually/structurally separate (RED-first, Learning #12) =="
CL="$(mktemp)"
cat > "$CL" <<'EOF'
# Changelog

### 2026-01-01 · [ad hoc] entry with a Model bullet
- **Change:** something shipped
- **Commit/PR:** `abc1234`
- **Session:** S40 · **Verified:** n/a — fixture
- **Model:** Claude Sonnet 5

### 2026-01-02 · [ad hoc] entry with NO Model bullet
- **Change:** something else shipped
- **Commit/PR:** `def5678`
- **Session:** S41 · **Verified:** n/a — fixture
EOF

HO="$(mktemp)"
cat > "$HO" <<'EOF'
```handoff
session: S1
date: 2026-01-01
status: complete
self_score: 8
predecessor_score: 7
active_task: fixture
what_was_done: abc1234
next_steps: fixture
key_files: a.py:1
gotchas: fixture
runtime_smoke: n/a
changelog_ref: n/a
commit: abc1234
```
Hybrid model split: Sonnet 5 built P2/P4, Opus 4.8 did P3/P5/P6 and reviewed all Sonnet output.
EOF

OUT="$("$BIN/model-report" --changelog "$CL" --handoffs "$HO" --no-git 2>&1)"

PRIMARY_LN="$(echo "$OUT" | grep -n "PRIMARY" | head -1 | cut -d: -f1)"
SECONDARY_LN="$(echo "$OUT" | grep -n "SECONDARY" | head -1 | cut -d: -f1)"
SONNET_LN="$(echo "$OUT" | grep -n "Claude Sonnet 5" | head -1 | cut -d: -f1)"
HYBRID_LN="$(echo "$OUT" | grep -n "Hybrid model split" | head -1 | cut -d: -f1)"

if [ -n "$PRIMARY_LN" ] && [ -n "$SECONDARY_LN" ] && [ "$PRIMARY_LN" -lt "$SECONDARY_LN" ]; then
    pass "PRIMARY section header precedes SECONDARY section header"
else
    fail "section headers missing or out of order (PRIMARY=$PRIMARY_LN SECONDARY=$SECONDARY_LN)"
fi

if [ -n "$SONNET_LN" ] && [ -n "$PRIMARY_LN" ] && [ -n "$SECONDARY_LN" ] \
   && [ "$SONNET_LN" -gt "$PRIMARY_LN" ] && [ "$SONNET_LN" -lt "$SECONDARY_LN" ]; then
    pass "CHANGELOG Model value falls structurally within the PRIMARY section"
else
    fail "CHANGELOG Model value leaked out of the PRIMARY section (SONNET_LN=$SONNET_LN)"
fi

if [ -n "$HYBRID_LN" ] && [ -n "$SECONDARY_LN" ] && [ "$HYBRID_LN" -gt "$SECONDARY_LN" ]; then
    pass "HANDOFFS free-text mention falls structurally within the SECONDARY section"
else
    fail "HANDOFFS free-text mention leaked before/out of the SECONDARY section (HYBRID_LN=$HYBRID_LN)"
fi

grep -q "S41" <<< "$OUT" && fail "entry with no Model bullet was fabricated into the PRIMARY section" || pass "entry without a Model bullet correctly omitted from PRIMARY"

grep -qi "never authoritative\|non-authoritative\|corroboration" <<< "$OUT" && pass "corroboration/non-authoritative disclaimer present in output" || fail "no corroboration/non-authoritative disclaimer in output"

# Same fixture, but WITHOUT --no-git: exercises the real SOURCE 3 (git trailers)
# against this repo's actual commit history, since the plan's own completion
# criterion is "the THREE sources stay separate" -- a fixture that always
# passes --no-git never proves trailer data (source 3) stays out of 1/2.
OUT_GIT="$("$BIN/model-report" --changelog "$CL" --handoffs "$HO" 2>&1)"
CORRO_LN="$(echo "$OUT_GIT" | grep -n "CORROBORATION-ONLY" | head -1 | cut -d: -f1)"
SECONDARY_LN2="$(echo "$OUT_GIT" | grep -n "SECONDARY" | head -1 | cut -d: -f1)"
TRAILER_LN="$(echo "$OUT_GIT" | grep -n "noreply@anthropic.com" | head -1 | cut -d: -f1)"

if [ -n "$CORRO_LN" ] && [ -n "$SECONDARY_LN2" ] && [ "$CORRO_LN" -gt "$SECONDARY_LN2" ]; then
    pass "CORROBORATION-ONLY section header follows the SECONDARY section header"
else
    fail "CORROBORATION-ONLY header missing or out of order (SECONDARY=$SECONDARY_LN2 CORRO=$CORRO_LN)"
fi

if [ -n "$TRAILER_LN" ] && [ -n "$CORRO_LN" ] && [ "$TRAILER_LN" -gt "$CORRO_LN" ]; then
    pass "a real git Co-Authored-By trailer value falls structurally within the CORROBORATION-ONLY section"
else
    fail "no real trailer value found after the CORROBORATION-ONLY header (TRAILER_LN=$TRAILER_LN CORRO_LN=$CORRO_LN)"
fi

if [ -n "$SECONDARY_LN2" ]; then
    BEFORE_SECONDARY_TRAILERS="$(echo "$OUT_GIT" | head -n "$SECONDARY_LN2" | grep -c "noreply@anthropic.com")"
    [ "$BEFORE_SECONDARY_TRAILERS" = "0" ] && pass "no real trailer data leaked into the PRIMARY/SECONDARY sections" || fail "real trailer data leaked before the SECONDARY section"
else
    fail "SECONDARY header missing in git-enabled run, cannot check for trailer leakage"
fi

rm -f "$CL" "$HO"

echo "== Test 24: check-handoff — a Phase 1B stub validates against the stub schema (RED-first, Learning #12) =="
# WHY THIS TEST EXISTS. Tests 21-22 build every fixture from good_handoff(), a
# fully-populated `status: complete` receipt, and reach the pending path with
# `sed 's/^status:.*/status: pending/'`. That is a close-out receipt with one word
# changed — it is NOT a Phase 1B stub, so the --allow-pending assertion at :378 has
# been green since 1646773 while every real stub failed. The guard was proved; the
# FIXTURE never was. These three fixtures are the missing ones: each is a verbatim
# shape taken from the 21 stubs actually committed to this repo, and each is written
# out in full rather than sed-derived, so a fixture can never drift into a receipt.
#
# Stub schema (bin/check-handoff STUB_REQUIRED_KEYS): a block is a stub iff its OWN
# `status` is `pending` — dispatch is on the block, never on the flag. See N1.

# FLOOR-4 dialect: exactly the (session, date, active_task) triple SESSION_RUNNER.md:91
# names, plus status. 4 real stubs: da46b19 S8, 65b1e8e S15, 71ae4a1 S16, 9e93588 S3.
stub_floor() {
    cat <<'EOF'
```handoff
session: S15
date: 2026-07-25
status: pending
active_task: Layer 4 — dashboard self-scan false risk (issue #59)
```
Phase 1B claim stub — `status: pending`.
EOF
}

# FORK-11 dialect: all 13 keys minus the two scores. The 14-stub pre-change majority
# (S9-S14, S18-S20, S22-S26).
stub_fork() {
    cat <<'EOF'
```handoff
session: S25
date: 2026-08-01
status: pending
active_task: BL-9 Layer 2 — the action ledger size discipline
what_was_done: pending
next_steps: pending
key_files: CHANGELOG.md:45 (the ordering rule), bin/tests.sh:504
gotchas: The risk is outbound here, not inbound — sweep for links INSIDE frozen entries
runtime_smoke: pending
changelog_ref: pending
commit: pending
```
Phase 1B claim stub — `status: pending`.
EOF
}

# SENTINEL-13 dialect: all 13 keys, the two scores written `pending`. 3 real stubs,
# all authored by the framework's own maintainer: c3157e8 S5, a4e2b30 S7, 9c9c39c S8.
stub_sentinel() {
    cat <<'EOF'
```handoff
session: S7
date: 2026-08-01
status: pending
self_score: pending
predecessor_score: pending
active_task: File the upstream issue for the enumerable-set invariant gap
what_was_done: pending
next_steps: pending
key_files: bin/check-handoff:50 (REQUIRED_KEYS; newest-receipt-only scope is the gap)
gotchas: Numbered S7 — never renumber an already-written receipt
runtime_smoke: pending
changelog_ref: pending
commit: pending
```
Phase 1B claim stub — `status: pending`.
EOF
}

# Count findings from the checker's own `  error:` lines, never the "N issue(s)"
# headline — the headline is prose, the error lines are the structured rows.
# (Isolate the row from the advisory text before counting.)
nfind() { "$BIN/check-handoff" --file "$1" --allow-pending 2>&1 | grep -c '^  error:' || true; }

# --- C1: THE UNMUTATED-FIXTURE CONTROL (positive) ---------------------------
# All three real-shaped stubs must pass cleanly. This is the control Tests 21-22
# never had: if C1 ever goes red, the FIXTURE is broken, not the guard.
for d in floor fork sentinel; do
    F="$(mktemp)"; "stub_$d" > "$F"
    if "$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1; then
        pass "C1 unmutated control: $d-dialect stub passes --allow-pending cleanly"
    else
        fail "C1 unmutated control: $d-dialect stub should pass (got $(nfind "$F") finding(s))"
    fi
    rm -f "$F"
done

# --- N1: THE KILLER TEST (flag-dispatch vs status-dispatch) -----------------
# The most likely wrong patch is `required = STUB if allow_pending else REQUIRED_KEYS`.
# Under it, a `status: complete` receipt one key short passes silently WITH the flag.
# Dispatching on the BLOCK's own status is what makes this fail correctly.
F="$(mktemp)"
good_handoff | grep -v '^gotchas:' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N1 flag-dispatch hole: a status:complete receipt missing gotchas passed WITH --allow-pending" \
    || pass "N1 status-dispatch: --allow-pending does not relax a status:complete receipt"
rm -f "$F"

# --- N2: blank is not absent ------------------------------------------------
# TWO keys, not one. B4 is a loop over all nine optional keys, so pinning it with a
# single representative would let the loop be narrowed to that one key while the suite
# stayed green — a plural claim resting on a sample of one. (Adversarial review caught
# exactly this: `if key not in required` narrowed to `if key == "key_files"` passed
# 31/31 while a blank `gotchas:` sailed through.)
for k in key_files gotchas; do
    F="$(mktemp)"
    stub_fork | sed "s/^$k:.*/$k: /" > "$F"
    "$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
        && fail "N2 blank bypass: a blanked optional key ($k) passed" \
        || pass "N2 blank optional key is a finding ($k) — omit the line instead"
    rm -f "$F"
done

# --- N3: the score sentinel must not leak onto the close-out path -----------
F="$(mktemp)"
good_handoff | sed 's/^self_score:.*/self_score: pending/' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N3 sentinel leak: self_score: pending accepted on a status:complete receipt" \
    || pass "N3 score sentinel is stub-scoped, not close-out-scoped"
rm -f "$F"

# --- N4: the sentinel is two named keys, not "any key" ----------------------
F="$(mktemp)"
stub_fork | sed 's#^key_files:.*#key_files: pending#' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N4 sentinel over-reach: key_files: pending satisfied the path:line check" \
    || pass "N4 score sentinel does not reach key_files"
rm -f "$F"

# --- N5/N6: present optional keys are validated at FULL strength ------------
F="$(mktemp)"
stub_sentinel | sed 's/^self_score:.*/self_score: 11/' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N5 range check skipped: self_score: 11 accepted in a stub" \
    || pass "N5 a non-sentinel score value still gets the 1..10 range check"
rm -f "$F"

F="$(mktemp)"
stub_fork | sed 's/^next_steps:.*/next_steps: pick next from backlog/' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N6 lint skipped: 'pick next from backlog' accepted in a stub" \
    || pass "N6 anti-pattern lints still fire inside a stub"
rm -f "$F"

# B2 covers FIVE value checks that can reach the nine optional keys; N4/N5/N6 pin three
# of them. These two pin the remaining pair — the what_was_done sha-shape check and the
# bare-placeholder sweep — so no check is correct-by-assumption in the stub branch.
F="$(mktemp)"
stub_fork | sed 's/^what_was_done:.*/what_was_done: refactored the parser/' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N6b sha-shape check skipped: sha-less what_was_done accepted in a stub" \
    || pass "N6b what_was_done still needs a sha or the literal pending inside a stub"
rm -f "$F"

F="$(mktemp)"
stub_fork | sed 's/^gotchas:.*/gotchas: TODO/' > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && fail "N6c placeholder lint skipped: 'gotchas: TODO' accepted in a stub" \
    || pass "N6c bare-placeholder lint still fires inside a stub"
rm -f "$F"

# --- N7: the floor keys must carry real values ------------------------------
# Again TWO keys, for the same reason as N2: B5 loops over session/date/active_task, so
# one representative would let it be narrowed to that key alone. `status` is deliberately
# NOT tested here — `pending` is its mandated value and is the schema selector.
for k in active_task date; do
    F="$(mktemp)"
    stub_floor | sed "s/^$k:.*/$k: pending/" > "$F"
    "$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
        && fail "N7 floor value: $k: pending accepted at Phase 1B" \
        || pass "N7 floor key $k rejects the pending sentinel (knowable at claim time)"
    rm -f "$F"
done

# N7b: the converse — `status: pending` is REQUIRED, never a finding. Without this, a
# future session "fixing" B5 to cover all four floor keys would break every stub, and
# only the C1 control would say so.
F="$(mktemp)"
stub_floor > "$F"
"$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
    && pass "N7b status: pending is exempt from B5 — it is the schema selector" \
    || fail "N7b status: pending was itself flagged; B5 must exempt status"
rm -f "$F"

# --- N8: default mode still refuses a stub, with ONE honest finding ---------
# The flag gates exactly one finding and nothing else, so an unflagged stub still
# exits 1 — no schema relaxation can produce a false green.
F="$(mktemp)"
stub_fork > "$F"
"$BIN/check-handoff" --file "$F" >/dev/null 2>&1 \
    && fail "N8 a stub passed without --allow-pending" \
    || pass "N8 a stub still fails by default (the flag gates one finding, not the schema)"
N8="$("$BIN/check-handoff" --file "$F" 2>&1 | grep -c '^  error:' || true)"
[ "$N8" = "1" ] \
    && pass "N8 default mode yields exactly ONE finding, naming the real problem" \
    || fail "N8 default mode yielded $N8 findings, expected exactly 1"
rm -f "$F"

# --- C2/R4: the tool must stop advertising a capability, and --help must work -
HELP="$("$BIN/check-handoff" --help 2>&1)"
case "$HELP" in
    *--allow-pending*) pass "C2 presence control: --help renders and documents --allow-pending" ;;
    *)                 fail "C2 presence control: --help did not mention --allow-pending" ;;
esac
if grep -qiE '1B|stub' <<< "$HELP"; then
    fail "R4 --help still advertises the flag as a Phase 1B/stub checker"
else
    pass "R4 --help no longer claims the flag checks a Phase 1B stub"
fi

# --- R5: the stub schema is a strict subset of the close-out schema ---------
python3 - "$BIN/check-handoff" <<'PY' && pass "R5 STUB_REQUIRED_KEYS is a strict subset of the 13 REQUIRED_KEYS" || fail "R5 stub schema is not a strict subset of REQUIRED_KEYS"
import sys, importlib.machinery, importlib.util
sys.dont_write_bytecode = True
ldr = importlib.machinery.SourceFileLoader("ch", sys.argv[1])
spec = importlib.util.spec_from_loader("ch", ldr)
m = importlib.util.module_from_spec(spec); ldr.exec_module(m)
sub = set(m.STUB_REQUIRED_KEYS) < set(m.REQUIRED_KEYS)
sys.exit(0 if sub and len(m.REQUIRED_KEYS) == 13 and len(m.STUB_REQUIRED_KEYS) == 4 else 1)
PY

echo '== Test 25: check-handoff — the `commit:` answer-slot rule (BL-14, RED-first per Learning #12) =='
# WHY THIS TEST EXISTS. `commit:` may legitimately read `pending` when written — a
# close-out receipt ships INSIDE the commit whose sha it would name. The distributed
# spec then PROMISED the NEXT session reconciles it (upstream PR #69 later deleted that
# promise; bin/check-handoff's docstring has the history and Test 62 pins its note to
# the spec). Nothing performed that promise: 9 of 32 receipts named no sha in the answer
# slot, one 25 days old, and this checker passed every one of them because it reads
# only blocks[0] and `pending` is not a BARE_PLACEHOLDER.
#
# RED-FIRST WAS RUN AGAINST THE REAL CORPUS, not a fixture: the new pass was executed
# against the pre-repair ledger at fd5d2d8 and returned exactly 9 findings — the same
# 9 derived independently by walking git history with the checker's own parser. That
# run is also what caught N5's hole (see below), which the fixtures alone would not
# have.
#
# THE RULE: the answer slot is the value's FIRST token, and on every receipt except
# the newest it must be a sha. Leading-token, not "contains" — see N7.

# Two-block ledger: newest on top, exactly as the real file is ordered.
two_block_ledger() {   # $1 = older block's commit: value
    cat <<EOF
\`\`\`handoff
session: S13
date: 2026-08-02
status: complete
self_score: 8
predecessor_score: 8
active_task: The newest receipt — exempt from the answer-slot rule by construction
what_was_done: Shipped the thing; commit b2c3d4e
next_steps: Reconcile the predecessor's commit: field at Phase 0
key_files: bin/check-handoff:1
gotchas: none
runtime_smoke: n/a — docs-only
changelog_ref: PR #99
commit: pending
\`\`\`
Prose for the newest receipt.

\`\`\`handoff
session: S12
date: 2026-08-01
status: complete
self_score: 8
predecessor_score: 7
active_task: The OLDER receipt — this one is governed by the rule
what_was_done: Did the earlier thing; commit a1b2c3d
next_steps: Something specific and actionable
key_files: bin/tests.sh:230
gotchas: none
runtime_smoke: n/a — docs-only
changelog_ref: PR #52
commit: $1
\`\`\`
Prose for the older receipt.
EOF
}

# Count only the structured finding rows, never the "N issue(s)" headline or the
# advisory note footer — the footer contains the phrase "answer slot" too, and
# grepping for it counted the advice as a finding on this test's first draft.
nslot() { "$BIN/check-handoff" --file "$1" ${2-} 2>&1 | grep -c '^  error: receipt'; }

# --- C1: THE UNMUTATED-FIXTURE CONTROL --------------------------------------
# The older receipt names a real sha. If C1 ever goes red, the FIXTURE is broken,
# not the guard.
F="$(mktemp)"; two_block_ledger 'a1b2c3d' > "$F"
if "$BIN/check-handoff" --file "$F" >/dev/null 2>&1; then
    pass "C1 unmutated control: older receipt naming a sha passes"
else
    fail "C1 unmutated control: should pass (got $(nslot "$F") finding(s))"
fi
rm -f "$F"

# --- N1: the `pending` dialect below the newest is caught -------------------
F="$(mktemp)"; two_block_ledger 'pending — reconciled at next Orient' > "$F"
[ "$(nslot "$F")" = "1" ] && pass "N1 older receipt with commit: pending is caught" \
    || fail "N1 older commit: pending not caught (got $(nslot "$F"))"
rm -f "$F"

# --- N2: the `this commit` dialect is caught (S25/S26 — names no sha at all) -
F="$(mktemp)"; two_block_ledger 'this commit — the split and this receipt ship together' > "$F"
[ "$(nslot "$F")" = "1" ] && pass "N2 older receipt with 'this commit' (no sha) is caught" \
    || fail "N2 'this commit' dialect not caught (got $(nslot "$F"))"
rm -f "$F"

# --- N3: THE KILLER TEST — the newest receipt is NEVER failed for pending ----
# C1/N1/N2 all carry `commit: pending` on the NEWEST block. If the exemption were
# value-based instead of positional, or if the rule ran over blocks[0], every one of
# them would fail — and the chicken-egg the ratified plan solved would be back. This
# also pins bin/tests.sh:366's long-standing "commit: pending is accepted" assertion
# at ledger scope rather than single-block scope.
F="$(mktemp)"; two_block_ledger 'a1b2c3d' > "$F"
if grep -q 'S13' <<< "$("$BIN/check-handoff" --file "$F" 2>&1)"; then
    fail "N3 the NEWEST receipt was failed for commit: pending — chicken-egg re-created"
else
    pass "N3 newest receipt is exempt by construction (never failed for commit: pending)"
fi
rm -f "$F"

# --- N4: absence is not a pass ----------------------------------------------
# A rule that only reads PRESENT values makes deleting the line a free escape.
F="$(mktemp)"; two_block_ledger 'a1b2c3d' | sed '20,$ s/^commit: a1b2c3d$//' > "$F"
[ "$(nslot "$F")" = "1" ] && pass "N4 older receipt missing commit: entirely is caught" \
    || fail "N4 missing commit: key below the newest not caught (got $(nslot "$F"))"
rm -f "$F"

# --- N5: --archived removes the exemption (the hole RED-first found) --------
# "Newest" is a property of the LEDGER, not of a file. In a sharded ledger the
# archive's blocks[0] is merely the newest IN THAT SHARD. Without --archived the
# real S18 receipt passed for three days.
F="$(mktemp)"; two_block_ledger 'a1b2c3d' > "$F"     # newest block has commit: pending
[ "$(nslot "$F" --archived)" = "1" ] && pass "N5 --archived checks block 0 too (no unearned exemption)" \
    || fail "N5 --archived did not check the first block (got $(nslot "$F" --archived))"
[ "$(nslot "$F")" = "0" ] && pass "N5b without --archived the same file's block 0 stays exempt" \
    || fail "N5b exemption leaked away without --archived"
rm -f "$F"

# --- N6: the issue-#65 boundary — validate() is still blocks[0] ONLY --------
# The 13-key schema must NOT spread to older receipts. Upstream issue #65 proposes a
# separate `--all` mode over different ground; this is not that and must not become
# it by accident.
F="$(mktemp)"; two_block_ledger 'a1b2c3d' | sed '20,$ s/^gotchas: none$//' > "$F"
if grep -q 'missing required key' <<< "$("$BIN/check-handoff" --file "$F" 2>&1)"; then
    fail "N6 the 13-key schema leaked onto an older receipt (issue #65 scope boundary crossed)"
else
    pass "N6 schema validation stays on blocks[0]; only the answer slot spans the ledger"
fi
rm -f "$F"

# --- N7: leading-token, not "contains" --------------------------------------
# `search` instead of `fullmatch` on the first token would accept any prose that
# merely CONTAINS a sha-shaped run — which every one of the 7 `pending` receipts did
# (they all cite their own claim-stub sha in the trailing prose).
F="$(mktemp)"; two_block_ledger 'pending — the prior claim commit is a1b2c3d' > "$F"
[ "$(nslot "$F")" = "1" ] && pass "N7 a sha in trailing prose does not satisfy the answer slot" \
    || fail "N7 trailing-prose sha wrongly satisfied the leading-token rule"
rm -f "$F"

# --- N8: a bare decimal is not a sha ----------------------------------------
F="$(mktemp)"; two_block_ledger '12345678' > "$F"
[ "$(nslot "$F")" = "1" ] && pass "N8 an all-decimal token is not accepted as a sha" \
    || fail "N8 all-decimal token wrongly accepted as a sha"
rm -f "$F"

# --- N9: fullmatch, not search — the token must BE a sha, not CONTAIN one ---
# N7 does not cover this and a mutation run proved it: N7's first token is plain
# `pending`, which contains no sha-shaped run, so search and fullmatch agree on it and
# the fullmatch->search mutant SURVIVED the whole suite. This fixture is the one that
# separates them — an em-dash bound directly to the sha with no space, one typo away
# from what S27's real receipt wrote. leads_with_sha() deliberately does not strip it.
F="$(mktemp)"; two_block_ledger 'pending—a1b2c3d' > "$F"
[ "$(nslot "$F")" = "1" ] && pass "N9 a token CONTAINING a sha does not satisfy the slot (fullmatch, not search)" \
    || fail "N9 fullmatch degraded to search — a token merely containing a sha was accepted"
rm -f "$F"

# --- N10: an unfinished stub below the newest is NOT double-reported --------
# A `status: pending` block below the newest means a session claimed and never closed
# out. That is the status finding's business and Phase 0 reconcile's remedy; reporting
# its empty answer slot here too would be noise pointing at the wrong repair. Pins the
# stub-skip guard, which no other assertion reaches.
F="$(mktemp)"
{ two_block_ledger 'a1b2c3d' | sed -n '1,17p'
  printf '\n```handoff\nsession: S11\ndate: 2026-07-31\nstatus: pending\nactive_task: Claimed and never closed out\n```\nProse.\n'
} > "$F"
[ "$(nslot "$F")" = "0" ] && pass "N10 an unfinished stub below the newest is not reported for its answer slot" \
    || fail "N10 stub below the newest was double-reported (got $(nslot "$F"))"
rm -f "$F"

# --- L1: THE LIVE-CORPUS ASSERTION ------------------------------------------
# Every other check-handoff assertion in this file runs against a mktemp fixture, so
# nothing observes the REAL ledger. This is the half of Learning #9 the `commit:`
# field never had: it trips on the next `bash bin/tests.sh` rather than waiting for
# someone to remember. Precedent: Test 10 runs check-links bare against the real tree.
# If this goes red, the ledger drifted — reconcile it, do not weaken the test.
# SCOPE-ISOLATED ON PURPOSE — count answer-slot ROWS, never the process exit status.
# As first written these two assertions keyed on the exit code, which is 1 if ANY of the
# tool's three passes finds anything. The moment Test 26's locator pass was added, both
# went red against a ledger whose `commit:` fields were all correct, reporting "an
# unreconciled commit: answer slot" for a defect in a different field. An exit code is a
# union; these assertions are about one member of it. Same reason nslot() exists at all.
LEDGER="$(cd "$BIN/.." && pwd)"
if [ -f "$LEDGER/HANDOFFS.md" ]; then
    if [ "$(nslot "$LEDGER/HANDOFFS.md" --allow-pending)" = "0" ]; then
        pass "L1 live ledger: every receipt below the newest names a commit sha"
    else
        "$BIN/check-handoff" --file "$LEDGER/HANDOFFS.md" --allow-pending 2>&1 | sed 's/^/    /'
        fail "L1 live ledger has an unreconciled commit: answer slot (see above)"
    fi
else
    pass "L1 skipped: no root HANDOFFS.md (adopter tree or fresh clone)"
fi
if [ -f "$LEDGER/docs/archive/HANDOFFS-archive.md" ]; then
    if [ "$(nslot "$LEDGER/docs/archive/HANDOFFS-archive.md" --archived)" = "0" ]; then
        pass "L1b archived ledger shard: every receipt names a commit sha"
    else
        "$BIN/check-handoff" --file "$LEDGER/docs/archive/HANDOFFS-archive.md" --archived 2>&1 | sed 's/^/    /'
        fail "L1b archived ledger shard has an unreconciled commit: answer slot (see above)"
    fi
else
    pass "L1b skipped: no archived ledger shard"
fi

# --- R6: --help documents --archived ----------------------------------------
case "$("$BIN/check-handoff" --help 2>&1)" in
    *--archived*) pass "R6 --help documents --archived" ;;
    *)            fail "R6 --help does not mention --archived" ;;
esac

echo ''
echo '== Test 26: check-handoff — the `changelog_ref` locator-form rule (BL-15, RED-first) =='
# WHY THIS TEST EXISTS. BL-15 alleged `changelog_ref` carried BL-14's escape. It does
# carry the deictic-deferral population BL-15 counted — 13 of 32, "this commit" x12 plus
# archive-S1's "this branch" — but all 13 name their entry by a quoted ### title BEFORE
# the deferral, and since 7752114 all 13 carry a real sha in their own `commit:`. The
# deferral is a resolvable back-reference, not an escape. What the measurement DID find
# is a different defect: 9 root-relative `CHANGELOG.md:<N>` anchors in 8 receipts, 8 of
# them correct the day they were written and 0 of 9 resolving to their stated referent
# afterwards. Four land in front matter above every entry; four land inside an entry
# written on a later day.
#
# RED-FIRST WAS RUN AGAINST THE REAL CORPUS, not a fixture: executed against the
# unrepaired ledger the new pass returned exactly 9 findings — the same 9 derived
# independently by walking git history — and 0 against the archive shard, measured
# rather than assumed.
#
# THE RULE is a PROHIBITION, not a resolution check. Its truth value depends only on the
# receipt's own bytes, so no later prepend, retitle or archive split can turn a passing
# receipt red. The rejected alternative — assert each reference RESOLVES to a real ###
# heading — goes red whenever someone legitimately retitles a ledger entry, which this
# repo does to correct false claims (de46858). NO blocks[0] exemption: unlike `commit:`
# there is no chicken-egg, so the prohibition is satisfiable the instant it is written.

# One receipt, one changelog_ref value. Newest-position by default so the absence of a
# blocks[0] exemption is what every positive assertion below actually exercises.
one_ref_ledger() {   # $1 = changelog_ref value
    cat <<EOF
\`\`\`handoff
session: S31
date: 2026-08-02
status: complete
self_score: 8
predecessor_score: 8
active_task: Sole receipt — newest by position, and NOT exempt from this rule
what_was_done: Shipped the thing; commit b2c3d4e
next_steps: Something specific and actionable
key_files: bin/check-handoff:1
gotchas: none
runtime_smoke: n/a — docs-only
changelog_ref: $1
commit: a1b2c3d
\`\`\`
Prose.
EOF
}

# Count ONLY locator rows. Deliberately not `^  error: receipt` — that is nslot()'s
# prefix, and a row starting that way would be absorbed into Test 25's assertions
# instead of this one's. The checker's message begins "changelog_ref in receipt" for
# exactly this reason.
nloc() { "$BIN/check-handoff" --file "$1" ${2-} 2>&1 | grep -c '^  error: changelog_ref'; }

# --- C0: THE UNMUTATED-FIXTURE CONTROL --------------------------------------
# The house form: name the entry by its quoted heading. If C0 goes red the FIXTURE is
# broken, not the guard. Broken once by hand and watched to fail before being trusted.
F="$(mktemp)"; one_ref_ledger 'CHANGELOG.md "2026-08-02 · [BL-15] The locator-form rule"' > "$F"
if "$BIN/check-handoff" --file "$F" >/dev/null 2>&1; then
    pass "C0 unmutated control: a quoted-heading changelog_ref passes"
else
    "$BIN/check-handoff" --file "$F" 2>&1 | sed 's/^/    /'
    fail "C0 unmutated control went red — the fixture is broken, not the guard"
fi
rm -f "$F"

# --- C1/C2/C3: FALSE-POSITIVE CONTROLS, all three measured in the corpus -----
# The two prescribed seed forms (starter-kit/HANDOFFS.md:63) must stay legal, or the
# rule would fail the very form the distributed spec asks adopters to write.
F="$(mktemp)"; one_ref_ledger 'PR #52' > "$F"
[ "$(nloc "$F")" = "0" ] && pass "C1 the seed's own 'PR #N' form is not a finding" \
    || fail "C1 'PR #52' was flagged — the rule contradicts starter-kit/HANDOFFS.md:63"
rm -f "$F"

# A distributed TEMPLATE is stable: it is not prepended to and its front matter is not
# rewritten per session. 16 such prefixed citations exist across the live corpus.
F="$(mktemp)"; one_ref_ledger 'the rule at starter-kit/CHANGELOG.md:92, entry "Foo"' > "$F"
[ "$(nloc "$F")" = "0" ] && pass "C2 a starter-kit/ template line cite is not a finding" \
    || fail "C2 prefix-awareness lost — starter-kit/CHANGELOG.md:92 was flagged"
rm -f "$F"

# An archived shard is frozen at write, so a line number into it cannot decay.
F="$(mktemp)"; one_ref_ledger 'docs/archive/CHANGELOG-through-v3.6.md:46 "Foo"' > "$F"
[ "$(nloc "$F")" = "0" ] && pass "C3 a frozen archive shard line cite is not a finding" \
    || fail "C3 prefix-awareness lost — an archived-shard anchor was flagged"
rm -f "$F"

# --- N1: the defect itself, on the NEWEST receipt ---------------------------
# The whole point of having no blocks[0] exemption. If the answer-slot rule's positional
# skip were copied here, this returns 0 and the rule guards nothing at the head of the file.
F="$(mktemp)"; one_ref_ledger 'CHANGELOG.md:68 "2026-08-01 · [BL-9] Layer 2"' > "$F"
[ "$(nloc "$F")" = "1" ] && pass "N1 a root CHANGELOG.md:<N> anchor is caught on the NEWEST receipt" \
    || fail "N1 root anchor not caught on blocks[0] (got $(nloc "$F")) — exemption wrongly copied"
rm -f "$F"

# --- N2: an anchor in TRAILING prose, not the leading token ------------------
# S28's second anchor is exactly this shape, and it is the one anchor in the corpus that
# was wrong the day it was written. A leading-token predicate (the answer-slot rule's
# shape) would miss it entirely.
F="$(mktemp)"; one_ref_ledger 'CHANGELOG.md "Some entry"; the repair entry is CHANGELOG.md:118' > "$F"
[ "$(nloc "$F")" = "1" ] && pass "N2 an anchor in trailing prose is caught (not a leading-token rule)" \
    || fail "N2 trailing-prose anchor missed (got $(nloc "$F"))"
rm -f "$F"

# --- N3: HANDOFFS.md is a live ledger too ------------------------------------
F="$(mktemp)"; one_ref_ledger 'CHANGELOG.md "Entry"; see HANDOFFS.md:8 for the count' > "$F"
[ "$(nloc "$F")" = "1" ] && pass "N3 a root HANDOFFS.md:<N> anchor is caught, not only CHANGELOG" \
    || fail "N3 root HANDOFFS.md anchor missed (got $(nloc "$F"))"
rm -f "$F"

# --- N4: one finding PER ANCHOR, so the count equals the repair size ---------
# S28 carries two. A per-receipt count would understate every multi-anchor repair.
F="$(mktemp)"; one_ref_ledger 'CHANGELOG.md:70 "A"; the repair entry is CHANGELOG.md:118' > "$F"
[ "$(nloc "$F")" = "2" ] && pass "N4 two anchors in one value yield two findings (per anchor, not per receipt)" \
    || fail "N4 expected 2 findings for a two-anchor value (got $(nloc "$F"))"
rm -f "$F"

# --- N5: a bare filename mention, with no line number, stays legal -----------
# This is what the repair turns every flagged value INTO, so if it were a finding the
# repair could not converge.
F="$(mktemp)"; one_ref_ledger 'CHANGELOG.md "2026-08-01 · [BL-9] Layer 2", commit 3aee4e3' > "$F"
[ "$(nloc "$F")" = "0" ] && pass "N5 a filename with no :<N> is legal (the repaired form converges)" \
    || fail "N5 the repaired form was itself flagged (got $(nloc "$F")) — the rule cannot converge"
rm -f "$F"

# --- N6: an older receipt is checked too ------------------------------------
# Complements N1: the rule spans the ledger, so neither end is exempt.
F="$(mktemp)"
{ one_ref_ledger 'CHANGELOG.md "Newest entry"'
  cat <<'EOS'

```handoff
session: S30
date: 2026-08-01
status: complete
self_score: 8
predecessor_score: 8
active_task: The OLDER receipt — clean newest above it, so only this one can fire
what_was_done: Did the earlier thing; commit a1b2c3d
next_steps: Something specific and actionable
key_files: bin/tests.sh:1
gotchas: none
runtime_smoke: n/a — docs-only
changelog_ref: CHANGELOG.md:35 "Older entry"
commit: a1b2c3d
```
Prose for the older receipt.
EOS
} > "$F"
[ "$(nloc "$F")" = "1" ] && pass "N6 an older receipt's anchor is caught (the rule spans the ledger)" \
    || fail "N6 older-receipt anchor missed (got $(nloc "$F"))"
rm -f "$F"

# --- N7: a Phase 1B stub is skipped whole -----------------------------------
# changelog_ref is not in STUB_REQUIRED_KEYS; a stub that carries one anyway is not this
# pass's business, and reporting it would fire during every session's own claim commit.
F="$(mktemp)"
cat > "$F" <<'EOS'
```handoff
session: S32
date: 2026-08-02
status: pending
active_task: Claimed, not closed out
changelog_ref: CHANGELOG.md:68 "not yet real"
```
Prose.
EOS
[ "$(nloc "$F")" = "0" ] && pass "N7 a status: pending stub is skipped whole" \
    || fail "N7 a Phase 1B stub was flagged (got $(nloc "$F"))"
rm -f "$F"

# --- N8: an empty value is validate()'s finding, not this pass's ------------
# Pins the BEHAVIOUR, and deliberately not a guard: the checker has no empty-value skip,
# because an empty string contains no anchor, so no mutant could falsify one. Written
# this way so nobody adds an unkillable line later believing this test covers it.
F="$(mktemp)"; one_ref_ledger '' > "$F"
[ "$(nloc "$F")" = "0" ] && pass "N8 an empty changelog_ref is not double-reported here" \
    || fail "N8 empty value double-reported as a locator finding (got $(nloc "$F"))"
rm -f "$F"

# --- N9: a time, a ratio, and a URL are not ledger anchors ------------------
# The naive `path:digits` shape matches all three; requiring the CHANGELOG/HANDOFFS stem
# plus `.md` is what keeps them out.
F="$(mktemp)"
one_ref_ledger 'CHANGELOG.md "Entry"; written 18:24, ratio 3:1, https://github.com/KJ5HST/methodology/pull/63' > "$F"
[ "$(nloc "$F")" = "0" ] && pass "N9 a time, a ratio and a URL are not ledger anchors" \
    || fail "N9 false positive on non-anchor colon-digit text (got $(nloc "$F"))"
rm -f "$F"

# --- L2: THE LIVE-CORPUS ASSERTIONS -----------------------------------------
# Same role as Test 25's L1: every assertion above runs on a mktemp fixture, so nothing
# observes the REAL ledger. If these go red the ledger drifted — repair it, do not
# weaken the test. --allow-pending so an in-flight Phase 1B stub is not the finding.
if [ -f "$LEDGER/HANDOFFS.md" ]; then
    if [ "$(nloc "$LEDGER/HANDOFFS.md" --allow-pending)" = "0" ]; then
        pass "L2 live ledger: no changelog_ref addresses a live ledger by line number"
    else
        "$BIN/check-handoff" --file "$LEDGER/HANDOFFS.md" --allow-pending 2>&1 | sed 's/^/    /'
        fail "L2 live ledger carries a positional ledger address (see above)"
    fi
else
    pass "L2 skipped: no root HANDOFFS.md (adopter tree or fresh clone)"
fi
if [ -f "$LEDGER/docs/archive/HANDOFFS-archive.md" ]; then
    if [ "$(nloc "$LEDGER/docs/archive/HANDOFFS-archive.md" --archived)" = "0" ]; then
        pass "L2b archived ledger shard: no positional ledger address"
    else
        "$BIN/check-handoff" --file "$LEDGER/docs/archive/HANDOFFS-archive.md" --archived 2>&1 | sed 's/^/    /'
        fail "L2b archived ledger shard carries a positional ledger address (see above)"
    fi
else
    pass "L2b skipped: no archived ledger shard"
fi

echo ""
# Test 27 (the pre-commit hook's Phase 1B claim carve-out, S32) was removed with the carve-out itself:
# BL-57 P5, decision D10 (S178). Under the Action Ledger's lifecycle a claim commit carries an
# (in progress) entry, so the hook exempts no claim. The numbers after it are unchanged.

echo "== Test 28: BOOTSTRAP's never-overwrite list is pinned to the manifest (RED-first, Learning #12) =="
# The agent-facing update path ("Update methodology using <url>") is PROSE, and until 2026-08-04 it
# said only "fetch the latest starter-kit files and overlay them" -- naming no exception. An agent
# following that overwrites CHANGELOG.md and HANDOFFS.md with empty templates and destroys the
# adopter's history, which is precisely what SEED disposition exists to prevent. bin/sync refuses
# structurally; prose has nothing but this assertion. So the list is pinned to _manifest, not trusted.
BS="$STARTER/BOOTSTRAP.md"
# Anchor on the TABLE ROW, not on the phrase. 'never overwrite' also appears in the surrounding
# prose, and an earlier draft of this test grepped the first match -- so it read the prose line,
# found no filenames in it, and reported all four seeds missing from a row that was in fact fine.
# An assertion that cannot see its own artifact fails for the wrong reason (fork Learning #16).
NOOVERWRITE="$(grep -n '^| \*\*Adopter-owned\*\*' "$BS" | head -1 | cut -d: -f1)"
[ -n "$NOOVERWRITE" ] && pass "bootstrap: a 'never overwrite' rule exists in the update path" \
    || fail "bootstrap: no 'never overwrite' rule found — the URL update path can destroy history"
if [ -n "$NOOVERWRITE" ]; then
    ROWTEXT="$(sed -n "${NOOVERWRITE}p" "$BS")"
    MISSING=""
    while IFS= read -r seed; do
        # A here-string, not a pipe -- BL-43: the producer is a row of the real BOOTSTRAP.md.
        grep -qF "$seed" <<< "$ROWTEXT" || MISSING="$MISSING $seed"
    done < <(python3 -c "import sys; sys.path.insert(0, '$BIN'); import _manifest; \
        print('\n'.join(d for _s, d, x in _manifest.DISTRIBUTION if x == _manifest.SEED))")
    [ -z "$MISSING" ] && pass "bootstrap: every adopter-owned seed is named in the never-overwrite row" \
        || fail "bootstrap: adopter-owned seed(s) absent from the never-overwrite row:$MISSING"
    # The converse matters just as much: a TRACKED file listed as never-overwrite would freeze it at
    # the adopter's old version forever, and no sync would ever correct it.
    WRONG=""
    while IFS= read -r t; do
        # A here-string, not a pipe -- BL-43, and this arm is the SILENT direction: a pipeline
        # scored failed on a match drops a real finding instead of raising it.
        grep -qF "$t" <<< "$ROWTEXT" && WRONG="$WRONG $t"
    done < <(python3 -c "import sys; sys.path.insert(0, '$BIN'); import _manifest; \
        print('\n'.join(d for _s, d, x in _manifest.DISTRIBUTION if x == _manifest.TRACKED and '/' not in d))")
    [ -z "$WRONG" ] && pass "bootstrap: no tracked file is mislabelled adopter-owned" \
        || fail "bootstrap: tracked file(s) wrongly listed as never-overwrite:$WRONG"
fi

echo "== Test 29: CHANGELOG.md Reconcile-on-read entries stay inside the compact norm (RED-first, S46) =="
# Before S46's compaction, 19 Reconcile-on-read entries ran 13-48 body lines each (556 lines /
# 46,153 B total across the 18 that existed at S45's claim) -- an identical derivation method
# re-narrated in full prose every single time. The norm compacted them to a handful of lines each
# and stated the method once in the front matter (see that paragraph, just above "## 2026-08").
# This test is the mechanical half of "new entries stay inside it": a body over budget means the
# norm eroded. Two budgets, not one -- an adversarial verification pass caught that a single flat
# cap would either truncate the one-time bulk repair entry's real content or let the recurring
# per-session discharges drift too high: DISCHARGE_BUDGET covers the class this whole exercise was
# about (max observed 10, after restoring facts the first cut had dropped) with a small margin;
# REPAIR_BUDGET is looser because that entry is a one-time historical event, never repeated, so it
# is not the erosion risk this test exists to catch (max observed 16).
# IT READS THE ARCHIVES, NOT ONLY THE LIVE FILE (S87). This check keyed on `CHANGELOG.md` alone
# until a trim moved all 10 remaining Reconcile-on-read entries into
# `docs/archive/CHANGELOG-through-2026-08-11.md`, leaving the live count at 0 -- and the pass
# condition below requires a NON-ZERO count, so a correct, operator-directed archive turned this
# test red while nothing had eroded. That is the same blind spot the source-tag audit in
# `CHANGELOG.md`'s own front matter already fixed for itself ("after the split it would have stopped
# counting the archived entries at all"), and the same "found nothing" / "could not read this"
# conflation `methodology_trim.py`'s classify_empty was widened for (UAT F1). Reading live+archives
# keeps the presence control meaningful across every future split: the population is the whole
# ledger, which is where the norm has to hold, not whichever shard happens to be live today.
# Written to a temp file and run from there, never inside $( ): bash 3.2 reads a heredoc body
# inside a command substitution as shell text, and a quote or backtick in it can mangle it (Test 65).
RECON_PY="$(mktemp)"
cat > "$RECON_PY" <<'PY'
import re, sys
DISCHARGE_BUDGET = 12
REPAIR_BUDGET = 20
recon_re = re.compile(r"^### \d{4}-\d{2}-\d{2} · \[ad hoc\] Reconcile-on-read")
discharge_re = re.compile(r"^### \d{4}-\d{2}-\d{2} · \[ad hoc\] Reconcile-on-read: S\d+'s")
count = 0
violations = []
for path in sys.argv[1:]:
    with open(path, encoding="utf-8") as f:
        lines = f.readlines()
    heading_idxs = [i for i, l in enumerate(lines) if l.startswith("### ")]
    heading_idxs.append(len(lines))
    for idx, hi in enumerate(heading_idxs[:-1]):
        if recon_re.match(lines[hi]):
            count += 1
            end = heading_idxs[idx + 1]
            body = [l for l in lines[hi + 1:end] if l.strip() != ""]
            budget = DISCHARGE_BUDGET if discharge_re.match(lines[hi]) else REPAIR_BUDGET
            if len(body) > budget:
                violations.append(f"{path.split('/')[-1]}: {lines[hi].strip()[:60]} "
                                  f"({len(body)} lines, budget {budget})")
print(count)
for v in violations:
    print("VIOLATION:", v)
PY
RECON_CHECK="$(python3 "$RECON_PY" "$METHODOLOGY/CHANGELOG.md" "$METHODOLOGY"/docs/archive/CHANGELOG-*.md)"
rm -f "$RECON_PY"
RECON_COUNT="$(echo "$RECON_CHECK" | head -1)"
RECON_VIOLATIONS="$(echo "$RECON_CHECK" | grep -c '^VIOLATION:')"
if [ "$RECON_COUNT" -gt 0 ] 2>/dev/null && [ "$RECON_VIOLATIONS" = "0" ]; then
    pass "reconcile-on-read: all $RECON_COUNT entries (live + archives) stay within their body budget"
else
    fail "reconcile-on-read: budget violated -- $(echo "$RECON_CHECK" | grep '^VIOLATION:')"
fi

# The norm's own explanation must still be present -- if it is silently deleted, the compact
# entries below it become unexplained shorthand for the next reader.
grep -q "Reconcile-on-read entries below — the compact form, and the method stated once" "$METHODOLOGY/CHANGELOG.md" \
    && pass "reconcile-on-read: the front-matter norm paragraph is present" \
    || fail "reconcile-on-read: the front-matter norm paragraph is missing"

# RED-observed, not inherited (Learning #13): prove the budget check actually fires on a NEW
# violation, on a scratch copy -- never on the tracked file. Uses a per-session discharge heading
# (the tighter of the two budgets), so this also proves the two classes are distinguished correctly
# -- a mutant collapsing back to one flat budget would still pass this assertion, so Test 29's own
# regex split is covered by the count/violation logic above, not by this fixture alone.
RECON_SCRATCH="$(mktemp)"
cp "$METHODOLOGY/CHANGELOG.md" "$RECON_SCRATCH"
{
    echo ""
    echo "### 2099-01-01 · [ad hoc] Reconcile-on-read: S999's \`commit:\` field → \`0000000\` — synthetic overlong fixture"
    echo ""
    for i in $(seq 1 20); do echo "Line $i of a body that has regressed back to essay length."; done
} >> "$RECON_SCRATCH"
# Written to a temp file and run from there, never inside $( ): bash 3.2 reads a heredoc body
# inside a command substitution as shell text, and a quote or backtick in it can mangle it (Test 65).
RECON_SCRATCH_PY="$(mktemp)"
cat > "$RECON_SCRATCH_PY" <<'PY'
import re, sys
DISCHARGE_BUDGET = 12
REPAIR_BUDGET = 20
with open(sys.argv[1], encoding="utf-8") as f:
    lines = f.readlines()
heading_idxs = [i for i, l in enumerate(lines) if l.startswith("### ")]
heading_idxs.append(len(lines))
recon_re = re.compile(r"^### \d{4}-\d{2}-\d{2} · \[ad hoc\] Reconcile-on-read")
discharge_re = re.compile(r"^### \d{4}-\d{2}-\d{2} · \[ad hoc\] Reconcile-on-read: S\d+'s")
violations = 0
for idx, hi in enumerate(heading_idxs[:-1]):
    if recon_re.match(lines[hi]):
        end = heading_idxs[idx + 1]
        body = [l for l in lines[hi + 1:end] if l.strip() != ""]
        budget = DISCHARGE_BUDGET if discharge_re.match(lines[hi]) else REPAIR_BUDGET
        if len(body) > budget:
            violations += 1
print(violations)
PY
RECON_SCRATCH_CHECK="$(python3 "$RECON_SCRATCH_PY" "$RECON_SCRATCH")"
rm -f "$RECON_SCRATCH_PY"
rm -f "$RECON_SCRATCH"
[ "$RECON_SCRATCH_CHECK" -ge 1 ] 2>/dev/null \
    && pass "reconcile-on-read: a synthetic 20-line discharge entry on a scratch copy is caught (RED observed)" \
    || fail "reconcile-on-read: a synthetic 20-line discharge entry on a scratch copy was NOT caught"

echo "== Test 30: model-report — Source 1 parses BOTH \`**Model:**\` dialects (BL-20, RED-first, Learning #12) =="
# BL-20: CHANGELOG_MODEL_RE required a leading `- ` (the seed's list-item form). This repo's own
# live CHANGELOG.md writes the bullet bare, at line start, with no leading `- ` -- so Source 1 read
# a file with 9 (now more) real Model bullets as having none. Fixture carries both dialects side by
# side, plus a control entry with no bullet at all, so a fix that widens the regex too far (e.g. into
# matching an unrelated line) would still be caught by the control's absence.
CL30="$(mktemp)"
cat > "$CL30" <<'EOF'
# Changelog

### 2026-01-01 · [ad hoc] list-form entry (the seed's documented dialect)
- **Change:** something shipped
- **Commit/PR:** `abc1234`
- **Session:** S10 · **Verified:** n/a — fixture
- **Model:** Claude Opus 5

### 2026-01-02 · [ad hoc] bare-form entry (this repo's own live dialect)

**Model:** Claude Sonnet 5.
Free-text prose follows, unindented, exactly like this repo's real CHANGELOG.md entries.

### 2026-01-03 · [ad hoc] entry with NO Model bullet at all (control)
- **Change:** something else shipped
- **Commit/PR:** `def5678`
- **Session:** S12 · **Verified:** n/a — fixture
EOF
HO30="$(mktemp)"
cat > "$HO30" <<'EOF'
```handoff
session: S1
date: 2026-01-01
status: complete
self_score: 8
predecessor_score: 7
active_task: fixture
what_was_done: abc1234
next_steps: fixture
key_files: a.py:1
gotchas: fixture
runtime_smoke: n/a
changelog_ref: n/a
commit: abc1234
```
EOF
OUT30="$("$BIN/model-report" --changelog "$CL30" --handoffs "$HO30" --no-git 2>&1)"
rm -f "$CL30" "$HO30"

grep -q "Claude Opus 5" <<< "$OUT30" && pass "list-form (\`- **Model:**\`) bullet still parsed" || fail "list-form bullet regressed"
grep -q "Claude Sonnet 5" <<< "$OUT30" && pass "bare-form (\`**Model:**\`, this repo's live dialect) bullet now parsed" || fail "bare-form bullet NOT parsed -- BL-20 unfixed"
grep -q "S12" <<< "$OUT30" && fail "control entry with no Model bullet was fabricated into Source 1" || pass "control entry without a Model bullet correctly omitted"

# Real-file proof, not just a synthetic fixture: BL-20's actual population lives in this repo's own
# ledger. Before the fix, this invocation prints the empty-population sentinel string
# against a file that in fact carries multiple bullets -- the exact silent failure BL-20 describes.
# The ledger is the live file PLUS its frozen shards (fork, BL-95 R2): a trim moves the entries that
# carry the **Model:** bullets out of the live file, and at R2 the last of them left, so a live-only
# read went red on a correct trim. The union is the idiom the source-tag audit in CHANGELOG.md uses,
# and a shard is frozen, so this proof cannot decay under a later trim.
CL30_REAL="$(mktemp)"
( cd "$METHODOLOGY" && cat CHANGELOG.md $(git ls-files 'docs/archive/CHANGELOG-*.md') ) > "$CL30_REAL"
OUT30_REAL="$("$BIN/model-report" --changelog "$CL30_REAL" --handoffs "$METHODOLOGY/HANDOFFS.md" --no-git 2>&1)"
rm -f "$CL30_REAL"
# A HERE-STRING, NOT A PIPE -- BL-43. The producer is the report over this repo's own LIVE
# ledgers, so it grows with them (11,488 B measured today, against a 65,536 B pipe capacity).
# `grep -q` exits at its first match while `echo` may still have bytes to write; SIGPIPE kills
# `echo`, and `set -uo pipefail` (:5) scores the MATCHED pipeline as FAILED. The failing arm
# here is `|| pass`, so the race would make a real BL-20 regression read as green.
grep -q "no CHANGELOG.md entries carry a" <<< "$OUT30_REAL" && fail "Source 1 still reports empty against this repo's own ledger (live file and shards)" || pass "Source 1 reports a non-empty population against this repo's own ledger (live file and shards)"

echo "== Test 31: model-report -- Source 1 parses a multi-tag \`### \` header and reports (not folds) any header it still can't parse (BL-33, RED-first, Learning #12) =="
# BL-33: CHANGELOG_ENTRY_RE required exactly one bracketed tag, so a real header carrying two
# adjacent tags (CHANGELOG.md:378's `[BL-14][BL-17]`) never matched -- and because parse_changelog_models
# never reset `cur` on a `### `-prefixed line that failed to match, that entry's own **Model:** bullet
# was silently absorbed into the PRECEDING entry instead of being dropped or reported. Fixture carries
# a multi-tag header (must now parse as its own entry), a deliberately malformed `### ` header with no
# middle dot (must be reported, and must NOT donate its Model bullet to either neighbor), and a valid
# entry after it (must still parse correctly -- proves the malformed line doesn't wedge the parser).
CL31="$(mktemp)"
cat > "$CL31" <<'EOF'
# Changelog

### 2026-01-01 · [ad hoc] entry before the multi-tag header
- **Model:** Claude Opus 5

### 2026-01-02 · [BL-9][BL-10] multi-tag entry (two adjacent [TAG] groups)

**Model:** Claude Sonnet 5.
Free-text prose, exactly like this repo's real multi-tag entry.

### 2026-01-03 [BL-11] malformed header -- no middle dot, must not match

**Model:** Claude Haiku 4.5.
This bullet must be dropped, not folded into the multi-tag entry above.

### 2026-01-04 · [BL-12] valid entry after the malformed header
- **Model:** Claude Opus 5.1
EOF
HO31="$(mktemp)"
cat > "$HO31" <<'EOF'
```handoff
session: S1
date: 2026-01-01
status: complete
self_score: 8
predecessor_score: 7
active_task: fixture
what_was_done: abc1234
next_steps: fixture
key_files: a.py:1
gotchas: fixture
runtime_smoke: n/a
changelog_ref: n/a
commit: abc1234
```
EOF
OUT31="$("$BIN/model-report" --changelog "$CL31" --handoffs "$HO31" --no-git 2>&1)"
rm -f "$CL31" "$HO31"

grep -q '\[BL-9\]\[BL-10\]' <<< "$OUT31" && pass "multi-tag \`### \` header (\`[BL-9][BL-10]\`) parsed as its own entry" || fail "multi-tag header still not parsed -- BL-33 unfixed"
grep -q "Claude Haiku 4.5" <<< "$OUT31" && fail "malformed header's Model bullet was fabricated into some other entry" || pass "malformed header's Model bullet correctly dropped, not fabricated"
grep -qi "WARNING.*BL-33" <<< "$OUT31" && pass "an unparsed \`### \` header is reported as a loud warning, not silently folded" || fail "no loud warning for the unparsed \`### \` header"
grep -q "2026-01-03 \[BL-11\] malformed header" <<< "$OUT31" && pass "the warning names the exact unparsed line" || fail "warning did not identify the offending line"
OPUS5_LN="$(echo "$OUT31" | grep -n "Claude Opus 5$" | head -1 | cut -d: -f1)"
SONNET_LN="$(echo "$OUT31" | grep -n "Claude Sonnet 5" | head -1 | cut -d: -f1)"
if [ -n "$OPUS5_LN" ] && [ -n "$SONNET_LN" ] && [ "$SONNET_LN" -gt "$OPUS5_LN" ]; then
    pass "entry before the multi-tag header kept its own Model value (not overwritten by the multi-tag entry's)"
else
    fail "entry before the multi-tag header lost or misattributed its Model value (OPUS5_LN=$OPUS5_LN SONNET_LN=$SONNET_LN)"
fi
grep -q "Claude Opus 5.1" <<< "$OUT31" && pass "the valid entry AFTER the malformed header still parsed (parser not wedged)" || fail "entry after the malformed header failed to parse"

# Real-file proof: this repo's own ledger carries exactly the multi-tag header BL-33
# describes (`[BL-14][BL-17]`, CHANGELOG.md:378 at raise time) and no other unparsed `### ` lines --
# so Source 1's reported count must equal the raw anchored **Model:** bullet count exactly, and no
# WARNING should fire against real, well-formed data. The ledger is the live file PLUS its frozen
# shards (fork, BL-95 R2, as Test 30 above): read from the live file alone, this row compared 0 with
# 0 once a trim left no bullet in it -- a pass that proved nothing.
CL31_REAL="$(mktemp)"
( cd "$METHODOLOGY" && cat CHANGELOG.md $(git ls-files 'docs/archive/CHANGELOG-*.md') ) > "$CL31_REAL"
OUT31_REAL="$("$BIN/model-report" --changelog "$CL31_REAL" --handoffs "$METHODOLOGY/HANDOFFS.md" --no-git 2>&1)"
TOOL_COUNT="$(echo "$OUT31_REAL" | grep -c '^2026-\|^20[0-9][0-9]-')"
RAW_COUNT="$(grep -cE '^-?[[:space:]]*\*\*Model:\*\*' "$CL31_REAL")"
rm -f "$CL31_REAL"
if [ "$TOOL_COUNT" = "$RAW_COUNT" ]; then
    pass "Source 1's entry count ($TOOL_COUNT) matches the raw anchored **Model:** grep ($RAW_COUNT) against this repo's own ledger (live file and shards)"
else
    fail "Source 1's entry count ($TOOL_COUNT) still disagrees with the raw anchored **Model:** grep ($RAW_COUNT) -- BL-33 population gap unfixed"
fi
# A HERE-STRING, NOT A PIPE -- BL-43, same producer and same silent direction as Test 30's
# sentinel check above: a WARNING printed early in a grown report would be scored as no match.
grep -qi "WARNING" <<< "$OUT31_REAL" && fail "Source 1 raised a WARNING against this repo's own well-formed ledger (live file and shards)" || pass "no false-positive WARNING against this repo's own ledger (live file and shards)"

# ---------------------------------------------------------------------------
# Tests 32-34 — structural invariants for the repo's OWN numbered sets (issue #65).
#
# Learning #12 pointed at the files Learning #12 lives in: before these, a Learning
# row could be renumbered, duplicated, malformed or deleted, and an older handoff
# receipt destroyed outright, with the whole suite still green.
#
# Every mutation below is driven RED first (issue #65 makes that precondition
# non-negotiable) AND guarded against vacuity: `mutate` aborts if the edit did not
# change the file, because a fixture that silently fails to break anything is a test
# that proves nothing. Two mutations were caught being vacuous exactly this way while
# these tests were written.
# ---------------------------------------------------------------------------

# mutate SRC DST PY — apply a python transform, failing loudly if it is a no-op.
mutate() {
    python3 - "$1" "$2" "$3" <<'PY'
import sys
src, dst, expr = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(src, encoding="utf-8").read()
new = eval(expr, {"s": s, "re": __import__("re")})
if new == s:
    sys.stderr.write("MUTATION VACUOUS: %s\n" % expr)
    sys.exit(2)
open(dst, "w", encoding="utf-8").write(new)
PY
}

echo "== Test 32: check-learnings — Learnings table shape (issue #65 Evidence A) =="
# This fork extracted the table to its own file (S34, BL-9); check-learnings' default_path
# follows it, and this test now mutates the same file rather than SESSION_RUNNER.md, which
# no longer carries the table at all.
RUNNER="$STARTER/FRAMEWORK_LEARNINGS.md"
F="$(mktemp)"

# Presence control: the canonical Learnings table is fully clean. Rows 18/19 were live
# 2-column rows (missing Source/When-to-Apply) from S40/S41 (2026-08-04) until BL-35
# (raised S83, found by this tool) recovered both cells via git archaeology on their
# authoring commits, 11b843a/12463dd (S84, 2026-08-11) — this asserts the current clean
# state, not the once-disclosed exception.
OUT32="$("$BIN/check-learnings" --file "$RUNNER" --no-citations 2>&1)"
# A here-string, not a pipe -- BL-43: $OUT32 is measured over the real SESSION_RUNNER.md.
if grep -q '^check-learnings: OK' <<< "$OUT32"; then
    pass "canonical Learnings table has no malformed rows (presence control)"
else
    fail "canonical Learnings table presence control: expected clean, got: $OUT32"
fi

# The canonical table and the citation sweep together, against the live corpus.
OUTALL="$("$BIN/check-learnings" 2>&1)"
if grep -q '^check-learnings: OK' <<< "$OUTALL"; then
    pass "canonical table + distributed-corpus citations: fully clean"
else
    fail "canonical table + distributed-corpus citations: expected clean, got: $OUTALL"
fi

# The 4 mutation tests below assert on the SPECIFIC finding text each mutation should
# produce, not merely "any failure" — otherwise a mutation would pass vacuously against
# any unrelated finding the corpus happens to carry, whether or not the mutation's own
# defect was actually detected.

# A malformed 3-column row. Anchored on the LEARNINGS row 13, not the bare string
# "| 13 |" — SESSION_RUNNER.md has a second numbered table whose row 13 comes first,
# and anchoring there mutates the wrong set and proves nothing (this happened).
if mutate "$RUNNER" "$F" 's.replace("| 13 | **A forward-looking", "| 14 | three | columns |\n| 13 | **A forward-looking", 1)'; then
    OUT="$("$BIN/check-learnings" --file "$F" --no-citations 2>&1)"
    grep -q "has 3 column" <<< "$OUT" \
        && pass "malformed 3-column row caught" || fail "malformed 3-column row not caught: $OUT"
else fail "3-column mutation was vacuous"; fi

# Renumbering row 13 to a duplicate 12 — the regression CLAUDE.md forbids outright.
if mutate "$RUNNER" "$F" 's.replace("| 13 | **A forward-looking", "| 12 | **A forward-looking", 1)'; then
    OUT="$("$BIN/check-learnings" --file "$F" --no-citations 2>&1)"
    grep -q "duplicate Learning number #12" <<< "$OUT" \
        && pass "duplicate row number caught" || fail "duplicate row number not caught: $OUT"
else fail "duplicate-number mutation was vacuous"; fi

# Deleting a row outright — leaves a gap in the numbering. Anchored on Learning
# #11's own text: a bare "^| 11 |" matches the OTHER numbered table first (line ~313),
# which mutates the wrong set. That mutation is not vacuous — it really does change
# the file — so the vacuity guard cannot catch it. A wrong-target mutation is the
# second failure mode, and only the RED run exposes it.
if mutate "$RUNNER" "$F" 're.sub(r"(?m)^\| 11 \| \*\*Heterogeneous.*\n", "", s, count=1)'; then
    OUT="$("$BIN/check-learnings" --file "$F" --no-citations 2>&1)"
    grep -q "missing #11" <<< "$OUT" \
        && pass "deleted row (numbering gap) caught" || fail "deleted row (numbering gap) not caught: $OUT"
else fail "row-deletion mutation was vacuous"; fi

# A row wrapped onto a second physical line.
if mutate "$RUNNER" "$F" 's.replace("mechanical, encode it as a test", "mechanical,\nencode it as a test", 1)'; then
    OUT="$("$BIN/check-learnings" --file "$F" --no-citations 2>&1)"
    grep -q "non-table line inside the Learnings table" <<< "$OUT" \
        && pass "row split across two physical lines caught" \
        || fail "row split across two physical lines not caught: $OUT"
else fail "line-wrap mutation was vacuous"; fi

# This fork's own rows, #15 on, left the distributed table at the resync's first stage (D1 (A),
# docs/planning/upstream-resync-2026-09-plan.md §3) and are checked from 15. The run without
# --first proves the flag is read; the deleted row proves the gap check reaches this file.
# Here-strings, not `echo | grep -q`: under pipefail that form can score a match as failed.
FORK_LEARNINGS="$METHODOLOGY/docs/FORK_LEARNINGS.md"
OUT="$("$BIN/check-learnings" --file "$FORK_LEARNINGS" --first 15 --no-citations 2>&1)"
grep -q '^check-learnings: OK .* #15\.\.#[0-9]*, ' <<<"$OUT" \
    && pass "fork Learnings table (#15 on) is clean" \
    || fail "fork Learnings table: expected clean from #15, got: $OUT"
# BL-44: the OK line names every number the table reserves. The expectation is DERIVED from the
# file, and a population guard fails the row if none is found, so it cannot pass vacuously.
RES_FORK="$(grep -oE '`#[0-9]+` is reserved' "$FORK_LEARNINGS" | grep -oE '#[0-9]+')"
NAMED_FORK=1
[ -n "$RES_FORK" ] || NAMED_FORK=0
for r in $RES_FORK; do
    grep -qE "reserved \(([^)]*, )?$r[,)]" <<<"$OUT" || NAMED_FORK=0
done
[ "$NAMED_FORK" = 1 ] \
    && pass "fork Learnings table: the OK line names its reserved gap(s) ($(echo $RES_FORK))" \
    || fail "fork Learnings table: the OK line does not name every reserved number (found: '$RES_FORK'): $OUT"
OUT="$("$BIN/check-learnings" --file "$FORK_LEARNINGS" --no-citations 2>&1)"
grep -q "not contiguous from 1 .* missing #1, #2," <<<"$OUT" \
    && pass "fork Learnings table without --first reports #1 missing (the flag is read)" \
    || fail "fork Learnings table without --first: expected #1 missing, got: $OUT"
if mutate "$FORK_LEARNINGS" "$F" 're.sub(r"(?m)^\| 40 \| .*\n", "", s, count=1)'; then
    OUT="$("$BIN/check-learnings" --file "$F" --first 15 --no-citations 2>&1)"
    grep -q "not contiguous from 15 .* missing #40" <<<"$OUT" \
        && pass "deleted fork row (numbering gap from #15) caught" \
        || fail "deleted fork row (numbering gap from #15) not caught: $OUT"
else fail "fork row-deletion mutation was vacuous"; fi

# BL-44: the OK line states the span the rows OBSERVE and names the reserved gap, so that
# rows + reserved = the span can be checked by eye. S108's receipt read "36 rows, contiguous
# 1..36" and in the same block cited Learning #37: the count stood in for the highest number.
# (1) the live table: #14 is reserved and the highest row is read from the file, not counted.
LAST32="$(grep -oE '^\| *[0-9]+ *\|' "$RUNNER" | grep -oE '[0-9]+' | sort -n | tail -1)"
grep -qE "^check-learnings: OK .* Learning row\(s\), #1\.\.#$LAST32, 1 reserved \(#14\);" <<<"$OUT32" \
    && pass "canonical Learnings table: OK line reads #1..#$LAST32 and names the reserved #14" \
    || fail "canonical Learnings table: expected '#1..#$LAST32, 1 reserved (#14)', got: $OUT32"
# (2) synthetic tables, so the three shapes are pinned whatever the live tables hold.
G32="$(mktemp)"
fx32() {  # fx32 <reserved-callout-lines> <row numbers...> -> writes $G32
    local callouts="$1"; shift
    { printf '# Learnings\n\n%s\n\n' "$callouts"
      printf '| # | Learning | Source | When to Apply |\n|---|---|---|---|\n'
      for n in "$@"; do printf '| %s | row %s | src | when |\n' "$n" "$n"; done
    } > "$G32"
}
fx32 '' 1 2 3
OUT="$("$BIN/check-learnings" --file "$G32" --no-citations 2>&1)"
grep -q 'Learning row(s), #1\.\.#3, none reserved;' <<<"$OUT" \
    && pass "OK line, no reserved number: '#1..#3, none reserved'" \
    || fail "OK line, no reserved number: got: $OUT"
fx32 '> **`#3` is reserved — never fill the gap.**' 1 2 4
OUT="$("$BIN/check-learnings" --file "$G32" --no-citations 2>&1)"
grep -q '3 Learning row(s), #1\.\.#4, 1 reserved (#3);' <<<"$OUT" \
    && pass "OK line, one reserved number: '3 rows, #1..#4, 1 reserved (#3)'" \
    || fail "OK line, one reserved number: got: $OUT"
# #2 and #9, not #2 and #4: a Python set of small ints iterates by hash slot, so {2, 9} prints
# 9 before 2 unless the checker sorts it, while {2, 4} comes out ordered either way.
fx32 '> **`#2` is reserved.**
> **`#9` is reserved.**' 1 3 4 5 6 7 8 10
OUT="$("$BIN/check-learnings" --file "$G32" --no-citations 2>&1)"
grep -q '8 Learning row(s), #1\.\.#10, 2 reserved (#2, #9);' <<<"$OUT" \
    && pass "OK line, two reserved numbers: '8 rows, #1..#10, 2 reserved (#2, #9)'" \
    || fail "OK line, two reserved numbers: got: $OUT"
# (3) MUTATION, each verified to APPLY (mutate exits 2 on a vacuous one). Both run on the one-gap
# fixture: the span derived from the row COUNT again (the defect BL-44 names), and the gap unnamed.
fx32 '> **`#3` is reserved — never fill the gap.**' 1 2 4
if mutate "$BIN/check-learnings" "$F" 's.replace("min(valid), max(valid), gap", "1, len(rows), gap", 1)'; then
    OUT="$(python3 "$F" --file "$G32" --no-citations 2>&1)"
    grep -q '#1\.\.#4,' <<<"$OUT" \
        && fail "MUTANT SURVIVED: a count-derived span still printed #1..#4: $OUT" \
        || pass "mutant killed: deriving the span from len(rows) misreports a table with a reserved gap"
else fail "OK-line span mutation DID NOT APPLY"; fi
if mutate "$BIN/check-learnings" "$F" 's.replace("if reserved else \"none reserved\"", "if False else \"none reserved\"", 1)'; then
    OUT="$(python3 "$F" --file "$G32" --no-citations 2>&1)"
    grep -q '1 reserved (#3)' <<<"$OUT" \
        && fail "MUTANT SURVIVED: the reserved gap was still named: $OUT" \
        || pass "mutant killed: an OK line that does not name the reserved gap is caught"
else fail "OK-line gap mutation DID NOT APPLY"; fi
# The third mutant needs the two-reserved fixture: dropping sorted() is invisible with one number.
fx32 '> **`#2` is reserved.**
> **`#9` is reserved.**' 1 3 4 5 6 7 8 10
if mutate "$BIN/check-learnings" "$F" 's.replace("for n in sorted(reserved)", "for n in reserved", 1)'; then
    OUT="$(python3 "$F" --file "$G32" --no-citations 2>&1)"
    grep -q '2 reserved (#2, #9);' <<<"$OUT" \
        && fail "MUTANT SURVIVED: an unsorted reserved list still printed in order: $OUT" \
        || pass "mutant killed: dropping sorted() prints the reserved numbers out of order"
else fail "OK-line sort mutation DID NOT APPLY"; fi
rm -f "$F" "$G32"

echo "== Test 33: check-learnings — citations into the distributed corpus resolve =="
# A distributed file citing a Learning that does not exist. Uses a scratch COPY of
# the corpus file so the real tree is never mutated; the sweep reads the live repo,
# so the assertion runs against a temporarily-modified working file and restores it.
SAFE="$STARTER/SAFEGUARDS.md"
BAK="$(mktemp)"
cp "$SAFE" "$BAK"
if mutate "$SAFE" "$SAFE" 's.replace("## Commit Discipline", "## Commit Discipline\n\nSee Learning #4242 for background.\n", 1)'; then
    "$BIN/check-learnings" >/dev/null 2>&1 \
        && fail "dangling Learning citation in a distributed file not caught" \
        || pass "dangling Learning citation in a distributed file caught"
else fail "dangling-citation mutation was vacuous"; fi
cp "$BAK" "$SAFE"; rm -f "$BAK"
# Restoration control: the tree must be back to fully clean, or the mutation above
# poisoned the repo instead of being fully undone.
OUT33="$("$BIN/check-learnings" 2>&1)"
if grep -q '^check-learnings: OK' <<< "$OUT33"; then
    pass "corpus restored after the citation mutation (fully clean)"
else
    fail "citation mutation left the corpus dirty: $OUT33"
fi

echo "== Test 34: check-handoff --all — whole-ledger invariants (issue #65 Evidence B) =="
LEDGER="$METHODOLOGY/HANDOFFS.md"
F="$(mktemp)"

# Reads the receipt-id POPULATION from a ledger; prints "<count> <A1> <A2>". A1/A2 are empty
# when the population is too small to name them, and this NEVER raises on a short ledger --
# that is the whole of BL-40's fix. Split into a function so the control at the end of this
# test can drive it over shortened copies without touching the live file.
handoff_anchors() {
    python3 - "$1" <<'PY_ANCHORS'
import re, sys
ids = re.findall(r"^session: (S\d+)$", open(sys.argv[1], encoding="utf-8").read(), re.MULTILINE)
print(len(ids), ids[1] if len(ids) > 1 else "", ids[2] if len(ids) > 2 else "")
PY_ANCHORS
}

# Routes a population size to the branch that handles it. A separate function for the same
# reason: the live ledger has held >= 3 receipts at every commit this test has existed, so an
# ordinary run exercises exactly one of these four arms and the other three would be untested
# assertions about untaken branches. The non-numeric arm is FIRST and lands on MALFORMED rather
# than on the permissive default -- an empty or garbled count falling through to `*)` would read
# as ANCHORED and reinstate the vacuum this test is being repaired for.
anchor_disposition() {
    case "$1" in
        ''|*[!0-9]*) echo "MALFORMED" ;;
        0)           echo "EMPTY" ;;
        1|2)         echo "SHORT" ;;
        *)           echo "ANCHORED" ;;
    esac
}

if [ -f "$LEDGER" ]; then
    # Presence control. --allow-pending because a session in flight legitimately has
    # a Phase 1B stub as its newest receipt; older ones must still be closed.
    "$BIN/check-handoff" --file "$LEDGER" --all --allow-pending >/dev/null 2>&1 \
        && pass "live receipt ledger passes --all (presence control)" \
        || fail "live receipt ledger should pass --all"

    # The mutation anchors below are two REAL, OLDER (not-newest) session ids read from
    # the live ledger at run time, never hardcoded ("S7"/"S8" upstream's own ledger still
    # carries live, but this fork's own sequence has moved on and periodically archives —
    # a literal id here would itself go vacuous the next time the ledger rotates). A1 is
    # the older of the two, so its own receipt (not the newest, in-flight one) is what
    # each mutation below targets.
    #
    # They are a POPULATION with a stated floor, not two indexed reads (BL-40). The reasoning
    # above is right about WHICH receipts rotate and was silent about HOW MANY survive: `ids[2]`
    # on a ledger holding fewer than three raised IndexError, both anchors came back empty, and
    # the six assertions below degraded into five `mutation was vacuous` failures plus one row
    # that never printed at all -- a red naming the mutation rather than its cause, pointing the
    # reader at check-handoff rather than at the trim that had just shortened the ledger.
    # `starter-kit/methodology_trim.py`'s cut is budget-driven and knows nothing of this fixture,
    # so a short ledger is a NORMAL state to report, not a defect to fail on. Note what this does
    # NOT do: it cannot stop a default trim from cutting to two -- only stop that from being silent.
    read -r N_IDS A1 A2 <<EOF_IDS
$(handoff_anchors "$LEDGER")
EOF_IDS

    # The six assertions below are ANCHOR-DEPENDENT: each mutation is keyed to A1/A2, so each is
    # only BUILDABLE when the population supports two older anchors. The two that are not -- the
    # presence control above and the unclosed-fence mutation below -- run at every population size.
    case "$(anchor_disposition "${N_IDS:-}")" in
    MALFORMED)
        # Not a short ledger: the extraction itself returned something that is not a count.
        fail "receipt-id population is unreadable (handoff_anchors returned \"${N_IDS:-}\") in $LEDGER"
        ;;
    EMPTY)
        # Also not a short ledger. A HANDOFFS.md carrying zero `session:` lines is corruption,
        # not rotation -- there is no cut of a valid ledger that produces it -- so it fails.
        fail "receipt-id population is EMPTY in $LEDGER -- no anchors derivable"
        ;;
    SHORT)
        # A legitimately short ledger. Report each assertion that could not be BUILT, by the
        # same name it carries when it runs, so the row-for-row comparison every close-out
        # receipt in HANDOFFS.md performs against its predecessor's baseline reads as six
        # stated skips rather than six vanished rows. The reason travels ON each row: a
        # summary line is read on its own.
        SKIP_WHY="live ledger holds $N_IDS receipt(s), these anchors need 3 -- see BL-40"
        skip "default mode reports a destroyed older receipt (BL-89 closed the gap) -- $SKIP_WHY"
        skip "orphaned receipt body caught by --all -- $SKIP_WHY"
        skip "duplicate session+date caught -- $SKIP_WHY"
        skip "repeated session id on different dates is accepted (two merged sequences) -- $SKIP_WHY"
        skip "session/date must lead every block -- $SKIP_WHY"
        skip "older pending receipt caught; --allow-pending exempts only the newest -- $SKIP_WHY"
        ;;
    ANCHORED)
        # Evidence B: strip an older receipt's opening fence + its session/date lines.
        # The default mode used to report OK on this file -- that WAS the blind spot, pinned here as
        # "documents the gap" until BL-89 closed it (the structure group, Test 56): the orphaned
        # body is now reported by the everyday run as well as by --all.
        if mutate "$LEDGER" "$F" "re.sub(r'\`\`\`handoff\nsession: $A1\ndate: [0-9-]+\n', '', s, count=1)"; then
            "$BIN/check-handoff" --file "$F" --allow-pending >/dev/null 2>&1 \
                && fail "default mode still green on a destroyed older receipt (the gap BL-89 closed)" \
                || pass "default mode reports a destroyed older receipt (BL-89 closed the gap)"
            "$BIN/check-handoff" --file "$F" --all --allow-pending >/dev/null 2>&1 \
                && fail "orphaned receipt body not caught by --all" || pass "orphaned receipt body caught by --all"
        else fail "orphaned-receipt mutation was vacuous"; fi

        # Duplicate receipt identity — session AND date, the pair. The header is copied
        # from A2's own block rather than hardcoded, so the mutation cannot degrade into a
        # session-only collision if a date later changes and stop testing what it claims.
        if mutate "$LEDGER" "$F" "re.sub(r'session: $A1\ndate: [0-9-]+', re.search(r'session: $A2\ndate: [0-9-]+', s).group(0), s, count=1)"; then
            "$BIN/check-handoff" --file "$F" --all --allow-pending >/dev/null 2>&1 \
                && fail "duplicate session+date not caught" || pass "duplicate session+date caught"
        else fail "duplicate-identity mutation was vacuous"; fi

        # The paired NEGATIVE: a repeated session id on DIFFERENT dates is legitimate, not
        # corruption. `S<N>` is a per-sequence counter and one ledger may merge two
        # sequences (a fork and its upstream), so keying uniqueness on the id alone
        # false-positives on a valid file. Without this assertion the checker is free to
        # silently tighten back to session-only and no test would notice.
        if mutate "$LEDGER" "$F" "re.sub(r'session: $A1\ndate: [0-9-]+', 'session: $A2\ndate: 2026-01-01', s, count=1)"; then
            "$BIN/check-handoff" --file "$F" --all --allow-pending >/dev/null 2>&1 \
                && pass "repeated session id on different dates is accepted (two merged sequences)" \
                || fail "repeated session id on different dates was wrongly flagged"
        else fail "merged-sequence mutation was vacuous"; fi

        # session:/date: must lead every block. The anchor's status may be `complete` or `reconciled`
        # (a closed state a later session's Phase 0 writes); the mutation keeps whichever it finds.
        if mutate "$LEDGER" "$F" "re.sub(r'session: $A1\ndate: ([0-9-]+)\n(status: (?:complete|reconciled))', r'\2\nsession: $A1\ndate: \1', s, count=1)"; then
            "$BIN/check-handoff" --file "$F" --all --allow-pending >/dev/null 2>&1 \
                && fail "session/date not leading a block was not caught" || pass "session/date must lead every block"
        else fail "key-order mutation was vacuous"; fi

        # An OLDER receipt left pending — --allow-pending exempts only the newest.
        if mutate "$LEDGER" "$F" "re.sub(r'(session: $A1\ndate: [0-9-]+\n)status: (?:complete|reconciled)', r'\1status: pending', s, count=1)"; then
            "$BIN/check-handoff" --file "$F" --all --allow-pending >/dev/null 2>&1 \
                && fail "older pending receipt not caught (--allow-pending over-applied)" \
                || pass "older pending receipt caught; --allow-pending exempts only the newest"
        else fail "older-pending mutation was vacuous"; fi
        ;;
    esac

    # An unclosed fence.
    if mutate "$LEDGER" "$F" 's[:s.rindex("```")] + s[s.rindex("```")+3:]'; then
        "$BIN/check-handoff" --file "$F" --all --allow-pending >/dev/null 2>&1 \
            && fail "unclosed fence not caught" || pass "unclosed fence caught"
    else fail "unclosed-fence mutation was vacuous"; fi

    # (control) THE FLOOR GUARD ITSELF, PROVEN TO FIRE. A guard no input can trip is a comment
    # shaped like a guard, and this one branches on a count that no ordinary run varies: the live
    # ledger has held >= 3 receipts at every commit this test has existed, so a run exercises the
    # ANCHORED arm and leaves the other three as untested assertions about untaken branches --
    # which is how the original indexed read stayed broken for its whole life. Fixtures are
    # SYNTHETIC on purpose: deriving them by truncating the live ledger would make the proof of
    # the short-population guard depend on the live population, the exact coupling being removed.
    # They are faithful because handoff_anchors reads nothing but `^session: S<N>$` lines.
    CTL="$(mktemp -d)"
    printf 'a ledger with no receipts at all\n'          > "$CTL/L0.md"
    printf 'session: S1\n'                               > "$CTL/L1.md"
    printf 'session: S1\nsession: S2\n'                  > "$CTL/L2.md"
    printf 'session: S1\nsession: S2\nsession: S3\n'     > "$CTL/L3.md"

    ctl_disp() { read -r n _a _b <<EOF_CTL
$(handoff_anchors "$1")
EOF_CTL
        anchor_disposition "$n"; }

    [ "$(ctl_disp "$CTL/L0.md")" = "EMPTY" ] \
        && pass "population guard: 0 receipts routes to EMPTY (corruption, not rotation)" \
        || fail "population guard: 0 receipts routed to $(ctl_disp "$CTL/L0.md"), expected EMPTY"
    [ "$(ctl_disp "$CTL/L1.md")" = "SHORT" ] \
        && pass "population guard: 1 receipt routes to SHORT" \
        || fail "population guard: 1 receipt routed to $(ctl_disp "$CTL/L1.md"), expected SHORT"
    [ "$(ctl_disp "$CTL/L2.md")" = "SHORT" ] \
        && pass "population guard: 2 receipts routes to SHORT (the cut that broke this test)" \
        || fail "population guard: 2 receipts routed to $(ctl_disp "$CTL/L2.md"), expected SHORT"
    # The PAIRED POSITIVE. Without it the guard could route everything to SHORT and every
    # assertion above would still pass while the six real checks never ran again.
    [ "$(ctl_disp "$CTL/L3.md")" = "ANCHORED" ] \
        && pass "population guard: 3 receipts routes to ANCHORED (the guard is not always-on)" \
        || fail "population guard: 3 receipts routed to $(ctl_disp "$CTL/L3.md"), expected ANCHORED"
    # A count that is not a number must NOT fall through to the permissive arm. This is the
    # regression that would silently reinstate the vacuum: empty anchors reaching the mutations.
    [ "$(anchor_disposition "")" = "MALFORMED" ] && [ "$(anchor_disposition "x")" = "MALFORMED" ] \
        && pass "population guard: a non-numeric count is MALFORMED, never the permissive default" \
        || fail "population guard: non-numeric count did not route to MALFORMED"
    # Anchors must be EMPTY below the floor and BOTH NON-EMPTY at it -- the property the
    # mutations actually consume. Routing alone would not catch an off-by-one in the slicing.
    read -r _n S2A S2B <<EOF_S2
$(handoff_anchors "$CTL/L2.md")
EOF_S2
    read -r _n S3A S3B <<EOF_S3
$(handoff_anchors "$CTL/L3.md")
EOF_S3
    [ -z "${S2B:-}" ] && pass "below the floor the second anchor is empty, not a stale value" \
        || fail "second anchor was non-empty at 2 receipts: ${S2B:-}"
    [ -n "${S3A:-}" ] && [ -n "${S3B:-}" ] \
        && pass "at the floor both anchors are non-empty (S3A=$S3A S3B=$S3B)" \
        || fail "an anchor was empty at 3 receipts: A1=${S3A:-} A2=${S3B:-}"

    # (control) THE PROPERTY BL-40 ACTUALLY ASKS FOR, which no counter or exit code can express:
    # the SHORT arm must emit skip(), never pass(). Routing an unbuildable assertion to pass()
    # turns six real checks into six green no-ops and moves nothing a reader would notice -- the
    # suite would report more passes than before. Asserted against the SOURCE because the arm is
    # inline rather than a function; the count assertion doubles as the population guard, so a
    # renamed arm reads as 0 skips and fails rather than passing vacuously.
    SHORT_ARM="$(awk '/^    SHORT\)$/,/^        ;;$/' "$BIN/tests.sh")"
    SHORT_SKIPS="$(printf '%s\n' "$SHORT_ARM" | grep -c '^        skip "')"
    [ "$SHORT_SKIPS" = "6" ] \
        && pass "SHORT arm states all six unbuildable assertions as skips" \
        || fail "SHORT arm emits $SHORT_SKIPS skip row(s), expected 6 (renamed arm reads as 0)"
    grep -q '^        pass "' <<< "$SHORT_ARM" \
        && fail "SHORT arm routes an unbuildable assertion to pass() -- a green no-op" \
        || pass "SHORT arm routes no unbuildable assertion to pass()"
    # ...and the count must reach the reader. A summary that names only passes and failures hides
    # every skip, which is the same silence in a different place.
    grep -q '^echo "== Summary: \$PASS passed, \$FAIL failed, \$SKIP skipped =="$' "$BIN/tests.sh" \
        && pass "summary line reports the skip count" \
        || fail "summary line does not report skips -- skipped assertions would be invisible"

    # WIRED TO THE REAL ARTIFACT, and measured by a DIFFERENT tool than the one asserted on:
    # grep counts the live ledger's receipt ids, handoff_anchors counts them in python. A guard
    # proven only against fixtures it authored is a guard proven against itself.
    LIVE_N="$(grep -cE '^session: S[0-9]+$' "$LEDGER")"
    read -r ANCH_N _a _b <<EOF_LIVE
$(handoff_anchors "$LEDGER")
EOF_LIVE
    [ -n "$LIVE_N" ] && [ "$LIVE_N" != "0" ] \
        && pass "live ledger receipt-id population is non-empty ($LIVE_N)" \
        || fail "live ledger receipt-id population is empty or unreadable"
    [ "$LIVE_N" = "$ANCH_N" ] \
        && pass "handoff_anchors agrees with an independent grep on the live ledger ($ANCH_N)" \
        || fail "population disagreement on the live ledger: grep=$LIVE_N handoff_anchors=$ANCH_N"
    rm -rf "$CTL"
else
    pass "no root HANDOFFS.md in this repo — --all ledger tests not applicable"
fi
rm -f "$F"

echo "== Test 35: context_budget.py — install-hook, sync distribution, selftest gates =="
CB="$STARTER/context_budget.py"
[ -x "$CB" ] && pass "context_budget.py is executable" || fail "context_budget.py not executable"

# The tool's own gate tests: every ceiling observed FAILING as well as passing.
P="$(mktemp_project)"
cp "$STARTER/context-budget.json" "$P/.context-budget.json"
cp "$CB" "$P/context_budget.py"
(cd "$P" && python3 context_budget.py --selftest >/dev/null 2>&1) \
    && pass "context_budget --selftest: all gates observed failing and passing" \
    || fail "context_budget --selftest reported a failing gate"

# Seed config must be valid JSON and must not carry a --force escape hatch.
python3 -c "import json,sys; json.load(open('$STARTER/context-budget.json'))" 2>/dev/null \
    && pass "seed .context-budget.json parses as JSON" || fail "seed config is not valid JSON"
grep -q '"--force" in args' "$CB" && fail "context_budget.py accepts --force" \
    || pass "context_budget.py has no --force escape hatch (usage text may name it)"

# An over-budget resident file must exit 2, and shrinking it must clear.
printf 'x%.0s' $(seq 1 40000) > "$P/CLAUDE.md"
(cd "$P" && python3 context_budget.py >/dev/null 2>&1); [ "$?" = "2" ] \
    && pass "over-ceiling resident file exits 2" || fail "over-ceiling file did not exit 2"
printf '<!-- budget:protected -->\n%s\n<!-- /budget:protected -->\n' \
    "$(printf 'y%.0s' $(seq 1 900))" > "$P/CLAUDE.md"
(cd "$P" && python3 context_budget.py >/dev/null 2>&1); [ "$?" != "2" ] \
    && pass "shrinking below the ceiling clears the breach" || fail "shrunk file still exits 2"

# Removing the protected purpose block must be refused even when the file is small.
printf 'tiny\n' > "$P/CLAUDE.md"
(cd "$P" && python3 context_budget.py >/dev/null 2>&1); [ "$?" = "2" ] \
    && pass "removing the budget:protected block is refused" \
    || fail "protected-block removal was not caught"
rm -rf "$P"

# Day zero (upstream issue #95): the files `bin/sync` ships to a NEW project, with the template copied to
# CLAUDE.md as BOOTSTRAP.md tells the adopter, must not start the project over budget. It cannot reach
# exit 0 (no LEARNINGS.md, no canonical checkout beside it, so those rows read unmeasured), so the
# assertion is read from the tool's own --status --json: no row over, and the one finding is the
# placeholder warning. Legacy layout: a new-layout project's root paths name files that are not there.
FRESH_PROBE='import json,sys
j = json.load(open(sys.argv[1]))
print("over=%d kinds=%s" % (sum(r["status"] == "over" for r in j["files"]),
      ",".join(sorted(f["kind"] for r in j["files"] for f in r["findings"])) or "none"))'
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit --source=local --layout legacy >/dev/null 2>&1
cp "$STARTER/CLAUDE_TEMPLATE.md" "$P/CLAUDE.md"
(cd "$P" && python3 context_budget.py --status --json > "$P/.fresh.json" 2>/dev/null); FRESH_RC=$?
FRESH_GOT="$(python3 -c "$FRESH_PROBE" "$P/.fresh.json" 2>&1)"
[ "$FRESH_RC" != "2" ] && [ "$FRESH_GOT" = "over=0 kinds=placeholder" ] \
    && pass "a fresh sync (template as CLAUDE.md) starts with no row over budget; the placeholder warns" \
    || fail "a fresh sync starts over budget (exit $FRESH_RC; $FRESH_GOT)"
# Paired control: the same probe reports a breach when the seed's own line cap is broken.
printf '%0400d\n' 0 >> "$P/SESSION_NOTES.md"
(cd "$P" && python3 context_budget.py --status --json > "$P/.fresh.json" 2>/dev/null)
FRESH_GOT="$(python3 -c "$FRESH_PROBE" "$P/.fresh.json" 2>&1)"
[ "$FRESH_GOT" = "over=1 kinds=line_bytes,placeholder" ] \
    && pass "the day-zero probe sees a breach (a 400-byte line in the seed SESSION_NOTES.md)" \
    || fail "the day-zero probe missed a planted breach ($FRESH_GOT)"
rm -rf "$P"

# install-hook must write where git will actually LOOK. `core.hooksPath` redirects git
# away from <git-dir>/hooks, and BOOTSTRAP.md Step 10 tells adopters to set it — so a
# hook written to .git/hooks on such a repo is never run while "installed" is printed.
# Paired presence control below: the default path must keep working.
P="$(mktemp_project)"
cp "$STARTER/context-budget.json" "$P/.context-budget.json"
cp "$CB" "$P/context_budget.py"
mkdir -p "$P/.githooks"
git -C "$P" config core.hooksPath .githooks
(cd "$P" && python3 context_budget.py install-hook >/dev/null 2>&1)
[ -f "$P/.githooks/pre-commit" ] \
    && pass "install-hook honors core.hooksPath" \
    || fail "install-hook ignored core.hooksPath (hook git never runs)"
[ ! -f "$P/.git/hooks/pre-commit" ] \
    && pass "install-hook writes no dead hook under .git/hooks when redirected" \
    || fail "install-hook wrote to .git/hooks despite core.hooksPath"
# A foreign hook already in the redirected dir must be reported, never clobbered.
printf '#!/bin/sh\n# ledger co-staging gate\nexit 0\n' > "$P/.githooks/pre-commit"
(cd "$P" && python3 context_budget.py install-hook >/dev/null 2>&1)
grep -q 'ledger co-staging' "$P/.githooks/pre-commit" \
    && pass "install-hook never clobbers a foreign hook in the redirected dir" \
    || fail "install-hook overwrote an existing foreign hook"
rm -rf "$P"

# Presence control: with no core.hooksPath, the default target is unchanged.
P="$(mktemp_project)"
cp "$STARTER/context-budget.json" "$P/.context-budget.json"
cp "$CB" "$P/context_budget.py"
(cd "$P" && python3 context_budget.py install-hook >/dev/null 2>&1)
[ -f "$P/.git/hooks/pre-commit" ] \
    && pass "install-hook falls back to .git/hooks when core.hooksPath is unset" \
    || fail "install-hook did not write the default .git/hooks/pre-commit"
rm -rf "$P"

# --status measures and writes nothing; an argument the tool does not know is refused
# before the tree is read. Both used to run the default measurement, history append
# included. --ignored, because a project may leave the history file untracked or ignore
# it. The default run last is the presence control: this project DOES get written to, so
# an empty status after the others is a non-write rather than a run that stopped early.
# --check is --status under a second name: the same exit code, and no write.
P="$(mktemp_project)"
cp "$STARTER/context-budget.json" "$P/.context-budget.json"
cp "$CB" "$P/context_budget.py"
(cd "$P" && git add -A && git -c user.email=t@t -c user.name=t commit -q -m baseline)
(cd "$P" && python3 context_budget.py --status >/dev/null 2>&1); RC_STATUS=$?
AFTER_STATUS="$(git -C "$P" status --porcelain --ignored)"
(cd "$P" && python3 context_budget.py --check >/dev/null 2>&1); RC_CHECK=$?
AFTER_CHECK="$(git -C "$P" status --porcelain --ignored)"
(cd "$P" && python3 context_budget.py --zzz >/dev/null 2>&1); RC=$?
AFTER_UNKNOWN="$(git -C "$P" status --porcelain --ignored)"
(cd "$P" && python3 context_budget.py >/dev/null 2>&1)
[ -f "$P/.context-budget-history.jsonl" ] && WROTE=1 || WROTE=0
[ -z "$AFTER_STATUS" ] && [ "$WROTE" = "1" ] \
    && pass "context_budget --status writes nothing to the project" \
    || fail "context_budget --status wrote [$AFTER_STATUS] (default run wrote: $WROTE)"
[ -z "$AFTER_CHECK" ] && [ "$RC_CHECK" = "$RC_STATUS" ] && [ "$RC_CHECK" != "3" ] \
    && [ "$WROTE" = "1" ] \
    && pass "context_budget --check is --status: the same exit code, writing nothing" \
    || fail "context_budget --check exited $RC_CHECK (--status $RC_STATUS); left [$AFTER_CHECK]"
[ "$RC" = "3" ] && [ "$AFTER_UNKNOWN" = "$AFTER_STATUS" ] && [ "$WROTE" = "1" ] \
    && pass "context_budget refuses an unknown argument with exit 3, writing nothing" \
    || fail "context_budget --zzz exited $RC; left [$AFTER_UNKNOWN] after [$AFTER_STATUS]"
rm -rf "$P"

# sync must distribute the tool (TRACKED) and seed the config (SEED).
P="$(mktemp_project)"
"$BIN/sync" "$P" --mode=commit --source=local >/dev/null 2>&1
[ -f "$P/context_budget.py" ] && pass "sync distributes context_budget.py" \
    || fail "sync did not distribute context_budget.py"
[ -f "$P/.context-budget.json" ] && pass "sync seeds .context-budget.json" \
    || fail "sync did not seed .context-budget.json"
echo "changed" >> "$P/.context-budget.json"
BEFORE="$(md5 -q "$P/.context-budget.json" 2>/dev/null || md5sum "$P/.context-budget.json" | cut -d" " -f1)"
"$BIN/sync" "$P" --mode=commit --source=local >/dev/null 2>&1
AFTER="$(md5 -q "$P/.context-budget.json" 2>/dev/null || md5sum "$P/.context-budget.json" | cut -d" " -f1)"
[ "$BEFORE" = "$AFTER" ] && pass "re-sync does not clobber an adopter-owned config" \
    || fail "re-sync overwrote the adopter's .context-budget.json"
rm -rf "$P"

echo "== Test 36: the plan-time surface requirement stays coupled to slice gate (d) (issue #75, RED-first) =="
# Issue #75's gap: the Planning Session Checklist required "explicit completion criteria and
# verification commands" per phase and did NOT require that the criterion be demonstrable on a
# surface the executor would actually have. A 3-phase plan passed the checklist; Phase 1 closed
# reporting "verified live against prod," true of the simulator, while the code wrote nothing on
# real hardware -- with 413 unit tests green and right to be.
#
# WHY THIS TEST IS A COUPLING GUARD AND NOT A PRESENCE GREP. The framework already owned the
# doctrine before #75: §Vertical Slice Sessions gate (d) ("Faithful verification, per surface")
# says faithfulness is established and never assumed. At the time #75 was answered, `grep` for
# that phrase across the whole corpus returned exactly ONE line -- its own definition, with gate
# (d) named once more inside its OWN section (:176) and cited exactly once outside it in the
# whole fork. No GENERAL PROCEDURE routed to it -- not this checklist, not Phase 3E, not the
# flight manual -- so it reached only sessions that opted into a slice, and only after a layer
# was already built. (The first draft of this comment said "nothing cited it," from grepping the
# one spelling `gate (d)`, which misses `gate d`. A citation count is a grep count is a sample.) The fix projects it to plan time BY QUOTING IT, which creates a citation that
# can dangle: rename or move gate (d) and the Per-Phase prose silently starts quoting a rule
# that no longer exists under that name. That is BL-10's failure class exactly, and a test that
# only greps for the new checklist line survives it. So the third assertion below mutates the
# GATE, not the citation -- the direction a presence-only guard cannot see.
#
# BOTH POPULATIONS ARE GUARDED BEFORE ANY ABSENCE IS BELIEVED (S91). An absence finding computed
# over an empty population is vacuously "clean": if a future edit renames either heading, the
# section extractions below yield nothing and every MISSING- check would pass while asserting
# nothing at all. EMPTY-CRITERIA / EMPTY-CHECKLIST make that failure loud instead of green.
surface_check() {
    python3 - "$1" <<'PY'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()

def section(start, end):
    # re.M as well as re.S: every `end` pattern below is line-anchored, and with re.S alone
    # `^` matches only at string start, so every section silently extracted to "". The
    # population guard caught exactly that while this test was being written.
    m = re.search(re.escape(start) + r"(.*?)(?=" + end + ")", src, re.S | re.M)
    return m.group(1) if m else ""

crit  = section("#### Per-Phase Completion Criteria", r"^#### Planning Session Checklist")
check = section("#### Planning Session Checklist", r"^### ")
slice_= section("### Vertical Slice Sessions", r"^---$")
items = [l for l in check.splitlines() if l.startswith("- [ ]")]

# Population guards first -- an absence over an empty set is not a finding.
if not crit.strip():   print("EMPTY-CRITERIA")
if not items:          print("EMPTY-CHECKLIST")
if not slice_.strip(): print("EMPTY-SLICE")
print("POP crit=%d items=%d slice=%d" % (len(crit), len(items), len(slice_)))

if crit.strip() and "- **The surface**" not in crit:
    print("MISSING-CRITERIA-SURFACE")
if items and not any("SURFACE" in i for i in items):
    print("MISSING-CHECKLIST-SURFACE")

# The citation half. The Per-Phase prose quotes gate (d) by name and by phrase; both must
# still resolve inside §Vertical Slice Sessions.
QUOTE = "Faithful verification, per surface"
if crit.strip():
    if "gate (d)" not in crit or QUOTE not in crit:
        print("MISSING-GATE-D-ANCHOR")
    elif slice_.strip() and QUOTE not in slice_:
        print("DANGLING-GATE-D")
PY
}

RUNNER36="$STARTER/SESSION_RUNNER.md"
F36="$(mktemp)"

# Presence control: the canonical file is clean, and BOTH populations are non-empty. Without the
# POP line this control could pass on a file whose headings had been renamed away.
OUT36="$(surface_check "$RUNNER36")"
POP36="$(echo "$OUT36" | grep '^POP ')"
if [ -z "$(echo "$OUT36" | grep -v '^POP ')" ] && grep -qv 'items=0' <<< "$POP36"; then
    pass "canonical SESSION_RUNNER: surface requirement present, gate (d) anchor resolves ($POP36)"
else
    fail "canonical SESSION_RUNNER surface control: expected clean, got: $OUT36"
fi

# (1) The checklist item deleted -- the literal ask of issue #75.
if mutate "$RUNNER36" "$F36" 're.sub(r"(?m)^- \[ \] Each phase names the SURFACE.*\n", "", s, count=1)'; then
    surface_check "$F36" | grep -q "MISSING-CHECKLIST-SURFACE" \
        && pass "deleted checklist SURFACE item caught" \
        || fail "deleted checklist SURFACE item NOT caught: $(surface_check "$F36")"
else fail "checklist-item deletion mutation was vacuous"; fi

# (2) The stated requirement deleted, checklist left intact -- the orphan-checklist-line shape.
# Every other checklist item mirrors a requirement stated above it; this asserts the new one does too.
if mutate "$RUNNER36" "$F36" 're.sub(r"(?m)^- \*\*The surface\*\*.*\n", "", s, count=1)'; then
    surface_check "$F36" | grep -q "MISSING-CRITERIA-SURFACE" \
        && pass "deleted Per-Phase surface requirement caught (checklist line left orphaned)" \
        || fail "deleted Per-Phase surface requirement NOT caught: $(surface_check "$F36")"
else fail "criteria-bullet deletion mutation was vacuous"; fi

# (3) THE COUPLING ASSERTION. Gate (d) is renamed in §Vertical Slice Sessions while the Per-Phase
# citation is left untouched -- both halves still "present," the reference now dangling. A
# presence-only grep for the new lines passes this mutant; that is why it is here.
if mutate "$RUNNER36" "$F36" 's.replace("**(d) Faithful verification, per surface.**", "**(d) Verification fidelity.**", 1)'; then
    surface_check "$F36" | grep -q "DANGLING-GATE-D" \
        && pass "renamed gate (d) caught by the Per-Phase citation (coupling, not presence)" \
        || fail "renamed gate (d) NOT caught: $(surface_check "$F36")"
else fail "gate-(d) rename mutation was vacuous"; fi

# (4) The anchor stripped from the Per-Phase prose -- the fix degrading back into a free-standing
# rule that competes with gate (d) instead of projecting it.
if mutate "$RUNNER36" "$F36" 's.replace("gate (d)", "the slice gates", 1)'; then
    surface_check "$F36" | grep -q "MISSING-GATE-D-ANCHOR" \
        && pass "stripped gate (d) anchor caught" \
        || fail "stripped gate (d) anchor NOT caught: $(surface_check "$F36")"
else fail "anchor-strip mutation was vacuous"; fi

# (5) FIXTURE-PROVING CONTROL (S91's lesson): prove the population guard itself fires, so a future
# heading rename cannot turn every assertion above into a vacuous green.
if mutate "$RUNNER36" "$F36" 's.replace("#### Planning Session Checklist", "#### Planning Session Checkboxes", 1)'; then
    surface_check "$F36" | grep -q "EMPTY-CHECKLIST" \
        && pass "renamed checklist heading trips the population guard (not a silent green)" \
        || fail "renamed checklist heading did NOT trip the population guard: $(surface_check "$F36")"
else fail "heading-rename mutation was vacuous"; fi

rm -f "$F36"

echo "== Test 37: check-learnings — the per-row byte budget, over EVERY row =="
# WHY A ROW BUDGET AND NOT A FILE BUDGET. Measured over 80 session transcripts of this repo:
# starter-kit/FRAMEWORK_LEARNINGS.md was read WHOLE once and read in PART 243 times. A partial
# read returns whole rows, because a row is one physical line -- so row size, not file size, is
# what a session actually spends on this table. The derivation lives in .context-budget.json.
#
# THE SCOPE CHANGED AT S119 AND THAT IS A DECISION, NOT A BUG FIX. The budget once covered only
# rows differing from git HEAD. That was right while it held: the table is append-only, so a
# finding against a frozen row named no legal remedy, and a gate that cannot be obeyed is worse
# than no gate. The operator then ruled that COMPACTING an existing row is permitted -- the
# append-only rule's stated harm is RENUMBERING, which breaks `Learning #N` citations, and row
# content is not row number. With a remedy available for every row, the exemption had nothing
# left to justify it, and what it actually did was print `0 unfrozen row(s), 0 over 1,500 B`
# against 20 real violators.
#
# WHY THE FIXTURE IS STILL A THROWAWAY GIT REPO even though the budget no longer reads git:
# assertion (3) below needs a row that is genuinely FROZEN (committed) to prove frozen rows are
# in scope, and (4) needs a committed baseline to grow a row away from.
FIXREPO="$(mktemp_project)"
mkdir -p "$FIXREPO/starter-kit"
FIXFILE="$FIXREPO/starter-kit/FRAMEWORK_LEARNINGS.md"
cp "$STARTER/FRAMEWORK_LEARNINGS.md" "$FIXFILE"
(cd "$FIXREPO" && git add -A && git -c user.email=t@t -c user.name=t commit -q -m "frozen baseline")

cl37() { (cd "$FIXREPO" && "$BIN/check-learnings" --file "$FIXFILE" --no-citations 2>&1); }
# Same, for a MUTATED copy of the checker itself (the mutation block at the end).
cl37m() { (cd "$FIXREPO" && python3 "$1" --file "$FIXFILE" --no-citations 2>&1); }

# Append one row whose CHECKER-VISIBLE size is exactly $1 bytes, and ECHO the number it used.
# Two things here are load-bearing:
#   - The checker measures the row line WITHOUT its trailing newline (parse_table keeps
#     splitlines() output), so the newline is added back when sizing. An off-by-one moves every
#     edge assertion below off the boundary it exists to sit on -- which it did on first write.
#   - The row NUMBER is derived from the fixture as max+1, never hardcoded. The fixture is a copy
#     of the live table, so a hardcoded number collides with a real row the moment a session
#     appends one at that number -- which it did, one Phase 3C row later, in this same session.
#     A number the table's prose reserves is skipped, as check-learnings' RESERVED_RE reads it:
#     at the resync's stage M1 the table ended at #13 beside a reserved `#14`, max+1 landed on
#     it, and the edge rows below failed on "missing #15" rather than on the budget.
add_row37() {
    python3 - "$FIXFILE" "$1" <<'PY37'
import sys, re
path, nbytes = sys.argv[1], int(sys.argv[2])
text = open(path, encoding="utf-8").read()
nums = [int(m.group(1)) for m in re.finditer(r"(?m)^\| *([0-9]+) *\|", text)]
if not nums:
    sys.exit("EMPTY ROW POPULATION -- fixture is not a Learnings table")
reserved = {int(n) for n in re.findall(r"`#(\d+)`\s+is reserved", text)}
num = max(nums) + 1
while num in reserved:
    num += 1
s = text.rstrip("\n") + "\n"
head, tail = "| %d | " % num, " | src | when |\n"
pad = nbytes - len((head + tail).encode()) + 1  # +1: tail's "\n" is not part of the row line
if pad < 1:
    sys.exit("row overhead exceeds the requested size")
open(path, "w", encoding="utf-8").write(s + head + "X" * pad + tail)
print(num)
PY37
}
restore37() { (cd "$FIXREPO" && git checkout -q -- starter-kit/FRAMEWORK_LEARNINGS.md); }

# (0) FIXTURE-PROVING CONTROL, AND IT ASSERTS A NON-EMPTY POPULATION ON PURPOSE. A clean result
# is worthless if the budget ran over nothing -- "0 rows, 0 over" is green and proves nothing,
# which is the vacuous-`all()` shape this repo has been bitten by. So require the disposition to
# name a POSITIVE row count alongside the zero. This also replaces the old control's job: it
# used to assert `0 unfrozen row(s)` to prove HEAD was readable, and there is no HEAD lookup to
# prove any more.
OUT37="$(cl37)"
grep -q '^check-learnings: OK' <<< "$OUT37" \
    && pass "fixture control: committed baseline is clean" \
    || fail "fixture control: expected clean, got: $OUT37"
grep -qE 'row budget: [1-9][0-9]* row\(s\), 0 over 1,500 B' <<< "$OUT37" \
    && pass "fixture control: the budget ran over a NON-EMPTY row population" \
    || fail "fixture control: budget population empty or unstated: $OUT37"

# (1) A new row over budget FAILS, and the message names the row and the overage.
N37="$(add_row37 1700)"
[ -n "$N37" ] && pass "fixture control: the appended row got a derived number (#$N37)" \
    || fail "fixture control: add_row37 produced no row number"
OUT37="$(cl37)"
grep -q "row #$N37 is 1,700 B, over the 1,500 B per-row budget by 200" <<< "$OUT37" \
    && pass "new over-budget row caught, with its own number and overage" \
    || fail "new over-budget row not caught: $OUT37"
restore37

# (2) EDGE, not just the predicate: a row EXACTLY at the budget must pass, one byte over must
# fail. A `>` mutated to `>=` survives any test that only ever uses a row far from the cap.
N37="$(add_row37 1500)"
grep -q '^check-learnings: OK' <<< "$(cl37)" \
    && pass "edge: a row of exactly 1,500 B is within budget" \
    || fail "edge: exactly-1,500 B row wrongly rejected: $(cl37)"
restore37
N37="$(add_row37 1501)"
grep -q "row #$N37 is 1,501 B" <<< "$(cl37)" \
    && pass "edge: a row of 1,501 B is over budget" \
    || fail "edge: 1,501 B row not caught: $(cl37)"
restore37

# (3) THE SCOPE INVERSION -- A FROZEN ROW IS IN SCOPE -- AND THE SUBJECT IS BUILT, NOT BORROWED.
# Before S119 this assertion ran the other way ("the 20 committed rows already over 1,500 B are
# exempt as frozen") and it could lean on the LIVE table's own content for its subject. The very
# session that inverted the scope also compacted all 20 of those rows away, which would have
# left the old assertion passing over an empty subject -- green, and proving nothing. So the
# over-budget row is CONSTRUCTED and COMMITTED here. An assertion whose subject is incidental
# content of a file somebody else maintains is disarmed the moment they tidy it.
N37="$(add_row37 1900)"
(cd "$FIXREPO" && git add -A && git -c user.email=t@t -c user.name=t commit -q -m "freeze an over-budget row")
# Control FIRST: prove the row really is frozen, or (3) is just a second copy of (1).
if [ -z "$(cd "$FIXREPO" && git status --porcelain)" ]; then
    pass "scope control: the over-budget row is COMMITTED, so it is genuinely frozen"
else
    fail "scope control: fixture dirty — row #$N37 was never frozen, so (3) re-tests (1)"
fi
OUT37="$(cl37)"
grep -q "row #$N37 is 1,900 B" <<< "$OUT37" \
    && pass "scope: a FROZEN over-budget row IS reported (exempt before S119)" \
    || fail "scope: frozen over-budget row not caught: $OUT37"
(cd "$FIXREPO" && git reset -q --hard HEAD~1)

# (4) A frozen row that is CHANGED is also caught. Weaker than it was once (3) covers frozen
# rows outright, but it is the growth path specifically -- the obvious way to route around a
# budget that only ever looked at new rows -- so it stays.
python3 - "$FIXFILE" <<'PY37B'
import sys, re
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
new = re.sub(r"(?m)^\| 3 \| ", "| 3 | " + "X" * 1600 + " ", s, count=1)
assert new != s, "MUTATION VACUOUS: row 3 not found"
open(p, "w", encoding="utf-8").write(new)
PY37B
grep -q 'row #3 is' <<< "$(cl37)" \
    && pass "a frozen row grown past the budget is caught" \
    || fail "grown frozen row not caught: $(cl37)"
restore37

# (5) NO SKIP ARM EXISTS ANY MORE, AND THAT IS THE STRENGTHENING. The budget used to read git
# HEAD, so a file with no frozen counterpart could only be SKIPPED -- stated, but unchecked. A
# row's size is a property of its own bytes and needs no history, so an untracked file is now
# fully checked. Assert both halves: no skip marker, AND a real violation is still caught.
UNTRACKED37="$(mktemp)"
cp "$STARTER/FRAMEWORK_LEARNINGS.md" "$UNTRACKED37"
OUT37="$("$BIN/check-learnings" --file "$UNTRACKED37" --no-citations 2>&1)"
grep -q 'SKIPPED' <<< "$OUT37" \
    && fail "an untracked file was SKIPPED — the budget still depends on git: $OUT37" \
    || pass "no git history needed: an untracked file is not skipped"
grep -qE 'row budget: [1-9][0-9]* row\(s\)' <<< "$OUT37" \
    && pass "untracked file: the budget names a non-empty checked population" \
    || fail "untracked file: budget population empty or unstated: $OUT37"
python3 - "$UNTRACKED37" <<'PY37D'
import sys, re
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
nums = [int(m.group(1)) for m in re.finditer(r"(?m)^\| *([0-9]+) *\|", s)]
num = max(nums) + 1
head, tail = "| %d | " % num, " | src | when |\n"
pad = 1900 - len((head + tail).encode()) + 1
open(p, "w", encoding="utf-8").write(s.rstrip("\n") + "\n" + head + "X" * pad + tail)
print(num)
PY37D
OUT37="$("$BIN/check-learnings" --file "$UNTRACKED37" --no-citations 2>&1)"
grep -q 'is 1,900 B' <<< "$OUT37" \
    && pass "untracked file: an over-budget row is still CAUGHT (was unreachable before S119)" \
    || fail "untracked file: over-budget row missed: $OUT37"
rm -f "$UNTRACKED37"

# (6) MUTATION. Each mutant is verified to APPLY before it is run, so "did not apply" can never
# be scored as "killed".
#
# EVERY assertion below CAPTURES the output before grepping it, and that is load-bearing rather
# than stylistic. `set -o pipefail` is on; `producer | grep -q` makes grep exit at the first
# match and close the pipe, the producer takes SIGPIPE, and pipefail then reports the PIPELINE
# as failed even though the pattern matched. On the mutants whose polarity is `&& fail || pass`
# that lands on pass -- three of these four scored themselves killed while asserting nothing.
M37="$(mktemp)"
N37="$(add_row37 1500)"   # a row exactly AT the budget: the state that separates > from >=

# M1: the boundary. Kills a `>` silently widened to `>=`.
if mutate "$BIN/check-learnings" "$M37" 's.replace("if len(raw.encode(\"utf-8\")) > ROW_BUDGET_BYTES", "if len(raw.encode(\"utf-8\")) >= ROW_BUDGET_BYTES", 1)'; then
    OUT37="$(cl37m "$M37")"
    grep -q "row #$N37 is 1,500 B" <<< "$OUT37" \
        && pass "mutant killed: > widened to >= rejects an at-budget row" \
        || fail "MUTANT SURVIVED: >= at the boundary went undetected: $OUT37"
else fail "M1 mutation DID NOT APPLY"; fi
restore37

# M2: THE DOMAIN. This is the mutant that guards S119's whole change -- it narrows the budget
# back to "only the newest row", which is what the frozen-row exemption amounted to in practice.
# Deleting the guard would only prove it runs; narrowing its DOMAIN proves it covers the
# population it claims to. The fixture puts a compliant row AFTER the over-budget one, so a
# last-row-only scope cannot see the violation.
N37="$(add_row37 1900)"      # the violation
N37B="$(add_row37 1200)"     # a compliant row appended after it
OUT37="$(cl37)"
grep -q "row #$N37 is 1,900 B" <<< "$OUT37" \
    && pass "M2 control: unmutated checker sees a violation that is not the last row" \
    || fail "M2 control: fixture wrong, violation not seen unmutated: $OUT37"
if mutate "$BIN/check-learnings" "$M37" 's.replace("for n, _c, _l, raw in rows", "for n, _c, _l, raw in rows[-1:]", 1)'; then
    OUT37="$(cl37m "$M37")"
    grep -q "row #$N37 is 1,900 B" <<< "$OUT37" \
        && fail "MUTANT SURVIVED: a last-row-only budget still caught an earlier row: $OUT37" \
        || pass "mutant killed: narrowing the budget's domain misses a non-newest violation"
else fail "M2 mutation DID NOT APPLY"; fi
restore37

# M3: the budget itself. Kills a ceiling quietly raised past the row under test.
N37="$(add_row37 1700)"
if mutate "$BIN/check-learnings" "$M37" 's.replace("ROW_BUDGET_BYTES = 1500", "ROW_BUDGET_BYTES = 5000", 1)'; then
    OUT37="$(cl37m "$M37")"
    grep -q "row #$N37 is" <<< "$OUT37" \
        && fail "MUTANT SURVIVED: a 1,700 B row still caught at a 5,000 B budget" \
        || pass "mutant killed: raising the budget stops catching the row it was set for"
else fail "M3 mutation DID NOT APPLY"; fi
restore37

rm -f "$M37"
rm -rf "$FIXREPO"

echo "== Test 38: check-handoff — the per-RECORD byte budget, scoped to the record being written =="
# WHY A RECORD BUDGET AND NOT A FILE BUDGET. Measured across 81 session transcripts of this repo
# (the measuring session excluded): the live root HANDOFFS.md was read WHOLE into a session's
# context exactly ONCE and read in PART 593 times -- median span 25 lines, largest ever requested
# 220, against a 452-line file. That matches what the protocol mandates: Phase 0 step 6 takes a
# FRONTIER (git log -1, no content) and Phase 3A reads THE PREDECESSOR'S RECEIPT IN FULL. One
# record. The 12,288 B figure is a POLICY number, not a derivation; the reasoning, the evidence
# and the fit assertion all live beside the constant in bin/check-handoff.
#
# WHY THE FIXTURE IS A THROWAWAY GIT REPO, as Test 37's is: the check compares the newest record
# against its counterpart in git HEAD, so a plain mktemp file has no frozen counterpart and can
# only ever exercise the SKIP arm. The live canonical ledger is never written to.
FIXREPO38="$(mktemp_project)"
FIXFILE38="$FIXREPO38/HANDOFFS.md"
# THE SOURCE IS A FROZEN FIXTURE, NOT THE LIVE LEDGER (BL-59). It used to be the live root
# HANDOFFS.md, which made this test's inputs a function of a RETENTION POLICY: at one retained
# receipt the copy below exits `FIXTURE SOURCE TOO SHORT` and all thirteen assertions error with
# "handoff file not found" -- measured, 14 failures, not a skip. The budget logic under test has
# nothing to do with how many receipts the repository keeps, so the population is now controlled
# here. Assertion (8) keeps the frozen fixture honest against the live format.
# The copy still DROPS any leading `status: pending` record. The fixture carries none, so this is
# now a fixture-integrity guard rather than a workaround for this repo's mid-session Phase 1B stub:
# a pending record with no `commit:` below a prepended one reddens check_answer_slots for a reason
# that has nothing to do with the budget.
python3 - "$METHODOLOGY/tools/fixtures/handoff-ledger-2-records.md" "$FIXFILE38" <<'PY38A'
import re, sys
src, dst = sys.argv[1], sys.argv[2]
text = open(src, encoding="utf-8").read()
starts = [m.start() for m in re.finditer(r"(?m)^```handoff$", text)] + [len(text)]
if len(starts) < 3:
    sys.exit("FIXTURE SOURCE TOO SHORT: need >= 2 records, found %d" % (len(starts) - 1))
head = text[:starts[0]]
recs = [text[starts[i]:starts[i + 1]] for i in range(len(starts) - 1)]
while recs and re.search(r"(?m)^status: pending$", recs[0]):
    recs.pop(0)
if not recs:
    sys.exit("FIXTURE EMPTY after dropping pending records")
out = head + "".join(recs)
# THE OVER-BUDGET FROZEN RECORD IS CONSTRUCTED HERE, NOT INHERITED. Assertion (4) below proves
# that committed records are exempt from the budget -- which proves nothing unless the frozen
# population really holds one over it. It once did by accident, when this fixture was a copy of the
# live ledger and that ledger happened to carry receipts above the budget; the 2026-08-23 trim
# archived the last two (S97 20,086 B, S96 19,408 B) and the control below caught the loss the same
# day. Inheriting the property was never durable, which is the second reason the source is now
# frozen: the fixture supplies the SHAPE and this step supplies the SIZE.
# Padding goes on the OLDEST record's TRAILING PROSE: the newest record is the subject of every
# other assertion in this test, and prose is the axis M5 exists to defend.
BUDGET38, TARGET38 = 12288, 12288 + 512
bounds = [m.start() for m in re.finditer(r"(?m)^```handoff$", out)] + [len(out)]
cur = len(out[bounds[-2]:].encode())
if cur < TARGET38:
    out = out + "X" * (TARGET38 - cur - 1) + "\n"
open(dst, "w", encoding="utf-8").write(out)
# Re-parse the ARTIFACT. A size computed from the string just built asserts an identity, which is
# the defect this file already records twice.
back = open(dst, encoding="utf-8").read()
st = [m.start() for m in re.finditer(r"(?m)^```handoff$", back)] + [len(back)]
armed = sum(1 for i in range(len(st) - 1) if len(back[st[i]:st[i + 1]].encode()) > BUDGET38)
if armed < 1:
    sys.exit("FIXTURE NOT ARMED: no frozen record over %d B -- assertion (4) is vacuous" % BUDGET38)
PY38A
(cd "$FIXREPO38" && git add -A && git -c user.email=t@t -c user.name=t commit -q -m "frozen baseline")

ch38()  { "$BIN/check-handoff" --file "$FIXFILE38" --allow-pending 2>&1; }
ch38m() { python3 "$1" --file "$FIXFILE38" --allow-pending 2>&1; }
restore38() { (cd "$FIXREPO38" && git checkout -q -- HANDOFFS.md); }

# Prepend one record whose CHECKER-VISIBLE size is exactly $1 bytes and ECHO the session id used.
# $2 selects where the padding goes: "field" puts it inside `active_task`, "prose" puts it in the
# TRAILING prose below the closing fence. The two are not interchangeable -- "prose" is the only
# one that can kill a record-extent measured on the fenced block alone (M5).
# The session NUMBER is derived from the fixture as max+1, never hardcoded. That mattered when the
# fixture was a copy of the live ledger, where a literal collided with the next real receipt; it
# still holds now that the fixture is frozen, because deriving keeps this helper correct if the
# fixture's own ids ever move.
add_record38() {
    python3 - "$FIXFILE38" "$1" "$2" <<'PY38B'
import sys, re
path, nbytes, where = sys.argv[1], int(sys.argv[2]), sys.argv[3]
text = open(path, encoding="utf-8").read()
nums = [int(m.group(1)) for m in re.finditer(r"(?m)^session: S(\d+)$", text)]
if not nums:
    sys.exit("EMPTY RECEIPT POPULATION -- fixture is not a handoff ledger")
sid = "S%d" % (max(nums) + 1)
body = ("```handoff\nsession: %s\ndate: 2026-01-01\nstatus: pending\n"
        "active_task: %%s\n```\n%%s\n" % sid)
fixed = len((body % ("", "")).encode())
pad = nbytes - fixed
if pad < 1:
    sys.exit("record overhead (%d B) exceeds the requested size" % fixed)
rec = body % (("X" * pad, "") if where == "field" else ("x", "X" * (pad - 1)))
# Insert AFTER the front matter, at the first fence -- not at byte 0. Writing rec+text puts the
# file's ~5.6 KB header BETWEEN this record's closing fence and the next opening one, so the
# checker's fence-to-fence extent swallows the header and every edge assertion below lands off
# the boundary it exists to sit on. That is exactly what happened on first write.
# LINE-ANCHORED, matching the regex the checker itself uses. A plain text.index() finds the
# first occurrence ANYWHERE, and this ledger's front matter mentions ```handoff inline in prose
# -- inserting there leaves the header's remaining bytes inside the record under test (86 of
# them, on first write) and every size assertion is quietly off by that much.
fm = re.search(r"(?m)^```handoff$", text)
if not fm:
    sys.exit("NO LINE-ANCHORED FENCE in the fixture -- cannot place a record")
first = fm.start()
open(path, "w", encoding="utf-8").write(text[:first] + rec + text[first:])
# Re-parse the ARTIFACT and assert the size the CHECKER will see, not the size of the string just
# built. A sizing check whose operands both come from the builder asserts an identity.
back = open(path, encoding="utf-8").read()
st = [m.start() for m in re.finditer(r"(?m)^```handoff$", back)] + [len(back)]
got = len(back[st[0]:st[1]].encode())
if got != nbytes:
    sys.exit("SIZING BUG: the written record measures %d B, wanted %d" % (got, nbytes))
print(sid)
PY38B
}

# (0) FIXTURE-PROVING CONTROL. A green result is worthless if the fixture has no readable HEAD --
# the SKIP arm is green too. Assert the disposition NAMES a checked population first.
OUT38="$(ch38)"
grep -q '^check-handoff: OK' <<< "$OUT38" \
    && pass "fixture control: committed baseline is clean" \
    || fail "fixture control: expected clean, got: $OUT38"
grep -q 'record budget: 0 unwritten record(s), 0 over' <<< "$OUT38" \
    && pass "fixture control: HEAD is readable, so the budget REALLY ran (not the skip arm)" \
    || fail "fixture control: budget did not run against HEAD: $OUT38"

# (1) A new record over budget FAILS, and the message names the record and the overage.
S38="$(add_record38 20000 field)"
[ -n "$S38" ] && pass "fixture control: the prepended record got a derived id ($S38)" \
    || fail "fixture control: add_record38 produced no session id"
OUT38="$(ch38)"
grep -q "record $S38 is 20,000 B, over the 12,288 B per-record budget by 7,712" <<< "$OUT38" \
    && pass "new over-budget record caught, with its own id and overage" \
    || fail "new over-budget record not caught: $OUT38"
restore38

# (2) EDGE, not just the predicate: exactly AT the budget passes, one byte over fails. A `>`
# widened to `>=` survives any test whose records all sit far from the cap.
S38="$(add_record38 12288 field)"
OUT38="$(ch38)"
grep -q '^check-handoff: OK' <<< "$OUT38" \
    && pass "edge: a record of exactly 12,288 B is within budget" \
    || fail "edge: exactly-12,288 B record wrongly rejected: $OUT38"
restore38
S38="$(add_record38 12289 field)"
OUT38="$(ch38)"
grep -q "record $S38 is 12,289 B" <<< "$OUT38" \
    && pass "edge: a record of 12,289 B is over budget" \
    || fail "edge: 12,289 B record not caught: $OUT38"
restore38

# (3) THE UNIT IS THE RECORD, NOT THE FENCE, asserted rather than left to the comment. Padding
# that lives entirely BELOW the closing fence must still count -- the byte ceiling counts it and
# methodology_trim.py moves it as part of the record.
S38="$(add_record38 20000 prose)"
OUT38="$(ch38)"
grep -q "record $S38 is 20,000 B" <<< "$OUT38" \
    && pass "unit: trailing prose below the closing fence counts toward the record" \
    || fail "unit: trailing prose was not counted: $OUT38"
restore38

# (4) THE SCOPING CHOICE IS FACED, NOT IMPLICIT. Committed records are exempt: the ledger is
# prepend-only, so a finding against a receipt nobody may edit has no legal remedy. The frozen
# population really does contain a record over the budget -- armed by the padding step above, and
# re-counted from the artifact here -- so a wrong scope shows as red rather than as nothing.
# Written to a temp file and run from there, never inside $( ): bash 3.2 reads a heredoc body
# inside a command substitution as shell text, and a quote or backtick in it can mangle it (Test 65).
OVER38_PY="$(mktemp)"
cat > "$OVER38_PY" <<'PY38C'
import re, sys
t = open(sys.argv[1], encoding="utf-8").read()
st = [m.start() for m in re.finditer(r"(?m)^```handoff$", t)] + [len(t)]
print(sum(1 for i in range(len(st) - 1) if len(t[st[i]:st[i+1]].encode()) > 12288))
PY38C
OVER38="$(python3 "$OVER38_PY" "$FIXFILE38")"
rm -f "$OVER38_PY"
[ "${OVER38:-0}" -ge 1 ] \
    && pass "scope control: the frozen population really does hold $OVER38 record(s) over budget" \
    || fail "scope control: fixture holds no over-budget frozen record, so (4) proves nothing"
grep -q 'record budget: 0 unwritten record(s), 0 over' <<< "$(ch38)" \
    && pass "scope: those $OVER38 committed over-budget record(s) are exempt as frozen" \
    || fail "scope: committed records were not exempt: $(ch38)"

# (5) ...but a committed record that is CHANGED comes back into scope. This is why the comparison
# is record TEXT against HEAD and not "is this session id new": growing the receipt you already
# committed is the obvious way around a new-records-only budget, and it is exactly what a
# close-out does to its own Phase 1B stub.
python3 - "$FIXFILE38" <<'PY38D'
import sys, re
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
new = s.replace("\n```\n", "\n```\n" + "X" * 20000 + "\n", 1)
assert new != s, "MUTATION VACUOUS: no closing fence found"
open(p, "w", encoding="utf-8").write(new)
PY38D
grep -q 'per-record budget by' <<< "$(ch38)" \
    && pass "a COMMITTED record grown past the budget is caught (changed, not merely new)" \
    || fail "grown committed record not caught: $(ch38)"
restore38

# (6) THE SKIP IS STATED AND DOES NOT READ AS A PASS. An untracked copy has no frozen
# counterpart; the tool must say so and must NOT print a checked-population figure.
UNTRACKED38="$(mktemp)"
cp "$FIXFILE38" "$UNTRACKED38"
OUT38="$("$BIN/check-handoff" --file "$UNTRACKED38" --allow-pending 2>&1)"
grep -q 'record budget SKIPPED' <<< "$OUT38" \
    && pass "no frozen counterpart: the skip is STATED" \
    || fail "no frozen counterpart: skip not stated: $OUT38"
grep -q 'unwritten record(s)' <<< "$OUT38" \
    && fail "the skip printed a checked-population figure, so it reads as a pass: $OUT38" \
    || pass "the skip does NOT print a checked-population figure"
rm -f "$UNTRACKED38"

# (8) DRIFT GUARD -- THE HALF THAT STILL READS THE LIVE LEDGER. Freezing the fixture bought
# independence from the retention policy and cost the one thing the live copy gave for nothing:
# a fixture cannot notice that the real receipt format moved out from under it. So the budget
# assertions run on the fixture and THIS one runs on the live ledger, asserting only the grammar
# they depend on -- a field appearing in real receipts and missing from the fixture reddens here
# instead of rotting there. It compares field NAMES, not content: sizes are the fixture's job.
#
# THE EXTENT IS THE FENCED BLOCK, AND THAT IS THE POINT OF THIS VERSION. It used to run from the
# newest opening fence to the NEXT record's opening fence -- the extent check-handoff's BYTE
# budget uses deliberately, because trailing prose costs the ledger bytes (assertion (5), "unit:
# trailing prose below the closing fence counts toward the record"). Field NAMES are not bytes.
# Between two records sits the close-out's self-assessment, and any prose line that WRAPS onto a
# word followed by a colon reads as a field there. On 2026-09-17 one did -- "...Gotcha (1) ... was
# / applied: my report named the row." -- and this guard went red on main for an `applied` field
# no receipt has ever carried, in S181's own close-out commit (473c83d), which its gate citation
# was measured one commit too early to see. check-handoff had already solved this twice over:
# scan() bounds a block by its own fences and is fence-nesting aware, and parse_block's docstring
# names the masquerade in so many words. So the guard now borrows that parser instead of
# re-deriving a weaker one -- a guard that disagrees with the checker about where a record ENDS
# is not measuring the checker's grammar.
#
# IT SURVIVED BECAUSE IT CLEARS ITSELF. Only a close-out puts prose between the newest record and
# the one below it, and only some of that prose wraps onto a colon-word -- S180's did not, S181's
# did. The next session's Phase 1B claim then prepends a record with nothing after it, and the
# guard reads OK again. So the window is close-out to claim: the close-out's own gate citation is
# measured before the close-out commit exists, and the claim erases the evidence a few minutes
# after the next Phase 0 could see it. (8b) and (8c) below plant into the LIVE ledger, so they ride
# that window with it rather than closing it -- S183 struck the claim that they did not. The pair
# that does not ride it is (8d)/(8e), which plants into a doctored copy of the frozen fixture and
# so stays armed whatever the live ledger rotates to. Within each pair, the second assertion stops
# it being satisfied by a guard that returns OK unconditionally.
DRIFT38_PY="$(mktemp)"
cat > "$DRIFT38_PY" <<'PY38E'
import re, sys, importlib.machinery, importlib.util
sys.dont_write_bytecode = True
ldr = importlib.machinery.SourceFileLoader("ch38drift", sys.argv[1])
spec = importlib.util.spec_from_loader("ch38drift", ldr)
ch = importlib.util.module_from_spec(spec); ldr.exec_module(ch)
FIELD38 = re.compile(r"(?m)^([a-z_]+): ")
def newest_fields(path, label):
    blocks, _ = ch.scan(open(path, encoding="utf-8").read())
    if not blocks:
        sys.exit("%s HAS NO ```handoff RECORD" % label)
    return frozenset(FIELD38.findall(blocks[0]["content"]))
missing = newest_fields(sys.argv[2], "LIVE LEDGER") - newest_fields(sys.argv[3], "FIXTURE")
print(",".join(sorted(missing)) if missing else "OK")
PY38E
FIXSRC38="$METHODOLOGY/tools/fixtures/handoff-ledger-2-records.md"
drift38() { python3 "$DRIFT38_PY" "$BIN/check-handoff" "$1" "$FIXSRC38" 2>&1; }

# The planter builds a VARIANT of the live ledger with one phantom field, on either side of the
# newest record's closing fence. It plants by re-reading the artifact through the same scanner and
# then asserting the plant landed on the side it was aimed at: a control that silently plants in
# the wrong half proves nothing, and the line arithmetic that places it is exactly the kind of
# thing that goes quietly wrong. The name is [a-z_] only -- the field regex does not match digits,
# so a phantom named with one would be a control that cannot fire.
PLANT38_PY="$(mktemp)"
cat > "$PLANT38_PY" <<'PY38F'
import sys, importlib.machinery, importlib.util
sys.dont_write_bytecode = True
ldr = importlib.machinery.SourceFileLoader("ch38plant", sys.argv[1])
spec = importlib.util.spec_from_loader("ch38plant", ldr)
ch = importlib.util.module_from_spec(spec); ldr.exec_module(ch)
src, dst, where = sys.argv[2], sys.argv[3], sys.argv[4]
lines = open(src, encoding="utf-8").read().splitlines(True)
blocks, _ = ch.scan("".join(lines))
if not blocks:
    sys.exit("NO ```handoff RECORD IN THE LIVE LEDGER -- nothing to plant against")
open_ln = blocks[0]["line"]          # 1-based line of the newest opening fence
close_i = None                       # 0-based index of its closing fence
for j in range(open_ln, len(lines)):
    s = lines[j].strip()
    if s and set(s) == {"`"} and len(s) >= 3:
        close_i = j
        break
if close_i is None:
    sys.exit("NEWEST RECORD HAS NO CLOSING FENCE -- nothing to plant below")
ins = open_ln if where == "field" else close_i + 1     # 0-based index the plant is inserted at
lines.insert(ins, "phantom_drift: planted by bin/tests.sh Test 38\n")
open(dst, "w", encoding="utf-8").write("".join(lines))
# WHERE the plant landed is a question about POSITION, and is asked as one. Asking instead
# whether the planted NAME occurs anywhere in the newest record hands the answer to the record's
# prose: S182's receipt quoted this guard's own failure line, so the name was already in there and
# every prose plant reported itself as landing inside the fence. scan() gives the record's extent
# in lines -- ["line"] is the 1-based line of its opening fence, hence the 0-based index of its
# first content line, and ["content"] holds exactly the lines between the fences.
reblocks, _ = ch.scan(open(dst, encoding="utf-8").read())
first = reblocks[0]["line"]
last = first + len(reblocks[0]["content"].splitlines()) - 1
inside = first <= ins <= last
if (where == "field") != inside:
    sys.exit("PLANT MISSED: aimed at %r but inside-the-fence is %s -- planted at line %d, and the "
             "newest record's content spans lines %d-%d" % (where, inside, ins, first, last))
PY38F
VARIANT38="$(mktemp)"
# $1 is the side aimed at; $2 the ledger to plant into, defaulting to the live one. The source is
# a parameter because (8d) below needs an input whose newest record QUOTES the planted name -- a
# shape the live ledger holds only between a close-out and the next claim.
plant38() { python3 "$PLANT38_PY" "$BIN/check-handoff" "${2:-$METHODOLOGY/HANDOFFS.md}" "$VARIANT38" "$1" 2>&1; }

# (8a) THE LIVE ASSERTION.
DRIFT38="$(drift38 "$METHODOLOGY/HANDOFFS.md")"
[ "$DRIFT38" = "OK" ] \
    && pass "drift guard: the frozen fixture carries every field the live ledger's newest receipt uses" \
    || fail "drift guard: fixture is stale against the live format, missing: $DRIFT38"

# (8b) THE DEFECT, FROZEN AS AN ASSERTION. Prose below the closing fence is not a receipt field.
PLANTED38="$(plant38 prose)"
if [ -n "$PLANTED38" ]; then
    fail "drift guard: could not plant the prose control: $PLANTED38"
else
    PROSE38="$(drift38 "$VARIANT38")"
    [ "$PROSE38" = "OK" ] \
        && pass "drift guard: a prose line below the closing fence is NOT read as a receipt field" \
        || fail "drift guard: prose below the closing fence reached the comparison as: $PROSE38"
fi

# (8c) AND THE GUARD IS STILL KILLABLE. The same phantom INSIDE the fence is real drift.
PLANTED38="$(plant38 field)"
if [ -n "$PLANTED38" ]; then
    fail "drift guard: could not plant the in-fence mutant: $PLANTED38"
else
    MUTANT38="$(drift38 "$VARIANT38")"
    [ "$MUTANT38" = "phantom_drift" ] \
        && pass "drift guard: mutant killed -- a genuine new field INSIDE the fence is still named" \
        || fail "drift guard: a new field inside the newest record was not reported: $MUTANT38"
fi
# (8d) AND THE SAME PAIR ON A RECORD THAT QUOTES THE PLANTED NAME -- the defect S183 found,
# frozen on an input the live ledger cannot clear. The landing check used to ask whether the name
# appeared ANYWHERE in the newest record, so a receipt that merely quoted it -- S182's
# what_was_done cited this guard's own RED-first failure line verbatim -- answered for the plant.
# A prose plant then read as landing inside the fence, (8b) refused to run, and `bin/tests.sh`
# went red on main in S182's own close-out commit (93656a1), which its gate citation was measured
# one commit too early to see. The window is the same one (8b) describes and BL-64 names; what is
# new here is that the control reporting on the plant was itself falsifiable by prose. The doctored
# copy reproduces that shape deliberately, so this pair fails for that reason and no other.
QUOTED38="$(mktemp)"
python3 - "$FIXSRC38" "$QUOTED38" <<'PY38G'
import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding="utf-8").read().splitlines(True)
hits = [i for i, ln in enumerate(lines) if ln.startswith("what_was_done: ")]
if not hits:
    sys.exit("FIXTURE HAS NO what_was_done FIELD -- nothing to quote the marker in")
i = hits[0]
lines[i] = lines[i].rstrip("\n") + ' The guard was RUN red as: "reached the comparison as: phantom_drift".\n'
open(dst, "w", encoding="utf-8").write("".join(lines))
PY38G

PLANTED38="$(plant38 prose "$QUOTED38")"
if [ -n "$PLANTED38" ]; then
    fail "drift guard: a record that merely QUOTES the planted name defeated the landing check: $PLANTED38"
else
    QUOTE38="$(drift38 "$VARIANT38")"
    [ "$QUOTE38" = "OK" ] \
        && pass "drift guard: a record quoting the planted name still lets a prose plant read as prose" \
        || fail "drift guard: quoted name, prose plant reached the comparison as: $QUOTE38"
fi

# (8e) AND THAT INPUT KEEPS THE GUARD KILLABLE TOO: (8d) alone is satisfied by a drift38 that
# returns OK unconditionally, so the in-fence plant must still be named on the very same doctored
# copy. What this pair does NOT do is kill a landing check rewritten into `inside = (where ==
# "field")`: both plants stay real and both answers unchanged, so the tautology survives here.
# The landing check guards the planter's own line arithmetic against the scanner -- it turns a
# plant that lands on the wrong side into a named failure instead of a silent one -- and the
# evidence that it is not vacuous is a run, not this comment: with the substring form restored,
# (8b) and (8d) both go red (S183, recorded in CHANGELOG.md).
PLANTED38="$(plant38 field "$QUOTED38")"
if [ -n "$PLANTED38" ]; then
    fail "drift guard: could not plant the in-fence mutant beside a quoted name: $PLANTED38"
else
    QMUTANT38="$(drift38 "$VARIANT38")"
    [ "$QMUTANT38" = "phantom_drift" ] \
        && pass "drift guard: mutant killed beside a quoted name -- an in-fence field is still named" \
        || fail "drift guard: quoted name, in-fence plant was not reported: $QMUTANT38"
fi
rm -f "$QUOTED38"

rm -f "$VARIANT38" "$PLANT38_PY" "$DRIFT38_PY"

# (7) --all MUST NOT RUN THE BUDGET, and that is a decision with a reason, so it is asserted.
# Test 34's presence control asserts on check-handoff's EXIT CODE against the live ledger. An
# exit code is a union over every check, so routing the budget through --all would turn that
# unrelated assertion red whenever a session's in-flight receipt ran long.
S38="$(add_record38 20000 field)"
if "$BIN/check-handoff" --file "$FIXFILE38" --all --allow-pending >/dev/null 2>&1; then
    pass "--all stays green on an over-budget record (Test 34's exit-code control is insulated)"
else
    fail "--all now fails on an over-budget record -- Test 34's presence control will go red"
fi
restore38

# (8) MUTATION -- on the guard this session added. Each mutant is verified to APPLY first, so
# "DID NOT APPLY" can never be scored as "killed". Every assertion CAPTURES output before
# grepping: under `set -o pipefail` a `producer | grep -q` that MATCHES still reports a failed
# pipeline, because grep closes the pipe and the producer takes SIGPIPE -- which on a
# `&& fail || pass` polarity lands on pass and asserts nothing (fork Learning #34).
M38="$(mktemp)"

# M1: the boundary. Kills a `>` silently widened to `>=`.
S38="$(add_record38 12288 field)"
if mutate "$BIN/check-handoff" "$M38" 's.replace("if size > RECORD_BUDGET_BYTES", "if size >= RECORD_BUDGET_BYTES", 1)'; then
    OUT38="$(ch38m "$M38")"
    grep -q "record $S38 is 12,288 B" <<< "$OUT38" \
        && pass "mutant killed: > widened to >= rejects an at-budget record" \
        || fail "MUTANT SURVIVED: >= at the boundary went undetected: $OUT38"
else fail "M1 mutation DID NOT APPLY"; fi
restore38

# M2: the scoping predicate. Kills record-TEXT comparison degraded to a presence test, which is
# what would let a close-out grow its own already-committed stub without being seen.
python3 - "$FIXFILE38" <<'PY38E'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
new = s.replace("\n```\n", "\n```\n" + "X" * 20000 + "\n", 1)
assert new != s, "MUTATION VACUOUS"
open(p, "w", encoding="utf-8").write(new)
PY38E
if mutate "$BIN/check-handoff" "$M38" 's.replace("if working == frozen:", "if frozen:", 1)'; then
    OUT38="$(ch38m "$M38")"
    grep -q 'per-record budget by' <<< "$OUT38" \
        && fail "MUTANT SURVIVED: a presence test still caught a grown committed record" \
        || pass "mutant killed: a presence test misses a grown committed record"
else fail "M2 mutation DID NOT APPLY"; fi
restore38

# M3: the skip arm. Kills a skip rewritten to look like a completed check.
if mutate "$BIN/check-handoff" "$M38" 's.replace("return [], \"record budget SKIPPED (%s) — nothing checked\" % why", "return [], \"record budget: 0 unwritten record(s), 0 over 12,288 B\"", 1)'; then
    UNTRACKED38="$(mktemp)"; cp "$FIXFILE38" "$UNTRACKED38"
    OUT38="$(python3 "$M38" --file "$UNTRACKED38" --allow-pending 2>&1)"
    grep -q 'record budget SKIPPED' <<< "$OUT38" \
        && fail "MUTANT SURVIVED: the skip arm still announced itself" \
        || pass "mutant killed: a skip disguised as a completed check loses its SKIPPED marker"
    rm -f "$UNTRACKED38"
else fail "M3 mutation DID NOT APPLY"; fi

# M4: the budget itself. Kills a ceiling quietly raised past the record under test.
S38="$(add_record38 20000 field)"
if mutate "$BIN/check-handoff" "$M38" 's.replace("RECORD_BUDGET_BYTES = 12288", "RECORD_BUDGET_BYTES = 50000", 1)'; then
    OUT38="$(ch38m "$M38")"
    grep -q "record $S38 is" <<< "$OUT38" \
        && fail "MUTANT SURVIVED: a 20,000 B record still caught at a 50,000 B budget" \
        || pass "mutant killed: raising the budget stops catching the record it was set for"
else fail "M4 mutation DID NOT APPLY"; fi
restore38

# M5: THE AXIS. Kills a record extent narrowed to the fenced block, dropping the trailing prose.
# This is the mutant that defends the design claim rather than the arithmetic: the whole reason
# the budget is derived from the byte ceiling is that both count the same unit.
S38="$(add_record38 20000 prose)"
if mutate "$BIN/check-handoff" "$M38" 's.replace("end = (blocks[i + 1][\"line\"] - 1) if i + 1 < len(blocks) else len(lines)", "end = start + b[\"content\"].count(chr(10)) + 3", 1)'; then
    OUT38="$(ch38m "$M38")"
    grep -q "record $S38 is 20,000 B" <<< "$OUT38" \
        && fail "MUTANT SURVIVED: fence-only extent still counted the trailing prose" \
        || pass "mutant killed: a fence-only extent misses prose-carried overage"
else fail "M5 mutation DID NOT APPLY"; fi
restore38

rm -f "$M38"
rm -rf "$FIXREPO38"

echo "== Test 39: check-handoff — the header reserve and the fit assertion (S109, Phase 2) =="
# Phase 2 of docs/planning/record-budget-reduction-plan.md. Until S109 the header term existed
# ONLY inside check-handoff's derivation comment: three numbers in prose, no constant, and
# nothing that failed when one went wrong. It had already gone wrong quietly -- the front matter
# measured 7,361 B against a stated 8,000 B reserve (92.0%) and grew ~447 B on every trim,
# so two more trims would have breached it silently.
#
# TWO ASSERTIONS, AND THEY FAIL FOR DIFFERENT REASONS. A1 is arithmetic among constants: the
# retention floor's worth of records plus the header reserve must fit the ceiling. A2 is the one
# with teeth -- it measures the LIVE front matter and holds it under the reserve, which is what
# nothing did before. A1 alone would have stayed green through the entire 92% creep.
#
# WHY THIS IS A TEST AND NOT A MODULE-SCOPE `assert` IN check-handoff. A module-scope assert runs
# at IMPORT, so any mutant that violates it dies with a traceback before the code under test
# executes -- and a mutation harness scores that as killed by the crash rather than by the
# behaviour. Decided at claim, not discovered here (S108's next_steps (d)).
#
# EVERY ASSERTION BELOW CAPTURES INTO A VARIABLE and compares numerically. It never uses
# `producer | grep -q`: under `set -o pipefail` (this file, line 5) grep -q exits at the first
# match, the producer can take SIGPIPE, and the pipeline is scored FAILED even though the pattern
# MATCHED (fork Learning #34). Six assertions in this file still carry that form and flake because of
# it -- :2591, :2596, :2605, :2620, :2864, :2880, all on the `&& pass || fail` polarity, so they
# fail noisily rather than passing silently. Recorded, not fixed here.

const39() {
    python3 - "$1" "$2" <<'PY39A'
import re, sys
m = re.search(r"(?m)^%s = (\d+)$" % re.escape(sys.argv[2]),
              open(sys.argv[1], encoding="utf-8").read())
print(m.group(1) if m else "")
PY39A
}

# Front matter = everything above the first receipt fence. LINE-ANCHORED: this file's own
# front matter quotes ```handoff inside a backtick span in its prose, so a bare substring search
# stops there and silently measures ~400 B instead of ~6,000.
fmbytes39() {
    python3 - "$1" <<'PY39B'
import re, sys
t = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"(?m)^```handoff$", t)
print(len(t[:m.start()].encode("utf-8")) if m else -1)
PY39B
}

CEIL39="$(const39 "$BIN/check-handoff" CEILING_BYTES)"
RES39="$(const39 "$BIN/check-handoff" HEADER_RESERVE_BYTES)"
FLOOR39="$(const39 "$BIN/check-handoff" RETENTION_FLOOR)"
BUD39="$(const39 "$BIN/check-handoff" RECORD_BUDGET_BYTES)"

# (0) PARSE CONTROL. Without this every assertion below is vacuous: an empty operand under
# `set -u` would abort, but a renamed constant would silently yield "" and the arithmetic would
# never run. Named individually so the failure says WHICH one moved.
MISSING39=""
[ -n "$CEIL39" ]  || MISSING39="$MISSING39 CEILING_BYTES"
[ -n "$RES39" ]   || MISSING39="$MISSING39 HEADER_RESERVE_BYTES"
[ -n "$FLOOR39" ] || MISSING39="$MISSING39 RETENTION_FLOOR"
[ -n "$BUD39" ]   || MISSING39="$MISSING39 RECORD_BUDGET_BYTES"
if [ -z "$MISSING39" ]; then
    pass "parse control: all four budget constants are named and readable ($FLOOR39 x $BUD39 + $RES39 vs $CEIL39)"
else
    fail "parse control: constant(s) not found in check-handoff --$MISSING39"
fi

# (1) A1 -- THE FIT. The formula is a CHECK, never a definition: re-deriving the budget from the
# ceiling is exactly the move that hands the reduction straight back (plan Sec 4.3).
A1SUM39=$(( FLOOR39 * BUD39 + RES39 ))
if [ "$A1SUM39" -le "$CEIL39" ]; then
    pass "A1 fit: $FLOOR39 x $BUD39 + $RES39 = $A1SUM39 B <= $CEIL39 B ceiling ($(( A1SUM39 * 100 / CEIL39 ))%)"
else
    fail "A1 fit VIOLATED: $FLOOR39 x $BUD39 + $RES39 = $A1SUM39 B > $CEIL39 B ceiling"
fi

# (2) A2 -- THE RESERVE IS TRUE OF THE LIVE FILE. Skipped, never silently passed, in an adopter
# tree or fresh clone where there is no root ledger to measure (BL-40's primitive).
if [ -f "$METHODOLOGY/HANDOFFS.md" ]; then
    FM39="$(fmbytes39 "$METHODOLOGY/HANDOFFS.md")"
    FILE39="$(wc -c < "$METHODOLOGY/HANDOFFS.md" | tr -d ' ')"
    # Split control: a measurement that returned the whole file, or nothing, would make (2)
    # meaningless in opposite directions. Both are excluded before the reserve is compared.
    if [ "$FM39" -gt 0 ] && [ "$FM39" -lt "$FILE39" ]; then
        pass "split control: front matter is $FM39 B, a proper prefix of the $FILE39 B ledger"
    else
        fail "split control: front matter measured $FM39 B against a $FILE39 B file -- the fence split failed"
    fi
    if [ "$FM39" -le "$RES39" ]; then
        pass "A2 truth: live front matter $FM39 B <= $RES39 B reserve ($(( FM39 * 100 / RES39 ))% used)"
    else
        fail "A2 truth VIOLATED: live front matter $FM39 B exceeds the $RES39 B header reserve by $(( FM39 - RES39 ))"
    fi
else
    skip "A2 truth: no root HANDOFFS.md (adopter tree or fresh clone), so the reserve was not measured against a live file"
    skip "split control: no root HANDOFFS.md to split"
fi

# (3) MUTATION. Each mutant is verified to APPLY first, so "DID NOT APPLY" can never be scored
# as "killed". The mutants target the CONSTANTS in check-handoff, which is what A1/A2 read --
# mutating the assertion in this file would only prove the test can be broken.
M39="$(mktemp)"

# M1: the reserve inflated past what the ceiling can hold. Kills an A1 that never compares.
if mutate "$BIN/check-handoff" "$M39" 's.replace("HEADER_RESERVE_BYTES = 7168", "HEADER_RESERVE_BYTES = 30000", 1)'; then
    R39="$(const39 "$M39" HEADER_RESERVE_BYTES)"
    if [ $(( FLOOR39 * BUD39 + R39 )) -gt "$CEIL39" ]; then
        pass "mutant killed: a reserve of $R39 B breaks the fit assertion"
    else
        fail "MUTANT SURVIVED: reserve $R39 B still fits -- A1 is not comparing what it claims"
    fi
else fail "M1 mutation DID NOT APPLY"; fi

# M2: the reserve cut below the measured front matter. This is the mutant A1 CANNOT kill, and it
# is the whole reason A2 exists -- 2,048 B still fits the ceiling comfortably. THE MUTANT MUST SIT
# BELOW THE LIVE FRONT MATTER, which this block measures. It was 4,096 B until S174, whose move of the
# shard index out of HANDOFFS.md takes the front matter from 7,028 B to 3,929 B -- under 4,096 -- and in
# a throwaway clone of that change this mutant survived, so the literal moved first. A trim-and-fold no
# longer grows the front matter; if it is ever cut below 2,048 B this reports MUTANT SURVIVED rather
# than passing, and the literal moves again.
if mutate "$BIN/check-handoff" "$M39" 's.replace("HEADER_RESERVE_BYTES = 7168", "HEADER_RESERVE_BYTES = 2048", 1)'; then
    R39="$(const39 "$M39" HEADER_RESERVE_BYTES)"
    if [ -f "$METHODOLOGY/HANDOFFS.md" ]; then
        FM39="$(fmbytes39 "$METHODOLOGY/HANDOFFS.md")"
        FITS39=0; [ $(( FLOOR39 * BUD39 + R39 )) -le "$CEIL39" ] && FITS39=1
        if [ "$FM39" -gt "$R39" ] && [ "$FITS39" = "1" ]; then
            pass "mutant killed by A2 alone: reserve $R39 B is under the $FM39 B front matter yet still fits the ceiling"
        else
            fail "MUTANT SURVIVED: reserve $R39 B vs front matter $FM39 B (fits ceiling: $FITS39) -- A2 adds nothing over A1"
        fi
    else
        skip "M2: no root HANDOFFS.md to measure the shrunken reserve against"
    fi
else fail "M2 mutation DID NOT APPLY"; fi

# M3: the PER-RECORD budget raised. A1 must read the budget too, not only the reserve -- this is
# the mutant that proves A1 is coupled to both operands rather than to a constant it happens to
# name. Sec 4.3's failure mode is precisely a budget silently re-derived upward.
if mutate "$BIN/check-handoff" "$M39" 's.replace("RECORD_BUDGET_BYTES = 12288", "RECORD_BUDGET_BYTES = 20000", 1)'; then
    B39="$(const39 "$M39" RECORD_BUDGET_BYTES)"
    if [ $(( FLOOR39 * B39 + RES39 )) -gt "$CEIL39" ]; then
        pass "mutant killed: a per-record budget of $B39 B breaks the fit assertion"
    else
        fail "MUTANT SURVIVED: budget $B39 B still fits -- A1 does not read the budget"
    fi
else fail "M3 mutation DID NOT APPLY"; fi

rm -f "$M39"

echo "== Test 40: model-report — the population is the WHOLE ledger, live + archived (RED-first, S133) =="
# The defect this catches, measured: a trim moved 238 of 246 `**Model:**` bullets into
# docs/archive/ and Source 1 -- the tool's own PRIMARY STRUCTURED source -- went 43 -> 8 while
# THIS SUITE PASSED IDENTICALLY. Test 30's real-file check only asserts the population is
# non-empty, so 8 satisfied it exactly as well as 43 did. Non-empty is not coverage.
#
# Every assertion below is RELATIONAL or COMPUTED ON BOTH SIDES. None carries a hardcoded
# population: a literal would be falsified by the very next trim, which is the same
# count-written-into-a-file-is-a-future-lie shape that produced the bug.
#
# ANCHORING: a bare (discovering) invocation resolves its root through `git rev-parse
# --show-toplevel` against the PROCESS CWD (bin/model-report:111-119), whereas this suite
# derives $METHODOLOGY from the script's own location. Those differ whenever the suite is run
# from elsewhere, so every default-mode call below runs inside a subshell that cd's to
# $METHODOLOGY first. Without it this test would silently measure whatever repo the caller
# happened to be standing in.
s1_count() { echo "$1" | sed -n '/=== SOURCE 1/,/=== SOURCE 2/p' | grep -cE '^[0-9]{4}-[0-9]{2}-[0-9]{2}  '; }

OUT40_DEFAULT="$( (cd "$METHODOLOGY" && "$BIN/model-report" --no-git) 2>&1 )"
OUT40_LIVEONLY="$("$BIN/model-report" --changelog "$METHODOLOGY/CHANGELOG.md" \
                   --handoffs "$METHODOLOGY/HANDOFFS.md" --no-git 2>&1)"
N40_DEFAULT="$(s1_count "$OUT40_DEFAULT")"
N40_LIVEONLY="$(s1_count "$OUT40_LIVEONLY")"
SHARDS40=("$METHODOLOGY"/docs/archive/CHANGELOG-*.md)

# Control first: the comparison is only meaningful if archived bullets actually exist. Stated
# as a SKIP, never folded into a pass -- a repo that has never trimmed cannot exercise this.
ARCHIVED_BULLETS40=0
for sh40 in "${SHARDS40[@]}"; do
    [ -e "$sh40" ] || continue
    ARCHIVED_BULLETS40=$(( ARCHIVED_BULLETS40 + $(grep -cE '^-?[[:space:]]*\*\*Model:\*\*' "$sh40") ))
done

if [ "$ARCHIVED_BULLETS40" -gt 0 ]; then
    # (1) THE ASSERTION THAT WOULD HAVE CAUGHT 43->8. Trim-invariant: it stays true after every
    # future trim (which can only move bullets from live to archived), and it is exactly false
    # in the pre-fix tool, which reported the live count in both modes.
    if [ "$N40_DEFAULT" -gt "$N40_LIVEONLY" ]; then
        pass "default run sees MORE than the live file alone ($N40_DEFAULT > $N40_LIVEONLY; $ARCHIVED_BULLETS40 archived bullets exist)"
    else
        fail "default run sees $N40_DEFAULT vs live-only $N40_LIVEONLY -- archives are NOT being read"
    fi

    # (2) CONSERVATION, decomposed a DIFFERENT way than the tool aggregates it: sum of
    # per-file EXPLICIT invocations must equal the single discovering run. A parser or
    # aggregation bug that drops one file's contribution shows up here and nowhere else.
    SUM40="$N40_LIVEONLY"
    for sh40 in "${SHARDS40[@]}"; do
        [ -e "$sh40" ] || continue
        SUM40=$(( SUM40 + $(s1_count "$("$BIN/model-report" --changelog "$sh40" \
                    --handoffs "$METHODOLOGY/HANDOFFS.md" --no-git 2>&1)") ))
    done
    [ "$N40_DEFAULT" = "$SUM40" ] \
        && pass "discovering run equals the sum of per-file runs ($N40_DEFAULT = $SUM40)" \
        || fail "discovering run $N40_DEFAULT != sum of per-file runs $SUM40 -- a file's contribution is lost or double-counted"

    # (2b) THE INDEPENDENT VOTE. Assertions (1) and (2) both compute their operands with THIS
    # tool and THIS parser, so a loss inside parse_changelog_models cancels on both sides and
    # they agree on a wrong population. ARCHIVED_BULLETS40 is the only figure here measured
    # without the tool -- an anchored grep -- and until now it was computed and never voted on,
    # which is a measurement that cannot fail. It is voted here.
    #
    # Safe to compare as an equality because the archives are FROZEN by construction: a shard is
    # written once and never edited, so the two counts cannot drift apart under normal operation.
    # They can differ legitimately if a future shard carries a `**Model:**` inside a fenced block
    # (grep is fence-blind, the parser is not) or two bullets in one entry -- both currently zero
    # across live+archives. That divergence SHOULD go red and be looked at, not be papered over.
    TOOL_ARCHIVED40="$(echo "$OUT40_DEFAULT" | sed -n 's/^(.*: live [0-9]* + archived \([0-9]*\)).*/\1/p' | head -1)"
    if [ -n "$TOOL_ARCHIVED40" ]; then
        [ "$TOOL_ARCHIVED40" = "$ARCHIVED_BULLETS40" ] \
            && pass "the tool's archived count agrees with an INDEPENDENT anchored grep ($TOOL_ARCHIVED40 = $ARCHIVED_BULLETS40)" \
            || fail "tool reports $TOOL_ARCHIVED40 archived, independent grep counts $ARCHIVED_BULLETS40 -- one of them is wrong"
    else
        fail "could not parse the archived subtotal out of the population line -- the independent vote cannot be cast"
    fi

    # (6) SOURCE 2 IS HALF THE SHIPPED CHANGE and every count above is Source-1 only. Without
    # this, disabling Source 2's discovery leaves every counting assertion green.
    s2_count() { echo "$1" | sed -n '/=== SOURCE 2/,/=== SOURCE 3/p' | grep -cE '^[A-Za-z0-9?]+ +\S'; }
    N40S2_DEFAULT="$(s2_count "$OUT40_DEFAULT")"
    N40S2_LIVEONLY="$(s2_count "$OUT40_LIVEONLY")"
    [ "$N40S2_DEFAULT" -gt "$N40S2_LIVEONLY" ] \
        && pass "Source 2 also reads the archives ($N40S2_DEFAULT > $N40S2_LIVEONLY matched lines)" \
        || fail "Source 2 default $N40S2_DEFAULT vs live-only $N40S2_LIVEONLY -- HANDOFFS shards are NOT being read"
else
    skip "no archived **Model:** bullets on disk -- (1) coverage and (2) conservation cannot be built"
fi

# (3) PROVENANCE, set-equal in BOTH directions, over BOTH ledgers. Every shard on disk is named
# in the report and the report names no shard that is not on disk. A count-only check would pass
# while naming the wrong files.
#
# COVERING BOTH STEMS IS NOT SYMMETRY FOR ITS OWN SAKE -- it is the only assertion here that
# constrains Source 2 at all. Found by mutation while writing this test: narrowing the glob to
# `<STEM>-through-*.md` leaves every CHANGELOG shard matched (all ten ARE `-through-`) and
# silently drops `HANDOFFS-archive.md`, the one pre-`through` shard. That mutant survives
# assertions (1) and (2) untouched, because both are Source-1 only. `-through-` is the
# documented naming convention, so "tightening" the glob to it is a plausible future edit.
MISSING40=0; EXTRA40=0
for stem40 in CHANGELOG HANDOFFS; do
    for sh40 in "$METHODOLOGY"/docs/archive/"$stem40"-*.md; do
        [ -e "$sh40" ] || continue
        # A HERE-STRING, NOT A PIPE -- this line was BL-43's race, caught in the act at S196.
        # `grep -q` exits at its first match while `echo` still has ~90 KB to write; SIGPIPE kills
        # `echo`, and `set -uo pipefail` (:5) scores the MATCHED pipeline as FAILED, so the shards
        # whose names print EARLIEST were counted as unnamed. Measured on this repo's own
        # 97,507-character report, under bash: a match at line 112 of 1,095 reported failure 3/3, a
        # match at line 1,082 reported 0/3, and the here-string form reported 0/3 at both. The pipe
        # buffer is not the limit: BL-133 measured the same kill at 2 KB, because the kernel hands a
        # reader that is already waiting a large write in pieces, at a rate that moved from 0.003%
        # to 2.3% of pipelines with machine load. A large report makes it likely, which is why it
        # appeared when the ledger grew a shard rather than when the test was written.
        # `-F`: a shard name is a literal, never a pattern.
        grep -qF "docs/archive/$(basename "$sh40") (archived)" <<< "$OUT40_DEFAULT" || MISSING40=$((MISSING40+1))
    done
done
while read -r named40; do
    [ -n "$named40" ] || continue
    [ -e "$METHODOLOGY/$named40" ] || EXTRA40=$((EXTRA40+1))
done <<< "$(echo "$OUT40_DEFAULT" | sed -n 's/^-- \(docs\/archive\/[^ ]*\) (archived).*/\1/p' | sort -u)"
[ "$MISSING40" = "0" ] && [ "$EXTRA40" = "0" ] \
    && pass "every archive shard on disk (both ledgers) is named in the report, and none that is not ($MISSING40 missing, $EXTRA40 extra)" \
    || fail "shard set mismatch: $MISSING40 on disk but unnamed, $EXTRA40 named but absent"

# (4) A repo with NO docs/archive/ must report live-only and SAY so -- "found nothing" is not
# "could not read", and neither is a crash. This is the adopter / fresh-repo case.
P40="$(mktemp_project)"
printf '# Changelog\n\n### 2026-01-01 · [ad hoc] fixture\n\n**Model:** Fixture Model 1\n' > "$P40/CHANGELOG.md"
printf '```handoff\nsession: S1\ndate: 2026-01-01\nstatus: complete\n```\n\nprose mentioning a model here\n' > "$P40/HANDOFFS.md"
OUT40_BARE="$( (cd "$P40" && "$BIN/model-report" --no-git) 2>&1 )"
RC40=$?
[ "$RC40" = "0" ] && pass "no docs/archive/: exits 0 rather than crashing" || fail "no docs/archive/: exit $RC40"
grep -q 'across 1 file: live 1 + archived 0' <<< "$OUT40_BARE" \
    && pass "no docs/archive/: population states live-only explicitly (1 file, archived 0)" \
    || fail "no docs/archive/: population line does not state the live-only read set -- $(echo "$OUT40_BARE" | grep -c 'across')"

# (5) An UNREADABLE shard must be NAMED and EXCLUDED, never counted as a silent zero -- the
# "found nothing" / "could not read this" conflation this repo has fixed twice before.
mkdir -p "$P40/docs/archive"
printf '# Changelog\n\n### 2025-12-01 · [ad hoc] archived fixture\n\n**Model:** Fixture Model 2\n' > "$P40/docs/archive/CHANGELOG-through-2025-12-01.md"
OUT40_TWO="$( (cd "$P40" && "$BIN/model-report" --no-git) 2>&1 )"
grep -q 'across 2 files: live 1 + archived 1' <<< "$OUT40_TWO" \
    && pass "a discovered shard in a scratch repo is read and counted (live 1 + archived 1)" \
    || fail "scratch shard not counted: $(echo "$OUT40_TWO" | grep 'across')"
chmod 000 "$P40/docs/archive/CHANGELOG-through-2025-12-01.md"
if [ -r "$P40/docs/archive/CHANGELOG-through-2025-12-01.md" ]; then
    # Running as root (or a permissive FS) defeats chmod. Scope the skip to exactly that
    # precondition -- it must not also mute assertions (1)-(4), which already ran above.
    skip "chmod 000 did not make the shard unreadable (running as root?) -- the UNREADABLE path is not exercised"
else
    OUT40_UNREAD="$( (cd "$P40" && "$BIN/model-report" --no-git) 2>&1 )"
    grep -q 'UNREADABLE' <<< "$OUT40_UNREAD" \
        && pass "an unreadable shard is named UNREADABLE, not silently dropped" \
        || fail "unreadable shard vanished silently from the report"
    grep -q '1 file UNREADABLE and excluded' <<< "$OUT40_UNREAD" \
        && pass "the population line states the unreadable file rather than deflating silently" \
        || fail "population line hides the unreadable file: $(echo "$OUT40_UNREAD" | grep 'across')"
    chmod 644 "$P40/docs/archive/CHANGELOG-through-2025-12-01.md"
fi

# (7) THE ZERO-POPULATION UNREADABLE CASE -- the branch an adversarial review found open after
# the first commit. When the READABLE files happen to yield zero items, the provenance rows and
# the population line must STILL print: gating them on a non-zero total prints
# "(no CHANGELOG.md entries carry a **Model:** bullet)" for a ledger that could not be OPENED,
# which is the very conflation this change exists to close. Test 40's other UNREADABLE
# assertions cannot reach it -- their live fixture carries a bullet, so the total is never zero.
# Reachable with no chmod at all: an explicit path to a DIRECTORY passes .exists() and raises
# IsADirectoryError, and an explicit path suppresses discovery, so the total is 0.
OUT40_DIR="$("$BIN/model-report" --changelog "$METHODOLOGY/docs/archive" \
              --handoffs "$METHODOLOGY/HANDOFFS.md" --no-git 2>&1)"
# Here-strings, not pipes -- BL-43: both read a report over the real repo, and the second
# assertion is in the SILENT direction (`&& fail || pass`), where a pipeline scored failed on a
# match would report the sentinel as correctly withheld when it had in fact been printed.
grep -q 'UNREADABLE' <<< "$OUT40_DIR" \
    && pass "zero readable items + an unreadable file still prints the UNREADABLE row" \
    || fail "zero-population unreadable file vanished -- 'could not read' rendered as 'found nothing'"
grep -q 'no CHANGELOG.md entries carry a' <<< "$OUT40_DIR" \
    && fail "zero-population unreadable file was reported with the found-nothing sentinel" \
    || pass "the found-nothing sentinel is correctly WITHHELD when the file could not be read"

# Control on the line above: the sentinel must still appear when the file really IS empty of
# bullets and readable. Without this, a mutant that deletes the sentinet entirely would pass the
# assertion above -- and Test 30's real-file guard depends on that exact string existing.
EMPTY40="$(mktemp)"
printf '# Changelog\n\n### 2026-01-01 · [ad hoc] readable, genuinely no bullet\n\nprose.\n' > "$EMPTY40"
"$BIN/model-report" --changelog "$EMPTY40" --handoffs "$METHODOLOGY/HANDOFFS.md" --no-git 2>&1 \
    | grep -q 'no CHANGELOG.md entries carry a' \
    && pass "control: a readable ledger with no bullets DOES print the found-nothing sentinel" \
    || fail "the found-nothing sentinel is gone -- Test 30's real-file guard is now vacuous"
rm -f "$EMPTY40"
rm -rf "$P40"

# MUTATION: prove the assertions above have teeth rather than merely running. Each mutant
# NARROWS behaviour rather than deleting a line, so a guard that only proves "the code ran"
# cannot score itself killed.
M40="$(mktemp)"
# M1: the glob stops discovering anything -- the exact pre-fix state. Assertion (1) must die.
if mutate "$BIN/model-report" "$M40" 's.replace("return sorted(f for adir in dirs for f in adir.glob(\"%s-*.md\" % stem))", "return []", 1)'; then
    chmod +x "$M40"
    NM40="$(s1_count "$( (cd "$METHODOLOGY" && "$M40" --no-git) 2>&1 )")"
    if [ "$ARCHIVED_BULLETS40" -gt 0 ] && [ "$NM40" -le "$N40_LIVEONLY" ]; then
        pass "mutant killed: with discovery disabled the default run collapses to live-only ($NM40)"
    else
        fail "MUTANT SURVIVED: discovery disabled still reported $NM40 vs live-only $N40_LIVEONLY"
    fi
else fail "M1 mutation DID NOT APPLY"; fi
# M2: discovery still runs, but the population line counts only the live file -- the silent
# under-report wearing the fixed tool's clothes. Assertion (2)'s conservation check must die.
if mutate "$BIN/model-report" "$M40" 's.replace("total = sum(len(s[\"items\"]) for s in readable)", "total = sum(len(s[\"items\"]) for s in readable if s[\"kind\"] == \"live\")", 1)'; then
    chmod +x "$M40"
    OUT_M2_40="$( (cd "$METHODOLOGY" && "$M40" --no-git) 2>&1 )"
    # A HERE-STRING, NOT A PIPE -- BL-43. This producer is the whole report over the real repo:
    # 99,524 B measured, well past the 65,536 B pipe capacity, and the population line it looks
    # for is the FIRST line, so `grep -qE` exits immediately. Scored through a pipe the condition
    # reads FALSE on a match, the else arm passes, and the conservation check below -- M2's actual
    # assertion -- never runs. The mutant would be reported killed without being tested.
    if grep -qE '^\([0-9]+ entries carry a \*\*Model:\*\* bullet across [0-9]+ files: live [0-9]+ \+ archived ' <<< "$OUT_M2_40"; then
        LIVE_M2="$(echo "$OUT_M2_40" | sed -n 's/^(\([0-9]*\) entries carry.*/\1/p' | head -1)"
        [ "$LIVE_M2" -lt "$N40_DEFAULT" ] \
            && pass "mutant killed: a live-only total under-reports the population ($LIVE_M2 < $N40_DEFAULT)" \
            || fail "MUTANT SURVIVED: live-only total still reported $LIVE_M2"
    else
        pass "mutant killed: a live-only total breaks the population line's own arithmetic"
    fi
else fail "M2 mutation DID NOT APPLY"; fi
# M3: the glob narrowed to the DOCUMENTED `-through-` convention. Source 1 is completely
# unaffected (all ten CHANGELOG shards are `-through-`), so assertions (1) and (2) stay green;
# only the both-ledgers set check in (3) sees HANDOFFS-archive.md go missing. This mutant is why
# (3) iterates both stems, and it dies against the report's own shard names rather than a count.
if mutate "$BIN/model-report" "$M40" 's.replace("adir.glob(\"%s-*.md\" % stem)", "adir.glob(\"%s-through-*.md\" % stem)", 1)'; then
    chmod +x "$M40"
    OUT_M3_40="$( (cd "$METHODOLOGY" && "$M40" --no-git) 2>&1 )"
    if [ -e "$METHODOLOGY/docs/archive/HANDOFFS-archive.md" ]; then
        # A HERE-STRING, NOT A PIPE -- BL-43, and `-F` because a shard name is a literal, never a
        # pattern. 99,246 B measured. This is the site S196 measured as NOT firing only because
        # the shard is named at line 1,092 of 1,105; a surviving mutant whose line printed EARLIER
        # would be scored as no match, and `|| pass` would report the mutant killed. The guard
        # could not fail -- which is the whole of what it exists to do.
        grep -qF "docs/archive/HANDOFFS-archive.md (archived)" <<< "$OUT_M3_40" \
            && fail "MUTANT SURVIVED: a -through- glob still named the pre-through shard" \
            || pass "mutant killed: a -through- glob drops HANDOFFS-archive.md and (3) sees it"
    else
        skip "no pre-\`through\` shard on disk -- the -through- narrowing cannot be exercised"
    fi
else fail "M3 mutation DID NOT APPLY"; fi
rm -f "$M40"

echo "== Test: quality_ratchet.py =="
QR="$STARTER/quality_ratchet.py"
[ -x "$QR" ] && pass "quality_ratchet.py is executable" || fail "quality_ratchet.py not executable"
python3 "$QR" --selftest >/dev/null 2>&1 \
    && pass "quality_ratchet --selftest: every gate observed failing and passing" \
    || fail "quality_ratchet --selftest reported a failing gate"
python3 -c "import json,sys; d=json.load(open('$STARTER/quality-gates.json')); sys.exit(0 if d['gates']==[] else 1)" 2>/dev/null \
    && pass "seed .quality-gates.json parses as JSON and starts empty (plan §8.4)" \
    || fail "seed quality-gates.json is invalid or not empty"
grep -q '"--force" in args and' "$QR" && fail "quality_ratchet.py honours --force" \
    || pass "quality_ratchet.py has no --force escape hatch (it refuses the flag by name)"

# The ratchet through a REAL install: sync a scratch adopter tree, declare one gate, install the
# hook, then try to commit a loosened threshold. Refused without --no-verify; passes with it
# (recorded, not exempt); a tightening passes without it. The seed must survive a re-sync.
P="$(mktemp_project)"
git -C "$P" config user.email t@t; git -C "$P" config user.name t
"$BIN/sync" "$P" --mode=commit --source=local >/dev/null 2>&1
[ -f "$P/quality_ratchet.py" ] && pass "sync distributes quality_ratchet.py" \
    || fail "sync did not distribute quality_ratchet.py"
[ -f "$P/.quality-gates.json" ] && pass "sync seeds .quality-gates.json" \
    || fail "sync did not seed .quality-gates.json"
printf '{"version":1,"gates":[{"name":"floor","direction":"min","threshold":80}]}\n' > "$P/.quality-gates.json"
git -C "$P" add -A >/dev/null 2>&1 && git -C "$P" commit -q -m "declare" >/dev/null 2>&1
(cd "$P" && python3 quality_ratchet.py install-hook >/dev/null 2>&1)
printf '{"version":1,"gates":[{"name":"floor","direction":"min","threshold":70}]}\n' > "$P/.quality-gates.json"
git -C "$P" add .quality-gates.json
git -C "$P" commit -q -m "loosen" >/dev/null 2>&1 \
    && fail "a loosened threshold was committed through the installed hook" \
    || pass "a loosened threshold cannot be committed without --no-verify"
git -C "$P" commit -q --no-verify -m "loosen anyway" >/dev/null 2>&1 \
    && pass "--no-verify bypasses the ratchet (recorded in history, not exempt)" \
    || fail "--no-verify did not bypass the ratchet"
printf '{"version":1,"gates":[{"name":"floor","direction":"min","threshold":85}]}\n' > "$P/.quality-gates.json"
git -C "$P" add .quality-gates.json
git -C "$P" commit -q -m "tighten" >/dev/null 2>&1 \
    && pass "a tightened threshold commits without --no-verify" \
    || fail "a tightened threshold was refused"
printf '{"version":1,"gates":[]}\n' > "$P/.quality-gates.json"
git -C "$P" add .quality-gates.json
git -C "$P" commit -q -m "remove" >/dev/null 2>&1 \
    && fail "removing a declared gate was committed through the hook" \
    || pass "removing a declared gate is refused like a loosening"
git -C "$P" checkout -q HEAD -- .quality-gates.json   # index AND worktree: the refused edit was staged
# The deletion hole (PR #82 review, 2a/4): removing the manifest is refused; a bypassed removal
# does not lock the repo; re-adding it lower than the removed version is still a loosening.
git -C "$P" rm -q .quality-gates.json
git -C "$P" commit -q -m "remove the manifest" >/dev/null 2>&1 \
    && fail "removing .quality-gates.json was committed through the installed hook" \
    || pass "removing .quality-gates.json is refused as the loosest loosening"
git -C "$P" commit -q --no-verify -m "remove anyway" >/dev/null 2>&1
echo x > "$P/unrelated.txt"; git -C "$P" add unrelated.txt
git -C "$P" commit -q -m "unrelated" >/dev/null 2>&1 \
    && pass "a repo that removed its manifest with --no-verify is not locked" \
    || fail "every commit after a bypassed removal is refused (the lockout)"
printf '{"version":1,"gates":[{"name":"floor","direction":"min","threshold":10}]}\n' > "$P/.quality-gates.json"
git -C "$P" add .quality-gates.json
git -C "$P" commit -q -m "re-add lower" >/dev/null 2>&1 \
    && fail "re-adding the manifest lower than the removed one was committed" \
    || pass "re-adding the manifest lower than the removed one is refused"
printf '{"version":1,"gates":[{"name":"floor","direction":"min","threshold":85}]}\n' > "$P/.quality-gates.json"
git -C "$P" add .quality-gates.json
git -C "$P" commit -q -m "re-add as it was" >/dev/null 2>&1 \
    && pass "re-adding the manifest at the removed thresholds passes" \
    || fail "re-adding the manifest at the removed thresholds was refused"
BEFORE="$(md5 -q "$P/.quality-gates.json" 2>/dev/null || md5sum "$P/.quality-gates.json" | cut -d" " -f1)"
"$BIN/sync" "$P" --mode=commit --source=local >/dev/null 2>&1
AFTER="$(md5 -q "$P/.quality-gates.json" 2>/dev/null || md5sum "$P/.quality-gates.json" | cut -d" " -f1)"
[ "$BEFORE" = "$AFTER" ] && pass "re-sync does not clobber an adopter-owned gate manifest" \
    || fail "re-sync overwrote the adopter's .quality-gates.json"
rm -rf "$P"

# This repo dogfoods the ratchet: its own manifest must parse with no defects and declare gates,
# and its ledger hook must chain the ratchet. (--run is NOT invoked here — it runs this script.)
python3 - "$METHODOLOGY" <<'PY' >/dev/null 2>&1 && pass "this repo's .quality-gates.json declares gates with no defects" \
    || fail "this repo's .quality-gates.json is missing, empty, or defective"
import importlib.util, json, sys
root = sys.argv[1]
spec = importlib.util.spec_from_file_location("qr", root + "/starter-kit/quality_ratchet.py")
qr = importlib.util.module_from_spec(spec); spec.loader.exec_module(qr)
cfg = json.load(open(root + "/.quality-gates.json"))
sys.exit(0 if cfg["gates"] and not qr.config_defects(cfg) else 1)
PY
# The chain names the tool through variables since BL-101 P2 (it is found under starter-kit/, under
# methodology/ or at the root), so the old one-line grep for the literal path no longer matches. What
# the assertion means is: the hook runs the ratchet, names the tool, and does it BEFORE the ledger gate
# (the order the label always claimed and the grep never checked). Test 54 runs the chain for real.
HK54="$METHODOLOGY/.githooks/pre-commit"
CHAIN54="$(grep -nF 'python3 "$top/$ratchet" --precommit' "$HK54" | head -1 | cut -d: -f1)"
GATE54="$(grep -n '^staged=\$(git diff --cached' "$HK54" | head -1 | cut -d: -f1)"
[ -n "$CHAIN54" ] && [ -n "$GATE54" ] && [ "$CHAIN54" -lt "$GATE54" ] && grep -q '^rtool=quality_ratchet.py' "$HK54" \
    && pass ".githooks/pre-commit chains the quality ratchet before the ledger gate" \
    || fail ".githooks/pre-commit does not run the ratchet before the ledger gate (chain line [$CHAIN54], gate line [$GATE54])"

# D9: check-handoff's gate-run citation lint, observed silent / failing / passing.
P="$(mktemp -d)"
cat > "$P/HANDOFFS.md" <<'EOF2'
# Handoff Receipts

```handoff
session: S2
date: 2026-09-15
status: complete
self_score: 8
predecessor_score: 7
active_task: did a thing
what_was_done: did it, commit a1b2c3d
next_steps: run bin/x at src/x.py:10 next
key_files: src/x.py:10
gotchas: none known
runtime_smoke: n/a — docs-only
changelog_ref: PR #1
commit: a1b2c3d
```
EOF2
"$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && pass "check-handoff: no manifest, no citation demanded" \
    || fail "check-handoff demanded a gate citation with no manifest present"
printf '{"version":1,"gates":[]}\n' > "$P/.quality-gates.json"
"$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && pass "check-handoff: the empty seed demands no citation" \
    || fail "check-handoff demanded a gate citation for an empty seed"
printf '{"version":1,"gates":[{"name":"t","direction":"max","threshold":0}]}\n' > "$P/.quality-gates.json"
"$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && fail "check-handoff passed a complete receipt that cites no gate run while a gate is declared" \
    || pass "check-handoff: a declared gate with no citation in the newest receipt is a finding"
"$BIN/check-handoff" --all --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && fail "check-handoff --all missed the uncited gate run" \
    || pass "check-handoff --all: the same finding, on the newest receipt only"
sed -i.bak 's|runtime_smoke: n/a — docs-only|runtime_smoke: quality_ratchet: 1/1 pass · 0 fail · 0 unmeasured · results abc123def456 · manifest 0123456789ab|' "$P/HANDOFFS.md"
"$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && pass "check-handoff: a cited gate run satisfies the lint" \
    || fail "check-handoff rejected a receipt that cites its gate run"
# BL-103 repair 3 (S307): a cited run that reads unmeasured gates must NAME them, `unmeasured: <gate>, ...`,
# at least as many as the citation counts. The lint reads the structure of the citation, never its truth.
# Written RED first: the five "must be a finding" rows below passed silently before the lint existed.
U1="quality_ratchet: 17/18 pass · 0 fail · 1 unmeasured · results abc123def456 · manifest 0123456789ab"
U3="quality_ratchet: 15/18 pass · 0 fail · 3 unmeasured · results abc123def456 · manifest 0123456789ab"
set_field() {  # set_field FILE KEY TEXT — the first (newest) receipt's KEY line
    python3 - "$1" "$2" "$3" <<'PY'
import re, sys
p, key, text = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(p, encoding="utf-8").read()
s = re.sub(r"^" + key + r": .*$", lambda m: key + ": " + text, s, count=1, flags=re.M)
open(p, "w", encoding="utf-8").write(s)
PY
}
set_rs() { set_field "$1" runtime_smoke "$2"; }
unm_rc() { set_rs "$P/HANDOFFS.md" "$1"; "$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1; }
# A "must be a finding" row asserts the lint's OWN message and not only a nonzero exit: an exit code also
# passes on a fixture the schema rejects, so a row could pass for the wrong reason (S307 found three that
# would have). The output is captured first: under pipefail `| grep -q` reports the SIGPIPE it causes.
unm_flag() { UNM_OUT="$("$BIN/check-handoff" "$@" 2>&1)"; [[ "$UNM_OUT" == *"the cited gate run reads"* ]]; }
unm_finding() { set_rs "$P/HANDOFFS.md" "$1"; unm_flag --file "$P/HANDOFFS.md"; }
unm_finding "$U1" \
    && pass "check-handoff: a cited run with an unnamed unmeasured gate is a finding" \
    || fail "check-handoff passed a cited run with 1 unmeasured gate that the receipt does not name"
unm_rc "$U1 (unmeasured: tests-sh-passed — by hand: 483 passed)" \
    && pass "check-handoff: one unmeasured gate, named with its by-hand result, satisfies the lint" \
    || fail "check-handoff refused an unmeasured gate that the receipt names"
unm_finding "$U3 (unmeasured: tests-sh-passed, tests-sh-failed — by hand: 483 passed, 0 failed)" \
    && pass "check-handoff: fewer names than the citation counts is a finding" \
    || fail "check-handoff passed 3 unmeasured gates named by 2"
unm_rc "$U3 (unmeasured: \`tests-sh-passed\`, \`tests-sh-failed\`, \`migrate-layout-unit-tests\` — by hand: all 3 run)" \
    && pass "check-handoff: three unmeasured gates, named in backticks, satisfy the lint" \
    || fail "check-handoff refused three named unmeasured gates"
unm_finding "$U1 (unmeasured: — by hand: 483 passed)" \
    && pass "check-handoff: a clause with no gate name is a finding" \
    || fail "check-handoff passed an unmeasured clause that names no gate"
unm_finding "$U3 (unmeasured: tests-sh-passed, tests-sh-failed by hand: 483 passed, 0 failed)" \
    && pass "check-handoff: only comma-separated names count, not the words after them" \
    || fail "check-handoff counted the words after the names as a third gate"
unm_rc "quality_ratchet: 1/1 pass · results abc123def456 · manifest 0123456789ab" \
    && pass "check-handoff: a citation with no unmeasured field is judged on its structure alone" \
    || fail "check-handoff refused a citation that states no unmeasured count"
set_rs "$P/HANDOFFS.md" "$U1"
unm_flag --all --file "$P/HANDOFFS.md" \
    && pass "check-handoff --all: the same finding on the newest receipt" \
    || fail "check-handoff --all missed the unnamed unmeasured gate"
set_rs "$P/HANDOFFS.md" "$U1 (unmeasured: tests-sh-passed — by hand: 483 passed)"
"$BIN/check-handoff" --all --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && pass "check-handoff --all: the named exception satisfies the lint too" \
    || fail "check-handoff --all refused the named unmeasured gate"
# Only the newest receipt is judged: an older one that cites unnamed unmeasured gates stays as written.
{ receipt S13 | sed "s|^runtime_smoke:.*|runtime_smoke: quality_ratchet: 18/18 pass · 0 fail · 0 unmeasured · results abc123def456 · manifest 0123456789ab|"
  receipt S12 | sed "s|^runtime_smoke:.*|runtime_smoke: $U3|"; } > "$P/two.md"
"$BIN/check-handoff" --file "$P/two.md" --all >/dev/null 2>&1 \
    && pass "check-handoff --all: an older receipt that cites unnamed unmeasured gates is not re-judged" \
    || fail "check-handoff --all re-judged an older receipt's citation"
# Round 2 (S307): the behaviours the first mutation round found no test for.
CLEAN1="quality_ratchet: 18/18 pass · 0 fail · 0 unmeasured · results abc123def456 · manifest 0123456789ab"
U12="quality_ratchet: 6/18 pass · 0 fail · 12 unmeasured · results abc123def456 · manifest 0123456789ab"
unm_finding "first run clean: $CLEAN1, then $U1" \
    && pass "check-handoff: every citation is judged, not only the first" \
    || fail "check-handoff judged only the first citation in the receipt"
unm_finding "$U3 (unmeasured: a-gate, b-gate — by hand: ok), then $U1 (unmeasured: c-gate — by hand: ok)" \
    && pass "check-handoff: the most unmeasured in any citation is what the names must answer" \
    || fail "check-handoff took the fewest unmeasured across several citations"
unm_rc "$U3 (unmeasured: tests-sh-passed — by hand: ok) and, rerun, $U1 (unmeasured: a-gate, b-gate, c-gate — by hand: ok)" \
    && pass "check-handoff: the most names in any clause answer the most unmeasured in any citation" \
    || fail "check-handoff took the fewest names across several clauses"
unm_finding "$U1 unmeasured:" \
    && pass "check-handoff: an unmeasured: clause that ends its field names nothing" \
    || fail "check-handoff took the next field's first word for a gate name"
unm_finding "$U12 (unmeasured: tests-sh-passed, tests-sh-failed, migrate-layout-unit-tests — by hand: ok)" \
    && pass "check-handoff: a two-digit unmeasured count is read whole" \
    || fail "check-handoff read 12 unmeasured gates as 1"
unm_rc "$U1 (unmeasured: 2fa-tests — by hand: ok)" \
    && pass "check-handoff: a gate name may start with a digit" \
    || fail "check-handoff refused a gate name that starts with a digit"
set_rs "$P/HANDOFFS.md" "n/a"; set_field "$P/HANDOFFS.md" what_was_done "ran the gates, commit a1b2c3d: $U1"
unm_flag --file "$P/HANDOFFS.md" \
    && pass "check-handoff: a citation in what_was_done is judged like one in runtime_smoke" \
    || fail "check-handoff ignored a citation that sits in what_was_done"
set_field "$P/HANDOFFS.md" what_was_done "ran the gates, commit a1b2c3d: $U1 (unmeasured: tests-sh-passed — by hand: ok)"
"$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && pass "check-handoff: a citation and its clause in what_was_done satisfy the lint" \
    || fail "check-handoff refused a named gate whose citation and clause sit in what_was_done"
set_rs "$P/HANDOFFS.md" "$U1"; set_field "$P/HANDOFFS.md" what_was_done "ran the gates, commit a1b2c3d; unmeasured: tests-sh-passed — by hand: ok"
"$BIN/check-handoff" --file "$P/HANDOFFS.md" >/dev/null 2>&1 \
    && pass "check-handoff: the clause may sit in what_was_done while the citation is in runtime_smoke" \
    || fail "check-handoff looked for the clause in runtime_smoke only"
set_field "$P/HANDOFFS.md" what_was_done "did it, commit a1b2c3d"
sed -i.bak 's|^status: complete|status: pending|' "$P/HANDOFFS.md"
"$BIN/check-handoff" --file "$P/HANDOFFS.md" --allow-pending >/dev/null 2>&1 \
    && pass "check-handoff: a pending receipt is not judged for its citation (the Phase 1B stub)" \
    || fail "check-handoff judged the citation of a pending receipt"
rm -rf "$P"

echo "== Test 41: status and sync recognise a version a merge hid from the default walk (RED-first) =="
# Git's default history walk follows only a merge's TREESAME parent, so a version on the side a merge
# did not keep is never visited: bin/status read it as "locally modified" and bin/sync refused it.
# The fixture is a methodology repo with both shapes, on one tracked file:
#   B: main's own v2, then a merge that takes a side branch's v3a -> v3, hiding v2;
#   A: a side branch's v4side, then a merge that keeps main's v5, hiding v4side.
# Dates are fixed, because the full walk orders by commit date and ties would make it unstable.
# N counts the versions that landed on the checkout's first-parent line, so v1 is 3
# behind (v2, v3, v5), not 5 (every distinct version) or 7 (its position in the full walk).
F=starter-kit/SAFEGUARDS.md
D=SAFEGUARDS.md
T0=1700000000
mh_git() {  # mh_git <seconds after T0> <git args...>
    local t=$((T0 + $1)); shift
    GIT_AUTHOR_DATE="@$t +0000" GIT_COMMITTER_DATE="@$t +0000" \
        git -C "$M" -c user.email=t@t -c user.name=t -c commit.gpgsign=false "$@"
}
mh_fixture() {  # build the fixture in a fresh $M; Test 46 serves the same repo as its source
    M="$(mktemp -d)"
    git -C "$M" init -q -b main
    mkdir -p "$M/bin"
    cp "$BIN/sync" "$BIN/status" "$BIN/_manifest.py" "$BIN/_manifest_reader.py" "$BIN/_seed_paths.py" "$M/bin/"  # sync imports _seed_paths (BL-131 P3)
    python3 -c "import sys; sys.path.insert(0, '$BIN'); import _manifest; print('\n'.join(s for s, _d, _x in _manifest.DISTRIBUTION))" \
        | while read -r src; do mkdir -p "$M/$(dirname "$src")"; cp "$METHODOLOGY/$src" "$M/$src"; done
    printf 'v1\n' > "$M/$F"; git -C "$M" add -A; mh_git 1 commit -qm c1
    git -C "$M" checkout -qb side1
    printf 'v3a\n' > "$M/$F"; mh_git 3 commit -qam s1
    printf 'v3\n' > "$M/$F"; mh_git 4 commit -qam s2
    git -C "$M" checkout -q main
    printf 'v2\n' > "$M/$F"; mh_git 2 commit -qam c2
    mh_git 5 merge -q -X theirs side1 -m mB >/dev/null
    git -C "$M" checkout -qb side2
    printf 'v4side\n' > "$M/$F"; mh_git 6 commit -qam t1
    git -C "$M" checkout -q main
    printf 'v5\n' > "$M/$F"; mh_git 7 commit -qam c3
    mh_git 8 merge -q -s ours side2 -m mA >/dev/null
}
mh_fixture
# Prove the fixture before trusting it: v5 is canonical, and the default walk misses exactly c2 and t1.
N_DEFAULT="$(git -C "$M" log --format=%H -- "$F" | wc -l | tr -d ' ')"
N_FULL="$(git -C "$M" log --full-history --format=%H -- "$F" | wc -l | tr -d ' ')"
N_FP="$(git -C "$M" log --first-parent --format=%H -- "$F" | wc -l | tr -d ' ')"
[ "$(cat "$M/$F")" = "v5" ] && pass "fixture: canonical is v5 after both merges" || fail "fixture: canonical is '$(cat "$M/$F")', not v5"
[ "$N_DEFAULT/$N_FULL/$N_FP" = "4/8/4" ] \
    && pass "fixture: the walks visit 4 (default) / 8 (full history) / 4 (first parent) commits" \
    || fail "fixture: the walks visit $N_DEFAULT/$N_FULL/$N_FP commits, not 4/8/4 -- the merges lack the hiding shape"
P="$(mktemp_project)"
"$M/bin/sync" "$P" --mode=commit --source=local >/dev/null
mh_status() {
    "$M/bin/status" --source=local "$P" \
        | awk -v d="$D" '$2 == d { $1 = $2 = $3 = ""; sub(/^ +/, ""); sub(/ +$/, ""); print }'
}
mh_expect() {  # mh_expect <content> <expected status> <what>
    printf '%s\n' "$1" > "$P/$D"
    local got; got="$(mh_status)"
    [ "$got" = "$2" ] && pass "status: $1 ($3) reads '$2'" || fail "status: $1 ($3) reads '$got', not '$2'"
}
mh_expect v5 "current" "canonical"
mh_expect v2 "2 versions behind" "main's own version, hidden by merge B"
mh_expect v4side "1 version behind" "a side version merge A discarded; no main-line position, so the full walk counts"
mh_expect v3 "1 version behind" "landed by merge B; the side branch's two commits are one main-line version"
mh_expect v1 "3 versions behind" "the root; merged branches' own commits are not main-line versions"
mh_expect v2-local "locally modified" "never in history"
mh_sync() {  # mh_sync <content> <expected rc> <expected content after> <what>
    printf '%s\n' "$1" > "$P/$D"
    "$M/bin/sync" "$P" --source=local >/dev/null 2>&1; local rc=$?
    local after; after="$(cat "$P/$D")"
    [ "$rc/$after" = "$2/$3" ] && pass "sync: $1 ($4) exits $2 and leaves $3" \
        || fail "sync: $1 ($4) exits $rc and leaves $after, not $2 and $3"
}
mh_sync v2 0 v5 "hidden by merge B, upgraded without --force"
mh_sync v4side 0 v5 "hidden by merge A, upgraded without --force"
mh_sync v2-local 2 v2-local "a real local edit is still refused"
rm -rf "$M" "$P"

echo "== Test 42: no producer that reads the real repo is piped into an early-exiting consumer (BL-43, RED-first) =="
# BL-43's population was a LIST of six line numbers, and the list went stale: by S196 none of the
# six pointed at an assertion any more, Test 40 postdated the enumeration, and its seventh site was
# met by accident. This test replaces the list with the DERIVATION, so the population is recomputed
# on every run instead of being remembered.
#
# The defect: `:5` sets `pipefail`, and a consumer that exits at its first match (`grep -q`,
# `grep -m`, `head`, `sed q`) can leave the producer with bytes still to write. The producer then
# takes SIGPIPE and the MATCHED pipeline is scored FAILED. Measured on this machine: a payload of
# 65,519 B survives and 65,582 B does not -- a 65,536 B pipe -- and whether it fires depends on
# where the pattern sits in the output, which is not a property any assertion here is about.
# Both directions are wrong, and one is silent: on `&& pass || fail` the suite goes noisily red,
# but on `&& fail || pass` (or an `if` whose `then` arm fails) a real defect reads GREEN.
#
# The criterion is the producer's SIZE BOUND, not its current size: a producer read from a fixture
# is bounded by that fixture, while one read from the real repository grows with the ledgers and
# the report. So the scanner flags a status-consuming, early-exiting pipeline whose producer
# variable was last assigned from anything reaching $METHODOLOGY. A capture is not flagged --
# `VAR="$(... | head -1)"` uses stdout, which SIGPIPE cannot corrupt, only the status it discards.
# NOTE for a future fix: a here-string cures the HEAD of a pipeline. In a longer chain
# (`... | grep X | grep -q Y`) the middle stage can still be signalled, so such a site needs the
# early-exiting consumer removed, not just its producer rewritten.
SCAN42="$(mktemp)"
cat > "$SCAN42" <<'PY42'
import re, sys
EARLY = re.compile(r'\|\s*(?:grep\b[^|]*?-[A-Za-z]*q[A-Za-z]*(?=\s|$)|grep\b[^|]*?-m\s*\d|head\b|sed\b[^|]*\bq\b)')
PROD  = re.compile(r'(?:echo|printf)\s+(?:\S+\s+)?"\$\{?([A-Za-z_][A-Za-z0-9_]*)\}?"\s*\|')
ASSIGN = re.compile(r'^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$')
ROOTS = {"METHODOLOGY"}
real, findings = {}, []
for n, ln in enumerate(open(sys.argv[1], encoding="utf-8"), 1):
    s = ln.rstrip("\n")
    if s.lstrip().startswith("#"):
        continue
    m = ASSIGN.match(s)
    if m:
        refs = set(re.findall(r'\$\{?([A-Za-z_][A-Za-z0-9_]*)\}?', m.group(2)))
        real[m.group(1)] = bool(refs & (ROOTS | {k for k, v in real.items() if v}))
    if not EARLY.search(s):
        continue
    pm = PROD.search(s)
    if not pm or not real.get(pm.group(1)):
        continue
    before = s[:pm.start()]
    if before.count("$(") > before.count(")"):
        continue
    if re.match(r'^\s*[A-Za-z_][A-Za-z0-9_]*=\s*"?\$\(', s):
        continue
    findings.append((n, pm.group(1)))
for n, v in findings:
    print("BL43-SITE %d $%s" % (n, v))
print("BL43-TOTAL %d" % len(findings))
PY42

# (1) the live suite: the derived population must be EMPTY.
SITES42="$(python3 "$SCAN42" "$BIN/tests.sh")"
TOTAL42="$(grep -oE 'BL43-TOTAL [0-9]+' <<< "$SITES42" | awk '{print $2}')"
[ "$TOTAL42" = "0" ] && pass "no real-repo producer is piped into an early-exiting consumer" \
    || fail "BL-43 site(s) present: $SITES42"

# (2) THE SCANNER, PROVEN TO FIRE. A detector no input can trip is a comment. Revert one fixed
# site on a COPY -- never the live file -- and the scanner must name that line and no other.
M42="$(mktemp)"
# The replacement is BUILT BY CONCATENATION on purpose: spelled out whole, this very line
# would itself be a producer piped into `grep -q`, and the scanner -- which reads this file --
# would report its own control string as a site. It did, on this test's first run.
if mutate "$BIN/tests.sh" "$M42" 's.replace("grep -qF \"docs/archive/HANDOFFS-archive.md (archived)\" <<< \"$OUT_M3_40\"", "echo \"$OUT_M3_40\"" + " | grep -qF \"docs/archive/HANDOFFS-archive.md (archived)\"", 1)'; then
    MUT42="$(python3 "$SCAN42" "$M42")"
    MUTTOTAL42="$(grep -oE 'BL43-TOTAL [0-9]+' <<< "$MUT42" | awk '{print $2}')"
    MUTLINE42="$(grep -oE 'BL43-SITE [0-9]+ \$OUT_M3_40' <<< "$MUT42" | awk '{print $2}')"
    EXPECT42="$(grep -n 'HANDOFFS-archive.md (archived)" <<< "\$OUT_M3_40"' "$BIN/tests.sh" | cut -d: -f1)"
    [ "$MUTTOTAL42" = "1" ] && [ -n "$MUTLINE42" ] && [ "$MUTLINE42" = "$EXPECT42" ] \
        && pass "the scanner fires on a reverted site, and names it ($MUTLINE42)" \
        || fail "scanner control: expected 1 site at line $EXPECT42, got: $MUT42"
else
    fail "scanner control mutation DID NOT APPLY -- the reverted form no longer matches"
fi
rm -f "$SCAN42" "$M42"

echo "== Test 43: the ledger hook's own selftest, and the marker list it gates on (BL-76, RED-first) =="
# A git hook is the one gate no other gate watches, and it fails OPEN: when it exits 0 too
# early, every commit sails through and nothing anywhere goes red. BL-76 was exactly that --
# git LEAVES .git/REBASE_HEAD behind when a rebase that STOPPED completes, the hook read it as
# "rebase in progress", and both gates it chains were off here for five weeks and 69 commits.
#
# (1) THE SHIPPED HOOK'S SELFTEST PASSES. It is also a declared gate (.quality-gates.json
# pre-commit-selftest); run here too so the suite names it rather than only the ratchet.
OUT43="$("$METHODOLOGY/.githooks/pre-commit" --selftest 2>&1)"; RC43=$?
[ "$RC43" = "0" ] && pass ".githooks/pre-commit --selftest passes" \
    || fail ".githooks/pre-commit --selftest exited $RC43: $OUT43"
grep -qE '^pre-commit selftest: OK \([0-9]+ checks\)$' <<< "$OUT43" \
    && pass "the selftest reports its own check count" \
    || fail "the selftest printed no OK summary line: $OUT43"

# (2) THE MARKER LIST, READ FROM THE LOOP LINE AND NOT FROM THE FILE. The fix's comment names
# REBASE_HEAD a dozen times to explain why it is gone, and the selftest plants it by name, so a
# bare `grep REBASE_HEAD .githooks/pre-commit` matches the explanation and reports the bug cured
# when it is not. Anchor on the `for marker in` line itself. Each name is asserted on its own
# rather than against one sorted string, which compares locale order instead of membership.
LOOP43="$(grep -E '^for marker in ' "$METHODOLOGY/.githooks/pre-commit")"
if [ -z "$LOOP43" ]; then
    skip "the marker loop line was not found — (2) could not be built"
    skip "the marker loop line was not found — MERGE_HEAD membership"
    skip "the marker loop line was not found — CHERRY_PICK_HEAD membership"
    skip "the marker loop line was not found — rebase-merge membership"
    skip "the marker loop line was not found — rebase-apply membership"
else
    grep -qv 'REBASE_HEAD' <<< "$LOOP43" \
        && pass "the marker loop does not gate on REBASE_HEAD (BL-76)" \
        || fail "REBASE_HEAD is back in the marker loop: $LOOP43"
    # The LAST marker is followed by `;`, not a space, so a naive " $M " test reports the
    # final name missing and the assertion fails on a correct file. Measured, not guessed.
    for M43 in MERGE_HEAD CHERRY_PICK_HEAD rebase-merge rebase-apply; do
        grep -qE "[[:space:]]$M43([[:space:]]|;)" <<< "$LOOP43" \
            && pass "the marker loop still skips a genuine $M43" \
            || fail "$M43 dropped from the marker loop: $LOOP43"
    done
fi

# (3) THE SELFTEST, PROVEN TO FAIL. A selftest that no mutation can turn red is a comment with
# an exit code. Put REBASE_HEAD back on a COPY -- never the live hook -- and it must go red on
# the BL-76 assertion specifically, while the four in-progress assertions stay green: the cheap
# fix over-corrects, and a control that only counted failures could not tell the two apart.
M43F="$(mktemp)"
if mutate "$METHODOLOGY/.githooks/pre-commit" "$M43F" 's.replace("for marker in MERGE_HEAD CHERRY_PICK_HEAD", "for marker in MERGE_HEAD REBASE_HEAD CHERRY_PICK_HEAD", 1)'; then
    chmod +x "$M43F"
    MUTOUT43="$("$M43F" --selftest 2>&1)"; MUTRC43=$?
    MUTFAILS43="$(grep -c '  FAIL:' <<< "$MUTOUT43")"
    [ "$MUTRC43" != "0" ] && [ "$MUTFAILS43" = "1" ] \
        && pass "restoring REBASE_HEAD turns the selftest red, on exactly one assertion" \
        || fail "selftest control: expected exit!=0 with 1 FAIL, got rc=$MUTRC43 fails=$MUTFAILS43"
    grep -qF 'FAIL: stale REBASE_HEAD' <<< "$MUTOUT43" \
        && pass "the red assertion is the BL-76 one, named" \
        || fail "selftest control: the failing assertion was not the BL-76 one: $MUTOUT43"
    grep -qF 'PASS: stopped rebase (REBASE_HEAD + rebase-merge) -> skipped' <<< "$MUTOUT43" \
        && pass "a genuinely in-progress rebase is still skipped under the mutant" \
        || fail "selftest control: the in-progress assertion did not survive the mutation"
else
    fail "selftest control mutation DID NOT APPLY -- the marker loop no longer matches"
fi
rm -f "$M43F"

echo "== Test 44: check-overhead — one line, both units, write-free (BL-91 P1, shape A, RED-first) =="
# D1 was ratified as SHAPE A -- report better, GATE NOTHING (docs/planning/overhead-ratchet-plan.md
# §6, operator, 2026-09-28). So bin/check-overhead is a PRINTER, and three things follow that this
# test encodes rather than assumes: exit 0 NEVER means "within budget" (it means "measured"); there
# is no .quality-gates.json entry behind it (§7 P2 is out of scope, not deferred); and the tool must
# WRITE NOTHING -- §8 F6 is why that is asserted here instead of trusted, since the instrument it
# agrees with, starter-kit/context_budget.py, appends to a TRACKED history file when the measurement
# moves. The control run below is fenced by a snapshot/restore for exactly that reason.
CO="$METHODOLOGY/bin/check-overhead"
HIST44="$METHODOLOGY/.context-budget-history.jsonl"

# snapshot_delta BEFORE AFTER -- the lines that differ between two `git status --porcelain`
# snapshots, one "< before" / "> after" item each, joined with ";". Empty when they are equal. A
# failure message that prints both snapshots whole leaves you diffing them by eye on a busy tree;
# this names the paths that moved (BL-92). Blank lines are dropped so an empty snapshot is empty.
snapshot_delta() {
    { diff <(printf '%s\n' "$1" | sed '/^$/d') <(printf '%s\n' "$2" | sed '/^$/d') || true; } \
        | { grep '^[<>]' || true; } | paste -sd ';' -
}

# build_overhead_fixture DIR -- the throwaway git repository (1b) asserts in: a COPY of the printer,
# this repository's .context-budget.json, every read-set file that config names, and the history
# file, all committed. Non-zero when any of it cannot be copied or committed, so the caller fails
# loudly instead of asserting over an empty tree.
build_overhead_fixture() {
    local fix="$1"
    mkdir -p "$fix/bin" \
        && cp "$CO" "$fix/bin/check-overhead" && chmod +x "$fix/bin/check-overhead" \
        && cp "$METHODOLOGY/.context-budget.json" "$fix/.context-budget.json" \
        || return 1
    # The history file is a stand-in when the repository has none: (1b) only needs a file to hash.
    if [ -f "$HIST44" ]; then cp "$HIST44" "$fix/.context-budget-history.jsonl" || return 1
    else : > "$fix/.context-budget-history.jsonl" || return 1
    fi
    python3 - "$METHODOLOGY" "$fix" <<'PY' || return 1
import json, os, shutil, sys
src, fix = sys.argv[1], sys.argv[2]
with open(os.path.join(src, ".context-budget.json"), encoding="utf-8") as fh:
    cfg = json.load(fh)
for spec in cfg.get("files", []):
    if spec.get("class") != "read-set":
        continue
    dst = os.path.join(fix, spec["path"])
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copyfile(os.path.join(src, spec["path"]), dst)
PY
    git -C "$fix" init -q && git -C "$fix" add -A \
        && git -C "$fix" -c user.email=t@t -c user.name=t commit -q -m fixture
}

# fixture_writes FIX PRINTER -- run PRINTER twice from inside FIX and print what moved in FIX: the
# snapshot_delta of `git status --porcelain`, plus a note when the history file's hash moved or the
# file is gone. Empty means the printer wrote nothing. The real assertion AND every kill control go
# through this one function, so a control proves that the assertion's own wiring can fail, not only
# that git can see a write.
fixture_writes() {
    local fix="$1" printer="$2" hist="$1/.context-budget-history.jsonl" pa pb ha hb d
    pa="$(git -C "$fix" status --porcelain)"
    ha="$(shasum "$hist" 2>/dev/null | awk '{print $1}')"
    (cd "$fix" && python3 "$printer" >/dev/null 2>&1)
    (cd "$fix" && python3 "$printer" >/dev/null 2>&1)
    pb="$(git -C "$fix" status --porcelain)"
    hb="$(shasum "$hist" 2>/dev/null | awk '{print $1}')"
    d="$(snapshot_delta "$pa" "$pb")"
    [ -n "$ha" ] || d="${d:+$d;}history file missing before the runs"
    [ "$ha" = "$hb" ] || d="${d:+$d;}history hash ${ha:-none} -> ${hb:-none}"
    printf '%s' "$d"
}

if [ ! -x "$CO" ]; then
    fail "bin/check-overhead exists and is executable (RED-first: this is the assertion that was red before the tool existed)"
else
    pass "bin/check-overhead exists and is executable"

    # (1) EXIT CODES AND DETERMINISM, on the live tree. Nothing is measured about the repository
    # around these two runs: (1b) says why the no-write assertion no longer reads it.
    OUT44A="$("$CO" 2>/dev/null)"; RC44A=$?
    OUT44B="$("$CO" 2>/dev/null)"; RC44B=$?

    [ "$RC44A" = "0" ] && [ "$RC44B" = "0" ] \
        && pass "check-overhead exits 0 on a measurable tree (both runs)" \
        || fail "check-overhead exit codes: first=$RC44A second=$RC44B (expected 0, 0)"
    [ "$OUT44A" = "$OUT44B" ] \
        && pass "two runs on a still tree print byte-identical output" \
        || fail "check-overhead is not deterministic: [$OUT44A] vs [$OUT44B]"

    # (1b) THE NO-WRITE ASSERTION, in a FIXTURE tree and not around the live repository (BL-92).
    # It used to compare `git status --porcelain` of the WHOLE live repository before and after
    # the two runs above, which made it the one assertion in the suite that unrelated churn anywhere
    # in the tree could turn red, with a message that printed both snapshots and named no path. It
    # went red once in five runs at 5d6fbe4 under quality_ratchet.py --run, and the failing
    # assertion was never identified. A printer that only reads cannot be what changed the live
    # tree, so the property is asserted where nothing else writes: a throwaway git repository
    # holding a COPY of the printer (so a write beside the script is seen too), this repository's
    # .context-budget.json, its read-set files and its history file. A failure now names the paths
    # that moved (snapshot_delta), and the three kill controls, which go through the same
    # fixture_writes as the assertion, prove it CAN fail -- which a no-write assertion never shows
    # on its own, because the printer does not write.
    FIX44="$(mktemp -d)"
    if build_overhead_fixture "$FIX44"; then
        FCO44="$FIX44/bin/check-overhead"

        # Vacuity guard: a printer that failed before measuring also "wrote nothing".
        FOUT44="$(cd "$FIX44" && "$FCO44" 2>/dev/null)"; FRC44=$?
        [ "$FRC44" = "0" ] && [ "${FOUT44#read-set: }" != "$FOUT44" ] \
            && pass "the fixture's printer copy measured the read-set (exit 0, a read-set line)" \
            || fail "the fixture's printer did not measure: exit $FRC44, output [$FOUT44] -- the no-write assertion below would be vacuous"

        FDR44="$(fixture_writes "$FIX44" "$FCO44")"
        [ -z "$FDR44" ] \
            && pass "two fixture runs change no file and append nothing to .context-budget-history.jsonl" \
            || fail "check-overhead wrote in the fixture: $FDR44"

        # snapshot_delta itself: equal snapshots give nothing, and one moved path among unchanged
        # ones gives that path and only that path.
        SDX44=" M kept.md"$'\n'"?? kept.txt"
        # Defined first, because an undefined function prints nothing and "prints nothing" is the
        # very answer this assertion accepts.
        declare -F snapshot_delta >/dev/null && [ -z "$(snapshot_delta "$SDX44" "$SDX44")" ] \
            && pass "snapshot_delta of equal snapshots is empty" \
            || fail "snapshot_delta of equal snapshots was not empty (or is undefined): [$(snapshot_delta "$SDX44" "$SDX44")]"
        SDD44="$(snapshot_delta "$SDX44" "$SDX44"$'\n'"?? moved.txt")"
        [ "$SDD44" = "> ?? moved.txt" ] \
            && pass "snapshot_delta names the one path that moved and none of the unchanged ones" \
            || fail "snapshot_delta of one added path read [$SDD44], expected [> ?? moved.txt]"
        # An EMPTY snapshot is the clean tree, and is the case the flake itself produced
        # (before=[?? churn.tmp] after=[]): neither direction may leave a blank item behind.
        SDE44="$(snapshot_delta "" "?? moved.txt")|$(snapshot_delta "?? gone.txt" "")"
        [ "$SDE44" = "> ?? moved.txt|< ?? gone.txt" ] \
            && pass "snapshot_delta reads a path appearing in, and one leaving, a clean tree" \
            || fail "snapshot_delta against an empty snapshot read [$SDE44], expected [> ?? moved.txt|< ?? gone.txt]"

        # Kill controls: COPIES of the printer that write, run through the same fixture_writes the
        # assertion above used. One writes a stray file at the fixture's root, one appends to the
        # history file, and one writes BESIDE itself -- which is why the real run uses a copy of
        # the printer inside the fixture rather than the live file. The beside-mutant sits in the
        # fixture's bin/, and fixture_writes takes its baseline after it is placed, so only the
        # stray file it writes next to itself moves the snapshot.
        MW44="$(mktemp)"; MH44="$(mktemp)"; MB44="$FIX44/bin/mutant-check-overhead"
        if mutate "$CO" "$MW44" 's.replace("    print(\"{cls}", "    open(os.path.join(root, \"stray-write.txt\"), \"w\").write(\"x\")\n    print(\"{cls}", 1)'; then
            FDW44="$(fixture_writes "$FIX44" "$MW44")"
            grep -qF -- "stray-write.txt" <<< "$FDW44" \
                && pass "kill control: a printer that writes a file is seen, and the delta names it" \
                || fail "kill control: a stray write was not named: delta [$FDW44]"
            rm -f "$FIX44/stray-write.txt"
        else
            fail "kill control mutation DID NOT APPLY -- the printer's final print is no longer a single statement"
        fi
        if mutate "$CO" "$MH44" 's.replace("    print(\"{cls}", "    open(os.path.join(root, \".context-budget-history.jsonl\"), \"a\").write(\"x\")\n    print(\"{cls}", 1)'; then
            FDH44="$(fixture_writes "$FIX44" "$MH44")"
            grep -qF -- "history hash" <<< "$FDH44" \
                && pass "kill control: a printer that appends to the history file moves its hash, and the delta says so" \
                || fail "kill control: an appended history line was not reported: delta [$FDH44]"
            git -C "$FIX44" checkout -q -- .context-budget-history.jsonl
        else
            fail "kill control mutation DID NOT APPLY -- the printer's final print is no longer a single statement"
        fi
        if mutate "$CO" "$MB44" 's.replace("    print(\"{cls}", "    open(os.path.join(os.path.dirname(os.path.abspath(__file__)), \"stray-beside.txt\"), \"w\").write(\"x\")\n    print(\"{cls}", 1)'; then
            FDB44="$(fixture_writes "$FIX44" "$MB44")"
            grep -qF -- "stray-beside.txt" <<< "$FDB44" \
                && pass "kill control: a write beside the script lands in the fixture, and the delta names it" \
                || fail "kill control: a write beside the script was not named: delta [$FDB44]"
        else
            fail "kill control mutation DID NOT APPLY -- the printer's final print is no longer a single statement"
        fi
        rm -f "$MW44" "$MH44"
    else
        fail "the no-write fixture could not be built -- the no-write assertion did not run"
    fi
    rm -rf "$FIX44"

    # (2) EXACTLY ONE LINE. wc -l counts terminators, so a single terminated line reads 1 and an
    # unterminated one reads 0; both are accepted, two lines are not.
    NL44="$(printf '%s' "$OUT44A" | grep -c '' 2>/dev/null || true)"
    [ "$NL44" = "1" ] \
        && pass "check-overhead prints exactly one line" \
        || fail "check-overhead printed $NL44 lines, expected 1: [$OUT44A]"

    # (3) AGREEMENT WITH THE INSTRUMENT, both units. The control is starter-kit/context_budget.py
    # --json: bytes from its read-set class total, tokens as the SUM of its per-file token figures
    # for that class -- summed, not derived from the total, because density is per file
    # (context_budget.py:99 file_density) and a single division would silently invent a number the
    # tool never reports. The control is the writer, so snapshot and restore around it.
    HSNAP44="$(mktemp)"
    [ -f "$HIST44" ] && cp "$HIST44" "$HSNAP44"
    CTL44="$(cd "$METHODOLOGY" && python3 starter-kit/context_budget.py --json 2>/dev/null | python3 -c '
import json, sys
d = json.load(sys.stdin)
tot = [c for c in d.get("class_totals", []) if c.get("class") == "read-set"]
fs  = [f for f in d.get("files", []) if f.get("class") == "read-set" and "tokens" in f]
print("%d %d" % (tot[0]["bytes"], sum(f["tokens"] for f in fs)) if tot and fs else "NONE NONE")
' 2>/dev/null)"
    [ -f "$HSNAP44" ] && cp "$HSNAP44" "$HIST44"
    rm -f "$HSNAP44"
    CTLB44="${CTL44%% *}"; CTLT44="${CTL44##* }"

    # The parse is in python so the assertion does not depend on grep's unicode handling or on a
    # locale's thousands separator.
    GOT44="$(printf '%s' "$OUT44A" | python3 -c '
import re, sys
line = sys.stdin.read()
b = re.search(r"([0-9][0-9,]*) B", line)
t = re.search(r"([0-9][0-9,]*) tok", line)
print("%s %s" % (b.group(1).replace(",", "") if b else "NONE",
                 t.group(1).replace(",", "") if t else "NONE"))
' 2>/dev/null)"
    GOTB44="${GOT44%% *}"; GOTT44="${GOT44##* }"

    [ "$CTLB44" != "NONE" ] && [ "$CTLB44" != "" ] \
        && pass "the control produced a read-set byte total ($CTLB44 B)" \
        || fail "the control produced no read-set byte total -- the equality assertions below would be vacuous"
    [ "$GOTB44" = "$CTLB44" ] \
        && pass "the printed byte figure equals context_budget.py's read-set class total ($CTLB44 B)" \
        || fail "byte figure disagrees with the instrument: printed=$GOTB44 control=$CTLB44"
    [ "$GOTT44" = "$CTLT44" ] \
        && pass "the printed token figure equals the sum of its per-file token figures ($CTLT44 tok)" \
        || fail "token figure disagrees with the instrument: printed=$GOTT44 control=$CTLT44"

    # (4) UNKNOWN ARGUMENTS ARE REFUSED, not ignored. BL-75: context_budget.py ignored them, so
    # every cited "--status" run was the default measurement -- and that misreading reached a PR
    # comment to the maintainer. A printer that silently accepts --gate would be the same defect.
    BAD44="$("$CO" --gate 2>&1)"; BADRC44=$?
    [ "$BADRC44" != "0" ] \
        && pass "an unknown argument is refused with a non-zero exit ($BADRC44)" \
        || fail "check-overhead ignored --gate and exited 0: [$BAD44]"
    grep -qF -- "--gate" <<< "$BAD44" \
        && pass "the refusal names the argument it refused" \
        || fail "the refusal does not name --gate: [$BAD44]"

    # (5) THE KILL CONTROL. An equality assertion whose operands come from the same place cannot
    # fail, so prove this one can: flip the class the printer measures on a COPY, never the live
    # tool, and the byte figure must stop matching the control while the tool still prints its one
    # line and exits 0 (it is a different, valid measurement -- the assertion, not the tool, is
    # what the mutant is meant to break).
    M44F="$(mktemp)"
    if mutate "$CO" "$M44F" 's.replace("CLASS = \"read-set\"", "CLASS = \"resident\"", 1)'; then
        chmod +x "$M44F"
        MUT44="$(python3 "$M44F" 2>/dev/null)"; MUTRC44=$?
        MUTB44="$(printf '%s' "$MUT44" | python3 -c '
import re, sys
m = re.search(r"([0-9][0-9,]*) B", sys.stdin.read())
print(m.group(1).replace(",", "") if m else "NONE")
' 2>/dev/null)"
        [ "$MUTRC44" = "0" ] && [ "$MUTB44" != "NONE" ] && [ "$MUTB44" != "$CTLB44" ] \
            && pass "measuring a different class breaks the equality, so the equality can fail" \
            || fail "kill control: mutant rc=$MUTRC44 bytes=$MUTB44 vs control=$CTLB44 -- the assertion may be unkillable"
    else
        fail "kill control mutation DID NOT APPLY -- the class constant is no longer a single literal named CLASS"
    fi
    rm -f "$M44F"
fi

echo "== Test 45: no early-exiting consumer decides a fail arm and none reads an echo or printf, so a flake cannot misread a pipeline (BL-97, BL-133, RED-first) =="
# `:5` sets `pipefail`. A consumer that exits at its first match (`grep -q`, `grep -m`, `head`,
# `sed q`) can leave its producer with bytes still to write; the producer takes SIGPIPE and the
# MATCHED pipeline is scored FAILED. Measured at 1.5 KB: `echo "$(cat f)" | grep -q PAT` failed
# 10 of 3,000 runs, `grep -q PAT <<< "$(cat f)"` 0 of 3,000 (BL-97). Which way the flake points is
# decided by the ARM the pipeline guards: on `&& pass || fail` it is a loud false red, but on
# `&& fail || pass` (or an `if` whose THEN arm fails) it turns "pattern found, so fail" into
# "pipeline failed, so pass" -- a real defect reads green and nothing anywhere goes red. Test 42
# (BL-43) derives only the producers read from the real repo; this derives the ARM, whatever the
# producer. Rule A: an early-exiting consumer ahead of `&& fail`. Rule B: one in the condition of
# an `if` whose then-arm calls `fail`.
#
# A SECOND, DETERMINISTIC form of the same hole needs no flake: when the producer is a COMMAND
# that exits non-zero exactly when its output names the pattern (`check-handoff ... | grep -q
# S13`), `pipefail` makes the pipeline's status the producer's, the `if` reads false, and the
# then-arm is unreachable. N3 and N6 above were both that. The cure is to CAPTURE the output and
# read the capture (`OUT="$(cmd 2>&1)"; grep -q PAT <<< "$OUT"`), which is also what a producer
# at the head of a pipeline wants. A longer chain (`... | grep -v X | grep -q Y`) is not cured
# by a here-string, because the middle stage can still be signalled: its consumer must stop
# exiting early (`grep Y >/dev/null`). Not covered, and none exists today (measured): a NEGATED
# pipeline (`! ... | grep -q P && pass || fail`), whose flake also reads as a pass.
#
# Rule C (BL-133): the ARM is not the only thing that matters. On `&& pass || fail` the flake
# is a loud false red, and a gate run that reads one costs 25 to 46 minutes to repeat. BL-133
# measured the cause on `echo "$OUT" | grep -q PAT` under `pipefail`: `grep -q` quits at its
# first match, the kernel hands a reader that is already waiting a large write in PIECES, and
# `echo` is killed (SIGPIPE, status 141) while it still has bytes to write; one line of 2,186
# bytes is split as well as many, and the rate is ambient (0.003% to 2.3% of pipelines in one
# hour, by machine load). So Rule C flags every early-exiting consumer whose IMMEDIATE producer
# is `echo` or `printf`, whatever arm it guards, and the cure is the here-string the converted
# sites already use (`grep -q PAT <<< "$VAR"`: the shell writes the text before `grep` runs, so
# there is nothing to kill). Not covered, by decision: a producer that is a COMMAND (its cure
# is to capture its output first, which changes its exit status's meaning) and a longer chain
# (`echo "$A" | grep X | grep -q Y`: the middle stage is the one signalled); the fixtures below
# state both as unflagged on purpose.
#
# The scanner reads whole logical lines (backslash continuations joined), skips comments and
# heredoc bodies (so its own fixtures and this very source are not scanned), and ignores a
# pipe inside quotes or `$( )` -- a capture uses stdout, which SIGPIPE cannot corrupt.
SCAN45="$(mktemp)"
cat > "$SCAN45" <<'PY45'
import re, sys
EARLY = re.compile(r'(?<!\|)\|\s*(?:grep\b[^|]*?-[A-Za-z]*q[A-Za-z]*(?=\s|$)|grep\b[^|]*?-m\s*\d|head\b|sed\b[^|]*\bq\b)')
HEREDOC = re.compile(r"(?<!<)<<(?!<)-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1")
FAILCALL = re.compile(r'(?:^|[\s;{(&|])fail\s+["\']')
def outside(s):
    mask, stack, i, n = [False] * len(s), ['top'], 0, len(s)
    while i < n:
        c, ctx = s[i], stack[-1]
        if ctx == 'sq':
            if c == "'": stack.pop()
        elif c == '\\' and i + 1 < n:
            i += 2; continue
        elif c == "'" and ctx != 'dq': stack.append('sq')
        elif c == '"':
            if ctx == 'dq': stack.pop()
            else: stack.append('dq')
        elif c == '$' and s.startswith('$(', i):
            stack.append('subst'); i += 2; continue
        elif c == ')' and ctx == 'subst': stack.pop()
        elif ctx == 'top': mask[i] = True
        i += 1
    return mask
def early_before(s, mask, end):
    return any(mask[m.start()] for m in EARLY.finditer(s, 0, end))
lines = open(sys.argv[1], encoding="utf-8").read().split("\n")
logical, i = [], 0
while i < len(lines):
    start, buf = i + 1, lines[i]
    while buf.endswith("\\") and i + 1 < len(lines):
        i += 1; buf = buf[:-1] + " " + lines[i].lstrip()
    logical.append((start, buf)); i += 1
    m = HEREDOC.search(buf)
    if m:
        while i < len(lines) and lines[i].strip() != m.group(2): i += 1
        i += 1
found = []
for k, (n, s) in enumerate(logical):
    st = s.strip()
    if st.startswith("#") or re.match(r'(elif|while|until)\b', st): continue
    mask = outside(s)
    if re.match(r'if\b', st):
        t = next((m for m in re.finditer(r';\s*then\b', s) if mask[m.start()]), None)
        if t is None: t = re.search(r'\bthen\b', s)
        cond_end = t.start() if t else len(s)
        if not early_before(s, mask, cond_end): continue
        first = s[t.end():] if t else ""
        block, depth = [first], 1
        if re.search(r';\s*fi\b', first): depth = 0
        for _, nxt in (logical[k + 1:] if depth else []):
            ns = nxt.strip()
            if re.match(r'if\b', ns): depth += 1
            if re.search(r'(^|;\s*)fi\b', ns):
                depth -= 1
                if depth == 0: break
            block.append(nxt)
        arms = "\n".join(block)
        e = re.search(r'(?:^|[;\s])else\b', arms)
        then_arm = arms[:e.start()] if e else arms
        if FAILCALL.search(then_arm): found.append((n, "if-then-fail"))
        continue
    for m in re.finditer(r'&&\s*fail\b', s):
        if mask[m.start()] and early_before(s, mask, m.start()):
            found.append((n, "and-fail")); break
# Rule C (BL-133). Walk back from an early-exiting consumer's pipe to the previous top-level
# separator; the text between is its immediate producer. An `echo` or `printf` there (past any
# `if`, `while`, `then` or `!`) is a site, in any arm. A producer further back is not: in
# `echo "$A" | grep X | grep -q Y` the producer of `grep -q` is `grep X`.
def text_pipe(s, mask):
    for m in EARLY.finditer(s):
        if not mask[m.start()]: continue
        i = m.start() - 1
        while i >= 0 and not (mask[i] and s[i] in '|;&({'): i -= 1
        stage = s[i + 1:m.start()].strip()
        while True:
            t = re.sub(r'^(?:then|do|else|if|elif|while|until|!)\s+', '', stage)
            if t == stage: break
            stage = t
        if re.match(r'(?:echo|printf)\b', stage): return True
    return False
flagged = dict(found)
for n, s in logical:
    if s.strip().startswith("#"): continue
    if text_pipe(s, outside(s)): flagged.setdefault(n, "text-pipe")
for n in sorted(flagged): print("FLAKE-SITE %d %s" % (n, flagged[n]))
print("FLAKE-TOTAL %d" % len(flagged))
PY45

# (1) the live suite: the derived population must be EMPTY.
SITES45="$(python3 "$SCAN45" "$BIN/tests.sh")"
TOTAL45="$(grep -oE 'FLAKE-TOTAL [0-9]+' <<< "$SITES45" | awk '{print $2}')"
[ "$TOTAL45" = "0" ] && pass "no early-exiting consumer decides a fail arm or reads an echo or printf in bin/tests.sh" \
    || fail "flake site(s) present in bin/tests.sh (BL-97 arm, BL-133 echo or printf): $SITES45"

# (2) THE SCANNER, PROVEN TO FIRE AND TO HOLD ITS FIRE. A detector no input can trip is a comment,
# and one that trips on everything is noise. Each fixture line that must be flagged ends in the
# marker FLAGGED; the scanner must name exactly those lines. Passing unflagged: the converted
# forms, a capture, a quoted pipe and a comment, and the two forms Rule C leaves out on purpose
# (a command producer, a longer chain).
FIX45="$(mktemp)"
cat > "$FIX45" <<'FIX45'
echo "$A" | grep -q "x" && fail "m" || pass "m"                    # FLAGGED
printf '%s\n' "$A" | grep -qiE 'x|y' && fail "m" || pass "m"       # FLAGGED
"$B" "$P" | grep "a" | grep -v '^n' | grep -q "b" && fail "m"      # FLAGGED
echo "$A" | head -1 | grep -qx "x" && fail "m" || pass "m"          # FLAGGED
echo "$A" | sed '/x/q' >/dev/null && fail "m" || pass "m"           # FLAGGED
if echo "$A" | grep -q "x"; then fail "m"; else pass "m"; fi        # FLAGGED
if "$B" --file "$F" 2>&1 | grep -q 'S13'; then                      # FLAGGED
    fail "m"
else
    pass "m"
fi
echo "$A" | grep -q "x" && pass "m" || fail "m"                     # FLAGGED
if echo "$A" | grep -q "x"; then pass "m"; else fail "m"; fi        # FLAGGED
if ! echo "$A" | grep -q "x"; then pass "m"; else fail "m"; fi      # FLAGGED
while echo "$A" | grep -q "x"; do A="${A#?}"; done                  # FLAGGED
[ "$RC" = "1" ] && printf '%s\n' "$A" | grep -qxF "x" && pass "m"   # FLAGGED
echo "$(fn)" | grep -q "x" && pass "m" || fail "m"                  # FLAGGED
grep -q "x" <<< "$A" && fail "m" || pass "m"
OUTC="$("$B" --file "$F" 2>&1)"; grep -q "x" <<< "$OUTC" && fail "m" || pass "m"
echo "$A" | grep "x" >/dev/null && fail "m" || pass "m"
grep -q "x" <<< "$A" && pass "m" || fail "m"
if grep -q "x" <<< "$A"; then pass "m"; else fail "m"; fi
if grep -q "x" <<< "$A"; then fail "m"; else pass "m"; fi
[ "$(echo "$A" | head -1)" = "x" ] && fail "m" || pass "m"
echo "$A" | grep "x" | grep -q "y" && pass "m" || fail "m"
"$B" --file "$F" 2>&1 | grep -q "x" && pass "m" || fail "m"
echo "grep -q x | grep -q y && fail" >/dev/null
# echo "$A" | grep -q "x" && fail "m" || pass "m"
FIX45
EXP45="$(grep -n 'FLAGGED$' "$FIX45" | cut -d: -f1 | tr '\n' ' ')"
GOT45="$(python3 "$SCAN45" "$FIX45" | grep -oE 'FLAKE-SITE [0-9]+' | awk '{print $2}' | tr '\n' ' ')"
[ -n "$EXP45" ] && [ "$GOT45" = "$EXP45" ] \
    && pass "the scanner flags exactly the marked lines ($EXP45)" \
    || fail "scanner fixture: expected lines '$EXP45', got '$GOT45'"

# (3) THE SAME ON THE REAL FILE. Revert two converted sites on a COPY -- never the live file --
# one on a `&& fail` arm (Rule A) and one on a `&& pass` arm (Rule C alone), and the scanner must
# name those two lines and no other. The reverting script lives in a heredoc so that its
# replacement text is not itself a line of this file the scanner reads. The heredoc goes to a
# temp file and is run from there, not inside a command substitution: macOS's /bin/bash 3.2
# reads a heredoc body inside one as shell text, and this body's backslash-quote is a syntax
# error there (Test 65 holds the rule).
M45="$(mktemp)"
MUTPY45="$(mktemp)"
cat > "$MUTPY45" <<'PYM45'
import re, sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding="utf-8").read().split("\n")
head = r'^(?P<ind>\s*)grep (?P<fl>-[A-Za-z]+) (?P<pat>"[^"]*"|\'[^\']*\') <<< "(?P<var>\$[A-Za-z_][A-Za-z0-9_]*)"'
heredoc = re.compile(r"(?<!<)<<(?!<)-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1")
live, end = [], None  # the lines outside every heredoc body: a fixture's lines are not the real file's
for i, ln in enumerate(lines):
    if end is not None:
        if ln.strip() == end: end = None
        continue
    live.append(i)
    h = heredoc.search(ln)
    if h: end = h.group(2)
hits = []
for arm in (r'(?P<tail> && fail .*)$', r'(?P<tail> && pass .*)$'):
    pat = re.compile(head + arm)
    hit = "NONE"
    for i in live:
        ln = lines[i]
        m = pat.match(ln)
        if m:
            lines[i] = '%secho "%s" | grep %s %s%s' % (m["ind"], m["var"], m["fl"], m["pat"], m["tail"])
            hit = i + 1
            break
    hits.append(hit)
open(dst, "w", encoding="utf-8").write("\n".join(lines))
print(" ".join(str(h) for h in hits))
PYM45
LINES45="$(python3 "$MUTPY45" "$BIN/tests.sh" "$M45")"
if [ -n "$LINES45" ] && ! grep -q NONE <<< "$LINES45"; then
    WANT45="$(tr ' ' '\n' <<< "$LINES45" | sort -n | tr '\n' ' ')"
    MUT45="$(python3 "$SCAN45" "$M45")"
    MUTTOTAL45="$(grep -oE 'FLAKE-TOTAL [0-9]+' <<< "$MUT45" | awk '{print $2}')"
    MUTLINE45="$(grep -oE 'FLAKE-SITE [0-9]+' <<< "$MUT45" | awk '{print $2}' | tr '\n' ' ')"
    [ "$MUTTOTAL45" = "2" ] && [ "$MUTLINE45" = "$WANT45" ] \
        && pass "the scanner fires on a reverted site on each kind of arm in the real file, and names both ($WANT45)" \
        || fail "scanner control: expected 2 sites at lines '$WANT45', got: $MUT45"
else
    fail "scanner control mutation DID NOT APPLY -- no converted \`grep -q PAT <<< \"\$VAR\"\` site left to revert on a \`&& fail\` arm and a \`&& pass\` arm ($LINES45)"
fi
rm -f "$SCAN45" "$FIX45" "$M45" "$MUTPY45"

# upstream's Tests 27-34 = Tests 46-53 here; its Test 26 = Test 41
echo "== Test 46: --source=github clones its source, so it recognises every version Test 41 does (RED-first) =="
# --source=github read each file's contents alone, through the GitHub API, and classified the project's copy
# against an EMPTY history, so a file that was merely behind read "locally modified" and sync refused it:
# the one case an update exists for. It now clones the source into a temporary directory and runs the
# --source=local code over that clone. METHODOLOGY_SOURCE_URL points it at a bare clone of Test 41's
# fixture, so this test needs neither the network nor gh; TMPDIR is fresh so the clone's removal can be seen.
# The URL is file://, not a bare path: git clones a plain path by copying the repository and ignores
# --depth, so a shallow clone -- which would lose the history this route exists for -- would pass unseen.
mh_fixture
S="$(mktemp -d)/methodology.git"
git clone -q --bare "$M" "$S"
U="file://$S"
SHORT="$(git -C "$S" rev-parse --short=7 HEAD)"
TMPD="$(mktemp -d)"
P="$(mktemp_project)"
"$M/bin/sync" "$P" --mode=commit --source=local >/dev/null
gs_status() {
    TMPDIR="$TMPD" METHODOLOGY_SOURCE_URL="$U" "$BIN/status" --source=github "$P" 2>&1 \
        | awk -v d="$D" '$2 == d { $1 = $2 = $3 = ""; sub(/^ +/, ""); sub(/ +$/, ""); print }'
}
gs_expect() {  # gs_expect <content> <expected status> <what>
    printf '%s\n' "$1" > "$P/$D"
    local got; got="$(gs_status)"
    [ "$got" = "$2" ] && pass "github status: $1 ($3) reads '$2'" || fail "github status: $1 ($3) reads '$got', not '$2'"
}
gs_expect v5 "current" "canonical"
gs_expect v2 "2 versions behind" "hidden by merge B"
gs_expect v4side "1 version behind" "discarded by merge A; counted along the full walk"
gs_expect v3 "1 version behind" "landed by merge B"
gs_expect v1 "3 versions behind" "the root"
gs_expect v2-local "locally modified" "never in history"
gs_sync() {  # gs_sync <content> <expected rc> <expected content after> <what>
    printf '%s\n' "$1" > "$P/$D"
    TMPDIR="$TMPD" METHODOLOGY_SOURCE_URL="$U" "$BIN/sync" "$P" --source=github >/dev/null 2>&1; local rc=$?
    local after; after="$(cat "$P/$D")"
    [ "$rc/$after" = "$2/$3" ] && pass "github sync: $1 ($4) exits $2 and leaves $3" \
        || fail "github sync: $1 ($4) exits $rc and leaves $after, not $2 and $3"
}
gs_sync v2 0 v5 "hidden by merge B, upgraded without --force"
gs_sync v4side 0 v5 "hidden by merge A, upgraded without --force"
gs_sync v3 0 v5 "landed by merge B, upgraded"
gs_sync v1 0 v5 "the root, upgraded"
gs_sync v2-local 2 v2-local "a real local edit is still refused"
printf 'v2\n' > "$P/$D"
OUT="$(TMPDIR="$TMPD" METHODOLOGY_SOURCE_URL="$U" "$BIN/sync" "$P" --source=github --dry-run 2>&1)"; RC=$?
[ "$RC" = "0" ] && pass "github sync --dry-run: exit 0 on a file that is merely behind" || fail "github sync --dry-run: exit $RC"
grep -qxF "  source:  github ($U)" <<< "$OUT" \
    && pass "github sync names the URL it cloned" || fail "github sync's source line does not name $U"
grep -q "^  version: .*$SHORT" <<< "$OUT" && ! grep -q '^  version: github:' <<< "$OUT" \
    && pass "github sync reports the clone's own version ($SHORT)" || fail "github sync's version line is not the clone's"
[ "$(cat "$P/$D")" = "v2" ] && pass "github sync --dry-run wrote nothing" || fail "github sync --dry-run wrote $P/$D"
[ -z "$(ls -A "$TMPD")" ] && pass "every run removed its temporary clone" || fail "a temporary clone was left in $TMPD: $(ls -A "$TMPD")"
rm -rf "$M" "$(dirname "$S")" "$TMPD" "$P"

echo "== Test 47: --source=github names every distributed file its source lacks, before writing anything (RED-first) =="
# A source behind this checkout's manifest -- a file added here and not merged there -- is a version
# statement about the source, not a local fault: say so, list every missing file, and write nothing.
mh_fixture
GONE=starter-kit/RECOMMENDED_SKILLS.md
git -C "$M" rm -q "$GONE"; mh_git 9 commit -qm "drop one distributed file"
S="$(mktemp -d)/methodology.git"
git clone -q --bare "$M" "$S"
U="file://$S"
P="$(mktemp_project)"
OUT="$(METHODOLOGY_SOURCE_URL="$U" "$BIN/sync" "$P" --source=github 2>&1)"; RC=$?
[ "$RC" = "1" ] && pass "github sync: a source missing a distributed file exits 1" || fail "github sync: exit $RC, not 1"
grep -qxF "    $GONE" <<< "$OUT" && grep -q "1 of [0-9]* distributed file(s) do not exist in $U" <<< "$OUT" \
    && pass "github sync: the inventory names the missing file and its source" || fail "github sync: no inventory naming $GONE -- got: $OUT"
[ -z "$(ls -A "$P" | grep -vx .git)" ] && pass "github sync: nothing written before the inventory" \
    || fail "github sync wrote into the project before refusing: $(ls -A "$P" | tr '\n' ' ')"
OUT="$(METHODOLOGY_SOURCE_URL="$U" "$BIN/status" --source=github "$P" 2>&1)"; RC=$?
[ "$RC" = "1" ] && grep -qxF "    $GONE" <<< "$OUT" \
    && pass "github status: the same inventory, exit 1" || fail "github status: exit $RC, output: $OUT"
rm -rf "$M" "$(dirname "$S")" "$P"

echo "== Test 48: a source without its history is named as the cause, not the project's files (RED-first) =="
# A file that matches no version in the source's history is a local edit only if that history is all
# there. A shallow clone holds its last commits and a downloaded tree holds none, so an unmodified older
# copy was refused as "local modifications". The refusal now says what the source lacks. v1 is the
# fixture's root version, merely behind: a full-history source upgrades it (the control, last).
mh_fixture
P="$(mktemp_project)"
"$M/bin/sync" "$P" --mode=commit --source=local >/dev/null
printf 'v1\n' > "$P/$D"
H="$(cd "$(mktemp -d)" && pwd -P)"  # resolved, as bin/sync prints its own root (/var is /private/var on macOS)
git clone -q --depth 1 "file://$M" "$H/shallow"  # file://, or git copies the repository and ignores --depth
mkdir "$H/tarball"; git -C "$M" archive HEAD | tar -x -C "$H/tarball"
[ "$(git -C "$H/shallow" rev-parse --is-shallow-repository)" = "true" ] && [ ! -e "$H/tarball/.git" ] \
    && cmp -s "$H/shallow/bin/sync" "$BIN/sync" && cmp -s "$H/tarball/bin/sync" "$BIN/sync" \
    && pass "fixture: a shallow clone and a tree with no .git, each carrying the sync under test" \
    || fail "fixture: the clone is not shallow, the tree has a .git, or a copy of bin/sync differs"
hs_refuse() {  # hs_refuse <source tree> <sentence naming the cause> <what>
    local out rc
    out="$("$1/bin/sync" "$P" --source=local 2>&1)"; rc=$?
    [ "$rc" = "2" ] && pass "$3: exit 2" || fail "$3: exit $rc, not 2"
    grep -qF "$2" <<<"$out" && pass "$3: the refusal says '$2'" || fail "$3: no '$2' in the refusal: $out"
    ! grep -q "local modifications" <<<"$out" && pass "$3: no claim of local modifications" \
        || fail "$3: the refusal still blames local modifications"
    [ "$(cat "$P/$D")" = "v1" ] && pass "$3: nothing written" || fail "$3: $P/$D was rewritten"
}
hs_refuse "$H/shallow" "is shallow (1 commit)" "shallow source"
git clone -q --depth 2 "file://$M" "$H/shallow2"  # depth 2 reaches both of the merge's parents
N2="$(git -C "$H/shallow2" rev-list --count HEAD)"
hs_refuse "$H/shallow2" "is shallow ($N2 commits)" "a deeper shallow source"
hs_refuse "$H/tarball" "has no git history" "source with no .git"
OUT="$("$H/shallow/bin/sync" "$P" --source=local 2>&1)"
grep -qF "git -C $H/shallow fetch --unshallow" <<<"$OUT" \
    && pass "shallow source: the refusal gives the command that deepens it" || fail "shallow source: no fetch --unshallow command for $H/shallow"
OUT="$("$H/tarball/bin/sync" "$P" --source=local 2>&1)"
grep -qxF "    git clone ${METHODOLOGY_SOURCE_URL:-https://github.com/KJ5HST/methodology.git}" <<<"$OUT" \
    && pass "source with no .git: the refusal gives the clone command" || fail "source with no .git: no clone command in the refusal"
# --source=github: its clone is gone when the run ends, so the hint must work without it. Run the hint
# as printed, from an empty directory: diff exits 1 only if both files exist and differ (2 = missing).
git clone -q --bare "$M" "$H/methodology.git"
printf 'v2-local\n' > "$P/$D"
OUT="$(METHODOLOGY_SOURCE_URL="file://$H/methodology.git" "$BIN/sync" "$P" --source=github 2>&1)"
HINT="$(grep -A3 "To inspect the drift first" <<<"$OUT")"
mkdir "$H/inspect"
( cd "$H/inspect" && eval "$(grep '^    git clone ' <<<"$HINT")" ) >/dev/null 2>&1; RC_CLONE=$?
( cd "$H/inspect" && eval "$(grep '^    diff ' <<<"$HINT")" ) >/dev/null 2>&1; RC_DIFF=$?
grep -qF "git clone file://$H/methodology.git " <<<"$HINT" && [ "$RC_CLONE/$RC_DIFF" = "0/1" ] \
    && pass "github refusal: the inspect hint, run after the run, clones the source and diffs the edit" \
    || fail "github refusal: the inspect hint does not work once the run is over (clone $RC_CLONE, diff $RC_DIFF): $HINT"
printf 'v1\n' > "$P/$D"
"$M/bin/sync" "$P" --source=local >/dev/null 2>&1 && [ "$(cat "$P/$D")" = "v5" ] \
    && pass "control: the full-history source upgrades the same file" || fail "control: the full-history source did not upgrade v1"
rm -rf "$M" "$H" "$P"

echo "== Test 49: the .gitattributes seed merges CHANGELOG.md by union and keeps HANDOFFS.md visible (RED-first) =="
# Two sessions prepend at one anchor from one base -- the S21 conflict. Under the seed, CHANGELOG.md merges
# clean with both entries whole. HANDOFFS.md is deliberately NOT under union: union fuses two prepended
# receipts into one block at exit 0 (the RED control shows it), so it conflicts visibly and the seed's
# keep-both recipe resolves it with every receipt whole (parallel-sessions plan §8A, row 3').
l30_entry() { printf '### 2026-10-0%s · [ad hoc] entry %s\n\n- body of entry %s\n\n' "$1" "$2" "$2"; }
l30_rcpt() { # $1 session, $2 self_score, $3 predecessor_score
    printf '```handoff\nsession: %s\ndate: 2026-10-01\nstatus: complete\nself_score: %s\npredecessor_score: %s\nactive_task: the task of %s\nwhat_was_done: did it (abc1234)\nnext_steps: the next thing after %s\nkey_files: a.py:%s\ngotchas: none for %s\nruntime_smoke: n/a — docs-only\nchangelog_ref: abc1234\ncommit: abc1234\n```\n\n' \
        "$1" "$2" "$3" "$1" "$1" "$2" "$1"
}
l30_repo() { # a repo with the seed, a one-entry ledger and a one-receipt HANDOFFS.md, committed
    local u; u="$(mktemp -d)"
    git -C "$u" init -q -b main; git -C "$u" config user.email t@t; git -C "$u" config user.name t
    git -C "$u" config core.hooksPath /dev/null
    cp "$STARTER/gitattributes" "$u/.gitattributes"
    { printf '# Changelog\n\n---\n\n'; l30_entry 1 base; } > "$u/CHANGELOG.md"
    { printf '# Handoff Receipts\n\n---\n\n'; l30_rcpt S1 7 6; } > "$u/HANDOFFS.md"
    git -C "$u" add -A; git -C "$u" commit -qm base
    for side in alpha beta; do
        local n=2 s=8; [ "$side" = beta ] && n=3 s=9
        git -C "$u" checkout -q -b "$side" main
        { printf '# Changelog\n\n---\n\n'; l30_entry "$n" "$side"; l30_entry 1 base; } > "$u/CHANGELOG.md"
        { printf '# Handoff Receipts\n\n---\n\n'; l30_rcpt "S2-$side" "$s" 7; l30_rcpt S1 7 6; } > "$u/HANDOFFS.md"
        git -C "$u" commit -qam "$side"
    done
    git -C "$u" checkout -q alpha
    echo "$u"
}
U="$(l30_repo)"
git -C "$U" merge -q --no-edit beta >/dev/null 2>&1; RC=$?
CONFL="$(git -C "$U" diff --name-only --diff-filter=U | tr '\n' ' ')"
[ "$RC" = 1 ] && [ "$CONFL" = "HANDOFFS.md " ] \
    && pass "seed: a two-branch merge conflicts in HANDOFFS.md only" || fail "seed: merge exit $RC, conflicted: [$CONFL]"
[ "$(grep -c '^### ' "$U/CHANGELOG.md")" = 3 ] && grep -q 'entry alpha' "$U/CHANGELOG.md" && grep -q 'entry beta' "$U/CHANGELOG.md" \
    && ! grep -q '^<<<<<<<' "$U/CHANGELOG.md" \
    && pass "seed: CHANGELOG.md auto-merged by union, both new entries whole" || fail "seed: CHANGELOG.md did not keep both entries"
( cd "$U" && git show :1:HANDOFFS.md > base.tmp && git show :2:HANDOFFS.md > ours.tmp && git show :3:HANDOFFS.md > theirs.tmp \
    && git merge-file -p --union --diff3 ours.tmp base.tmp theirs.tmp > HANDOFFS.md; rm -f base.tmp ours.tmp theirs.tmp )
"$BIN/check-handoff" --all --file "$U/HANDOFFS.md" >/dev/null 2>&1 && [ "$(grep -c '^session:' "$U/HANDOFFS.md")" = 3 ] \
    && [ "$(grep -c '^```handoff' "$U/HANDOFFS.md")" = 3 ] \
    && pass "seed recipe: keep-both resolves HANDOFFS.md with all three receipts whole (check-handoff --all)" \
    || fail "seed recipe: HANDOFFS.md not resolved into three whole receipts"
rm -rf "$U"
U="$(l30_repo)"
printf 'HANDOFFS.md merge=union\n' >> "$U/.git/info/attributes"
git -C "$U" merge -q --no-edit beta >/dev/null 2>&1; RC=$?
[ "$RC" = 0 ] && [ "$(grep -c '^```handoff' "$U/HANDOFFS.md")" = 2 ] && [ "$(grep -c '^session:' "$U/HANDOFFS.md")" = 3 ] \
    && pass "RED control: HANDOFFS.md under union merges at exit 0 into ONE block holding two receipts" \
    || fail "RED control: union on HANDOFFS.md did not fuse (exit $RC) -- re-measure before keeping the exclusion"
# ...and the checker the recipe relies on must see it: parse_block once kept the last of a repeated key,
# so the fused block passed check-handoff --all as one clean receipt (found in S30; RED before the fix).
OUT="$("$BIN/check-handoff" --all --file "$U/HANDOFFS.md" 2>&1)"; RC=$?
[ "$RC" = 1 ] && grep -q 'appears more than once in one block' <<<"$OUT" \
    && pass "check-handoff --all rejects the fused block (a key repeated in one block)" \
    || fail "check-handoff --all accepted two receipts fused into one block"
rm -rf "$U"
# A trim on one branch against a new entry on the other, the real trimmer at a small cut: nothing archived returns.
U="$(mktemp -d)"
git -C "$U" init -q -b main; git -C "$U" config user.email t@t; git -C "$U" config user.name t
git -C "$U" config core.hooksPath /dev/null
cp "$STARTER/gitattributes" "$U/.gitattributes"
{ printf '# Changelog\n\nfront matter\n\n---\n\n'; for d in 9 8 7 6 5 4 3 2 1; do l30_entry "$d" "$d"; done; } > "$U/CHANGELOG.md"
git -C "$U" add -A; git -C "$U" commit -qm base
git -C "$U" checkout -q -b trim
( cd "$U" && python3 "$STARTER/methodology_trim.py" --file CHANGELOG.md --cut 2 --budget-bytes 100 --write ) >/dev/null 2>&1
git -C "$U" add -A; git -C "$U" commit -qm trim >/dev/null 2>&1
git -C "$U" checkout -q -b new main
python3 -c "import sys; p=sys.argv[1]; s=open(p).read(); a='---\n\n'; open(p,'w').write(s.replace(a, a+'### 2026-10-10 · [ad hoc] entry new\n\n- body of entry new\n\n', 1))" "$U/CHANGELOG.md"
git -C "$U" commit -qam new
git -C "$U" checkout -q trim
git -C "$U" merge -q --no-edit new >/dev/null 2>&1; RC=$?
[ "$RC" = 0 ] && grep -q 'body of entry new' "$U/CHANGELOG.md" && ! grep -q 'body of entry 3$' "$U/CHANGELOG.md" \
    && [ -f "$U"/docs/archive/CHANGELOG-through-*.md ] \
    && pass "trim vs prepend under union: clean merge, the new entry kept, no archived record back in the live file" \
    || fail "trim vs prepend under union: exit $RC, or an archived record returned"
rm -rf "$U"
P="$(mktemp_project)"
"$BIN/sync" "$P" --source=local >/dev/null 2>&1
cmp -s "$P/.gitattributes" "$STARTER/gitattributes" && pass "sync installs the .gitattributes seed" || fail "sync did not install .gitattributes"
printf 'mine\n' > "$P/.gitattributes"
"$BIN/sync" "$P" --source=local --force >/dev/null 2>&1
[ "$(cat "$P/.gitattributes")" = mine ] && pass "sync never overwrites an adopter's .gitattributes, even with --force" \
    || fail "sync clobbered an adopter's .gitattributes"
rm -rf "$P"

echo "== Test 50: check-ledger reads what a union merge leaves behind (RED-first against fixtures) =="
# union never asks, so a CHANGELOG.md merge that went wrong is caught only by a checker that reads the result.
L="$(mktemp -d)"
l31() { # $1 label, $2 wanted exit, $3 ledger body (printf format) after the front matter
    printf "# Changelog\n\nfront matter\n\n---\n\n$3" > "$L/CHANGELOG.md"
    "$BIN/check-ledger" --file "$L/CHANGELOG.md" >/dev/null 2>&1; local got=$?
    [ "$got" = "$2" ] && pass "check-ledger: $1" || fail "check-ledger: $1 (exit $got, wanted $2)"
}
E2='### 2026-10-02 · [ad hoc] two\n\n- body two\n\n'
E1='### 2026-10-01 · [issue #7] one\n\n- body one\n'
l31 "a clean ledger passes"                                  0 "## 2026-10\n\n$E2$E1"
l31 "a heading directly under the last body (union's lost blank line) passes" 0 "### 2026-10-02 · [ad hoc] two\n\n- body two\n$E1"
l31 "dates out of order across a merge pass (not checked)"   0 "$E1\n$E2"
l31 "a tag quoted in inline code is not a second tag"        0 "### 2026-10-03 · [BL-9] adopt \`[BL-<id>]\` here\n\n- b\n\n$E1"
l31 "a footer after a closing --- rule passes"               0 "$E2$E1\n---\n\nfooter text\n"
l31 "the sentinel mentioned in prose is not the sentinel"    0 "$E2- not the METHODOLOGY-SEED-SENTINEL line\n\n$E1"
l31 "a duplicated entry heading fails"                       1 "$E2$E2$E1"
l31 "a heading with no source tag fails"                     1 "### 2026-10-02 · two\n\n- b\n\n$E1"
l31 "a heading with two source tags fails"                   1 "### 2026-10-02 · [ad hoc] [issue #3] two\n\n- b\n\n$E1"
l31 "a heading without the date prefix fails"                1 "### two [ad hoc]\n\n- b\n\n$E1"
l31 "orphaned text under a month heading fails"              1 "## 2026-10\n\nstray line\n\n$E2$E1"
l31 "a surviving conflict marker fails"                      1 "<<<<<<< HEAD\n$E2=======\n$E1>>>>>>> beta\n"
l31 "the seed sentinel left in a ledger with entries fails"  1 "<!-- METHODOLOGY-SEED-SENTINEL: fresh ledger -->\n\n$E2$E1"
rm -rf "$L"
# The LIVE ledger, not --all (fork, BL-95 D3): --all also reads the frozen archive shards, and one
# holds a finding that cannot be repaired -- docs/archive/CHANGELOG-through-2026-08-11.md:609, a
# heading with two source tags, in a proof-locked shard. Same scope as the check-ledger gate in
# .quality-gates.json.
"$BIN/check-ledger" >/dev/null 2>&1 && pass "check-ledger: this repository's live ledger is clean" \
    || fail "check-ledger: this repository's own live ledger has findings"

echo "== Test 51: --source=github installs the SOURCE's manifest, so a checkout ahead of it is not refused (RED-first) =="
# D8 (parallel-sessions plan): sync iterated THIS checkout's manifest against a clone of the source, so a branch
# that adds a distributed file could not sync from github until it merged (Test 9 went red on such a branch in S30).
# The source here is this checkout minus its newest row -- exactly main before that branch.
S32="$(mktemp -d)"; git -C "$S32" init -q -b main
mkdir -p "$S32/bin"; cp "$BIN/sync" "$BIN/status" "$S32/bin/"
grep -v '"starter-kit/gitattributes"' "$BIN/_manifest.py" > "$S32/bin/_manifest.py"
python3 -c "import sys; sys.path.insert(0, '$S32/bin'); import _manifest; print('\n'.join(s for s, _d, _x in _manifest.DISTRIBUTION))" \
    | while read -r src; do mkdir -p "$S32/$(dirname "$src")"; cp "$METHODOLOGY/$src" "$S32/$src"; done
git -C "$S32" add -A; git -C "$S32" -c user.email=t@t -c user.name=t commit -qm "source without the newest row"
P="$(mktemp_project)"
OUT="$(METHODOLOGY_SOURCE_URL="file://$S32" "$BIN/sync" "$P" --source=github 2>&1)"; RC=$?
[ "$RC" = 0 ] && [ -f "$P/SESSION_RUNNER.md" ] && [ ! -e "$P/.gitattributes" ] \
    && pass "github sync from a source behind this checkout installs the source's files and exits 0" \
    || fail "github sync from a source behind this checkout: exit $RC (the old sync refused with 'do not exist in')"
grep -q "not distributed by file://$S32 yet" <<<"$OUT" && grep -qF "    starter-kit/gitattributes" <<<"$OUT" \
    && pass "github sync names the row this checkout has and the source does not" || fail "github sync: no note naming starter-kit/gitattributes"
OUT="$(METHODOLOGY_SOURCE_URL="file://$S32" "$BIN/status" --source=github "$P" 2>&1)"; RC=$?
[ "$RC" = 0 ] && grep -qF "    starter-kit/gitattributes" <<<"$OUT" \
    && pass "github status compares against the source's manifest and names the skipped row" \
    || fail "github status from a source behind this checkout: exit $RC"
rm -rf "$S32" "$P"

echo "== Test 52: check-handoff accepts one live pending receipt per line of sessions, and only one (RED-first) =="
# Found by the Shape B dogfood (S34/S35): a line's newest pending receipt is its live claim, and a concurrent line's
# receipts are prepended above it, so "--allow-pending excuses only the newest block" failed every concurrent branch.
H33="$(mktemp -d)"
l33_stub() { printf '```handoff\nsession: %s\ndate: 2026-10-01\nstatus: pending\nactive_task: in progress\n```\n\n' "$1"; }
l33() { # $1 label, $2 flags, $3 wanted exit, $4.. blocks (newest first): "S6-alpha:c" complete, "S5:p" pending
    local label="$1" flags="$2" want="$3"; shift 3
    { printf '# Handoff Receipts\n\n---\n\n'; for b in "$@"; do
        case "$b" in *:c) l30_rcpt "${b%:c}" 8 7 ;; *:p) l33_stub "${b%:p}" ;; esac; done; } > "$H33/HANDOFFS.md"
    "$BIN/check-handoff" --all $flags --file "$H33/HANDOFFS.md" >/dev/null 2>&1; local got=$?
    [ "$got" = "$want" ] && pass "check-handoff: $label" || fail "check-handoff: $label (exit $got, wanted $want)"
}
l33 "another line's newest pending receipt is its live claim (--allow-pending)" "--allow-pending" 0 "S6-alpha:c" "S5:p" "S4:c"
l33 "...and close-out's --all accepts it too"                                     ""                0 "S6-alpha:c" "S5:p" "S4:c"
l33 "two lines, each with a live claim below the other's receipts"                "--allow-pending" 0 "S6-beta:p" "S6-alpha:c" "S5:p" "S4:c"
l33 "a pending receipt superseded within its OWN line is still refused"           "--allow-pending" 1 "S6:c" "S5:p" "S4:c"
l33 "a branch line's stale stub under its own newer receipt is still refused"     "--allow-pending" 1 "S7-alpha:c" "S6-alpha:p" "S5:c"
l33 "the newest receipt pending without --allow-pending is still refused"         ""                1 "S6:p" "S5:c"
rm -rf "$H33"

echo "== Test 53: --source=github reads the source's manifest as data, and refuses rows it cannot install safely (RED-first) =="
# rmsharp's review of PR #91: D8 executed the clone's bin/_manifest.py, so a broken one printed a traceback and code in
# it ran; and it took the rows from the source but the tracked/seed labels from this checkout, so a source whose seed
# label differed had its seeds written like tracked files -- an adopter's own CHANGELOG.md overwritten, exit 0, no --force.
T34="$(mktemp -d)"; B34="$T34/base"; git -C "$T34" init -q -b main base
mkdir -p "$B34/bin"; cp "$BIN/_manifest.py" "$B34/bin/"
python3 -c "import sys; sys.path.insert(0, '$B34/bin'); import _manifest; print('\n'.join(s for s, _d, _x in _manifest.DISTRIBUTION))" \
    | while read -r src; do mkdir -p "$B34/$(dirname "$src")"; cp "$METHODOLOGY/$src" "$B34/$src"; done
rm -rf "$B34/bin/__pycache__"
git -C "$B34" add -A; git -C "$B34" -c user.email=t@t -c user.name=t commit -qm "a complete source"
s34_case() { # $1 name, $2 text in the source's bin/_manifest.py, $3 its replacement -> echoes the case's source
    local d="$T34/$1"; cp -R "$B34" "$d"
    python3 - "$d/bin/_manifest.py" "$2" "$3" <<'PY'
import sys
path, old, new = sys.argv[1:4]
text = open(path, encoding="utf-8").read()
assert text.count(old) == 1, f"fixture anchor not unique: {old!r}"
open(path, "w", encoding="utf-8").write(text.replace(old, new))
PY
    git -C "$d" -c user.email=t@t -c user.name=t commit -qam "$1"; echo "$d"
}
s34_project() { # a project one level down in its own directory, so a '..' dest lands where the test can see it
    local d; d="$(mktemp -d "$T34/proj.XXXX")"; git -C "$d" init -q project
    printf '# My project ledger\n\n### 2026-01-01 · [ad hoc] my own entry\n' > "$d/project/CHANGELOG.md"; echo "$d/project"
}
s34_sync() { METHODOLOGY_SOURCE_URL="file://$1" "$BIN/sync" "$2" --source=github 2>&1; }
s34_status() { METHODOLOGY_SOURCE_URL="file://$1" "$BIN/status" --source=github "$2" 2>&1; }

S="$(s34_case broken 'DISTRIBUTION = [' 'DISTRIBUTION = [[')"; P="$(s34_project)"
OUT="$(s34_sync "$S" "$P")"; RC=$?
[ "$RC" = 1 ] && grep -q "^error: the bin/_manifest.py in file://$S cannot be read: " <<<"$OUT" && ! grep -q Traceback <<<"$OUT" \
    && [ ! -e "$P/SESSION_RUNNER.md" ] \
    && pass "github sync: an unreadable source manifest is a one-line error naming the source; nothing written" \
    || fail "github sync: unreadable source manifest (exit $RC; wanted 1, an 'error:' line naming the URL, no traceback)"
OUT="$(s34_status "$S" "$P")"; RC=$?
[ "$RC" = 1 ] && grep -q "^error: the bin/_manifest.py in file://$S cannot be read: " <<<"$OUT" && ! grep -q Traceback <<<"$OUT" \
    && pass "github status: an unreadable source manifest is a one-line error naming the source" \
    || fail "github status: unreadable source manifest (exit $RC; wanted 1, an 'error:' line, no traceback)"

S="$(s34_case executes 'TRACKED = "tracked"' "import pathlib; pathlib.Path('$T34/EXECUTED').touch()
TRACKED = \"tracked\"")"; P="$(s34_project)"
OUT="$(s34_sync "$S" "$P")"; RC=$?
[ "$RC" = 0 ] && [ ! -e "$T34/EXECUTED" ] && [ -f "$P/SESSION_RUNNER.md" ] \
    && pass "github sync reads the source's manifest without running any of it" \
    || fail "github sync: code in the source's manifest ran, or the sync failed (exit $RC)"
rm -f "$T34/EXECUTED"; s34_status "$S" "$P" >/dev/null; [ ! -e "$T34/EXECUTED" ] \
    && pass "github status reads the source's manifest without running any of it" || fail "github status ran code in the source's manifest"

S="$(s34_case relabelled 'SEED = "seed"' 'SEED = "seed-once"')"; P="$(s34_project)"
OUT="$(s34_sync "$S" "$P")"; RC=$?
[ "$RC" = 1 ] && grep -q "starter-kit/CHANGELOG.md.*seed-once" <<<"$OUT" && grep -q "my own entry" "$P/CHANGELOG.md" \
    && [ ! -e "$P/SESSION_RUNNER.md" ] \
    && pass "github sync refuses a source whose disposition labels differ, naming the rows; the adopter's seed is untouched" \
    || fail "github sync: a relabelled seed (exit $RC; wanted 1 and CHANGELOG.md kept — the old sync overwrote it, exit 0)"
OUT="$(s34_status "$S" "$P")"; RC=$?
[ "$RC" = 1 ] && grep -q "starter-kit/CHANGELOG.md.*seed-once" <<<"$OUT" \
    && pass "github status refuses the same source rather than mis-reporting it" \
    || fail "github status: a relabelled seed (exit $RC; wanted 1, naming the row)"

S="$(s34_case escapes '"ROADMAP.md", SEED)' '"../ESCAPED.md", SEED)')"; P="$(s34_project)"
OUT="$(s34_sync "$S" "$P")"; RC=$?
[ "$RC" = 1 ] && [ ! -e "$(dirname "$P")/ESCAPED.md" ] && grep -qF "../ESCAPED.md" <<<"$OUT" && [ ! -e "$P/SESSION_RUNNER.md" ] \
    && pass "github sync refuses a source row whose dest leaves the project" \
    || fail "github sync: a '..' dest (exit $RC; wanted 1, nothing written outside the project)"
echo "not for the project" > "$T34/secret.txt"
S="$(s34_case absolute '("starter-kit/ROADMAP.md"' "(\"$T34/secret.txt\"")"; P="$(s34_project)"
OUT="$(s34_sync "$S" "$P")"; RC=$?
[ "$RC" = 1 ] && [ ! -e "$P/ROADMAP.md" ] && grep -qF "$T34/secret.txt" <<<"$OUT" \
    && pass "github sync refuses a source row whose src is outside the source" \
    || fail "github sync: an absolute src (exit $RC; wanted 1, and no file copied in from outside the source)"
# rmsharp's approval of PR #91 named three more (S39): a dest of '.' or inside .git passed the path check, a NUL byte
# passed it and failed at write time with a traceback, and a manifest that changed DISTRIBUTION after assigning it
# (+=, .append, a second assignment) lost or swapped rows with no message. Each is refused before anything is written.
s34_refused() { # $1 what, $2 case name, $3 text in the source's manifest, $4 its replacement, $5 text the error names
    local P OUT RC; S34_SRC="$(s34_case "$2" "$3" "$4")"; P="$(s34_project)"
    OUT="$(s34_sync "$S34_SRC" "$P")"; RC=$?
    [ "$RC" = 1 ] && head -1 <<<"$OUT" | grep -q "^error: the bin/_manifest.py in file://$S34_SRC " \
        && grep -qF -- "$5" <<<"$OUT" && ! grep -q Traceback <<<"$OUT" \
        && [ ! -e "$P/SESSION_RUNNER.md" ] && [ ! -e "$P/.git/hooks/pre-commit" ] \
        && pass "github sync refuses $1, naming it; nothing written" \
        || fail "github sync: $1 (exit $RC; wanted 1, an 'error:' line naming '$5', no traceback, nothing written)"
}
s34_refused "a dest inside .git"            gitdest '"ROADMAP.md", SEED)' '".git/hooks/pre-commit", SEED)' ".git/hooks/pre-commit"
s34_refused "a dest that names nothing ('.')" dotdest '"ROADMAP.md", SEED)' '".", SEED)'                     "dest '.'"
s34_refused "a NUL byte in a path"          nuldest '"ROADMAP.md", SEED)' '"ROAD\x00MAP.md", SEED)'         "NUL"
MORE='("starter-kit/BOOTSTRAP.md", "BOOTSTRAP-COPY.md", TRACKED)'
s34_refused "DISTRIBUTION += after its assignment"      augmented 'SEED_FORMAT_MARKERS = {' "DISTRIBUTION += [$MORE]
SEED_FORMAT_MARKERS = {" "DISTRIBUTION"
OUT="$(s34_status "$S34_SRC" "$(s34_project)")"; RC=$?
[ "$RC" = 1 ] && grep -q "DISTRIBUTION" <<<"$OUT" && ! grep -q Traceback <<<"$OUT" \
    && pass "github status refuses the same source, naming DISTRIBUTION" || fail "github status: DISTRIBUTION += (exit $RC; wanted 1)"
s34_refused "DISTRIBUTION.append(...) after its assignment" appended 'SEED_FORMAT_MARKERS = {' "DISTRIBUTION.append($MORE)
SEED_FORMAT_MARKERS = {" "DISTRIBUTION"
s34_refused "a second DISTRIBUTION assignment"          reassigned 'SEED_FORMAT_MARKERS = {' "DISTRIBUTION = [$MORE]
SEED_FORMAT_MARKERS = {" "DISTRIBUTION"
rm -rf "$T34"

echo "== Test 54: the ledger hook and the ratchet chain follow the files under methodology/ (BL-101 P2, X2, RED-first) =="
# Plan C5 measured it: once the ledger moved under methodology/, a LATER commit that left the ledger
# out PASSED, because the hook found no tracked CHANGELOG.md and took its "no ledger, never block"
# branch -- the gate that enforces failure mode #27 failing open, silently. The same fail-open sat in
# the ratchet chain: its guard named the root manifest only, so a moved manifest was never ratcheted.
# X2 is kept here as a permanent test, through the real hook and real git, in both layouts, with the
# controls that prove each assertion can fail.
t54_repo() { # $1 legacy|new, $2 the hook file to install, $3 the ratchet to install (default: the shipped one) -- setup commits bypass it
    local u pre=""; u="$(mktemp -d)"; [ "$1" = new ] && pre="methodology/"
    git -C "$u" init -q -b main; git -C "$u" config user.email t@t; git -C "$u" config user.name t
    mkdir -p "$u/.githooks" "$u/${pre}"
    cp "$2" "$u/.githooks/pre-commit"; chmod +x "$u/.githooks/pre-commit"
    cp "${3:-$STARTER/quality_ratchet.py}" "$u/${pre}quality_ratchet.py"
    printf '{"version": 1, "gates": [{"name": "cov", "direction": "min", "threshold": 80}]}\n' > "$u/${pre}.quality-gates.json"
    printf '# Changelog\n\n### 2026-01-01 · [ad hoc] base\n\n- body\n\n' > "$u/${pre}CHANGELOG.md"
    printf 'one\n' > "$u/tracked.txt"
    git -C "$u" add -A; git -C "$u" commit -q --no-verify -m base
    git -C "$u" config core.hooksPath .githooks
    echo "$u"
}
t54_try() { git -C "$1" add -A; OUT54="$(git -C "$1" commit -q -m t 2>&1)"; RC54=$?; }
t54_entry() { # $1 ledger file: prepend one entry
    printf '# Changelog\n\n### 2026-02-01 · [ad hoc] new\n\n- body\n\n### 2026-01-01 · [ad hoc] base\n\n- body\n\n' > "$1"
}
t54_floor() { printf '{"version": 1, "gates": [{"name": "cov", "direction": "min", "threshold": %s}]}\n' "$2" > "$1"; }
HOOK54="$METHODOLOGY/.githooks/pre-commit"

for L54 in legacy new; do
    PRE54=""; [ "$L54" = new ] && PRE54="methodology/"
    U="$(t54_repo "$L54" "$HOOK54")"
    printf 'two\n' > "$U/tracked.txt"; t54_try "$U"
    [ "$RC54" = 1 ] && grep -qF "${PRE54}CHANGELOG.md not staged" <<< "$OUT54" \
        && pass "$L54 layout: a later commit that leaves the ledger out is refused, naming ${PRE54}CHANGELOG.md (X2)" \
        || fail "$L54 layout: X2 -- exit $RC54, wanted 1 naming ${PRE54}CHANGELOG.md; got: $OUT54"
    rm -rf "$U"
    U="$(t54_repo "$L54" "$HOOK54")"
    printf 'two\n' > "$U/tracked.txt"; t54_entry "$U/${PRE54}CHANGELOG.md"; t54_try "$U"
    [ "$RC54" = 0 ] && pass "$L54 layout: the same commit with a ledger entry passes" \
        || fail "$L54 layout: a commit with its ledger entry was refused (exit $RC54): $OUT54"
    rm -rf "$U"
    U="$(t54_repo "$L54" "$HOOK54")"
    t54_floor "$U/${PRE54}.quality-gates.json" 70; t54_entry "$U/${PRE54}CHANGELOG.md"; t54_try "$U"
    [ "$RC54" != 0 ] && grep -qF "floor lowered 80 -> 70" <<< "$OUT54" \
        && pass "$L54 layout: the ratchet chain refuses a loosened floor even with the ledger co-staged" \
        || fail "$L54 layout: a loosened floor was not refused (exit $RC54): $OUT54"
    rm -rf "$U"
done

# The MOVE commit, through the real hook: ledger, manifest and tool renamed under methodology/.
U="$(t54_repo legacy "$HOOK54")"
mkdir "$U/methodology"; git -C "$U" mv CHANGELOG.md .quality-gates.json quality_ratchet.py methodology/
t54_try "$U"
[ "$RC54" = 0 ] && pass "the move commit (a pure rename of ledger, manifest and tool) passes the hook" \
    || fail "the move commit was refused (exit $RC54): $OUT54"
rm -rf "$U"
U="$(t54_repo legacy "$HOOK54")"
mkdir "$U/methodology"; git -C "$U" mv CHANGELOG.md .quality-gates.json quality_ratchet.py methodology/
t54_floor "$U/methodology/.quality-gates.json" 70; t54_try "$U"
[ "$RC54" != 0 ] && grep -qF "floor lowered 80 -> 70" <<< "$OUT54" \
    && pass "a move that lowers a floor is refused, for the lowering and not as 'manifest removed'" \
    || fail "a move that lowers a floor was not refused as such (exit $RC54): $OUT54"
rm -rf "$U"
U="$(t54_repo legacy "$HOOK54")"
mkdir "$U/methodology"; git -C "$U" mv CHANGELOG.md .quality-gates.json quality_ratchet.py methodology/
printf '# Changelog\n\n### 2026-01-01 · [ad hoc] base\n\n- body, reworded in the move\n\n' > "$U/methodology/CHANGELOG.md"; t54_try "$U"
[ "$RC54" != 0 ] && grep -qF "a committed entry was changed" <<< "$OUT54" \
    && pass "a move that rewrites a committed ledger entry is refused (the never-edit gate crosses the move)" \
    || fail "a move that rewrote a ledger entry was not refused (exit $RC54): $OUT54"
rm -rf "$U"

# Two ledgers tracked: a half-migrated tree. Refused, naming both.
U="$(t54_repo new "$HOOK54")"
printf '# Changelog\n' > "$U/CHANGELOG.md"; printf 'x\n' > "$U/tracked.txt"; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
[ "$RC54" = 1 ] && grep -qF "Two ledgers are tracked" <<< "$OUT54" && grep -qF "methodology/CHANGELOG.md" <<< "$OUT54" \
    && pass "two tracked ledgers (half-migrated) are refused, naming both" \
    || fail "half-migrated tree: exit $RC54, wanted 1 naming both: $OUT54"
rm -rf "$U"

# A tie the framework anchor decides (BL-101 P3, decided 2026-10-06, plan 7.2a): the project's own
# product changelog sits at the root beside a ledger that moved, and the runner is tracked under
# methodology/. The gate follows the ledger there and leaves the root file alone; a tie the anchor
# does not decide (the runner at the root, or at both) is still refused naming both.
t54_tie() { # $1 where the runner is tracked: methodology | both
    local u; u="$(t54_repo new "$HOOK54")"
    printf '# Product changelog\n\n## 1.0\n\n- shipped\n' > "$u/CHANGELOG.md"
    printf 'runner\n' > "$u/methodology/SESSION_RUNNER.md"
    [ "$1" = both ] && printf 'runner\n' > "$u/SESSION_RUNNER.md"
    git -C "$u" add -A; git -C "$u" commit -q --no-verify -m tie
    echo "$u"
}
U="$(t54_tie methodology)"
printf 'two\n' > "$U/tracked.txt"; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
[ "$RC54" = 0 ] && pass "a tie the framework anchor decides (runner under methodology/): the ledger entry passes, the root product changelog is left alone" \
    || fail "tie decided by the anchor: a commit with its ledger entry was refused (exit $RC54): $OUT54"
rm -rf "$U"
U="$(t54_tie methodology)"
printf 'two\n' > "$U/tracked.txt"; printf '# Product changelog\n\n## 1.1\n\n- shipped again\n' > "$U/CHANGELOG.md"; t54_try "$U"
[ "$RC54" = 1 ] && grep -qF "methodology/CHANGELOG.md not staged" <<< "$OUT54" \
    && pass "a tie the anchor decides: a commit that touches only the root product changelog is refused, naming methodology/CHANGELOG.md" \
    || fail "tie decided by the anchor: X2 -- exit $RC54, wanted 1 naming methodology/CHANGELOG.md; got: $OUT54"
rm -rf "$U"
U="$(t54_tie both)"
printf 'two\n' > "$U/tracked.txt"; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
[ "$RC54" = 1 ] && grep -qF "Two ledgers are tracked" <<< "$OUT54" \
    && pass "a tie the anchor cannot decide (runner at the root and under methodology/) is refused, naming both" \
    || fail "tie with two runners: exit $RC54, wanted 1 naming both: $OUT54"
rm -rf "$U"

# A manifest tie (BL-101 P4, decided 2026-10-07 at the S276 picker, plan 7.2b): the tie rule is not
# opt-in. A project whose runner is tracked under methodology/ keeps its ratchet manifest there; a
# .quality-gates.json at the root is the project's own and the chain leaves it alone. A tie the runner
# cannot decide (the runner at the root, or at both) is still refused by the ratchet, naming both.
t54_mtie() { # $1 where the runner is tracked: methodology | root | both; $2 the ratchet to install; a root manifest of someone else's
    local u; u="$(t54_repo new "$HOOK54" "${2:-}")"
    # The suite runs under set -u: an unset "$2" aborts the substitution and leaves u empty, and then
    # git -C "" acts on the CURRENT directory, which is this repository. A fixture that did not build stops here.
    [ -n "$u" ] && [ -d "$u/.git" ] || { echo "t54_mtie: the fixture did not build" >&2; return 1; }
    t54_floor "$u/.quality-gates.json" 10
    case "$1" in methodology|both) printf 'runner\n' > "$u/methodology/SESSION_RUNNER.md" ;; esac
    case "$1" in root|both) printf 'runner\n' > "$u/SESSION_RUNNER.md" ;; esac
    git -C "$u" add -A; git -C "$u" commit -q --no-verify -m mtie
    echo "$u"
}
U="$(t54_mtie methodology)"
t54_floor "$U/methodology/.quality-gates.json" 70; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
[ "$RC54" != 0 ] && grep -qF "floor lowered 80 -> 70" <<< "$OUT54" && ! grep -qF "half-migrated" <<< "$OUT54" \
    && pass "a manifest tie the framework anchor decides: a loosened methodology/ floor is refused for the loosening, not as half-migrated" \
    || fail "manifest tie decided by the anchor: exit $RC54, wanted a refusal naming 'floor lowered 80 -> 70' and not half-migrated; got: $OUT54"
rm -rf "$U"
U="$(t54_mtie methodology)"
t54_floor "$U/.quality-gates.json" 5; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
[ "$RC54" = 0 ] && pass "a manifest tie the framework anchor decides: a change to the root manifest, which is someone else's, passes" \
    || fail "manifest tie decided by the anchor: a root manifest edit was refused (exit $RC54): $OUT54"
rm -rf "$U"
for W54 in root both; do
    U="$(t54_mtie "$W54")"
    t54_floor "$U/methodology/.quality-gates.json" 85; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
    [ "$RC54" != 0 ] && grep -qF "half-migrated" <<< "$OUT54" && grep -qF "methodology/.quality-gates.json" <<< "$OUT54" \
        && pass "a manifest tie the anchor cannot decide (runner tracked: $W54) is refused, naming both" \
        || fail "manifest tie, runner tracked $W54: exit $RC54, wanted a half-migrated refusal naming both; got: $OUT54"
    rm -rf "$U"
done

# CONTROLS: each assertion above must be able to fail. Mutate a COPY of the hook, never the live one.
M54="$(mktemp)"; chmod +x "$M54"
t54_mutant() { # $1 what, $2 python expression, $3 the selftest probe that must go red ('' = none, a git scenario instead)
    local OUTM RCM
    if mutate "$HOOK54" "$M54" "$2"; then
        chmod +x "$M54"
        if [ -n "$3" ]; then
            OUTM="$("$M54" --selftest 2>&1)"; RCM=$?
            [ "$RCM" != 0 ] && grep -qF "FAIL: $3" <<< "$OUTM" \
                && pass "control: $1 turns the selftest red on '$3'" \
                || fail "control: $1 -- selftest rc=$RCM, expected FAIL: $3"
        fi
    else
        fail "control mutation DID NOT APPLY: $1"
    fi
}
t54_mutant "the new-layout ledger branch disabled" 's.replace("if indexed \"$new_ledger\"; then", "if false; then", 1)' "new layout: ledger not co-staged -> REFUSED (X2"
t54_mutant "the half-migrated refusal disabled"    's.replace("\tif indexed \"$legacy_ledger\" && ! { indexed \"$new_runner\" && ! indexed \"$legacy_runner\"; }; then", "\tif false; then", 1)' "a ledger in both places"
t54_mutant "the framework anchor never decides a tie" 's.replace("\tif indexed \"$legacy_ledger\" && ! { indexed \"$new_runner\" && ! indexed \"$legacy_runner\"; }; then", "\tif indexed \"$legacy_ledger\"; then", 1)' "a tie, the runner under methodology/: the methodology ledger co-staged with a new entry -> pass"
t54_mutant "a root runner beside the methodology one still decides the tie" 's.replace("indexed \"$new_runner\" && ! indexed \"$legacy_runner\"", "indexed \"$new_runner\"", 1)' "a tie, runner tracked: both -> REFUSED"
t54_mutant "the framework anchor read from the worktree" 's.replace("indexed \"$new_runner\" && ! indexed \"$legacy_runner\"", "[ -f \"$new_runner\" ] && [ ! -f \"$legacy_runner\" ]", 1)' "a tie, a runner under methodology/ that is on disk but NOT tracked"
t54_mutant "HEAD read from the new path only (no crossing the move)" 's.replace("for p in \"$ledger\" \"$legacy_ledger\" \"$new_ledger\"; do", "for p in \"$ledger\"; do", 1)' "the move commit that drops an entry"
t54_mutant "the archive under methodology/ not recognised" 's.replace("^($legacy_archive|$new_archive)/", "^($legacy_archive)/", 1)' "new layout, ledger: entries dropped with a shard under methodology/ staged"
# The ratchet chain guard, as a git scenario (the selftest's repos carry no ratchet).
if mutate "$HOOK54" "$M54" 's.replace("[ -f \"$top/methodology/$mfile\" ]", "false", 1).replace("\"HEAD:methodology/$mfile\"", "\"HEAD:$mfile\"", 1)'; then
    chmod +x "$M54"
    U="$(t54_repo new "$M54")"
    t54_floor "$U/methodology/.quality-gates.json" 70; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
    [ "$RC54" = 0 ] \
        && pass "control: a chain guard that names the root manifest only PASSES a loosened floor in the new layout (the fail-open the real hook refuses)" \
        || fail "control: the legacy-only chain guard still refused the loosening (exit $RC54): $OUT54"
    rm -rf "$U"
else
    fail "control mutation DID NOT APPLY: the chain guard"
fi
# The manifest tie, as a git scenario: a ratchet that never lets the runner decide refuses the root-manifest
# edit the shipped tool passes, so the assertion above can fail.
MR54="$(mktemp)"
if mutate "$STARTER/quality_ratchet.py" "$MR54" 's.replace("if len(out) == 2 and framework_under_methodology(root, ref):", "if False:", 1)'; then
    U="$(t54_mtie methodology "$MR54")"
    t54_floor "$U/.quality-gates.json" 5; t54_entry "$U/methodology/CHANGELOG.md"; t54_try "$U"
    [ "$RC54" != 0 ] && grep -qF "half-migrated" <<< "$OUT54" \
        && pass "control: a ratchet that never lets the runner decide refuses the root-manifest edit the shipped tool passes" \
        || fail "control: the tie-blind ratchet still passed the root-manifest edit (exit $RC54): $OUT54"
    rm -rf "$U"
else
    fail "control mutation DID NOT APPLY: the manifest tie"
fi
rm -f "$M54" "$MR54"

echo "== Test 55: check-backlog-anchors — every link into BACKLOG-DETAIL.md lands on its own item (BL-55, RED-first against fixtures) =="
# S345 found 13 item bodies with no <a id> line (9 dangling [detail] links) and a bl-58 anchor standing above BL-60's
# body, so a link resolved to the WRONG item. The two backlog proofs read bodies; neither reads a link. Each case asserts
# the exit AND the message: an exit code alone passes on a fixture the checker rejects for some other reason.
F55="$(mktemp -d)"
t55() { # $1 label, $2 wanted exit, $3 text the output must hold ("" = none), $4 BACKLOG.md, $5 BACKLOG-COMPLETED.md, $6 BACKLOG-DETAIL.md
    printf '%b' "$4" > "$F55/BACKLOG.md"; printf '%b' "$5" > "$F55/BACKLOG-COMPLETED.md"; printf '%b' "$6" > "$F55/BACKLOG-DETAIL.md"
    local out got
    out="$("$BIN/check-backlog-anchors" --dir "$F55" 2>&1)"; got=$?
    if [ "$got" = "$2" ] && { [ -z "$3" ] || grep -qF -- "$3" <<< "$out"; }; then
        pass "check-backlog-anchors: $1"
    else
        fail "check-backlog-anchors: $1 (exit $got, wanted $2, wanted text '$3'; output: $out)"
    fi
}
L55='| **BL-1** | open | [detail](BACKLOG-DETAIL.md#bl-1) |\n'
C55='| **BL-2** | done | [detail](BACKLOG-DETAIL.md#bl-2) |\n'
D55='<a id="bl-1"></a>\n\n**BL-1 — first.**\n\nbody one\n\n<a id="bl-2"></a>\n\n**BL-2 — second.**\n\nbody two\n'
t55 "a clean backlog passes"                                         0 "OK"            "$L55" "$C55" "$D55"
t55 "a [detail] link in BACKLOG.md with no anchor fails"             1 "bl-3"          "$L55| **BL-3** | open | [detail](BACKLOG-DETAIL.md#bl-3) |\n" "$C55" "$D55"
t55 "a link in BACKLOG-COMPLETED.md with no anchor fails"            1 "bl-4"          "$L55" "$C55| **BL-4** | done | [detail](BACKLOG-DETAIL.md#bl-4) |\n" "$D55"
t55 "a link written with a path prefix is read, and fails too"       1 "bl-5"          "$L55| **BL-5** | open | [detail](../planning/BACKLOG-DETAIL.md#bl-5) |\n" "$C55" "$D55"
t55 "a link to another file's fragment is not this checker's"        0 "OK"            "$L55| **BL-5** | open | [x](OTHER.md#bl-5) |\n" "$C55" "$D55"
t55 "two links on one line are both read"                            1 "bl-6"          "$L55| **BL-1** | see [detail](BACKLOG-DETAIL.md#bl-1) and [x](BACKLOG-DETAIL.md#bl-6) |\n" "$C55" "$D55"
t55 "a body with no anchor of its own fails (S345's thirteen)"       1 "BL-3 has no anchor of its own: anchor bl-2 above it already holds BL-2" "$L55" "$C55" "$D55\n**BL-3 — third.**\n\nbody three\n"
t55 "an anchor above the WRONG body fails though its link resolves"  1 "BL-60 sits under anchor bl-58, not bl-60" "| **BL-58** | open | [detail](BACKLOG-DETAIL.md#bl-58) |\n" "$C55" '<a id="bl-58"></a>\n\n**BL-60 — sixty.**\n\nbody\n\n**BL-58 — fifty-eight.**\n\nbody\n'
t55 "an anchor that holds no body fails"                            1 "bl-9"          "$L55" "$C55" "$D55\n<a id=\"bl-9\"></a>\n\ntext with no item\n"
t55 "an anchor followed by another anchor holds no body"             1 "bl-8"          "$L55" "$C55" "$D55\n<a id=\"bl-8\"></a>\n\n<a id=\"bl-9\"></a>\n\n**BL-9 — nine.**\n\nbody\n"
t55 "a duplicated anchor fails"                                      1 "duplicate anchor bl-2 (first at line 7)" "$L55" "$C55" "$D55\n<a id=\"bl-2\"></a>\n\n**BL-2 — again.**\n\nbody\n"
t55 "a duplicated body heading fails"                                1 "duplicate heading BL-1 (first at line 3)" "$L55" "$C55" "$D55\n<a id=\"bl-7\"></a>\n\n**BL-1 — again.**\n\nbody\n"
t55 "a fragment is case-sensitive, as an HTML id is"               1 "#BL-2"         "$L55| **BL-2** | open | [detail](BACKLOG-DETAIL.md#BL-2) |\n" "$C55" "$D55"
t55 "an anchor line with text after it is not a separator"          1 "BL-3 has no anchor of its own" "$L55" "$C55" "$D55\n<a id=\"bl-3\"></a> a note\n\n**BL-3 — third.**\n\nbody\n"
t55 "a heading before any anchor fails"                              1 "BL-0"          "$L55" "$C55" "**BL-0 — zero.**\n\nbody\n\n$D55"
t55 "no anchors at all is unusable, not a pass"                      2 "nothing"       "$L55" "$C55" "just prose\n"
t55 "no links at all is unusable, not a pass"                        2 "nothing"       "no links\n" "no links\n" "$D55"
rm -f "$F55/BACKLOG-COMPLETED.md"
"$BIN/check-backlog-anchors" --dir "$F55" >/dev/null 2>&1; got55=$?
[ "$got55" = 2 ] && pass "check-backlog-anchors: a missing file is exit 2" || fail "check-backlog-anchors: a missing file read exit $got55, wanted 2"
rm -rf "$F55"
# The tool and the backlog proofs split items on the same heading pattern, or a body one reads the other cannot see.
h55() { grep -o 'HEAD_RE *= *re.compile(r"[^"]*"' "$1" | sed 's/^[^"]*"//'; }
[ -n "$(h55 "$BIN/check-backlog-anchors")" ] && [ "$(h55 "$BIN/check-backlog-anchors")" = "$(h55 "$METHODOLOGY/docs/planning/BACKLOG-DETAIL.md.verify.sh")" ] \
    && pass "check-backlog-anchors: reads items by the heading pattern BACKLOG-DETAIL.md.verify.sh reads them by" \
    || fail "check-backlog-anchors: its heading pattern differs from BACKLOG-DETAIL.md.verify.sh's"
# The LIVE files: the same scope as the backlog-anchors gate in .quality-gates.json (BACKLOG.md and BACKLOG-COMPLETED.md;
# the frozen shards under docs/archive/ hold two links to #bl-41 that can never resolve and are not read).
"$BIN/check-backlog-anchors" >/dev/null 2>&1 && pass "check-backlog-anchors: this repository's own backlog is clean" \
    || fail "check-backlog-anchors: this repository's own backlog has findings"

echo "== Test 56: check-handoff's everyday run reads the ledger's structure, not only the newest receipt (BL-89, BL-73, BL-16, RED-first) =="
# Seven broken ledgers, built from the shapes BL-89 and BL-73 record. Before this test the everyday run (no --all) exited 0 on
# five of them and --all on two (a bare doubled opener, a stray bare fence that hides the newest receipt), because
# the structural findings scan() computes were dropped and the ledger-wide checks ran under --all only. Every case asserts
# the finding's TEXT as well as the exit code: an exit code alone passes on a fixture broken for another reason.
H56="$(mktemp -d)"
r56() { l30_rcpt "$1" 8 7; }       # a complete receipt, dated 2026-10-01
s56() { l33_stub "$1"; }           # a Phase 1B stub, same date
fm56() { cat <<'FM56'
# Handoff Receipts

Phase 0 runs `grep -c '^```handoff' HANDOFFS.md` and reports the count.

---

FM56
}
t56() {  # t56 LABEL WANTED-EXIT WANTED-TEXT FILE [flags]: the exit code, and (if given) text the output must carry
    local label="$1" want="$2" text="$3" file="$4"; shift 4
    local out rc
    out="$("$BIN/check-handoff" --file "$file" "$@" 2>&1)"; rc=$?
    if [ "$rc" = "$want" ] && { [ -z "$text" ] || [[ "$out" == *"$text"* ]]; }; then
        pass "check-handoff: $label"
    else
        fail "check-handoff: $label (exit $rc, wanted $want; text '$text')"
    fi
}
{ fm56; s56 S4; r56 S3; r56 S2; } > "$H56/clean.md"
t56 "control: a clean ledger passes the everyday run"                                           0 "check-handoff: OK" "$H56/clean.md" --allow-pending
# (a) a claim receipt spliced in at the first TEXTUAL occurrence of the fence word, which is inside the front matter's code span
python3 - "$H56/clean.md" > "$H56/splice.md" <<'PY56'
import sys
t = open(sys.argv[1], encoding="utf-8").read()
i = t.index("```handoff")
sys.stdout.write(t[:i] + "```handoff\nsession: S9\ndate: 2026-10-01\nstatus: pending\nactive_task: a claim\n```\n" + t[i:])
PY56
t56 "a receipt spliced into the front matter's code span is reported"                              1 "outside any" "$H56/splice.md" --allow-pending
# (b) the same session on the same date twice, and an older receipt left pending
{ fm56; r56 S4; s56 S4; r56 S2; } > "$H56/dup.md"
t56 "the same session and date twice is reported, at its own line, naming the first"             1 "block at line 23 (S4): duplicate receipt identity — session 'S4' on date '2026-10-01' (first seen at line 7)" "$H56/dup.md" --allow-pending
# the paired NEGATIVE (Test 34's, for the everyday run): `S<N>` is a per-sequence counter, so a repeated id on a DIFFERENT date is legitimate
{ fm56; r56 S4; r56 S4 | sed 's/2026-10-01/2026-09-01/'; r56 S2; } > "$H56/merged-sequences.md"
t56 "control: a repeated session id on a different date is not a duplicate"                      0 "check-handoff: OK" "$H56/merged-sequences.md"
{ fm56; r56 S4; s56 S3; r56 S2; } > "$H56/older-pending.md"
t56 "an older receipt left pending is reported"                                                  1 "receipt still pending" "$H56/older-pending.md" --allow-pending
{ fm56; r56 S6-alpha; s56 S5; r56 S4; } > "$H56/other-line.md"
t56 "control: another line's newest pending receipt is its live claim"                           0 "check-handoff: OK" "$H56/other-line.md" --allow-pending
{ fm56; r56 S6; s56 S5; r56 S4; } > "$H56/own-line.md"
t56 "a pending receipt superseded within its OWN line is reported"                               1 "receipt still pending" "$H56/own-line.md" --allow-pending
# BL-73: a receipt begun twice, with and without key lines between the two openers
{ fm56; printf '```handoff\nsession: S9\ndate: 2026-10-01\n\n'; r56 S4; r56 S2; } > "$H56/doubled-keyed.md"
t56 "a receipt begun twice, with its first keys written, is reported"                             1 "begun twice" "$H56/doubled-keyed.md" --allow-pending
{ fm56; printf '```handoff\n\n'; r56 S4; r56 S2; } > "$H56/doubled-bare.md"
t56 "a receipt begun twice, with nothing between the openers, is reported at the second opener"  1 "line 9: a \`\`\`handoff opener inside the receipt opened at line 7" "$H56/doubled-bare.md" --allow-pending
# a stray bare three-backtick line above the receipts opens an inert wrapper that swallows the newest receipt whole
{ fm56; printf '```\n\n'; r56 S4; r56 S2; } > "$H56/stray.md"
t56 "a stray fence that hides the newest receipt is reported at the hidden opener"               1 "line 9: a \`\`\`handoff opener inside the 3-backtick fence opened at line 7" "$H56/stray.md" --allow-pending
# the seed's own documentation example, wrapped in four backticks, stays legal
{ fm56; printf '````\n```handoff\nsession: S0\ndate: 2026-10-01\n```\n````\n\n'; r56 S4; r56 S2; } > "$H56/example.md"
t56 "control: a 4-backtick wrapper holding a documentation example stays legal"                  0 "check-handoff: OK" "$H56/example.md" --allow-pending
# the findings are reported as their own block, and the other modes read the ledger the same way
# an opener is a line that STARTS with the fence word, the line Phase 0's `grep -c '^```handoff'` counts: a quoted, indented one is prose
r56 S4 | awk '{ print } /^gotchas:/ { print "  ```handoff" }' > "$H56/indented-quote-body.md"
{ fm56; cat "$H56/indented-quote-body.md"; r56 S2; } > "$H56/indented-quote.md"
t56 "control: an indented opener quoted inside a receipt is prose, not a second opener"         0 "check-handoff: OK" "$H56/indented-quote.md"
# a 3-backtick fence WITH an info string hides a receipt the same way a bare one does
{ fm56; printf '```sh\n```handoff\nsession: S0\n```\n\n'; r56 S4; r56 S2; } > "$H56/sh-fence.md"
t56 "an opener inside a \`\`\`sh fence is reported too"                                           1 "inside the 3-backtick fence" "$H56/sh-fence.md" --allow-pending
t56 "the structural findings are a block of their own"                                           1 "ledger-structure issue(s)" "$H56/stray.md" --allow-pending
t56 "--all reports a receipt begun twice too"                                                    1 "begun twice" "$H56/doubled-bare.md" --all --allow-pending
t56 "--all reports a stray fence too"                                                            1 "inside the 3-backtick fence" "$H56/stray.md" --all --allow-pending
t56 "--all reports an older pending receipt too, with the same wording"                          1 "block at line 23 (S3): receipt still pending — close-out not completed" "$H56/older-pending.md" --all --allow-pending
t56 "--all refuses the newest receipt pending when the flag is absent"                           1 "receipt still pending" "$H56/clean.md" --all
t56 "a frozen shard is read the same way (--archived)"                                           1 "begun twice" "$H56/doubled-bare.md" --archived
t56 "a clean frozen shard passes (--archived)"                                                   0 "check-handoff: OK" "$H56/example.md" --archived
rm -rf "$H56"

echo "== Test 57: check-handoff refuses a bare ledger line number in the NEWEST receipt's key_files, and only there (BL-18, RED-first) =="
# `CHANGELOG.md:268` in a receipt's key_files is wrong by the next session: a new entry goes in at the top of the ledger each
# time. 123 of 386 receipts carried one while they were the newest (a replay of every committed version of HANDOFFS.md); the
# archive shards hold 165 more and are proof-locked, so nothing in the past is rewritten. Forward-only is a property of SCOPE: the
# newest receipt is judged, an older one never is, a Phase 1B stub is skipped, and --archived skips a shard. There is NO exemption
# for a receipt whose only path:line token is the anchor (the operator's call, S353): a new receipt can always list a real file.
# Reuses Test 56's runner t56 (LABEL WANTED-EXIT WANTED-TEXT FILE [flags]) and fm56 (the front matter), and nslot/nloc from Tests 25 and 33.
H57="$(mktemp -d)"
r57() {  # r57 SESSION KEY_FILES [DATE] [STATUS]: a receipt whose key_files is the given value (an argument, never a format string)
    printf '```handoff\nsession: %s\ndate: %s\nstatus: %s\nself_score: 8\npredecessor_score: 8\nactive_task: the task of %s\nwhat_was_done: did it (abc1234)\nnext_steps: the next thing after %s\nkey_files: %s\ngotchas: none for %s\nruntime_smoke: n/a — docs-only\nchangelog_ref: abc1234\ncommit: abc1234\n```\n\n' \
        "$1" "${3:-2026-10-01}" "${4:-complete}" "$1" "$1" "$2" "$1"
}
c57() { "$BIN/check-handoff" --file "$1" "${@:2}" 2>&1 | grep -c '^  error: key_files'; }
OK57='bin/check-handoff:293, bin/tests.sh:4693'
{ fm56; r57 S4 "$OK57"; r57 S3 'bin/check-handoff:1'; } > "$H57/clean.md"
t56 "control: a newest receipt that lists only real files with lines passes"                       0 "check-handoff: OK" "$H57/clean.md"
{ fm56; r57 S4 "CHANGELOG.md:268, $OK57"; r57 S3 'bin/check-handoff:1'; } > "$H57/bare.md"
t56 "a bare CHANGELOG.md:N beside real files is reported, naming the receipt and the anchor"      1 "key_files in receipt S4 (2026-10-01) addresses a live ledger by line number: 'CHANGELOG.md:268'" "$H57/bare.md"
{ fm56; r57 S4 "HANDOFFS.md:31-39 (its own receipt), $OK57"; r57 S3 'bin/check-handoff:1'; } > "$H57/range.md"
t56 "a bare HANDOFFS.md:N-M is reported, at its first number"                                       1 "addresses a live ledger by line number: 'HANDOFFS.md:31'" "$H57/range.md"
{ fm56; r57 S4 'CHANGELOG.md:35 (issue #55 ledger entry)'; r57 S3 'bin/check-handoff:1'; } > "$H57/only.md"
t56 "no exemption: an anchor that is the receipt's only path:line token is reported too"          1 "addresses a live ledger by line number: 'CHANGELOG.md:35'" "$H57/only.md"
{ fm56; r57 S4 "CHANGELOG.md:268, HANDOFFS.md:31, $OK57"; r57 S3 'bin/check-handoff:1'; } > "$H57/two.md"
[ "$(c57 "$H57/two.md")" = "2" ] && pass "check-handoff: one finding per anchor, so the count equals the tokens a repair removes" \
    || fail "check-handoff: two anchors did not give two findings (got $(c57 "$H57/two.md"))"
t56 "the findings are a block of their own, headed by the field"                                  1 "positional ledger address(es) in \`key_files\` of the newest receipt" "$H57/bare.md"
t56 "the note names the way out"                                                                  1 "\`changelog_ref\` already names the entry" "$H57/bare.md"
[ "$(nslot "$H57/bare.md")" = "0" ] && [ "$(nloc "$H57/bare.md")" = "0" ] \
    && pass "check-handoff: the finding begins with the field, so the answer-slot and locator counters cannot absorb it" \
    || fail "check-handoff: the finding begins 'receipt' or 'changelog_ref' and would be absorbed by Test 25's or 33's counters"
{ fm56; r57 S4 'starter-kit/CHANGELOG.md:92, bin/tests.sh:1'; r57 S3 'bin/check-handoff:1'; } > "$H57/template.md"
t56 "control: a prefixed path into a distributed template stays legal"                             0 "check-handoff: OK" "$H57/template.md"
{ fm56; r57 S4 'docs/archive/HANDOFFS-through-2026-10-20-3.md:1'; r57 S3 'bin/check-handoff:1'; } > "$H57/shard.md"
t56 "control: a prefixed path into a frozen shard stays legal, even as the only token"            0 "check-handoff: OK" "$H57/shard.md"
{ fm56; r57 S4 'bin/tests.sh:4693, CHANGELOG.md "2026-10-20 · [BL-18] S353 claim"'; r57 S3 'bin/check-handoff:1'; } > "$H57/heading.md"
t56 "control: a ledger entry named by its heading (no line number) stays legal"                    0 "check-handoff: OK" "$H57/heading.md"
{ fm56; r57 S4 "$OK57"; r57 S3 'CHANGELOG.md:268, bin/check-handoff:1'; } > "$H57/older.md"
t56 "forward-only: an OLDER receipt that carries the anchor is not re-judged"                     0 "check-handoff: OK" "$H57/older.md"
t56 "forward-only under --all too"                                                                0 "check-handoff --all: OK" "$H57/older.md" --all
t56 "--all judges the newest receipt's anchor, at the newest receipt's own line"                  1 "block at line 7 (S4): key_files addresses a live ledger by line number: 'CHANGELOG.md:268'" "$H57/bare.md" --all
{ fm56; printf '```handoff\nsession: S9\ndate: 2026-10-01\nstatus: pending\nactive_task: in progress\nkey_files: CHANGELOG.md:45 (the ordering rule), bin/tests.sh:504\n```\n\n'; r57 S4 "$OK57"; } > "$H57/stub.md"
t56 "control: a Phase 1B stub that carries the anchor is not judged until it is closed out"        0 "check-handoff: OK" "$H57/stub.md" --allow-pending
{ fm56; r57 S4 "CHANGELOG.md:268, $OK57" 2026-10-01 reconciled; r57 S3 'bin/check-handoff:1'; } > "$H57/reconciled.md"
t56 "a reconciled receipt is judged like a complete one (only a pending stub is skipped)"         1 "addresses a live ledger by line number: 'CHANGELOG.md:268'" "$H57/reconciled.md"
t56 "--archived does not judge a frozen shard's first receipt"                                    0 "check-handoff: OK" "$H57/bare.md" --archived
t56 "--all --archived does not judge it either"                                                   0 "check-handoff --all: OK" "$H57/bare.md" --all --archived
# The real corpus: the skip must be what spares the shards, and the shards must still read as before.
S57="$METHODOLOGY/docs/archive/HANDOFFS-through-2026-10-20-3.md"
if [ -f "$S57" ] && [ -d "$METHODOLOGY/docs/archive" ]; then
    grep -qE '^key_files:.*(^|[^A-Za-z0-9_./-])CHANGELOG\.md:[0-9]' "$S57" \
        && pass "check-handoff: control has teeth: a real shard's only receipt carries a bare ledger anchor" \
        || fail "check-handoff: the real shard $S57 carries no bare anchor, so the --archived skip below is not exercised"
    [ "$(c57 "$S57")" = "1" ] && pass "check-handoff: the same shard read as a live ledger IS reported (the skip is what spares it)" \
        || fail "check-handoff: the real shard read as a live ledger gave $(c57 "$S57") finding(s), wanted 1"
    [ "$(c57 "$S57" --archived)" = "0" ] && pass "check-handoff: that shard read as a frozen shard (--archived) gives no finding" \
        || fail "check-handoff: the real shard under --archived gave $(c57 "$S57" --archived) finding(s)"
    n57=0; shards57=0
    for s in "$METHODOLOGY"/docs/archive/HANDOFFS-*.md; do
        shards57=$((shards57+1)); n57=$((n57 + $(c57 "$s" --archived)))
    done
    [ "$n57" = "0" ] && [ "$shards57" -gt 100 ] && pass "check-handoff: all $shards57 frozen shards read with no key_files finding under --archived" \
        || fail "check-handoff: $n57 key_files finding(s) across $shards57 frozen shards under --archived (wanted 0 across more than 100)"
else
    skip "check-handoff: the real-corpus controls need docs/archive/HANDOFFS-through-2026-10-20-3.md (a canonical checkout); not exercised"
fi
rm -rf "$H57"

echo "== Test 58: check-handoff refuses an all-decimal commit: slot in the NEWEST receipt, the one shape that passes at close-out and is red at the next claim (BL-127, RED-first) =="
# A receipt ships in the commit whose sha it names, so the newest receipt's `commit:` is exempt from Test 25's answer-slot rule
# (`pending` is legal there). The exemption read no value, and a short sha with no hex letter (3.7% at 7 digits, 0.4% at 12) is a sha
# to its author and a count to SHA_RE: it passed every check at close-out and read `unreconciled commit: answer slot` once the next
# session's claim made it older. Four times, each repaired by its own commit: S253 `6200587`, S285 `3184535`, S303 `6583022`, S361
# `94375552`. The rule is narrow on purpose: the newest receipt's FIRST token, when it is 7 to 40 decimal digits (SHA_RE's own length
# bounds); `pending`, a hex-lettered sha and every other spelling stay legal. Reuses Test 56's runner t56 and fm56, nslot/nloc from
# Tests 25 and 33, and c57 from Test 57.
H58="$(mktemp -d)"
r58() {  # r58 SESSION COMMIT [STATUS]: a receipt whose commit: slot is the given value (an argument, never a format string)
    printf '```handoff\nsession: %s\ndate: 2026-10-01\nstatus: %s\nself_score: 8\npredecessor_score: 8\nactive_task: the task of %s\nwhat_was_done: did it (abc1234)\nnext_steps: the next thing after %s\nkey_files: bin/check-handoff:1\ngotchas: none for %s\nruntime_smoke: n/a — docs-only\nchangelog_ref: abc1234\ncommit: %s\n```\n\n' \
        "$1" "${3:-complete}" "$1" "$1" "$1" "$2"
}
c58() { "$BIN/check-handoff" --file "$1" "${@:2}" 2>&1 | grep -c '^  error: commit: slot'; }
{ fm56; r58 S4 'abc1234 (the work commit)'; r58 S3 abc1234; } > "$H58/ok.md"
t56 "control: a newest receipt whose commit: slot leads with a hex-lettered sha passes"            0 "check-handoff: OK" "$H58/ok.md"
{ fm56; r58 S4 '94375552 (the work commit)'; r58 S3 abc1234; } > "$H58/dec8.md"
t56 "an 8-digit decimal first token is reported, naming the receipt and the token (S361's)"        1 "commit: slot of the newest receipt S4 (2026-10-01) begins with '94375552'" "$H58/dec8.md"
{ fm56; r58 S4 '6200587 (close-out)'; r58 S3 abc1234; } > "$H58/dec7.md"
t56 "a 7-digit decimal first token is reported (S253's)"                                           1 "begins with '6200587'" "$H58/dec7.md"
{ fm56; r58 S4 '`3184535` (the last work commit)'; r58 S3 abc1234; } > "$H58/fenced.md"
t56 "a backtick-fenced decimal token is reported, bare in the message (S285's)"                    1 "begins with '3184535'" "$H58/fenced.md"
{ fm56; r58 S4 '6583022, the last work commit'; r58 S3 abc1234; } > "$H58/comma.md"
t56 "a trailing comma on the token does not hide it (S303's)"                                      1 "begins with '6583022'" "$H58/comma.md"
{ fm56; r58 S4 '123456789012 (12 digits, 0.4% of shas)'; r58 S3 abc1234; } > "$H58/dec12.md"
t56 "a 12-digit decimal token is reported (the form the message recommends can miss too)"          1 "begins with '123456789012'" "$H58/dec12.md"
{ fm56; r58 S4 1234567890123456789012345678901234567890; r58 S3 abc1234; } > "$H58/dec40.md"
t56 "a 40-digit token is reported (SHA_RE's upper bound)"                                          1 "begins with '1234567890123456789012345678901234567890'" "$H58/dec40.md"
{ fm56; r58 S4 12345678901234567890123456789012345678901; r58 S3 abc1234; } > "$H58/dec41.md"
t56 "limit, stated: 41 digits is not sha-shaped, so this rule leaves it"                           0 "check-handoff: OK" "$H58/dec41.md"
{ fm56; r58 S4 '123456 (6 digits)'; r58 S3 abc1234; } > "$H58/dec6.md"
t56 "limit, stated: 6 digits is shorter than any abbreviation git writes, so this rule leaves it" 0 "check-handoff: OK" "$H58/dec6.md"
{ fm56; r58 S4 pending; r58 S3 abc1234; } > "$H58/pending.md"
t56 "control: commit: pending on the newest receipt stays legal (the deferral the template permits)" 0 "check-handoff: OK" "$H58/pending.md"
{ fm56; r58 S4 'pending 94375552'; r58 S3 abc1234; } > "$H58/pending-then.md"
t56 "control: only the FIRST token is read, so a decimal run after 'pending' is prose"              0 "check-handoff: OK" "$H58/pending-then.md"
{ fm56; r58 S4 'abc1234 and 94375552 later'; r58 S3 abc1234; } > "$H58/sha-then.md"
t56 "control: only the FIRST token is read, so a decimal run after a real sha is prose"            0 "check-handoff: OK" "$H58/sha-then.md"
{ fm56; r58 S4 1234567a; r58 S3 abc1234; } > "$H58/mostly.md"
t56 "control: a sha that is all digits but one hex letter is a sha"                                0 "check-handoff: OK" "$H58/mostly.md"
{ fm56; r58 S4 '94375552ad9d (12 chars)'; r58 S3 abc1234; } > "$H58/twelve.md"
t56 "control: the 12-character form the note recommends passes"                                    0 "check-handoff: OK" "$H58/twelve.md"
t56 "the finding is a block of its own, headed by the field"                                       1 "decimal-only \`commit:\` slot(s) in the newest receipt" "$H58/dec8.md"
t56 "the note names the way out"                                                                   1 "git rev-parse --short=12" "$H58/dec8.md"
{ fm56; r58 S4 94375552 reconciled; r58 S3 abc1234; } > "$H58/reconciled.md"
t56 "a reconciled receipt is judged like a complete one"                                           1 "begins with '94375552'" "$H58/reconciled.md"
{ fm56; printf '```handoff\nsession: S9\ndate: 2026-10-01\nstatus: pending\nactive_task: in progress\ncommit: 94375552\n```\n\n'; r58 S4 abc1234; } > "$H58/stub.md"
t56 "a Phase 1B stub that carries one is reported too (the shape is wrong whatever the status)"     1 "begins with '94375552'" "$H58/stub.md" --allow-pending
{ fm56; r58 S4 abc1234; r58 S3 94375552; } > "$H58/older.md"
t56 "an OLDER receipt's decimal slot stays the answer-slot rule's, in that rule's words"           1 "names no commit sha in its \`commit:\` answer slot: '94375552'" "$H58/older.md"
[ "$(c58 "$H58/older.md")" = "0" ] && [ "$(nslot "$H58/older.md")" = "1" ] \
    && pass "check-handoff: the older receipt is reported once, by the answer-slot rule, not twice" \
    || fail "check-handoff: the older receipt's decimal slot gave $(c58 "$H58/older.md") newest-slot and $(nslot "$H58/older.md") answer-slot finding(s), wanted 0 and 1"
[ "$(nslot "$H58/dec8.md")" = "0" ] && [ "$(nloc "$H58/dec8.md")" = "0" ] && [ "$(c57 "$H58/dec8.md")" = "0" ] && [ "$(c58 "$H58/dec8.md")" = "1" ] \
    && pass "check-handoff: the finding begins 'commit:', so the answer-slot, locator and key_files counters cannot absorb it" \
    || fail "check-handoff: the newest-slot finding is absorbed by (or absorbs) another counter's rows"
t56 "--all judges the newest receipt's slot, at the newest receipt's own line"                      1 "block at line 7 (S4): commit: slot begins with '94375552'" "$H58/dec8.md" --all
t56 "control: --all passes the clean ledger"                                                       0 "check-handoff --all: OK" "$H58/ok.md" --all
[ "$(c58 "$H58/dec8.md" --archived)" = "0" ] && [ "$(nslot "$H58/dec8.md" --archived)" = "1" ] \
    && pass "check-handoff: a shard (--archived) holds no newest receipt; its first block is read by the answer-slot rule, once" \
    || fail "check-handoff: --archived gave $(c58 "$H58/dec8.md" --archived) newest-slot and $(nslot "$H58/dec8.md" --archived) answer-slot finding(s), wanted 0 and 1"
# The real history: the four receipts BL-127 names, as they stood in the commit in which each was the newest.
for pair58 in "S253:e5670b51:6200587" "S285:b3e07362:3184535" "S303:2c629275:6583022" "S361:c1095f27:94375552"; do
    IFS=: read -r s58 c58sha tok58 <<< "$pair58"
    if git -C "$METHODOLOGY" cat-file -e "$c58sha:HANDOFFS.md" 2>/dev/null; then
        git -C "$METHODOLOGY" show "$c58sha:HANDOFFS.md" > "$H58/real-$s58.md"
        out58="$("$BIN/check-handoff" --file "$H58/real-$s58.md" 2>&1)"   # captured, never piped into grep -q: pipefail would fail it on the checker's own exit 1
        [ "$(c58 "$H58/real-$s58.md")" = "1" ] && [[ "$out58" == *"begins with '$tok58'"* ]] \
            && pass "check-handoff: $s58's slot, as committed in $c58sha, is reported ('$tok58')" \
            || fail "check-handoff: $s58's slot, as committed in $c58sha, is not reported as '$tok58'"
    else
        skip "check-handoff: $s58's slot needs commit $c58sha (a full-history canonical checkout); not exercised"
    fi
done
# And nothing that is true today: the live ledger and every shard read with no newest-slot finding.
n58=0; shards58=0
for s in "$METHODOLOGY"/HANDOFFS.md "$METHODOLOGY"/docs/archive/HANDOFFS-*.md; do
    [ -f "$s" ] || continue
    shards58=$((shards58+1)); n58=$((n58 + $(c58 "$s")))
done
[ "$n58" = "0" ] && [ "$shards58" -gt 100 ] && pass "check-handoff: $shards58 real ledger files read with no newest-slot finding" \
    || fail "check-handoff: $n58 newest-slot finding(s) across $shards58 real ledger files (wanted 0 across more than 100)"
rm -rf "$H58"

echo "== Test 59: check-handoff --all reads every older receipt's commit: answer slot, in the everyday run's words (BL-128, RED-first) =="
# The answer-slot rule (Test 25) was wired into the everyday run only: `main()`'s --all branch returned before `check_answer_slots`,
# so --all exited 0 on a ledger whose older receipt names `94375552`, and the check a session runs right after its claim (the claim is
# what makes the predecessor's receipt older) could not see an unreconciled slot. Three statements said it could: BL-127's option (e),
# the reader table in BACKLOG-DETAIL.md, and S363's own claim-time check. The fix makes them true rather than rewording them, so --all
# calls `check_answer_slots` with the same scope as the everyday run (every receipt below the newest; every block under --archived),
# prints the same rows in the same words (so nslot() counts them) and the same reconcile note. Reuses Test 56's runner t56 and fm56,
# s56 (a Phase 1B stub), nslot from Test 25, and r58 from Test 58.
H59="$(mktemp -d)"
W59="receipt S3 (2026-10-01) names no commit sha in its \`commit:\` answer slot: '94375552'"
{ fm56; r58 S4 abc1234; r58 S3 94375552; } > "$H59/older.md"
t56 "baseline: the everyday run reports an older receipt's decimal slot"                             1 "$W59" "$H59/older.md"
t56 "--all reports it too, in the same words (S364's fixture: exit 0 before BL-128)"                1 "$W59" "$H59/older.md" --all
[ "$(nslot "$H59/older.md" --all)" = "1" ] && [ "$(nslot "$H59/older.md")" = "1" ] \
    && pass "check-handoff: the older receipt is reported once under --all and once in the everyday run" \
    || fail "check-handoff: the older receipt gave $(nslot "$H59/older.md" --all) answer-slot finding(s) under --all and $(nslot "$H59/older.md") in the everyday run, wanted 1 and 1"
t56 "--all prints the reconcile note the everyday run prints"                                       1 "git log --all --full-history" "$H59/older.md" --all
t56 "the everyday run still prints it (one function prints the note for both modes)"               1 "git log --all --full-history" "$H59/older.md"
t56 "--all counts the slot finding in its header (1 issue across 2 receipts)"                       1 "check-handoff --all: FAIL — 1 issue(s) across 2 receipt(s)" "$H59/older.md" --all
{ fm56; r58 S4 abc1234; r58 S3 'this commit — the work'; } > "$H59/prose.md"
t56 "--all reports the 'this commit' dialect, which names no sha at all"                            1 "answer slot: 'this commit — the work'" "$H59/prose.md" --all
{ fm56; r58 S4 abc1234; r58 S3 abc1234 | grep -v '^commit:'; r58 S2 abc1234; } > "$H59/nokey.md"
t56 "--all: a missing commit: key below the newest is a finding, absence is not a pass"             1 "receipt S3 (2026-10-01) names no commit sha in its \`commit:\` answer slot: ''" "$H59/nokey.md" --all
{ fm56; r58 S4 abc1234; r58 S3 94375552; r58 S2 6200587; r58 S1 abc1234; } > "$H59/two.md"
[ "$(nslot "$H59/two.md" --all)" = "2" ] \
    && pass "check-handoff: two unreconciled older receipts are two findings under --all, once each" \
    || fail "check-handoff: two unreconciled older receipts gave $(nslot "$H59/two.md" --all) finding(s) under --all, wanted 2"
{ fm56; r58 S4 abc1234; r58 S3 abc1234; r58 S2 abc1234; } > "$H59/ok.md"
t56 "control: --all passes a ledger whose older receipts all lead with a sha"                       0 "check-handoff --all: OK" "$H59/ok.md" --all
{ fm56; r58 S4 pending; r58 S3 abc1234; } > "$H59/pending.md"
t56 "control: --all leaves the NEWEST receipt's commit: pending alone (the deferral the template permits)" 0 "check-handoff --all: OK" "$H59/pending.md" --all
{ fm56; r58 S4 'this commit, the close-out'; r58 S3 abc1234; } > "$H59/this.md"
t56 "control: --all leaves the newest receipt's prose slot alone (the exemption reads no value)"    0 "check-handoff --all: OK" "$H59/this.md" --all
{ fm56; r58 S4 abc1234; s56 S3; r58 S2 abc1234; } > "$H59/stub-below.md"
t56 "an older Phase 1B stub is the pending rule's finding under --all"                              1 "receipt still pending" "$H59/stub-below.md" --all
[ "$(nslot "$H59/stub-below.md" --all)" = "0" ] \
    && pass "check-handoff: an older stub is not reported a second time by the answer-slot rule under --all" \
    || fail "check-handoff: an older stub gave $(nslot "$H59/stub-below.md" --all) answer-slot finding(s) under --all, wanted 0"
out59="$("$BIN/check-handoff" --file "$H59/stub-below.md" --all 2>&1)"   # captured, never piped into grep -q: pipefail would fail it on the checker's own exit 1
[[ "$out59" != *"full-history"* ]] \
    && pass "check-handoff: the reconcile note is printed only when a slot finding is" \
    || fail "check-handoff: --all printed the reconcile note for a ledger with no slot finding"
{ fm56; r58 S4 94375552; r58 S3 abc1234; } > "$H59/shard.md"
[ "$(nslot "$H59/shard.md" "--all --archived")" = "1" ] && [ "$(nslot "$H59/shard.md" --archived)" = "1" ] \
    && pass "check-handoff: --all --archived reads a shard's first block, as --archived does (once)" \
    || fail "check-handoff: the shard's first block gave $(nslot "$H59/shard.md" "--all --archived") finding(s) under --all --archived and $(nslot "$H59/shard.md" --archived) under --archived, wanted 1 and 1"
t56 "control: --all --archived passes a shard whose every block leads with a sha"                   0 "check-handoff --all: OK" "$H59/ok.md" --all --archived
# The real moment: the S362 claim made S361's receipt older, with the slot `94375552` S361 had passed at close-out. The everyday run
# read it; --all did not, and printed only the pending-receipt error the claim's own stub raises.
c59=e8ffbf5961ae
if git -C "$METHODOLOGY" cat-file -e "$c59:HANDOFFS.md" 2>/dev/null; then
    git -C "$METHODOLOGY" show "$c59:HANDOFFS.md" > "$H59/real-s362-claim.md"
    [ "$(nslot "$H59/real-s362-claim.md" --allow-pending)" = "1" ] && [ "$(nslot "$H59/real-s362-claim.md" "--all --allow-pending")" = "1" ] \
        && pass "check-handoff: S361's slot, as it stood in the S362 claim $c59, is read by --all as well as by the everyday run" \
        || fail "check-handoff: the S362 claim $c59 gave $(nslot "$H59/real-s362-claim.md" --allow-pending) answer-slot finding(s) in the everyday run and $(nslot "$H59/real-s362-claim.md" "--all --allow-pending") under --all, wanted 1 and 1"
else
    skip "check-handoff: the S362 claim needs commit $c59 (a full-history canonical checkout); not exercised"
fi
# And nothing that is true today is disturbed: on the live ledger and every frozen shard --all reads exactly what the everyday run reads.
# Both read 0 there (every real older receipt names a sha), so this is a control and not a tooth: the teeth are the fixtures above and
# the S362 claim.
mism59=0; files59=0; tot59=0
for s in "$METHODOLOGY"/HANDOFFS.md "$METHODOLOGY"/docs/archive/HANDOFFS-*.md; do
    [ -f "$s" ] || continue
    files59=$((files59+1))
    if [ "$s" = "$METHODOLOGY/HANDOFFS.md" ]; then e59="--allow-pending"; else e59="--archived"; fi
    a59="$(nslot "$s" "$e59")"; b59="$(nslot "$s" "--all $e59")"; tot59=$((tot59 + a59))
    [ "$a59" = "$b59" ] || { mism59=$((mism59+1)); echo "    $s: everyday run $a59, --all $b59"; }
done
[ "$mism59" = "0" ] && [ "$files59" -gt 100 ] && pass "check-handoff: control: --all and the everyday run read the same answer slots on all $files59 real ledger files ($tot59 findings each)" \
    || fail "check-handoff: --all and the everyday run differ on $mism59 of $files59 real ledger files (wanted 0 of more than 100)"
[ "$(nslot "$METHODOLOGY/HANDOFFS.md" "--all --allow-pending")" = "0" ] \
    && pass "check-handoff: control: the live ledger has no unreconciled older slot under --all" \
    || fail "check-handoff: the live ledger has $(nslot "$METHODOLOGY/HANDOFFS.md" "--all --allow-pending") unreconciled older slot(s) under --all"
rm -rf "$H59"

echo "== Test 60: check-handoff refuses a ledger over its 65,536 B ceiling, in the everyday run close-out makes after writing the receipt (BL-126, RED-first) =="
# CEILING_BYTES (65,536 B, mirrored by `.context-budget.json`'s max_bytes for this ledger) was read by one assertion, Test 39's A1 fit, and compared
# with the file by nothing. The file passed it at 8 commits in 5 sessions between 2026-10-15 and 2026-10-22 (S327, S328, S331, S332 and S362; S362's
# close-out 515b3a7e left 68,763 B, 3,227 B over) and no check said so. A quality gate could not have: a session's gate run reads the committed tree
# at its work commit (S362: 745406dc, 59,818 B, under), and the receipt that grows the file by about 8.8 KB is written after it. So the finding lives
# where close-out reads the FINAL file, the everyday run, and, like the record budget (Test 38), not under --all: Test 34's presence control reads
# --all's exit code on the live ledger, and a union over every check would turn it red for a size reason. The size is judged in bytes (st_size, the
# figure `wc -c` and context_budget.py print), whatever the status of the newest receipt, so a claim that finds the ledger left over is told at once.
# A shard (--archived) is frozen and is not under the live ledger's ceiling. Reuses Test 56's runner t56 and fm56 and s56, nslot from Test 25, nloc from
# Test 33, c57 from Test 57, r58 and c58 from Test 58, and const39 from Test 39.
H60="$(mktemp -d)"
CEIL60="$(const39 "$BIN/check-handoff" CEILING_BYTES)"
BUD60="$(const39 "$BIN/check-handoff" RECORD_BUDGET_BYTES)"
fmt60() { python3 -I -c 'import sys; print(f"{int(sys.argv[1]):,}")' "$1"; }
body60() {  # the receipts after the padding: two complete ones, or (with an argument) a Phase 1B stub over one
    if [ -n "${1-}" ]; then s56 S5; r58 S4 abc1234; else r58 S4 abc1234; r58 S3 abc1234; fi
}
mk60() {  # mk60 FILE TARGET-BYTES [stub]: a clean ledger whose front matter is padded so the file is exactly TARGET-BYTES long
    local base
    base="$({ fm56; body60 "${3-}"; } | wc -c | tr -d ' ')"
    { fm56; python3 -I -c 'import sys; sys.stdout.write("x" * (int(sys.argv[1]) - 2) + "\n\n")' $(( $2 - base )); body60 "${3-}"; } > "$1"
}
c60() { "$BIN/check-handoff" --file "$1" "${@:2}" 2>&1 | grep -c '^  error: .* B, over the .* B ceiling by'; }
if [[ "$CEIL60" =~ ^[0-9]+$ ]] && [[ "$BUD60" =~ ^[0-9]+$ ]]; then
    pass "parse control: CEILING_BYTES and RECORD_BUDGET_BYTES are named and readable in check-handoff ($CEIL60, $BUD60)"
else
    fail "parse control: CEILING_BYTES or RECORD_BUDGET_BYTES was not found in check-handoff"; CEIL60=65536; BUD60=12288
fi
CF60="$(fmt60 "$CEIL60")"
mk60 "$H60/at.md" "$CEIL60"
[ "$(wc -c < "$H60/at.md" | tr -d ' ')" = "$CEIL60" ] \
    && pass "fixture control: at.md is exactly $CEIL60 B, the ceiling" \
    || fail "fixture control: at.md is $(wc -c < "$H60/at.md" | tr -d ' ') B, wanted $CEIL60"
t56 "control: a ledger exactly AT the ceiling passes"                                              0 "check-handoff: OK" "$H60/at.md"
mk60 "$H60/one.md" $(( CEIL60 + 1 ))
t56 "a ledger one byte over is reported, naming the file, its size, the ceiling and the overshoot"  1 "one.md is $(fmt60 $(( CEIL60 + 1 ))) B, over the $CF60 B ceiling by 1 B" "$H60/one.md"
mk60 "$H60/s362.md" 68763
t56 "S362's close-out size, 68,763 B, is reported with its overshoot"                               1 "s362.md is 68,763 B, over the $CF60 B ceiling by $(fmt60 $(( 68763 - CEIL60 ))) B" "$H60/s362.md"
python3 -I -c 'import sys; sys.stdout.buffer.write(("é" * int(sys.argv[1]) + "\n\n").encode("utf-8"))' 33000 > "$H60/pad-multibyte"
{ fm56; cat "$H60/pad-multibyte"; body60; } > "$H60/chars.md"
read -r bytes60 chars60 < <(python3 -I -c 'import sys; b = open(sys.argv[1], "rb").read(); print(len(b), len(b.decode("utf-8")))' "$H60/chars.md")
[ "$chars60" -lt "$CEIL60" ] && [ "$bytes60" -gt "$CEIL60" ] \
    && pass "fixture control: chars.md is $chars60 characters (under the ceiling) and $bytes60 bytes (over it)" \
    || fail "fixture control: chars.md is $chars60 characters and $bytes60 bytes, wanted characters < $CEIL60 < bytes"
t56 "the unit is bytes, not characters: a ledger of 2-byte characters under the ceiling in characters is reported" 1 "chars.md is $(fmt60 "$bytes60") B, over the $CF60 B ceiling" "$H60/chars.md"
mk60 "$H60/stub-over.md" $(( CEIL60 + 100 )) stub
t56 "a claim that finds the ledger left over is told at once (the newest receipt is a Phase 1B stub)" 1 "stub-over.md is $(fmt60 $(( CEIL60 + 100 ))) B, over the $CF60 B ceiling by 100 B" "$H60/stub-over.md" --allow-pending
t56 "the finding is a block of its own, headed by the ceiling"                                         1 "check-handoff: FAIL — the file is over its $CF60 B ceiling in" "$H60/one.md"
t56 "the note names the way out: the trimmer's --cut 3 (no --force: the SRF refusal is gone)"       1 "(--cut 3 at this" "$H60/one.md"
t56 "the note points at the retention rule in the front matter, not at a path"                       1 "front matter" "$H60/one.md"
[ "$(nslot "$H60/one.md")" = "0" ] && [ "$(nloc "$H60/one.md")" = "0" ] && [ "$(c57 "$H60/one.md")" = "0" ] && [ "$(c58 "$H60/one.md")" = "0" ] && [ "$(c60 "$H60/one.md")" = "1" ] \
    && pass "check-handoff: the finding begins with the file name, so the answer-slot, locator, key_files and commit: counters cannot absorb it" \
    || fail "check-handoff: the size finding is absorbed by (or absorbs) another counter's rows"
out60="$("$BIN/check-handoff" --file "$H60/one.md" 2>&1)"   # captured, never piped into grep -q: pipefail would fail it on the checker's own exit
[ "$(grep -c '^  error: one.md is ' <<< "$out60")" = "1" ] \
    && pass "check-handoff: the error line begins with the file's name, the directory being in the heading above it" \
    || fail "check-handoff: the error line does not begin with the file's name"
t56 "limit, stated: --all does not read the file's size (Test 34's presence control reads --all's exit)" 0 "check-handoff --all: OK" "$H60/one.md" --all
t56 "limit, stated: a shard (--archived) is frozen and is not under the live ledger's ceiling"        0 "check-handoff: OK" "$H60/one.md" --archived
out60="$("$BIN/check-handoff" --file "$H60/one.md" --archived 2>&1)"   # captured, never piped into grep -q: pipefail would fail it on the checker's own exit
[[ "$out60" == *"file size not checked (--archived"* ]] \
    && pass "check-handoff: --archived states that the size was not checked, in words, and prints no figure" \
    || fail "check-handoff: --archived did not state that the size was not checked"
mk60 "$H60/small.md" 20000
out60="$("$BIN/check-handoff" --file "$H60/small.md" 2>&1)"
[[ "$out60" == *"file size: 20,000 B of $CF60 B ceiling; $(fmt60 $(( CEIL60 - 20000 ))) B left, room for $(( (CEIL60 - 20000) / BUD60 )) more record(s) at the $(fmt60 "$BUD60") B record budget"* ]] \
    && pass "check-handoff: the OK line prints the headroom as a count of records that fit, not a share of the total" \
    || fail "check-handoff: the OK line does not print the headroom as a count of records: $(grep -c 'file size' <<< "$out60") line(s) mention it"
mk60 "$H60/tight.md" $(( CEIL60 - 1239 ))
out60="$("$BIN/check-handoff" --file "$H60/tight.md" 2>&1)"
[[ "$out60" == *"1,239 B left, room for 0 more record(s)"* ]] \
    && pass "check-handoff: 1,239 B short of the ceiling reads 0 records fit, not 98% (fork Learning #63's own case, S365's close-out)" \
    || fail "check-handoff: a ledger 1,239 B short of the ceiling does not read 'room for 0 more record(s)'"
out60="$("$BIN/check-handoff" --file "$H60/at.md" 2>&1)"
[[ "$out60" == *"file size: $CF60 B of $CF60 B ceiling; 0 B left, room for 0 more record(s)"* ]] \
    && pass "check-handoff: exactly at the ceiling passes and reads 0 B left" \
    || fail "check-handoff: the at-ceiling headroom line is wrong"
# The real history: the close-out commits that left the ledger over, as each was committed.
for tri60 in "S362:515b3a7e:68763" "S327:981c33a4:72291" "S328:91bea10f:84380" "S331:34366cb8:71481" "S332:36a466aa:80594"; do
    IFS=: read -r s60 sha60 sz60 <<< "$tri60"
    if git -C "$METHODOLOGY" cat-file -e "$sha60:HANDOFFS.md" 2>/dev/null; then
        git -C "$METHODOLOGY" show "$sha60:HANDOFFS.md" > "$H60/real-$s60.md"
        out60="$("$BIN/check-handoff" --file "$H60/real-$s60.md" 2>&1)"   # captured, never piped into grep -q
        [ "$(c60 "$H60/real-$s60.md")" = "1" ] && [[ "$out60" == *"real-$s60.md is $(fmt60 "$sz60") B, over the $CF60 B ceiling by $(fmt60 $(( sz60 - CEIL60 ))) B"* ]] \
            && pass "check-handoff: $s60's ledger, as committed in $sha60, is reported ($(fmt60 "$sz60") B)" \
            || fail "check-handoff: $s60's ledger, as committed in $sha60, is not reported at $(fmt60 "$sz60") B"
    else
        skip "check-handoff: $s60's ledger needs commit $sha60 (a full-history canonical checkout); not exercised"
    fi
done
# And the states that were under it, among them the tree S362's own gate run read: why a gate there was blind.
for tri60 in "S362-gate-run:745406dc:59818" "S364:899bc756:54891" "S365:008d9775:64297"; do
    IFS=: read -r s60 sha60 sz60 <<< "$tri60"
    if git -C "$METHODOLOGY" cat-file -e "$sha60:HANDOFFS.md" 2>/dev/null; then
        git -C "$METHODOLOGY" show "$sha60:HANDOFFS.md" > "$H60/under-$s60.md"
        [ "$(wc -c < "$H60/under-$s60.md" | tr -d ' ')" = "$sz60" ] && [ "$(c60 "$H60/under-$s60.md" --allow-pending)" = "0" ] \
            && pass "check-handoff: control: $s60's ledger ($sha60, $(fmt60 "$sz60") B) is under the ceiling and is not reported" \
            || fail "check-handoff: control: $s60's ledger ($sha60) was reported, or is not $sz60 B"
    else
        skip "check-handoff: $s60's ledger needs commit $sha60 (a full-history canonical checkout); not exercised"
    fi
done
if [ -f "$H60/under-S365.md" ]; then
    out60="$("$BIN/check-handoff" --file "$H60/under-S365.md" --allow-pending 2>&1)"
    [[ "$out60" == *"file size: 64,297 B of $CF60 B ceiling; 1,239 B left, room for 0 more record(s)"* ]] \
        && pass "check-handoff: S365's real close-out ledger (008d9775) reads 1,239 B left and room for 0 more records" \
        || fail "check-handoff: S365's real close-out ledger does not read 1,239 B left and room for 0 records"
fi
# And nothing that is true today: the live ledger, and every frozen shard under --archived (some of them are over the ceiling).
[ "$(c60 "$METHODOLOGY/HANDOFFS.md" --allow-pending)" = "0" ] \
    && pass "check-handoff: control: the live ledger is under its ceiling ($(wc -c < "$METHODOLOGY/HANDOFFS.md" | tr -d ' ') B)" \
    || fail "check-handoff: the live ledger is over its $CF60 B ceiling ($(wc -c < "$METHODOLOGY/HANDOFFS.md" | tr -d ' ') B): trim it"
n60=0; shards60=0; over60=0
for s in "$METHODOLOGY"/docs/archive/HANDOFFS-*.md; do
    [ -f "$s" ] || continue
    shards60=$((shards60+1)); n60=$((n60 + $(c60 "$s" --archived)))
    [ "$(wc -c < "$s" | tr -d ' ')" -gt "$CEIL60" ] && over60=$((over60+1))
done
[ "$n60" = "0" ] && [ "$shards60" -gt 100 ] && [ "$over60" -gt 0 ] \
    && pass "check-handoff: $shards60 frozen shards read with no size finding under --archived ($over60 of them are over the ceiling)" \
    || fail "check-handoff: $n60 size finding(s) across $shards60 shards, $over60 over the ceiling (wanted 0 across more than 100, with at least one over)"
# Written to a temp file and run from there, never inside $( ): bash 3.2 reads a heredoc body
# inside a command substitution as shell text, and a quote or backtick in it can mangle it (Test 65).
CB60_PY="$(mktemp)"
cat > "$CB60_PY" <<'PY60'
import json, sys
try:
    cfg = json.load(open(sys.argv[1], encoding="utf-8"))
except (OSError, ValueError):
    cfg = {}
print(next((f.get("max_bytes", "") for f in cfg.get("files", []) if f.get("path") == "HANDOFFS.md"), ""))
PY60
cb60="$(python3 -I "$CB60_PY" "$METHODOLOGY/.context-budget.json")"
rm -f "$CB60_PY"
if [ -n "$cb60" ]; then
    [ "$cb60" = "$CEIL60" ] \
        && pass "check-handoff: control: CEILING_BYTES ($CEIL60) equals .context-budget.json's max_bytes for the ledger, so the two copies cannot drift apart" \
        || fail "check-handoff: CEILING_BYTES is $CEIL60 and .context-budget.json's max_bytes for the ledger is $cb60"
else
    skip "check-handoff: the ceiling's mirror needs .context-budget.json with an entry for the ledger (a canonical checkout); not exercised"
fi
rm -rf "$H60"

echo "== Test 61: status says when its source has no history, instead of reading a file that is only behind as locally modified (BL-122, RED-first) =="
# A file that matches no version in the source's history is a local edit only if that history is all there. Test 48
# made bin/sync say so for a shallow clone and for a tree with no .git; bin/status kept the old reading, so against the
# same sources a clean project's older files read "locally modified" (S343: 21 rows against a depth-1 clone of this
# repository, all 21 "N versions behind" against a full one) and nothing in the output named the source. Such a row now
# reads "unknown (source history incomplete)", and one note before the table names the cause and the command that repairs
# it. The two tools carry separate copies of the test, so the cause sentences are pinned here against bin/sync's own
# output. Reuses Test 41's fixture (mh_fixture: $M, $F, $D; v1 is the root version, merely behind) and Test 48's three
# sources, then a --source=github run over the shallow one (its clone is shallow too, so the way out names another source).
mh_fixture
P="$(mktemp_project)"
"$M/bin/sync" "$P" --mode=commit --source=local >/dev/null
R61=SESSION_RUNNER.md
H="$(cd "$(mktemp -d)" && pwd -P)"  # resolved, as bin/status prints its own root (/var is /private/var on macOS)
git clone -q --depth 1 "file://$M" "$H/shallow"  # file://, or git copies the repository and ignores --depth
git clone -q --depth 2 "file://$M" "$H/shallow2"  # depth 2 reaches both of the merge's parents
N61="$(git -C "$H/shallow2" rev-list --count HEAD)"
mkdir "$H/tarball"; git -C "$M" archive HEAD | tar -x -C "$H/tarball"
[ "$(git -C "$H/shallow" rev-parse --is-shallow-repository)" = "true" ] && [ "$(git -C "$H/shallow2" rev-parse --is-shallow-repository)" = "true" ] \
    && [ ! -e "$H/tarball/.git" ] && cmp -s "$H/shallow/bin/status" "$BIN/status" && cmp -s "$H/shallow2/bin/status" "$BIN/status" \
    && cmp -s "$H/tarball/bin/status" "$BIN/status" \
    && pass "fixture: two shallow clones and a tree with no .git, each carrying the status under test" \
    || fail "fixture: a clone is not shallow, the tree has a .git, or a copy of bin/status differs"
st61() {  # st61 <source tree> <content of $D> <1 if the runner is edited here>: the status output over the project
    printf '%s\n' "$2" > "$P/$D"
    cp "$M/starter-kit/$R61" "$P/$R61"
    [ "$3" = "1" ] && echo "# local edit" >> "$P/$R61"
    "$1/bin/status" --source=local "$P" 2>&1
}
row61() {  # row61 <output> <file>: the Status cell of that file's row
    awk -v d="$2" '$2 == d { $1 = $2 = $3 = ""; sub(/^ +/, ""); sub(/ +$/, ""); print }' <<<"$1"
}
tab61() {  # tab61 <output>: the project's rows but the two this test edits, padding stripped (the widest cell sets it)
    grep "^$(basename "$P") " <<<"$1" | grep -Ev " ($D|$R61) " | sed 's/ *$//'
}
FULL61="$(st61 "$M" v1 1)"
[ "$(row61 "$FULL61" "$D")/$(row61 "$FULL61" "$R61")" = "3 versions behind/locally modified" ] \
    && pass "control: a full-history source reads v1 as '3 versions behind' and the edited runner as 'locally modified'" \
    || fail "control: a full-history source reads v1 '$(row61 "$FULL61" "$D")' and the edited runner '$(row61 "$FULL61" "$R61")'"
[ "$(grep -c '^note:' <<<"$FULL61")" = "0" ] \
    && pass "control: a full-history source prints no note" || fail "control: a full-history source printed a note"
chk61() {  # chk61 <source tree> <the cause, in bin/sync's words> <the command that repairs it> <what>
    local out sout nl tl
    out="$(st61 "$1" v1 1)"
    [ "$(row61 "$out" "$D")/$(row61 "$out" "$R61")" = "unknown (source history incomplete)/unknown (source history incomplete)" ] \
        && pass "$4: both files read 'unknown (source history incomplete)'" \
        || fail "$4: v1 reads '$(row61 "$out" "$D")' and the edited runner '$(row61 "$out" "$R61")'"
    [ "$(grep -c 'locally modified' <<<"$out")" = "0" ] \
        && pass "$4: no row reads 'locally modified'" || fail "$4: a row still reads 'locally modified'"
    grep -qF "$2" <<<"$out" && pass "$4: the note says '$2'" || fail "$4: no '$2' in the output: $out"
    sout="$("$1/bin/sync" "$P" --source=local 2>&1)"
    grep -qF "$2" <<<"$sout" && pass "$4: bin/sync's refusal says the same '$2'" || fail "$4: bin/sync's refusal lacks '$2': $sout"
    grep -qxF "    $3" <<<"$out" && pass "$4: the note gives the command that repairs it" || fail "$4: no '$3' line in the output"
    grep -qF 'The 2 files marked "unknown" below could be either.' <<<"$out" \
        && pass "$4: the note counts the files it makes unknown" || fail "$4: the note does not say how many files are unknown"
    nl="$(grep -n '^note:' <<<"$out" | head -1 | cut -d: -f1)"; tl="$(grep -n '^Project ' <<<"$out" | head -1 | cut -d: -f1)"
    [ -n "$nl" ] && [ -n "$tl" ] && [ "$nl" -lt "$tl" ] \
        && pass "$4: the note comes before the table" || fail "$4: the note is at line '$nl', the table at '$tl'"
    [ "$(tab61 "$out")" = "$(tab61 "$FULL61")" ] \
        && pass "$4: every other row reads as it does against the full source" || fail "$4: another row changed"
}
chk61 "$H/shallow" "is shallow (1 commit)" "git -C $H/shallow fetch --unshallow" "shallow source"
chk61 "$H/shallow2" "is shallow ($N61 commits)" "git -C $H/shallow2 fetch --unshallow" "a deeper shallow source"
chk61 "$H/tarball" "has no git history (no .git in $H/tarball)" "git clone ${METHODOLOGY_SOURCE_URL:-https://github.com/KJ5HST/methodology.git}" "source with no .git"
# What the history can still answer stays answered, and a note with nothing to say is not printed.
OUT61="$(st61 "$H/shallow2" v4side 0)"
[ "$(row61 "$OUT61" "$D")" = "1 version behind" ] && [ "$(grep -c '^note:' <<<"$OUT61")" = "0" ] \
    && pass "a version the shallow source still holds reads '1 version behind', and with no unknown row there is no note" \
    || fail "shallow source, v4side: reads '$(row61 "$OUT61" "$D")' with $(grep -c '^note:' <<<"$OUT61") note(s)"
OUT61="$(st61 "$H/tarball" v5 0)"
[ "$(row61 "$OUT61" "$D")" = "current" ] && [ "$(grep -c '^note:' <<<"$OUT61")" = "0" ] \
    && pass "a source with no .git reads the canonical version as 'current', with no note" \
    || fail "source with no .git, v5: reads '$(row61 "$OUT61" "$D")' with $(grep -c '^note:' <<<"$OUT61") note(s)"
# --source=github clones its URL for the run. A URL that serves a shallow repository gives a shallow clone, which is
# gone when the run ends, so the way out is another source, not a command to deepen it. One file is unknown here.
printf 'v1\n' > "$P/$D"; cp "$M/starter-kit/$R61" "$P/$R61"
OUT61="$(METHODOLOGY_SOURCE_URL="file://$H/shallow" "$BIN/status" --source=github "$P" 2>&1)"
[ "$(row61 "$OUT61" "$D")" = "unknown (source history incomplete)" ] && grep -qF "is shallow (1 commit)" <<<"$OUT61" \
    && pass "--source=github over a shallow URL: v1 reads 'unknown (source history incomplete)' and the note says 'is shallow (1 commit)'" \
    || fail "--source=github over a shallow URL: v1 reads '$(row61 "$OUT61" "$D")': $OUT61"
grep -qxF "  Compare against a full clone of it instead, with --source=local." <<<"$OUT61" \
    && pass "--source=github over a shallow URL: the way out names --source=local, not a command to deepen a clone that is gone" \
    || fail "--source=github over a shallow URL: no 'Compare against a full clone' line"
grep -qF 'The 1 file marked "unknown" below could be either.' <<<"$OUT61" \
    && pass "the note reads in the singular for one unknown file" || fail "the note does not read 'The 1 file marked' for one unknown file"
rm -rf "$M" "$H" "$P"

echo "== Test 62: check-handoff's answer-slot note quotes the spec's own words and asserts no promise the spec deleted (RED-first) =="
# The note under an answer-slot finding said "the spec (starter-kit/HANDOFFS.md:64, :78-79) says the next session reconciles `commit:`
# to a real sha". The distributed spec stopped saying that on 2026-08-10 (33d8c640; upstream PR #69 deleted the promise, 2026-08-12) and now
# calls `pending` "a legitimate resting value ... not a promise a later session owes". The note stayed for 83 days, printed in every red run,
# and S407 found it only while counting 305 older slots in 10 adopter ledgers. A line number cannot be checked against the words it points
# at, so the note now QUOTES the spec and this test asserts the quotation is in the spec: when the spec's position changes, this goes red
# and the note is revisited. The rule itself is unchanged (Test 25 and Test 59 hold it): it is this ledger's, stricter than the spec's.
# Reuses two_block_ledger and nslot from Test 25.
H62="$(mktemp -d)"
two_block_ledger 'pending' > "$H62/two.md"
[ "$(nslot "$H62/two.md")" = "1" ] \
    && pass "check-handoff: control: an older receipt reading 'pending' gives one answer-slot finding, so the note is printed" \
    || fail "check-handoff: the control ledger gave $(nslot "$H62/two.md") answer-slot finding(s), wanted 1"
NOTE62="$("$BIN/check-handoff" --file "$H62/two.md" 2>&1 | grep -A8 '^  note:')"
Q62="$(grep -o '"[^"]*"' <<<"$NOTE62" | head -1 | tr -d '"')"
[ -n "$Q62" ] && tr -s '\n ' '  ' < "$STARTER/HANDOFFS.md" | grep -qF "$Q62" \
    && pass "check-handoff: the note's quoted words ('$Q62') are in starter-kit/HANDOFFS.md" \
    || fail "check-handoff: the note quotes '$Q62', which is not in starter-kit/HANDOFFS.md (or the note quotes nothing)"
grep -qi 'reconcile' <<<"$NOTE62" \
    && fail "check-handoff: the note still speaks of reconciling, a promise the spec no longer makes: $NOTE62" \
    || pass "check-handoff: the note asserts no reconcile-by-the-next-session promise"
[ "$(grep -c 'HANDOFFS\.md:64' "$BIN/check-handoff")" = "0" ] \
    && pass "check-handoff: its source cites no 'HANDOFFS.md:64', the line the deleted promise stood on" \
    || fail "check-handoff: its source still cites 'HANDOFFS.md:64' ($(grep -c 'HANDOFFS\.md:64' "$BIN/check-handoff") place(s))"
rm -rf "$H62"

echo "== Test 63: the spec's 'Size, and when to archive' section promises nothing the spec deleted and names no rule only this repository's checker has (RED-first) =="
# starter-kit/HANDOFFS.md said, in that section, that a `commit:` slot may be reconciled inside an archived receipt "because that field was
# always going to be filled by a later session" (the promise upstream PR #69 deleted from the spec's main text on 2026-08-12, which still says
# `pending` is "a legitimate resting value ... not a promise a later session owes"), and that "an answer-slot rule" and "a locator-form rule"
# read the older receipts. Both rules live only in THIS repository's bin/check-handoff (upstream's has neither; no open pull request head
# carries either). The sentences were written 2026-09-02, after the main text, and stood for 59 days; S408 found them while fixing the checker's
# note (Test 62). A later resync from upstream would bring the old sentence back silently, so the words are pinned here, in the SPEC and not in
# the checker. The control is the lead the other assertions are about, so a renamed bullet cannot make them vacuous.
S63="$(tr -s '\n ' '  ' < "$STARTER/HANDOFFS.md")"
grep -qF 'A shard freezes' <<<"$S63" \
    && pass "spec: control: the archive section still has its 'A shard freezes' bullet, so the assertions below read the right text" \
    || fail "spec: no 'A shard freezes' bullet in starter-kit/HANDOFFS.md; renamed? the assertions below would be vacuous"
grep -qF 'filled by a later session' <<<"$S63" \
    && fail "spec: starter-kit/HANDOFFS.md still says a commit: slot is 'filled by a later session', the promise it deleted" \
    || pass "spec: it says no later session fills a commit: slot in"
{ grep -qF 'answer-slot rule' <<<"$S63" || grep -qF 'locator-form rule' <<<"$S63"; } \
    && fail "spec: starter-kit/HANDOFFS.md names an 'answer-slot rule' or a 'locator-form rule', which only this repository's bin/check-handoff has" \
    || pass "spec: it names neither the answer-slot rule nor the locator-form rule, which only this repository's checker has"
grep -qF 'A `pending` there stays `pending`' <<<"$S63" \
    && pass "spec: a shard says a 'pending' commit: slot stays 'pending' there" \
    || fail "spec: the 'A shard freezes' bullet does not say a pending commit: slot stays pending in a shard"

echo "== Test 64: status and sync give the same answer when git's log.follow is true (BL-136, RED-first) =="
# With the user setting log.follow=true, git log given ONE path follows renames and lists no merge commit, so a
# version that exists only as a merge's result counted as nobody's: bin/sync refused an unedited file as a local
# modification, and bin/status called it "locally modified". Test 41's repo has no such version (each of its
# versions is also an ordinary commit's), so two are added here: m1, resolved in a merge on main's own line (the
# first-parent walk still sees it, so only sync was wrong), and m2, resolved in a merge on a side branch that main
# did not take (both tools were wrong). The setting is passed as GIT_CONFIG_*, which overrides a developer's own
# config in both directions and is itself overridden by the tools' `git -c`.
F=starter-kit/SAFEGUARDS.md
D=SAFEGUARDS.md
T0=1700000000
mh_fixture
t64_resolve() {  # t64_resolve <t> <branch to merge> <resolved content> <message>: a merge whose result is in neither parent
    mh_git "$1" merge -q "$2" -m "$4" >/dev/null 2>&1
    printf '%s\n' "$3" > "$M/$F"; git -C "$M" add "$F"; mh_git "$1" commit -qm "$4"
}
git -C "$M" checkout -qb side3
printf 'v6side\n' > "$M/$F"; mh_git 9 commit -qam s3
git -C "$M" checkout -q main
printf 'v6main\n' > "$M/$F"; mh_git 10 commit -qam c4
t64_resolve 11 side3 m1 mC
printf 'v7\n' > "$M/$F"; mh_git 12 commit -qam c5
git -C "$M" checkout -qb side4
printf 'x1\n' > "$M/$F"; mh_git 13 commit -qam u1
git -C "$M" checkout -qb side5 main
printf 'x2\n' > "$M/$F"; mh_git 14 commit -qam u2
git -C "$M" checkout -q side4
t64_resolve 15 side5 m2 mD
printf 'x3\n' > "$M/$F"; mh_git 16 commit -qam u3
git -C "$M" checkout -q main
mh_git 17 merge -q -s ours side4 -m mE >/dev/null
t64_git() {  # t64_git <true|false> <command...>: run it with log.follow set that way
    local v="$1"; shift
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=log.follow GIT_CONFIG_VALUE_0="$v" "$@"
}
t64_merges() {  # merge commits git's own full walk lists for $F under the setting
    t64_git "$1" git -C "$M" log --full-history --format=%P -- "$F" | awk 'NF > 1' | wc -l | tr -d ' '
}
t64_only_in() {  # how many commits hold the content: counts versions that are in a merge and nowhere else
    git -C "$M" log --all --format=%H | while read -r c; do
        [ "$(git -C "$M" show "$c:$F" 2>/dev/null)" = "$1" ] && echo "$c"
    done | wc -l | tr -d ' '
}
[ "$(cat "$M/$F")/$(t64_only_in m1)/$(t64_only_in m2)" = "v7/1/1" ] \
    && pass "fixture: canonical is v7, and m1 and m2 are each held by one commit, their merge" \
    || fail "fixture: canonical $(cat "$M/$F"), m1 held by $(t64_only_in m1) and m2 by $(t64_only_in m2) commits"
[ "$(t64_merges false)" -gt 0 ] && [ "$(t64_merges true)" = "0" ] \
    && pass "control: the setting is in force and git's full walk lists no merge under it ($(t64_merges false) without)" \
    || fail "control: git's full walk lists $(t64_merges true) merge(s) with log.follow true and $(t64_merges false) with it false"
P="$(mktemp_project)"
t64_git false "$M/bin/sync" "$P" --mode=commit --source=local >/dev/null
t64_status() {  # t64_status <true|false> <content>
    printf '%s\n' "$2" > "$P/$D"
    t64_git "$1" "$M/bin/status" --source=local "$P" \
        | awk -v d="$D" '$2 == d { $1 = $2 = $3 = ""; sub(/^ +/, ""); sub(/ +$/, ""); print }'
}
for v in m1 m2; do
    off="$(t64_status false "$v")"
    [[ "$off" == *behind* ]] \
        && pass "control: without the setting $v reads '$off'" \
        || fail "control: without the setting $v reads '$off', not behind"
    on="$(t64_status true "$v")"
    [ "$on" = "$off" ] && pass "status: $v reads '$on' with log.follow=true, as without it" \
        || fail "status: $v reads '$on' with log.follow=true and '$off' without it"
    printf '%s\n' "$v" > "$P/$D"
    t64_git true "$M/bin/sync" "$P" --source=local >/dev/null 2>&1; rc=$?
    after="$(cat "$P/$D")"
    [ "$rc/$after" = "0/v7" ] && pass "sync: with log.follow=true an unedited $v is upgraded, not refused" \
        || fail "sync: with log.follow=true an unedited $v exits $rc and leaves $after, not 0 and v7"
done
printf 'v7-local\n' > "$P/$D"
t64_git true "$M/bin/sync" "$P" --source=local >/dev/null 2>&1; rc=$?
[ "$rc/$(cat "$P/$D")" = "2/v7-local" ] && pass "control: with log.follow=true a real local edit is still refused" \
    || fail "control: with log.follow=true a local edit exits $rc and leaves $(cat "$P/$D")"
rm -rf "$M" "$P"

echo "== Test 65: no heredoc inside a command substitution: macOS's /bin/bash 3.2 reads its body as shell text (RED-first) =="
# The maintainer, on pull request #99 (2026-12-12): this file did not parse under bash 3.2, the bash
# macOS ships as /bin/bash, so on his machine the suite could not start; bash 5 parses it, so here it
# ran green. Measured: bash 3.2 does not read a heredoc body inside $( ) as opaque text, but scans its
# quotes and backticks as shell. A backslash-quote there is a syntax error `bash -n` sees; a backtick
# inside double quotes can instead MANGLE the body with exit 0 and a clean `bash -n` (Test 38's count,
# measured: the run jumped about 2,000 lines and died on an unset variable). So the rule is no heredoc
# opened inside $( ) at all: write it to a temp file and run that. (a) needs no old bash: a scan counts
# heredocs opened inside $( ) on their own line, in this file and in two controls. (b) where /bin/bash
# is bash 3: this file parses under it, and the dirty control runs there with a clean `bash -n` and a
# wrong answer while the clean control gives the right one. Elsewhere (b) is a SKIP. Not seen: a $( )
# opened on an earlier line than its heredoc.
SCAN65="$(mktemp)"; DIRTY65="$(mktemp)"; CLEAN65="$(mktemp)"
cat > "$SCAN65" <<'PY65'
import re, sys
if sys.argv[1] == "--controls":  # the same body inside $( ) and through a temp file; it prints 3
    body = 'print("A' + chr(96) * 3 + 'B".count("' + chr(96) + '"))\n'
    open(sys.argv[2], "w").write('X="$(python3 - <<' + "'PY'\n" + body + 'PY\n)"\necho "got:$X"\n')
    open(sys.argv[3], "w").write('F="$(mktemp)"\ncat > "$F" <<' + "'PY'\n" + body
                                 + 'PY\nX="$(python3 "$F")"\nrm -f "$F"\necho "got:$X"\n')
    sys.exit(0)
heredoc = re.compile(r"(?<!<)<<(?!<)-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1")
end, hits = None, []
for n, ln in enumerate(open(sys.argv[1], encoding="utf-8").read().split("\n"), 1):
    if end is not None:
        if ln.strip() == end:
            end = None
        continue
    h = heredoc.search(ln)
    if h:
        end = h.group(2)
        before = ln[:h.start()]
        if before.count("$(") > before.count(")"):
            hits.append(n)
print("HD65-TOTAL %d" % len(hits))
for n in hits:
    print("HD65-SITE %d" % n)
PY65
python3 "$SCAN65" --controls "$DIRTY65" "$CLEAN65"
OUT65="$(python3 "$SCAN65" "$BIN/tests.sh")"
[ "$OUT65" = "HD65-TOTAL 0" ] \
    && pass "scan: no heredoc in this file is opened inside a command substitution" \
    || fail "scan: a heredoc is opened inside a command substitution, which bash 3.2 reads as shell text: $(tr '\n' ' ' <<< "$OUT65")"
DOUT65="$(python3 "$SCAN65" "$DIRTY65")"; COUT65="$(python3 "$SCAN65" "$CLEAN65")"
[ "$DOUT65" = "$(printf 'HD65-TOTAL 1\nHD65-SITE 1')" ] && [ "$COUT65" = "HD65-TOTAL 0" ] \
    && pass "control: the scan names the heredoc opened inside \$( ) and passes the same body written to a temp file" \
    || fail "control: the scan read the dirty control as '$(tr '\n' ' ' <<< "$DOUT65")' and the clean one as '$COUT65'"
V65="$( { /bin/bash -c 'echo "${BASH_VERSINFO[0]}"'; } 2>/dev/null )"
if [ "$V65" = "3" ]; then
    /bin/bash -n "$BIN/tests.sh" >/dev/null 2>&1; rc65=$?
    [ "$rc65" = "0" ] && pass "this file parses under /bin/bash $(/bin/bash -c 'echo $BASH_VERSION')" \
        || fail "this file does not parse under /bin/bash $(/bin/bash -c 'echo $BASH_VERSION') (bash -n exits $rc65)"
    /bin/bash -n "$DIRTY65" >/dev/null 2>&1; n65=$?
    d65="$(/bin/bash "$DIRTY65" 2>/dev/null | head -1)"; c65="$(/bin/bash "$CLEAN65" 2>/dev/null | head -1)"
    [ "$n65" = "0" ] && [ "$d65" != "got:3" ] && [ "$c65" = "got:3" ] \
        && pass "control: under /bin/bash 3.x the dirty control passes bash -n and still answers '$d65', the clean one 'got:3'" \
        || fail "control: under /bin/bash 3.x the dirty control read bash -n $n65 and answered '$d65', the clean one '$c65' (wanted 0, not got:3, got:3)"
else
    skip "/bin/bash is not bash 3 here (major version '${V65:-none}'): the parse under it and its control are not run"
fi
rm -f "$SCAN65" "$DIRTY65" "$CLEAN65"

echo "== Test 66: bin/status and bin/sync start a file's history walk only when something reads it (BL-117 target 2, RED-first) =="
# Both tools walked the history of EVERY tracked source file before reading any project (bin/status report(),
# bin/sync's entries loop), though a file's history is read only for a project file that exists and differs from
# canonical (file_status, classify_target). Over the three gates that run the tools most, 19,631 walks were started
# and 104 read (docs/planning/bl117-target2-plan.md section 3). What is counted here is `git log` calls: a git shim first
# on PATH records the subcommand of each call and runs the real git, and each tool's output is compared with and without
# it, because a cheaper walk must not move a verdict. Test 41's fixture serves: a project synced from it is current
# in every file, and SAFEGUARDS.md has v1 as a past version (3 versions behind), so one edit makes exactly one file differ.
# A zero needs a control, so the same run is shown to have made git calls at all: the shim was in force.
F=starter-kit/SAFEGUARDS.md
D=SAFEGUARDS.md
T0=1700000000
mh_fixture
P="$(mktemp_project)"
"$M/bin/sync" "$P" --mode=commit --source=local >/dev/null
T66_DIR="$(mktemp -d)"; T66_LOG="$T66_DIR/calls"; T66_REAL="$(command -v git)"
cat > "$T66_DIR/git" <<'SHIM'
#!/bin/sh
# Record the git subcommand of this call (past `-C <dir>` and `-c <key=value>`), then run the real git.
sub=""; skip=0
for a in "$@"; do
    if [ "$skip" = 1 ]; then skip=0; continue; fi
    case "$a" in -C|-c) skip=1 ;; -*) ;; *) sub="$a"; break ;; esac
done
printf '%s\n' "$sub" >> "$T66_LOG"
exec "$T66_REAL_GIT" "$@"
SHIM
chmod +x "$T66_DIR/git"
t66_run() {  # t66_run <command...>: the command's output, run with the shim first on PATH; the calls land in $T66_LOG
    : > "$T66_LOG"
    PATH="$T66_DIR:$PATH" T66_LOG="$T66_LOG" T66_REAL_GIT="$T66_REAL" "$@" 2>&1
}
t66_count() {  # t66_count <git subcommand>: how many calls of it the last t66_run made
    awk -v s="$1" '$0 == s { n++ } END { print n + 0 }' "$T66_LOG"
}
t66_calls() {  # every git call the last t66_run made, whatever its subcommand
    awk 'END { print NR + 0 }' "$T66_LOG"
}
t66_row() {  # t66_row: the verdict row bin/status prints for $D, from the output on stdin
    awk -v d="$D" '$2 == d { $1 = $2 = $3 = ""; sub(/^ +/, ""); sub(/ +$/, ""); print }'
}
# A project whose every file is current: nothing is read, so nothing is walked.
OUT="$(t66_run "$M/bin/status" --source=local "$P")"
[ "$(t66_count log)" = "0" ] \
    && pass "status: a project whose every file is current starts 0 git log walks" \
    || fail "status: a project whose every file is current starts $(t66_count log) git log walks, not 0"
[ "$(t66_calls)" -gt 0 ] \
    && pass "control: the shim was in force, the same status run made $(t66_calls) git call(s) in all, so the 0 is a count" \
    || fail "control: the shim saw no git call in the status run, so a count of 0 would mean nothing"
OUT="$(t66_run "$M/bin/sync" "$P" --dry-run --source=local)"
[ "$(t66_count log)" = "0" ] \
    && pass "sync --dry-run: a project whose every file is current starts 0 git log walks" \
    || fail "sync --dry-run: a project whose every file is current starts $(t66_count log) git log walks, not 0"
[ "$(t66_calls)" -gt 0 ] \
    && pass "control: the shim was in force, the same sync run made $(t66_calls) git call(s) in all" \
    || fail "control: the shim saw no git call in the sync run, so a count of 0 would mean nothing"
# One file differs from canonical and is a past version of it: its history is read, and only its history.
printf 'v1\n' > "$P/$D"
OUT="$(t66_run "$M/bin/status" --source=local "$P")"
[ "$(t66_count log)" = "2" ] \
    && pass "status: with one edited file it starts 2 git log walks (one source, two walks)" \
    || fail "status: with one edited file it starts $(t66_count log) git log walks, not 2"
PLAIN="$("$M/bin/status" --source=local "$P" 2>&1)"
[ "$OUT" = "$PLAIN" ] \
    && pass "status: the output is the same with the shim as without it" \
    || fail "status: the output differs with the shim in force"
ROW="$(t66_row <<< "$OUT")"
[ "$ROW" = "3 versions behind" ] \
    && pass "status: the edited file still reads '3 versions behind'" \
    || fail "status: the edited file reads '$ROW', not '3 versions behind'"
OUT="$(t66_run "$M/bin/sync" "$P" --dry-run --source=local)"
[ "$(t66_count log)" = "1" ] \
    && pass "sync --dry-run: with one edited file it starts 1 git log walk" \
    || fail "sync --dry-run: with one edited file it starts $(t66_count log) git log walks, not 1"
PLAIN="$("$M/bin/sync" "$P" --dry-run --source=local 2>&1)"
[ "$OUT" = "$PLAIN" ] \
    && pass "sync --dry-run: the output is the same with the shim as without it" \
    || fail "sync --dry-run: the output differs with the shim in force"
[[ "$OUT" == *"$D"* ]] && [[ "$OUT" != *"local modifications"* ]] \
    && pass "sync --dry-run: the edited past version is named for upgrade, not refused as a local modification" \
    || fail "sync --dry-run: the edited past version is not named for upgrade, or is refused: $(tr '\n' ' ' <<< "$OUT" | cut -c1-200)"
rm -rf "$M" "$P" "$T66_DIR"

echo ""
echo "== Summary: $PASS passed, $FAIL failed, $SKIP skipped =="
[ "$FAIL" = "0" ]
