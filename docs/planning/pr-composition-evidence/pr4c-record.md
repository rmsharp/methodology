# PR4c: the refreshed #99 description, draft 13 (2026-12-14): the record

Fork only; not distributed. **Nothing was posted, edited or sent to `KJ5HST/methodology`.** The text is
[`pr4c-draft13.md`](pr4c-draft13.md); the description live on #99 before it is [`pr4c-draft12-live-before.md`](pr4c-draft12-live-before.md)
(22,001 B). Draft 13 is 27,687 B: the live text with 33 exact-once edits, built by [`pr4c-draft13-build.py`](pr4c-draft13-build.py) from
[`pr4c-numbers.json`](pr4c-numbers.json); the builder refuses unless every old text occurs once and no placeholder is left.

## What was re-run at the new head (`a90490cc`, upstream `85b8d403`)

| Script | Output | Result |
|---|---|---|
| `pr4b-claims.sh` (clean `--no-local` clones, serial, 38 min) | `pr4c-claims-output.txt` | 49 files +18,909 / -1,108, 42 commits; suite 264 / 0 at upstream, 309 / 0 / 0 at the head; ratchet 12/12 and 18/18 (results `621c0c67e9d3`, manifest `2699b43f0370`, equal to the S485 runs); links 81 in each layout (upstream's tip 117); scanner 0 sites, 139 acknowledged; layout suite 80 OK, 12 copies equal; 42 commits, 0 refusals, 2 warnings, six thresholds raised, 12 to 18 gates. Its section 8 (#98, #96) no longer applies: both merged |
| `pr4b-facts.sh` | `pr4c-facts-output.txt` | the per-commit table (the new hashes); earlier work 6,883 of 18,909 = 36.4%; trimmer history 22 commits, 1.5.0 to 1.9.0, none without `TRIM_VERSION`; two dashboard tests absent; 27 of 42 commits end with a cherry-pick line; lines naming `docs/methodology/` 38 to 10 |
| `pr4-distribution.py` | `pr4c-distribution-output.txt` | 19 files +2,564 / -528 reach a project, 3 seed sources, 27 files +16,338 (86.4%) stay |
| `pr4-fixture.sh`, `pr4-moved.sh` | `pr4c-fixture-output.txt`, `pr4c-moved-output.txt` | unchanged: 30 paths both, 22 of 22 differing files are changed files; upstream writes 0 and this branch 19, 0 seeds changed; on a moved project upstream's sync writes 30 outside `methodology/`, this branch's 0 |
| `pr4-cost.sh` | `pr4c-cost-output.txt` | +244 B (+0.35%) on the two read-whole files, about 87 tokens; dashboard on a 549-commit project 0.80 to 0.82 s against upstream's 1.08 to 1.11 s |
| `pr3b-adopters.py` (`--no-local` clones of the 12 projects' committed heads; 335 s) | `pr4c-adopters-output.md` | **the one figure that moved**: the head's `bin/sync` refuses **79 files in 11 projects** (78 fork versions, 1 project edit), where the old text said 52 in 10; after one `--force` a plain run writes 0 at all 12 and changes 0 seeds; upstream's tool on the 7 moved projects still writes 23 framework files outside `methodology/` at each and 41 seeds at the root across six, and two projects' own hooks still refuse the commit |

Also re-derived without a script of their own: 117 to 81 relative links in the distributed documents (the 36); runner and `SAFEGUARDS.md` bytes; the six raised thresholds; `bin/migrate-layout` still 1,457 lines, its suite now 282 tests; the head's `.quality-gates.json` first commit reads 264 to 271 (the old text said 261). The two figures in the old text that this run could not settle and that stay as written because their inputs are unchanged: the dashboard's 17 conflict regions per copy (upstream has not touched the dashboard since the old base) and the migration suite's "about 6 minutes" (not timed alone at this head; 542 s under macOS's Python 3.9.6 at the old head).

## Not done, and why

- **No cold-reader review of draft 13** (draft 12 had one). It is read by its author only.
- **The Known gaps were carried over unchecked at first and were re-run afterwards** (the operator asked why they were not corrected): see "The six Known gaps, re-run" below. Eighteen of draft 13's 37 paragraphs are word for word draft 12's; apart from the Known gaps they are headings, the two fixture commands and their results (re-run: [`pr4c-fixture-output.txt`](pr4c-fixture-output.txt), [`pr4c-moved-output.txt`](pr4c-moved-output.txt)), the opening definition (18 at the root and 12 under `docs/methodology/`: checked against upstream's manifest, 30 entries) and one sentence on how often the suite was run.
- **`pr4-first-commit.sh`, `pr4-supersede.sh`, `pr4-oracle.sh` were not re-run**: the sentence the first one supported (the first commit stands alone on `main`) is removed, because the single directory is wanted.
- **The saved output is not on GitHub.** The description's link is the fork's evidence directory on `main`, which holds the scripts but not these outputs until fork `main` is pushed (18 of its commits name a `#N`: a separate go-ahead). The draft says so: "the output saved there is from the previous head".
- **A defect found in passing, not in the draft:** `tools/test_layout_resolver.py:429` has `RX = r"CHANGELOG\.md"` inside a non-raw triple-quoted fixture, so Python 3.12 prints a `SyntaxWarning: invalid escape sequence '\.'` on every run of the layout suite (it passes). Fixing it is a new commit on the branch and a push: the operator's call.
- **The description grows 26%** (22,001 B to 27,687 B): 3.7 KB of it is the new section "What changed since your review" and the answered decisions are kept as costs, not questions.

## The six Known gaps, re-run

[`pr4c-gaps.sh`](pr4c-gaps.sh) builds a scratch project for each gap with the head's tools (and upstream's `main` for the hook) and runs the claim; the output is
[`pr4c-gaps-output.txt`](pr4c-gaps-output.txt). All six still hold; three were worded wrongly or too narrowly in draft 12 and draft 13's first text.

| Gap | Result at `a90490cc` | Change to the text |
|---|---|---|
| Sync refuses an edited file | Refuses by name, prints a `diff` command, names no nearest version and no line count; `--force` drops the edit; upstream's does the same | none |
| Tier 1 writes a second dashboard history | The root history stays at 1 line, `methodology/dashboard_history.jsonl` appears with 1 line | none |
| Older-format ledger | **The entry goes above the first dated entry, not at the end.** The same 4 `check-ledger` findings before and after (lines shifted by the move). The claim of "at the end, out of order" came from the first rehearsal of the tool and was not true of this head (`insert_entry`, `bin/migrate-layout`, unchanged between the old and the new head) | corrected |
| "Will refuse the migration commit" warning | Shown for the budget hook and for upstream's `.githooks/pre-commit`; the migration was applied with both armed | widened from the budget hook to both; the line the warning counts in the second hook is not named by the report and was not traced |
| A hook that follows the ledger | Upstream's `.githooks/pre-commit` refused a no-ledger commit before the move and passed it after; this branch's hook refused it after (failure mode 27). The SAFEGUARDS wording is gone from the text: the hook that fails open is the one on `main` | corrected |
| A project's own files that name a moved file | Two scripts and a prose note listed (`scripts:` 2, `other:` 1); the note is read by nothing | wording says what the list holds, by kind |

The first attempt at this test used a ledger too small to move (1,305 B: the migration rolled back, "would fall below 90% similarity") and so read as "the migration failed"; it is the 90% floor in the description's open list, not a gap-4 or gap-5 result.

## Other carried-over figures, checked after the gaps

The gaps were not the only unchanged-looking text. A list of every sentence of draft 13 that is new or changed and carries a figure (108) was traced to a source. Found wrong and corrected:

| In the draft | Found | Source |
|---|---|---|
| "ledger: 34 mention(s) in 3 file(s)" (the dry run's one line about ledger links) | **35** on this head: new text copied from the held reply, measured on the old head's test project | [`pr4c-repro-links-output.txt`](pr4c-repro-links-output.txt) |
| the migration suite "takes about 6 minutes" | **472 s** on bash 5.2.37 / Python 3.12.15 and **633 s** on bash 3.2.57 / Python 3.9.6 (282 tests, run alone); the saved older figure was 541 s for 280 tests | [`pr4c-migrate-suite-times.txt`](pr4c-migrate-suite-times.txt) |
| "the cut at `context_budget.py:823`" | the `≈` f-string is at line **994** on this head; 823 was the old head's line | `sed -n 823p` at `47637be2`, `grep` at `a90490cc` |
| "about 90 tokens" for the +244 B | **87** (244 / 2.81; the cost run said 87) | [`pr4c-cost-output.txt`](pr4c-cost-output.txt) |

Checked and left as written: "17 places in each of its two copies" ([`pr4c-mergefile-output.txt`](pr4c-mergefile-output.txt), same inputs, 34 in the two dashboard copies); 18 at the root and 12 under `docs/methodology/`, of them 11 tracked and 7 seeds (upstream's `DISTRIBUTION`, 30 rows); "264 to 271" and "229 to 354" (the diff of `518ac08`); the trimmer's 320 and the 282 migration tests (the gate run of `a90490cc`); 81 links across 23 files; the dashboard 2.11.3 to 2.21.0 (the earlier work; the head's is 2.22.0); the R085 point (`bin/migrate-layout` is byte-identical between the old and the new head).

**For the held reply** (not drafted this turn): it carries two of these specifics (`context_budget.py:823` and "34 mention(s)"); fix them when it is drafted.

## Draft 14: every observation says what it means for a user

The operator read draft 13 and said its descriptions (the 3600 s paragraph was the example) state observations without saying why they matter or how they affect use, performance and understanding of the framework. [`pr4c-draft14.md`](pr4c-draft14.md) (40,859 B; draft 13 is 27,687 B) is draft 13 recomposed, built by [`pr4c-draft14-build.py`](pr4c-draft14-build.py) from `pr4c-draft13.md` with 58 edits, each replacing a whole line (or one exact-once phrase of a line) keyed by its opening words; the builder refuses on a miss. The rule applied to every paragraph, bullet and table row: after reading it, the maintainer can say (a) what a person using the framework would see, (b) what goes wrong or is gained, (c) what the pull request does about it.

**Checked as it was written.** Hashes: 27 resolve (the one new, `47637be`, is the old head). Added text scanned for session numbers, backlog codes, fork vocabulary and the maintainer's own failure-mode numbers: none. Facts behind the new "why" sentences were read, not assumed: the five fix commits' messages; `518ac08`'s message (the `skip` helper, the executable-bit check, the BOOTSTRAP row and its pin); `c82c6c5`'s (11.5 tokens over, 23.5 under); the dashboard's comments for the `EXCLUDE_DIRS` change and the 192 KiB row (within 64 KiB of the 256 KiB point where a read returns nothing); `_parse_trim_ledgers` (a source read that abstains with `None`); the net gate thresholds against upstream (six of 12 raised, six gates new, computed from `.quality-gates.json` at both heads); and that the 19 files `bin/sync` keeps current plus the 3 seed sources are the 22 files that differ in the fixture comparison.

**One of my own earlier claims was wrong and is not in the text:** the fix commit for `bin/tests.sh` says the suite "could not start" under bash 3.2. It starts and runs the tests before the bad block; bash then stops with a syntax error and the later tests never run (the old head's file run for 40 s under `/bin/bash` 3.2.57 passed Tests 1 to 17 first; a six-line script with a lone apostrophe in a heredoc inside `$(...)` shows the mechanism). The draft says that.

**A cold read** (an agent given only the file and the test above, told the maintainer's vocabulary) found 16 gaps and 12 unclear places, most in text that draft 14's first pass had not rewritten: a bare "42 commits, 18,909 lines"; the six thresholds not named; `#97` used and never defined; two different "six"es (`8750d2b` raises six; net against upstream six of 12 gates are higher); "older set" never defined; "the previous head", "the old head", "your tip" for two commits; "item" used for two lists; the 19 and the 22 files not reconciled; the arithmetic of "15/18" read as an attribution. All are applied in the 58 edits.

**Written in the maintainer's voice, for the operator to keep or strike** (they are commitments, not measurements): "I will add both [smaller points] to this branch unless you would rather have them as a follow-up", and "[the ledger entry] will be its last commit".

**Not done:** no second cold read of the final text; draft 14 has not been compared with the held reply, which still carries the old specifics (`context_budget.py:823`, "34 mention(s)", and now the wording of the 15/18 sentence).

## Draft 14, clarity passes (2026-12-14): four cold reads and the reader's own two complaints

**What started it.** The reader said the deep-dashboard-test point was "very unclear", then that its heading ("a test failed under Python 3.9 because 3.9 gave the right answer") read backwards: the test was wrong, 3.9 was right. Later the reader asked of point 5 ("the hook opened a file that was no longer there, swallowed the error"): doesn't it fail to open a file that is not there? It does. `decide()` opens `HANDOFFS.md` at the root, the open raises, and `main()` catches every exception in `--hook` mode on purpose ("fail quiet: an error must never block a session"), so nothing is printed or logged and the session ends.

**Method.** Each complaint was treated as a defect of its whole class (a word question is a class defect). A cold reader (an Explore agent given only the file, the maintainer's vocabulary and four defect kinds: backwards or contradictory, unexplained name, forward reference, hard sentence) read the file after each pass; every finding was checked against the source before an edit, and the edits are scripted (exact-once, refuse on a miss), one script per pass, chained: `pr4c-draft14-build.py`, `-clarity.py`, `-clarity2.py`, `-clarity3.py`, `-clarity4.py`.

| Pass | Defects found by the read that followed the previous pass | Size after |
|---|---|---|
| draft 14 as first built | (reader's complaint, plus 16 gaps and 12 unclear places found earlier) | 40,859 B |
| `-clarity.py`, 44 edits | 38 | 45,436 B |
| `-clarity2.py`, 22 edits | about 35, some made by the previous pass | 47,068 B |
| `-clarity3.py`, 19 edits (point 5, at the reader's question) | 14 | 47,798 B |
| `-clarity4.py`, 12 edits | 9 | 48,402 B |
| `-clarity5.py`, 7 edits: why each fix and how the reader can tell it works (at the reader's request; no read preceded it) | n/a | 52,048 B |
| `-clarity6.py`, 17 edits | 13, from a fifth read that added a seventh question (a change without its reason or its proof) | 55,364 B |
| `-clarity7.py`, 27 edits: my own proofreading of the whole text, with every unmeasured claim checked first (the operator asked for a clean text before any further read) | n/a: found by me, about 20 defects of the kinds below | 57,287 B |
| `-clarity8.py`, 26 edits, and `-clarity9.py`, 7 edits: the sixth cold read's 20 passages, each checked against the repository first; and the whole ratchet run on the old head | 20 (the reader said it could act on the text without asking the author anything) | 61,908 B |

The count fell each pass until the fifth read, which asked a stricter question and found 13; none of the counts reached zero. The sixth read (on the text after `-clarity7.py`) found 20; the counts so far are 38, about 35, 14, 9, 13 and 20, and the last three readers were given stricter questions each time. The text after `-clarity9.py` has had no cold read.

**Facts checked before an edit (none of these changed a figure):** the scanner's `_segment` slices bytes at the parser's byte offsets and decodes, so a wrong offset inside the three bytes of the character gives text that does not decode; `moved_into_new_layout` accepts exactly one difference for a moved shard (legacy archive directory to the new one, same file name); `git log 85b8d403..HEAD -- .githooks/pre-commit` names `12b7447` as the commit that changes the hook (two later commits only reword comments); the dashboard's history walk reads the ratchet's gate file through `gate_manifest_rels`; upstream's `TestCliRemedyProportionality` has three tests, the series dropped the class, `2397f9a` restores two; Test 36's own title is "no early-exiting consumer decides a fail arm, so a flake cannot read a defect as a pass"; the dashboard's read limit is `READ_CAP_TOKENS` 25,000 at `MIN_BYTES_PER_TOKEN` 2.27, which is 56,750 B.

**Where a reader's challenge was wrong, and the text was right:** the second reader said "23.5 under" could not follow from an 84 B cut at 2.81 B/token (about 30 tokens). The runner's 11.5 over and 23.5 under are counts from the read tool, not estimates from a ratio, and the cut removed 35 tokens (18,911.5 to 18,876.5). The text now says how it was measured.

**Where the text was wrong and is corrected:** the opening said all five points failed because of macOS's tools (points 4 and 5 are faults in what a migration does, found in the same run); "no gate covers points 4 and 5" was about the old head only; "current" meant the old layout in three places; the 15/18 sentence said nothing about my own per-gate runs, in which four gates fail (`layout-literals`, `layout-unit-tests`, `sync-layout-unit-tests`, `dashboard-unit-tests`) against the three that 15/18 implies, and now says so and says I cannot explain the difference; "about 8 minutes" stood beside 633 s; the dashboard's 17 conflicts stood beside a replay with none in the dashboard (the 17 are a separate trial merge).

**Written in the maintainer's voice, for the operator to keep or strike** (unchanged from the first draft 14 note): "I will add both [smaller points] to this branch unless you would rather have them as a follow-up", and the ledger entry "will be its last commit". New in these passes: the closing sentence of 15/18 ("I cannot say why your count differs from mine") is a statement about my runs, not a commitment.

**Not done:** no cold read of the final text; the held reply still carries the old specifics (`context_budget.py:823`, "34 mention(s)", the 15/18 wording, the old description of point 5); nothing is posted.

### Why each fix, and how the reader can tell it works (the reader's request, 2026-12-14)

The reader asked that the text explain why each change was chosen and why it is effective. Points 1 to 5 said what failed and what the fix is, but not (a) why this fix and not another, or (b) that the fix works, meaning its check passes with it and fails without it. (b) was measured, not asserted, by `pr4c-why-effective.sh` (output `pr4c-why-effective-output.txt`): on this head, under both interpreter sets, the check for each point passes; with the fix taken away (the old head's `bin/tests.sh`, scanner, dashboard test and trimmer, or upstream main's `close_out_report.py`) the same check fails, and each failure was read for its reason (a syntax error at line 1856; `'utf-8' codec can't decode byte 0x89`; `['SESSION_NOTES.md'] is not None` on the 'pathologically deep' case; `REVERIFY_SHARD_MISMATCH`; "the moved hook allowed a close-out with no Phase 3G report: it is silent"). `pr4c-why-effective-2.sh` (output `pr4c-why-effective-2-output.txt`) adds: the old and the new scanner print the same 389 B report on Python 3.12; a lone backtick in a heredoc inside `$(...)` is a syntax error under bash 3.2 (this is a different case from the one the text describes: see "Own proofreading" below, where Test 38's own control reduces the clean-parse case); the four fast gates' test files run exactly 205, 320, 103 and 80 tests, equal to their raised thresholds.

Where the answer to (a) is reasoning and not a measurement (why not require Python 3.12; why change the test and not the dashboard; why accept one moved-shard difference and not any same-named shard; why 3600 s and not about 900 s; why `--sync <directory>` replaces a bare `cp`), the text gives the reasoning in plain words and does not present it as a result. The 3600 s value is my own choice and the text says so.

**Corrected after the fifth read:** "how the branch shows that no tool still assumes the old layout" (the scanner finds root-path literals; it does not show that); "the gate had no verdict" (exit 2 makes the gate fail, it is not `unmeasured`); the order of events (the fixes were written on the fork first and brought onto the rebased branch; points 4 and 5 have two commits each); the saved-output sentence (the `pr4c` files are from this head); "a clean parse" for the backtick case (observed, not reduced); the both-places rule (the condition and the reason for each outcome are now stated).

### Own proofreading before the sixth read (2026-12-14)

The operator's instruction: a sixth cold read makes no sense on text I already believe is not clean; clean it, then read. I read the whole 55,364 B text against the seven defect kinds and, before editing, checked every claim that had no measurement behind it. `pr4c-draft14-clarity7.py` applies the result (27 exact-once edits; its docstring lists each defect). What the checks changed:

- **Wrong, and written by me in the fifth-read pass:** the text said the backtick case "could not be reduced to a small example". Test 38 in `bin/tests.sh` is that example. Its dirty control (a heredoc inside `$(...)` feeding a short Python program that counts three backticks) gives, under bash 3.2.57, `bash -n` exit 0 and a mangled body (Python reports a syntax error) and under bash 5.2.37, and through a temp file, `got:3`. Measured in `pr4c-why-effective-3.sh`. The lone-backtick demo in `pr4c-why-effective-2.sh` (section A) is a different case (an odd count of backticks is a syntax error) and is superseded; the committed ledger entry of the fifth-read commit repeats the wrong claim and cannot be amended, so the new entry says so.
- **Too strong:** "Test 38 refuses every heredoc opened inside `$(...)`". Its own comment says it does not see a `$(` opened on an earlier line than its heredoc. On the old head's file its scan finds exactly one site, line 1669; on this head's, none.
- **No evidence behind it:** "`close_out_report.py` on `main` finds three sites". Measured: lines 108, 217 and 264 (`pr4c-why-effective-3.sh`).
- **Contradicting itself:** "0 such lines and 139 lines that name one on purpose" (the 139 also name a root path); "no tool names a root path by accident" (a search for names cannot show it); "Two trimmer tests and one ... hold it" followed by a different set of tests (four hold it, now named); "the lowest ratio I measured" (the dashboard's comment records the measurement).
- **Unclear:** "the replay", "(both copies)", "the budget tool", "about 900 s", "at each", "`--force` drops without saying so", 302 beside a table that says 264.
- **Structure:** each of points 1 to 5 was one paragraph of 1,500 to 3,000 B with its reason and proof at the end. Each now has them as a paragraph of its own; three long bullets are split where the subject changes. A pandoc render (`-f gfm`) keeps the five points as one ordered list.
- **Checked and found right:** 27 of 42 commits carry a cherry-pick trailer; `git diff --shortstat` reads 49 files, +18,909 / -1,108; thresholds 309, 397, 120, 11, 82, 282; the four fast unit-test files run 205, 320, 103 and 80 tests (the ratchet reads the `Ran N tests` line, which counts a skipped test; two tests skip in a clean clone for want of session transcripts); the 79-file figure for my 12 projects is in `pr4c-facts-output.txt`, from this head; the migration moves a shard's `.verify.sh` with the shard (`bin/migrate-layout`, lines 988 to 1012).
- **Gone on purpose:** the figure "about 2,000 lines" (an anecdote from my fork that nobody can reproduce) is replaced by Test 38's control, which anyone can run.

After these edits: 27 hashes resolve, all 10 cited test names exist in the head's tests (the two the text says are removed excepted), no banned vocabulary in the whole text, all 14 cited evidence files exist, no figure lost except the one above.

### The sixth cold read, and the whole ratchet on the old head (2026-12-14)

The sixth reader (a fresh agent, the frozen 57,287 B text, the maintainer's vocabulary stated) found 20 passages. Each was checked against the repository before an edit; the findings that were true and the facts behind them are in the docstrings of `pr4c-draft14-clarity8.py` and `-clarity9.py`. The ones worth keeping in mind:

- **A claim of mine that was WRONG and had been in the drafts since the first of them:** "I ran the gates' commands one by one: four failed ... at least four gates, not three". The reader asked why the author counted four where the maintainer counted three (15/18), and asked for the whole ratchet to be run on the old head under macOS's tools. I ran it (`pr4c-old-head-ratchet.sh ratchet`, 23 minutes, nothing else running): **15/18 pass, 1 fail, 2 unmeasured, the maintainer's count exactly.** The failing gate is `layout-literals` (exit 2, point 2); the unmeasured gates are `tests-sh-passed` and `tests-sh-failed` (the suite stops at point 1's syntax error before it prints a summary). The four red tests (two in `tools/test_layout_resolver.py`, one in `tools/test_sync_layouts.py`, one in `tools/test_methodology_dashboard.py`; `pr4c-old-head-red-tests-output.txt`) turn no gate red: a unit-test gate extracts `Ran N tests`, the count of tests that ran (76, 82, 397), and the dashboard gate's own reason says "green/red is carried by tests-sh-passed". I had read each gate's command by its test results and not by the ratchet's reading. Also wrong, for the same reason: "the `dashboard-unit-tests` gate failed with it" (point 3) and "only points 1 to 3 made a gate fail" (line 11).
- **"Fails with the fix taken away, under both sets of tools" was not what I had run.** The controls for points 1 to 3 ran under macOS's tools only (right: those are macOS faults), and for points 4 and 5 under the standard tools only. `pr4c-why-effective-4.sh` runs the rest: the old `bin/tests.sh` parses under bash 5, the old dashboard test class passes under Python 3.12, and the controls for points 4 and 5 fail under macOS's tools too. It also runs the four new scanner tests with the old scanner: three fail under macOS's tools (one by error), one fails under the standard tools, all pass with this head's.
- **Where the maintainer's points came from:** the four answers are the first paragraph of his comment of 2026-12-12 and the two smaller points its last paragraph ("Smaller, for later"), read with `gh api`. The text now says so.
- **Why the rebase had no dashboard hunks while a trial merge had 17 conflicts:** the dashboard on `main` is identical to the branch's base (the diff from the merge-base is empty for both copies); the 17 come from merging my fork's history with his.
- **Unverified in the drafts, now measured or stated:** the 3 seed-source files add 7 lines and remove 4 (so 2,564 + 7 + 16,338 = 18,909); only the dashboard was timed (not "the programs"); `--layout` takes legacy, new or auto, and an empty project gets the old layout because this pull request does not make the new one the default; the seven names the dashboard recognises; `bin/sync` names a refused file as one that "would be overwritten" and does not say what the edit was.
- **Restructured:** point 1 now says which block failed before explaining why; the old "result on your interpreters" paragraph (one of the three the reader found hardest) is three short paragraphs.

For the held reply (`docs/planning/pr99-maintainer-comment-2026-12-12.md`): its 15/18 wording must be replaced by this measured account before it is posted.
