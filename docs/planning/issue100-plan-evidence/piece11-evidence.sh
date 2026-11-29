#!/usr/bin/env bash
# Piece 11 of docs/planning/issue100-fixes-plan.md (finding 4 of #100: step 3D replaces the previous session's section).
#   bash docs/planning/issue100-plan-evidence/piece11-evidence.sh [PIECE-REF]      (default: issue100-piece11)
# Fork only; not distributed. Read-only: it reads git objects, builds merges in the object database only
# (`git merge-tree --write-tree`; `--attr-source` is the EMPTY tree, so `merge=union` does not apply, which is what
# GitHub's server-side merge does), and runs the budget tool on files copied into a temporary directory that it
# leaves behind (a few KB; expendable). It reads the open heads with `gh pr view`, so a head that moved prints a
# different hash on its line. Run it from the fork clone, which holds the piece's branch.
# Sections, in order:
#   [bytes]          the two files the piece changes, before and after
#   [statements]     every line, at upstream/main and at the piece, that calls the notes file transient, overwritten or accumulating
#   [seed-budget]    the seed notes file, its template and its budget config run through context_budget.py --status, before and after
#   [trials]         piece-merge-trials.sh: the piece merged with #99, #98 and #96
#   [trials-more]    the piece merged with #102 and #103, and, for every head that merges cleanly, the merged runner's size
#   [runner-budget]  piece4-merged-runner-check.sh: the runner's ceiling and headroom at each head, with the new wording counted once
set -u
PIECE=${1:-issue100-piece11}
cd "$(git rev-parse --show-toplevel)" || exit 3
EMPTY=4b825dc642cb6eb9a060e54bf8d69288fbee4904
BASE=upstream/main
NEW3D="replace the previous session's section with yours"
NEWFOOT="Phase 3D replaces the previous"
EV=docs/planning/issue100-plan-evidence
git rev-parse --verify -q "$PIECE^{commit}" >/dev/null || { echo "no such ref: $PIECE"; exit 3; }
git rev-parse --verify -q "$BASE^{commit}" >/dev/null || { echo "no such ref: $BASE"; exit 3; }
echo "piece $PIECE $(git rev-parse --short=8 "$PIECE") on $BASE $(git rev-parse --short=8 "$BASE"); files: $(git diff --name-only "$BASE" "$PIECE" | tr '\n' ' ')"

echo; echo "[bytes]"
for f in starter-kit/SESSION_RUNNER.md starter-kit/SESSION_NOTES.md; do
  a=$(git cat-file -s "$BASE:$f"); b=$(git cat-file -s "$PIECE:$f"); echo "  $f $a B -> $b B ($((b - a)) B)"
done

echo; echo "[statements]  (a line that says the notes file is transient, overwritten or accumulating)"
PAT='SESSION_NOTES[^|]{0,200}(transient|overwrit|rewritten|accumulat)|(transient|overwrit|accumulat)[^|]{0,120}SESSION_NOTES|[Ss]ession history accumulates|replace the previous session|This file is transient|transient session-notes|session-overwritten'
for ref in "$BASE" "$PIECE"; do
  echo "  -- at $ref"
  git grep -n -i -E "$PAT" "$ref" -- starter-kit ITERATIVE_METHODOLOGY.md FRAMEWORK_APPARATUS.md HOW_TO_USE.md ':!starter-kit/FRAMEWORK_LEARNINGS.md' \
    | sed "s|^$ref:||" | cut -c1-210 | sed 's/^/     /'
done
echo "  control: 'Session history accumulates' at $BASE x$(git grep -c -F 'Session history accumulates' "$BASE" -- starter-kit/SESSION_NOTES.md | awk -F: '{print $NF}'), at $PIECE x$(git grep -c -F 'Session history accumulates' "$PIECE" -- starter-kit/SESSION_NOTES.md | awk -F: '{print $NF; n=1} END {if (!n) print 0}')"

echo; echo "[seed-budget]  (seed pair against the seed budget; both rows must read the same findings, sizes aside)"
T=$(mktemp -d "${TMPDIR:-/tmp}/piece11.XXXXXX")
seedcheck() {   # seedcheck <ref> <label>
  local d="$T/$2"; mkdir -p "$d"
  git show "$1:starter-kit/SESSION_NOTES.md" > "$d/SESSION_NOTES.md"
  git show "$1:starter-kit/CLAUDE_TEMPLATE.md" > "$d/CLAUDE.md"
  git show "$1:starter-kit/context-budget.json" > "$d/.context-budget.json"
  git show "$1:starter-kit/SESSION_RUNNER.md" > "$d/SESSION_RUNNER.md"
  git show "$1:starter-kit/SAFEGUARDS.md" > "$d/SAFEGUARDS.md"
  git show "$PIECE:starter-kit/context_budget.py" > "$d/context_budget.py"
  ( cd "$d" && python3 context_budget.py --status > status.txt 2>&1; echo "$?" > exit.txt )
  sed 's/\x1b\[[0-9;]*m//g' "$d/status.txt" | grep -E 'SESSION_NOTES.md —|SESSION_RUNNER.md  |SESSION_NOTES.md  ' | cut -c1-200 | sed "s/^/  [$2] /"
  echo "  [$2] exit $(cat "$d/exit.txt")"
}
seedcheck "$BASE" before
seedcheck "$PIECE" after
if diff <(sed 's/\x1b\[[0-9;]*m//g' "$T/before/status.txt" | grep -v -E '^ +(SESSION_NOTES|SESSION_RUNNER)\.md +[0-9]') \
        <(sed 's/\x1b\[[0-9;]*m//g' "$T/after/status.txt" | grep -v -E '^ +(SESSION_NOTES|SESSION_RUNNER)\.md +[0-9]') >/dev/null; then
  echo "  the two readings are identical apart from the two size rows"
else
  echo "  THE TWO READINGS DIFFER beyond the size rows:"
  diff <(sed 's/\x1b\[[0-9;]*m//g' "$T/before/status.txt") <(sed 's/\x1b\[[0-9;]*m//g' "$T/after/status.txt") | cut -c1-200
fi
awk 'NR==27 {print "  the seed footer is " length($0) " characters (line limit 280)"}' <(git show "$PIECE:starter-kit/SESSION_NOTES.md")

echo; echo "[trials]"
bash "$EV/piece-merge-trials.sh" "$PIECE" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-220

measure() {   # measure <ours> <theirs> -> "exit=<rc> regions=<n> [ file:n ... ] tree=<oid>"
  local out rc tree total=0 n f detail=""
  out=$(git --attr-source=$EMPTY merge-tree --write-tree --name-only "$1" "$2" 2>&1); rc=$?
  tree=$(printf '%s\n' "$out" | head -1)
  if [ "$rc" -eq 1 ]; then
    for f in $(printf '%s\n' "$out" | sed -n '2,/^$/p' | grep -v '^$'); do
      n=$(git show "$tree:$f" | grep -c '^<<<<<<<'); total=$((total + n)); detail="$detail $f:$n"
    done
  fi
  echo "exit=$rc regions=$total${detail:+ [$detail ]} tree=$tree"
}
echo; echo "[trials-more]"
for n in 102 103 99 98; do
  H=$(gh pr view "$n" -R KJ5HST/methodology --json headRefOid --jq .headRefOid 2>/dev/null)
  git rev-parse --verify -q "$H^{commit}" >/dev/null || { echo "#$n head ${H:-unknown} is not in this clone"; continue; }
  echo "#$n head $(printf '%s' "$H" | cut -c1-8)"
  a=$(measure "$BASE" "$H");  echo "   (a) $BASE + head : ${a% tree=*}"
  b=$(measure "$PIECE" "$H"); echo "   (b) piece + head         : ${b% tree=*}"
  case "$b" in
    exit=0*)
      t=${b##*tree=}
      echo "   merged tree: runner $(git cat-file -s "$t:starter-kit/SESSION_RUNNER.md") B; new 3D wording x$(git show "$t:starter-kit/SESSION_RUNNER.md" | grep -c -F "$NEW3D"); new seed footer x$(git show "$t:starter-kit/SESSION_NOTES.md" | grep -c -F "$NEWFOOT")"
      ;;
  esac
done

echo; echo "[runner-budget]"
bash "$EV/piece4-merged-runner-check.sh" "$PIECE" "$NEW3D" 2>&1 | grep -v '^     ' | cut -c1-300
