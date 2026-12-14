#!/bin/bash
# Re-runs the six "Known gaps" of the description of pull request 99 on the branch head, in scratch projects.
#   CAND = a clean clone of the branch head (the tools under test); UP = a clean clone of upstream's main.
# Read-only on both. Every project is built in a fresh temporary directory.
#   CAND=<clone> UP=<clone> bash pr4c-gaps.sh
CAND=${CAND:?set CAND to a clean clone of the branch head}
UP=${UP:?set UP to a clean clone of upstream main}
W=$(mktemp -d); cd "$W" || exit 1
echo "tools: $(git -C "$CAND" rev-parse --short=8 HEAD); upstream main: $(git -C "$UP" rev-parse --short=8 HEAD)"

mk() { git init -q "$1"; git -C "$1" config user.email f@example.invalid; git -C "$1" config user.name f
       echo x > "$1/README.md"; git -C "$1" add -A; git -C "$1" commit -q -m init; }

# An older-format ledger, shaped like the one a real project had: a dated entry, a [v1.0] heading with a paragraph
# under it that belongs to no entry, and three entry headings without the `### YYYY-MM-DD · ` prefix.
ledger() { python3 -I - "$1" <<'PY'
import sys
para = ("The reviewers' comments were answered point by point and the figures were regenerated from the archived data; "
        "the manuscript was rebuilt, the references were checked against their sources, and the build was tagged. ") * 3
t = "# Changelog\n\nWhen completing work, remove the item from `BACKLOG.md` and add an entry here.\n\n"
t += "### 2026-10-08 · [ad hoc] Methodology sync, before the layout move\n\n" + para + "\n\n"
t += "## [v1.0] — 2026-05-08\n\nThe paper is closed at commit `692b502`, tagged `v1.0`. No further sessions.\n\n"
for n in (3, 2, 1):
    t += "### 2026-05-08 — Session %d close-out (Phases %d)\n\n%s\n\n%s\n\n" % (n, n, para, para)
open(sys.argv[1], "w", encoding="utf-8").write(t)
PY
}
# A project synced by the branch's tool, with that ledger, and (optionally) the ledger hook at .githooks/pre-commit.
proj() { mk "$1"; python3 -B "$CAND/bin/sync" "$1" >/dev/null 2>&1; ledger "$1/CHANGELOG.md"
         if [ -n "$2" ]; then mkdir -p "$1/.githooks"; git -C "$2" show HEAD:.githooks/pre-commit > "$1/.githooks/pre-commit"; chmod +x "$1/.githooks/pre-commit"; fi
         git -C "$1" add -A; git -C "$1" commit -q -m "synced project"; }

echo; echo "===== GAP 1: a sync meets an edited framework file ====="
mk p1; python3 -B "$CAND/bin/sync" p1 >/dev/null 2>&1; git -C p1 add -A; git -C p1 commit -q -m sync
echo "local edit" >> p1/SAFEGUARDS.md; git -C p1 commit -q -am "edit"
python3 -B "$CAND/bin/sync" --dry-run p1 2>&1 | sed -n '/ERROR/,$p' | cut -c1-170; echo "exit ${PIPESTATUS[0]}"

echo; echo "===== GAP 2 and the first half of GAP 4: tier 1, the budget hook, then the moved dashboard ====="
mk p2; python3 -B "$CAND/bin/sync" p2 >/dev/null 2>&1; git -C p2 add -A; git -C p2 commit -q -m sync
( cd p2 && python3 -B methodology_dashboard.py --no-open >/dev/null 2>&1; echo "dashboard at the root: exit $?; history at the root: $(wc -l < dashboard_history.jsonl | tr -d ' ') line" )
git -C p2 add -A; git -C p2 commit -q -m "first dashboard run" >/dev/null 2>&1
( cd p2 && python3 -B context_budget.py install-hook 2>&1 | head -1 | sed "s#$W#<tmp>#" )
python3 -B "$CAND/bin/migrate-layout" p2 --tier 1 2>&1 | grep -E "WARNING|hooks:" | cut -c1-210
python3 -B "$CAND/bin/migrate-layout" p2 --tier 1 --apply > p2.apply 2>&1; echo "apply exit $?; $(grep '^APPLIED' p2.apply | cut -c1-60)"
( cd p2 && python3 -B methodology/methodology_dashboard.py --no-open >/dev/null 2>&1; echo "moved dashboard: exit $?"
  echo "history at the root:    $( [ -f dashboard_history.jsonl ] && echo "present, $(wc -l < dashboard_history.jsonl | tr -d ' ') line" || echo absent )"
  echo "history in methodology/: $( [ -f methodology/dashboard_history.jsonl ] && echo "present, $(wc -l < methodology/dashboard_history.jsonl | tr -d ' ') line" || echo absent )" )

echo; echo "===== GAP 3: an older-format ledger through the migration ====="
mk p4; python3 -B "$CAND/bin/sync" p4 >/dev/null 2>&1; ledger p4/CHANGELOG.md; git -C p4 add -A; git -C p4 commit -q -m "synced, older-format ledger"
( cd p4 && python3 -B "$CAND/bin/check-ledger" --file CHANGELOG.md 2>&1 | cut -c1-110; echo "check-ledger before: exit ${PIPESTATUS[0]}" )
python3 -B "$CAND/bin/migrate-layout" p4 --apply > p4.apply 2>&1; echo "apply exit $?; $(grep -E '^APPLIED|^ROLLED' p4.apply | cut -c1-70)"
echo "headings, in order:"; grep -nE '^#{1,3} ' p4/methodology/CHANGELOG.md | cut -c1-100
( cd p4 && python3 -B "$CAND/bin/check-ledger" --file methodology/CHANGELOG.md 2>&1 | cut -c1-110; echo "check-ledger after: exit ${PIPESTATUS[0]}" )

echo; echo "===== GAP 4, second half, and GAP 5: the ledger hook as it is on upstream's main ====="
proj p8 "$UP"; git -C p8 config core.hooksPath .githooks
echo c >> p8/README.md; git -C p8 add README.md; git -C p8 commit -q -m x >/dev/null 2>&1; echo "before the move, a commit with no ledger entry: exit $? (non-zero = refused)"; git -C p8 reset -q --hard HEAD
python3 -B "$CAND/bin/migrate-layout" p8 --apply > p8.apply 2>&1; echo "migration with that hook armed: exit $?"; grep -E "WARNING|^APPLIED|^ROLLED" p8.apply | cut -c1-200
echo c2 >> p8/README.md; git -C p8 add README.md; git -C p8 commit -q -m "no ledger" >/dev/null 2>&1; echo "after the move, the same commit: exit $? (0 = passed with no ledger entry)"

echo; echo "===== GAP 5: the same, with the hook of this branch ====="
proj p10 "$CAND"
python3 -B "$CAND/bin/migrate-layout" p10 --apply > p10.apply 2>&1; echo "migration: exit $?; $(grep -E '^APPLIED|^ROLLED' p10.apply | cut -c1-60)"
git -C p10 config core.hooksPath .githooks
echo c >> p10/README.md; git -C p10 add README.md; git -C p10 commit -q -m "no ledger" > p10.commit 2>&1; echo "after the move, a commit with no ledger entry: exit $? (non-zero = refused)"; grep -m1 "failure mode" p10.commit | cut -c1-100

echo; echo "===== GAP 6: files of the project that name a moved file ====="
proj p11; mkdir -p p11/scripts
printf '#!/bin/sh\ncat SESSION_RUNNER.md | head -1\n' > p11/scripts/read.sh
printf 'import os\nopen(os.path.join(".", "CHANGELOG.md")).read()\n' > p11/scripts/tool.py
printf '# notes\nSee SESSION_RUNNER.md for the procedure; it is not read by any script.\n' > p11/NOTES.md
git -C p11 add -A; git -C p11 commit -q -m "project files that name moved files"
python3 -B "$CAND/bin/migrate-layout" p11 2>&1 | grep -E "^  (scripts|other):|^    (scripts|NOTES)" | cut -c1-150
echo "done"
