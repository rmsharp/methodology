# BL-117 target 4: a plan for running the nine suites once in the fork's 27-gate run

**A PLAN, written S488 (2026-12-17). Nothing is built: no tool, test, gate or floor changed in the repository. Fork only; nothing was sent to `KJ5HST/methodology`.**
BL-117 is the backlog row for the fork's performance work ([`BACKLOG.md`](BACKLOG.md), body in [`BACKLOG-DETAIL.md`](BACKLOG-DETAIL.md#bl-117)).
Its target 4 ([`bl117-performance-profile.md`](bl117-performance-profile.md) section 4) was *stop running the nine suites twice*: nine unit-test suites run once inside `bash bin/tests.sh`
(Test 18) and once more as gates of their own, and the profile priced the second run at 351 s (18.8% of the run). It left one design open: keep the ten `pass` lines of Test 18
"by reading a recorded result" so that `tests-sh-passed` does not fall. **This plan does not take that direction; it takes a simpler one that needs no recorded result and moves no floor** (section 1).
The prototype, the scripts and every saved output are in [`bl117-target4-plan-evidence/`](bl117-target4-plan-evidence/).

## 1. The answer

**Print each suite's test count from inside `bin/tests.sh`, and let the nine count gates read it from the one run of `bash bin/tests.sh` that `tests-sh-passed` and `tests-sh-failed` already share.**
Test 18 already runs every one of the nine suites and decides pass or fail from its exit code. The nine gates (`dashboard-unit-tests`, `context-budget-unit-tests`, `trimmer-unit-tests`,
`close-out-report-unit-tests`, `upstream-news-unit-tests`, `ratchet-unit-tests`, `layout-unit-tests`, `checker-layout-unit-tests`, `sync-layout-unit-tests`) run each suite a second time to read one number from it,
the `Ran N tests` line. Make Test 18 print that number on a line of its own (`  suite-count: <gate> <N>`) and change each gate's `command` to `bash bin/tests.sh` and its `extract` to read that line. The ratchet runs a
command once however many gates read it (`tools/test_quality_ratchet.py:585` pins it), so each suite then runs once per gate run, not twice.

**Measured on a prototype in a scratch clone (section 3): the whole 27-gate run read 17 min 49 s (1,069 s) unpatched and 12 min 20 s (740 s) with the change, 329 s or 30.8% less, with 27 of 27 gates reading the same value and status and the same results hash.** Nothing else moves: no existing `pass` line is added or removed, so `tests-sh-passed` stays at its floor of 726 (Phase 1's own new test then raises it, a tightening); no gate is added or removed; no threshold changes;
no distributed file changes (`bin/tests.sh` is not distributed, and the ratchet only *warns* when a gate's `command` or `extract` changes); and `bash bin/tests.sh` run by hand still runs the nine suites exactly as it does today.

**Why the second run can be dropped without losing anything it detects.** The count gate reads one number. It cannot read colour: a suite with a failing test still prints `Ran 397 tests`, which is why six of the nine gates already say
*"green/red is carried by tests-sh-passed"* in their own `why` (the other three say nothing about it). What Test 18 reads is the suite's exit code. A suite that crashes before printing a count is red in Test 18 and `unmeasured` as a gate, before the change and after it.
Section 3.3 shows the three cases (a failing test, a missing line, a crash) read as they did before.

**What it costs, stated plainly.** Eleven gates now ride one command (`bash bin/tests.sh`) where two did. If that command outlives its 3,600 s budget, eleven gates read `unmeasured` instead of two. That is still red, never a
silent green, and the command takes about 10 minutes against a budget of 60. Section 4 lists the options that avoid this and what each costs.

**Three things are the operator's, and none is decided here (section 6):** whether Phase 1 is the next build session; the order against BL-117 target 3, whose saving this plan halves; and whether the same change is ever offered upstream.

## 2. What is in the tree (inventory by search, `HEAD` `f748fee0`)

Every row is from a search run this session; the commands and their output are [`inventory.sh`](bl117-target4-plan-evidence/inventory.sh) and [`inventory-output.txt`](bl117-target4-plan-evidence/inventory-output.txt).

| what | where | why it matters here |
|---|---|---|
| Test 18 | `bin/tests.sh:265-346`: ten commands, each `if python3 ... >/dev/null 2>&1; then pass ... else fail`; nine are whole suites, the tenth is two fast classes of `tools/test_migrate_layout.py` | the exit code is the verdict and the output is discarded: nothing prints a count |
| why Test 18 runs them | `bin/tests.sh:271-274` and `:280-283`, `:289-290`: "`bash bin/tests.sh` would stay green with a shipped executable arbitrarily broken" | the lines stay: removing them is what the profile's design had to work around |
| the nine count gates | `.quality-gates.json:72, 80, 87, 94, 102, 110, 117, 125, 133`: each `python3 tools/test_<suite>.py`, `extract` `Ran (\d+) tests`, direction `min` | what changes: `command` and `extract` only; thresholds stay (397, 205, 337, 103, 55, 207, 79, 18, 101) |
| the tenth gate-like suite | `migrate-layout-unit-tests` and `-failed` (`.quality-gates.json:141, 150`): the command-level suite, 171 s, run only as a gate (`bin/tests.sh:336-345` says why) | out of scope: it is not run twice |
| one run for several gates | `starter-kit/quality_ratchet.py:510-548` (`measure_gate` reads a per-run memo keyed by the command string) and `:551-570` (`run_gates`: a shared command gets the **largest** budget of its gates); `tools/test_quality_ratchet.py:585` pins it; `tests-sh-passed`/`-failed` and the migration pair already use it | the whole mechanism exists and is tested |
| what a changed command costs | `starter-kit/quality_ratchet.py:400-431` (`compare`): refused are a removed gate, a flipped direction, a lowered floor, a raised ceiling; a changed `command`, `extract` or `timeout_seconds` is a **warning** | the change passes `--precommit` with 18 warnings (a `command` and an `extract` for each of nine gates) and no refusal (the `precommit-compare-output` section of [`saved-outputs.txt`](bl117-target4-plan-evidence/saved-outputs.txt)); it is not a loosening |
| a gate that fails keeps its output | `starter-kit/quality_ratchet.py:88` (`KEEP_DIR`) and `:578-710`: one file per command, shared by the gates over it | a red `bash bin/tests.sh` keeps one file, not eleven |
| readers of `bin/tests.sh` | `tools/test_context_budget.py:1455` reads the text for one line (the `export METHODOLOGY_REMOTE_CHECK=0`); no code parses Test 18's lines; `Test 18` appears elsewhere only in comments, planning documents and saved outputs | nothing to break by printing one more line per suite |
| the nine suite files named in live files | `.quality-gates.json`, `bin/tests.sh`, `CLAUDE.md`, `README.md` (the "wired into `bin/tests.sh`" statements stay true), `tools/test_sync_layouts.py` and `tools/test_migrate_layout.py` (they name neighbouring suites) | `CLAUDE.md` is 18,598 of its 18,600 B: nothing in this plan edits it |
| the line's token | `grep -rn 'suite-count:'` over live files: 0 hits | no collision |
| the fork against upstream | `upstream/main` `85b8d403`: `bin/tests.sh` Test 18 lines at `:239, :247, :256, :263, :270` and gates for the same **five** suites (dashboard, context budget, trimmer, ratchet, close-out report) among its 12; `bin/tests.sh` is canonical-only (`bin/_manifest.py` does not list it) | the duplication exists upstream for five suites; no adopter receives either file |

**Not in scope, on purpose:** BL-117 target 3 (the five `--selftest` runs inside one of these suites), target 5 (concurrent gates), the lazy walk's upstream send (Phase 2 of its plan), and the migration suite.

## 3. What was measured

**The surface.** Two `git clone --no-local` clones of `f748fee0` (this session's claim commit), `core.hooksPath` set, a commit-graph file written (BL-117 target 1's recipe), on this Mac (Apple M2 Max, 12 cores, macOS 27.3, Python 3.12.15, git 2.56.0, bash 5.2.37), serial,
stdin closed, one process at a time. One clone is unpatched; the other is the **prototype**: [`make_proto.py`](bl117-target4-plan-evidence/make_proto.py) edits two files of it (the 188-line diff is [`prototype.patch`](bl117-target4-plan-evidence/prototype.patch)):
`bin/tests.sh` gains `suite_run` and Test 18's nine `if` lines go through it; `.quality-gates.json` changes `command` and `extract` of the nine gates. Nothing in this repository was changed.

### 3.1 What the second run costs now

[`time_suites.py`](bl117-target4-plan-evidence/time_suites.py) runs Test 18's ten commands one at a time, as that test runs them, and then Test 18 itself as `bin/tests.sh` runs it ([`suite-times-unpatched.txt`](bl117-target4-plan-evidence/suite-times-unpatched.txt), load 2.9 to 3.6):

| suite (the gate that reads its count) | seconds | `Ran N tests` | gate floor |
|---|---:|---:|---:|
| `tools/test_quality_ratchet.py` (`ratchet-unit-tests`) | 95.5 | 207 | 207 |
| `tools/test_methodology_trim.py` (`trimmer-unit-tests`) | 91.6 | 337 | 337 |
| `tools/test_methodology_dashboard.py` (`dashboard-unit-tests`) | 67.1 | 397 | 397 |
| `tools/test_context_budget.py` (`context-budget-unit-tests`) | 34.4 | 205 | 205 |
| `tools/test_close_out_report.py` (`close-out-report-unit-tests`) | 19.3 | 103 | 103 |
| `tools/test_sync_layouts.py` (`sync-layout-unit-tests`) | 15.4 | 101 | 101 |
| `tools/test_checker_layouts.py` (`checker-layout-unit-tests`) | 3.5 | 18 | 18 |
| `tools/test_layout_resolver.py` (`layout-unit-tests`) | 2.5 | 79 | 79 |
| `tools/test_upstream_news.py` (`upstream-news-unit-tests`) | 0.1 | 55 | 55 |
| **the nine** | **329.4** | | |
| the tenth Test 18 command (two fast classes of `tools/test_migrate_layout.py`) | 1.0 | 95 | |
| Test 18 itself, as `bin/tests.sh` runs it | 332.8 | | |

**The second run is 329 s, and it is now 30.8% of the whole run (section 3.2), where S470 priced it at 351 s and 18.8%.** The seconds barely moved; the rest of the run shrank. The lazy walk (BL-117 target 2, S486) took the sync-layout suite from about 97 s to 15 s
and the three walk-heavy gates from 1,320 s to 754 s, and the trimmer suite reads 92 s now against 47 s then (I did not look into why). So the same 330 s are a larger share of a shorter run. S486 measured `bash bin/tests.sh` at 568 s, so Test 18 is about 58% of a hand-run of that command.
For a person it means a gate run of about 18 minutes spends 5.5 of them re-running suites whose only output is a number the first run already had.

### 3.2 What the prototype saves

[`run_all.sh`](bl117-target4-plan-evidence/run_all.sh) ran `python3 starter-kit/quality_ratchet.py --run` in each clone, unpatched first (raw results: [`results-unpatched.json`](bl117-target4-plan-evidence/results-unpatched.json), [`results-prototype.json`](bl117-target4-plan-evidence/results-prototype.json); times: the `stamps` section of [`saved-outputs.txt`](bl117-target4-plan-evidence/saved-outputs.txt)):

| | unpatched | prototype |
|---|---:|---:|
| the whole 27-gate run | 17 min 49 s (1,069 s) | **12 min 20 s (740 s)** |
| load average at the start | 2.08, 2.41, 2.87 | 5.33, 3.88, 3.05 |
| verdict | 27/27 pass, 0 fail, 0 unmeasured | 27/27 pass, 0 fail, 0 unmeasured |
| results hash | `4b535e3db801` | `4b535e3db801` (identical) |
| manifest hash | `457d991d4d1b` | `6167e2470c50` (the nine commands differ) |

**329 s (30.8%) less, and the difference equals the second run's cost from section 3.1 (329.4 s) to 0.1%:** the saving is the removal of the second run and nothing else. The prototype began under the higher load, so the comparison is not flattering to it.
**Gate by gate, 27 of 27 read the same measured value and the same status** (the `compare-results-output` section of [`saved-outputs.txt`](bl117-target4-plan-evidence/saved-outputs.txt)): the nine counts are 397, 205, 337, 103, 55, 207, 79, 18 and 101 on both, `tests-sh-passed` is 726 on both, and the
results hash, which covers every gate's value, is identical. In the prototype each count came out of `bash bin/tests.sh`; in the unpatched run each came from its suite run a second time under the ratchet's environment (which does not set `METHODOLOGY_REMOTE_CHECK=0`, as `bin/tests.sh:12` does).
Test 18's own time did not move (332.8 s unpatched, 329.9 s prototype), so capturing the output costs nothing measurable.

### 3.3 Controls

The controls ([`controls.py`](bl117-target4-plan-evidence/controls.py), output in the `controls-output` section of [`saved-outputs.txt`](bl117-target4-plan-evidence/saved-outputs.txt)) run in a third copy and show each way the change could read green over a defect reads red:

| case | what happened |
|---|---|
| **C1** one injected failing test in `tools/test_upstream_news.py` | the count line still prints (`56`: 55 plus one), Test 18 prints `FAIL: upstream read-back ... unit tests failed`, the summary reads `0 passed, 1 failed`: the colour is where it was, in `tests-sh-failed` |
| **C2** the ratchet reads `dashboard-unit-tests` from a canned output | line present, 397: `pass`; line absent: `unmeasured` ("extract matched nothing"); line says `none`: `unmeasured`; 396 against the floor 397: `fail`; another gate's line carrying 397: `unmeasured` |
| **C3** a suite that crashes before printing a count | exit 1 and `suite-count: demo none`: red in Test 18, `unmeasured` as a gate |

And the verification command Phase 1 will use for "each suite is started once" was tried on a two-gate manifest ([`shim_count.sh`](bl117-target4-plan-evidence/shim_count.sh), the `shim-count-output` section of `saved-outputs.txt`): a `python3` shim first on `PATH` logs
the suite started **2 times** when it is a gate of its own and also inside the shared command, and **1 time** when the count gate shares the command. That is a demonstration of the shim and of the memo, not of the real run.

## 4. Options

| | what | seconds off a gate run | `tests-sh-passed` | gates | where the nine suites' colour is carried | what is built | main risk |
|---|---|---:|---|---|---|---|---|
| **A. count at the source** (this plan) | Test 18 prints each suite's count; the nine gates read it from the shared `bash bin/tests.sh` run | 329 (30.8%), measured | unchanged; Test 67's new lines raise it (a tightening) | none added or removed; nine change `command` and `extract` | Test 18, as today | about 15 lines of shell, nine gate edits, one test | eleven gates share one run: a timeout reads eleven `unmeasured` (still red) |
| B. delete the nine lines from Test 18 (the profile's literal target 4) | the suites then run only as gates | the same | **falls by 9** (726 to 717): a loosening, plan-mode approval | needs nine `-failed` companions (same commands, no extra run) | **nowhere until the companions exist**: a count gate reads the number, never the exit code (`quality_ratchet.py:533-544`), so a red suite reads green | the deletion, nine gates, the approval | `bash bin/tests.sh` no longer covers shipped executables, which is the reason `bin/tests.sh:271-274` gives for the lines |
| C. a gate-mode flag (`bash bin/tests.sh --suites-are-gates`) | in the ratchet's run Test 18 skips the nine and asserts the wiring instead | the same | equal by construction in gate mode, with different meaning in each mode | nine `-failed` companions | the gates | the flag, the wiring assertions, nine gates | one suite with two modes: the number the gate reads is not the number a hand run reads |
| D. a recorded result (the profile's design) | Test 18 and the gates both call a helper that runs a suite or reads a fresh record keyed by the tree's content | the same | unchanged | none | Test 18 | a helper, a record format, a freshness key | a stale or wrong record reads green; the most code of the four |
| E. do nothing | | 0 | | | | | 329 s (30.8%) of every gate run stays |

**Why A.** It is the only option that adds no way to read green over a red suite, moves no floor, and changes no number a hand run reads. B and C each need nine new gates to carry what Test 18 carries today; D needs a freshness rule
that a reviewer must trust. A reuses a mechanism the ratchet already has, tests, and applies twice (`tests-sh-passed` with `-failed`, and the migration pair). **What would reopen B:** the operator wants `bash bin/tests.sh` to stop
running the suites at all (for example to make a hand run fast); that is a loosening and his call, and nine companion gates come with it.

## 5. Phases

Each phase is one session. Close out when it is done; do not start the next.

### Phase 1: count at the source, on fork `main` only

*Work, in this order.* (1) **Test 67 first, red.** The number is the next free one: `grep -o '^echo "== Test [0-9]*' bin/tests.sh | sed 's/.*Test //' | sort -n | tail -1` reads 66 at this head, and a plan's number goes stale (S479's plan said 65; S482 took it), so
the builder greps again. The assertions, each of which can go red (the builder writes down how many were red on the unchanged tree):
(a) `suite_run` exists in `bin/tests.sh` and returns its command's own exit status (stubs that exit 0, 1 and 3);
(b) it prints `  suite-count: <name> <N>` with N from the **first** `Ran N tests` line, and `none` when there is none (stubs: two `Ran` lines; no `Ran` line);
(c) every gate in `.quality-gates.json` whose `command` is `bash bin/tests.sh` and whose `extract` begins `suite-count: ` names one gate that a `suite_run` call in Test 18 prints, and every `suite_run` name has such a gate: nine pairs, both directions, so a rename on either side reds;
(d) the ratchet's own `measure_gate`, given a canned output, reads each of the nine as measured when its line is there and as `unmeasured` when it is not;
(e) Test 18 still holds its ten `pass` lines.
(2) **The change**, as `make_proto.py` makes it: `suite_run` above Test 18 and the nine `if` lines going through it (their `pass` and `fail` texts untouched); the nine gates' `command` and `extract`; and their `why` strings, which say where the count now comes from.
(3) **The floor**, in its own commit: `tests-sh-passed` rises by the assertions Test 67 adds, set *before* the run (a tightening needs no approval).
(4) `python3 starter-kit/quality_ratchet.py --precommit` on the staged manifest: 18 warnings, no refusal (as `saved-outputs.txt` shows for the prototype).

*DONE looks like:* (a) Test 67 fails on the unchanged tools, with the count of failing assertions written down, and passes on the changed ones;
(b) `bash bin/tests.sh` ends `N passed, 0 failed, 0 skipped` with N = 726 plus Test 67's assertions; Test 18 prints nine `suite-count:` lines whose numbers equal each suite's own `Ran N tests`;
(c) in the 27-gate run each of the nine suites is **started once** (a `python3` shim first on `PATH` logs each invocation whose argument is `tools/test_<suite>.py`: 1 each, against 2 each on the tree before);
(d) the 27 gates read 27/27 on the fix commit in a `--no-local` clone with hooks set and a commit-graph file, under the standard interpreter set **and** under the older set (`PATH=/usr/bin:/bin:/usr/sbin:/sbin`: bash 3.2.57, Python 3.9.6, Apple git 2.54.0), because `suite_run` is new shell and the maintainer's interpreters are the older set (S485 ran the shell suite under it: [`s485-shell-suite-under-older-interpreters-8750d2bf.txt`](pr99-maintainer-comment-2026-12-12-evidence/s485-shell-suite-under-older-interpreters-8750d2bf.txt));
(e) gate by gate, the 27 results equal the run on the tree before: the same status, and the same value for each of the nine counts;
(f) the three controls of section 3 are re-run against the real change and read as they do there;
(g) the wall seconds before and after are written next to section 3's, as a report and not as a gate.

*Verification commands:*
`bash bin/tests.sh > out.txt 2>&1 < /dev/null; tail -1 out.txt` (nohup, a done-file and a hard limit: it runs about 10 minutes);
`python3 starter-kit/quality_ratchet.py --run` in the clone (the whole suite; about 15 to 20 minutes), then compare `.quality-gates-results.json` with the earlier run's;
`python3 docs/planning/bl117-target4-plan-evidence/controls.py <clone>` for the controls.

*The surface.* A scratch clone on this Mac, Python 3.12.15, git 2.56.0, bash 5.2.37, and again under the older set. **It cannot enforce:** another operating system, CI, an adopter's or the maintainer's machine, or upstream's `bin/tests.sh` (a different file).
A green suite here says nothing about the maintainer's CI, which this plan does not touch.

*Files:* `bin/tests.sh` and `.quality-gates.json` (one commit), the floor in `.quality-gates.json` (its own commit), then `BACKLOG.md` and the ledgers. The five-file limit holds.
*Session boundary:* one session. STOP after the gates are green and the handoff is written.

### Phase 2: the upstream decision (not a build)

`upstream/main` carries the same duplication for five suites among its 12 gates (section 2). The change would be a pull request to `KJ5HST/methodology`, only on the operator's go-ahead and only after #99 is decided, because #99 changes
the trimmer suite and its floor and the two would touch the same gate blocks. It would also be a smaller win there (five of the nine suites, in a 12-gate run; not timed on upstream's tree), and no adopter receives `bin/tests.sh`. Recommended: **no send**; the gain is
this fork's own gate run. *DONE looks like:* the operator's decision recorded; if yes, a preview of the live text shown to him first. *Surface:* GitHub, read back after any write. This phase has no code of its own.

## 6. Decisions owed to the operator

1. **Is Phase 1 the next build session?** Recommended: yes. It takes about 5.5 minutes off an 18-minute gate run, changes no verdict, moves no floor, and of the remaining BL-117 targets it is the largest one that does not run gates concurrently (target 5, which is last and flaked before).
2. **Order against BL-117 target 3** (one `--selftest` run instead of five inside the ratchet's suite, 31.7 s per suite run). Recommended: target 4 first. After it the ratchet's suite runs once per gate run, so target 3's saving falls from about 63 s to about 32 s.
3. **Upstream timing.** Recommended: no send (Phase 2).

## 7. Limits

- **One whole run per side**, each good to about 6% (S470 put a gate's run-to-run spread at about 6% and the whole run's at 2.8%). The load average when each began is in section 3. S470 saw a first pass in a fresh clone read about 90 s slow once; the unpatched run went first here, so a first-run effect, if there is one, favours the prototype. The per-suite seconds of section 3.1 do not depend on the whole run: they are the suites run alone, once on each clone, and the two clones' nine-suite totals agree to 0.2% (329.4 s and 328.7 s).
- **The prototype is not a design.** It adds no Test 67, and it leaves the nine gates' `why` strings as they were. It closes the suites' standard input (`< /dev/null`), where Test 18 today lets them inherit the shell's; the ratchet's own gates inherit it too, and a suite that read inherited input would hang (S476's trimmer test did), so this is a hardening, but it is a difference and Phase 1 states it.
- **The suites ran in two environments before and run in one now.** Under `bash bin/tests.sh` they inherit `METHODOLOGY_REMOTE_CHECK=0` (`bin/tests.sh:12`); as gates they did not. The nine counts are equal in both (section 3), so no test that counts differently by environment was found; a suite added later could differ, and Test 67 (c) does not see that.
- **The older interpreter set was not run on the whole ratchet here**; Phase 1 does, because `suite_run` is new shell. Nothing was run on another operating system, CI, or the maintainer's machine.
- **Eleven gates now read one process.** A `bash bin/tests.sh` that is killed at its 3,600 s budget makes all eleven `unmeasured`. The run takes about 10 minutes (S486: 568 s), so the budget is about six times the run; S280's failure, a gate outliving its limit, was a 600 s default that a suite had outgrown, and the limit here is not that one.
- **The saving is the gate run's.** A hand-run `bash bin/tests.sh` takes what it took: it already ran the nine suites once.
