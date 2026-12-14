#!/usr/bin/env bash
# The backtick case, the old scanner against the new one on Python 3.12, and the shard-refusal tests.
# Usage: bash pr4c-why-effective-2.sh <scratch dir> <clean clone of a90490c> <repo that holds the old head>
S=$1; CAND=$2; REPO=$3; OLD=feat/methodology-directory-before-s485
MAC=/usr/bin:/bin:/usr/sbin:/sbin
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "=== A. the backtick case: a heredoc inside \$(...) holding an odd number of backticks"
cat > "$T/bt.sh" <<'DEMO'
x="$(cat <<'EOF'
one `tick
EOF
)"
printf 'body read as: [%s]\n' "$x"
DEMO
cat > "$T/bt2.sh" <<'DEMO'
x="$(cat <<'EOF'
say "one `tick"
EOF
)"
printf 'body read as: [%s]\n' "$x"
DEMO
for f in bt bt2; do
  echo "--- $f.sh"
  env PATH=$MAC /bin/bash -n "$T/$f.sh" > /dev/null 2>&1; echo "bash -n under 3.2: exit $?"
  printf 'run under 3.2: '; env PATH=$MAC /bin/bash "$T/$f.sh" 2>&1 | head -2 | cut -c1-160
  printf 'run under 5.2: '; bash "$T/$f.sh" 2>&1 | head -2 | cut -c1-160
done
echo; echo "=== B. old scanner vs new scanner on Python 3.12, same tree"
cp -R "$CAND" "$T/b"; git -C "$REPO" show "$OLD:bin/check-layout-literals" > "$T/b/bin/check-layout-literals"
( cd "$T/b" && python3 bin/check-layout-literals > "$T/old312.txt" 2>&1 < /dev/null; echo "old scanner, 3.12: exit $?" )
( cd "$CAND" && python3 bin/check-layout-literals > "$T/new312.txt" 2>&1 < /dev/null; echo "new scanner, 3.12: exit $?" )
cmp "$T/old312.txt" "$T/new312.txt" && echo "identical report ($(wc -c < "$T/new312.txt") B)"
echo; echo "=== C. tests that refuse a shard in another place"
grep -n "def test.*\(refus\|elsewhere\|other_dir\|different\|same_name\|mismatch\)" "$CAND/tools/test_methodology_trim.py" | grep -i "shard\|reverify\|mismatch" | head -6 | cut -c1-190
