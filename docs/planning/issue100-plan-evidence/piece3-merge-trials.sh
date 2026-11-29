#!/usr/bin/env bash
# piece3-merge-trials.sh -- merge trials and the combined-runner size for piece 3 of docs/planning/issue100-fixes-plan.md
#
# Fork only; not distributed. Written at S463.
#   bash docs/planning/issue100-plan-evidence/piece3-merge-trials.sh [PIECE-REF] [PIECE11-REF]
#   PIECE-REF    the piece (default issue100-piece3)      PIECE11-REF  piece 11 (default issue100-piece11)
#
# Section 1: for each of the five open pull request heads, the conflict regions of (a) upstream/main merged with the
#   head (the head's own baseline) and (b) the piece merged with the head, by `git merge-tree --write-tree` with the
#   attributes source set to the EMPTY tree (GitHub's view: the merge=union driver does not apply). Read-only: nothing
#   is written but objects. The piece "adds no region" when (b) lists no file and no count (a) does not.
# Section 2: the piece merged with piece 11 (both edit the runner).
# Section 3: the runner file only, three-way merged onto upstream/main's in the order #102, #99, piece 11, piece 3
#   (`git merge-file`, no worktree touched), its size in bytes, and the ceiling each of upstream/main's and #99's
#   .context-budget.json gives it (18,900 tokens at 2.8107 B per token on main, at 2.813 on #99, which edits that
#   number): the size the tool reads when every one of them has merged. Headroom is the ceiling less that size.
# The five heads are as read at S463 (equal to S462's); a head that moved is a different trial: say so.
set -u
PIECE=${1:-issue100-piece3}
PIECE11=${2:-issue100-piece11}
cd "$(git rev-parse --show-toplevel)" || exit 2
EMPTY=4b825dc642cb6eb9a060e54bf8d69288fbee4904
for r in "$PIECE" "$PIECE11"; do git rev-parse --verify -q "$r^{commit}" >/dev/null || { echo "no such ref: $r" >&2; exit 2; }; done
HEADS="103:30cfc3d5 102:c93f1feb 99:47637be2 98:63f8cf28 96:b4af3293"
for h in $HEADS; do
  n=${h%%:*}; sha=${h##*:}
  git cat-file -e "$sha^{commit}" 2>/dev/null || git fetch -q upstream "pull/$n/head" || { echo "cannot fetch #$n" >&2; exit 2; }
done
measure() {   # measure <ours> <theirs>: "exit=<rc> regions=<total> [file:n ...]"
  local out rc tree total=0 n f detail=""
  out=$(git --attr-source=$EMPTY merge-tree --write-tree --name-only "$1" "$2" 2>&1); rc=$?
  tree=$(printf '%s\n' "$out" | head -1)
  if [ "$rc" -eq 1 ]; then
    for f in $(printf '%s\n' "$out" | sed -n '2,/^$/p' | grep -v '^$'); do
      n=$(git show "$tree:$f" | grep -c '^<<<<<<<'); total=$((total + n)); detail="$detail $f:$n"
    done
  fi
  echo "exit=$rc regions=$total${detail:+ [$detail ]}"
}
echo "piece $PIECE $(git rev-parse --short=8 "$PIECE"); merge-base with upstream/main $(git merge-base "$PIECE" upstream/main | cut -c1-8); upstream/main $(git rev-parse --short=8 upstream/main)"
echo "commits past upstream/main: $(git rev-list --count upstream/main.."$PIECE"); files: $(git diff --name-only upstream/main "$PIECE" | tr '\n' ' ')"
echo
echo "== 1. the piece against each open head"
for h in $HEADS; do
  n=${h%%:*}; sha=${h##*:}
  echo "#$n head $sha"
  echo "   (a) upstream/main + head : $(measure upstream/main "$sha")"
  echo "   (b) piece         + head : $(measure "$PIECE" "$sha")"
done
echo
echo "== 2. the piece against piece 11 ($(git rev-parse --short=8 "$PIECE11"))"
echo "   piece + piece 11 : $(measure "$PIECE" "$PIECE11")"
echo
echo "== 3. the runner, merged in the order #102, #99, piece 11, piece 3"
R=starter-kit/SESSION_RUNNER.md
T=$(mktemp -d) || exit 2; trap 'rm -rf "$T"' EXIT
git show upstream/main:$R > "$T/base"; cp "$T/base" "$T/cur"
step() {  # step <label> <ref>
  git show "$2:$R" > "$T/other"
  git merge-file -p "$T/cur" "$T/base" "$T/other" > "$T/next"; rc=$?
  printf '   + %-9s conflicts=%s  size now %s B\n' "$1" "$rc" "$(wc -c < "$T/next" | tr -d ' ')"
  cp "$T/next" "$T/cur"
}
printf '   upstream/main               size %s B\n' "$(wc -c < "$T/base" | tr -d ' ')"
step "#102" c93f1feb; step "#99" 47637be2; step "piece 11" "$PIECE11"; step "piece 3" "$PIECE"
SIZE=$(wc -c < "$T/cur" | tr -d ' ')
echo "   combined runner $SIZE B"
for r in upstream/main 47637be2; do
  git show "$r:.context-budget.json" | python3 -c '
import json, sys
c = json.load(sys.stdin)
f = [f for f in c["files"] if f["path"].endswith("SESSION_RUNNER.md")][0]
ceil = round(f["max_tokens"] * f["bytes_per_token"])
print("   ceiling in %s: %d tok x %s B/tok = %s B; headroom %s B" % (sys.argv[1], f["max_tokens"], f["bytes_per_token"], format(ceil, ","), format(ceil - int(sys.argv[2]), ",")))
' "$r" "$SIZE"
done
