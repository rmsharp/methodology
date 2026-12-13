# The maintainer's 2026-12-12 comment on pull request #99: the checks and a proposed reply

Fork only; not distributed. Written for the operator's request "look at the upstream PR that is left and propose a
response". **Nothing was posted, edited, pushed or sent to `KJ5HST/methodology`.** The maintainer merged five of
our six pull requests on 2026-12-12 at 21:56Z and left a comment on every thread; #99 is the one still open.
The checks are scripts, with their saved output, in
[`pr99-maintainer-comment-2026-12-12-evidence/`](pr99-maintainer-comment-2026-12-12-evidence/).

> **STATUS AFTER S482 (2026-12-12): all five are fixed or held on fork `main`; #99's branch is NOT changed; the reply
> in section 6 is still NOT posted and is now partly out of date.** (1) `6e1420b9` and `10ec0d73`: **no heredoc inside
> `$( )` at all**, not only the one at his line: bash 3.2 reads such a body as shell text, and on fork `main` Test 38's
> passed `bash -n` and mangled at run time (the suite jumped about 2,000 lines and died; `first-run-shell-suite-death.txt`);
> Test 65 holds the rule. #99's own `bin/tests.sh` has only the one, at his line 1669 (Test 65's scan, run on
> `47637be2`); Test 65 goes to the branch with the rebase. (2) `45c7825d`: the fix is in `_python`, not `_segment`: a node inside an f-string is read through
> its outermost f-string, and 3.9 and 3.12 print byte-identical `--all` reports. (3) `8897ba00`: the test accepts `None`
> or `['SESSION_NOTES.md']`. (4) `67227bd6`, trimmer **1.11.0**: **narrower than "compare by file name"**: only the
> migration's move (legacy archive directory to `methodology/archive/`, same name) is accepted, the note
> `[REVERIFY_SHARD_MOVED]` is in `--reverify`'s output, **not in the migration's report**, and a same-named shard
> elsewhere is still refused. (5) `20922e58`: fork `main`'s copy already followed the move (`a0dd2452`); a new test
> runs the hook after the real migration and fails with `main`'s copy. So before posting, the reply's points 2, 4 and
> 5 and its trimmer numbering ("This branch's trimmer then takes 1.10.0") need rewording: the fixes exist, on the
> fork, and reach the branch at the rebase. The runs under bash 3.2 and Python 3.9 are in the evidence directory
> (`ratchet-run-under-his-interpreters.txt`). Ledger: `CHANGELOG.md`, the S482 entries.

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

Meant as one comment on #99. The text between the markers is exactly what would be posted. Checked: 3,264 B; no
session number, backlog code or plan name; every `#N` and sha is one he can resolve (`47637be` and `fbcef39` are on the branch,
`85b8d40` is `main`, `9c335f03` is the one he named); the claims are sections 2 to 4 above. The scan for the
fork's own words found only the file name `SESSION_NOTES.md`.

<!-- REPLY START -->
@KJ5HST: thank you for the four answers and for the list. I reproduced all five blockers on this branch's head (`47637be`) with `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0, and I will fix them on this branch. What I found:

1. **`bin/tests.sh`.** Bash 3.2 reports the error at line 1856; the cause is the heredoc inside `$(…)` at line 1669. `main`'s copy parses. Writing the script to a temp file first, as you suggest, is enough for the file to parse. With only that change the suite reads 299 passed, 3 failed under 3.2 and 3.9, and the three are your points 2 and 3.
2. **`bin/check-layout-literals`.** On 3.9 the `≈` in the f-string at `starter-kit/context_budget.py:823` is cut mid-character, so the scanner refuses that file and exits 2 (an error message here, not a traceback). I will make `_segment` right on 3.9 instead of stating a minimum, since 3.9.6 is what macOS ships. The same cause fails two tests in `tools/test_layout_resolver.py` and one in `tools/test_sync_layouts.py`.
3. **"Pathologically deep".** On 3.9 the parser accepts the 100,000 nested `not`s, and `_parse_trim_ledgers` reads `['SESSION_NOTES.md']`, which is the right reading. The function and the test both arrived with this branch (`fbcef39`). I will make the test accept either that reading or an abstention, so that it no longer depends on the parser.
4. **`--reverify`.** On a project built by this branch's tests, a shard the current trimmer wrote reads exit 0 before `bin/migrate-layout` and exit 3 (`REVERIFY_SHARD_MISMATCH`) after, with the project's trimmer and with the `starter-kit` copy. Shards from older trimmers read exit 3 (`REVERIFY_NOT_LIFTABLE`) both before and after. Comparing the shard by file name is enough: with that one comparison changed, the moved shard reads exit 0 with the same L1, L2 and L3. I will make that change, add a test that migrates and then re-verifies, and say so in the migration's report.
5. **`close_out_report.py`.** This branch has no copy of it (it was cut before #96 merged), so the layout work is still to do. `main` names `HANDOFFS.md` at lines 108, 217 and 264, and in `--hook` mode line 217 opens the ledger unguarded, so after a move the error is swallowed and the hook is silent, as you say. I will give it the same layout block as the other tools and test it in both layouts.

A trial merge of this head into `main` (`85b8d40`) conflicts in four files and nine hunks: `.quality-gates.json` 4, `starter-kit/methodology_trim.py` 3, `bin/tests.sh` 1 and `tools/test_methodology_trim.py` 1. In the rebase I will regenerate `tools/fixtures/trim-verify-template-1.8.2.sh` and number the trimmer after 1.9.0. For #97, I will send `9c335f03` as its own pull request, numbered 1.9.1, first: it is built on my fork's layout trimmer and conflicts with your 1.9.0 in three files, so it needs a port. This branch's trimmer then takes 1.10.0.

Your two smaller points reproduce. `git log --follow` crosses an R085 rename, and the 90% check runs only in `--apply`, so the dry run cannot warn. The ledger header's link to `docs/methodology/HOW_TO_USE.md` stays at the old path, inside the dry run's single "ledger: 34 mention(s)" line. I will take both after the five, and refresh this description after the rebase.
<!-- REPLY END -->

## 7. Decisions for the operator, and what comes next

1. **Post the reply?** It is an outward action. Recommended: yes, as it stands or edited by you. He answered all four of the description's questions and
   asked for a rebase, so until we reply #99 waits on us, and every claim in the draft is measured above.
2. **The 90% floor** (his smaller point (a)). Recommended: the dry run computes each move's score and says which would roll back,
   and the floor drops to git's own 50 for `--follow`; the alternative keeps 90 and only warns. The reply does not commit to either.
3. **What the next session is.** Recommended, in order: (A) fix the five blockers on fork `main` (red first for 4 and 5, then a run of the suite
   and the gates under 3.2 and 3.9, as in section 3), because everything else on #99 waits on them; (B) port `9c335f03` as the pull request
   he asked for on #97: it is small, independent of A, and it settles the trimmer's number before the rebase needs it; (C) merge `upstream/main`
   into fork `main` and rebase the branch, then refresh the description. BL-117 Phase 1, his choice of last session, stays queued.
4. **A backlog row** for A, B and C: `BACKLOG.md` has no room (119 B of 54,000 B). Recommended: one row of about 260 B after compacting
   BL-136's, which is fixed and waits only on an upstream decision.

## 8. Limits

Only #99's head and `main` as of 2026-12-12 23:51Z were read. The interpreters were this Mac's (Apple M2 Max; macOS bash 3.2.57,
Python 3.9.6, Apple git 2.54.0); the reproductions are of his claims, not of his machine. Only the first fix and the one comparison in
section 2 point 4 were tried; no fix was built, and the suite run is of a copy with one block changed. The follow-ups on the merged pull
requests are his words, not re-measured. Windows, a second machine and `bin/sync --source github` were not run.
