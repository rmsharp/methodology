# PR #96: the corrected description (BL-79; drafted S459, not posted)

**Status: DRAFT. Nothing has been posted, pushed or sent to `KJ5HST/methodology`.** Editing #96's description is outward: his go-ahead, this text shown first.

## What he asked, and what the audit found

His comment on #96 (2026-11-26 20:19 UTC): the description says 68 tests and the suite at the head runs 89. The description was written at the PR's first two commits (`71224c57`, `ad5c980f`); his own third commit `b4af3293` (close_out_report.py 1.1.1) changed the tool, the tests, the gate and the ledger, and the body was never revised. Reading the WHOLE body against the head found seven stale statements (the first seven rows below; the 68 is one) and three things the third commit added that the body does not mention (the last three rows).

| Statement in the posted body | Posted | At head `b4af3293` | Section of `figures-output.txt` |
|---|---|---|---|
| tool size | 258 lines (twice) | **298** | lines |
| test file size, tests | 625 lines, 68 tests | **850 lines, 89 tests** | lines; close-out suite |
| gate `close-out-report-unit-tests` | min 68 | **min 89** | gate floors |
| hook mutants | fifteen | **eighteen** (15 at the second commit) | the tests at the head; close-out suite |
| `CHANGELOG.md` entries | two | **three** | CHANGELOG entries |
| "The shipped tool differs from the file run there in three docstring lines only" | stated of the shipped tool | **true only of the first two commits**; the third changes the receipt reader, the first-session case and the hook's no-receipt case | the diff `ad5c980f..b4af3293` of the tool (not a figure) |
| "`git merge-tree` against the heads of #92 and #94: clean" | names two old heads | **replaced** by a merge into `main` `d50ce290` | merge trials |
| "both scores" in Print, with no word on Session 1 | none | a first session's report says `n/a, first session` | the tool at the head |
| the receipt reader | not mentioned | one paragraph: read as `bin/check-handoff` reads, a parity test | the tests at the head |
| "A parity test" | absent | one sentence | twelve parity ledgers |

**Re-measured and unchanged** (the draft keeps them): `bin/tests.sh` 262 passed, 0 failed; ratchet 13/13, 0 unmeasured; 38 complete receipts read by the property test; SAFEGUARDS +544 B; BOOTSTRAP +9 lines and its snippet parses as JSON; README and CLAUDE +2 each; `bin/tests.sh` +7; `tests-sh-passed` 261 to 262; seven lint rules (R1 to R7); five judgment texts at 300 characters; "standard library only" (every import is in `sys.stdlib_module_names`); `SESSION_RUNNER.md` untouched, and upstream `main` does not name the tool or hold a manifest row for it either; a manifest row fails five checks in `tools/test_methodology_dashboard.py` (from three tests; 229 pass without the row).

## What the draft does not carry, for his decision

1. **#99.** Merged with the head of #96 and GitHub's own merge (no union driver), #99 (`47637be2`) adds three conflict regions beyond `CHANGELOG.md`: `.quality-gates.json` 2 and `bin/tests.sh` 1. #98, #102 and #103 add none. The draft says nothing of this: it is a merge-order fact about two open pull requests, not a figure of #96. His call whether #96's description should say it.
2. **The real harness was not re-run** on 1.1.1. The draft says so instead. Re-running the four `claude -p` scenarios costs model spend and is his to buy.
3. **"Three docstring lines only"** (the first two commits against the file run on the harness) is carried as the author wrote it; the file run there is gone and could not be re-measured.
4. **Two fork-word-scan hits are posted wording, unchanged:** "the operator reads" (line 14) and "I held back" (the last section). The scan hits the posted body identically (the control); the draft adds none. The first-person line is the author's decision, not a measurement.

## Posting (only on his go-ahead, text shown first)

```
cd <repo root>
sed -n '/<!-- BEGIN PR TEXT -->/,/<!-- END PR TEXT -->/p' docs/planning/pr96-description-evidence/pr96-description-draft.md | sed '1d;$d' > /tmp/pr96-body.md
gh api -X PATCH repos/KJ5HST/methodology/pulls/96 -F body=@/tmp/pr96-body.md --jq .updated_at     # not gh pr edit
gh api repos/KJ5HST/methodology/pulls/96 --jq .body | cmp - /tmp/pr96-body.md                       # read back; mind a trailing newline
gh api repos/KJ5HST/methodology/pulls/96 --jq .head.sha                                              # still b4af3293
```
The title does not change. Before posting, re-read the live body (`gh api repos/KJ5HST/methodology/pulls/96 --jq .body`) and compare it with `pr96-description-posted-body.md`: if he edited it since 2026-11-28, merge his edit, do not overwrite it.

## Files

`pr96-description-draft.md` (the text between its markers); `pr96-description-posted-body.md` and `pr96-description-posted-title.txt` (what GitHub served on 2026-11-28; do not edit); `measure-pr96-figures.sh` (every figure, from git objects and three serial `--no-local` clones); `figures-output.txt` (its verbatim output, ANSI colour codes stripped from the one quoted ratchet section; the ratchet itself was run once in a separate clean clone and quoted). The head of the PR when measured: `b4af3293448c9ba3fb4cc0f92650fb8607ce3c29`, upstream `main` `d50ce290`.
