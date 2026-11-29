#!/usr/bin/env bash
# piece3-scratch-projects.sh -- run piece 3's new Phase 0 step 5 command in scratch projects and print what it prints
#
# Fork only; not distributed. Written at S463 for piece 3 of docs/planning/issue100-fixes-plan.md.
#   bash docs/planning/issue100-plan-evidence/piece3-scratch-projects.sh [PIECE-REF]
# The step says: run `python3 context_budget.py --status` and report its headline (OK, UNMEASURED, WARN,
# INSTRUMENT-FAILED or OVER); with no .context-budget.json (exit 3) report that and go on. This runs that exact command
# in a freshly synced scratch project per case and prints the exit code and the headline line (colour stripped).
# Cases: (c) a project of nothing but stock files synced from upstream/main -- the day-one case of issue #95;
#        (b) the same, synced from #103's head (the #95 fix) with the piece on top -- a listed file absent;
#        (a) (b) plus the two files the seed lists, written by hand -- within budget;
#        (g) (b) plus the template CLAUDE.md with its placeholder purpose -- a warning;
#        (f) (a) with one declared structure check no file can meet -- an instrument failure;
#        (e) (b) moved to a directory with no ../methodology beside it -- the synced rows cannot be compared;
#        (d) a project with the tool and no .context-budget.json.
# Everything lives in a mktemp directory removed at exit; the clone's own tree and refs are not touched.
set -u
PIECE=${1:-issue100-piece3}
R=$(git rev-parse --show-toplevel) || exit 2
git rev-parse --verify -q "$PIECE^{commit}" >/dev/null || { echo "no such ref: $PIECE" >&2; exit 2; }
T=$(mktemp -d) || exit 2; trap 'rm -rf "$T"' EXIT
GIT="git -c user.name=trial -c user.email=trial@example.invalid -c core.hooksPath=/dev/null"
canon() {  # canon <dir> <base-ref> [piece]: a canonical checkout of <base-ref>, the piece cherry-picked on top if asked
  git clone -q --no-local "$R" "$1/methodology" 2>&1 | tail -1
  $GIT -C "$1/methodology" checkout -q "$2" || exit 2
  if [ "${3:-}" = piece ]; then $GIT -C "$1/methodology" cherry-pick "$(git -C "$R" rev-parse "$PIECE")" >/dev/null || { echo "cherry-pick failed"; exit 2; }; fi
}
proj() {   # proj <dir> : a synced scratch project beside <dir>/methodology
  mkdir -p "$1/proj" && git -C "$1/proj" init -q && python3 "$1/methodology/bin/sync" "$1/proj" >/dev/null 2>&1 || echo "sync failed in $1"
}
run() {    # run <label> <dir> : the step's command, its exit code and its headline line
  local out rc
  out=$(cd "$2" && python3 context_budget.py --status 2>&1); rc=$?
  printf '%-58s exit %s | %s\n' "$1" "$rc" "$(printf '%s\n' "$out" | sed 's/\x1b\[[0-9;]*m//g' | grep -m1 -E 'context budget|no \.context-budget\.json' | sed 's/^ *//; s/ \{2,\}/  /g')"
}
base=$(git -C "$R" rev-parse --short=8 upstream/main); h103=30cfc3d5
basefull=$(git -C "$R" rev-parse upstream/main); h103full=$(git -C "$R" rev-parse "$h103")   # a fresh clone has no upstream/ ref: pass shas
echo "piece $(git rev-parse --short=8 "$PIECE") (runner step 5 reads: $(git show "$PIECE:starter-kit/SESSION_RUNNER.md" | sed -n 17p | cut -c150-420))"
echo

mkdir "$T/c" "$T/b" "$T/e" "$T/d"
canon "$T/c" "$basefull" piece; proj "$T/c"
run "(c) stock files, synced from upstream/main $base" "$T/c/proj"

canon "$T/b" "$h103full" piece; proj "$T/b"
run "(b) stock files, synced from #103's head $h103" "$T/b/proj"

# (g): the same two files with the template's placeholder purpose left as it is -- a warning, so the fifth word appears
cp "$T/b/proj/CLAUDE_TEMPLATE.md" "$T/b/proj/CLAUDE.md"; : > "$T/b/proj/LEARNINGS.md"
run "(g) (b) plus CLAUDE.md (the template, unedited) and LEARNINGS.md" "$T/b/proj"

# (a): the two files the seed lists and a fresh sync lacks, written by hand: CLAUDE.md from the template with the
# placeholder purpose replaced by one of 800 B or more (the seed's protected_min_bytes), and an empty LEARNINGS.md
python3 - "$T/b/proj" <<'PY2'
import sys, pathlib
d = pathlib.Path(sys.argv[1])
t = (d / "CLAUDE_TEMPLATE.md").read_text()
purpose = ("This scratch project exists only to give the budget tool something to measure. It is a stand-in for a real "
           "project: it has a statement of purpose long enough to pass the emptied-block floor, a session-notes file from "
           "the seed, and an empty learnings file. It does nothing, ships nothing, and is deleted when the trial that "
           "created it ends. Its purpose paragraph is deliberately padded to a little over eight hundred bytes so that the "
           "protected block reads as written rather than as the template's placeholder or as an emptied block. Nothing in "
           "this paragraph describes real work; it is a fixture, and the only claim it makes is that the tool reads it. If a "
           "later reader finds this text in a real project, the project was built from the trial's output by mistake and "
           "the paragraph should be replaced at once with a true statement of what that project is and what it is for.")
assert len(purpose.encode()) >= 800, len(purpose.encode())
old = "This is the `<project-name>` project. It does `<what>`. The primary deliverable is `<what>`."
assert t.count(old) == 1
(d / "CLAUDE.md").write_text(t.replace(old, purpose))
(d / "LEARNINGS.md").write_text("")
PY2
[ $? -eq 0 ] || exit 2
run "(a) (b) plus CLAUDE.md (a real purpose) and LEARNINGS.md" "$T/b/proj"

# (f): (a) with one declared structure check that cannot be satisfied: the tool reports an instrument failure
cp -R "$T/b/proj" "$T/f_proj"
python3 - "$T/f_proj/.context-budget.json" <<'PY3'
import json, sys
p = sys.argv[1]; c = json.load(open(p)); n = 0
for f in c["files"]:
    for st in f.get("structure", []):
        st["expect_min"] = 99; n += 1; break
    if n: break
assert n, "no structure entry to change"
json.dump(c, open(p, "w"), indent=1)
PY3
[ $? -eq 0 ] || exit 2
run "(f) (a) with a structure check that cannot be met" "$T/f_proj"

# (e): the same project in a directory with no ../methodology
mkdir -p "$T/e/isolated" && cp -R "$T/b/proj" "$T/e/isolated/proj"
run "(e) (a) moved where ../methodology does not exist" "$T/e/isolated/proj"

mkdir -p "$T/d/proj" && git -C "$T/d/proj" init -q && cp "$T/c/proj/context_budget.py" "$T/d/proj/"
run "(d) the tool and no .context-budget.json" "$T/d/proj"
