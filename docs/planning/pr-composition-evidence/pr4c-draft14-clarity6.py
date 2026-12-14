#!/usr/bin/env python3
"""Seventh stage for the refreshed description of pull request 99: the fifth cold read's findings.

Usage, the seven stages in order (the first five as in `pr4c-draft14-clarity4.py`):
  python3 pr4c-draft14-clarity5.py s5.md  s6.md
  python3 pr4c-draft14-clarity6.py s6.md  pr4c-draft14.md

Every edit must match exactly once or the script stops and writes nothing.

Why it exists. The fifth cold read was given a seventh question: for every change the text
describes, can the reader tell why it was made this way and how to tell it works? It found 13
passages, most of them a claim of effect with nothing under it. Each was checked before an edit:
 - the order of events (the five fixes were written on the fork's `main` first and brought onto the
   rebased branch afterwards; points 4 and 5 have two commits each, nine new commits in all);
 - the saved output of earlier sessions is from the old head, the `pr4c` files from this head;
 - the old `bin/tests.sh` fails at line 1856 where bash 3.2's parser gives up, and the heredoc starts
   at line 1669;
 - the backtick case was observed on the fork (clean `bash -n`, the run skipped about 2,000 lines
   and died) and could NOT be reduced to a small example: a lone backtick gives a syntax error under
   bash 3.2, so the text says it was observed and not reduced;
 - the scanner: "how the branch shows no tool assumes the old layout" was an overclaim (it finds root
   path literals); the old and the new scanner print the same 389-byte report on Python 3.12, so the
   whole-f-string reading loses nothing there; exit 2 makes the gate fail, it is not `unmeasured`;
 - the refusal of a same-named shard elsewhere has its own test, as has a proof beside a shard of
   another name; the proof sits beside the shard and `--reverify` refuses a shard without one;
 - why 3600 s: precedent plus headroom over 664 s at one machine's moderate load; it is my choice;
 - the `--sync <directory>` item: the three tests that hold the tracked-copy rule, and why it replaces
   a bare `cp` (a project's copy lives at the root or under `methodology/`);
 - the dashboard's 2.27 and the budget tool's 2.81 are different figures for different purposes."""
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


# ---- the opening: what the saved output is from, which hashes are which
sub(r"""(the `pr3`, `pr3b`, `pr4` and `pr4b` in their names are my own numbering, not pull request numbers); the output saved there is from the old head, and the figures below are from this one. The commit hashes below are this branch's, except `c8b9ddd` and `e7b389f`, which are on my fork's `main`.""",
    r"""(the `pr3`, `pr3b`, `pr4`, `pr4b` and `pr4c` in their names are my own numbering, not pull request numbers); the output saved there by earlier work is from the old head, and the files whose names begin `pr4c` are the re-measurement on this head, from which the figures below come. The commit hashes below are this branch's, except `47637be` (the old head), and `c8b9ddd` and `e7b389f`, which are on my fork's `main`.""")

# ---- what changed: the fixes were written first on the fork, then brought onto the rebased branch
sub(r"""I reproduced each point and fixed it in a commit of its own. I then rebased the branch onto `main` (`85b8d40`, after the merges of #96, #98 and #102 to #104), because without that it conflicted with the pull requests you merged, and pushed it, so the head is now `a90490c`: 42 commits, 33 of them the earlier series replayed and nine new.""",
    r"""I reproduced each point and fixed it on my fork's `main`, in a commit of its own. I then rebased this branch onto `main` (`85b8d40`, after the merges of #96, #98 and #102 to #104), because without that it conflicted with the pull requests you merged, and brought the fixes onto it: one commit each for points 1 to 3 and two each for points 4 and 5, then two commits about the ratchet, described after the five points. I pushed it, so the head is now `a90490c`: 42 commits, 33 of them the earlier series replayed and nine new.""")

# ---- point 1: the two line numbers, and the backtick case said as what it is
sub(r"""which bash 3.2 could not parse (`bash -n` exits 2).""",
    r"""which bash 3.2 could not parse (`bash -n` exits 2 and reports the error at line 1856, where bash 3.2's parser gives up).""")
sub(r"""(The trouble is wider than the `\'` in your example. Bash 3.2 can also change the body of such a heredoc when it has an odd number of backtick characters inside double quotes, even though `bash -n` reports a clean parse, so a script can run as something other than what was written. Test 38 refuses every heredoc inside `$(...)`, so it covers that case too.)""",
    r"""(The trouble is wider than the `\'` in your example. On my fork, a heredoc inside `$(...)` that held an odd number of backtick characters in double quotes was read by bash 3.2 as shell text with no error: `bash -n` reported a clean parse, and the run skipped about 2,000 lines and died. I have not reduced that to a small example; a lone backtick gives a syntax error under bash 3.2 instead. Test 38 refuses every heredoc inside `$(...)`, so it covers both.)""")

# ---- point 2: say what the gate shows and does not, and what a failed scanner is
sub(r"""which would stop working in a project that has moved its files, so it is how the branch shows that no tool still assumes the old layout.""",
    r"""which would stop working in a project that has moved its files. With 0 such lines and 139 lines that name one on purpose (each carries a comment saying why), it shows that no tool names a root path by accident; it does not show that no tool assumes the old layout in some other way.""")
sub(r"""Under that Python the gate had no verdict, and three tests that run the scanner failed""",
    r"""Under that Python the scanner could not finish, so the gate failed, and three tests that run the scanner failed""")
sub(r"""The fix reads anything inside an f-string through the whole f-string, whose span is right on every version.""",
    r"""The fix judges a piece inside an f-string on the text of the whole f-string, whose span is right on every version; that text contains the piece, so nothing the piece held is missed, and the line it is on is the same line.""")
sub(r"""this head's exits 0 under both 3.9.6 and 3.12.15 and prints the same 389-byte report (0 sites, 139 acknowledged).""",
    r"""this head's exits 0 under both 3.9.6 and 3.12.15 and prints the same 389-byte report (0 sites, 139 acknowledged). On 3.12, where the parser's spans were already right, the old and the new scanner print the same report on this tree, so reading through the whole f-string loses nothing there.""")

# ---- point 3: the bottom line first
sub(r"""under Python 3.9.** The dashboard warns a project's owner when""",
    r"""under Python 3.9.** In short, under 3.9 the dashboard gave a correct answer that the test had not allowed for; the detail follows. The dashboard warns a project's owner when""")

# ---- point 4: what ties a shard to its proof, and the tests that hold the refusal
sub(r"""because a same-named shard in another directory may belong to another ledger, and a proof written for a different file would give a verdict about neither. The test that moves a shard and checks it again, and the test that runs the real `bin/migrate-layout --apply` and then `--reverify`, pass on this head under both sets of tools; with the old head's trimmer in place both fail with `REVERIFY_SHARD_MISMATCH`.""",
    r"""because a same-named shard in another directory may belong to another ledger: the proof would then be checking a file it was not written for, and its verdict would say nothing about either file. What ties a moved shard to its proof is that the proof sits beside it (`--reverify` refuses a shard with no proof beside it) and the migration moves the two together. The test that moves a shard and checks it again, and the test that runs the real `bin/migrate-layout --apply` and then `--reverify`, pass on this head under both sets of tools; with the old head's trimmer in place both fail with `REVERIFY_SHARD_MISMATCH`. The refusal is held by `test_a_shard_of_the_same_name_anywhere_else_is_still_refused`, and a proof beside a shard of another name is refused as well (`test_a_proof_that_names_a_different_shard_is_refused`).""")
sub(r"""and renames it for that version.""",
    r"""and renames it for that version; after that the comparison passes (the trimmer's 320 tests pass on both sets of tools).""")

# ---- the budget commit: why 3600
sub(r"""as the two gates that run the migration tool's own test suite already have (the tool is described under "What the change does").""",
    r"""as the two gates that run the migration tool's own test suite already have (the tool is described under "What the change does"). I chose 3600, the value those two gates already use, and not a figure near 900 s: 664 s is what the suite took on one machine at a moderate load, and a slower or busier machine needs more, which is the failure this commit removes. The value is my choice and yours to change.""")

# ---- what the change does: the condition and the reason, for both outcomes
sub(r"""If the runner is under `methodology/` and not at the root, the tool takes the copy under `methodology/` as the one it should read and leaves the copy at the root alone. If the runner is at the root, or in both places, the tool refuses.""",
    r"""When the runner is under `methodology/` and not at the root, the project has moved, so the tool reads the copy under `methodology/` and leaves the copy at the root alone, which is the project's own. When the runner is at the root, or in both places, the project has not cleanly moved, and the tool refuses instead of guessing which copy is meant.""")

# ---- item 2: what the evidence is, and why `--sync <directory>` replaces the cp line
sub(r"""I will itemise the rest on request.""",
    r"""I will itemise the rest on request. The evidence for items (a) to (e) is the dashboard's unit tests, 397 of them (the gate `dashboard-unit-tests`), which pass under both sets of tools; where a test holds a behaviour I give its name, and I have not made a separate before-and-after for (b), (d) or the history walk.""")
sub(r"""this branch's warning says `--sync <directory>` instead, which now touches one project.""",
    r"""this branch's warning says `--sync <directory>` instead, which now touches one project. It replaces the `cp` line because a project keeps its copy at the root or under `methodology/` depending on its layout, and `--sync` puts the copy where that layout keeps it and applies the checks above, which a bare `cp` does not. Three tests hold the tracked-copy rule: `test_sync_skips_git_tracked_target_without_force`, `test_sync_writes_git_tracked_target_with_force` and `test_sync_updates_existing_untracked_target_without_force`.""")
sub(r"""The runner's own measured ratio, 2.81 bytes per token, is a different figure for a different file. The thresholds are my choices.""",
    r"""The budget tool's 2.81 bytes per token (see "What it costs to use") is a different figure for a different purpose: it estimates what the runner costs a session at its start, while the dashboard's 2.27 is a floor chosen so that a file is flagged before it could be cut. The limits come from measurements through the agent's read tool, which the dashboard's own comments record; the thresholds I set from them are my choices.""")

# ---- the raised thresholds: re-counted on this head, four of the six
sub(r"""so each is set where this branch is: each gate passes at exactly its floor, and a deleted test turns its gate red.""",
    r"""so each is set where this branch is. I re-counted four of the six on this head: the test files behind `context-budget-unit-tests`, `trimmer-unit-tests`, `close-out-report-unit-tests` and `layout-unit-tests` run exactly 205, 320, 103 and 80 tests, equal to their thresholds, so each gate passes at its floor and a deleted test would leave its count one short, which the ratchet reads as a fail. The other two thresholds are the 309 and the 282 given elsewhere in this description.""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 6: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
