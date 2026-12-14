#!/usr/bin/env python3
"""Draft 13 of the #99 description: the live text (draft 12) with exact-once edits.

  python3 build_draft13.py <live-body.md> <numbers.json> <out.md>

Refuses (exit 3) unless every old text occurs exactly once in the text as it stands when that edit is applied, and
unless no @@placeholder@@ is left at the end. Prints the byte size and each edit's byte effect.
"""
import json
import sys

live, numbers, out = sys.argv[1:4]
body = open(live, encoding="utf-8").read()
N = json.load(open(numbers, encoding="utf-8"))
edits = []


def edit(label, old, new):
    edits.append((label, old, new))


def section(label, start, end, new):
    """Replace from the heading `start` up to (not including) the heading `end`."""
    edits.append((label, ("SECTION", start, end), new))


# ---------------------------------------------------------------- the opening
edit("numbered items",
     "#96, #98, #102, #103 and #104 are my other open pull requests;",
     "#96, #98, #102, #103 and #104 are my other pull requests, which you merged on 2026-12-12;")
edit("evidence sentence",
     "the scripts and their saved output are in [my fork's evidence directory]",
     "the scripts are in [my fork's evidence directory]")
edit("evidence sentence 2",
     "(the `pr3`, `pr3b`, `pr4` and `pr4b` in their names are my own numbering, not pull request numbers).",
     "(the `pr3`, `pr3b`, `pr4` and `pr4b` in their names are my own numbering, not pull request numbers); the output saved there is from the previous head, and the figures below are from this one.")
edit("hash sentence",
     "except `c8b9ddd` and `e7b389f`, which are on my fork's `main`, and `63f8cf2`, the head of #98.",
     "except `c8b9ddd` and `e7b389f`, which are on my fork's `main`.")

# ---------------------------------------------------------------- new: what changed since the review
CHANGED = """## What changed since your review

Your comment of 2026-12-12 found five points that fail under macOS's own `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0. I reproduced each one and fixed it in a commit of its own. I then rebased the branch onto `main` (`85b8d40`, after the merges of #96, #98 and #102 to #104) and pushed it, so the head is now `a90490c`: 42 commits, 33 of them the earlier series replayed and nine new. The replay stopped five times, in 11 hunks (`.quality-gates.json` 4, `starter-kit/methodology_trim.py` 4, `tools/test_methodology_trim.py` 2, `bin/tests.sh` 1), each read on both sides; a merge of this head into `main` is clean (`git merge-tree`, exit 0).

1. **`bin/tests.sh`, `d4067a9`.** Bash 3.2 reads a heredoc body inside `$(...)` as shell text, so the one at your line 1669 did not parse (`bash -n` exits 2). Test 36's mutation script is now written to a temp file and run from there, as you suggested, and a new test, Test 38, refuses every heredoc opened inside `$(...)`: run on the old head's file it finds exactly that one site. (The trouble is wider than the `\\'` in your example: a body with an odd number of backticks in double quotes can be mangled with a clean `bash -n`.)
2. **`bin/check-layout-literals`, `9e5a628`.** Before Python 3.12 the ast gave the literal parts of an f-string the span of the whole f-string, so on 3.9 the cut in `starter-kit/context_budget.py` (at line 823 of the previous head, the f-string `≈{r['tokens']:,} tok`) landed inside the `≈`. A node inside an f-string is now read through its outermost f-string, whose span is right on every version. The report on this repository is byte-identical on 3.9.6 and 3.12.15, and four new tests hold it; the two failures in `tools/test_layout_resolver.py` and the one in `tools/test_sync_layouts.py` that had this cause are gone.
3. **The deep dashboard test, `dfc1f60`.** On 3.9 the 100,000 nested `not`s parse, and the reading, `['SESSION_NOTES.md']`, is right; the test accepts that or `None`, and still refuses an exception or any other answer.
4. **`--reverify`, `09fd1ba`.** A shard that `bin/migrate-layout` moved into `methodology/archive/` now reads as the same shard (`[REVERIFY_SHARD_MOVED]`, with the same L1, L2 and L3 verdict); a same-named shard anywhere else is still refused. Two trimmer tests and one that runs the real `bin/migrate-layout --apply` and then `--reverify` hold it. `7dc5659` regenerates the frozen proof template from your 1.9.0 trimmer, which is the regeneration you asked for.
5. **`close_out_report.py` (#96), `4a04978` and `c6faa4b`.** This branch now carries the tool: your 1.1.1 with its ledger found through the layout block the other tools carry (1.2.0), and 14 new tests. It stays canonical-only, as on `main`: a project copies it. A test copies it into a project migrated by the real `--apply`, runs its `--hook`, and expects it to block an unreported close-out and name `methodology/HANDOFFS.md`; with `main`'s copy the same test fails, the hook silent, as you said. `bin/check-layout-literals` reads 0 sites in this repository (it read your three).

Two more commits close the series. `8750d2b` raises six thresholds in `.quality-gates.json` to the counts the rebased branch measures. `a90490c` gives `tests-sh-passed` and `tests-sh-failed`, which share one run of `bin/tests.sh`, a `timeout_seconds` of 3600, as the two migration-suite gates already have: under macOS's bash 3.2 and Python 3.9 the shell suite takes 664 s at a moderate load, past the ratchet's 600 s default, and a gate that outlives its budget reads `unmeasured`. Before that commit the whole ratchet read 16/18 on your interpreters, those two gates unmeasured; after it, 18/18. The commit stands alone and can be dropped (the ratchet reports a changed `timeout_seconds` as a warning, not a refusal); dropping it returns the 16/18.

**On your interpreters**, the whole ratchet on `a90490c` reads 18/18, 0 fail, 0 unmeasured, and the shell suite alone 309 passed, 0 failed, 0 skipped. On the standard set (bash 5.2.37, Python 3.12.15) the same (the table under "Evidence"). Your count on the old head was 15/18.

"""

# ---------------------------------------------------------------- the decisions section
DECISIONS = """## What your answers settled, and what is still open

Your four answers settle what this description used to ask: you want the single directory; every dashboard change in item 2 stays, and so do the optional commits; one ledger entry for the whole pull request is fine; and with #98 merged the order is a rebase on `main`, which is done (above). Each item keeps what it costs, re-measured on this head, for whoever reads this later; the last item lists what is not in the branch yet.

1. **The single directory, which you want.** I wanted it for my own 12 projects, to clear the project root and show which files belong to the framework; I found no issue on your repository that asks for it. The 30 rows of `bin/_manifest.py` are 18 files at a project's root (11 that `bin/sync` keeps current, and 7 "seeds", which it writes once, when the project lacks them, and the project owns afterwards) and 12 documents under `docs/methodology/`. With the directory, all 30 sit in one place. That is the only benefit. It costs this repository: the code that decides a project's layout is copied into @@copies@@ files; @@acknowledged@@ lines name a file by its root path on purpose and carry a same-line comment, `# layout: ok -- <reason>` (the "acknowledged" count of `python3 bin/check-layout-literals`); 36 relative links became plain names in code spans (a relative link that is right in one layout is dead in the other); and `bin/migrate-layout` (1,457 lines) and its 282 tests are new. It costs projects: even a project that never moves receives 19 changed files at its next `bin/sync`, reads two framework files that are 244 bytes larger, and finds its framework documents naming one another by bare name (28 fewer lines name `docs/methodology/`), with a new paragraph, the third of `SESSION_RUNNER.md`, saying where to look. One known gap goes with this cost: an earlier copy of the ledger pre-commit hook passes a commit with no ledger entry once the ledger has moved (see "Known gaps"). The branch is 42 commits and adds 18,909 lines.
2. **The dashboard changes, which all stay.** These come with the earlier work in `518ac08`, and they are policy, not fixes; you said they stay. The other dashboard changes in `518ac08` (2.11.3 to 2.21.0) are not itemised here, except one that changes what it reports about your ratchet: since 2.21.0 it walks the gate manifest's history with `git log --first-parent`, so a merge no longer prints a loosening nobody made, and one made on a side branch is reported at the merge that carried it in. I will itemise the rest on request.
   - (a) The dashboard's `--sync` takes an optional directory: with one, it writes only that project; without one, every project it finds. It skips a target that git tracks, or a brand-new file the project's `.gitignore` does not cover, unless `--force` is given. Your pull request #73 made the stale-copy warning say `cp <canonical> <copy>`; this branch's warning says `--sync <directory>` instead. Both answer #67, which found that the old warning advised a `--sync` that rewrote 26 files across 25 repositories.
   - (b) `"methodology"` is no longer in `EXCLUDE_DIRS`, so a run of the dashboard over a directory of projects scores this repository too.
   - (c) How the dashboard recognises a project's installed copy of a framework tool is now one table, and the list of names (`FRAMEWORK_INSTALLED_SOURCE`) is derived from it; yours keeps the list and a separate signature table, with a test that they agree. The same 7 names are recognised either way, but the trimmer loses its signature fallback: a copy with no `TRIM_VERSION` line is no longer recognised. Every version of the trimmer in your history (22 commits, 1.5.0 to 1.9.0) has that line.
   - (d) Five new risk rows: two for a file past the limits I measured for an agent's file-read tool (256 KiB, past which the read is refused, and 25,000 tokens, past which it is cut short with a banner, counted at 2.27 bytes per token, the densest content measured); two for a file a session is told to read whole, a ledger or a backlog, when it is past that budget (with a lower severity if the project's own trimmer can archive it); and one that repeats the trimmer's own size trigger (192 KiB). The thresholds are my choices.
   - (e) Two of your tests are removed: `test_stale_warning_leads_with_the_project_scoped_remedy`, because (a) replaces the `cp` remedy it asserts, and `test_every_framework_installed_source_name_has_a_signature`, because (c) derives the list of names from the signature table, so the two cannot disagree. The other two tests of `TestCliRemedyProportionality` assert behaviour this branch keeps and are restored as you wrote them (`2397f9a`).
3. **The order, which is settled.** #98, #96 and #102 to #104 are merged, so this branch is a rebase on `main` rather than the other way round. Its trimmer is 1.10.0, numbered after your 1.9.0 (the trimmer here is your 1.9.0 with the layout changes on top); 1.9.1 is the number you asked for in #97 and is left free.
4. **Smaller choices, and what is not in the branch yet.**
   - `c82c6c5` drops a duplicated example command (84 B) from the runner (`SESSION_RUNNER.md`) so that it reads under its token ceiling. The same commit also re-records the runner's bytes-per-token ratio in `.context-budget.json`, as the note in that file asks when the file changes, which lets the runner grow 43 B more before the budget tool (`context_budget.py`) reports it over. That second change can be dropped on its own; the cut alone is enough to pass.
   - Ten commits remove references that only my fork can resolve, such as backlog and session codes in comments and messages: seven (`922d492` to `2c76631`) and a tail of three (`f37c752` to `1921a1e`). You said they stay. A merge commit or a rebase keeps them as separate commits and a squash folds them in. They are not exhaustive: some references of that kind remain, and 27 of the 42 commits end with a `(cherry picked from commit ...)` line that names a commit only my fork has.
   - No `CHANGELOG.md` entry and no change to `README.md` or `CLAUDE.md` (which list the files) is included; the 42 commits were made without your pre-commit hook, which would require a ledger entry in each. You said one entry for the whole pull request is fine; it is not in the branch yet. I have not changed the release version; release notes would be a separate pull request, as with #92.
   - Your two smaller points reproduce, and neither is in the branch yet. The 90% rename floor of `bin/migrate-layout` is checked only inside `--apply`, so the dry run cannot warn that a move would roll back, while `git log --follow` crosses a rename scored lower (an R085 one in my test). And the ledger header's link to `docs/methodology/HOW_TO_USE.md` stays at the old path: the dry run's only word about it is the single line "ledger: 35 mention(s) in 3 file(s)".

"""

DECISIONS = DECISIONS.replace("@@copies@@", N["copies"]).replace("@@acknowledged@@", N["acknowledged"])
section("decisions section", "## What I am asking you to decide\n", "The sections below give the detail", CHANGED + DECISIONS)
edit("detail sentence",
     "The sections below give the detail behind these four items and the evidence.",
     "The sections below give the detail behind these items and the evidence.")

# ---------------------------------------------------------------- size and cost
edit("size 1",
     "The branch adds 18,367 lines and removes 1,098 (`git diff --shortstat d50ce29 HEAD`).",
     "The branch adds 18,909 lines and removes 1,108 (`git diff --shortstat 85b8d40 HEAD`).")
edit("size 2",
     "with 2,540 lines added and 526 removed in all; 3 more changed files are the sources of seeds, which only a new project receives. The other 25 files, with 15,820 of the added lines (86%),",
     "with 2,564 lines added and 528 removed in all; 3 more changed files are the sources of seeds, which only a new project receives. The other 27 files, with 16,338 of the added lines (86%),")
edit("size 3",
     "About 37% of the added lines (6,883, in `fbcef39` and `1d93579`) are earlier work of mine that is not about the directory (`pr4-distribution.py` prints the split, `pr4b-facts.sh` the 37%).",
     "About 36% of the added lines (6,883, in `518ac08` and `7143b89`) are earlier work of mine that is not about the directory (`pr4-distribution.py` prints the split, `pr4b-facts.sh` the 36%).")
edit("cost timing", N["cost_old"], N["cost_new"])

# ---------------------------------------------------------------- what the change does
edit("resolver copies",
     "The block is copied into 10 tools and into the dashboard's identical copy, because the four tools a project receives (`methodology_dashboard.py`, `methodology_trim.py`, `context_budget.py`, `quality_ratchet.py`) are single files that import only the standard library; the six tools that stay in this repository carry the same block, so one test covers all 11. `python3 tools/test_layout_resolver.py` fails until all 11 copies equal `tools/layout_resolver.py`.",
     N["resolver_new"])
edit("migrate suite",
     "Its own suite of 280 tests takes about 6 minutes",
     "Its own suite of 282 tests takes about 6 minutes")

# ---------------------------------------------------------------- the commits
COMMITS_INTRO_OLD = "A suggested order for reading: `fbcef39`, then `41a1e58` (the foundation: the layout resolver, test projects in both layouts, `bin/check-layout-literals`, which finds a tool that names a file by its root path, and `NEW_LAYOUT`), then the rest in order. Of the last twelve commits, ten drop references that only my fork can resolve (decision 4); `fd43f70` corrects four stale statements in comments and gate reasons, and `9848b62` restores the two tests named in decision 2 (e) and raises their gate's floor by two (neither changes a code path)."
COMMITS_INTRO_NEW = "A suggested order for reading: `518ac08`, then `fd79898` (the foundation: the layout resolver, test projects in both layouts, `bin/check-layout-literals`, which finds a tool that names a file by its root path, and `NEW_LAYOUT`), then the rest in order. Of commits 22 to 33, ten drop references that only my fork can resolve (item 4); `2c18a36` corrects four stale statements in comments and gate reasons, and `2397f9a` restores the two tests named in item 2 (e) and raises their gate's floor by two (neither changes a code path). Commits 34 to 42 are the changes listed under \"What changed since your review\"."
edit("commits intro", COMMITS_INTRO_OLD, COMMITS_INTRO_NEW)
edit("bullet fbcef39a", "- **`fbcef39` (6 files, +6,187 / -552), earlier work.**", "- **`518ac08` (6 files, +6,187 / -552), earlier work.**")
edit("bullet fbcef39b", "(the shell suite's, 261 to 271, and the dashboard's, 229 to 354)", "(the shell suite's, 264 to 271, and the dashboard's, 229 to 354)")
edit("bullet 1d93579", "- **`1d93579` (4 files, +696 / -20), earlier work.**", "- **`7143b89` (4 files, +696 / -20), earlier work.**")
edit("bullet 7d87cb2", "it is built on the ratchet's layout commit `7d87cb2`.", "it is built on the ratchet's layout commit `12b7447`.")
edit("bullet d818ca1", "- **`d818ca1` (2 files, +5 / -2), a small change elsewhere.**", "- **`d0b0244` (2 files, +5 / -2), a small change elsewhere.**")
edit("bullet 07ec025", "- **One of your tests is rewritten** (`07ec025`):", "- **One of your tests is rewritten** (`3c00f16`):")
edit("bullet trimmer",
     "- **`62680cd` (5 files, +1,247 / -105), the trimmer.** Your 1.8.2 with the layout changes on top, named 1.9.0: it finds a ledger at the root or under `methodology/`, writes its archive piece beside it and proves the trim. Its tests go from 227 to 265, and some of them compare against a frozen copy of the proof template 1.8.2 writes (`tools/fixtures/trim-verify-template-1.8.2.sh`, 483 lines).",
     "- **`ecdc1e5` (5 files, +1,247 / -105), the trimmer.** Your 1.9.0 with the layout changes on top, named 1.10.0: it finds a ledger at the root or under `methodology/`, writes its archive piece beside it and proves the trim. Its tests go from 280 to 320 over the series, and some of them compare against a frozen copy of the proof template 1.9.0 writes (`tools/fixtures/trim-verify-template-1.9.0.sh`, 485 lines).")
edit("bullet dashboard whole file",
     N["wholefile_old"], N["wholefile_new"])

# ---------------------------------------------------------------- what a project sees
edit("12 projects", N["adopters_old"], N["adopters_new"])

# ---------------------------------------------------------------- evidence
section("evidence section", "## Evidence\n", "## What this does not show", N["evidence_new"])

# ---------------------------------------------------------------- limits
edit("limit: projects not mine",
     "the 12 are mine, and 10 carry versions of the framework's files that are in no history here.",
     "the 12 are mine, and 11 carry versions of the framework's files that are in no history here.")
edit("limit: machine",
     "- **Windows, your machine, a project's own CI:** this repository has no CI, so every check is local.",
     "- **Windows, your machine, a project's own CI:** I ran macOS's own bash 3.2.57, Python 3.9.6 and Apple git 2.54.0 on my machine, not yours; this repository has no CI, so every check is local.")

# ---------------------------------------------------------------- known gaps, each re-run on this head in scratch projects
edit("gaps intro",
     "These came from the 12 projects and are open:",
     "These came from the 12 projects. I re-ran each on this head, in scratch projects built with this branch's tools. All six still hold; the wording of three was wrong or too narrow in my earlier text and is corrected here.")
edit("gap old ledger",
     "- On a ledger in the old format (no month headings), the migration appends its entry at the end, out of order; `bin/check-ledger` fails on such a ledger before and after.",
     "- A ledger in an older format (its entry headings lack the `### YYYY-MM-DD · ` prefix) keeps its four `bin/check-ledger` findings after the move, as it had before; the migration adds its entry above the first dated entry and does not reformat the ledger.")
edit("gap hook warning",
     "- For the hook that `context_budget.py install-hook` writes, the migration warns that it \"will refuse the migration commit\". In fact the hook does not refuse it.",
     "- The migration warns that a hook that runs a moved tool \"will refuse the migration commit and the run will roll back\". In my runs the warning appeared and the migration went through anyway: with the hook that `context_budget.py install-hook` writes (it looks for the tool in both layouts) and with `.githooks/pre-commit` as it is on `main`.")
edit("gap hook fails open",
     "- An earlier copy of the ledger pre-commit hook of `SAFEGUARDS.md` keeps looking for the ledger at the root, so once the ledger moves it passes a commit with no ledger entry, without saying so. The migration reports such a hook and leaves it. The hook in this branch (`.githooks/pre-commit`) follows the ledger.",
     "- The ledger pre-commit hook as it is on `main` (`.githooks/pre-commit`), and any copy of it, looks for the ledger at the root, so once the ledger moves it passes a commit with no ledger entry, without saying so (in a test it refused such a commit before the move and passed it after). The migration reports such a hook and leaves it. The hook in this branch follows the ledger: in the same test it refused the commit after the move.")
edit("gap own files",
     "The migration lists the other files whose text mentions a moved name; the list is an upper bound, not the set that breaks.",
     "The migration lists, by kind (CI, hooks, tests, scripts, configuration, ledger, other), every file whose text mentions a moved name; in a test it listed two scripts that read moved files and a note that only names one, so the list is an upper bound, not the set that breaks.")
edit("item 1 hook sentence",
     "One known gap goes with this cost: an earlier copy of the ledger pre-commit hook passes a commit with no ledger entry once the ledger has moved (see \"Known gaps\").",
     "One known gap goes with this cost: the ledger pre-commit hook as it is on `main`, and any copy of it, passes a commit with no ledger entry once the ledger has moved (see \"Known gaps\").")

edit("tokens, as measured",
     "about 90 tokens at the runner's measured 2.81 bytes per token.",
     "about 87 tokens at the runner's measured 2.81 bytes per token.")

edit("migration suite time",
     "Its own suite of 282 tests takes about 6 minutes (two fast classes of it also run in `bin/tests.sh`), so the two gates that run it each set `timeout_seconds` to 3600.",
     "Its own suite of 282 tests takes about 8 minutes (472 s on bash 5.2.37 and Python 3.12.15, 633 s on macOS's bash 3.2.57 and Python 3.9.6; two fast classes of it also run in `bin/tests.sh`), which is past the ratchet's 600 s default on the older set, so the two gates that run it each set `timeout_seconds` to 3600.")

# ---------------------------------------------------------------- apply
text = body
log = []
for label, old, new in edits:
    if isinstance(old, tuple):
        _, start, end = old
        if text.count(start) != 1:
            print(f"REFUSED: {label}: start heading occurs {text.count(start)} times", file=sys.stderr); sys.exit(3)
        i = text.index(start)
        j = text.find(end, i + len(start))
        if j < 0 or text.count(end) != 1:
            print(f"REFUSED: {label}: end marker occurs {text.count(end)} times", file=sys.stderr); sys.exit(3)
        before = len(text.encode("utf-8"))
        text = text[:i] + new + text[j:]
    else:
        if text.count(old) != 1:
            print(f"REFUSED: {label}: old text occurs {text.count(old)} times", file=sys.stderr); sys.exit(3)
        before = len(text.encode("utf-8"))
        text = text.replace(old, new)
    log.append((label, len(text.encode("utf-8")) - before))
import re
left = re.findall(r"@@[a-z_]+@@", text)
if left:
    print("REFUSED: placeholders left:", sorted(set(left)), file=sys.stderr); sys.exit(3)
for k, v in N.get("fill", {}).items():
    pass
open(out, "w", encoding="utf-8").write(text)
for label, d in log:
    print(f"{d:+7d} B  {label}")
print(f"draft 12 {len(body.encode('utf-8')):,} B -> draft 13 {len(text.encode('utf-8')):,} B ({len(edits)} edits)")
