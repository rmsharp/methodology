#!/usr/bin/env bash
# piece7-budget-at-heads.sh -- what upstream's OWN budget tool says at each head (piece 7 of docs/planning/issue100-fixes-plan.md)
#
# Fork only; not distributed. Written at S465.
#   bash docs/planning/issue100-plan-evidence/piece7-budget-at-heads.sh
#
# For upstream/main and each head piece7-newheads.py reads: `git archive` the head into a temporary directory and run THAT
# tree's own `starter-kit/context_budget.py --status` against THAT tree's own `.context-budget.json`, printing the headline
# and the runner's and SAFEGUARDS.md's rows. It is the tool's verdict, not my arithmetic: piece7-newheads.py's [b-size-*]
# lines say what the tool should print, and this prints what it does. The control is upstream/main, which reads OK.
# Read-only: nothing in the repository is written; the exports go to a temporary directory removed at the end.
set -u
cd "$(git rev-parse --show-toplevel)" || exit 2
T=$(mktemp -d) || exit 2
trap 'rm -rf "$T"' EXIT
HEADS="upstream/main origin/feat/methodology-directory origin/feat/trim-session-notes-ledger-issue93 origin/feat/close-out-report-tool origin/fix/seed-context-budget-issue95 origin/issue100-batch-a issue100-piece11 issue100-piece3"
for ref in $HEADS; do
  d="$T/$(printf '%s' "$ref" | tr '/' '_')"
  mkdir -p "$d"
  git archive "$ref" | tar -x -C "$d" || { echo "$ref: cannot export"; continue; }
  echo "== $ref $(git rev-parse --short=8 "$ref")"
  (cd "$d" && python3 -I starter-kit/context_budget.py --status 2>&1 | sed 's/\x1b\[[0-9;]*m//g' \
     | grep -E 'context budget|SESSION_RUNNER.md  |SAFEGUARDS.md  |exceeds the' | cut -c1-160)
done
# What the maintainer will have after merging #96 locally (his words on #96: "merged locally into `main` ... I'll do that
# before merging locally"): upstream/main merged with #96's head. `git merge-tree --write-tree` prints the merged tree even
# when it reports the CHANGELOG.md conflict (the one GitHub shows; his union driver resolves it); the budget tool reads
# neither that file nor a conflicted one, so the verdict does not depend on how it is resolved.
MT=$(git merge-tree --write-tree upstream/main origin/feat/close-out-report-tool | head -1)
d="$T/merged-main-96"; mkdir -p "$d"
git archive "$MT" | tar -x -C "$d" || { echo "merged tree: cannot export"; exit 2; }
echo "== upstream/main merged with origin/feat/close-out-report-tool (tree ${MT:0:8})"
(cd "$d" && python3 -I starter-kit/context_budget.py --status 2>&1 | sed 's/\x1b\[[0-9;]*m//g' \
   | grep -E 'context budget|SESSION_RUNNER.md  |SAFEGUARDS.md  |exceeds the' | cut -c1-160)
