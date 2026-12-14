#!/usr/bin/env python3
"""Eighth stage for the refreshed description of pull request 99: my own proofreading, before any further cold read.

Usage, after the seven stages of `pr4c-draft14-clarity6.py`:
  python3 pr4c-draft14-clarity7.py pr4c-draft14.md  pr4c-draft14.md.new

Every edit must match exactly once or the script stops and writes nothing.

Why it exists. A fifth cold read found 13 passages, and I applied them in `-clarity6.py`. Asking for a sixth read of text
I already believed was not clean made no sense, so I read the whole 55,364 B text myself against the seven kinds of
defect, and checked every claim that had no measurement behind it before changing anything. What that found:

 WRONG, not only unclear
 - Point 1 said the backtick case "could not be reduced to a small example". Test 38 in `bin/tests.sh` is that example:
   its "dirty control" is a heredoc inside `$(...)` whose body holds backticks in double quotes; under bash 3.2 `bash -n`
   exits 0 and the script runs a mangled body (Python reports a syntax error where `got:3` is expected); under bash 5
   and through a temp file it prints `got:3`. Measured in `pr4c-why-effective-3.sh`. (My own lone-backtick demo in
   `pr4c-why-effective-2.sh`, section A, gave a syntax error because an odd count of backticks is a different case; it is
   superseded and the record says so.)
 - "Test 38 refuses every heredoc opened inside `$(...)`" was too strong: its own comment says it does not see a `$(`
   opened on an earlier line than its heredoc. On the old head's file its scan finds exactly one site, line 1669.
 - "nothing in the suite depends on how that bash handles it" claimed more than the test checks.
 - Point 2: "0 such lines and 139 lines that name one on purpose" contradicted itself (the 139 also name a root path), and
   "no tool names a root path by accident" claimed more than a search for names can show.
 - Point 4 said "Two trimmer tests and one ... hold it", then named a different set of tests. Four tests hold it.
 - Point 5: "it finds three" had no evidence behind it; it is now measured (lines 108, 217, 264).
 - Item 2 (d): "the lowest ratio I measured" put my own name to a measurement the dashboard's comment records.

 UNCLEAR
 - "The replay" was undefined; "(both copies)" was used before the two copies were named; "The budget tool's 2.81" named
   a tool not yet introduced; "about 900 s" came from nowhere; "at each" read badly; "`--force` drops without saying
   so" did not say what the owner loses; the threshold paragraph gave 302 beside a table that says 264.

 STRUCTURE. Points 1 to 5 were each one paragraph of 1,500 to 3,000 bytes with the reason and the proof at the end of
 it. Each now has its reason and proof as a paragraph of its own, and the longest bullets are split at the places
 where the subject changes. No sentence is moved to a different point."""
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


WHY = "**Why this fix, and how I know it works.**"

# ---- the rebase, said as what it is
sub(r"""The replay stopped five times, in 11 hunks: `.quality-gates.json` 4,""",
    r"""The rebase replays the earlier commits one at a time and stopped five times, when a commit did not apply cleanly; the 11 hunks were `.quality-gates.json` 4,""")

# ---- the intro: which output belongs to which script
sub(r"""are the re-measurement on this head, from which the figures below come.""",
    r"""are the re-measurement on this head, from which the figures below come (the output of `pr4-cost.sh` on this head is `pr4c-cost-output.txt`, and likewise for each script that has one; the figures about my 12 projects are in `pr4c-facts-output.txt`).""")

# ---- point 1: what Test 38 does and does not see, the backtick case measured, the reason and proof apart
sub(r"""and a new test, Test 38, refuses every heredoc opened inside `$(...)` anywhere in the file: run on the old head's file it finds exactly that one site, so the same mistake cannot come back unnoticed. (The trouble is wider than the `\'` in your example. On my fork, a heredoc inside `$(...)` that held an odd number of backtick characters in double quotes was read by bash 3.2 as shell text with no error: `bash -n` reported a clean parse, and the run skipped about 2,000 lines and died. I have not reduced that to a small example; a lone backtick gives a syntax error under bash 3.2 instead. Test 38 refuses every heredoc inside `$(...)`, so it covers both.) **Why this fix, and how I know it works.** Moving the script into a temp file takes its text out of the `$(...)` that bash 3.2 reads wrongly, so nothing in the suite depends on how that bash handles it; Test 38 then covers the other ways the same construct can go wrong, which repairing one heredoc could not.""",
    r"""and a new test, Test 38, refuses a heredoc opened on a line inside `$(...)` anywhere in the file: its scan, run on the old head's file, finds exactly that one site (line 1669), so the same mistake cannot come back unnoticed. The scan does not see a `$(` opened on an earlier line than its heredoc. (The trouble is wider than the `\'` in your example. A heredoc body with backticks inside double quotes is worse: `bash -n` reports no error, and the script runs as something other than what was written. Test 38 keeps a small example of it: a heredoc inside `$(...)` that feeds a short Python program, which counts three backticks and should print `got:3`. Under bash 3.2, `bash -n` reports a clean parse, yet the script runs a mangled body and Python reports a syntax error; under bash 5, and with the same body written to a temp file, it prints `got:3`. Test 38 runs that check wherever `/bin/bash` is bash 3 and counts a skip elsewhere.)

   """ + WHY + r""" Moving the script into a temp file takes its text out of the `$(...)` that bash 3.2 reads wrongly, so no heredoc in the suite is left for that bash to misread on the line that opens it, and Test 38 keeps it so; it also covers the other ways the same construct can go wrong, which repairing one heredoc could not.""")
sub(r"""(309 passed, 0 failed; see "The result on your interpreters").""",
    r"""(309 passed, 0 failed; see "The result on your interpreters"). Test 38's scan reports 1 site on the old head's `bin/tests.sh` and 0 on this head's, and its two controls behave as described above (`pr4c-why-effective-3.sh`).""")

# ---- point 2: say what the scanner's numbers show and no more; the fix said plainly; the reason and proof apart
sub(r"""With 0 such lines and 139 lines that name one on purpose (each carries a comment saying why), it shows that no tool names a root path by accident; it does not show that no tool assumes the old layout in some other way.""",
    r"""It reads 0 lines that name a root path with no comment saying why, and 139 that name one on purpose (each carries such a comment). So it shows that every root path a tool names is one someone chose to keep; it does not show that no tool assumes the old layout in a way a search for file names cannot see.""")
sub(r"""that text contains the piece, so nothing the piece held is missed, and the line it is on is the same line.""",
    r"""that text contains the piece, so a root path in any piece is still found, and it is reported on the same line.""")
sub(r"""the three failures are gone. """ + WHY + r""" The span of the whole f-string is right""",
    r"""the three failures are gone.

   """ + WHY + r""" The span of the whole f-string is right""")

# ---- point 3
sub(r"""The dashboard itself was not wrong and is unchanged. """ + WHY + r""" I changed the test""",
    r"""The dashboard itself was not wrong and is unchanged.

   """ + WHY + r""" I changed the test""")

# ---- point 4: one account of which tests hold what; the proof's tie to its shard backed by a test
sub(r"""Two trimmer tests and one that runs the real `bin/migrate-layout --apply` and then `--reverify` hold it. """ + WHY + r""" I accepted only""",
    r"""Four tests hold it; they are named below.

   """ + WHY + r""" I accepted only""")
sub(r"""(`--reverify` refuses a shard with no proof beside it)""",
    r"""(`--reverify` refuses a shard with no proof beside it, `test_a_shard_with_no_proof_beside_it_is_refused`)""")
sub(r"""The test that moves a shard and checks it again, and the test that runs the real `bin/migrate-layout --apply` and then `--reverify`, pass on this head under both sets of tools; with the old head's trimmer in place both fail with `REVERIFY_SHARD_MISMATCH`. The refusal is held by `test_a_shard_of_the_same_name_anywhere_else_is_still_refused`, and a proof beside a shard of another name is refused as well (`test_a_proof_that_names_a_different_shard_is_refused`). A related fix in the same area: the trimmer's tests""",
    r"""Two tests hold the acceptance: `test_a_shard_moved_into_methodology_archive_is_re_derived` moves a shard and checks it again, and `test_reverify_reads_the_moved_real_shard_as_it_read_it_before_the_move` runs the real `bin/migrate-layout --apply` and then `--reverify`. Both pass on this head under both sets of tools, and both fail with the old head's trimmer in place, with `REVERIFY_SHARD_MISMATCH`. Two hold the refusal: `test_a_shard_of_the_same_name_anywhere_else_is_still_refused` (a shard of the same name in another directory is refused) and `test_a_proof_that_names_a_different_shard_is_refused` (a proof beside a shard of another name is refused).

   A related fix in the same area: the trimmer's tests""")

# ---- point 4: the trimmer's count, said as what was seen
sub(r"""after that the comparison passes (the trimmer's 320 tests pass on both sets of tools).""",
    r"""after that the comparison passes (none of the trimmer's 320 tests fails on either set of tools).""")

# ---- point 5: the three sites, named; the reason and proof apart
sub(r"""and run on `main`'s copy of `close_out_report.py` it finds three).""",
    r"""and run on `main`'s copy of `close_out_report.py` it finds three, at lines 108, 217 and 264, as `pr4c-why-effective-3.sh` shows).""")
sub(r"""and name `methodology/HANDOFFS.md`. """ + WHY + r""" The tool now finds""",
    r"""and name `methodology/HANDOFFS.md`.

   """ + WHY + r""" The tool now finds""")

# ---- the ratchet paragraphs
sub(r"""`tests-sh-passed` 302 to 309, """, r"""`tests-sh-passed` 302 to 309 (264 on `main`), """)
sub(r"""run exactly 205, 320, 103 and 80 tests, equal to their thresholds,""",
    r"""run exactly 205, 320, 103 and 80 tests (the number the ratchet reads, on the `Ran N tests` line, which counts a skipped test; `pr4c-why-effective-3.sh` shows the four counts), equal to their thresholds,""")
sub(r"""and not a figure near 900 s: 664 s is what the suite took on one machine at a moderate load, and a slower or busier machine needs more, which is the failure this commit removes.""",
    r"""and not a smaller one such as 900 s: 664 s is what the suite took on one machine at a moderate load, a slower or busier machine needs more, and a gate that outlives its budget reads `unmeasured` again, which is the failure this commit removes.""")

# ---- the 12 projects
sub(r"""wrote 23 framework files at the old places at each and created""",
    r"""wrote 23 framework files at the old places in each and created""")
sub(r"""which `--force` drops without saying so.""",
    r"""which `--force` overwrites, so that project would lose its edit without being told.""")

# ---- what the change does: the long "No tool guesses" bullet, cut where the subject changes
sub(r""" A file other than the tool's anchor can also exist in both places.""",
    r"""

  A file other than the tool's anchor can also exist in both places.""")
sub(r""" The block is copied into 12 files: 11 tools""",
    r"""

  The block is copied into 12 files: 11 tools""")

# ---- the dashboard items
sub(r"""takes the dashboard from your 2.11.3 to 2.21.0 (both copies).""",
    r"""takes the dashboard from your 2.11.3 to 2.21.0 (both copies, `starter-kit/methodology_dashboard.py` and `tools/methodology_dashboard.py`).""")
sub(r"""at 2.27 bytes per token, the lowest ratio I measured, so that a file is flagged before it could be cut; that gives 56,750 B.""",
    r"""at 2.27 bytes per token, which its own comment calls the measured floor and not the mean, so that a file is flagged before it could be cut; that gives 56,750 B.""")
sub(r""" The budget tool's 2.81 bytes per token (see "What it costs to use") is a different figure""",
    r"""

     `context_budget.py`'s 2.81 bytes per token (see "What it costs to use") is a different figure""")

sub(r"""while the dashboard's 2.27 is a floor chosen so that a file is flagged before it could be cut.""",
    r"""while the dashboard's 2.27 assumes the densest content a file could hold, so that a file that would be cut is never missed.""")

# ---- the evidence section: which output belongs to which script, and the extra scripts
sub(r"""`pr4b-claims.sh` runs them all (about 40 minutes; its last section,""",
    r"""`pr4b-claims.sh` runs them all (about 40 minutes; its output on this head is `pr4c-claims-output.txt`; its last section,""")
sub(r"""supply the files with the fix taken away.""",
    r"""supply the files with the fix taken away. Two more scripts there hold the rest of the evidence cited above: `pr4c-why-effective-2.sh` (the old and the new scanner side by side on Python 3.12, and the trimmer's tests that refuse a shard) and `pr4c-why-effective-3.sh` (Test 38's scan and controls, the three sites in `main`'s copy of the hook, and the four test counts).""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 7: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
