# The #98 rework, built locally (S457, 2026-11-28)

**What he asked (2026-11-26, in #100, answering (a) "transient"):** "Please withdraw #98's first commit and rebase the other two on `main`."
This is that, **local only**. `origin` and PR #98 still hold the old head `65990cda`; nothing was pushed, commented or edited.

| | Old (what PR #98 carries) | New (local branch `feat/trim-session-notes-ledger-issue93`) |
|---|---|---|
| Tip | `65990cda` (3 commits; kept as branch `feat/trim-session-notes-ledger-issue93-before-s457`) | `63f8cf28` (2 commits) |
| Commit 1 | `39825279` SESSION_NOTES.md joins the ledger table, 1.9.0 | **withdrawn** |
| Commit 2 | `3df5b0cd` two messages and three exit-3 statements, 1.9.1 | `5b90339d`, **1.8.3**, tests 227 to 232 |
| Commit 3 | `65990cda` FRONTIER_FRONT_MATTER_UNCOMMITTED, 1.10.0 | `63f8cf28`, **1.9.0**, tests 232 to 251 |
| Base | `upstream/main` `d50ce290` | `upstream/main` `d50ce290` |

Dropping a commit that the other two were stacked on is not a free `rebase --onto`; four things had to be redone by hand.

1. **Versions and the floor.** The trimmer on `main` is 1.8.2 with 227 tests. Commit 2 is wording only: 1.8.3, floor 232. Commit 3 adds a finding code: minor, 1.9.0, floor 251. Both commit messages, both `CHANGELOG.md` entries and the version comment were renumbered; the counts are measured (232, then 251), not added up.
2. **One test left out.** `test_it_fires_for_an_active_task_edit_in_the_notes_file` needs `SESSION_NOTES.md` to be a ledger (a helper from the withdrawn commit's test class). The other 18 tests of the guard use `HANDOFFS.md` and `CHANGELOG.md`, which are ledgers on `main`. Comments and the one `FRAMEWORK_APPARATUS.md` example that named a `SESSION_NOTES.md` session were reworded to a true example (a hand-edited title); the warning itself is unchanged.
3. **`merge=union` put dropped text back.** `CHANGELOG.md` is merged with the union driver, so each pick re-added the withdrawn commit's 1.9.0 entry and the old 1.9.1 entry beside the new ones. Both entries were rebuilt from `HEAD`'s text plus commit 3's, not resolved in place.
4. **The old pushed head carried a fork code.** Commit 1 added a dangling copy of a section header, "Issue #93, the abort code (the fork's BL-118)", to `tools/test_methodology_trim.py` (the file's real header, reworded, is already on `main`). `fork-word-scan.sh` on `65990cda` hits it; on `63f8cf28` the one hit is `BL-27`, which is **upstream's own** code (8 uses in its trimmer, 9 in its tests). The conflicted test file's "theirs" side ended with that stray header, so taking only commit 3's own block out of it, not the side whole, is what kept the header out.

## Evidence (`outputs.txt`, one section per measurement, verbatim tool output)

| Section | Question | Answer |
|---|---|---|
| `gate-output-63f8cf28` | Do upstream's 12 gates pass on the tip? | **12/12**, 0 unmeasured, in a `--no-local` clone of the branch, serial; `trimmer-unit-tests` 251 against 251, `tests-sh-passed` 261 against 261 |
| `mutation-output` | Does the reduced guard suite still kill the mutants? | 12 mutants, **11 killed**, M5 survives (the equivalent mutant the recorded run named); same as `../mutation-front-matter-warning.txt` |
| `exit-by-version-output` | Is "a proof frozen before 1.8.1 exits 1, 1.8.1 and later exit 3" still true under the new number? | 1.8.0 exits 1; 1.8.1 and **1.8.3** exit 3 |
| `merge-trials-output` and `merge-trials-by-hand-output` | Does the new tip add conflicts against the other open pull requests? | #99: **5 regions, the same 5 as the old tip**; #96: none beyond its own 1; #102 and #103: clean. `piece-merge-trials.sh` printed nothing for #102 in either run and exited 0 (cause not diagnosed), so those two were measured by hand |
| `fork-word-scan-output` | Any fork-internal code in the added lines or messages? | new tip: only `BL-27` (upstream's); control on the old head: hits `BL-27` twice and the stale BL-118 header |

Unit suite on the tip, run in the same tree: `python3 tools/test_methodology_trim.py` reads 251 tests, OK, 2 skipped.

## Not done

* **The force-push.** `origin` has `65990cda`; the new branch is a different history, so the push is `--force-with-lease=feat/trim-session-notes-ledger-issue93:65990cda` (undo: `git push --force-with-lease=...:63f8cf28 origin 65990cda:refs/heads/feat/trim-session-notes-ledger-issue93`). His go-ahead, text shown first.
* **The pull request's title and body.** *(Drafted 2026-11-28, local only: see the last section; still unposted.)* Both posted texts describe the withdrawn commit. The title ("SESSION_NOTES.md joins the ledger table; warn of an uncommitted front-matter edit (refs #93)") and `second-pr-body.md` ("The three commits", questions 1 to 3, "Underneath", the closing 1.8.2 to 1.10.0 paragraph, the 227 to 270 test line) need a recomposition for two commits; most of the body is the withdrawn commit's questions, which his answer (a) settled. `gh api -X PATCH`, read back.
* **Linux, Windows**, and a `--run` of the *old* head for a like-for-like gate count (the old head's recorded run is `../gate-output-final-65990cda.txt`).

## The rewritten title and body (S458, 2026-11-28; local only, NOT posted)

`second-pr-rework-title.txt` and `second-pr-rework-body.md` are the text for PR #98 as it now stands (two commits on `main` `d50ce290`, tip `63f8cf28`). The posted text (`../second-pr-title.txt`, `../second-pr-body.md`) is left as it is: it records what GitHub holds until the lease push and the edit are done at his go-ahead. Order when that comes: the lease push first, read back; then `gh api -X PATCH repos/KJ5HST/methodology/pulls/98` with the title and body, read back byte for byte (the body names the new commit hashes, so it cannot go first).

It is a recomposition, not an edit: the withdrawn commit's content (the table entry, its three questions, 'Underneath', the 54-proof row, the `nprcgenekeepr` adopter paragraph) is gone, and every figure it keeps was re-measured on the tip today. `draft-figures-output.txt` holds them, one section each:

| Figure in the body | Was (old head `65990cda`) | Now (tip `63f8cf28`) |
|---|---|---|
| Suite | 227 to 270 | 227 to 232 to 251 (2 skipped), re-run today |
| Follow-up mutants | 4 of 4 killed | 4 of 4 killed (`mutate_f1.py`), re-run today |
| Exit by trimmer version | 1.8.0: 1; 1.8.1, 1.10.0: 3 | 1.8.0: 1; 1.8.1, 1.8.3, **1.9.0**: 3 |
| Adopter sweep | 33 files (three ledgers), 15 reach the check | 24 files (`adopter_guard_two_ledgers.py`; `SESSION_NOTES.md` is not a ledger on this tip), 12 reach the check; 0 of 24 clean fire, 12 of 12 after a first-line edit, 0 live; the other 12 stop at `P1_UNDOCUMENTED` 7, `SRF_RED` 4, `NO_RECORDS` 1 |
| Same exit code as `main`'s trimmer | the 22 CHANGELOG and HANDOFFS files | all 24 (`compare_with_main.py`), and the same finding codes |
| Gates | 12/12 on `1b096f787d67` | 12/12, results `f8ff173e21f4`, manifest `6da008344f60` (the S457 run, carried: not re-run today) |
| 12-mutant round of the new check | 11 killed | 11 killed (the S457 run, carried; M5 is the equivalent mutant) |

Two things the body does NOT say, on purpose, for the maintainer to ask for or not: the merge order with the other open pull requests (#99 conflicts with this tip in 5 regions of `methodology_trim.py`, the same 5 as the old head: `outputs.txt`), and a first-person voice. The body avoids 'I' and 'my': it posts under his account, and 'I measured' would claim measurements he did not make. Reading it caught `fork-word-scan.sh`'s B pattern (first-person tokens), which is why.

Not done: a cold read by a fresh agent (about 130 to 155 thousand subagent tokens and 8 to 10 minutes each in earlier runs); the PR body's wording has had no reader but its author.
