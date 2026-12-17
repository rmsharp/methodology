#!/usr/bin/env bash
# A lossy HANDOFFS.md trim, then the shard deleted and restored: the frozen proof reads OK.
# Usage: bash repro.sh /path/to/methodology/starter-kit/methodology_trim.py
set -eu
T=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
d=$(mktemp -d) && cd "$d"
git init -q . && git config user.name x && git config user.email x@x
mkdir -p docs/archive
python3 - <<'PY'
rec = lambda i: ("```handoff\nsession: S%d\ndate: 2026-01-%02d\nstatus: complete\nactive_task: x\n"
                 "what_was_done: %s\nnext_steps: n\nkey_files: k\ngotchas: g\nruntime_smoke: r\n"
                 "changelog_ref: c\ncommit: %040x\n```\nnotes for S%d\n" % (i, 6 - i, "x" * 34000, i, i))
open("HANDOFFS.md", "w").write("# Handoff Receipts\n\nThis file currently holds **0**.\n\n---\n\n"
                               + "---\n\n".join(rec(i) for i in range(6)))
open("CHANGELOG.md", "w").write("# Changelog\n\n---\n\n## 2026-01\n\n### 2026-01-01 · [ad hoc] seed\n\nbody\n")
PY
git add -A && git commit -qm seed
python3 -I "$T" --file HANDOFFS.md --write --today 2026-02-01 --cut 2 >/dev/null
SH=$(ls docs/archive/HANDOFFS-through-*.md)
# The loss: archived record S3 is dropped from the shard before the trim is committed.
python3 - "$SH" <<'PY'
import re, sys
p = sys.argv[1]; t = open(p).read()
open(p, "w").write(re.sub(r"(?s)```handoff\nsession: S3\n.*?(?=```handoff\n)", "", t, count=1))
PY
git add -A && git commit -qm "trim (lossy)"
rc=0; bash "$SH.verify.sh" >/dev/null 2>&1 || rc=$?; echo "proof after the lossy trim: exit $rc"
cp "$SH" ../keep.md && git rm -q "$SH" && git commit -qm "delete the shard"
cp ../keep.md "$SH" && git add "$SH" && git commit -qm "restore the shard"
rc=0; out=$(bash "$SH.verify.sh" 2>&1) || rc=$?
printf '%s\n' "$out" | grep -E '^ *(source|records|OK|FAIL)'
echo "proof after delete + restore: exit $rc"
