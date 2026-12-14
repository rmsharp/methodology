#!/usr/bin/env python3
"""Fifth stage for the refreshed description of pull request 99: the fourth clarity pass.

Usage, the five stages in order:
  python3 pr4c-draft14-build.py    pr4c-draft13.md  s1.md
  python3 pr4c-draft14-clarity.py  s1.md            s2.md
  python3 pr4c-draft14-clarity2.py s2.md            s3.md
  python3 pr4c-draft14-clarity3.py s3.md            s4.md
  python3 pr4c-draft14-clarity4.py s4.md            pr4c-draft14.md

Every edit must match exactly once or the script stops and writes nothing.

Why it exists. A fourth cold reader, given only the file after the third pass, found nine
defects, down from 38, about 35 and 14 in the three earlier reads. The opening sentence said all
five points failed "when run with the tools macOS ships" and the next sentence said points 4 and
5 are not about those tools; "sets up" and "ledger entry" meant a row of the trimmer's `LEDGERS`
table where everywhere else a ledger entry is an entry written in a ledger; the CHANGELOG.md
example called the ledger the framework's when it is the project's; "it" switched between the
change, the project and the branch's documents; the rule for a moved shard was not stated; the
pre-commit hook was said to be changed by this branch without naming the commit; Test 36 was
not said to check anything. Facts checked before editing: `moved_into_new_layout` in
`methodology_trim.py` accepts exactly one difference (the proof names the shard in the legacy
archive directory, it is now in the new one, and the file name is the same); `git log
85b8d403..HEAD -- .githooks/pre-commit` shows `12b7447` as the commit that changes what the hook
does (two later commits only reword comments); Test 36's own title is "no early-exiting consumer
decides a fail arm, so a flake cannot read a defect as a pass"."""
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


# ---- the opening: whose run, and which points are about the tools
sub(r"""Your comment of 2026-12-12 listed five points where this branch fails when run with the tools macOS ships:""",
    r"""Your comment of 2026-12-12 listed five points where this branch failed in your run with the tools macOS ships:""")
sub(r"""points 4 and 5 are faults in what a migration does to a project. On the old head""",
    r"""points 4 and 5 are faults in what a migration does to a project, which your run found too. On the old head""")

# ---- point 1: what Test 36 checks
sub(r"""The heredoc at your line 1669 is in Test 36, which edits a copy of a file on purpose to show that the test fails when it should; the heredoc holds the editing script, and its body contains `\'`, which bash 3.2 could not parse (`bash -n` exits 2).""",
    r"""The heredoc at your line 1669 is in Test 36, which checks that no pipe in the suite (`cmd | grep -q`, say) can turn a defect into a pass. To show that it can fail, Test 36 edits a copy of a file on purpose; the heredoc holds that editing script, and its body contains `\'`, which bash 3.2 could not parse (`bash -n` exits 2).""")

# ---- point 3: a LEDGERS row, said as one
sub(r"""One test gives it a trimmer file that sets up `SESSION_NOTES.md` and then a line nested 100,000 levels deep (`X = not not not ... 1`), to prove that a file Python cannot parse neither crashes the dashboard nor makes it guess.""",
    r"""One test gives it a trimmer file that lists `SESSION_NOTES.md` in its `LEDGERS` table and then has a line nested 100,000 levels deep (`X = not not not ... 1`), to prove that a trimmer file Python cannot parse does not crash the dashboard and does not make it guess an answer.""")
sub(r"""(it has a `SESSION_NOTES.md` ledger entry in its own copy of the trimmer, version 1.8.1)""",
    r"""(its own copy of the trimmer, version 1.8.1, lists `SESSION_NOTES.md` in its `LEDGERS` table)""")

# ---- point 4: the one difference that is accepted
sub(r"""Now `--reverify` accepts a shard that the migration moved as the same shard, says so in a line named `REVERIFY_SHARD_MOVED`, and gives the verdict it gave before the move; a shard of the same name anywhere else is still refused.""",
    r"""Now `--reverify` accepts the one difference the migration makes: the proof names the shard in the old archive directory (`docs/archive/`) and the shard is in `methodology/archive/` under the same file name. It says so in a line named `REVERIFY_SHARD_MOVED` and gives the verdict it gave before the move. A shard that differs from the one the proof names in any other way (another directory, or another file name) is still refused.""")

# ---- point 5: one fact per sentence
sub(r"""`close_out_report.py` (1.1.1) was added by #96, which you merged, and reaches this branch through the rebase; `4a04978` makes it 1.2.0: its ledger is found by the same layout code the other tools carry (described under "What the change does"), with 14 new tests.""",
    r"""`close_out_report.py` (version 1.1.1) was added by #96, which you merged, and reaches this branch through the rebase. `4a04978` makes it 1.2.0: it finds its ledger with the same layout code the other tools carry (described under "What the change does"), and adds 14 tests.""")

# ---- item 1: who "it" is; which commit changed the hook
sub(r"""*It costs projects,* even one that never moves. Its next `bin/sync` brings 19 changed files, a larger change to review than that sync would otherwise be. The two framework files it must read whole are 244 bytes larger (see "What it costs to use"). And its framework documents name one another""",
    r"""*It costs projects,* even one that never moves. That project's next `bin/sync` brings 19 changed files, a larger change to review than that sync would otherwise be. The two framework files a session in it must read whole are 244 bytes larger (see "What it costs to use"). And the project's framework documents name one another""")
sub(r"""the hook in this branch, `.githooks/pre-commit`, follows the ledger,""",
    r"""the hook in this branch, `.githooks/pre-commit`, follows the ledger (it was changed in `12b7447`, the layout commit for the hook and the ratchet),""")
sub(r"""The hook in this branch (`.githooks/pre-commit`) follows the ledger:""",
    r"""The hook in this branch (`.githooks/pre-commit`, changed in `12b7447`) follows the ledger:""")

# ---- item 2 (d): the 192 KiB row, as separate facts
sub(r"""One repeats the trimmer's own size trigger (192 KiB), so that the dashboard says a ledger is within 64 KiB of the 256 KiB point, where a read returns nothing at all, before that point is reached.""",
    r"""One row repeats the trimmer's own size trigger, 192 KiB. A read of a file past 256 KiB returns nothing at all, and 192 KiB is 64 KiB short of that, so the dashboard warns that a ledger is close to that point before it is reached.""")

# ---- what the change does: whose ledger, and which cases refuse
sub(r"""A file other than the tool's anchor can also exist in both places: for a tool anchored on the runner, for example, `CHANGELOG.md` can be both a project's own release notes at the root and the framework's ledger under `methodology/`. If the runner is under `methodology/` and not at the root, the tool treats the copy under `methodology/` as the framework's and leaves the other alone; otherwise it refuses.""",
    r"""A file other than the tool's anchor can also exist in both places. For a tool anchored on the runner, for example, `CHANGELOG.md` can be a project's own release notes at the root and also the project's ledger under `methodology/`. If the runner is under `methodology/` and not at the root, the tool takes the copy under `methodology/` as the one it should read and leaves the copy at the root alone. If the runner is at the root, or in both places, the tool refuses.""")

open(dst, "w", encoding="utf-8").write(t)
print("clarity pass 4: %d edits, %d B" % (n_edits, len(t.encode("utf-8"))))
