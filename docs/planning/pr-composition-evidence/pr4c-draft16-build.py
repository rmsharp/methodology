#!/usr/bin/env python3
"""Build draft 16 of the refreshed description of pull request 99, and its details document, from draft 15.

Usage:
  python3 pr4c-draft16-build.py pr4c-draft15.md pr4c-draft15-details.md pr4c-draft16.md pr4c-draft16-details.md <evidence dir>

Why it exists. Draft 15 is the live description. The branch has since gained four commits (`dda5cdf`, `51451fa`,
`baf09f2`, `f1fa1d2`: the move re-aims the links in a ledger's header, the dry run warns before an apply would be rolled
back, the migration suite's count in the ratchet, the one ledger entry), so the head, the counts that name 42 commits,
the two paragraphs that said these were "not in the branch yet" and the figures measured on `a90490c` are stale. Draft 15
was read by two readers of other models after a question test; its text is KEPT, and this script changes only what the four
commits make untrue, and adds only what a reader needs to decide about them. Every replacement must match exactly once
(or, where it says so, the stated number of times) or the script stops, and each figure that comes from a run is read
from the saved output of that run, never typed here.

Figures read from saved files in <evidence dir> (the `pr99-maintainer-comment-2026-12-12-evidence` directory):
  s490-suite-run-older.txt, s490-suite-run-newer.txt     the shell suite's own summary line on the head, under each set of tools
  s489-adopters-rows-skip-checks.json                     dry-run seconds, header links, agreement
No time is quoted for the head: the machine was busy while the suite was re-run (load average about 35, against 9 to 14 for the
664 s of the earlier run), so a new time would not compare, and the text says so.
"""
import json
import os
import re
import sys

src_desc, src_det, out_desc, out_det, EV = sys.argv[1:6]
desc = open(src_desc, encoding="utf-8").read()
det = open(src_det, encoding="utf-8").read()
n_edits = 0
DOC = "description"
LOG = []  # (document, section, old, new) for every edit, in order, written to the changes file


def where(text, i):
    h = [m.group(1).strip() for m in re.finditer(r"^#+\s+(.*)$", text[:i], re.M)]
    return h[-1] if h else "(opening)"


def sub(text, old, new, count=1):
    global n_edits
    c = text.count(old)
    if c != count:
        sys.exit("EDIT MISSED (%d matches, wanted %d): %r" % (c, count, old[:100]))
    n_edits += 1
    LOG.append((DOC, where(text, text.index(old)), old, new))
    return text.replace(old, new)


def between(text, start, end, new):
    """Replace the text from `start` up to (not including) `end`; each marker must occur exactly once."""
    global n_edits
    if text.count(start) != 1 or text.count(end) != 1:
        sys.exit("MARKER MISSED: %r / %r" % (start[:60], end[:60]))
    i, j = text.index(start), text.index(end)
    if j < i:
        sys.exit("MARKERS OUT OF ORDER: %r / %r" % (start[:60], end[:60]))
    n_edits += 1
    LOG.append((DOC, where(text, i), text[i:j], new))
    return text[:i] + new + text[j:]


def saved(name):
    return open(os.path.join(EV, name), encoding="utf-8").read()


def seconds(name):
    m = re.search(r"^seconds (\d+)$", saved(name), re.M)
    if not m:
        sys.exit("no 'seconds N' line in " + name)
    return int(m.group(1))


# ---- the figures that come from runs ------------------------------------------------------------------------------
for f in ("s490-suite-run-older.txt", "s490-suite-run-newer.txt"):
    if "Summary: 309 passed, 0 failed, 0 skipped" not in saved(f):
        sys.exit("%s does not end in 'Summary: 309 passed, 0 failed, 0 skipped'" % f)

rows = json.load(open(os.path.join(EV, "s489-adopters-rows-skip-checks.json"), encoding="utf-8"))
plans = [r for r in rows if r["new_dry"].get("status") == "ok"]
nothing = [r for r in rows if r["new_dry"].get("status") != "ok"]
assert len(rows) == 12 and len(plans) == 7 and len(nothing) == 5, (len(rows), len(plans), len(nothing))
assert all(r["agree"] for r in plans) and all(not r["new_dry"]["weak"] for r in plans)
LINKS = sum(r["new_dry"]["header_links"] for r in plans)
slower = sorted(round(r["new_dry"]["seconds"] - r["old_dry"]["seconds"], 1) for r in plans)
LO, HI = slower[0], slower[-1]
SLOWEST = max(r["new_dry"]["seconds"] for r in plans)
if (LINKS, LO, HI, SLOWEST) != (29, 1.5, 3.7, 17.6):
    sys.exit("the adopters' rows read %r, not (29, 1.5, 3.7, 17.6): rewrite the sentences that quote them" % ((LINKS, LO, HI, SLOWEST),))


DET_NEW = "pr4c-draft16-details.md)"

# =====================================================================================================
# THE DESCRIPTION
# =====================================================================================================
d = desc

# -- the names, and the head ------------------------------------------------------------------------------------------
d = sub(d, "`a90490c` is this branch's head after the rebase.",
        "`a90490c`, the branch's 42nd commit, was its head after the rebase; `f1fa1d2`, the 46th, is its head now.")
d = sub(d, "pr4c-draft15-details.md)", DET_NEW, count=2)

# -- what I ask of you ------------------------------------------------------------------------------------------------
d = sub(d, "the dry run does not warn of it. Should the floor drop to 50%",
        "the dry run now rehearses the commit and warns of exactly those moves before anything is applied. Should the floor drop to 50%")
d = sub(d, "Item 4 under \"What your answers settled\" gives an example.\n3.",
        "Item 4 under \"What your answers settled\" gives an example. The floor is one constant, so either answer is a one-line change.\n3.")
d = sub(d, "3. For the link in the ledger header, whether the move rewrites it or the dry run only names it; and whether the two smaller fixes go in this branch or in a follow-up (item 4 there).",
        "3. Whether the two smaller fixes you listed stay in this branch or become a follow-up: the dry run's warning (`51451fa`) and the move's rewrite of the links in a ledger's header (`dda5cdf`) are one commit each (item 4 there).")

# -- what changed since your review ----------------------------------------------------------------------------------
d = sub(d, "The branch is 42 commits up to its head `a90490c`: 33 of the earlier series replayed and nine new, one each for points 1 to 3, two each for points 4 and 5, and two about the ratchet, described after the five points.",
        "The branch is 46 commits up to its head `f1fa1d2`: 33 of the earlier series replayed and thirteen new: one each for points 1 to 3, two each for points 4 and 5, two about the ratchet (described after the five points), and four more (the dry run's warning, the rewrite of a ledger header's links, the new count of the migration suite's gate, and the one ledger entry), described under item 4 of \"What your answers settled\".")
d = sub(d, "Two more commits close the series, and both are about what the ratchet can say.",
        "Two more commits are about what the ratchet can say.")

# -- the time budget: the suite was timed again on the head -----------------------------------------------------------
d = sub(d, "takes 664 s at a moderate load (309 tests, all passing; `s485-shell-suite-under-older-interpreters-8750d2bf.txt`), which is past 600 s.",
        "takes 664 s at a moderate load (309 tests, all passing; `s485-shell-suite-under-older-interpreters-8750d2bf.txt`, measured on `8750d2b`, the commit before this one), which is past 600 s.")

# -- the result, the readings -----------------------------------------------------------------------------------------
d = sub(d, "The whole ratchet on `a90490c` reads 18/18", "The whole ratchet on `f1fa1d2` reads 18/18")
d = sub(d, "**The three readings, side by side**", "**The four readings, side by side**")
d = sub(d, "| `a90490c` | 18/18 |",
        "| `a90490c`, with the time budget | 18/18 |\n| `f1fa1d2`, the head | 18/18 |")

# -- what your answers settled ---------------------------------------------------------------------------------------
d = sub(d, "the last item lists what is not in the branch yet.",
        "the last item lists the smaller choices, including what became of your last paragraph's two points.")
d = sub(d, "139 lines name a file", "143 lines name a file")
d = sub(d, "(0 sites, 139 acknowledged lines)", "(0 sites, 143 acknowledged lines)")
d = sub(d, "What the 0 and the 139 show", "What the 0 and the 143 show")
d = sub(d, "(1,457 lines) and its 282 tests", "(1,631 lines) and its 304 tests")
d = sub(d, "The branch is 42 commits and adds 18,909 lines;", "The branch is 46 commits and adds 19,362 lines;")
d = sub(d, "4. **Smaller choices, and what is not in the branch yet.**", "4. **Smaller choices, and your last paragraph's two points.**")
d = sub(d, "27 of the 42 commits end with", "27 of the 46 commits end with")

CHANGELOG_BULLET = (
    "   - One `CHANGELOG.md` entry for the whole pull request, which you said is fine, is the branch's last commit, `f1fa1d2`: "
    "it says what the branch adds and what it leaves alone, so the merge adds one ledger entry, not one per commit. No change to `README.md` or "
    "`CLAUDE.md` (which list the files) is included, and the 46 commits were made without your pre-commit hook, which would require a "
    "ledger entry in each. I have not changed the release version; release notes would be a separate pull request, as with #92.\n")
d = between(d, "   - No `CHANGELOG.md` entry and no change to `README.md` or `CLAUDE.md`", "   - Your two smaller points", CHANGELOG_BULLET)

SMALLER = (
    "   - Your two smaller points (the last paragraph of your comment of 2026-12-12, \"Smaller, for later\") reproduced, and both are now in the branch, "
    "one commit each, so either can be dropped or moved to a follow-up without the other: the dry run's warning (`51451fa`) and the rewrite of the "
    "links in a ledger's header (`dda5cdf`). `baf09f2` raises `migrate-layout-unit-tests` from 282 to 304, the count its suite now passes at (the two "
    "commits add 22 tests, 14 and 8, so dropping one of them also lowers that number by its tests), so a deleted test leaves the count one short, which the ratchet reads as a fail. Neither affects a project that does not "
    "migrate.\n"
    "   - **The dry run warns before an apply would be rolled back (`51451fa`).** The migration computed each move's similarity only inside `--apply`, "
    "so a project with a short ledger, where the new entry is a large part of the file, got a clean dry run and then an apply that rolled back and "
    "said to migrate after the ledger has more entries. The dry run now makes the apply's commit in a throwaway clone of the project, reads git's own "
    "score for each move, and names every move under the floor, with the reason the apply would give, before anything is written: a WARNING in the "
    "text report and `rename_check` in the JSON report. It still exits 0, because a dry run reports and the apply is what refuses. The clone shares "
    "the project's objects and adds none. On my 7 projects that have a move to plan, a dry run took %s to %s s longer than before (the slowest dry run "
    "took %s s; the 4 projects with nothing to move, where no rehearsal runs, also read about 1 s longer, so part of that is not the rehearsal). Eight new tests, all red before the commit; one of them asserts that the dry run's list is "
    "the list the apply then rolls back on (`test_a_ledger_too_small_to_take_its_entry_is_named_before_the_apply_and_the_apply_says_the_same`). "
    "On those 7 the dry run and the apply agree: no warning, no rollback (`s489-adopters-table-skip-checks.txt`). None has a ledger short enough to "
    "fall under the floor, so the warning itself is shown by the tests and not by a real project.\n"
    "   - **The move re-aims the links in a ledger's header (`dda5cdf`).** After a move, the links in the header of `CHANGELOG.md` and `HANDOFFS.md` "
    "that point into `docs/methodology/` or `docs/archive/` were dead, and the dry run's only word about them was a count of all the ledger's "
    "mentions. A header is not an entry, so the move now rewrites its links to the files it moves, and the dry run lists each one; no entry, "
    "example inside a code fence, URL or link to a file that does not move is touched. Fourteen new tests, 12 of the first 13 red on the unchanged "
    "tool. On my 7 projects with a plan, the number of lines the apply changed in their ledgers equals the number of links the dry run had listed, "
    "project by project, %d in all (`s489-adopters-table-skip-checks.txt`); the lines were counted, not compared one by one.\n"
    "   - **The floor is still open.** A floor of 90%% refuses a move that changes 8 of a file's 60 lines (85%% similar), and a floor of 50%% lets it "
    "through; in my test `git log --follow` still reached the history across that 85%% move (`checks-output.txt` in "
    "`docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`), and 50%% is git's own default for `--follow`, so a floor of 50%% would refuse only "
    "a move that git itself would not follow. The 90 came from my own plan for the migration, not from where `--follow` stops working. A floor of "
    "50%% lets a project with a short ledger migrate now; a floor of 90%% makes it wait, and the dry run now says so first. I have not chosen the "
    "floor: tell me which you want. It is one constant (`RENAME_FLOOR`, `bin/migrate-layout:81`), and changing it moves the warning, the rollback "
    "and the apply's message together.\n") % (("%.1f" % LO), ("%.1f" % HI), ("%.1f" % SLOWEST), LINKS)
d = between(d, "   - Your two smaller points (the last paragraph of your comment of 2026-12-12", "\n## Evidence", SMALLER)

# -- evidence ---------------------------------------------------------------------------------------------------------
d = sub(d, "`pr4c`, `draft15` and `s485` in the file names are my own numbering",
        "`pr4c`, `draft15`, `draft16`, `s485`, `s489` and `s490` in the file names are my own numbering")
d = sub(d, "and `pr4c-draft15-facts-output.txt` the line counts quoted from `518ac08`, the commit count and the runner's token ceiling.",
        "and `pr4c-draft16-facts-output.txt` the line counts quoted from `518ac08`, the commit count, the four commits after `a90490c` and the runner's token ceiling.")
EVID_OLD_START = "- `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/` holds the runs of the whole ratchet and the shell suite's timing:"
EVID_NEW = (
    "- `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/` holds the runs of the whole ratchet and the shell suite's timing: "
    "`s489-gate-run-older-f1fa1d23.txt` and `s489-gate-run-standard-f1fa1d23.txt` for this head, under macOS's tools and the newer tools; "
    "`s485-gate-run-older-a90490cc.txt` and `s485-gate-run-standard-a90490cc.txt` for `a90490c`; "
    "`s485-gate-run-older-8750d2bf-16of18-shell-suite-unmeasured.txt` for its parent `8750d2b`; "
    "`s485-shell-suite-under-older-interpreters-8750d2bf.txt` for the suite's timing on `8750d2b` (not repeated on this head: the machine was busy with other work while the suite was re-run, so a new time would not compare), and `s490-suite-run-older.txt` and `s490-suite-run-newer.txt` for the suite's own summary on this head under each set of tools; "
    "`s490-ratchet-compare-output.txt` for the comparison of every commit's thresholds with its parent's; "
    "`s490-claims-light-output.txt` for the link check, the scanner, the resolver block's tests and a trial merge into upstream's tip; and "
    "`s489-adopters-table-skip-checks.txt` and `s489-adopters-table-with-checks.txt` for the dry runs and applies on my 12 projects "
    "(`s489-adopters-dry-run-vs-apply.py` is the method). This head differs from `a90490c` in four files only (`bin/migrate-layout`, "
    "`tools/test_migrate_layout.py`, `.quality-gates.json` and `CHANGELOG.md`); the checks of the five points (`pr4c-why-effective.sh`) were "
    "run again on it, since two of them run `bin/migrate-layout`: `pr4c-draft16-why-effective-output.txt`.\n")
d = between(d, EVID_OLD_START, "\nEach check ran in a fresh `--no-local` clone", EVID_NEW)
d = sub(d, "`pr4b-claims.sh` runs them all (about 40 minutes; its output on this head is `pr4c-claims-output.txt`; its last section, a comparison with the then-open #98 and #96, no longer applies).",
        "`pr4b-claims.sh` runs them all (about 40 minutes; its output, on `a90490c`, is `pr4c-claims-output.txt`; its last section, a comparison with the then-open #98 and #96, no longer applies). Upstream's column and the rows' commands are from that run; the column for this head is from the runs named in the previous list, since the four newest commits touch none of what the rest of that script measures.")
d = sub(d, "| What it shows | Command | upstream `85b8d40` | this branch `a90490c` |",
        "| What it shows | Command | upstream `85b8d40` | this branch `f1fa1d2` |")
d = sub(d, "(664 s for the suite)", "(664 s for the suite, measured on `8750d2b`)")
d = sub(d, "0 refusals over 42 commits", "0 refusals over 46 commits")
d = sub(d, "after all 42 commits", "after all 46 commits")
d = sub(d, "`migrate-layout-unit-tests` (282)", "`migrate-layout-unit-tests` (304)")
d = sub(d, "`a90490c` is the head tested, and the old head",
        "`f1fa1d2` is the head tested, and the old head")

# -- known gaps: re-run on the head
d = sub(d, "and I re-ran each on this head in temporary test projects built with this branch's tools.",
        "and I re-ran each on this head in temporary test projects built with this branch's tools (`pr4c-draft16-gaps-output.txt`).")

# -- what this does not show ------------------------------------------------------------------------------------------
d = sub(d, "- **Any project that is not mine:**",
        "- **A real project whose ledger is too short:** none of my 12 projects has a ledger short enough to fall under the rename floor, so what the dry run's warning does for such a project, and the rollback that follows an apply of it, is shown by tests that build one and not by a project.\n- **Any project that is not mine:**")

open(out_desc, "w", encoding="utf-8").write(d)

# =====================================================================================================
# THE DETAILS DOCUMENT
# =====================================================================================================
t = det
DOC = "details"
t = sub(t, "branch `feat/methodology-directory`, head `a90490c`)", "branch `feat/methodology-directory`, head `f1fa1d2`)")
t = sub(t, "(`pr4-distribution.py` prints the split, `pr4b-facts.sh` the 36%)",
        "(`pr4-distribution.py` prints the split, on this head in `pr4c-draft16-distribution-output.txt`, and `pr4b-facts.sh` the 36%)")
t = sub(t, "The branch adds 18,909 lines and removes 1,108", "The branch adds 19,362 lines and removes 1,108")
t = sub(t, "The other 27 files, with 16,338 of the added lines (86%; 2,564 + 7 + 16,338 = 18,909)",
        "The other 28 files, with 16,791 of the added lines (87%; 2,564 + 7 + 16,791 = 19,362)")

T_REHEARSAL = (
    "  - *The dry run rehearses the apply's commit (`51451fa`).* It clones the project with `git clone --shared` into a temporary directory (the "
    "clone reads the project's objects where they are and writes its own new ones in its own directory, so the project is not written to: the "
    "tool's own test compares `git count-objects -v` before and after a dry run), makes the same moves, writes the same rewritten files, and reads "
    "git's rename scores for them. Every tracked move that git does not call a rename, or calls one below `RENAME_FLOOR` (90), is named with the "
    "reason the apply would give; for the ledger, the reason adds that it is too small to take its entry and how many bytes it holds. The text report "
    "opens the list with a WARNING; the JSON report carries `rename_check` (`ran`, `floor`, `weak`, and `skipped` or `error` when the rehearsal did "
    "not run). The exit code stays 0 for a dry run. A run that is refused, and an `--apply`, skip the rehearsal (the apply scores its moves itself, "
    "with the same function, `weak_moves`, so the dry run's list and the apply's message cannot differ); when the clone cannot be made the dry run "
    "says so and the apply scores the moves as before. Cost, from the dry runs on my 12 projects (`s489-adopters-table-skip-checks.txt`): the 7 "
    "projects with a move to plan took %s to %s s longer than with the tool before the commit; 4 of the 5 with nothing to do, where the rehearsal does not "
    "run, read %s to %s s longer and the fifth (a dry run of about 12 s) 0.9 s shorter, so part of the difference is not the rehearsal and I did not separate it.\n"
    "  - *The move re-aims the links in a ledger's header (`dda5cdf`).* A ledger written from an older seed has links in its header (everything "
    "before the first entry that is outside a code fence) to files under `docs/methodology/` and, after a trim, to archive shards in `docs/archive/`. "
    "After a move those links were dead. In `CHANGELOG.md` and `HANDOFFS.md` every link that points to a file the move takes is now re-aimed "
    "relative to where the ledger will be: a link written from the project's root stays written from the root, a percent-encoded one stays "
    "encoded, a `#fragment` is kept. The first entry and everything after it, an example inside a code fence (the seed's example receipt sits in a "
    "four-backtick fence), a URL and a link to a file that does not move are left alone. `SESSION_NOTES.md` has no entries and its seed has no such "
    "link, so it is not read. A `HANDOFFS.md` whose header cannot be told from its receipts (a code fence that never closes) is left as it is and the "
    "plan goes ahead; for `CHANGELOG.md` that fence still refuses the plan, as before. The dry run lists each link it will change (`ledger_links` in "
    "the JSON report), the ledger's one entry says how many were rewritten, and the count of ledger mentions leaves those lines out. On my 12 projects "
    "the number of lines the apply changed in the ledgers equals the number of links the dry run listed, project by project, 29 in all: 5 are links to "
    "`docs/methodology/FRAMEWORK_APPARATUS.md#the-action-ledger` and 24 are links to archive shards and their proof scripts, which is the shape of the "
    "pointer block the trimmer writes. With the tool's own before-and-after checks on, the five projects that had links applied with exit 0.\n"
) % (("%.1f" % LO), ("%.1f" % HI), ("%.1f" % min(round(r["new_dry"]["seconds"] - r["old_dry"]["seconds"], 1) for r in nothing if r["new_dry"]["seconds"] < 5)),
      ("%.1f" % max(round(r["new_dry"]["seconds"] - r["old_dry"]["seconds"], 1) for r in nothing if r["new_dry"]["seconds"] < 5)))
t = sub(t, "  - *It checks itself.*", T_REHEARSAL + "  - *It checks itself.*")
t = sub(t, "and a project with a very short ledger must add entries first.",
        "and a project with a very short ledger must add entries first; the dry run says so before the apply (the next bullet).")
t = sub(t, "Its own suite of 282 tests takes 472 s (about 8 minutes) on bash 5.2.37 and Python 3.12.15 and 633 s (about 10 minutes) on macOS's bash 3.2.57 and Python 3.9.6",
        "Its own suite had 282 tests when I timed it, and took 472 s (about 8 minutes) on bash 5.2.37 and Python 3.12.15 and 633 s (about 10 minutes) on macOS's bash 3.2.57 and Python 3.9.6 (`pr4c-migrate-suite-times.txt`); it has 304 now and I have not timed it again")
t = sub(t, "The commit numbers below count the branch's 42 commits from the oldest: commits 22 to 33 are `922d492` to `1921a1e`, and commits 34 to 42 are `d4067a9` to `a90490c`.",
        "The commit numbers below count the branch's 46 commits from the oldest: commits 22 to 33 are `922d492` to `1921a1e`, commits 34 to 42 are `d4067a9` to `a90490c`, and commits 43 to 46 are `dda5cdf` to `f1fa1d2`.")
t = sub(t, "Commits 34 to 42 are the changes listed under \"What changed since your review\".",
        "Commits 34 to 42 are the changes listed under \"What changed since your review\"; commits 43 to 46 are the four listed in the last bullet below.")
T_COMMITS = (
    "- **`dda5cdf` (2 files, +299 / -27), `51451fa` (2 files, +173 / -13), `baf09f2` (1 file, +1 / -1) and `f1fa1d2` (1 file, +21), commits 43 to 46.** "
    "The first two are your \"Smaller, for later\" points (the move's rewrite of a ledger header's links, and the dry run's rehearsal; both are described under "
    "\"What the change does\"), with 14 and 8 new tests in `tools/test_migrate_layout.py` (`TestAMoveRewritesTheLinksInTheLedgerHeaders` and "
    "`TestTheHeaderOfALedgerFollowsTheMove`; `TestWhichMovesWouldBeRolledBack` and `TestTheDryRunScoresTheMoves`). `baf09f2` raises "
    "`migrate-layout-unit-tests` from 282 to 304, the count the suite then passes at. `f1fa1d2` is the one `CHANGELOG.md` entry, the branch's last commit.\n")
t = sub(t, "the layout hunks only.\n\n## What a project sees", "the layout hunks only.\n" + T_COMMITS + "\n## What a project sees")
open(out_det, "w", encoding="utf-8").write(t)

def render(old, new):
    o, n = old.strip(), new.strip()
    if len(o) <= 140 and len(n) <= 220:
        return None
    return o, n


small, big = [], []
for doc, sec, old, new in LOG:
    (small if render(old, new) is None else big).append((doc, sec, old, new))
out = ["# What draft 16 changes in the live description of pull request 99 (and in its details document)\n",
       "Generated by `pr4c-draft16-build.py` from draft 15, which is the live text. Every other character of both documents is unchanged. "
       "%d edits: %d short substitutions, then %d longer passages.\n" % (len(LOG), len(small), len(big)),
       "## Short substitutions (old -> new)\n"]
for doc, sec, old, new in small:
    out.append("- [%s, under \"%s\"] `%s` -> `%s`" % (doc, sec, old.strip().replace("\n", " "), new.strip().replace("\n", " ")))
out.append("\n## Longer passages (the new text in full; the old text is in draft 15)\n")
for k, (doc, sec, old, new) in enumerate(big, 1):
    out.append("### %d. [%s, under \"%s\"], replaces %d B with %d B\n" % (k, doc, sec, len(old.encode("utf-8")), len(new.encode("utf-8"))))
    out.append("Old (first 200 characters): " + old.strip().replace("\n", " ")[:200] + " ...\n")
    out.append(new.strip() + "\n")
open(os.path.join(os.path.dirname(os.path.abspath(out_desc)), "pr4c-draft16-changes.md"), "w", encoding="utf-8").write("\n".join(out) + "\n")

print("edits applied: %d; description %d B, details %d B" % (n_edits, len(d.encode("utf-8")), len(t.encode("utf-8"))))
print("header links %d; dry run %s to %s s longer on the 7, slowest %s s" % (LINKS, LO, HI, SLOWEST))
