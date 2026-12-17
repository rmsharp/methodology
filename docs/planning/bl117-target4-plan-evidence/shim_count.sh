#!/usr/bin/env bash
# DONE criterion (c) of Phase 1, tried on a two-gate manifest so the verification command is known to work.
# Counts how many times a `python3 tools/test_<suite>.py` command is started, with a `python3` shim first on PATH
# that logs the invocation and runs the real python3. Usage: shim_count.sh <scratch clone root>
set -uo pipefail
root="$1"; real="$(command -v python3)"
dir="$(mktemp -d)"; log="$dir/log"; : > "$log"
printf '#!/bin/bash\nfor a in "$@"; do case "$a" in *tools/test_*.py*) echo "$a" >> "%s";; esac; done\nexec "%s" "$@"\n' "$log" "$real" > "$dir/python3"
chmod +x "$dir/python3"
cd "$root"
run() {  # run <label> <manifest-json>
    cp .quality-gates.json "$dir/gates.keep"; printf '%s' "$2" > .quality-gates.json; : > "$log"
    PATH="$dir:$PATH" "$real" starter-kit/quality_ratchet.py --run < /dev/null > "$dir/out" 2>&1
    echo "$1: suite started $(grep -c 'tools/test_upstream_news.py' "$log") time(s); $(sed 's/\x1b\[[0-9;]*m//g' "$dir/out" | sed -n 's/.*\([0-9][0-9]*\/[0-9][0-9]* pass · [0-9]* fail · [0-9]* unmeasured\).*/\1/p;/unmeasured/q')"
    cp "$dir/gates.keep" .quality-gates.json
}
# the tree before: the suite is a gate of its own AND runs inside the shared command (here a stand-in for tests.sh)
run "before (a gate of its own, and inside the shared command)" '{"gates":[
 {"name":"shared-passed","direction":"min","threshold":1,"command":"bash -c \"python3 tools/test_upstream_news.py >/dev/null 2>&1; echo 1 passed\"","extract":"(\\d+) passed"},
 {"name":"suite-count","direction":"min","threshold":55,"command":"python3 tools/test_upstream_news.py","extract":"Ran (\\d+) tests"}]}'
# the prototype's shape: the count gate shares the command and reads a line the command prints
run "after  (the count gate shares the command)" '{"gates":[
 {"name":"shared-passed","direction":"min","threshold":1,"command":"bash -c \"python3 tools/test_upstream_news.py 2>&1 | sed -n s/^Ran/suite-count:/p; echo 1 passed\"","extract":"(\\d+) passed"},
 {"name":"suite-count","direction":"min","threshold":55,"command":"bash -c \"python3 tools/test_upstream_news.py 2>&1 | sed -n s/^Ran/suite-count:/p; echo 1 passed\"","extract":"suite-count: (\\d+) tests"}]}'
git checkout -q -- .quality-gates.json 2>/dev/null; rm -rf "$dir"
