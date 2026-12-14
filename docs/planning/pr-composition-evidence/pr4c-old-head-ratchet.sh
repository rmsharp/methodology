#!/usr/bin/env bash
# What the quality ratchet says about the OLD head of pull request 99 under the tools macOS ships, and which tests are red there.
# Usage: bash pr4c-old-head-ratchet.sh <ratchet|red-tests> <clean clone of the old head, checked out at 47637be2>
#   ratchet   : the whole ratchet (python3 starter-kit/quality_ratchet.py --run); it took 23 minutes (17:09 to 17:32); run it with a
#               hard limit and no stdin, and nothing else running, because a gate that outlives its time budget reads `unmeasured`.
#   red-tests : the three test files whose gates are count gates, with the failing tests named (a few minutes).
# macOS set: PATH=/usr/bin:/bin:/usr/sbin:/sbin (bash 3.2.57, Python 3.9.6, Apple git).
MODE=$1; OLD=$2; MAC=/usr/bin:/bin:/usr/sbin:/sbin
cd "$OLD" || exit 1
echo "old head: $(git rev-parse --short HEAD); $(PATH=$MAC /bin/bash --version | head -1 | cut -c1-40); $(PATH=$MAC python3 --version)"
case "$MODE" in
  ratchet) env PATH=$MAC perl -e 'alarm 5400; exec @ARGV' -- python3 starter-kit/quality_ratchet.py --run < /dev/null 2>&1 | sed $'s/\x1b\\[[0-9;]*m//g' ;;
  red-tests)
    for f in test_layout_resolver test_sync_layouts test_methodology_dashboard; do
      out=$(env PATH=$MAC perl -e 'alarm 900; exec @ARGV' -- python3 tools/$f.py < /dev/null 2>&1)
      echo "== tools/$f.py: $(printf '%s\n' "$out" | grep -E '^(Ran [0-9]+ tests|OK|FAILED)' | tr '\n' ' ')"
      printf '%s\n' "$out" | grep -E '^(FAIL|ERROR): ' | sed -E 's/ \(.*$//; s/^/   /'
    done ;;
esac
