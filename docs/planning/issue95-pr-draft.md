# Pull request: the #95 fix (built S455; OPENED S456 as KJ5HST/methodology#103)

**Status: OPENED 2026-11-28 (S456) as <https://github.com/KJ5HST/methodology/pull/103>**, at the operator's Yes to the exact text between the two `PR TEXT` markers. The branch went to the fork first (`git push origin fix/seed-context-budget-issue95`; the remote head read back equal to `30cfc3d5`), then `gh pr create` from `rmsharp:fix/seed-context-budget-issue95` onto `main` `d50ce290`. Read back from the API: title equal, body equal (5,459 B, the same sha-256 prefix on both sides), 3 commits, 7 files, +227 -9, mergeable `clean`, not a draft, 0 comments, 0 reviews, no CI checks (upstream runs none on a pull request). The maintainer had answered #95 on 2026-11-26 with "Yes, please open it", design call `warn`, and three changes. Everything below this status block is S455's text and facts, unchanged.

## What this is

- **The branch** is `fix/seed-context-budget-issue95` in this clone (checked out in a scratchpad worktree of S455, disposable; the branch itself is in the repository): three commits on `upstream/main` `d50ce290`, tip `30cfc3d5` (`8cad8993`, `d1a7e892`, `30cfc3d5`). `fix/seed-context-budget-issue95-as-built` (tip `59e4a0f5`) is the first build, kept as the alternative: the same three commits plus a `VERSION` bump to 1.3.2 and two raised gate floors. `fix/seed-context-budget-issue95-before-docstring` (tip `bf96fcee`) is the same tree as the tip but for one docstring line that began "Upstream issue #95".
- **Why the version and floors are out of the branch (measured):** with them, a merge with #99's head adds 3 conflict regions (the `VERSION` line, two floor lines) and a merge with #96's head adds 1 (the `tests-sh-passed` floor); without them the branch adds none (`issue95-pr-evidence/merge-trials.sh`, attributes off, its output in `issue95-pr-evidence/outputs.txt`). That is the standard #102 was held to. The operator may overrule it: the as-built branch is the other choice.
- **His three changes, and where each is:** (1) rebase on `main`, Test 35's `--layout legacy` gone: the new test runs `bin/sync --mode=commit --source=local`, commit 3. (2) `## Session History` dropped, the guard `^## ACTIVE TASK` with `expect_min: 1, max: 1`: commit 2, `starter-kit/context-budget.json`. (3) the 800 B floor stated in the template: commit 2, `starter-kit/CLAUDE_TEMPLATE.md`.
- **Left out on purpose:** the seed's last line (`*Session history accumulates below this line…*`). His answer on #100 ((a), transient) says it is reworded, in its own change; this pull request does not touch that line, and a merge with a change that does is clean (the line is two lines away from the only line this one edits).

<!-- BEGIN PR TEXT -->
**Title:** Fixes #95: the seed files pass the seed `.context-budget.json`, the tool counts bytes and warns on a placeholder purpose, and `bin/tests.sh` holds a day-zero test

Fixes #95, with the three changes you asked for on the issue and your design call (`warn`). Three commits on `main` (`d50ce290`), one per concern:

| Commit | Finding in #95 | What changes | New tests |
|---|---|---|---|
| `fix(budget): the line cap and the purpose floor count bytes, and a placeholder purpose is a warning` | 4, and the alternative under 3 | `context_budget.py` compared `len(l)` with `max_line_bytes` and `len(body.strip())` with `protected_min_bytes`, both characters, and printed "B". Both now count `len(x.encode())`. A fenced block that still holds the text named by the new config key `protected_placeholder` is a `warn` row (finding kind `placeholder`, remedy "Write your purpose"): it keeps its size in the table and the floor is not applied to it. A config without the key is judged as before. | 8 (4 red on `main`, 4 controls) |
| `fix(seeds): the seed SESSION_NOTES.md and CLAUDE_TEMPLATE.md pass the seed .context-budget.json` | 1, 2, 3 | The seed notes file wraps its 321-byte line 5 into three lines. The two structure checks on that file become one: `^## ACTIVE TASK`, `expect_min: 1`, `max: 1` (no `## Session History` heading is added). The template's Purpose placeholder sits inside a `budget:protected` fence, and its comment states the 800-byte floor that applies once the placeholder is replaced. The seed config names `<project-name>`, which the placeholder contains. | 5 (all red on `main`) |
| `test(budget): bin/tests.sh holds a day-zero pass-control for a fresh sync` | the test it asks for | `bin/sync --mode=commit --source=local` into a new project, the template copied to `CLAUDE.md`, then `context_budget.py --status --json`: no row over, and the placeholder warning the only finding. A paired control plants a 400-byte line in the seed `SESSION_NOTES.md` and expects the probe to report it. | 2 (shell) |

**The result.** A fresh `bin/sync` with the template copied to `CLAUDE.md` now exits 1 with no row over budget and the placeholder warning as the only finding. Exit 1, not 0, because `LEARNINGS.md` does not exist yet, so that row is unmeasured: the same exit as your control. The same route on `main` exits 2, with an `instrument` finding on `SESSION_NOTES.md`, a `line_bytes` finding on it, and a `protected` finding on `CLAUDE.md`.

**How each of the three changes is done**
1. *Rebase on `main`.* Nothing in the new test needs `--layout`. It is written against `main`'s `bin/sync`.
2. *`^## ACTIVE TASK`, `expect_min: 1, max: 1`.* One check replaces two: it still fails as an instrument when a restructured file matches nothing, and still fails when a second ACTIVE TASK appears. A file whose sessions write `###` records under the one `##` heading passes (a test says so).
3. *The floor in the template.* The comment names 800 bytes and says it comes from `protected_min_bytes` in the seed config. A test fails if the template stops naming the number the config declares.

**Adopter impact**
- The tool change reaches projects on their next `bin/sync` (`context_budget.py` is distributed). Counting bytes can only move the line cap from passing to over, and only for a line with non-ASCII text. Of the 12 projects read at their committed `HEAD` (stated on the issue), none moves.
- The seeds (`SESSION_NOTES.md`, `.context-budget.json`) reach new projects only: `bin/sync` never overwrites a seed. An existing project keeps its own config and its own `^## ` check, so it does not get the placeholder key or the single guard unless its owner copies them.
- `CLAUDE_TEMPLATE.md` is distributed, so a re-sync refreshes the template file; a project's own `CLAUDE.md` is untouched.

**Left alone on purpose**
- The `VERSION` line of `context_budget.py` and the gate floors (`context-budget-unit-tests` 148 to 161, `tests-sh-passed` 261 to 263 once the suite is clean). Other open pull requests edit those lines: a bump and the two raises add 3 conflict regions against #99 and 1 against #96, and none without them.
- The seed `SESSION_NOTES.md`'s last line, "Session history accumulates below this line." Your answer on #100 rewords it; that is a separate change, and this one does not touch the line.

**Checks**
- The repository's own gates on the tip (`python3 starter-kit/quality_ratchet.py --run`): 12/12 pass, 0 fail, 0 unmeasured. `bash bin/tests.sh` passes 263 (`main`: 261) and fails 0; the budget unit suite counts 161 (`main`: 148).
- Each commit alone, unit suite: 156 tests after the first, 161 after the second, both passing. `bin/tests.sh` ran on the tip only.
- Red first: the new unit tests run against `main`'s own tool, seeds and config fail 10 of 13; the three that pass are the controls (a short block without the key stays over, an emptied block with the key stays over, a real purpose passes). The day-zero route exits 2 on `main` and 1 here.
- Merged with each open pull request head (`git merge-tree --write-tree`, attributes off, which is GitHub's view) the branch adds no conflict region that head did not already have: #99, #98 and #102 merge cleanly with it; #96 conflicts only in `CHANGELOG.md`, with or without it. A change that rewords the seed's last line merges with it cleanly.
- `python3 starter-kit/context_budget.py --selftest` passes.


**Not shown:** Windows; a machine other than one Mac; a fresh project under the new layout that #99 adds (this is written against `main`, which has one layout).

🤖 Generated with [Claude Code](https://claude.com/claude-code)
<!-- END PR TEXT -->

## Facts beside the text (fork-only)

**Where each statement comes from** (measured or read in S455, 2026-11-27 to 28; the scratchpad files are disposable, the copies beside this draft are in `docs/planning/issue95-pr-evidence/`):

| Statement | Source |
|---|---|
| He answered #95 'Yes, please open it', design `warn`, and the three changes | his comment `IC_kwDORimiec8AAAABrU3xRQ` on #95, 2026-11-26T20:19:21Z, read in full at S455 Phase 0 |
| 12/12 gates, 263 passed, 0 failed, 161 budget tests, on the final tip | `quality_ratchet.py --run` on `30cfc3d5` in the worktree, results `7d19b7869d0c`, manifest `06181a10ec42`; the same hash on `bf96fcee`, whose tree differs by one docstring line (`git diff bf96fcee 30cfc3d5`) |
| 148 tests on `main`; 156 after commit 1; 161 at the tip | `python3 tools/test_context_budget.py` on an archive of `upstream/main`, then on each commit; section `unit-suite-final-tip-output.txt` of `outputs.txt` |
| 10 of 13 new tests red on `main`, 3 controls | the tip's test file run on an archive of `upstream/main`: 9 failures and 1 error; section `new-unit-tests-red-on-main-output.txt` of `outputs.txt` |
| The day-zero route: exit 1 here (over=0, placeholder only); exit 2 on `main` (instrument, line_bytes, protected); the planted 400-byte line reads over=1 | run by hand against `bin/sync --mode=commit --source=local` on each tree, then as the two assertions of the new test |
| No new conflict region against #99, #98, #102; #96 only its own `CHANGELOG.md` one | `merge-trials.sh`, the section `merge-trials-final-tip-output.txt` of `outputs.txt` |
| A bump and the two floor raises would add 3 regions against #99 and 1 against #96 | the three variants, the section `version-and-floor-variants-output.txt` of `outputs.txt` |
| A rewording of the seed's last line merges with the branch cleanly | a synthetic commit on `upstream/main`, `git merge-tree` exit 0 (S455, not saved as a file) |
| Under load, two `bin/status` tests of `bin/tests.sh` flake on `main` too | `status-flake-replay.sh`, section `status-flake-replay-output.txt` of `outputs.txt`: 20 of 3000 on `main`, 29 of 3000 on the branch, every failure exit 141; the first full run on the branch (load 60 to 115) read 261 passed, 2 failed, the two lines being those assertions. NOT in the PR text: it is `bin/tests.sh` of his repository and not part of this change; offering it to him as its own issue is the operator's call |
| Claims about the issue (321 B line, `^## ` expecting 2, no fence, characters printed as B) | the issue's body and `i95-record.md` §2, re-run today by the two unfixed-tree numbers above |

**Open choices for the operator before anything is sent**
1. Send the branch as it is (version and floors out, no new conflict region), or the as-built branch (`59e4a0f5`, version 1.3.2 and floors raised, which is what his own ledger entries usually do): recommended the first, per #102's standard.
2. The branch must be pushed to the fork for a pull request to exist (`git push origin fix/seed-context-budget-issue95`): his go-ahead; nothing is pushed.
3. The title and body above are shown to him first; opening, and any later edit, is `gh pr create` / `gh api -X PATCH`, read back.

