#!/usr/bin/env bash
# usage: flake.sh <tree> <iterations>   -- replays Test 15's pipeline `echo "$OUT" | grep -q tracked` under pipefail
set -uo pipefail
T=$1; N=$2
P=$(mktemp -d); git -C $P init -q; $T/bin/sync $P --mode=commit >/dev/null 2>&1
OUT="$($T/bin/status $P)"
bad=0; rc141=0
for i in $(seq 1 $N); do
  echo "$OUT" | grep -q "tracked"; rc=$?
  [ $rc -ne 0 ] && { bad=$((bad+1)); [ $rc -eq 141 ] && rc141=$((rc141+1)); }
done
echo "$T: $bad failures of $N (SIGPIPE 141: $rc141); OUT is ${#OUT} bytes"
rm -rf $P
