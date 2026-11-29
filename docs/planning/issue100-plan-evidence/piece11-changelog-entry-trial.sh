#!/usr/bin/env bash
# piece11-changelog-entry-trial.sh -- would a CHANGELOG.md entry added by piece 11 conflict with an open pull request?
#
# Fork only; not distributed. Written at S462 for the pull request text in docs/planning/issue100-piece11-pr-draft.md,
# which says "No CHANGELOG.md entry: tested, it adds one conflict region against #103 and none against #102, #99 or #98".
#
# Usage:  bash docs/planning/issue100-plan-evidence/piece11-changelog-entry-trial.sh [PIECE-REF]
#   PIECE-REF  the piece (default issue100-piece11)
#
# It builds, in the object database only, one temporary commit on top of PIECE-REF whose CHANGELOG.md has a new
# "## 2026-11" section with one entry above the first "## 2026-10" heading (where #103 and #96 add the same section),
# then merges PIECE-REF and that commit with each open pull request head by `git merge-tree --write-tree` with the
# attributes source set to the EMPTY tree (GitHub's view: the merge=union driver does not apply). No ref is created,
# no worktree or index of the clone is touched (a temporary index file is used), nothing is fetched except a head that
# is missing locally. Exit 0 if it ran; the table it prints is the result, not the exit status.
set -u
PIECE=${1:-issue100-piece11}
cd "$(git rev-parse --show-toplevel)" || exit 2
EMPTY=4b825dc642cb6eb9a060e54bf8d69288fbee4904
git rev-parse --verify -q "$PIECE^{commit}" >/dev/null || { echo "no such ref: $PIECE" >&2; exit 2; }

TMP=$(mktemp -d) || exit 2
trap 'rm -rf "$TMP"' EXIT

# The five heads, as read at S462 (equal to S461's). A head that moved is a different trial: say so.
HEADS="103:30cfc3d5 102:c93f1feb 99:47637be2 98:63f8cf28 96:b4af3293"
for h in $HEADS; do
  n=${h%%:*}; sha=${h##*:}
  git cat-file -e "$sha^{commit}" 2>/dev/null || git fetch -q upstream "pull/$n/head" || { echo "cannot fetch #$n" >&2; exit 2; }
done

GIT_INDEX_FILE=$TMP/idx git read-tree "$PIECE" || exit 2
git show "$PIECE:CHANGELOG.md" | python3 -c '
import sys
s = sys.stdin.read()
a = "## 2026-10\n"
i = s.index(a)
sys.stdout.write(s[:i] + "## 2026-11\n\n### 2026-11-28 · [ad hoc] Step 3D replaces the previous session\x27s notes section\n\nA trial entry, never committed to any ref.\n\n" + s[i:])
' > "$TMP/CHANGELOG.md" || exit 2
blob=$(git hash-object -w "$TMP/CHANGELOG.md")
GIT_INDEX_FILE=$TMP/idx git update-index --cacheinfo 100644,"$blob",CHANGELOG.md || exit 2
tree=$(GIT_INDEX_FILE=$TMP/idx git write-tree)
with=$(git commit-tree "$tree" -p "$PIECE" -m "trial: piece plus a CHANGELOG.md entry")

echo "piece $(git rev-parse --short=8 "$PIECE"); temporary commit with an entry $(echo "$with" | cut -c1-8) (no ref)"
echo "head   without-entry      with-entry"
for h in $HEADS; do
  n=${h%%:*}; sha=${h##*:}
  line="#$n $sha"
  for ref in "$PIECE" "$with"; do
    out=$(git --attr-source=$EMPTY merge-tree --write-tree "$ref" "$sha" 2>&1); rc=$?
    line="$line  exit=$rc regions=$(printf '%s\n' "$out" | grep -c '^CONFLICT')"
  done
  echo "$line"
done
echo "(each row: the piece alone, then the piece plus one entry; 'regions' counts CONFLICT lines)"
