#!/usr/bin/env python3
"""Third stage for the refreshed description of pull request 99: the second clarity pass.

Usage, the three stages in order:
  python3 pr4c-draft14-build.py   pr4c-draft13.md   base.md
  python3 pr4c-draft14-clarity.py base.md           clear.md
  python3 pr4c-draft14-clarity2.py clear.md         pr4c-draft14.md

Every edit must match exactly once in its input or the script stops and writes nothing.

Why it exists. A second cold reader, given only the file after the first clarity pass, found
passages that were still wrong, some of them made by the first pass: a sentence that said no
gate covered points 4 and 5 while later text raised the thresholds those points' tests hold;
"the time budget gives those two a verdict", which reads backwards (the 600 s budget took the
verdict away; the longer one gives it back); a missing step in the f-string explanation (the
columns are BYTE offsets, the scanner slices bytes and decodes, so a wrong column inside the
three bytes of the character gives text that does not decode); "the current trimmer" (1.9.0 or
the branch's 1.10.0); the saved proof copy "failed" without saying on which head; and several
terms used before their definition (`--tier 1`, the migration suite, the layout code). Facts
checked before editing, none changed: the scanner's `_segment` slices bytes at ast offsets; the
dashboard's history walk reads the ratchet's gate file (`gate_manifest_rels`); upstream's
`TestCliRemedyProportionality` has three tests, the series dropped all three with the class and
`2397f9a` restores two; on the old head no gate ran a check for points 4 and 5, and every gate
that failed there traced to points 1 to 3 (point 2 behind three of them)."""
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
    global t, n_edits
    ls = t.split("\n")
    hit = [i for i, l in enumerate(ls) if l.startswith(prefix)]
    if len(hit) != 1:
        sys.exit("LINE EDIT MISSED (%d matches): %r" % (len(hit), prefix))
    ls[hit[0]] = new
    t = "\n".join(ls)
    n_edits += 1


# ---- the opening: which gates failed on the old head, and why no gate covered 4 and 5
sub(r"""In my runs only points 1 to 3 made a gate fail, and no gate covers points 4 and 5.""",
    r"""On the old head only points 1 to 3 made a gate fail, because no gate checked points 4 and 5; this branch adds tests for both.""")

# ---- point 1: the heredoc, its test, and what bash does, in separate sentences
sub(r"""Bash 3.2 reads the body of a heredoc written inside `$(...)` as shell text, so the one at your line 1669 (Test 36's mutation script, which edits a copy of a file on purpose to show that the test fails when it should; its body holds `\'`) did not parse (`bash -n` exits 2).""",
    r"""Bash 3.2 reads the body of a heredoc (text a script feeds to a command) written inside `$(...)` as shell text. The heredoc at your line 1669 is in Test 36, which edits a copy of a file on purpose to show that the test fails when it should; the heredoc holds the editing script, and its body contains `\'`, which bash 3.2 could not parse (`bash -n` exits 2).""")

# ---- point 2: the missing step between a wrong column and a decoding error
sub(r"""using the start and end columns the parser reports. Before Python 3.12 those columns are wrong inside an f-string:""",
    r"""using the start and end columns the parser reports. The columns are counted in bytes, and the scanner cuts the line's bytes at them and decodes the piece as text. Before Python 3.12 the columns are wrong inside an f-string:""")
sub(r"""which takes three bytes in the file, and stopped with a decoding error (exit 2).""",
    r"""which takes three bytes in the file; the piece it cut was not valid text, and it stopped with a decoding error (exit 2).""")

# ---- point 3: what the warning is, what a project can change, what the test proves on each Python
line("3. **The dashboard's unit tests",
     r"""3. **The dashboard's unit tests, `dfc1f60`: one test expected the wrong answer under Python 3.9.** The dashboard warns a project's owner when a file a session must read whole, such as `SESSION_NOTES.md`, is too big to read in one go. Normally that warning names no remedy, because the trimmer as distributed has no setting for such a file. A project can add the file to the `LEDGERS` table in its own copy of the trimmer; when it has, the warning names the remedy (run the trimmer on it) and takes the lower severity used for a ledger the trimmer can archive. To find out, the dashboard reads that table as text, never by running the file, because it does not run code from the projects it scans (the function is `_parse_trim_ledgers`, new in this branch). If it cannot read the table reliably, it answers "don't know" (`None`) and shows the normal warning with no remedy. One test gives it a trimmer file that sets up `SESSION_NOTES.md` and then a line nested 100,000 levels deep (`X = not not not ... 1`), to prove that a file Python cannot parse neither crashes the dashboard nor makes it guess. What Python can parse depends on its version. Python 3.12 cannot parse that line, so the dashboard answers "don't know", which is correct. Python 3.9, which macOS ships, can parse it, so the dashboard reads the table through the long line and answers `['SESSION_NOTES.md']`, which is also correct. The mistake was in the test: it required "don't know" on every Python, so under 3.9 it reported a failure although the dashboard had answered correctly, and the `dashboard-unit-tests` gate failed with it. The test now accepts either of those two answers (so on 3.9 it checks that the table is read correctly, and on 3.12 that the dashboard gives up safely) and still fails on an exception or any other answer. The dashboard itself was not wrong and is unchanged.""")

# ---- point 4
sub(r"""every shard written by the current trimmer read exit 3, `REVERIFY_SHARD_MISMATCH`, though nothing was wrong with it.""",
    r"""every shard written by your 1.9.0 trimmer gave exit 3, `REVERIFY_SHARD_MISMATCH`, though nothing was wrong with it.""")
sub(r"""The saved copy was from 1.8.2, and your 1.9.0 rewords one comment in the proof, so that comparison failed. `7dc5659` regenerates the copy from your 1.9.0 trimmer, as your comment asked.""",
    r"""The saved copy was of the proof 1.8.2 writes, and your 1.9.0 rewords one comment in it, so once the branch was rebased onto your trimmer the comparison failed. `7dc5659` regenerates the copy from your 1.9.0 trimmer (as your comment asked) and renames it for that version.""")

# ---- point 5
sub(r"""A test copies it into a project migrated by the real `--apply`,""",
    r"""A test (`c6faa4b`) copies it into a project migrated by the real `--apply`,""")
sub(r"""its ledger is found through the layout block the other tools carry (the shared layout code described under "What the change does"), with 14 new tests.""",
    r"""its ledger is found by the same layout code the other tools carry (described under "What the change does"), with 14 new tests.""")
sub(r"""against `main`'s copy of this tool it finds three)""",
    r"""run on `main`'s copy of `close_out_report.py` it finds three)""")

# ---- the two closing commits
sub(r"""left at the old counts (the trimmer's 280, say)""", r"""left at its earlier value (the trimmer's 280, say)""")
line("`a90490c` is about time.",
     r"""`a90490c` is about time. This branch has 18 gates (`main` has 12). The ratchet it carries (1.5.0, `7143b89`, described under "What the commits contain") gives each gate a time budget, 600 s unless the gate sets `timeout_seconds`, and a gate that outlives its budget reads `unmeasured`, which is neither pass nor fail. Under macOS's bash 3.2 and Python 3.9 the whole shell suite takes 664 s at a moderate load (309 tests, all passing), which is past 600 s. Two gates count that suite's passes and failures, `tests-sh-passed` and `tests-sh-failed`, so under those tools both read `unmeasured` and the ratchet read 16/18: sixteen gates passed, and the suite had passed too, but the ratchet could not say so. A session on such a machine would have had to repair those two gates (for example by giving them more time) or name them in its close-out receipt, which is the rule `d0b0244` adds (described under "What the commits contain"). The commit gives those two gates, which share one run of `bin/tests.sh`, a `timeout_seconds` of 3600, as the two gates that run the migration tool's own test suite already have (the tool is described under "What the change does"). The cost: a suite that hangs now holds a run for up to an hour before it reads `unmeasured`. The commit stands alone and can be dropped (a longer `timeout_seconds` is not a loosened threshold, so the ratchet reports it as a warning, not a refusal); dropping it returns the 16/18.""")
sub(r"""I did not reproduce that count: I ran the gate commands one by one, and every gate that failed for me traced to points 1 to 3 above. Before the time-budget commit the ratchet read 16/18 on this branch, with no gate failing and the two shell-suite gates unmeasured; the time budget gives those two a verdict.""",
    r"""I did not run the whole ratchet on the old head under those tools, so I have no count of my own to set beside it. I ran the gates' commands one by one, and every failure traced to points 1 to 3 above: point 1 stops the shell suite, point 2 is behind three gates (`layout-literals`, `layout-unit-tests` and `sync-layout-unit-tests`), and point 3 behind `dashboard-unit-tests`. Before the time-budget commit the ratchet read 16/18 on this branch, with no gate failing and the two shell-suite gates unmeasured; the longer time budget lets those two finish and gives them a verdict.""")

# ---- item 2: the dashboard
sub(r"""These come with the earlier work in `518ac08`, and they are policy, not fixes; you said they stay. The other dashboard changes in `518ac08` (2.11.3 to 2.21.0) are not itemised here, except one that changes what it reports about your ratchet: since 2.21.0 it walks the gate manifest's history with `git log --first-parent`,""",
    r"""These come with the earlier work in `518ac08`, which takes the dashboard from your 2.11.3 to 2.21.0 (both copies). They are policy, not fixes, and you said they stay. Items (a) to (e) below are the ones that matter to a project or to your tests; the other changes in that range are not itemised, except one that changes what the dashboard reports about your ratchet: since 2.21.0 it walks the history of the ratchet's gate file, `.quality-gates.json`, with `git log --first-parent`,""")
sub(r"""It skips a target that git already tracks, and a brand-new file that the project's `.gitignore` does not cover, unless `--force` is given, so a sync does not change a file the project tracks or add one it has not chosen to ignore. That limits the harm when the stale-copy warning is followed literally: #67 found that the old warning advised""",
    r"""It skips a target that git already tracks, and it skips a brand-new file that the project's `.gitignore` does not cover; `--force` writes them anyway. So a sync does not change a file the project tracks or add one it has not chosen to ignore. That limits the harm when the stale-copy warning is followed literally: #67 found that the warning as it was before #73 advised""")
sub(r"""`"methodology"` is no longer in `EXCLUDE_DIRS`, so a run of the dashboard""",
    r"""The dashboard's list of directory names to skip, `EXCLUDE_DIRS`, no longer contains `"methodology"` (the name of this repository's own directory, not the `methodology/` folder this pull request adds to projects), so a run of the dashboard""")
sub(r"""Two rows are for a file past those limits (one for each). Two are for the files a session is told to read whole, the ledgers (`CHANGELOG.md`, `HANDOFFS.md`) and the session notes and backlogs, when one is past 56,750 B (with a lower severity if the project's own trimmer can archive it).""",
    r"""Two rows are for a file past those limits, one row for each limit. Two rows are for the files a session is told to read whole, when one is past 56,750 B: one for the ledgers (`CHANGELOG.md`, `HANDOFFS.md`), and one for the session notes and the backlogs, whose severity is lower if the project's own trimmer is set up to archive the file (point 3 above).""")
sub(r"""The other two tests of `TestCliRemedyProportionality` assert behaviour this branch keeps and are restored as you wrote them (`2397f9a`).""",
    r"""Your `TestCliRemedyProportionality` has three tests, and the series dropped all three with the class; the first is the one named above, and `2397f9a` restores the other two, which assert behaviour this branch keeps, as you wrote them.""")

# ---- the runner's token counts: how they were measured, said once
sub(r"""Those two counts are measured, by reading the file twice over in the agent's read tool, which prints a whole-file token count; they are not estimated from an average ratio, and the 84 B cut removed 35 tokens. The same commit also re-records, in `.context-budget.json`, the runner's bytes-per-token ratio that the budget tool uses to estimate its tokens, as the note in that file asks when the file changes; this lets the runner grow 43 B more before the tool reports it over.""",
    r"""Those two counts are measured, not estimated from an average ratio: the runner was read twice over in the agent's read tool, which then prints a token count for the whole input, and half of that is the runner's count. The 84 B cut removed 35 tokens. The same commit also re-records, in `.context-budget.json`, the runner's bytes-per-token ratio, which the budget tool uses to estimate the runner's tokens, as the note in `.context-budget.json` asks when the runner changes; this lets the runner grow 43 B more before the tool reports it over.""")

# ---- what the change does
sub(r"""That matters for a project that moved only the framework's files (`--tier 1`, below): its ledger and configuration files are still at the root while its runner is under `methodology/`, so the runner's place alone would send those tools to the wrong place. When a file other than the anchor exists in both places (for example a project's own product `CHANGELOG.md`), the tool treats the copy under `methodology/` as the framework's and leaves the other alone, but only when the runner is under `methodology/` and not at the root; otherwise it refuses.""",
    r"""That matters for a project that moved only the framework's own files (`bin/migrate-layout --tier 1`, described below, which leaves the project's ledgers and configuration files at the root): its runner is under `methodology/` while its ledger and configuration files are still at the root, so the runner's place alone would send those tools to the wrong place. A file other than the anchor can also exist in both places, for example a project's own product `CHANGELOG.md` at the root beside the framework's ledger of the same name under `methodology/`. If the runner is under `methodology/` and not at the root, the tool treats the copy under `methodology/` as the framework's and leaves the other alone; otherwise it refuses.""")
sub(r"""so that a move which cannot be done cleanly never leaves a project half-moved: a tree that is not a git repository with a commit;""",
    r"""so that a move which cannot be done cleanly never leaves a project half-moved. It refuses a tree that is not a git repository with a commit;""")

# ---- evidence
sub(r"""the 36 that became plain names under item 1 are the difference)""",
    r"""the 36 that became plain names, under item 1 of "What your answers settled", are the difference)""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 2: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
