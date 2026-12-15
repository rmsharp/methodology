# Answer key for the question test of draft 15

Written from the repository and the saved evidence BEFORE any reader saw the text, so that a wrong answer points at a
passage that misled and not at a key written to match the text. Each answer names its source. The questions are in
`pr4c-draft15-questions.md` (the same text the readers got).

1. **15 of 18 pass.** `layout-literals` FAILS (its command exits 2: the scanner stops on an f-string under Python 3.9;
   point 2). `tests-sh-passed` and `tests-sh-failed` are UNMEASURED (the shell suite stops at the syntax error of point 1
   before it prints its summary line, so their extraction matches nothing). Source: `pr4c-old-head-ratchet-output.txt`.
2. A unit-test gate's measurement is the number on the `Ran N tests` line, which counts the tests that ran and not the
   tests that passed; green and red are carried by `tests-sh-passed`, which was unmeasured. Source: `.quality-gates.json`
   (the `extract` on those gates) and the dashboard gate's own `why`.
3. A heredoc inside `$(...)` at line 1669 of the old head's `bin/tests.sh` (in Test 36) whose body contains `\'`, which
   bash 3.2 reads as shell text: a syntax error (`bash -n` exits 2, reported at line 1856); bash runs a script as it
   reads it, so the tests before ran and none after. The fix writes that script to a temp file. Test 38 holds it; it
   refuses a heredoc opened on a line inside `$(...)` anywhere in the file; it cannot see a heredoc whose `$(` was opened
   on an earlier line. (It also keeps two controls; the dirty one shows the hazard is wider than `\'`.) Source:
   `pr4c-why-effective-3-output.txt`, `bin/tests.sh` on both heads.
4. Python before 3.12 reports wrong start and end places inside an f-string; the scanner cut line 823 of
   `starter-kit/context_budget.py` (`≈{r['tokens']:,} tok`) in the middle of the 3-byte character `≈` and stopped with a
   decoding error (exit 2). The new scanner judges a piece inside an f-string on the text of the whole f-string, whose span is right on every
   version. Requiring 3.12 would make the scanner unusable on the Python a Mac ships (3.9). Source:
   `pr4c-why-effective-2-output.txt`, `bin/check-layout-literals`.
5. Both are correct. Python 3.12 cannot parse the 100,000-deep line, so the dashboard answers "don't know" (`None`);
   Python 3.9 can, so it reads the `LEDGERS` table and answers `['SESSION_NOTES.md']`. The TEST was changed (it now
   accepts either answer and still fails on an exception or any other answer); the dashboard is unchanged. Source:
   `pr4c-why-effective-4-output.txt`, `tools/test_methodology_dashboard.py`.
6. It accepts one difference: the proof names the shard in `docs/archive/` and the shard is in `methodology/archive/`
   under the same file name; it prints `REVERIFY_SHARD_MOVED` and gives the verdict it gave before the move. It still
   refuses any other directory, any other file name, and a shard with no proof beside it. Only that, because a same-named
   shard in another directory may belong to another ledger and the proof's verdict would then say nothing about either
   file. Source: `bin/methodology_trim.py` / `starter-kit/methodology_trim.py` `--reverify`, `pr4c-why-effective-2-output.txt`.
7. The hook opened `HANDOFFS.md` at the root, which had moved to `methodology/HANDOFFS.md`; it is built so any error
   lets the session end, so the session ended without the closing report and nothing was printed or logged. A project that
   copied 1.1.1 must copy 1.2.0 by hand (`bin/sync` does not distribute the tool), and until it does the hook stays silent
   once the ledger has moved. Source: `starter-kit/close_out_report.py`, `pr4c-why-effective-4-output.txt` control.
8. `bin/sync --layout` takes `auto` (the default), `legacy`, `new`; `bin/check-links --layout` takes `legacy`, `new`,
   `both`. For a project with no framework files, `auto` gives the OLD layout, because this pull request makes the new
   layout possible and does not make it the default (changing the default is a separate step the author has not taken);
   `--layout new` asks for it. Source: `bin/sync --help`, `bin/check-links --help`.
9. Its next `bin/sync` brings 19 changed files; the two framework files a session must read whole are 244 bytes larger;
   its framework documents name each other by bare file name where they named `docs/methodology/` paths (28 fewer lines
   name that directory); a new third paragraph of `SESSION_RUNNER.md` says where to look. Source: `pr4c-cost-output.txt`,
   `pr4c-facts-output.txt`.
10. 42 commits; head `a90490c`; merging into `main` needs no conflict resolution (`git merge-tree` reports clean, exit
    0). Not in the branch yet: the one ledger entry for the whole pull request (it will be the last commit), and the two
    smaller fixes from the maintainer's comment; also no change to `README.md` or `CLAUDE.md`, and no release version
    change. Source: `git rev-list --count`, `pr4c-claims-output.txt`.
11. (a) The 90% rename floor of `bin/migrate-layout`: the migration rolls back if a move scores under 90% similarity but
    computes the score only inside `--apply`, so a short-ledger project gets a clean dry run and a rolled-back apply. Fix:
    the dry run computes each move's score and says which would roll back; then the floor drops to 50% or stays at 90%
    with the dry run only warning. The author has NOT chosen. (b) The ledger header's link to `docs/methodology/HOW_TO_USE.md`
    stays at the old path (dead after the move) and the dry run only counts the ledger's links. Fix: the move rewrites the
    link, or the dry run names it. Neither affects a project that does not migrate. Source: the held reply (section 2 of
    its planning notes), the maintainer's comment.
12. It gives the two shell-suite gates (`tests-sh-passed`, `tests-sh-failed`, which share one run of `bin/tests.sh`) a
    `timeout_seconds` of 3600: under macOS's tools the suite takes 664 s, past the ratchet's 600 s default, so both read
    unmeasured and the ratchet read 16/18. Cost: a hung suite now holds a run up to an hour before it reads unmeasured. The
    value (3600) is the author's choice and the maintainer's to change; the commit stands alone and can be dropped (dropping
    it returns 16/18). Source: `.quality-gates.json`, `pr4c-old-head-ratchet-output.txt`.
13. (i) The value 3600 and whether to keep commit `a90490c`; (ii) whether any of the other dashboard changes in `518ac08`
    should be itemised or dropped; (iii) whether the two smaller fixes go in this branch or a follow-up, and which of the
    two fixes for the 90% floor; (iv) the second change in `c82c6c5` (re-recording the runner's bytes-per-token ratio) can
    be dropped on its own, optional. Source: the description.
14. A project syncing straight from GitHub (`bin/sync --source github`) was not run end to end (only unit-tested); no
    project that is not the author's (11 of the 12 carry versions of framework files that are in no history here);
    Windows, the maintainer's own machine, a project's CI; the suite and gates were run at points through the series, not
    at every commit. Source: the description's "What this does not show".
