Thanks. I updated the description: it now says 89 tests (gate floor 89), and I corrected the other statements that the third commit had made out of date. I have not rebased or pushed anything; the head is still `b4af329`.

One thing to check before you merge: this pull request takes `starter-kit/SAFEGUARDS.md` over its ceiling in `.context-budget.json`. At `b4af329`, and on a merge of it into `main` (`d50ce29`), `python3 starter-kit/context_budget.py --status` reads `OVER` for that file (about 6,240 tokens against 6,100). On `main` alone it reads `OK`. The cause is the 544-byte bullet this pull request adds; `main` has room for about 150 bytes. No gate fails on it.

I can push one more commit that cuts the bullet to fit, or leave it for you to settle at merge. Which would you prefer?
