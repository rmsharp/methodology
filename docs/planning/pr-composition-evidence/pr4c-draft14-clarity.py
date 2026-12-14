#!/usr/bin/env python3
"""Second stage for the refreshed description of pull request 99: the clarity pass.

Usage: python3 pr4c-draft14-clarity.py <draft14-base.md> <draft14.md>

<draft14-base.md> is what `pr4c-draft14-build.py <draft13.md> <out>` writes. Every edit
below must match exactly once in its input, or the script stops and writes nothing: an edit
that matched twice, or not at all, would be a silent error in text a reader is told is checked.

Why the pass exists. A cold reader (a model that had seen nothing else) read the first
version of draft 14 once, in order, as the repository's maintainer would, and a human reader
had already said one point read backwards. The defects were of four kinds, each fixed here:
a heading that blamed the wrong thing, a function or label the reader could not have met,
an explanation that depended on a term defined later, and a sentence that carried three or
more facts. Nothing here changes a figure; where a figure was in question it was re-measured
first (the runner's token counts, the dashboard's read limit, the 15/18 count)."""
import sys

src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding="utf-8").read()
n_edits = 0


def sub(old, new):
    global t, n_edits
    c = t.count(old)
    if c != 1:
        sys.exit("EDIT MISSED (%d matches): %r" % (c, old[:90]))
    t = t.replace(old, new)
    n_edits += 1


def line(prefix, new):
    """Replace the one line that starts with `prefix`."""
    global t, n_edits
    ls = t.split("\n")
    hit = [i for i, l in enumerate(ls) if l.startswith(prefix)]
    if len(hit) != 1:
        sys.exit("LINE EDIT MISSED (%d matches): %r" % (len(hit), prefix))
    ls[hit[0]] = new
    t = "\n".join(ls)
    n_edits += 1


# ---- the opening: two kinds of number, told apart; #97 and 1.9.1 no longer run together
sub(r"""The numbered items I mention: #92 added the release notes for v4.2 (merged); #96, #98, #102, #103 and #104 are my other pull requests, which you merged on 2026-12-12; #67 was your issue about the dashboard's stale-copy warning, and #73 your pull request that fixed it; #97 is your issue about the trimmer exiting 3 in a shallow clone, for which you asked for a fix as its own pull request numbered 1.9.1. Names for commits: """,
    r"""The numbers with a `#` that I mention: #92 added the release notes for v4.2 (merged). #96, #98, #102, #103 and #104 are my other pull requests, which you merged on 2026-12-12. #67 was your issue about the dashboard's stale-copy warning, and #73 your pull request that fixed it. #97 is your issue about the trimmer exiting 3 in a shallow clone; you asked for its fix as a separate pull request, and the trimmer's version number 1.9.1 is kept free for it.

The commits I name: """)

# ---- what changed: which of the five depend on the tools; the replay as its own paragraph
sub(r"""Your comment of 2026-12-12 found five points where this branch fails under the tools macOS ships: `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0. They matter because those are the tools a Mac has when nothing is installed on top, and the ones you ran: a person who copies this framework into a project on a Mac meets them first, and on them five checks that pass on a newer bash and Python failed or could not finish. I reproduced each point and fixed it in a commit of its own (points 1 to 5 below).""",
    r"""Your comment of 2026-12-12 listed five points where this branch fails when run with the tools macOS ships: `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0. Those are the tools a Mac has when nothing is installed on top, and the ones you ran, so a person who copies this framework into a project on a Mac meets them first. Points 1 to 3 below are checks that pass on a newer bash and Python and failed or could not finish on these; points 4 and 5 are faults in what a migration does to a project. In my runs only points 1 to 3 made a gate fail, and no gate covers points 4 and 5. I reproduced each point and fixed it in a commit of its own.""")
sub(r"""42 commits, 33 of them the earlier series replayed and nine new. The replay stopped five times, in 11 hunks (`.quality-gates.json` 4, `starter-kit/methodology_trim.py` 4, `tools/test_methodology_trim.py` 2, `bin/tests.sh` 1); I read each hunk on both sides, so that merging this head into `main` needs no conflict resolution from you (`git merge-tree`: clean, exit 0).""",
    r"""42 commits, 33 of them the earlier series replayed and nine new.

The replay stopped five times, in 11 hunks: `.quality-gates.json` 4, `starter-kit/methodology_trim.py` 4, `tools/test_methodology_trim.py` 2 and `bin/tests.sh` 1. I read each hunk on both sides and chose the result, so that merging this head into `main` needs no conflict resolution from you (`git merge-tree` reports it clean, exit 0).""")

# ---- point 1
sub(r"""(The trouble is wider than the `\'` in your example: bash 3.2 can also alter a body with an odd number of backticks in double quotes while `bash -n` reports a clean parse, so a script can run as something other than what was written; Test 38 refuses every heredoc inside `$(...)`, so it covers that case too.)""",
    r"""(The trouble is wider than the `\'` in your example. Bash 3.2 can also change the body of such a heredoc when it has an odd number of backtick characters inside double quotes, even though `bash -n` reports a clean parse, so a script can run as something other than what was written. Test 38 refuses every heredoc inside `$(...)`, so it covers that case too.)""")

# ---- point 2: the mechanism, in the order it happens
sub(r"""It looks at the text of each line, cut out by the position Python's parser reports for each name. Before Python 3.12 the parser reports the position of the whole f-string for each piece of text inside one, so on 3.9 the scanner cut a line of `starter-kit/context_budget.py` (line 823 of the old head, the f-string `≈{r['tokens']:,} tok`) in the middle of the character `≈`, which takes three bytes, and stopped with a decoding error (exit 2).""",
    r"""To judge a line, it cuts out of the file's text the part that Python's parser says belongs to each node (a name, a string, a piece of an f-string), using the start and end columns the parser reports. Before Python 3.12 those columns are wrong inside an f-string: each literal piece is given the span of the whole f-string, and the names in its braces are shifted. So on 3.9 the scanner cut a line of `starter-kit/context_budget.py` (line 823 of the old head, the f-string `≈{r['tokens']:,} tok`) in the middle of the character `≈`, which takes three bytes in the file, and stopped with a decoding error (exit 2).""")
sub(r"""A piece inside an f-string is now read through the whole f-string, whose position is right on every version.""",
    r"""The fix reads anything inside an f-string through the whole f-string, whose span is right on every version.""")

# ---- point 3: what the warning does, said once, plainly
sub(r"""It adds a remedy (archive it with the trimmer) and the lower severity of a ledger the trimmer can archive only if the project's own copy of the trimmer is set up to archive that file. To find out, it reads that copy's `LEDGERS` table out of the file's text, never by running the file, because the dashboard does not run code from the projects it scans (the function is `_parse_trim_ledgers`, new in this branch). If it cannot read the file reliably, it answers "don't know" (`None`) and shows its ordinary warning.""",
    r"""Its warning names a remedy (archive the file with the trimmer) and takes the lower severity of a ledger the trimmer can archive only if the project's own copy of the trimmer is set up to archive that file; otherwise it names no remedy, because the trimmer as distributed has no setting for such a file. To find out, the dashboard reads the `LEDGERS` table of that copy as text, never by running the file, because it does not run code from the projects it scans (the function is `_parse_trim_ledgers`, new in this branch). If it cannot read the table reliably, it answers "don't know" (`None`) and shows its ordinary warning.""")

# ---- point 4: what a shard and its proof are; drop the unexplained L1/L2/L3; the template as its own sentence
sub(r"""it writes them to an archive file (a shard) and writes a proof script, frozen beside it, that shows nothing was lost;""",
    r"""it writes them to an archive file (a shard) and writes next to it a proof script, never edited afterwards, that shows nothing was lost;""")
sub(r"""Now a shard that the migration moved reads as the same shard and gets the verdict it had before the move, at each of the proof's three levels, L1, L2 and L3 (`REVERIFY_SHARD_MOVED`); a shard of the same name anywhere else is still refused.""",
    r"""Now `--reverify` accepts a shard that the migration moved as the same shard, says so in a line named `REVERIFY_SHARD_MOVED`, and gives the verdict it gave before the move; a shard of the same name anywhere else is still refused.""")
sub(r"""`7dc5659` regenerates the frozen proof template (`tools/fixtures/trim-verify-template-1.9.0.sh`) from your 1.9.0 trimmer, which is the regeneration you asked for: the tests compare the proofs the trimmer writes with that frozen copy, so that an unintended change in what a proof says is noticed, and the copy had been frozen at 1.8.2 while 1.9.0 rewords one comment, so the comparison failed.""",
    r"""A related fix in the same area: the trimmer's tests compare the proof script it writes with a saved copy of that script (`tools/fixtures/trim-verify-template-1.9.0.sh`), so that an unintended change in what a proof says is noticed. The saved copy was from 1.8.2, and your 1.9.0 rewords one comment in the proof, so that comparison failed. `7dc5659` regenerates the copy from your 1.9.0 trimmer, as your comment asked.""")

# ---- point 5
sub(r"""Your `close_out_report.py` (1.1.1, from #96) reaches this branch through the rebase, and""",
    r"""`close_out_report.py` (1.1.1) was added by #96, which you merged, and reaches this branch through the rebase;""")
sub(r"""(a site is a line that names a framework file by its root path without an acknowledging comment; it read your three)""",
    r"""(a site is a line that names a framework file by its root path without a same-line comment saying that is on purpose; against `main`'s copy of this tool it finds three)""")

# ---- the two closing commits
sub(r"""`a90490c` is about time. The ratchet in this branch (1.5.0, `7143b89`, described under "What the commits contain") gives each gate a time budget, 600 s unless the gate sets `timeout_seconds`, and a gate that outlives its budget reads `unmeasured`: neither pass nor fail. Under macOS's bash 3.2 and Python 3.9 the whole shell suite takes 664 s at a moderate load (309 tests, all passing), so under those tools the two gates that count its passes and failures, `tests-sh-passed` and `tests-sh-failed`, read `unmeasured` and the whole ratchet read 16/18: the suite had passed, and the ratchet could not say so. A session on such a machine would have had to repair that or name the two gates in its close-out receipt, which is the rule `d0b0244` adds. The commit gives those two gates, which share one run of `bin/tests.sh`, a `timeout_seconds` of 3600, as the two migration-suite gates already have. The cost is the other edge: a suite that hangs now holds a run for up to an hour before it reads `unmeasured`.""",
    r"""`a90490c` is about time. This branch has 18 gates (`main` has 12), and the ratchet it carries (1.5.0, `7143b89`, described under "What the commits contain") gives each gate a time budget, 600 s unless the gate sets `timeout_seconds`; a gate that outlives its budget reads `unmeasured`, which is neither pass nor fail. Under macOS's bash 3.2 and Python 3.9 the whole shell suite takes 664 s at a moderate load (309 tests, all passing). So under those tools the two gates that count its passes and failures, `tests-sh-passed` and `tests-sh-failed`, read `unmeasured`, and the ratchet read 16/18: sixteen of its 18 gates passed and the other two had no verdict, because the suite had passed and the ratchet could not say so. A session on such a machine would have had to repair that or name the two gates in its close-out receipt (the rule `d0b0244` adds, described under "What the commits contain"). The commit gives those two gates, which share one run of `bin/tests.sh`, a `timeout_seconds` of 3600, as the two gates that run the migration suite already have (see "What the change does"). The cost: a suite that hangs now holds a run for up to an hour before it reads `unmeasured`.""")
sub(r"""**The result on your interpreters.** The whole ratchet on `a90490c` reads 18/18, 0 fail, 0 unmeasured, and the shell suite alone 309 passed, 0 failed, 0 skipped: on macOS's own tools every declared gate has a verdict and holds, and the suite that shows this branch breaks nothing can run to the end and be counted. On the standard set (bash 5.2.37, Python 3.12.15) the same (the table under "Evidence"). You counted 15/18 on the old head. Before the budget commit the same count read 16/18 on this branch, with no gate failing and the two shell-suite gates unmeasured; the budget gives those two a verdict.""",
    r"""**The result on your interpreters.** The whole ratchet on `a90490c` reads 18/18 (all 18 gates pass, none fails, none is unmeasured), and the shell suite alone 309 passed, 0 failed, 0 skipped: on macOS's own tools every declared gate has a verdict and holds, and the suite that shows this branch breaks nothing runs to the end and is counted. With a newer bash (5.2.37) and Python (3.12.15) the result is the same (the table under "Evidence"). You counted 15/18 on the old head. I did not reproduce that count: I ran the gate commands one by one, and every gate that failed for me traced to points 1 to 3 above. Before the time-budget commit the ratchet read 16/18 on this branch, with no gate failing and the two shell-suite gates unmeasured; the time budget gives those two a verdict.""")

# ---- the settled items
sub(r"""every dashboard change in item 2 stays, and so do the optional commits;""",
    r"""every dashboard change in item 2 stays, and so do the commits that are not about the directory (the earlier work in `518ac08` and `7143b89`, and the ten commits in item 4 that remove fork-only references);""")
sub(r"""*It costs projects,* even one that never moves: it receives 19 changed files at its next `bin/sync`, which is a larger change to review than that sync would otherwise be; reads two framework files that are 244 bytes larger (see "What it costs to use"); and finds its framework documents naming one another by bare name (28 fewer lines name `docs/methodology/`, so a reader is not told a path that may be wrong for their project), with a new paragraph, the third of `SESSION_RUNNER.md`, saying where to look.""",
    r"""*It costs projects,* even one that never moves. Its next `bin/sync` brings 19 changed files, a larger change to review than that sync would otherwise be. The two framework files it must read whole are 244 bytes larger (see "What it costs to use"). And its framework documents name one another by bare file name where they named `docs/methodology/` paths (28 fewer lines name that directory), so a reader is not told a path that may be wrong for their project; a new third paragraph of `SESSION_RUNNER.md` says where to look.""")
sub(r"""most of them do not reach a project (see "Size").""",
    r"""most of those lines do not reach a project (see "Size").""")
sub(r"""and one made on a side branch is reported at the merge that carried it in.""",
    r"""and a loosening made on a side branch is reported at the merge that carried it in.""")
sub(r"""It skips a target that git tracks, or a brand-new file the project's `.gitignore` does not cover, unless `--force` is given. This bounds the damage of a stale-copy warning that is followed literally:""",
    r"""It skips a target that git already tracks, and a brand-new file that the project's `.gitignore` does not cover, unless `--force` is given, so a sync does not change a file the project tracks or add one it has not chosen to ignore. That limits the harm when the stale-copy warning is followed literally:""")
sub(r"""because it would otherwise write a third copy of the dashboard at this repository's root.""",
    r"""because it would otherwise write a third copy of the dashboard (this repository already has two, in `starter-kit/` and `tools/`) at this repository's root.""")
line("   - (d) Five new risk rows",
     r"""   - (d) Five new rows in the dashboard's list of risks, all for the same failure. A session is told to read some files whole, and the agent's read tool refuses a file past 256 KiB and cuts one short past 25,000 tokens (it prints a notice that it cut), so the session would work from a partial record, or none. The dashboard converts the token limit to bytes at 2.27 bytes per token, the lowest ratio I measured, so that a file is flagged before it could be cut; that gives 56,750 B. Two rows are for a file past those limits (one for each). Two are for the files a session is told to read whole, the ledgers (`CHANGELOG.md`, `HANDOFFS.md`) and the session notes and backlogs, when one is past 56,750 B (with a lower severity if the project's own trimmer can archive it). One repeats the trimmer's own size trigger (192 KiB), so that the dashboard says a ledger is within 64 KiB of the 256 KiB point, where a read returns nothing at all, before that point is reached. The runner's own measured ratio, 2.81 bytes per token, is a different figure for a different file. The thresholds are my choices.""")

# ---- the order and the smaller choices
sub(r"""the paragraph this branch adds had put the runner 11.5 tokens over, and the cut leaves it 23.5 under (`FRAMEWORK_APPARATUS.md` already carries the same command). The same commit also re-records the runner's bytes-per-token ratio in `.context-budget.json`, as the note in that file asks when the file changes, which lets the runner grow 43 B more before the budget tool reports it over.""",
    r"""the paragraph this branch adds had put the runner 11.5 tokens over its ceiling of 18,900, and the cut leaves it 23.5 under (`FRAMEWORK_APPARATUS.md` already carries the same command). Those two counts are measured, by reading the file twice over in the agent's read tool, which prints a whole-file token count; they are not estimated from an average ratio, and the 84 B cut removed 35 tokens. The same commit also re-records, in `.context-budget.json`, the runner's bytes-per-token ratio that the budget tool uses to estimate its tokens, as the note in that file asks when the file changes; this lets the runner grow 43 B more before the tool reports it over.""")
sub(r"""(an R085 one in my test)""", r"""(one scored 85% similar in my test)""")

# ---- what the change does: the old layout is called old, once and the same way everywhere
sub(r"""`bin/sync` writes a project that keeps the current layout (called `legacy` in the tools' `--layout` options) the same paths it writes today (measured below), so a project that does nothing sees no difference in where files land.""",
    r"""`bin/sync` writes a project that keeps the old layout (the one in use today; the tools' `--layout` options call it `legacy`) the same paths it writes today (measured below), so a project that does nothing sees no difference in where files land.""")
sub(r"""and gives an empty project the current layout);""", r"""and gives an empty project the old layout);""")
sub(r"""`tools/layout_resolver.py` is a short block of code that decides a project's layout from where an anchor file sits. The default anchor is `SESSION_RUNNER.md`: at the root, the current layout; under `methodology/`, the new one; in both places, the tool refuses and names both. A tool that reads a ledger anchors on that ledger instead, and the ratchet and the budget tool on their configuration file, so a project that moved only the framework's files (`--tier 1`, below) is read correctly. For a file other than the anchor that exists in both places (for example a project's own product `CHANGELOG.md`), the tool reads the copy under `methodology/` as the framework's and leaves the other alone, but only when the runner is under `methodology/` and not at the root; otherwise it refuses. The block is copied into 11 tools and into the dashboard's identical copy, because the four tools a project receives (`methodology_dashboard.py`, `methodology_trim.py`, `context_budget.py`, `quality_ratchet.py`) are single files that import only the standard library; the seven tools that `bin/sync` does not distribute (the six in `bin/`, and `close_out_report.py`, which a project copies by hand) carry the same block, so one test covers all 12.""",
    r"""`tools/layout_resolver.py` is a short block of code that decides a project's layout from where an anchor file sits. The default anchor is `SESSION_RUNNER.md`: at the root means the old layout, under `methodology/` the new one, and in both places the tool refuses and names both. A tool that reads a ledger uses that ledger as its anchor, and the ratchet and the budget tool use their configuration file. That matters for a project that moved only the framework's files (`--tier 1`, below): its ledger and configuration files are still at the root while its runner is under `methodology/`, so the runner's place alone would send those tools to the wrong place. When a file other than the anchor exists in both places (for example a project's own product `CHANGELOG.md`), the tool treats the copy under `methodology/` as the framework's and leaves the other alone, but only when the runner is under `methodology/` and not at the root; otherwise it refuses. The block is copied into 12 files: 11 tools and the dashboard's identical copy in `tools/`. Four of the tools are the ones a project receives (`methodology_dashboard.py`, `methodology_trim.py`, `context_budget.py`, `quality_ratchet.py`); each is a single file that imports only the standard library, so each carries its own copy. The other seven are not distributed by `bin/sync` (six in `bin/`, and `close_out_report.py`, which a project copies by hand) and carry the same block, so one test covers all 12.""")
sub(r"""is not current with what `bin/sync` would write;""",
    r"""has framework files that differ from what `bin/sync` would write now (`bin/status` does not read it as `current`);""")
sub(r"""in anchored `.gitignore` entries and in""", r"""in the `.gitignore` entries anchored to the root (those that start with `/`) and in""")
sub(r"""so that `git log --follow` still reaches the history; a ledger too small for that fails (a project with a very short ledger must add entries first), and the apply is rolled back (exit 3),""",
    r"""so that `git log --follow` still reaches the history. The path rewrites and the ledger entry the move adds are a large share of a short ledger, so a short ledger falls under 90% and fails (a project with a very short ledger must add entries first), and the apply is rolled back (exit 3),""")

# ---- what the commits contain
sub(r"""Of commits 22 to 33, ten drop references that only my fork can resolve (item 4 under "What your answers settled"); `2c18a36` corrects four stale statements in comments and gate reasons, and `2397f9a` restores the two tests named in item 2 (e) under "What your answers settled" and raises their gate's floor by two (neither changes a code path). Commits 34 to 42 are the changes listed under "What changed since your review".""",
    r"""Number the branch's 42 commits from the oldest. Of commits 22 to 33, ten drop references that only my fork can resolve (item 4 under "What your answers settled"); `2c18a36` corrects four stale statements in comments and gate reasons, and `2397f9a` restores the two other tests of `TestCliRemedyProportionality` (item 2 (e) under "What your answers settled") and raises their gate's floor by two (neither changes a code path). Commits 34 to 42 are the changes listed under "What changed since your review".""")
sub(r"""In `bin/tests.sh`: three blocks changed so that `cmd | grep -q` under `pipefail` cannot report a match as a failure (`grep -q` exits at the first match, the command feeding it can then die of SIGPIPE, and `pipefail` reads that as a failed pipeline, so a test could fail on a correct result, depending on timing), a lint for that pattern, a `skip` helper (a check that could not be built is counted and named in the summary instead of passing) and an executable-bit check derived from the manifest (it covers every tool the manifest says is executable, not one named tool).""",
    r"""In `bin/tests.sh` it makes four changes. First, three blocks are changed so that `cmd | grep -q` under `pipefail` cannot report a match as a failure (`grep -q` exits at the first match, the command feeding it can then die of SIGPIPE, and `pipefail` reads that as a failed pipeline, so a test could fail on a correct result, depending on timing). Second, a lint for that pattern. Third, a `skip` helper (a check that could not be built is counted and named in the summary instead of passing). Fourth, an executable-bit check derived from the manifest (it covers every tool the manifest says is executable, not one named tool).""")
sub(r"""is reported `unmeasured` (its result could not be determined), not as exit code 127 (command not found), so a slow gate is told apart from a missing one, and its whole process group is stopped.""",
    r"""is reported `unmeasured` (its result could not be determined), which is a different reading from exit code 127 (command not found), so a slow gate is told apart from a missing one, and the command's whole process group is stopped.""")
sub(r"""It does not depend on the layout, but it is built on the ratchet's layout commit `12b7447`.""",
    r"""Its change does not concern the layout, but it comes after the ratchet's layout commit `12b7447` in the series and is built on it.""")
sub(r"""Its check is in my version of `bin/check-handoff`, which is not carried, so the rule is prose only.""",
    r"""A check for the rule exists in my fork's version of `bin/check-handoff`, which this branch does not include, so here the rule is prose only.""")
sub(r"""and some of them compare against a frozen copy of the proof template 1.9.0 writes (`tools/fixtures/trim-verify-template-1.9.0.sh`, 485 lines).""",
    r"""and some of them compare against a saved copy of the proof script 1.9.0 writes (`tools/fixtures/trim-verify-template-1.9.0.sh`, 485 lines).""")
sub(r"""a three-way merge of your copy with mine, from the copy my work began with (`c8b9ddd`), conflicts in 17 places in each of its two copies (`pr4-mergefile.sh`, with my fork's `main` as of `e7b389f`).""",
    r"""merging your copy and mine, with the copy my work began from (`c8b9ddd`) as the common ancestor, conflicts in 17 places in each of the dashboard's two copies (`pr4-mergefile.sh`, with my fork's `main` as of `e7b389f`).""")
sub(r"""conflicted in 4 places there and 2 in its tests, each read on both sides.""",
    r"""conflicted in 4 places there and 2 in its tests (the same hunks counted under "What changed since your review"), each read on both sides.""")

# ---- what a project sees
sub(r"""**A project that keeps the current layout gets the same paths.**""", r"""**A project that keeps the old layout gets the same paths.**""")
sub(r"""With its 7 seeds edited and its framework files at upstream's tip, upstream's `bin/sync` writes 0 paths;""",
    r"""With a test project whose 7 seeds are edited and whose framework files are at upstream's tip, upstream's `bin/sync` writes 0 paths;""")
sub(r"""A refusal is `bin/sync` protecting a file a project has edited, and it refuses when a file matches no version in the history it reads.""",
    r"""A refusal is `bin/sync` protecting a file it takes to be an edit: it refuses when a file matches no version of itself in the git history of the checkout it syncs from.""")
sub(r"""(it keeps a `SESSION_NOTES.md` ledger spec in its copy of version 1.8.1)""",
    r"""(it has a `SESSION_NOTES.md` ledger entry in its own copy of the trimmer, version 1.8.1)""")

# ---- the evidence table: the long cell becomes a short cell and a sentence under the table
sub(r"""0 refusals over 42 commits; gates 12 to 18; of upstream's 12 gates six have a higher threshold, net (`tests-sh-passed` 264 to 309, `dashboard-unit-tests` 229 to 397, `context-budget-unit-tests` 190 to 205, `trimmer-unit-tests` 280 to 320, `ratchet-unit-tests` 45 to 120, `close-out-report-unit-tests` 89 to 103) and six gates are new; 2 warnings, both the `timeout_seconds` change of `a90490c` |""",
    r"""0 refusals over 42 commits; 12 gates become 18; 6 of upstream's 12 gates end with a higher threshold and 6 gates are new (both listed below the table); 2 warnings, both the `timeout_seconds` change of `a90490c` |""")
sub(r"""I ran the suite and the gates at points through the series,""",
    r"""The six thresholds higher than upstream's, net, are `tests-sh-passed` 264 to 309, `dashboard-unit-tests` 229 to 397, `context-budget-unit-tests` 190 to 205, `trimmer-unit-tests` 280 to 320, `ratchet-unit-tests` 45 to 120 and `close-out-report-unit-tests` 89 to 103. The six new gates are `layout-unit-tests` (80), `checker-layout-unit-tests` (11), `sync-layout-unit-tests` (82), `migrate-layout-unit-tests` (282), `migrate-layout-unit-tests-failed` (0) and `layout-literals` (0 sites).

I ran the suite and the gates at points through the series,""")
sub(r"""**The route a project takes alone from GitHub:**""", r"""**A project that syncs straight from GitHub:**""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
