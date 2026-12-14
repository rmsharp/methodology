#!/usr/bin/env python3
"""Fourth stage for the refreshed description of pull request 99: the third clarity pass.

Usage, the four stages in order:
  python3 pr4c-draft14-build.py    pr4c-draft13.md  s1.md
  python3 pr4c-draft14-clarity.py  s1.md            s2.md
  python3 pr4c-draft14-clarity2.py s2.md            s3.md
  python3 pr4c-draft14-clarity3.py s3.md            pr4c-draft14.md

Every edit must match exactly once (or the stated number of times) in its input, or the script
stops and writes nothing.

Why it exists. Two things reached the author after the second pass. (1) The reader of the
description said point 5's "the hook opened a file that was no longer there, swallowed the error"
is unclear, and asked whether it did not fail to open the file because it is not there. It did:
`decide()` in `close_out_report.py` opens `HANDOFFS.md` at the root, the open raises
FileNotFoundError once the ledger has moved, and `main()` catches every exception in `--hook`
mode on purpose ("fail quiet: an error must never block a session"), so no block is printed, no
line is logged and the session ends. The sentence said the impossible (opened a missing file) and
named the deliberate catch without saying it was deliberate or what it caused. (2) A third cold
reader found 14 more defects, some made by the second pass: "about 8 minutes" beside 633 s; the
dashboard's 17 conflicts beside a replay that listed none in the dashboard; `CHANGELOG.md` offered
as an example of a non-anchor file when a ledger is its own tool's anchor; "target" undefined in
the `--sync` item; "they are policy, not fixes" beside a fix; "two tests are removed" beside
"restores two"; 15/18 beside text that traced more failing gates than three; "archive piece" for
what point 4 calls a shard; "old layout" used before it is defined. Facts checked before editing:
`close_out_report.py` (main's copy) lines 217, 274-278; the per-gate results on the old head
(`layout-literals`, `layout-unit-tests`, `sync-layout-unit-tests` and `dashboard-unit-tests` fail
when their commands are run singly); `bin/check-layout-literals` `_segment` slices bytes at ast
offsets and decodes; the `--sync` skip rule's own messages."""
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


# ---- the opening defines the old layout once, where the reader first meets the two places
sub(r"""Today they sit in two places: 18 at the project root, among the project's own files, and 12 under `docs/methodology/`.""",
    r"""Today they sit in two places (I call this the old layout): 18 at the project root, among the project's own files, and 12 under `docs/methodology/`.""")

# ---- point 2: what the scanner needs, where the parser puts it, why the cut is wrong
sub(r"""To judge a line, it cuts out of the file's text the part that Python's parser says belongs to each node (a name, a string, a piece of an f-string), using the start and end columns the parser reports. The columns are counted in bytes, and the scanner cuts the line's bytes at them and decodes the piece as text. Before Python 3.12 the columns are wrong inside an f-string: each literal piece is given the span of the whole f-string, and the names in its braces are shifted. So on 3.9""",
    r"""To judge a line, the scanner needs the exact text of each name or string on it. Python's parser reports where each one starts and ends on its line, counted in bytes; the scanner cuts the line at those two places and reads what it cut as text. Before Python 3.12 the parser reports wrong places inside an f-string (each literal piece is given the place of the whole f-string, and the names in its braces are shifted). So on 3.9""")
sub(r"""the piece it cut was not valid text, and it stopped with a decoding error (exit 2).""",
    r"""the cut-off bytes were not valid text, and it stopped with a decoding error (exit 2).""")

# ---- point 5: the hook, said in the order it happens (the reader's question)
sub(r"""after a migration the hook that stops an unreported close-out went silent.**""",
    r"""after a migration the hook that stops a session ending without its closing report failed without a sign.**""")
sub(r"""This tool's `--hook` runs when a session tries to end and blocks a close-out that has not been reported in `HANDOFFS.md`, which is the handoff loop the framework depends on. It named `HANDOFFS.md` by its root path at three sites; once `bin/migrate-layout` moved the ledger to `methodology/HANDOFFS.md`, the hook opened a file that was no longer there, swallowed the error, and let the session end with no receipt and nothing said.""",
    r"""This tool's `--hook` runs when a session tries to end. If the session has closed out (the newest receipt in `HANDOFFS.md` is complete and was written during this session) but its final message is not the closing report (step 3G of `SESSION_RUNNER.md`), the hook blocks the end and tells the session to print the report; this is the handoff loop the framework depends on. The tool named `HANDOFFS.md` by its root path at three sites. Once `bin/migrate-layout` moved the ledger to `methodology/HANDOFFS.md`, the hook's attempt to open `HANDOFFS.md` at the root failed. The hook is built so that any error lets the session end (an error in a hook must never trap a session), so it let the session end without the report, printed nothing and logged nothing.""")
sub(r"""expects it to block an unreported close-out and name `methodology/HANDOFFS.md`;""",
    r"""expects it to block a close-out that has no closing report and name `methodology/HANDOFFS.md`;""")

# ---- 15/18: say plainly that the author's runs and the reader's count do not match
sub(r"""You counted 15/18 on the old head. I did not run the whole ratchet on the old head under those tools, so I have no count of my own to set beside it. I ran the gates' commands one by one, and every failure traced to points 1 to 3 above: point 1 stops the shell suite, point 2 is behind three gates (`layout-literals`, `layout-unit-tests` and `sync-layout-unit-tests`), and point 3 behind `dashboard-unit-tests`.""",
    r"""You counted 15/18 on the old head, which is three gates not passing. I did not run the whole ratchet on the old head under those tools, so I have no count of my own. I ran the gates' commands one by one: four failed (`layout-literals`, `layout-unit-tests` and `sync-layout-unit-tests`, all from point 2, and `dashboard-unit-tests`, from point 3), and point 1 stops the shell suite partway. That is at least four gates, not three, and I cannot say why your count differs from mine.""")

# ---- the dashboard: what is a choice, what "target" is, which tests are removed net
sub(r"""They are policy, not fixes, and you said they stay. Items (a) to (e) below are the ones that matter to a project or to your tests; the other changes in that range are not itemised,""",
    r"""Items (a) to (e) below are choices about what the dashboard does, not repairs of faults, and you said they stay. The other changes in that range are not itemised,""")
sub(r"""It skips a target that git already tracks, and it skips a brand-new file that the project's `.gitignore` does not cover; `--force` writes them anyway. So a sync""",
    r"""It skips a project's copy of the dashboard that git already tracks, and it skips a copy that would be a brand-new file the project's `.gitignore` does not cover. Each skip prints a message, and `--force` writes the copy anyway. So a sync""")
sub(r"""(e) Two of your tests are removed:""", r"""(e) Net, two of your tests are removed:""")
sub(r"""Your `TestCliRemedyProportionality` has three tests, and the series dropped all three with the class; the first is the one named above, and `2397f9a` restores the other two, which assert behaviour this branch keeps, as you wrote them.""",
    r"""`test_stale_warning_leads_with_the_project_scoped_remedy` is one of three tests in `TestCliRemedyProportionality`; the series dropped the whole class, and `2397f9a` restores the other two, which assert behaviour this branch keeps, as you wrote them.""")

# ---- the runner's token count: what was done, said as a plain action
sub(r"""the runner was read twice over in the agent's read tool, which then prints a token count for the whole input, and half of that is the runner's count.""",
    r"""I made a file that holds the runner's text twice and read it with the agent's read tool, which prints a token count for the whole file; half of that is the runner's count.""")

# ---- what the change does
sub(r"""A file other than the anchor can also exist in both places, for example a project's own product `CHANGELOG.md` at the root beside the framework's ledger of the same name under `methodology/`.""",
    r"""A file other than the tool's anchor can also exist in both places: for a tool anchored on the runner, for example, `CHANGELOG.md` can be both a project's own release notes at the root and the framework's ledger under `methodology/`.""")
sub(r"""Its own suite of 282 tests takes about 8 minutes (472 s on bash 5.2.37 and Python 3.12.15, 633 s on macOS's bash 3.2.57 and Python 3.9.6; two fast classes of it also run in `bin/tests.sh`), which is past""",
    r"""Its own suite of 282 tests takes 472 s (about 8 minutes) on bash 5.2.37 and Python 3.12.15 and 633 s (about 10 minutes) on macOS's bash 3.2.57 and Python 3.9.6 (two fast classes of it also run in `bin/tests.sh`), which is past""")
sub(r"""so a short ledger falls under 90% and fails (a project with a very short ledger must add entries first), and the apply is rolled back (exit 3), as is any step that fails before the commit.""",
    r"""so a short ledger falls under 90%, the apply fails and is rolled back (exit 3), and a project with a very short ledger must add entries first. Any other step that fails before the commit is rolled back the same way.""")

# ---- what the commits contain
sub(r"""Number the branch's 42 commits from the oldest. Of commits 22 to 33,""",
    r"""The commit numbers below count the branch's 42 commits from the oldest. Of commits 22 to 33,""")
sub(r"""archive piece""", r"""archive shard""", count=2)
sub(r"""conflicts in 17 places in each of the dashboard's two copies (`pr4-mergefile.sh`, with my fork's `main` as of `e7b389f`).""",
    r"""conflicts in 17 places in each of the dashboard's two copies (a separate trial merge, `pr4-mergefile.sh`, with my fork's `main` as of `e7b389f`; the rebase's 11 hunks above include none in the dashboard).""")
sub(r"""The trimmer is not: replaying its commit""", r"""The trimmer is not reviewed that way: replaying its commit""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 3: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
