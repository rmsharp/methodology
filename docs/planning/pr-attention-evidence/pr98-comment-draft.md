<!-- BEGIN PR TEXT -->
Done, as you asked on #100 (a): the commit that added `SESSION_NOTES.md` to the trimmer's ledger table is withdrawn, and the other two are rebased on `main` (`d50ce29`). The head is `63f8cf2`, and the title and description are rewritten to match.

One decision is yours, on the first of your follow-ups on #94. For a shard of a file that is not in the ledger table, should `--reverify` say so and keep re-deriving, as written, or refuse with exit 3? The description gives the reason for the first; refusing is a small change.

This pull request and #99 conflict (5 regions in 3 files: `starter-kit/methodology_trim.py`, its tests and `.quality-gates.json`), so whichever lands second needs a rebase. It merges cleanly with `main`, #102, #103 and #104; with #96 only `CHANGELOG.md` conflicts, as #96 does with `main`.
<!-- END PR TEXT -->
