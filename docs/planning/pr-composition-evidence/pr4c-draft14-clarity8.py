#!/usr/bin/env python3
"""Ninth stage for the refreshed description of pull request 99: the sixth cold read's findings.

Usage, after the eight stages before it:
  python3 pr4c-draft14-clarity8.py pr4c-draft14.md  pr4c-draft14.md.new

Every edit must match exactly once or the script stops and writes nothing.

Why it exists. The sixth cold read (a fresh reader, given the text after my own proofreading) found 20 passages and
said it could act on the text without asking the author anything. Each finding was checked against the repository
before an edit; this script applies the ones that do not depend on a measurement still running (the wording about
the old head's whole-ratchet count is `pr4c-draft14-clarity9.py`). What the checks found:
 - 1: the intro said everything under `methodology/` is "what to leave alone"; the seven seeds and what the tools
   generate are the project's to edit. The seven names are `bin/_manifest.py`'s SEED rows.
 - 2, 3, 4: Test 38's blind spot is now stated as a consequence; its check runs `/bin/bash`, which is bash 3.2.57
   on my Mac whichever tools come first on the path (so "0 skipped" holds for both sets), and a skip elsewhere; its
   two controls (dirty and clean) are named where they are first described.
 - 5: the four new scanner tests are in `tools/test_layout_resolver.py`; with the old head's scanner three fail under
   macOS's tools (one by error) and one fails under the standard tools; all pass with this head's
   (`pr4c-why-effective-4.sh`).
 - 6, 7, 8: "site" and "acknowledged" are defined where first used; five tests hold point 4, not four; the six
   thresholds `8750d2b` raised and the six that end higher than `main`'s are different sets (four gates are in both).
 - 9: `Ran N tests` counts a skipped test; `main` counts its unit-test gates the same way (5 gates carry the pattern).
 - 11: the other dashboard changes are `518ac08`'s remaining dashboard lines (1,563 changed lines in each copy, 3,360
   in the tests); there is no version history in the dashboard to itemise from, so the text says what is not itemised
   and what holds it.
 - 12: the seven names are `methodology_dashboard.py`, `methodology_trim.py`, `context_budget.py`,
   `quality_ratchet.py`, `.context-budget.json`, `.quality-gates.json` and `.gitattributes`.
 - 13: the "four answers" are the first paragraph and the "two smaller points" the last paragraph of the
   maintainer's comment of 2026-12-12 (read with `gh api`; the two points are the 90% floor with no warning in the
   dry run, and 6 front-matter links in the ledgers).
 - 14: the three seed-source files add 7 lines and remove 4 (`pr4c-distribution-output.txt`): 2,564 + 7 + 16,338 =
   18,909 and 528 + 4 + 576 = 1,108.
 - 15: only the dashboard was timed (`pr4c-cost-output.txt`); the text said three programs.
 - 16: `--layout` takes legacy, new or auto; an empty project gets the old layout because this pull request makes the
   new layout possible and does not make it the default (the plan treats flipping the default as a later, separate
   step).
 - 17: the rebase had no dashboard hunk because the dashboard on `main` is identical to the one at the branch's base
   (the diff from the merge-base to `main` is empty for both copies); the 17 conflicts come from a separate trial
   merge of my fork's history.
 - 18: the 30 paths and the 22 differing paths are printed by `pr4-fixture.sh`.
 - 19: `bin/sync` prints the file names and "would be overwritten" and does not say what the edit was; it never said
   it would drop it "without saying so".
 - 20: the controls for points 1 to 3 were run under macOS's tools only, and for points 4 and 5 under the standard
   tools only. `pr4c-why-effective-4.sh` runs the rest: old `tests.sh` parses under bash 5, the old dashboard test
   class passes under Python 3.12, and the controls for points 4 and 5 fail under macOS's tools too."""
import sys

src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding="utf-8").read()
n_edits = 0


def sub(old, new, count=1):
    global t, n_edits
    c = t.count(old)
    if c != count:
        sys.exit("EDIT MISSED (%d matches, wanted %d): %r" % (c, count, old[:90]))
    t = t.replace(old, new)
    n_edits += 1


# ---- 1: the intro says which files under methodology/ are the owner's
sub(r"""everything that belongs to the framework (its files, its seed files, what its tools generate) sits under one name, so an owner can see what to leave alone and what `bin/sync` may overwrite.""",
    r"""everything the framework put into the project sits under one name. Under that name `bin/sync` keeps 23 files current and may overwrite them; 7 seed files (`SESSION_NOTES.md`, `CHANGELOG.md`, `HANDOFFS.md`, `ROADMAP.md`, `.context-budget.json`, `.quality-gates.json` and `.gitattributes`) are written once and are the project's to edit afterwards, as is what the tools generate (the dashboard's history, the trimmer's archive shards). So an owner can tell the framework's files from their own work, and which of them `bin/sync` may overwrite.""")

# ---- 2, 3, 4: Test 38's blind spot, its two controls, the bash it runs
sub(r"""so the same mistake cannot come back unnoticed. The scan does not see a `$(` opened on an earlier line than its heredoc.""",
    r"""so the same mistake cannot come back unnoticed in that form. The scan does not see a heredoc whose `$(` was opened on an earlier line, so that form would not be caught.""")
sub(r"""Test 38 keeps a small example of it: a heredoc inside `$(...)` that feeds a short Python program, which counts three backticks and should print `got:3`. Under bash 3.2, `bash -n` reports a clean parse, yet the script runs a mangled body and Python reports a syntax error; under bash 5, and with the same body written to a temp file, it prints `got:3`. Test 38 runs that check wherever `/bin/bash` is bash 3 and counts a skip elsewhere.)""",
    r"""Test 38 keeps two small controls. The dirty one is a heredoc inside `$(...)` that feeds a short Python program, which counts three backticks and should print `got:3`; the clean one is the same program written to a temp file first. Under bash 3.2 the dirty control gets a clean `bash -n` (exit 0) yet runs a mangled body, and Python reports a syntax error; the clean control prints `got:3`. Under bash 5 both print `got:3`. Test 38 runs that check with `/bin/bash`, which is bash 3.2.57 on my Mac whichever tools come first on the path, so the 0 skipped in the table under "Evidence" holds for both sets of tools; on a machine where `/bin/bash` is not bash 3, such as a Linux one, it counts a skip.)""")

# ---- 5: the four new scanner tests, named, and what they do without the fix
sub(r"""and four new tests hold it; the three failures are gone.""",
    r"""and four new tests hold it (`test_no_fstring_is_a_problem`, `test_exactly_the_fstrings_that_name_a_file_are_sites`, `test_a_path_fstring_and_a_message_fstring_keep_their_shapes` and `test_an_older_python_reads_the_fixture_and_this_repository_the_same`, all in `tools/test_layout_resolver.py`); the three failures are gone.""")
sub(r"""so reading through the whole f-string loses nothing there.""",
    r"""so reading through the whole f-string loses nothing there. With the old head's scanner in place the four new tests fail where the fault is: under macOS's tools three of them fail (one by an error) and under the standard tools one does, and with this head's scanner all four pass under both (`pr4c-why-effective-4.sh`).""")

# ---- 6: site and acknowledged, defined where first used
sub(r"""It reads 0 lines that name a root path with no comment saying why, and 139 that name one on purpose (each carries such a comment). So it shows that every root path a tool names is one someone chose to keep;""",
    r"""Its report counts a line that names a framework file by its root path as a site if nothing on the line says why, and as acknowledged if a comment on the same line does. It reads 0 sites and 139 acknowledged lines, so it shows that every root path a tool names is one someone chose to keep;""")
sub(r"""; a site is a line that names a framework file by its root path without a same-line comment saying that is on purpose, and run on""",
    r"""; point 2 says what a site is, and run on""")

# ---- 7: five tests hold point 4
sub(r"""Four tests hold it; they are named below.""", r"""Five tests hold it; they are named below.""")

# ---- 8: two different sets of six
sub(r"""`8750d2b` raises six thresholds in `.quality-gates.json` to the counts the rebased branch measures:""",
    r"""`8750d2b` raises six thresholds in `.quality-gates.json` to the counts the rebased branch measures (four of them are gates `main` also has; `layout-unit-tests` and `migrate-layout-unit-tests` are gates this branch added, raised from their own earlier values; the six under "Evidence" that end higher than `main`'s are a different six):""")
sub(r"""The six thresholds higher than upstream's, net, are""",
    r"""The six thresholds that end higher than upstream's, net (a different six from the ones `8750d2b` raised), are""")

# ---- 9: what a skipped test does to the count
sub(r"""(the number the ratchet reads, on the `Ran N tests` line, which counts a skipped test; `pr4c-why-effective-3.sh` shows the four counts), equal to their thresholds, so each gate passes at its floor and a deleted test would leave its count one short, which the ratchet reads as a fail.""",
    r"""(the number the ratchet reads, on the `Ran N tests` line; `pr4c-why-effective-3.sh` shows the four counts), equal to their thresholds, so each gate passes at its floor and a deleted test would leave its count one short, which the ratchet reads as a fail. That line counts a test that is skipped, so a test changed to a skip would not lower the count; the ratchet counts the unit-test gates `main` already has the same way, and this branch does not change that.""")

# ---- 11: the dashboard changes that are not itemised
sub(r"""I will itemise the rest on request.""",
    r"""I have not itemised the rest: it is the remainder of `518ac08`'s dashboard change (1,563 changed lines in each of the two identical copies, and 3,360 in the dashboard's tests), and none of it repairs a fault you reported. Your answer named (a) to (e), so tell me if you want any of the others itemised or dropped.""")

# ---- 12: the seven recognised names
sub(r"""The same 7 names are recognised either way.""",
    r"""The same 7 names are recognised either way: `methodology_dashboard.py`, `methodology_trim.py`, `context_budget.py`, `quality_ratchet.py`, `.context-budget.json`, `.quality-gates.json` and `.gitattributes`.""")

# ---- 13: where the four answers and the two smaller points were raised
sub(r"""Your four answers settle what this description used to ask:""",
    r"""Your four answers (the first paragraph of your comment of 2026-12-12) settle what this description used to ask:""")
sub(r"""Your two smaller points reproduce, and neither is in the branch yet;""",
    r"""Your two smaller points (the last paragraph of that comment, "Smaller, for later") reproduce, and neither is in the branch yet;""")

# ---- 14: the lines that make the total
sub(r"""3 more changed files are the sources of seeds, which only a new project receives""",
    r"""3 more changed files (7 lines added and 4 removed) are the sources of seeds, which only a new project receives""")
sub(r"""The other 27 files, with 16,338 of the added lines (86%), stay""",
    r"""The other 27 files, with 16,338 of the added lines (86%; 2,564 + 7 + 16,338 = 18,909), stay""")

# ---- 15: only the dashboard was timed
sub(r"""A session also runs programs (the dashboard, which the runner has it run at its start, the trimmer's check, the budget tool), and a slower one would add to every session; these took no longer than upstream's: the same on a project of 3 commits, and on one of 549 commits the dashboard took 0.8 s on this branch against 1.1 s on upstream's (`pr4-cost.sh`).""",
    r"""A session also runs programs, and a slower one would add to every session. I timed one of them, the dashboard, which the runner has a session run at its start, and not the others: it took no longer than upstream's, about 0.15 s with either on a project of 3 commits, and on one of 549 commits 0.8 s on this branch against 1.1 s on upstream's (`pr4-cost.sh`).""")

# ---- 16: the layout values, and why an empty project gets the old layout
sub(r"""take `--layout` (for `bin/sync`, `auto` is the default: it keeps the layout a project has, and gives an empty project the old layout);""",
    r"""take `--layout` (`legacy`, `new` or `auto`; for `bin/sync`, `auto` is the default: it keeps the layout a project has, and gives an empty project the old layout, because this pull request makes the new layout possible and does not make it the default, which would change what every new project gets and is a separate step I have not taken; `--layout new` asks for it);""")

# ---- 17: why the rebase had no dashboard hunk and the trial merge had 17
sub(r"""- **The dashboard is a whole file, not hunks,** because my version had diverged from yours: merging your copy and mine, with the copy my work began from (`c8b9ddd`) as the common ancestor, conflicts in 17 places in each of the dashboard's two copies (a separate trial merge, `pr4-mergefile.sh`, with my fork's `main` as of `e7b389f`; the rebase's 11 hunks above include none in the dashboard). So review""",
    r"""- **The dashboard is a whole file, not hunks.** My version of it had diverged from yours: in a separate trial merge (`pr4-mergefile.sh`) of my fork's `main` as of `e7b389f` with yours, with the copy my work began from (`c8b9ddd`) as the common ancestor, the dashboard conflicts in 17 places in each of its two copies. This branch avoids that by carrying the dashboard as one replacement (`518ac08`, with the layout changes of 2.22.0 in `71b88f6`), and your dashboard has not changed since this branch's base, so the rebase had no hunk to resolve in it (the 11 hunks above include none). So review""")

# ---- 18: which script prints the 30 and the 22
sub(r"""Both write the same 30 paths and neither makes a `methodology/` directory.""",
    r"""Both write the same 30 paths and neither makes a `methodology/` directory (`pr4-fixture.sh` runs this and prints the lists and the counts).""")

# ---- 19: what bin/sync says, and what it does not
sub(r"""which `--force` overwrites, so that project would lose its edit without being told.""",
    r"""which `--force` then overwrites; the refusal names the file as one that would be overwritten but does not say what the edit was, so the owner cannot tell what would be lost (the first of the known gaps below).""")

# ---- 20: where each fault lives, and so where its check can fail
sub(r"""Every check passes on this head and fails with the fix taken away, and I read each failure""",
    r"""Every check passes on this head under both sets of tools. With the fix taken away, the checks for points 1 to 3 fail under macOS's tools, where those faults are, and not under bash 5 and Python 3.12 (the old `bin/tests.sh` parses under bash 5, the old dashboard test class passes under Python 3.12, and the old scanner prints the same report there); the checks for points 4 and 5 fail under both sets, because those are faults of the migration. I read each failure""")
sub(r"""Two more scripts there hold the rest of the evidence cited above: `pr4c-why-effective-2.sh` (the old and the new scanner side by side on Python 3.12, and the trimmer's tests that refuse a shard) and `pr4c-why-effective-3.sh` (Test 38's scan and controls, the three sites in `main`'s copy of the hook, and the four test counts).""",
    r"""Three more scripts there hold the rest of the evidence cited above: `pr4c-why-effective-2.sh` (the old and the new scanner side by side on Python 3.12, and the trimmer's tests that refuse a shard), `pr4c-why-effective-3.sh` (Test 38's scan and controls, the three sites in `main`'s copy of the hook, and the four test counts) and `pr4c-why-effective-4.sh` (the checks with the fix taken away under each set of tools, and the four new scanner tests with the old scanner).""")

# ---- the first of the three passages the reader found hardest: point 1 opened with a general fact about bash
# before saying which block of the suite failed; it now says the failure first and the reason second
sub(r"""Bash 3.2 reads the body of a heredoc (text a script feeds to a command) written inside `$(...)` as shell text. The heredoc at your line 1669 is in Test 36, which checks that no pipe in the suite (`cmd | grep -q`, say) can turn a defect into a pass. To show that it can fail, Test 36 edits a copy of a file on purpose; the heredoc holds that editing script, and its body contains `\'`, which bash 3.2 could not parse (`bash -n` exits 2 and reports the error at line 1856, where bash 3.2's parser gives up). Bash runs a script as it reads it: the tests before that block run, then it stops with a syntax error and every test after it never runs.""",
    r"""The suite stopped partway because bash 3.2 cannot parse one block of it: a heredoc (text a script feeds to a command) at your line 1669, written inside `$(...)`. Bash 3.2 reads the body of such a heredoc as shell text, and this body contains `\'`, which is a syntax error there (`bash -n` exits 2 and reports it at line 1856, where bash 3.2's parser gives up). The heredoc is in Test 36, which checks that no pipe in the suite (`cmd | grep -q`, say) can turn a defect into a pass; to show that it can fail, Test 36 edits a copy of a file on purpose, and the heredoc holds that editing script. Bash runs a script as it reads it, so the tests before that block run, then it stops with the syntax error and every test after it never runs.""")

# ---- point 1's first sentence repeated its heading
sub(r"""The suite stopped partway because bash 3.2 cannot parse one block of it: a heredoc""",
    r"""Bash 3.2 cannot parse one block of the suite: a heredoc""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 8: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
