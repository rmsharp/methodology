#!/usr/bin/env python3
"""Sixth stage for the refreshed description of pull request 99: why each fix was chosen, and how
the reader can tell it works.

Usage, the six stages in order (the first five are as in `pr4c-draft14-clarity4.py`):
  python3 pr4c-draft14-clarity5.py s5.md  pr4c-draft14.md

Every edit must match exactly once or the script stops and writes nothing.

Why it exists. The reader asked that the text give a clear explanation of why each change was
chosen and why it is effective. Points 1 to 5 said what failed and what the fix is, and some said
what test holds it, but none said (a) why this fix and not another, or (b) that the fix works,
meaning the check passes with it and FAILS without it. (b) was measured for this stage with
`pr4c-why-effective.sh` (output in `pr4c-why-effective-output.txt`): on this head, under both
interpreter sets, the check for each point passes; with the fix taken away (the old head's file,
or upstream main's copy of `close_out_report.py`) the same check fails, and each failure was read
to confirm it fails for the reason the point names (a syntax error at line 1856 of the old
`bin/tests.sh`; the decoding error in the old scanner; the old dashboard test failing on the
'pathologically deep' case with `['SESSION_NOTES.md'] is not None`; `REVERIFY_SHARD_MISMATCH`
with the old trimmer; the silent hook with main's copy). Where the reason for a choice is
reasoning and not a measurement (why not require Python 3.12; why not force `None` on 3.9; why
accept one moved-shard difference and not any same-named shard), the text says so by giving the
reasoning in plain words and does not present it as a result."""
import sys

src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding="utf-8").read()
n_edits = 0
WHY = "**Why this fix, and how I know it works.**"


def sub(old, new, count=1):
    global t, n_edits
    c = t.count(old)
    if c != count:
        sys.exit("EDIT MISSED (%d matches, wanted %d): %r" % (c, count, old[:90]))
    t = t.replace(old, new)
    n_edits += 1


# ---- point 1
sub(r"""Test 38 refuses every heredoc inside `$(...)`, so it covers that case too.)""",
    r"""Test 38 refuses every heredoc inside `$(...)`, so it covers that case too.) """ + WHY +
    r""" Moving the script into a temp file takes its text out of the `$(...)` that bash 3.2 reads wrongly, so nothing in the suite depends on how that bash handles it; Test 38 then covers the other ways the same construct can go wrong, which repairing one heredoc could not. Under bash 3.2, `bash -n` exits 2 on the old head's `bin/tests.sh` (a syntax error at line 1856) and exits 0 on this head's, and under bash 5 it exits 0 on this head's; the suite then runs to the end on both sets of tools (309 passed, 0 failed; see "The result on your interpreters").""")

# ---- point 2
sub(r"""and four new tests hold it; the three failures are gone.""",
    r"""and four new tests hold it; the three failures are gone. """ + WHY +
    r""" The span of the whole f-string is right on every Python version, so reading everything inside an f-string through it needs no newer Python and no case for each version; a scanner that required Python 3.12 could not be used on the Python a Mac ships. Run under 3.9, the old head's scanner stops with `cannot be scanned: 'utf-8' codec can't decode byte 0x89` (exit 2); this head's exits 0 under both 3.9.6 and 3.12.15 and prints the same 389-byte report (0 sites, 139 acknowledged).""")

# ---- point 3
sub(r"""The dashboard itself was not wrong and is unchanged.""",
    r"""The dashboard itself was not wrong and is unchanged. """ + WHY +
    r""" I changed the test and not the dashboard because the dashboard's answer on 3.9 is right: making it answer "don't know" there too would throw away a correct result, and the test exists to guard against a crash or a guess, not to decide which of two correct answers a Python version gives. Run under 3.9, the old test class fails on exactly this case (`['SESSION_NOTES.md'] is not None`, 1 failure in 12 tests); the same class on this head passes under 3.9.6 and under 3.12.15, where the dashboard gives `['SESSION_NOTES.md']` and `None` respectively.""")

# ---- point 4
sub(r"""Two trimmer tests and one that runs the real `bin/migrate-layout --apply` and then `--reverify` hold it.""",
    r"""Two trimmer tests and one that runs the real `bin/migrate-layout --apply` and then `--reverify` hold it. """ + WHY +
    r""" I accepted only the one difference the migration makes, and not any shard with the same file name, because a same-named shard in another directory may belong to another ledger, and a proof written for a different file would give a verdict about neither. The test that moves a shard and checks it again, and the test that runs the real `bin/migrate-layout --apply` and then `--reverify`, pass on this head under both sets of tools; with the old head's trimmer in place both fail with `REVERIFY_SHARD_MISMATCH`.""")

# ---- point 5
sub(r"""; with `main`'s copy the same test fails, the hook silent, as you said. `bin/check-layout-literals` reads 0 sites in this repository (a site is a line that names a framework file by its root path without a same-line comment saying that is on purpose; run on `main`'s copy of `close_out_report.py` it finds three).""",
    r""". """ + WHY +
    r""" The tool now finds its ledger the way every other tool does, so a ledger in either layout is found, and the `layout-literals` gate keeps a root-only path from coming back (`bin/check-layout-literals` reads 0 sites in this repository; a site is a line that names a framework file by its root path without a same-line comment saying that is on purpose, and run on `main`'s copy of `close_out_report.py` it finds three). Writing both paths into this one tool would have been one more place to keep right. The test above passes with this branch's copy under both sets of tools and fails with `main`'s copy, because that copy allows a close-out that has no report: the hook is silent, as you said.""")

# ---- the closing commits
sub(r"""so each is set where this branch is.""",
    r"""so each is set where this branch is: each gate passes at exactly its floor, and a deleted test turns its gate red.""")

# ---- the evidence: one paragraph that says what was run, with the fix taken away
sub(r"""I ran the suite and the gates at points through the series,""",
    r"""**The five fixes, each against the fault it fixes.** `pr4c-why-effective.sh` (in the evidence directory) runs, for each of points 1 to 5, the check that holds the fix on this head, under both sets of tools, and the same check with the fix taken away: the old head's file, or `main`'s copy of `close_out_report.py`. Every check passes on this head and fails with the fix taken away, and I read each failure to confirm it fails for the reason its point names and not another: the syntax error at line 1856 of the old `bin/tests.sh`; the decoding error in the old scanner; the old dashboard test's failure on the 100,000-deep case; `REVERIFY_SHARD_MISMATCH` with the old trimmer; the silent hook with `main`'s copy. The run was made once, on one machine: `a90490c` is the head tested, and the old head `47637be` and `main`'s tip `85b8d40` supply the files with the fix taken away.

I ran the suite and the gates at points through the series,""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 5: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
