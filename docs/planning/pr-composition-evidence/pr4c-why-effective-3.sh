#!/usr/bin/env bash
# Evidence for three claims in the description of pull request 99:
#   point 1: Test 38's scan finds exactly one site in the old head's bin/tests.sh and none in this head's, and its two
#            controls behave as the text says (the dirty one gives a clean `bash -n` and a wrong answer under bash 3.2);
#   point 5: bin/check-layout-literals finds three sites in upstream main's close_out_report.py and none on this head;
#   the raised thresholds: four unit-test files run exactly as many tests as their gate's threshold.
# Usage: bash pr4c-why-effective-3.sh <scratch dir> <clean clone of a90490c> <clean clone of upstream 85b8d40> <repo that holds the old head>
S=$1; C=$2; U=$3; REPO=$4; OLD=feat/methodology-directory-before-s485
awk "/^cat > \"\\\$SCAN38\" <<'PY38'/{f=1;next} /^PY38\$/{f=0} f" "$C/bin/tests.sh" > "$S/scan38.py"
echo "== Test 38's scan, extracted from this head's bin/tests.sh ($(wc -l < "$S/scan38.py") lines)"
git -C "$REPO" show "$OLD:bin/tests.sh" > "$S/old-tests.sh"
echo "-- on the old head's bin/tests.sh:"; python3 "$S/scan38.py" "$S/old-tests.sh"
echo "-- on this head's bin/tests.sh:";    python3 "$S/scan38.py" "$C/bin/tests.sh"
echo "== Test 38's controls (the same body inside \$( ) and through a temp file)"
python3 "$S/scan38.py" --controls "$S/dirty38.sh" "$S/clean38.sh"
for f in dirty38 clean38; do
  /bin/bash -n "$S/$f.sh"; n=$?
  echo "$f under /bin/bash $(/bin/bash --version | head -1 | cut -d' ' -f4): bash -n exit $n; output: $(/bin/bash "$S/$f.sh" 2>&1 | head -2 | tr '\n' ' ')"
  echo "$f under $(bash --version | head -1 | cut -d' ' -f4): output: $(bash "$S/$f.sh" 2>&1 | head -2 | tr '\n' ' ')"
done
echo "== bin/check-layout-literals on this head, and on a copy holding upstream main's close_out_report.py"
(cd "$C" && python3 bin/check-layout-literals 2>&1 | tail -1)
rm -rf "$S/lit" && mkdir "$S/lit" && rsync -a --exclude=.git "$C/" "$S/lit/"
cp "$U/starter-kit/close_out_report.py" "$S/lit/starter-kit/close_out_report.py"
(cd "$S/lit" && python3 bin/check-layout-literals 2>&1 | grep -E "close_out_report.py:[0-9]+|^check-layout-literals:" | cut -c1-150)
echo "== the four unit-test files against their gates' thresholds (the ratchet reads the number on the 'Ran N tests' line)"
for t in context_budget:205 methodology_trim:320 close_out_report:103 layout_resolver:80; do
  f=${t%%:*}; th=${t##*:}
  r=$(cd "$C" && perl -e 'alarm 300; exec @ARGV' -- python3 "tools/test_$f.py" < /dev/null 2>&1 | grep -E "^Ran [0-9]+ tests|^OK|^FAILED" | tr '\n' ' ')
  echo "tools/test_$f.py: $r| threshold $th"
done
