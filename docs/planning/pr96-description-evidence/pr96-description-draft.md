# PR #96: the corrected description (drafted S459, POSTED S460)

**Status: POSTED at S460 (2026-11-29T00:04:56Z UTC), at his Yes to this exact text, shown inline first; read back exact (5,839 B, equal to `pr96-description-posted-v2-body.md`).** The text between the markers below is what GitHub serves now. Nothing else was sent to `KJ5HST/methodology`.

**What he asked, 2026-11-26 20:19 UTC** (the #96 comment): "One small fix: the description still says 68 tests, and the suite at the head runs 89." The whole body was read against the head `b4af3293` and every figure re-measured (`measure-pr96-figures.sh`, `figures-output.txt`); the 68 was one of several stale figures, listed in `README.md` of this folder.

**Title:** unchanged (`pr96-description-posted-title.txt`).

**Body:** between the two markers below. The body the API served before the S460 post, byte for byte, is `pr96-description-posted-body.md` (superseded); do not edit that file.

<!-- BEGIN PR TEXT -->
## What this adds

`starter-kit/close_out_report.py`: one definition of the Phase 3G close-out report's shape, used both to print the report and to check it, so a session never hand-formats the last thing the operator reads.

- **Print.** `python3 close_out_report.py --deliverable … --outcome done|partial|blocked --well … --badly … --predecessor … --next …` prints the report. The mechanical facts (session, date, both scores, HEAD, uncommitted count, the gate-run citation) come from the newest `HANDOFFS.md` receipt and from `git`, never from the caller. A first session has no predecessor to score, so its report says `n/a, first session` where the score would be. The five texts the caller supplies are each capped at 300 characters, and longer input is refused, not cut.
- **Lint.** `--check FILE` (or `-` for stdin) checks a message against seven shape rules: the heading, the five labels in order, the closing line, both scores, the HEAD sha, no pipe characters, and a 2,000-byte cap. Exit 1 on any breach.
- **Hook (optional).** `--hook` is a Claude Code `Stop` / `SessionStart` hook. When a close-out has happened in the session and the final message is not the report, it blocks once and asks the agent to print the generated one. It only ever adds a message: every uncertainty resolves to allow, an internal error exits 0, and its state lives under `.git/`, never tracked.

The receipts are read the way `bin/check-handoff` reads them, so the four-backtick example in the Format section of `starter-kit/HANDOFFS.md` is not mistaken for one. That checker is canonical-only and this tool is distributed, so the reader is written twice, and a test fails on the first ledger where the two disagree.

Python 3 standard library only, 298 lines.

## Why

§3G specifies the report's content (four items, then "STOP") but not its shape, so a message can satisfy every word of it and still not read as the close-out report. In a project that runs this framework every session, that happened four times with the rule in context. A better sentence did not fix it; a tool that renders and lints the report can.

## What changes

| File | Change |
|---|---|
| `starter-kit/close_out_report.py` | new, 298 lines |
| `tools/test_close_out_report.py` | new, 850 lines, 89 tests |
| `bin/tests.sh` | +7: runs the new suite |
| `.quality-gates.json` | gate `close-out-report-unit-tests` (min 89) added; `tests-sh-passed` 261 → 262 (tightened, measured) |
| `starter-kit/SAFEGUARDS.md` | +1 bullet (+544 B) in "Close-Out Completeness Hook" |
| `starter-kit/BOOTSTRAP.md` | Step 10 gains the Claude Code settings snippet (it parses as JSON) |
| `README.md`, `CLAUDE.md` | list the tool and its tests |
| `CHANGELOG.md` | three entries |

## How it was checked

- **`tools/test_close_out_report.py`, 89 tests.** Each lint rule is seen refusing a corrupted report. The hook's decision table (one test per row) is driven with the payload shape recorded from Claude Code 2.1.288. Eighteen mutants each break one decision and must turn a named test red. A property test prints and lints a report for every complete receipt this repository keeps (38 today). A parity test gives `bin/check-handoff` and this tool's reader twelve ledgers built to tell them apart, then the seed, the ledger and its archives, and requires the same receipts from both.
- **`bash bin/tests.sh`:** 262 passed, 0 failed (261 before).
- **`python3 starter-kit/quality_ratchet.py --run`**, in a clean clone of the branch: 13/13 gates pass, 0 unmeasured.
- **The hook on the real harness, on the first two commits.** Four `claude -p` scenarios on Claude Code 2.1.288 (small model, scratch repositories): with no close-out the hook left the session alone; with a close-out done and the final message "Done." it blocked once and the model then printed a report that passed the lint; a follow-up question afterwards was allowed with no second report; after a later commit it blocked again and the model printed a fresh report with the new HEAD. The tool of those two commits differs from the file run there in three docstring lines only. The third commit (1.1.1) changes how the receipts are read, excuses a first session from a predecessor score, and makes the hook allow quietly on a ledger with no receipt; three new rows of the unit suite's decision table cover them, and they were not re-run on the real harness. Not measured: larger models, compaction, and a watched close-out in an interactive session, which is why the hook is offered as optional configuration.
- **Merge.** Merged into `main` (`d50ce290`) with the repository's `merge=union` driver for `CHANGELOG.md`, the head merges clean. GitHub's merge does not apply that driver and shows one conflict, in `CHANGELOG.md`.

## What this does not do

- **It is not distributed.** There is no `bin/_manifest.py` row, so `bin/sync` does not deliver the tool; adopters copy it, as `SAFEGUARDS.md` already says for `bin/check-handoff`. A manifest row fails five checks in `tools/test_methodology_dashboard.py` (the dashboard cross-checks the manifest in three places), so distributing the tool is a separate, larger change.
- **`SESSION_RUNNER.md` is untouched.** §3G does not yet say "run the tool".
- **Adopter impact:** `bin/sync` updates `SAFEGUARDS.md` (+544 B) and `BOOTSTRAP.md` (+9 lines) in adopters' trees. No new file arrives and no hook is installed for anyone.
- It judges the report's shape only, not its quality, and it does not nag when a close-out is skipped.

## Your call

Whether to follow up with distribution: a manifest row, the dashboard's three cross-references, and a net-zero-byte §3G edit that tells a session to run the tool. I held back because it would make this PR larger and would overlap the dashboard files.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
<!-- END PR TEXT -->
