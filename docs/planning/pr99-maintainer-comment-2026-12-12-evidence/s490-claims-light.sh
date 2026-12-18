#!/usr/bin/env bash
# The figures of the description's table that cost seconds, taken again on the branch's new head.
#
#   bash s490-claims-light.sh <repository> <candidate sha> <upstream sha> <work dir> > s490-claims-light-output.txt 2>&1
#
# The same commands as sections 4 and 5 of docs/planning/pr-composition-evidence/pr4b-claims.sh (the link check, the
# literals scanner, the resolver block's tests), in a fresh `--no-local` clone with no modified files; plus the scanner's
# report under macOS's python3 AND this shell's python3 (byte count and equality: the description says the two are the
# same 389-byte report), and a trial merge of the head into upstream's tip (`git merge-tree`, exit 0 = clean).
# Serial, about 30 seconds. Run it when no timing run is going.
set -u
SRC=${1:?repository}; CAND=${2:?candidate}; UP=${3:?upstream}; W=${4:?work dir}
mkdir -p "$W"; rm -rf "$W/cand"
git clone --no-local -q "$SRC" "$W/cand" || exit 3
( cd "$W/cand" && git checkout -q "$CAND" && git config --unset core.hooksPath 2>/dev/null; true )
CANDFULL=$(git -C "$W/cand" rev-parse HEAD)
echo "candidate $CANDFULL ($(git -C "$W/cand" status --short | wc -l | tr -d ' ') dirty paths)"
echo "python3 here: $(python3 --version 2>&1); macOS's: $(/usr/bin/python3 --version 2>&1)"

echo; echo "== 4. links and literals, candidate: bin/check-links --layout both ; bin/check-layout-literals"
( cd "$W/cand" && python3 bin/check-links --layout both > "$W/cand-links.txt" 2>&1; echo "check-links --layout both exit $?" )
tail -3 "$W/cand-links.txt"
for pair in here:python3 older:/usr/bin/python3; do
  label=${pair%%:*}; py=${pair#*:}
  ( cd "$W/cand" && $py bin/check-layout-literals > "$W/cand-literals-$label.txt" 2>&1; echo "check-layout-literals under $($py --version 2>&1) exit $?  report $(wc -c < "$W/cand-literals-$label.txt" | tr -d ' ') bytes" )
  tail -1 "$W/cand-literals-$label.txt"
done
if cmp -s "$W/cand-literals-here.txt" "$W/cand-literals-older.txt"; then echo "the two Pythons' reports are byte-identical"; else echo "the two Pythons' reports DIFFER"; fi

echo; echo "== 5. the resolver block is one block, byte-identical in every tool that embeds it"
( cd "$W/cand" && python3 tools/test_layout_resolver.py > "$W/cand-layout.txt" 2>&1; echo "layout suite exit $?" )
tail -4 "$W/cand-layout.txt"
( cd "$W/cand" && python3 - <<'PY'
import sys
sys.path.insert(0, 'tools')
import layout_resolver as lr
import test_layout_resolver as t
block = lr.embedded_block(open('tools/layout_resolver.py', encoding='utf-8').read())
copies = list(t.TestEveryEmbeddedCopyIsByteIdentical.COPIES) + ['tools/methodology_dashboard.py']
equal = 0
for rel in copies:
    text = open(rel, encoding='utf-8').read()
    ok = text.count(lr.BEGIN) == 1 and lr.embedded_block(text) == block
    equal += ok
    print('  ', 'equal    ' if ok else 'DIFFERENT', rel)
print(f'files embedding the block: {len(copies)}; each carries exactly one and equals tools/layout_resolver.py: {equal}')
PY
)

echo; echo "== 8. a trial merge of the head into upstream's tip: git merge-tree --write-tree (exit 0 clean, 1 conflicts)"
( cd "$W/cand" && git fetch -q "$SRC" "$UP" 2>/dev/null; git merge-tree --write-tree --name-only "$UP" "$CANDFULL" > "$W/merge-tree.txt" 2>&1; echo "merge-tree of $CANDFULL into $UP exit $?"; head -3 "$W/merge-tree.txt" | cut -c1-80 )
echo "s490-claims-light done"
