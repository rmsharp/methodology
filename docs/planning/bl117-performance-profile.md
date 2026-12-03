# BL-117: where the fork's 27-gate run spends its 31 minutes

**DONE as a measured profile (S470, 2026-12-02). Nothing in the tooling was changed. Fork only; nothing was sent to `KJ5HST/methodology`.**
BL-117 is the backlog row for a performance session ([`BACKLOG.md`](BACKLOG.md), body in [`BACKLOG-DETAIL.md`](BACKLOG-DETAIL.md#bl-117)).
**S474 measured target 2 of section 4 and it holds:** [`bl117-target2-equivalence.md`](bl117-target2-equivalence.md).
The measured figures below are printed by `python3 docs/planning/bl117-evidence/analysis.py` from the files in
[`bl117-evidence/`](bl117-evidence/), or sit in its `probe-outputs.txt`; the rest is arithmetic on those.

## 1. The answer

"The run" is `python3 starter-kit/quality_ratchet.py --run`: the 27 gates declared in `.quality-gates.json` (25 distinct
commands), one after another. It takes **30.8 to 31.6 minutes** (1,845, 1,863 and 1,896 s in three passes on one clean
clone; the real run at the previous session read 1,914 s). In order of size:

1. **Two gates are 81% of it.** The migration tool's command-level suite (`tools/test_migrate_layout.py`, 280 tests) takes
   777 s (41.6%); `bash bin/tests.sh` takes 731 s (39.1%). Every other gate together takes 360 s.
2. **History walks are about 31% of the run on git's own clock, probably about 42% as their callers see it.** One run starts
   19,593 `git log` walks of one file's history (11,376 `--full-history`, 7,837 `--first-parent`, the rest other flag
   combinations): 568 s. They come from two *distributed* tools: `bin/status` starts 48 per run on the migration suite's base project (24 sources, two walks each) and
   `bin/sync` 24, and the suites call those tools about 330 and 150 times (derived from the walk counts). A walk costs in proportion to the history it walks:
   17.7 ms with 779 commits reachable, 42.4 ms with 3,378 (the floor, starting any git process, is 6.8 ms).
3. **A commit-graph file in the clone halves a walk** (43.8 ms to 20.0 ms) and **cuts the whole run from 1,868 s (the mean of
   the three passes) to 1,450 s, 418 s or 22.4%**, with every count and exit code unchanged (one pass with it, so the saving
   is one measurement, but it is eight times the 52 s spread of the passes without it). **The real `quality_ratchet.py --run`
   on a clone of that kind read 1,616 s (26.9 min), 298 s or 15.6% below the previous session's real 1,914 s** (another day and
   load): the harness read 11% below the real run here, against 1 to 4% on clones without a graph, and I did not find why. Take
   15.6% to 22.4% as the saving and 1,616 to 1,450 s as the run.
4. **18.8% of the run (351 s) is the second run of nine suites that already ran in the same run:** Test 18 of `bin/tests.sh`
   runs them, and each is also a gate of its own.
5. **One suite runs the same eight-second command five times:** `quality_ratchet.py --selftest`, 39.6 s of that suite's 96.5 s.

**Not bottlenecks:** the trimmer's suite (47 s, 2.5%), the fourteen gates under 1 s each (1.2 s together), and the
timeouts (the largest share of any gate's own limit is 21.6%, so the S280 failure, a gate outliving its 600 s and reading
'unmeasured', is far from recurring).

## 2. How it was measured, and what that cannot show

**The surface.** A clean `git clone --no-local` of `557531bea700` (this session's claim commit; the tooling is that of
`5cbcbeac`, since only documents were added), `core.hooksPath` set, nothing else in the tree. Apple M2 Max, 12 cores,
macOS 27.2, Python 3.12.15, git 2.56.0. **One process that is not mine, `node (vitest 1)`, held one core at 100% for the 3+ days
before and through every pass; I left it running.** The load average read 5 to 19, part of it the suites' own.
**The harness** (`profile_gates.py`) runs each gate's command as `quality_ratchet.py` does (a shell, the project root,
stdout and stderr in pipes, its own process group) with the ratchet's memo (a command already run is not run again), without
the kill at the gate's timeout, serially. It reproduces the real run's total to 0.9% to 3.6% (the real run read higher). It
stamps the second of each `== Test` header of `bin/tests.sh`, so the sections are timed without touching the script. Inside
the suites `profile_suite.py` wraps `subprocess.Popen` and reads the clock only; `profile_cmd.py` does the same for one
command; pass 3 set `GIT_TRACE2_EVENT`, so git's own clock timed all 83,972 git processes at every nesting level; pass 4 ran
on a copy of the same clone with one file added (a commit-graph, 213 KB), nothing else different.

**Noise.** The three totals differ by 51.5 s (2.8%). A gate lands within 6% of its mean (`bin/tests.sh` 691 to 771 s, the migration
suite 770 to 788 s, the small suites 4%), so a change below about 6% of a gate, or about 50 s of the run, is not evidence.
The first pass spent about 90 s more in Test 18 than the second and third and never again; I did not find why (it was the
first run in a fresh clone). Tracing cost nothing visible: pass 3 was the fastest.

**What this cannot show.** The real ratchet's own overhead (at most tens of seconds); other machines or CI; the main working
repository, which already has a commit-graph (its walks cost 23.5 ms, so it runs faster than any fresh clone); and the three
things BL-117 listed as untimed or timed long ago and that are not among the 27 gates: the dashboard scan,
`context_budget.py --status` and the 54-shard `--reverify` sweep. Why the migration suite grew from the 'about 265 s' written
into `bin/tests.sh:333-337` to 777 s I did not attribute: the walk cost grew with history, but the suite also grew.

## 3. Findings

**F1. The gates.** Seconds, three passes (the mean's share of the run; the mean's share of the gate's own timeout):

| gate | p1 | p2 | p3 | mean | run | timeout |
|---|---:|---:|---:|---:|---:|---:|
| `migrate-layout-unit-tests` | 772.5 | 770.5 | 788.3 | 777.1 | 41.6% | 21.6% |
| `tests-sh-passed` (and `tests-sh-failed`, same run) | 771.0 | 730.2 | 691.3 | 730.8 | 39.1% | 20.3% |
| `ratchet-unit-tests` | 95.8 | 97.2 | 97.3 | 96.8 | 5.2% | 16.1% |
| `sync-layout-unit-tests` | 95.7 | 97.4 | 98.7 | 97.3 | 5.2% | 16.2% |
| `dashboard-unit-tests` | 71.8 | 75.0 | 75.5 | 74.1 | 4.0% | 12.3% |
| `trimmer-unit-tests` | 45.9 | 47.5 | 48.0 | 47.1 | 2.5% | 7.9% |
| the other 19 gates (five of 2 to 20 s, fourteen under 1 s) | | | | 44.6 | 2.4% | |

**F2. Inside the migration suite: one tool, one child.** 99% of its time (756 of 768 s) is subprocesses, and 241 of them are
`bin/migrate-layout` runs of 3.1 s each, a dry run included (101 of the 280 tests take under 0.5 s; the slowest takes 11.2 s). One dry
run, 2.9 s, spends 2.38 s in one child, `bin/status` (48 walks 1.87 s, 48 `git cat-file` 0.43 s): `probe-outputs.txt`. The
sync-layer suite is the same shape: 98% subprocesses; 13 `bin/status` runs (31 s) and 60 `bin/sync` runs (56 s).

**F3. Inside `bin/tests.sh`.** Test 18 is 353 to 357 s in passes 2 and 3 (445 s in the first; the nine suites plus two fast
migration classes); the other 63 sections are about 330 to 380 s. The largest of those: Test 54 (61 to 74 s), Test 20 (31 to 36 s), and four `check-handoff` tests, 57 to 60 (81 to
88 s together, 16 to 29 s each). I did not open those sections; each builds scratch repositories and calls the tools above.

**F4. Nine suites run twice.** In passes 2 and 3 Test 18 reads 352.9 and 357.2 s and the same nine suites as gates read 353.3 and
356.4 s: within 1 s, so what runs twice is the same work. The memo cannot join them: it keys on the command string, and
`bash bin/tests.sh` and `python3 tools/test_x.py` differ. The reason is documented where the line sits
(`bin/tests.sh:268-306`: a suite that ran in nothing is tolerable until it ships) and the lines are `pass` assertions that
`tests-sh-passed` counts (703 today).

**F5. A repeated command inside one suite.** Five tests of `tools/test_quality_ratchet.py` (lines 2207, 2224, 2262, 2266, 2275)
each run `subprocess.run([PY, STARTER, "--selftest"])`, the same argv, 7.93 s each, and assert on different parts of its
result (one only on its exit code). The suite runs twice per run (F4). The dashboard suite has one test of 12.0 s
(`test_read_verdict_agrees_with_a_real_check_run`, a real trimmer run); the trimmer suite has no hot spot (largest test 4.9 s).

**F6. The environment lever.** `git log --full-history` on the same 3,378 commits costs 43.8 ms in the fresh clone, 20.0 ms
after `git commit-graph write --reachable`, and 23.5 ms in the main repository (which has one): `probe-outputs.txt`.
`bin/status` on the migration suite's base project: 2.41 s without, 1.38 s with. Pass 4 ran the whole run on a copy of the
same clone with that one file added: 1,449.7 s (24.2 min). Gate by gate: the migration suite 777 to 514 s (-34%), the sync-layer
suite 97 to 65 s (-34%), `bin/tests.sh` 731 to 609 s (-17%); the suites that start few walks did not move (ratchet 97 s,
trimmer 48 s). The verdicts are unchanged: `bin/tests.sh` still reads 703 passed, 0 failed, 0 skipped, the ten suites still count
397, 174, 222, 103, 47, 207, 75, 18, 101 and 280 tests, and every gate command exited 0. The real ratchet on a clone with the graph then read 27/27 pass, 0 fail, 0 unmeasured in
1,616 s (`real-run-output.txt`): the same verdicts, a smaller saving than the harness's.

## 4. Targets, by the most each could save

None is built. Each row says what the change must preserve; the rule BL-117 set still holds: a speed-up that changes any
verdict or count is a defect, and a suite made faster by running less is not a speed-up.

| # | target | the most it could save | what it changes | what it must preserve |
|---|---|---|---|---|
| 1 | Write a commit-graph in the clone before the gate run (`git commit-graph write --reachable`) | 418 s (22.4%) in the harness, 298 s (15.6%) in one real run against the previous real run | nothing in the repository: one command in the clone recipe a session uses | every count (pass 4 reads the same 703, the same ten suite counts, exit 0 for all) |
| 2 | One batched history walk in `bin/status` and `bin/sync` (a probe: 31 walks 1,307 ms, one walk over the same 31 paths 58 ms, 22 times less) | the 568 s of walks on git's clock; about 780 s as callers see them; less after #1 | two distributed tools: an upstream pull request, his go-ahead | each file's commit list **including merges** (`bin/status:134-138` says the 'full' walk exists for them): prove the batched output gives the same per-file lists for all 31 sources over the whole history, then the fixture trees and the adopters' `bin/status` verdicts |
| 3 | One `--selftest` run per suite instead of five | 31.7 s per suite run, 63 s per gate run (3.4%) | a canonical-only test file | the 207 tests and the five assertions |
| 4 | Stop running the nine suites twice | 351 s (18.8%) | `bin/tests.sh`, and `tests-sh-passed` falls by the lines dropped | the floor of 703 is a declared threshold: lowering it is a loosening, which needs plan-mode approval (`starter-kit/SAFEGUARDS.md`); a design that keeps the ten `pass` lines by reading a recorded result avoids it and is not designed here |
| 5 | Run gates concurrently | the wall falls to the slowest gate, 777 s (58%), at most | `quality_ratchet.py`, distributed | last: parallel suites flaked greps under load before (the `echo | grep -q` exit-141 pattern of BL-135's part (2)), and the migration suite is already the slowest gate |

BL-117's own candidates, judged by the measurement: **(a)** a shared fixture for the trimmer suite saves at most 47 s (2.5%): not
a target. **(b)** gates that share a suite: this is #4 (the memo cannot see it). **(c)** the proof's three `git show` calls and
`--reverify`'s `git log --diff-filter=A`: inside the trimmer suite, so under 47 s: not a target.

## 5. Recommendation

#1 changes nothing in the repository and pass 4 measured it end to end, so it is the first thing to adopt. The next
performance session should be the **equivalence proof for #2** (a measurement with a yes or no: does one batched walk give the
same per-file lists as 31 separate walks, merges included?), because that answer sizes the largest item and decides whether
a plan for two distributed tools is worth writing. #3 is a small, safe session whenever it suits. #4 and #5 each need a
decision of his before any work.

**Decisions owed to the operator, none urgent:** whether the clone recipe gains the commit-graph step; whether the next
session is the proof for #2; whether #2, if the proof holds, goes upstream (his go-ahead for any pull request, as always).
