# The maintainer's 2026-12-12 comment on pull request #99: the checks and a proposed reply

Fork only; not distributed. Written for the operator's request "look at the upstream PR that is left and propose a
response". **Nothing was posted, edited, pushed or sent to `KJ5HST/methodology`.** The maintainer merged five of
our six pull requests on 2026-12-12 at 21:56Z and left a comment on every thread; #99 is the one still open.
The checks are scripts, with their saved output, in
[`pr99-maintainer-comment-2026-12-12-evidence/`](pr99-maintainer-comment-2026-12-12-evidence/).

> **STATUS AT S483 (2026-12-13): the reply in section 6 is REWRITTEN and current; it is still NOT posted. Sections 1 to 5
> and 8 are the record of what was reproduced on 2026-12-12, before any fix, and are not updated.** S482 fixed all five
> blockers on fork `main`, each in a commit of its own: (1) `6e1420b9` and `10ec0d73`, **no heredoc inside `$( )` at all**,
> wider than his line: bash 3.2 reads such a body as shell text, and on fork `main` Test 38's passed `bash -n` and was
> mangled at run time (the suite jumped about 2,000 lines and died; `first-run-shell-suite-death.txt`); Test 65 holds the rule,
> and on #99's head (`47637be2`) its scan finds the one site, his line 1669. (2) `45c7825d`: the fix is in `_python`
> (`_inside_fstrings`), not `_segment`: a node inside an f-string is read through its outermost f-string; 3.9 and 3.12
> print byte-identical reports. (3) `8897ba00`: the test accepts `None` or `['SESSION_NOTES.md']`. (4) `67227bd6`, trimmer 1.11.0
> on the fork: **narrower than "compare by file name"**, only the migration's own move is accepted, a same-named shard
> elsewhere is still refused, and `[REVERIFY_SHARD_MOVED]` is in `--reverify`'s output, not in the migration's report.
> (5) `20922e58`: fork `main`'s copy already followed the move (`a0dd2452`); the new test runs its hook after the real
> migration and fails with `upstream/main`'s copy. **#99's branch (`47637be2`) is NOT changed**: the fixes reach it at the
> rebase. Floors: `2103bfc6`. The runs under bash 3.2 and Python 3.9 are in the evidence directory
> (`ratchet-run-under-his-interpreters.txt`). Ledger: `CHANGELOG.md`, the S482 and S483 entries.
>
> **STATUS AT S485 (2026-12-13/14): #99's branch is REBASED AND PUSHED (at the operator's go-ahead, 2026-12-14: the fork's `feat/methodology-directory` went `47637be2` to `a90490cc`, a force push with the lease pinned to the old head; GitHub read back #99 as head `a90490cc`, CLEAN, MERGEABLE, 42 commits, 49 files, +18,909 / -1,108, 1 comment (his), 0 reviews). The reply in section 6 is still NOT posted and the description is NOT refreshed.**
> Branch `feat/methodology-directory` is `a90490cc`: the 33 commits replayed over `upstream/main` `85b8d403` (five stops,
> 11 hunks in four files, each read on both sides: `.quality-gates.json` 4, `bin/tests.sh` 1, `methodology_trim.py` 4,
> `tools/test_methodology_trim.py` 2), then nine commits of ours on top: the five fixes (the shell suite, `check-layout-literals`,
> the deep dashboard case, `--reverify`, `close_out_report.py` 1.2.0 with its tests and one through the real migration), the frozen proof
> template regenerated from `upstream/main`'s own 1.9.0 (the same call reproduces the old 1.8.2 file byte for byte), six floors raised,
> and a 3,600 s budget for the two shell-suite gates. 42 commits, 49 files, +18,909 / -1,108; a merge with `upstream/main` is clean.
> `feat/methodology-directory-before-s485` keeps the old head `47637be2` (before the push, what `origin` and #99 held). **All 18 gates read
> 18/18, 0 unmeasured, under BOTH interpreter sets on `a90490cc`** (`s485-gate-run-older-a90490cc.txt`, `s485-gate-run-standard-a90490cc.txt`).
> **The shell suite takes 664 s under bash 3.2 at a moderate load, past the 600 s default**, so before the budget commit the older set read
> 16/18 with both shell-suite gates unmeasured (`s485-gate-run-older-8750d2bf-16of18-shell-suite-unmeasured.txt`,
> `s485-shell-suite-under-older-interpreters-8750d2bf.txt`): a fact the reply's 15/18 comparison has to state. Numbers that differ
> from section 6: the new shell test is Test 38 on this branch (Test 65 on fork `main`); the branch's trimmer is 1.10.0 and the resolver's
> embedded copies are 12 with `close_out_report.py`; the replay's conflicts are the 11 hunks above, not the net merge's 9.
> Still owed, each his go-ahead (the push is done): the four edits to section 6, the description refresh (it names #96, #98, #102 to #104 as open,
> 33 commits, 12/12 and 18/18 gate counts from the old head, and 11 resolver copies), and the one ledger entry he allowed.

## 1. Answer

**All five blockers in his comment reproduce, and nothing else fails under his interpreters:** every gate command other than the shell suite was run under 3.9 and the failures are points 2 and 3. I ran everything on
macOS's own `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0, on #99's head (`47637be2`). With
only the first fix (his: write the script to a temp file) the whole shell suite reads **299 passed, 3 failed**
in 9 minutes, and the 3 are his points 2 and 3; the unit-test gates run one by one under 3.9 agree (section 3).
His two "smaller, for later" claims reproduce too. The reply is drafted in section 6 (3,264 B) and **not posted**.

| Pull request | State now | What waits |
|---|---|---|
| #99 `methodology/` folder (`47637be2`) | OPEN, CONFLICTING, 1 comment (his) | five blockers and a rebase: this document |
| #96, #98, #102, #103, #104 | MERGED 2026-12-12 21:56:45Z, each with a comment | follow-ups only (section 5) |

His four answers on #99 settle the description's decisions: the single directory is wanted; all the dashboard
changes (a) to (e) stay, and so do the optional commits; one ledger entry for the whole pull request is fine;
and the order is settled by #98 having merged, so it is a rebase on `main`.

## 2. His five blockers, one by one

| # | He wrote | Verdict | What I measured | The change, and was it tried |
|---|---|---|---|---|
| 1 | `bin/tests.sh:1669`: a heredoc in `$(…)` whose body holds `\'` does not parse under bash 3.2 | **true** | `bash -n` exits 0 at `d50ce290` and at `main` `85b8d403`, **2** at #99's head (reported at line 1856, where the parser gives up; the heredoc starts at 1669); **fork `main` fails too** (line 4925) | his remedy (the script to a temp file first): the copy parses, exit 0. Tried on a copy only |
| 2 | `check-layout-literals` `_segment` cuts at ast column offsets, wrong in f-strings on 3.9; crashes at `context_budget.py:823` | **true**, one difference | 3.9: `error: starter-kit/context_budget.py: cannot be scanned: 'utf-8' codec can't decode byte 0x89`, **exit 2** (an error line, not a traceback, in this build); 3.12 exits 0. Line 823 is `f"≈{r['tokens']:,} tok"`: `≈` is E2 89 88, and the cut lands on `89` | not tried. The fix is in `_segment` (for a constant inside an f-string, cut by the f-string's own node) or a stated minimum; **recommended: fix it**, because 3.9.6 is what macOS ships and the tools he ships already run on it. The same cause fails 2 tests in `tools/test_layout_resolver.py` and 1 in `tools/test_sync_layouts.py` |
| 3 | the "pathologically deep" dashboard test fails on 3.9, which parses the 100,000 nested `not`s | **true** | on 3.9 `_parse_trim_ledgers` returns `['SESSION_NOTES.md']` where the test asserts `None`; 3.12 passes. **Function and test both first appear in #99's `fbcef390`**; neither is on `main` | not tried. On 3.9 the reading is correct, so the test, not the function, is wrong to demand an abstention: accept `None` or `['SESSION_NOTES.md']` |
| 4 | `--reverify` exits 3 `REVERIFY_SHARD_MISMATCH` on every shard `migrate-layout` moves, with both trimmers | **true, narrower** | on #99's own test project: the shard written by the current trimmer (1.9.0) reads **exit 0 before** the move and **exit 3 after**, with the project's trimmer and with the `starter-kit` copy. The two shards in the fixture written by older trimmers read exit 3 (`REVERIFY_NOT_LIFTABLE`) **before and after**, so the move changes only current-format shards. Cause: `reverify` compares the shard path inside the frozen proof (`docs/archive/…`) with the shard's path now (`methodology/archive/…`) at `starter-kit/methodology_trim.py:2150` | **tried**: comparing by file name makes the moved shard read **exit 0**, the same L1, L2/front-matter and L3 verdict. One line. `migrate-layout` has no mention of `--reverify` and no test for it |
| 5 | `close_out_report.py` (#96) names `HANDOFFS.md` by root path at three sites, so `layout-literals` goes red, and its hook goes silent after a move | **true; and a different shape** | #99's head **does not contain the file** (the branch was cut at `d50ce290`, before #96 merged); `main` has it, with the three sites at lines 108, 217 and 264. The hook: `decide()` opens `os.path.join(top, "HANDOFFS.md")` at line 217 unguarded, and `main()` catches `Exception` and returns 0 with no output: silent, as he says | not tried. New work on this branch, but a port: fork `main`'s copy (1.2.x, `a0dd2452`) already finds its ledger through the layout block the other tools carry, and the port needs a test that runs the hook in both layouts |

Not checked here, and said so in the draft only where it matters: his count of "15/18" gates (section 3 gives the per-command results instead),
and his sentence that `tools/fixtures/trim-verify-template-1.8.2.sh` "needs regenerating from the current template"
(the file exists only on #99; regenerating it is part of the rebase).

**His "smaller, for later" items.** (a) *The 90% rename floor.* `bin/migrate-layout` rolls the apply back when a move
scores under 90 (`:1278`), and it computes the score only inside the apply (`renames_in_index`, `:1273`), so the dry
run cannot warn. `git log --follow` does cross lower scores: a move that edits 8 of 60 lines is `R085` and the log
reaches the history (`checks-output.txt`). The 90 came from our plan, not from where `--follow` fails; git's own
default for `--follow` is 50. (b) *Front-matter links.* The test project's `CHANGELOG.md` header links
`docs/methodology/HOW_TO_USE.md`, a file the migration moves: 1 such link before, 1 after, and the dry run's only
word about it is the single line "ledger: 34 mention(s) in 3 file(s)" (`repro_links.py`). A header is not an entry, so
rewriting it would not break the never-edit rule; today it is neither rewritten nor listed.

## 3. The whole suite and the gates, under his interpreters

`bin/tests.sh` with the first fix applied (a copy; nothing in a repository was edited), `PATH=/usr/bin:/bin:…`, so
`bash` is 3.2.57, `python3` is 3.9.6 and `git` is Apple's 2.54.0: `== Summary: 299 passed, 3 failed, 0 skipped ==`, exit 1,
23:54:20Z to 00:02:43Z. The three FAIL lines are the dashboard unit tests (his point 3), the layout-resolver unit
tests and the sync-layer unit tests (both his point 2: the scanner refuses `context_budget.py`). The other
gate commands, one at a time, each under a hard limit:

| Gate command (3.9.6) | Exit | Result |
|---|---|---|
| `tools/test_methodology_dashboard.py` | 1 | 397 tests, 1 failure: the deep case |
| `tools/test_context_budget.py` | 0 | 163, OK (2 skipped) |
| `tools/test_methodology_trim.py` | 0 | 265, OK (2 skipped) |
| `tools/test_quality_ratchet.py` | 0 | 120, OK |
| `tools/test_layout_resolver.py` | 1 | 76 tests, 2 failures: both the scanner on `context_budget.py` |
| `tools/test_checker_layouts.py` | 0 | 11, OK |
| `tools/test_sync_layouts.py` | 1 | 82 tests, 1 failure: `test_the_scanner_reads_no_site_in_this_repository` (exit 2) |
| `tools/test_migrate_layout.py` | 0 | 280 tests, OK, 542 s: the migration suite holds on 3.9 |
| `bin/check-layout-literals` | 2 | `starter-kit/context_budget.py` cannot be scanned (point 2) |
| `bin/check-links`, `bin/check-learnings`, `bin/check-handoff --all --allow-pending`, `bin/check-ledger --all`, `.githooks/pre-commit --selftest`, `.githooks/commit-msg --selftest` | 0 | all OK |

So under his interpreters the gate commands that read red at this head are `dashboard-unit-tests`, `layout-unit-tests`,
`sync-layout-unit-tests` and `layout-literals`, plus the shell suite's two gates, which do not run because the file does not parse.
Every one traces to points 1, 2 and 3 (point 2 alone is behind three of them); I did not run `quality_ratchet.py --run` itself, so the ratchet's own
count, his "15/18", is not reproduced here. Points 4 and 5 are in no gate today, which is itself a finding: a gate that runs
`--reverify` on a migrated shard and one that runs the hook in both layouts would have caught them.

## 4. The rebase, measured

A trial merge of #99's head into `main` `85b8d403` (`git merge-tree`, nothing written): **4 files, 9 conflict hunks**:
`.quality-gates.json` 4, `starter-kit/methodology_trim.py` 3, `bin/tests.sh` 1, `tools/test_methodology_trim.py` 1.
(A per-commit measure is meaningless here: each commit alone is merged against a base that
lacks its predecessors, and 28 of 33 "conflict" for that reason; the first draft of this section used it and is
dropped.) Beyond the conflicts:

- **The trimmer's number.** Both are 1.9.0. If the #97 fix goes first as 1.9.1 (his request, below), this branch's
  trimmer takes 1.10.0. The fixture `tools/fixtures/trim-verify-template-1.8.2.sh` is regenerated from `main`'s template.
- **The gate list.** `main` has 12 gates: the base's, minus `commit-msg-selftest` (removed with #101) and plus
  `close-out-report-unit-tests` (#96). #99 adds six (`layout-unit-tests`, `checker-layout-unit-tests`,
  `sync-layout-unit-tests`, `migrate-layout-unit-tests`, `migrate-layout-unit-tests-failed`, `layout-literals`), so 18
  after the rebase, none of them a loosening. `.githooks/commit-msg` is on #99's head (1) and not on `main` (0): the rebase keeps it gone.
- **Point 5 is new code**, and it adds a gate or a test count; the floors rise with it.
- **The description goes stale at the rebase:** it names #96, #98, #102, #103 and #104 as open, the head and base shas,
  the evidence table (`d50ce29`, 261 passed, 12/12), and four decisions he has answered. It is refreshed after the rebase.
- **Fork `main` carries at least the first defect** (`bash -n` fails on it), so the fixes land on fork `main` first and are
  ported to the branch, which is how the branch was built (27 of its 33 commits are cherry-picks).

## 5. What the other eight comments ask of us

Read in full and shown to the operator; none answered. **Not in `BACKLOG.md`:** it has 119 B of room and a row is about 260 B.

| Thread | He wrote | It asks |
|---|---|---|
| #97 (issue, open) | "Your fork already fixes this (9c335f03, trimmer 1.9.1)"; a shallow clone exits 3 and the walk sets `log.follow=false`; "send 9c335f03 as a pull request on main, numbered after 1.9.0" | **a pull request, which needs the operator's go-ahead.** It is a port, not a cherry-pick: on `main` `85b8d403` it conflicts in 3 files (the trimmer, its tests, the fixture), because it sits on the fork's layout trimmer |
| #96 (merged `7d132ee`) | five follow-ups "worth a small PR": the stamp counts commits ahead of upstream, so a push after the report asks again; R4 accepts a score anywhere in the text; the predecessor label comes from file position; `--check` on a missing file prints a traceback; two comments still call the tool distributed | optional small PR. He also removed #101's hook so that `SAFEGUARDS.md` stays under its ceiling with our bullet in |
| #98 (merged `dfa93e5`) | an older finding: following `LEDGER_MONTH_BOUNDARY`'s advice inside the trim commit turns the proof red (`L2 FRONT MATTER lost`); in a commit of its own it gives 0 | a finding to reproduce; no ask |
| #102 (merged `0bdbc30`) | "could not read origin" quotes git's last stderr line, which on an ssh auth failure reads "(and the repository exists.)"; `check_remote` assumes a synced file sits one directory below the checkout root | two small fixes |
| #103 (merged `6c19121`, fixes #95) | he fixed three things in the branch's ledger entries in the merge; counting bytes moves one adopter's notes rows from ok to over, so the next release needs a note and a `VERSION` bump; the placeholder remedy text should name the 800 B floor | two follow-ups |
| #104 (merged `7edc6dd`) | answered our question: the 3A evaluation goes with its section at the next 3D, and `predecessor_score` is the durable copy | none |
| #100 (open) | in: F1, F4's step 3D, F5's sentence, F6's trimmer part, SP1. Open: F2, F3, F5's hook recipe, F6's `bin/sync` and `bin/status` warnings "(after #99)", SP2, SP3 | the list to work from |
| #101 (closed) | `.githooks/commit-msg`, the Disclosure Hook section of `starter-kit/SAFEGUARDS.md` and the `commit-msg-selftest` gate are removed (`6601f83`); "whether commits disclose agent involvement is now each project's own policy" | **a fork decision:** when `main` is merged into fork `main`, the hook, the section and the gate go too, and removing a gate is a loosening that needs plan-mode approval here |

Also on `main`: `85b8d403` raises three floors to the merged tree's counts (264, 190, 280). Fork `main` has to merge
`upstream/main` (23 commits ahead of it, all of them the maintainer's or ours merged upstream) before any of this is ported; that merge is its own session.

## 6. The proposed reply (NOT posted)

Meant as one comment on #99. The text between the markers is exactly what would be posted. **Rewritten at S483 from the
status block above, as a whole: it replaces the first draft (3,264 B), which promised the five fixes.** Checked at S483:
4,247 B; the scan for session numbers, backlog codes, plan and learning words and the fork's own vocabulary finds nothing; the six
linked commits are on `origin/main` and resolve on GitHub under both `rmsharp/methodology` and the `KJ5HST/methodology` URL;
`47637be` is #99's head, `85b8d40` is `upstream/main`, `9c335f03` is the one he named in #97. Re-measured for this text: Test 65's scan on
`47637be2:bin/tests.sh` reads one site, line 1669 (fork `main`: none), and `bash -n` under 3.2.57 exits 2 at its line 1856;
`bin/check-layout-literals` prints byte-identical reports under 3.9.6 and 3.12.15 (0 sites, 161 acknowledged); the trial merge reads
4 files and 9 hunks (4, 1, 3 and 1); the saved hook output shows `upstream/main`'s copy silent after the move
(`hook-after-migrate-output.txt`). **Not read by anyone but the author** (no cold-reader review was run). It states two intentions that
are outward actions, each of which still needs the operator's go-ahead when it happens: the rebase push, and sending `9c335f03` as
its own pull request on #97.

<!-- REPLY START -->
@KJ5HST: thank you for the four answers and for the list. I reproduced all five points on this branch's head (`47637be`) with `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0, and fixed each one, in a commit of its own, on my fork's `main`. **This branch is not changed yet:** the fixes reach it in the rebase onto `main` (`85b8d40`), which I will do next. The commits are linked so you can read them first.

1. **`bin/tests.sh`** ([`6e1420b`](https://github.com/rmsharp/methodology/commit/6e1420b9), [`10ec0d7`](https://github.com/rmsharp/methodology/commit/10ec0d73)). A temp file works, as you say. The trouble is wider than `\'`: bash 3.2 reads a heredoc body inside `$(…)` as shell text, and an odd number of backticks in double quotes can mangle it with exit 0 and a clean `bash -n` (one of my tests did; the run skipped about 2,000 lines and died). A new test refuses every heredoc opened inside `$(…)`. On this branch's head it finds exactly one, your line 1669.
2. **`bin/check-layout-literals`** ([`45c7825`](https://github.com/rmsharp/methodology/commit/45c7825d)). Before 3.12 the ast gives an f-string's literal parts the whole f-string's span, so on 3.9 the cut at `starter-kit/context_budget.py:823` landed inside the `≈`. `_segment` is unchanged: a node inside an f-string is now read through its outermost f-string, whose span is right on every version. The report on this repository is byte-identical on 3.9.6 and 3.12.15, and a new test compares an older interpreter's report with the running one's. The two failures in `tools/test_layout_resolver.py` and the one in `tools/test_sync_layouts.py` had this cause and are gone.
3. **The deep dashboard test** ([`8897ba0`](https://github.com/rmsharp/methodology/commit/8897ba00)). On 3.9 the nested `not`s parse, and the reading, `['SESSION_NOTES.md']`, is right. The test accepts that or `None`, and still refuses an exception or any other answer.
4. **`--reverify`** ([`67227bd`](https://github.com/rmsharp/methodology/commit/67227bd6)). I took your "same file name", narrowed to the one move the migration makes (the legacy archive directory to `methodology/archive/`, same name). That shard reads as the same one and `--reverify` says `[REVERIFY_SHARD_MOVED]`; a same-named shard anywhere else is still refused. A test runs the real `bin/migrate-layout --apply` and then `--reverify`, and the moved shard reads as it did before the move. The note is in `--reverify`'s output, not in the migration's report.
5. **`close_out_report.py`** ([`20922e5`](https://github.com/rmsharp/methodology/commit/20922e58)). This branch has no copy (it was cut before #96 merged). My fork's copy finds its ledger through the layout block the other tools carry. A new test runs its `--hook` in a project migrated by the real `--apply` and expects it to block an unreported close-out and name `methodology/HANDOFFS.md`. With `main`'s copy it fails: the hook is silent after the move, as you say. The port to `main`'s copy comes with the rebase.

On my fork's `main`, `bin/tests.sh` ends `0 failed` under `/bin/bash` 3.2.57, Python 3.9.6 and Apple git 2.54.0, as does every gate the fork declares, and the same holds under bash 5.2 and Python 3.12. I have not run your 18 gates on a merge of this branch into `main`; I will run them on the rebased head, under the same interpreters, and report here against your 15/18.

For the rebase: a trial merge of this head into `main` still conflicts in four files and nine hunks (`.quality-gates.json` 4, `starter-kit/methodology_trim.py` 3, `bin/tests.sh` 1, `tools/test_methodology_trim.py` 1). I will regenerate `tools/fixtures/trim-verify-template-1.8.2.sh` from `main`'s template and number the trimmer after 1.9.0. For #97 I plan to send `9c335f03` as its own pull request, numbered 1.9.1, ahead of this branch, so that this branch's trimmer takes the number after it.

Your two smaller points reproduce. `git log --follow` crosses an R085 rename, and the 90% check runs only in `--apply`, so the dry run cannot warn. The ledger header's link to `docs/methodology/HOW_TO_USE.md` stays at the old path, inside the dry run's single "ledger: 34 mention(s)" line. I will take both after the rebase, and refresh this description then.
<!-- REPLY END -->

## 7. Decisions for the operator, and what comes next

1. **DECIDED 2026-12-13 by the operator: hold the reply until the rebase push, and post it once, with that push.** ('hold it until
   the rebase push', his words, after S483's close-out.) He chose (b) over posting now: one notification that carries a branch the
   maintainer can review, rather than an early read of commits he cannot yet merge. **The hold ends at the rebase push**, and
   ending it is an action of its own: at that push the text is converted with four edits (the first paragraph's "not changed yet"
   and "next", the "For the rebase" paragraph, the 18-gate run in place of "I will run them", and the smaller points' "after the
   rebase"), re-checked against the head then, shown to the operator in full, and posted only at his go-ahead. Nothing else waits
   on it, and nothing is posted before that push.
2. **The 90% floor** (his smaller point (a)). Recommended: the dry run computes each move's score and says which would roll back,
   and the floor drops to git's own 50 for `--follow`; the alternative keeps 90 and only warns. The reply does not commit to either.
3. **What the next session is.** The five blockers are done (S482) and the reply is rewritten (S483). Recommended, in order:
   (B) merge `upstream/main` into fork `main` (23 commits ahead; #101's removal of `.githooks/commit-msg`, its SAFEGUARDS section
   and the `commit-msg-selftest` gate is a loosening that needs plan-mode approval; list the conflicts with
   `git merge-tree --write-tree --name-only HEAD upstream/main`, do not predict them), then rebase #99 and port fixes 1 to 5 and Test 65;
   (C) port `9c335f03` as the #97 pull request, which settles the trimmer's number; BL-117 Phase 1 stays queued (its new test takes Test 66).
4. **A backlog row** for B and C: `BACKLOG.md` has no room (119 B of 54,000 B). Recommended: one row of about 260 B after compacting
   BL-136's, which is fixed and waits only on an upstream decision.

## 8. Limits

Only #99's head and `main` as of 2026-12-12 23:51Z were read. The interpreters were this Mac's (Apple M2 Max; macOS bash 3.2.57,
Python 3.9.6, Apple git 2.54.0); the reproductions are of his claims, not of his machine. Only the first fix and the one comparison in
section 2 point 4 were tried; no fix was built, and the suite run is of a copy with one block changed. The follow-ups on the merged pull
requests are his words, not re-measured. Windows, a second machine and `bin/sync --source github` were not run.
