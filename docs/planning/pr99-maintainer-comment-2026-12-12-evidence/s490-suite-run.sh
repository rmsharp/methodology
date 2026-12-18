#!/bin/bash
# The shell suite on the branch's new head, in a fresh clone, under one set of tools. Its summary line is what the
# refreshed description of pull request 99 quotes; the seconds are NOT quoted (see below).
#
#   nohup bash s490-suite-run.sh <repository> <sha> <scratch directory> <label> <older|newer> > /dev/null 2>&1 < /dev/null &
#
# `older`: PATH=/usr/bin:/bin:/usr/sbin:/sbin, so bash is macOS's /bin/bash 3.2.57, python3 is /usr/bin/python3 3.9.6 and git is
# Apple's. `newer`: this shell's PATH (bash 5.2, Python 3.12, git 2.56). The clone is `--no-local`, at <sha>, with the hooks set;
# the run has a hard limit of 50 minutes and stdin closed. Output, in <scratch>: s490-timing-<label>.out (a header naming the tools
# and the load average at the start, then the suite's own output) and s490-timing-<label>.done (exit code, seconds, load average at
# the end, end time, changed paths in the clone). Read the suite's "Summary:" line, not the exit code alone.
#
# Why the seconds are not quoted: this script began as `s490-timings.sh`, which ran this suite and then the migration tool's own suite
# under both sets of tools, one after another. The machine was busy with other work (load average about 35 while the suite ran, 2.6 at
# its start; the 664 s of the earlier measurement was taken at 9 to 14), so the first run was far slower than the earlier one, the
# other runs were not started, and the time of a run taken then would not compare. Only the summary is used.
REPO=$1; SHA=$2; SCR=$3; label=$4; mode=$5
OLDER=/usr/bin:/bin:/usr/sbin:/sbin
NEWER=$PATH
clone="$SCR/s490-clone-$label"
rm -rf "$clone" "$SCR/s490-timing-$label.done" "$SCR/s490-timing-$label.out"
git clone -q --no-local "$REPO" "$clone" || { echo "clone failed" > "$SCR/s490-timing-$label.done"; exit 9; }
cd "$clone" || exit 9
git checkout -q "$SHA" || { echo "checkout failed" > "$SCR/s490-timing-$label.done"; exit 9; }
git config core.hooksPath .githooks
if [ "$mode" = older ]; then export PATH=$OLDER; else export PATH=$NEWER; fi
{
  echo "# bash bin/tests.sh , in a --no-local clone of $(git rev-parse --short=12 HEAD), hooks set"
  echo "# PATH=$PATH"
  echo "# bash: $(bash --version | head -1)"
  echo "# python3: $(python3 --version 2>&1) ($(command -v python3))"
  echo "# git: $(git --version)"
  echo "# load at start: $(uptime | sed 's/.*load averages*: //')"
  date -u +"# started %FT%TZ"
} > "$SCR/s490-timing-$label.out"
t0=$(date +%s)
/usr/bin/perl -e 'alarm 3000; exec @ARGV' bash bin/tests.sh >> "$SCR/s490-timing-$label.out" 2>&1 < /dev/null
rc=$?
t1=$(date +%s)
{ echo "exit $rc"; echo "seconds $((t1 - t0))"; echo "load-at-end $(uptime | sed 's/.*load averages*: //')"; date -u +%FT%TZ; echo "changed-paths $(git status --porcelain | wc -l | tr -d ' ')"; } > "$SCR/s490-timing-$label.done"
cd "$SCR" && rm -rf "$clone"
