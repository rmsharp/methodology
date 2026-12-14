#!/usr/bin/env python3
"""Tenth stage for the refreshed description of pull request 99: the whole ratchet on the old head, measured.

Usage, after `pr4c-draft14-clarity8.py`:
  python3 pr4c-draft14-clarity9.py pr4c-draft14.md  pr4c-draft14.md.new

Every edit must match exactly once or the script stops and writes nothing.

Why it exists. The sixth cold read asked why the author counted four failing gates on the old head when the maintainer
counted three (15/18), and asked for the whole ratchet to be run there under macOS's tools, or line 11 marked as
inference. I ran it (`pr4c-old-head-ratchet.sh ratchet`, 23 minutes): it reads 15/18 pass, 1 fail, 2 unmeasured, the
maintainer's count exactly. The failing gate is `layout-literals` (its command exits 2: point 2). The unmeasured gates
are `tests-sh-passed` and `tests-sh-failed` (the suite stops at point 1's syntax error before it prints a summary, so
their extraction matches nothing). The four red tests (two in `tools/test_layout_resolver.py`, one in
`tools/test_sync_layouts.py`, one in `tools/test_methodology_dashboard.py`; `pr4c-old-head-red-tests-output.txt`) turn
NO gate red: `layout-unit-tests`, `sync-layout-unit-tests` and `dashboard-unit-tests` read 76, 82 and 397 and pass,
because a unit-test gate extracts `Ran N tests`, the number of tests that ran, and the dashboard gate's own reason
says "green/red is carried by tests-sh-passed".

So three passages were WRONG, not unclear, and had been since the first of these drafts:
 - "I ran the gates' commands one by one: four failed ... That is at least four gates, not three": I read each
   command's test results, not the ratchet's reading of it.
 - "the `dashboard-unit-tests` gate failed with it" (point 3).
 - "On the old head only points 1 to 3 made a gate fail" (line 11): points 1 and 2 account for the 15/18; point 3's
   red test turned no gate red."""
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


sub(r"""On the old head only points 1 to 3 made a gate fail, because no gate checked points 4 and 5; this branch adds tests for both.""",
    r"""On the old head the ratchet's 15/18 comes from points 1 and 2 alone (see "The result on your interpreters"): the red test of point 3 turned no gate red, and no gate checked points 4 and 5; this branch adds tests for both.""")

sub(r"""(`tests-sh-passed` and `tests-sh-failed`), so under macOS's own bash the suite could not show that a change broke nothing.""",
    r"""(`tests-sh-passed` and `tests-sh-failed`, which read `unmeasured` on the old head under macOS's tools), so under macOS's own bash the suite could not show that a change broke nothing.""")

sub(r"""Under that Python the scanner could not finish, so the gate failed, and three tests that run the scanner failed (two in `tools/test_layout_resolver.py`, one in `tools/test_sync_layouts.py`).""",
    r"""Under that Python the scanner could not finish, so the `layout-literals` gate failed (its command exited 2), and three tests that run the scanner failed (two in `tools/test_layout_resolver.py`, one in `tools/test_sync_layouts.py`). The gates that count those tests, `layout-unit-tests` and `sync-layout-unit-tests`, stayed green, because they count the tests that ran, not the tests that passed.""")

sub(r"""so under 3.9 it reported a failure although the dashboard had answered correctly, and the `dashboard-unit-tests` gate failed with it.""",
    r"""so under 3.9 it reported a failure although the dashboard had answered correctly. Anyone running the dashboard's tests on a Mac saw that failure; the ratchet did not, because the `dashboard-unit-tests` gate counts the tests that ran (397), not the tests that passed.""")

sub(r""" You counted 15/18 on the old head, which is three gates not passing. I did not run the whole ratchet on the old head under those tools, so I have no count of my own. I ran the gates' commands one by one: four failed (`layout-literals`, `layout-unit-tests` and `sync-layout-unit-tests`, all from point 2, and `dashboard-unit-tests`, from point 3), and point 1 stops the shell suite partway. That is at least four gates, not three, and I cannot say why your count differs from mine. Before the time-budget commit the ratchet read 16/18 on this branch, with no gate failing and the two shell-suite gates unmeasured; the longer time budget lets those two finish and gives them a verdict.""",
    r"""

**Your 15/18, reproduced on the old head.** I ran the whole ratchet on the old head (`47637be`) under the same macOS tools (`pr4c-old-head-ratchet.sh`, 23 minutes) and it reads 15/18: 1 gate fails and 2 are unmeasured, the three you counted. The failing gate is `layout-literals`, whose command exits 2 (point 2). The unmeasured gates are `tests-sh-passed` and `tests-sh-failed`: the suite stops at the syntax error of point 1 before it prints its summary line, so their extraction finds nothing. The four red tests of points 2 and 3 (two in `tools/test_layout_resolver.py`, one in `tools/test_sync_layouts.py` and the dashboard's "pathologically deep" test) turn no gate red: `layout-unit-tests`, `sync-layout-unit-tests` and `dashboard-unit-tests` pass at 76, 82 and 397, because a unit-test gate counts the tests that ran. The reason recorded for the dashboard's gate says that green and red are carried by `tests-sh-passed`, which was unmeasured there. `pr4c-old-head-red-tests-output.txt` names the four tests.

Before the time-budget commit the ratchet read 16/18 on this branch, with no gate failing and the two shell-suite gates unmeasured; the longer time budget lets those two finish and gives them a verdict.""")

sub(r"""Three more scripts there hold the rest of the evidence cited above:""", r"""Four more scripts there hold the rest of the evidence cited above:""")
sub(r"""and `pr4c-why-effective-4.sh` (the checks with the fix taken away under each set of tools, and the four new scanner tests with the old scanner).""",
    r"""`pr4c-why-effective-4.sh` (the checks with the fix taken away under each set of tools, and the four new scanner tests with the old scanner) and `pr4c-old-head-ratchet.sh` (the whole ratchet on the old head under macOS's tools, and the four red tests it does not show).""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 9: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
