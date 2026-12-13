#!/bin/bash
# The whole quality ratchet (every declared gate) in a --no-local clone of one commit.
#
#   bash run_ratchet.sh <repository> <sha> <scratch directory> <label> <his|default>
#
# his:     PATH=/usr/bin:/bin:/usr/sbin:/sbin, so `bash` is macOS's /bin/bash 3.2.57, `python3` is
#          /usr/bin/python3 3.9.6 and `git` is Apple's: the interpreters the maintainer named on #99.
# default: this shell's PATH (Homebrew bash 5, Python 3.12, git 2.56).
# The clone has the hooks set and a commit-graph written; the gates run serially, under a hard limit of
# 90 minutes, with stdin closed. Output: <scratch>/<label>.out; <scratch>/<label>.done when it ends
# (exit code, end time, count of changed paths in the clone after the run).
REPO=$1; SHA=$2; SCR=$3; LABEL=$4; MODE=$5
rm -rf "$SCR/$LABEL-clone" "$SCR/$LABEL.done" "$SCR/$LABEL.out"
git clone -q --no-local "$REPO" "$SCR/$LABEL-clone" || exit 9
cd "$SCR/$LABEL-clone" || exit 9
[ "$(git rev-parse HEAD)" = "$(git -C "$REPO" rev-parse "$SHA")" ] || { echo "clone HEAD is not $SHA" > "$SCR/$LABEL.done"; exit 9; }
git config core.hooksPath .githooks
git commit-graph write --reachable >/dev/null 2>&1
if [ "$MODE" = his ]; then export PATH=/usr/bin:/bin:/usr/sbin:/sbin; fi
{
  echo "# python3 starter-kit/quality_ratchet.py --run, in a --no-local clone of $(git rev-parse --short=12 HEAD) (hooks set, commit-graph written, serial)"
  echo "# PATH=$PATH"
  echo "# bash: $(bash --version | head -1)"
  echo "# python3: $(python3 --version 2>&1) ($(command -v python3))"
  echo "# git: $(git --version)"
  date -u +"# started %FT%TZ"
} > "$SCR/$LABEL.out"
/usr/bin/perl -e 'alarm 5400; exec @ARGV' python3 starter-kit/quality_ratchet.py --run >> "$SCR/$LABEL.out" 2>&1 < /dev/null
rc=$?
{ echo "exit $rc"; date -u +%FT%TZ; git status --porcelain | wc -l | tr -d ' '; } > "$SCR/$LABEL.done"
