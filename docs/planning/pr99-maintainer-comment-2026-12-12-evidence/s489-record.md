# S489 (2026-12-17): the three pieces pull request 99's description promised, built on the local branch

Fork only; not distributed. **Nothing was pushed, posted or sent to `KJ5HST/methodology`.** Local branch `feat/methodology-directory` is
`f1fa1d23` (46 commits, 50 files, +19,362 / -1,108 against `upstream/main` `85b8d403`); `origin/feat/methodology-directory` and #99 still hold
`a90490cc` (42 commits, 49 files, +18,909 / -1,108). A trial merge of the new head into `upstream/main` exits 0 (`git merge-tree`).

## Why they were not done before

The description of #99 promises three things in the maintainer-facing voice: the dry run should say which moves the apply would roll
back; the move should re-aim the ledger header's links; one ledger entry for the whole pull request is the branch's last commit. S485's plan
wrote them as "owed after his answer on the floor, each its own go-ahead". Nobody imposed that: the operator
did not say it (his only hold was on the reply text, released when it was posted on 2026-12-15) and the maintainer did not ask for it; S485's receipt wrote it
and the memory notes carried it forward. Only the floor's
*value* depends on his answer, and it is one constant. The operator asked why the pieces were not done (S489 Phase 0) and chose to build them locally.

## What was built (four commits on the local branch, on top of `a90490cc`)

| Commit | What | Tests |
|---|---|---|
| `dda5cdf7` | `bin/migrate-layout` re-aims the links in a ledger's **header** (`CHANGELOG.md`, `HANDOFFS.md`: everything before the first record outside a fence) at the files' new place. A rooted link stays rooted, a percent-encoded one stays encoded, `#fragment` kept; entries, fenced examples, URLs and files that do not move are left alone; a receipt ledger whose header cannot be told from its receipts (a fence that never closes) is left as it is and does not refuse the plan. The dry run lists each link (`ledger_links`), the ledger's one entry says how many were rewritten, and the ledger-mention count leaves those lines out. | 14 new; 12 of the first 13 red on the unchanged tool, the 14th fails when the tool refuses instead of leaving the header (mutation check, first fixture was wrong: a four-backtick prefix does not stay open in the seed, five do) |
| `51451fa3` | The dry run rehearses the apply's commit in a throwaway `--shared` clone and names every tracked move below `RENAME_FLOOR` (90), with the reason the apply would give: `rename_check` in the JSON, a WARNING in the text. One function (`weak_moves`) and one constant serve the dry run, the apply and the commit message. Exit code stays 0 for a dry run. A refused run and an apply skip the rehearsal. | 8 new, all red before; one asserts the dry run's list is the list the apply then rolls back on; one asserts the project's object count is unchanged by a dry run |
| `baf09f25` | `migrate-layout-unit-tests` floor 282 to 304 (the measured count). | the ratchet's own `--precommit`: exit 0 |
| `f1fa1d23` | The one ledger entry for the whole pull request, last commit, in the maintainer's `- **Action:**` form; no session or backlog codes. | `check-ledger`, `check-ledger --all`, `check-links`: OK |

A slip caught only because I ran the neighbouring classes: after extracting `weak_moves`, the apply path no longer defined `renames`, which a later
line of `apply_migration` reads for its report; the new classes did not exercise that line, the existing apply tests crashed on it (`NameError`). Fixed
before the commit.

## Verification

- **Whole ratchet on `f1fa1d23`, serial, `--no-local` clone with hooks set and a commit-graph written** (`run_ratchet.sh`):
  macOS's own tools (bash 3.2.57, Python 3.9.6, Apple git 2.54.0) **18/18, 0 unmeasured**, 28.4 min (`s489-gate-run-older-f1fa1d23.txt`);
  bash 5.2.37, Python 3.12.15 **18/18**, 23.2 min (`s489-gate-run-standard-f1fa1d23.txt`). Both read results `860148a40c7d`, manifest `d4fd537b4d08`,
  0 changed paths in the clone afterwards. `tests-sh-passed` 309, `migrate-layout-unit-tests` 304 (its floor, so a deleted test reads one short).
- `bin/check-layout-literals`: 0 sites; the report is 389 bytes and byte-identical under 3.12 and 3.9; **143 acknowledged lines (the description says 139)**.
- **Real data, the 12 adopter projects** (`s489-adopters-dry-run-vs-apply.py`, each in a `--no-local` clone, the branch's `bin/sync` first where a tracked file was not
  current): 7 plans, 5 "nothing to do". On the 7: the dry run warned for none and the apply rolled back none (they agree on all 7), and **the
  lines the applied commit removed from the ledgers equal the header links the dry run listed, project by project: 4, 0, 8, 2, 0, 8, 7**
  (`s489-adopters-table-skip-checks.txt`). With the tool's own before-and-after checks on, the five that had header links (wsfct, mts-system,
  claude_work, model_project_constructor, Philippians) applied with exit 0, not 4 (`s489-adopters-table-with-checks.txt`). **What the 29 real rewrites
  are:** 5 of `docs/methodology/FRAMEWORK_APPARATUS.md#the-action-ledger`, and 24 links to a shard in `docs/archive/` and its `.verify.sh` (the shape of the trimmer's pointer block),
  which a move to `archive/` also leaves dead. **Not covered by real data:** no adopter has a ledger short enough to trip the floor, so the warn-then-roll-back
  case is held by the fixture tests only.
- Cost: on the 44-file fixture project the dry run went from 1.83-1.90 s to 2.31-2.60 s over five runs each (about 0.55 s, with the `--shared` clone). On the 7 real projects it is 1.5 to 3.0 s slower; 1.1 s of that also shows
  on the 5 plans where the new code does not run (the old tool was exported without a `.git`), so the rehearsal itself costs 0.4 to 1.9 s. `--shared`
  clones this repository's 99 MB history in 0.5 s against 13.0 s for `--no-local`; a dry run adds no objects to the project (`git count-objects -v` equal).

## Decisions I made that he or the maintainer may flip

1. **The floor stays 90%** (the value is `RENAME_FLOOR`, one line); the maintainer's question, 50% or 90% with the dry run warning first, is still open and unanswered.
2. **The dry run exits 0 when it warns.** A refusal exits 1 and an apply that rolls back exits 3; a warning is a report. Flipping it is one line plus tests.
3. **Only `CHANGELOG.md` and `HANDOFFS.md` headers.** `SESSION_NOTES.md` is a ledger by this tool's own list but has no records (it is replaced each session), and its seed has no such link.
4. A header the tool cannot read leaves it alone (HANDOFFS.md) rather than refusing the plan; CHANGELOG.md's unreadable fence still refuses, as before.

## What the live description and its details document now misstate (if the branch were pushed)

Read from the live body on 2026-12-17 (`gh pr view 99`, 44,672 B) and `pr-composition-evidence/pr4c-draft15-details.md`; nothing was edited.

| Where | Says | Would be |
|---|---|---|
| description, "this branch's head" and every `a90490c` | `a90490c` | `f1fa1d2` (and the evidence file names `s485-gate-run-*-a90490cc.txt` gain the `s489-` pair) |
| "The branch is 42 commits ... 33 of the earlier series replayed and nine new" | 42 / nine | 46 / 13 new (four more: header links, dry-run check, floor, entry) |
| "The branch is 42 commits and adds 18,909 lines"; details "2,564 + 7 + 16,338 = 18,909" | 42 / 18,909 | 46 / 19,362 (50 files; the breakdown must be re-run with `pr4c-draft15-facts.sh`) |
| "27 of the 42 commits end with a `(cherry picked from commit ...)` line" | 27 of 42 | 27 of 46 |
| "139 acknowledged lines" (with the 389-byte report) | 139 | 143; the 389 bytes still holds |
| "the 42 commits were made without your pre-commit hook" | 42 | 46 |
| "No `CHANGELOG.md` entry ... it is not in the branch yet, and will be its last commit" | not in the branch | in the branch, its last commit |
| "neither is in the branch yet; I will add both to this branch unless you would rather have them as a follow-up" (the floor and the header link) | not in the branch | the dry run's warning and the header rewrite are in; **the floor itself is not decided** |
| "0 refusals over 42 commits; 12 gates become 18" and "`migrate-layout-unit-tests` (282)" | 42 / 282 | 46 / 304 |
| "`a90490c` is the head tested" and the two tables of runs | `a90490cc` | `f1fa1d23`, with the two runs above |
| details "Its own suite of 282 tests takes 472 s" | 282 / 472 s | 304 tests; re-time on bash 5.2.37 / Python 3.12.15 |

A refresh is a PATCH of the description plus, if wanted, a comment: each is the operator's go-ahead with the full text shown first, and the push of the four commits
(lease pinned to `a90490cc`, read from `git rev-parse origin/feat/methodology-directory`, never typed) is its own.
