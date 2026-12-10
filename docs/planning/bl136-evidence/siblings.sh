#!/usr/bin/env bash
# BL-136 siblings: which other single-path `git log` shapes answer differently under log.follow=true.
set -uo pipefail
on()  { git -C "$1" -c log.follow=true  "${@:2}"; }
off() { git -C "$1" -c log.follow=false "${@:2}"; }
cmp1() {  # cmp1 <label> <repo> <git args...>
    local a b; a="$(off "$2" "${@:3}")"; b="$(on "$2" "${@:3}")"
    local na nb; na=$(printf '%s' "$a" | grep -c . ); nb=$(printf '%s' "$b" | grep -c . )
    [ "$a" = "$b" ] && echo "same    $1 ($na line(s))" || echo "DIFFERS $1 (off: $na line(s), on: $nb)"
}
R="$1"
echo "== this repository =="
cmp1 "frontier, git log -1 -- CHANGELOG.md (trim P1, dashboard, Phase 0)" "$R" log -1 --format=%H -- CHANGELOG.md
cmp1 "frontier, git log -1 -- HANDOFFS.md" "$R" log -1 --format=%H -- HANDOFFS.md
cmp1 "context_budget _behind walk, SESSION_RUNNER.md" "$R" log --format=%H -- starter-kit/SESSION_RUNNER.md
cmp1 "context_budget _behind walk, context_budget.py" "$R" log --format=%H -- starter-kit/context_budget.py
cmp1 "context_budget size_history (--first-parent), CLAUDE.md" "$R" log --first-parent "--format=%H %cI" -- CLAUDE.md
cmp1 "two paths (ratchet gate history)" "$R" log --format=%H -- .quality-gates.json methodology/.quality-gates.json
echo "== a ledger whose newest change is a merge =="
M="$(mktemp -d "$2/m.XXXXXX")"; g() { git -C "$M" -c user.email=t@t -c user.name=t -c commit.gpgsign=false "$@"; }
g init -q -b main; printf 'a\n' > "$M/CHANGELOG.md"; g add -A; g commit -qm c1
g checkout -qb side; printf 'side\n' > "$M/CHANGELOG.md"; g commit -qam s1
g checkout -q main; printf 'main\n' > "$M/CHANGELOG.md"; g commit -qam c2
g merge -q side >/dev/null 2>&1; printf 'main\nside\n' > "$M/CHANGELOG.md"; g add -A; g commit -qm merge
echo "off: frontier = $(off "$M" log -1 --format=%s -- CHANGELOG.md), commits after it: $(off "$M" rev-list --count --no-merges "$(off "$M" log -1 --format=%H -- CHANGELOG.md)..HEAD")"
echo "on:  frontier = $(on "$M" log -1 --format=%s -- CHANGELOG.md), commits after it: $(on "$M" rev-list --count --no-merges "$(on "$M" log -1 --format=%H -- CHANGELOG.md)..HEAD")"
rm -rf "$M"
