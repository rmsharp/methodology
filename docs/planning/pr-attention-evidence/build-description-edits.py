#!/usr/bin/env python3
"""build-description-edits.py -- derive the PROPOSED descriptions of KJ5HST/methodology#99 and #102 from the live ones by
exact replacements (each old passage must occur exactly once). Fork only; posts nothing. Run from the repository root."""
import pathlib, sys
D = pathlib.Path("docs/planning/pr-attention-evidence")
EDITS = {
 99: [
  ("#98 and #96 are my two other open pull requests;",
   "#96, #98, #102, #103 and #104 are my other open pull requests;"),
  ("and `65990cd`, the head of #98.",
   "and `63f8cf2`, the head of #98."),
  ("Against #98's current head (`65990cd`), `git merge-tree` reports conflicts in 3 files and 5 regions (the trimmer 3, its tests 1, `.quality-gates.json` 1); #96 (open) conflicts in 2 files and 3 regions (`.quality-gates.json` 2, `bin/tests.sh` 1). This branch carries none of #98's three commits (`SESSION_NOTES.md` in the trimmer's ledger table; two messages and three exit-3 statements made true; a warning for an uncommitted front-matter edit): the trimmer here is your 1.8.2 with the layout changes on top. Both name the trimmer 1.9.0 for different changes (#98's first commit, and this branch's trimmer commit), so whichever lands second takes a later number.",
   "Against #98's current head (`63f8cf2`), `git merge-tree` reports conflicts in 3 files and 5 regions (the trimmer 3, its tests 1, `.quality-gates.json` 1); #96 (open) conflicts in 2 files and 3 regions (`.quality-gates.json` 2, `bin/tests.sh` 1), and on GitHub, which does not apply the `merge=union` driver, in `CHANGELOG.md` as well. #102, #103 and #104 merge with this branch without a conflict. This branch carries neither of #98's two commits (two messages and three exit-3 statements made true; a warning for an uncommitted front-matter edit): the trimmer here is your 1.8.2 with the layout changes on top. #98's earlier first commit, which added `SESSION_NOTES.md` to the trimmer's ledger table, was withdrawn after your answer on #100. Both name the trimmer 1.9.0 for different changes (#98's second commit, and this branch's trimmer commit), so whichever lands second takes a later number."),
 ],
 102: [
  ("Finding 2's step for `SESSION_RUNNER.md` depends on issue #95 being settled:",
   "Finding 2's step for `SESSION_RUNNER.md` depends on issue #95 being settled (#103 is open for it):"),
  ("Finding 4 depends on the answer to the question about `SESSION_NOTES.md` in my comment on #100.",
   "Finding 4, the question about `SESSION_NOTES.md`, has your answer on #100, and #104 carries the change."),
 ],
}
for n, edits in EDITS.items():
    t = (D / f"pr{n}-body-live.md").read_text()
    for old, new in edits:
        c = t.count(old)
        if c != 1: sys.exit(f"#{n}: old passage occurs {c} times: {old[:60]!r}")
        t = t.replace(old, new)
    (D / f"pr{n}-body-proposed.md").write_text(t)
    live = (D / f"pr{n}-body-live.md").read_bytes()
    print(f"#{n}: {len(edits)} passage(s) replaced, {len(live)} B -> {len(t.encode())} B")
    for old_hash in ("65990",):
        print(f"   '{old_hash}' left in the proposed text: {t.count(old_hash)}")
