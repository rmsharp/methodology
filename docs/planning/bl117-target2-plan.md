# BL-117 target 2: a plan for cheaper history walks in `bin/status` and `bin/sync`

**A PLAN, written S479 (2026-12-11). Nothing is built: no tool, test, gate or floor changed. Fork only; nothing was sent to `KJ5HST/methodology`.**

> **S486 STATUS (2026-12-15): Phase 1 is BUILT, on fork `main` only; nothing was sent to `KJ5HST/methodology`.** The tools and Test 66 are commit
> `5d756c81`, the floor (`tests-sh-passed` 716 to 726) is `0117306c`. The test is **66, not 65** (65 was taken at S482). It read 4 of its 10 assertions red
> on the unchanged tools (48 and 24 `git log` walks over a project whose every file is current, 0 and 0 wanted) and 10 of 10 after. The 27 gates read 27/27 on
> `0117306c` in a `--no-local` clone under both interpreter sets (standard 19 min 9 s; `/bin/bash` 3.2.57, Python 3.9.6, Apple git 2.54.0, 20 min 54 s; the same results
> hash). The three gates of section 3 took 1,320 s before and **754 s** after, one run per side (566 s, 43%). Over the 12 adopter projects, read-only, `bin/status`
> printed an identical 388 lines and `bin/sync --dry-run` an identical output and exit code for 12 of 12; walks fell from 48 to 44 and from 288 to 145 (the prototype
> read 42 and 140: the projects have moved). The evidence is in [`bl117-phase1-evidence/`](bl117-phase1-evidence/). Phase 2, the upstream decision, is the operator's and is not started.
BL-117 is the backlog row for the fork's performance work ([`BACKLOG.md`](BACKLOG.md), body in [`BACKLOG-DETAIL.md`](BACKLOG-DETAIL.md#bl-117)).
Its target 2 ([`bl117-performance-profile.md`](bl117-performance-profile.md) section 4) was *one batched history walk*; S474 measured that
it gives the same answers ([`bl117-target2-equivalence.md`](bl117-target2-equivalence.md)). This plan asks a question S474 did not:
**how many of the walks does a run read at all?** It measured that, and the answer changes the build order. The scripts and saved
outputs are in [`bl117-target2-plan-evidence/`](bl117-target2-plan-evidence/).

## 1. The answer

**For the gate run, build the lazy walk first and alone: start a file's history walk when something first reads it, not for every tracked file at the start of every run.**
Across the three gates that hold 99% of the walks, the tools started **19,631** walks and anything read **104** of them: **99.5% were never read**
(section 3), because the suites' projects are mostly current and a current file needs no history. The lazy walk removes them with the walks,
flags and functions the tools already have: no new `git` flag, no git-version floor, no new way to fail, and the same output. A prototype
passed all three gates' suites unchanged (101 tests, 280 tests and 712 assertions) and ran them in 739 s, against 1,300 s for the same
three gates with the tools unpatched (section 3).

**On real projects it does much less, and that is the limit of this plan.** Over the 12 adopter projects the lazy tools start 42 of `bin/status`'s
48 walks and 140 of `bin/sync --dry-run`'s 288, because most of an adopter's files differ from canonical and a differing file needs its history.
An adopter's own run is barely faster. The batched walk of S474 is what speeds that case (S474: 2.4 s to 0.13 to 0.18 s for one `bin/status` run, no commit-graph file), at the price of
seven extra options, a git floor of 2.31, and a failure that empties every file's history at once. That is a gain of a second or two per run for someone
else's machine, not the gate run BL-117 is about, so **the batched walk is not planned**; it stays measured, and section 4 says what it would take.

Three things are the operator's, and none is decided here (section 6): whether Phase 1 is the next build session; whether an adopter-facing speed-up
(the batched walk) is wanted at all; and when the change goes upstream, which depends on two open pull requests that rewrite the same two files.

## 2. What is in the tree (inventory by search, `HEAD` `58df2383`)

Every row is from a search run this session, not from the earlier documents.

| what | where | why it matters here |
|---|---|---|
| the walks | `bin/status:93-148` (`blobs_at`, `history_walk`, `local_history`: two `git log` walks and one `git cat-file` per source file); `bin/sync:114-150` (`local_history_blobs`: one walk and one `cat-file`) | what is made cheaper |
| the eager calls | `bin/status:386` (`report()` calls `local_history` for **every TRACKED source before any project is read**); `bin/sync:516` (the history is an *argument*, so it is walked before `classify_target` can return) | where the 99.5% is spent |
| the only readers | `bin/status:282` (`file_status`, after its `missing` return `:277` and its `current` return `:280`); `bin/sync:320` (`classify_target`, after `missing` `:316` and `current` `:319`) | history is read only for a file that exists and differs from canonical |
| other callers of the walk functions | none: `grep -rnE "local_history_blobs\|local_history\b\|history_walk\|blobs_at" bin tools starter-kit .quality-gates.json .githooks` finds the two calls above, the definitions, and two test *names* (`tools/test_sync_layouts.py:916`, `tools/test_methodology_trim.py:4261`) | no third caller to change |
| who runs the tools in the three gates | `bin/tests.sh` (through `mh_fixture` and its own calls), `bin/migrate-layout:158` (runs the `status` beside it), `tools/test_migrate_layout.py:34` (`STATUS = REPO / "bin" / "status"`), `tools/test_sync_layouts.py`; 23 files under `bin/`, `tools/` and `starter-kit/` mention `bin/status` or `bin/sync` in all | the walks counted in section 3 come through these four |
| the tests that pin the answers | Test 41 `bin/tests.sh:3675` (fixture `mh_fixture` `:3692`, merge-hidden versions), Test 46 `:4369` (the `--source=github` clone), Test 61 `:5438` (a shallow or history-less source reads UNKNOWN, not "locally modified"), Test 64 `:5573` (`log.follow=true`), `tools/test_sync_layouts.py:916` | the verdicts the change must not move |
| how the tools are copied | `mh_fixture` copies `bin/sync`, `bin/status` and four helpers into a throwaway checkout (`bin/tests.sh:3696`) | the new code must live inside the two tools (S474 point 3) |
| how the tools reach adopters | not through `bin/sync`: `bin/_manifest.py` names neither (it mentions them only in comments, `:4` and `:145`); an adopter runs them from a methodology clone | a change reaches an adopter when upstream's clone changes |
| the fork against upstream | `git diff --stat upstream/main origin/main -- bin/status bin/sync`: 357 insertions and 61 deletions | the fork's copies are far from upstream's |
| open pull requests that touch them | #99 (both tools: 230 insertions, 53 deletions against `upstream/main`) and #102 (`bin/status`: 34 and 2); #96, #98, #103 and #104 touch neither | this is **dependent** work for any upstream send |

**Not in scope, on purpose:** the other single-path `git log` calls (`check_P1` at `starter-kit/methodology_trim.py:2354`, the dashboard's ledger lag,
`_behind` at `starter-kit/context_budget.py:593`; BL-136's remainder, [`BACKLOG-DETAIL.md`](BACKLOG-DETAIL.md#bl-136)), the nine suites that run twice (target 4), the five `--selftest` runs (target 3), and
running gates concurrently (target 5).

## 3. What was measured

**Walks made against walks read.** `instrument.py` patches the two tools of one scratch clone to append a line where a walk starts
(`made`) and where the project's file exists and differs from canonical (`needed`, the condition under which `file_status` and
`classify_target` reach their history read). `run_suites.sh` ran the three gates serially in a clone of `58df2383` with a
commit-graph file (BL-117 target 1's recipe). Smoke: a project synced fresh gave 24 `made`, 0 `needed`; one edited file gave 1 `needed`.

| gate | `bin/status` runs | `bin/sync` runs | walks made | walks read | never read |
|---|---:|---:|---:|---:|---:|
| `python3 tools/test_sync_layouts.py` | 15 | 45 | 1,800 | 7 | 99.6% |
| `python3 tools/test_migrate_layout.py` | 259 | 1 | 12,456 | 6 | 99.95% |
| `bash bin/tests.sh` | 58 | 108 | 5,375 | 91 | 98.3% |
| **together** | **332** | **154** | **19,631** | **104** | **99.5%** |

(`bin/status` starts two walks per source file, `bin/sync` one. 301 of the 332 `bin/status` runs and 123 of the 154 `bin/sync` runs
read no history at all.) The three gates' own verdicts were unchanged by the instrumentation: 101 tests, 280 tests, `712 passed, 0 failed, 0 skipped`.
**Cross-check against S470's profile:** it counted 19,593 walks and about 330 and 150 runs for the whole 27-gate run
(`bl117-performance-profile.md` section 1); the three gates here account for 19,631, 332 and 154, so no other gate starts a walk worth
counting. Output: [`walk-counts-output.txt`](bl117-target2-plan-evidence/walk-counts-output.txt).

**What the lazy walk saves.** `lazy_prototype.py` patches a second scratch clone (a `LazyHistory` object in `bin/status` and a
`LazyHistoryBlobs` object in `bin/sync`, about 25 lines in all; the walks, flags and functions are the tools' own). `run_lazy.sh` ran the same three
gates with the same recipe. One run per side; the load differs (section 7).

| gate | instrumented baseline (section 3's counting run) | clean baseline, nothing patched | lazy prototype |
|---|---:|---:|---:|
| `python3 tools/test_sync_layouts.py` (101 tests) | 68 s | 69 s | 16 s |
| `python3 tools/test_migrate_layout.py` (280 tests) | 643 s | 550 s | 171 s |
| `bash bin/tests.sh` (`712 passed, 0 failed, 0 skipped`) | 704 s | 681 s | 552 s |
| **together** | **1,415 s** | **1,300 s** | **739 s** |

The lazy prototype saves **561 s (43%) of the clean baseline**, about 9 of the 27 minutes S478's full gate run took (27 min 45 s), and every verdict is the same: the same 101,
280 and 712, nothing failed or skipped. Where it falls: the migration suite 69% (550 to 171 s), the sync-layout suite 77%, `bin/tests.sh` only 19% (681 to 552 s), whose
time is mostly its own scratch repositories and not walks. [`timing-output.txt`](bl117-target2-plan-evidence/timing-output.txt).

For comparison, S474's batched prototype read 64.6 to 17.7 s, 509.6 to 176.7 s and 599.1 to 496.4 s on the same three gates
(1,173 s to 691 s, measured at an earlier head). The lazy prototype's 561 s is the same order as the 482 s the batched one saved, as the counts say it should be (both remove the same walks); the two runs are at different heads and loads, so they do not rank the designs. The counts do, in section 4.

**On real projects the lazy walk does little.** `adopters_compare.py` ran the original tools and the lazy prototype over the 12 adopter
projects, read-only, with a `git` shim on `PATH` that counts `git log` invocations ([`adopters-output.txt`](bl117-target2-plan-evidence/adopters-output.txt)):

| | original | lazy | answer |
|---|---:|---:|---|
| `bin/status` over all 12 (one run) | 48 walks | 42 | identical: 388 lines, exit 0 both |
| `bin/sync --dry-run`, one project at a time (12 runs) | 288 walks | 140 | identical output and exit code for 12 of 12; exit codes {0: 11, 2: 1} |

What the counts say about the projects: `bin/sync` walks one file per (project, file) pair that differs from canonical, so 140 of the 288 pairs differ;
`bin/status` walks a source once, two walks, if *any* of the 12 projects' copies differs, so 21 of the 24 sources do (42 of 48). The fixtures the suites build are
mostly current, which is why the gates gain 99.5% and an adopter's own run 12% (`bin/status`) or 51% (`bin/sync`).

## 4. Options

| | walks in the three gates | walks over the 12 adopters (`status`; `sync` x 12) | new flags | git floor | a failed walk | code | output |
|---|---:|---:|---|---|---|---|---|
| **A. lazy** (this plan) | 104 of 19,631 | 42 of 48; 140 of 288 | none | none | empties that one file's history, as today | about 25 lines, two small classes | identical: three suites unchanged, 12 of 12 adopters |
| B. batched (S474) | 818 (two per `bin/status` run, one per `bin/sync` run), each over every path | 2; 12 (by construction) | `--root --no-renames --no-show-signature --raw --no-abbrev -z`, and `--diff-merges=separate` or `=first-parent` | **2.31** (`--diff-merges`) | empties **every** file's history at once: must be made loud | a parser (`walks.py`, 6 KB) and the seven-option walk | identical on the histories S474 listed (section 2 of its report), 8 tips and 8,000 generated histories |
| C. both | as B | as B | as B | as B | as B | both | as B |
| D. neither | 19,631 | 48; 288 | | | | | |

**Why A, and B not planned.** In the three gates A leaves 104 walks, 0.5% of today's, so B has nothing left to win there: its
measured saving *is* the walk time A already removes. B wins where A does not, a real adopter's own run (section 3), and pays for it
with a git floor and an all-or-nothing failure. **What would reopen B:** the operator wants an adopter's `bin/status` and `bin/sync` to take
a fraction of a second, or an adopter reports them slow. It would then be its own plan, started from S474's `walks.py`; A and B do not conflict
(A's laziness is the first thing B would need: it decides *which* paths to pass).

## 5. Phases

Each phase is one session. Close out when it is done; do not start the next.

### Phase 1: the lazy walk, on fork `main` only

*Work, in this order.* (1) **Test 65 first, red.** Write it after Test 64 (`bin/tests.sh`, next free number: `grep -c '^echo "== Test 65' bin/tests.sh` reads 0 at this head).
It builds `mh_fixture`, puts a `git` shim first on `PATH` that appends its argument list to a file and runs the real `git`, and asserts:
`bin/status` over a project whose every file is current starts **0** `git log`; with one edited file, **2** (one source, two walks); `bin/sync --dry-run` over a current project, **0**,
and with one edited file, **1**; and the **verdict rows are the same** with the shim as without. (On the real repository today the first reads 48 and the third 24, by a shim of this kind; Phase 1 reads them in the fixture, and writes down how many assertions are red.)
(2) **The change**, as `lazy_prototype.py` makes it: `LazyHistory` and `LazyHistoryBlobs` inside the two tools, `local_history` and
`local_history_blobs` unchanged, `bin/status:386` and `bin/sync:516` calling the lazy forms. No new helper file (S474 point 3).
(3) **The floor**, in its own commit: `tests-sh-passed` rises by the assertions Test 65 adds, set *before* the run (a tightening needs no approval).

*DONE looks like:* (a) Test 65 fails on the unchanged tools, with the count of failing assertions written down, and passes on the changed ones;
(b) `bash bin/tests.sh` ends `N passed, 0 failed, 0 skipped` with N = 712 plus Test 65's assertions, and Tests 41, 46, 61 and 64 are unchanged and green;
(c) `python3 tools/test_sync_layouts.py` reads 101 tests OK and `python3 tools/test_migrate_layout.py` 280 OK;
(d) the 27 gates read 27/27 on the fix commit, in a `--no-local` clone with hooks set and a commit-graph file;
(e) the 12 adopter projects, read-only, give an identical `bin/status` table and an identical `bin/sync --dry-run` output and exit code under the old and new tools (paths normalised), and the report states how many walks each tool started (this session's prototype started at most 42 for `bin/status` and 140 for the twelve `bin/sync` runs; the projects may have moved since, so Phase 1 re-reads the original's counts beside them);
(f) the three gates' wall seconds are written next to section 3's, as a report and not as a gate.

*Verification commands:*
`bash bin/tests.sh > /tmp/t.out 2>&1; tail -1 /tmp/t.out` (nohup, a done-file and a hard limit: it runs about 12 minutes);
`python3 tools/test_sync_layouts.py`; `python3 tools/test_migrate_layout.py`;
`python3 starter-kit/quality_ratchet.py --run` in the clone (the whole suite: about 25 minutes);
`python3 docs/planning/bl117-target2-plan-evidence/summarize.py` over a fresh `run_suites.sh` log, for the walk counts.

*The surface.* A scratch clone on this Mac, Python 3.12.15, git 2.56.0, and the whole of (b) to (d) again with Apple git 2.54.0 first on `PATH`.
**It cannot enforce:** another git, Windows, or an adopter's machine; and it does not show that upstream's copies of the tools take the same change
(they are a different file, section 2). The 12-adopter run is read-only and shows agreement on those 12 projects, not on every project.

*Files:* `bin/status`, `bin/sync`, `bin/tests.sh` (three, one commit), then `.quality-gates.json` and the ledgers (their own commits). The five-file limit holds.
*Session boundary:* one session. STOP after the gates are green and the handoff is written.

### Phase 2: the upstream decision (not a build)

The change goes to `KJ5HST/methodology` only on the operator's go-ahead, each time. It is **dependent** work: #99 rewrites both tools and #102 rewrites `bin/status`,
so the two `bin/` hunks must be re-applied to `upstream/main` after those merge (or to #99's head, if it rides with it), Test 65's number may collide with a test there,
and S478's `log.follow` hunks (held for a batch) sit on the same lines. *DONE looks like:* the operator's decision recorded, and if it is yes,
a preview of the live pull-request text shown to him first. *Surface:* GitHub, read back after any write. This phase has no code of its own.

### Phase 3: the batched walk (not planned)

Opened only if decision 2 below is yes. It would start from S474's `walks.py` and the six cautions in section 5 of its report, and would be its own plan.

## 6. Decisions owed to the operator

1. **Is Phase 1 the next build session?** Recommended: yes. Its measured gain is about 9 minutes (561 s) of each gate run of about 27 minutes, it changes no verdict, and nothing else that is ready competes with it.
2. **Is an adopter-facing speed-up wanted?** That is the batched walk (section 4): a second or two per run on an adopter's own machine, for a git floor of 2.31 and an all-or-nothing failure. Recommended: no, for now; the measurement is kept and Phase 3 stays unplanned until an adopter finds the tools slow.
3. **Upstream timing.** Recommended: ride the batch already held for the `log.follow` fix, after #99 is decided; no separate send.

## 7. Limits

- **One run per side**, each good to about a tenth: S470 put a gate's run-to-run spread at about 6%. The load averages when the runs began were 4.6 (instrumented baseline), 4.0 (clean baseline) and 10.0 (prototype, which began just after the instrumented baseline ended, so its figure is the least favourable to it). The instrumented and clean baselines differ by 115 s (8%), which is the size of noise to read the 561 s against. The walk *counts* do not depend on load.
- **"Read" is the condition I read from the code** (`file_status` and `classify_target`). It was checked directly on the sync-layout suite: with a `git` shim counting the tools' own `git log` walks, the unpatched tools start exactly 1,800 and the lazy prototype exactly 7, the two figures the instrumented run gave as made and read ([`shim-check-output.txt`](bl117-target2-plan-evidence/shim-check-output.txt)). The other two gates were counted by the instrumented run only, and the prototype's three passing suites show the lazy design leaves their verdicts alone, not that the counts are right.
- **The instrumented clone is not the repository:** it differs by the two patched files and a commit-graph file. The instrumented baseline's timings include that instrumentation (an appended line per walk, far below a walk's 20 to 45 ms); the clean baseline is the one the saving is read against.
- **Three gates, 332 and 154 runs.** No adopter's usage, no CI, and no git other than 2.56.0 was measured here; the prototype was not run on Apple git 2.54.0 (Phase 1 does).
- **The prototype is not a design.** It does not add Test 65, and it keeps each function's signature and its silent-failure behaviour (a failed `git log` still reads as an empty history).
