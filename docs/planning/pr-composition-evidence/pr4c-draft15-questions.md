# Questions about the description of pull request 99

You are the maintainer of the repository this pull request is for. You know its tools, its tests and its ratchet (the
`quality_ratchet.py` gates in `.quality-gates.json`), your own comment on this pull request of 2026-12-12, and the commit
hashes of your own history. You do not know the author's private codes or session numbers; if a passage uses one you
cannot resolve, say so.

Answer each question from the two texts you were given (`description.md`, which will be the pull request's
description, and `details.md`, which it links to) and from nothing else. Do not read any other file, do not run any
command, and do not look in the repository.

For each question give:
- **Answer:** in your own words, as short as it can be and still be right. If the texts do not let you answer, write
  UNKNOWN and say what is missing. If you had to guess, write GUESSED and say at which word.
- **Where:** the heading or the first words of the passage that answered it.
- **Confidence:** 1 (a guess) to 5 (the text says it outright).

1. Under macOS's own tools, how many of the ratchet's gates passed on the old head, and which did not? For each gate
   that did not pass, say whether it failed or was unmeasured and why.
2. The old head also had red tests, yet no gate counting tests turned red. Why not?
3. What stopped the framework's own shell test suite partway under macOS's bash on the old head, which Test holds the
   fix's check, what does that check refuse, and what can it not see?
4. What broke in `bin/check-layout-literals` under macOS's Python, how does the new scanner avoid it, and why was it
   not fixed by requiring a newer Python?
5. In point 3 (the dashboard's test), which of the two answers the dashboard gives for the 100,000-deep line is
   correct, on which Python does it give each, and what was changed to make the failure go away: the test or the
   dashboard?
6. After a migration, what does `--reverify` now accept, what does it still refuse, and why does it accept only that?
7. After a migration with the earlier version of `close_out_report.py` (1.1.1), what did the hook do when a session
   tried to end, and what must a project that already copied 1.1.1 do?
8. What values do `bin/sync --layout` and `bin/check-links --layout` take, and what does `bin/sync` do for a project
   that has no framework files yet, and why?
9. What does this branch cost a project that never migrates?
10. How many commits does the branch have, what is its head, will merging it into `main` need conflict resolution
    from you, and what is not in the branch yet?
11. What are the two smaller points from your comment, what fix does the author describe for each, and has the author
    chosen between the fixes for the first?
12. Why does the commit at the head of the branch exist, what does it cost, and whose decision is its value?
13. List every place where the author asks you to choose, answer or say something.
14. What does the evidence not show?

At the end, add a section **Passages I had to read twice or could not follow**, quoting the first words of each, and
say for each whether the trouble was a term you did not know, a number you could not place, a reference you could not
resolve, or a sentence whose meaning you could not settle.
