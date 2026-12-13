#!/bin/bash
# The whole shell suite under the maintainer's interpreters, with ONLY his first fix applied.
#
#   bash run_suite_under_his_interpreters.sh <clone of #99's head> <scratch directory>
#
# Needs <scratch>/tests.patched.sh, which checks.sh writes (the head's bin/tests.sh with the heredoc at
# line 1669 moved to a temp file). It copies the clone (cp -R) so the clone itself is not run in; PATH has
# no Homebrew, so `bash` is /bin/bash 3.2.57, `python3` is /usr/bin/python3 3.9.6 and `git` is Apple's.
# Run it with nohup and < /dev/null: it takes about 9 minutes and has a hard limit of 50 minutes. Output:
# <scratch>/suite-run.out, and <scratch>/suite-run.done (the exit code and the end time) when it ends.
CLONE=$(cd "$1" && pwd); SCR=$(cd "$2" && pwd)
rm -rf "$SCR/suite-clone" "$SCR/suite-run.done"
cp -R "$CLONE" "$SCR/suite-clone" && cp "$SCR/tests.patched.sh" "$SCR/suite-clone/bin/tests.sh" || exit 9
cd "$SCR/suite-clone" || exit 9
git config core.hooksPath .githooks
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
date -u +%FT%TZ > "$SCR/suite-run.start"
/usr/bin/perl -e 'alarm 3000; exec @ARGV' /bin/bash bin/tests.sh > "$SCR/suite-run.out" 2>&1 < /dev/null
{ echo "exit $?"; date -u +%FT%TZ; } > "$SCR/suite-run.done"
