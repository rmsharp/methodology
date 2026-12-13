#!/bin/bash
# bin/tests.sh alone in a --no-local clone of the repository's HEAD, with PATH=/usr/bin:/bin:/usr/sbin:/sbin
# (macOS's /bin/bash 3.2.57, /usr/bin/python3 3.9.6, Apple git), under a hard limit of 50 minutes, stdin closed.
#   bash run_suite.sh <repository> <scratch directory> <label>
# Output: <scratch>/<label>.out; <scratch>/<label>.done (exit code, end time) when it ends.
REPO=$1; SCR=$2; LABEL=$3
rm -rf "$SCR/$LABEL-clone" "$SCR/$LABEL.done" "$SCR/$LABEL.out"
git clone -q --no-local "$REPO" "$SCR/$LABEL-clone" || exit 9
cd "$SCR/$LABEL-clone" || exit 9
git config core.hooksPath .githooks
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
{ echo "# bin/tests.sh at $(git rev-parse --short=12 HEAD); bash $(/bin/bash -c 'echo $BASH_VERSION'); $(python3 --version 2>&1); $(git --version)"; date -u +"# started %FT%TZ"; } > "$SCR/$LABEL.out"
/usr/bin/perl -e 'alarm 3000; exec @ARGV' /bin/bash bin/tests.sh >> "$SCR/$LABEL.out" 2>&1 < /dev/null
rc=$?
{ echo "exit $rc"; date -u +%FT%TZ; } > "$SCR/$LABEL.done"
