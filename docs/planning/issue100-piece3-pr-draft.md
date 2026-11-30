# Pull request: piece 3 of the #100 fixes (drafted S464; NOT sent)

**Status: DRAFT, fork-only. Nothing was pushed, opened, posted or commented. The text between the two `PR TEXT` markers (title on the first line, body from the third) is the only part meant for the maintainer. How it reaches him is decided in part (D10 in [`issue100-fixes-plan.md`](issue100-fixes-plan.md), S467, 2026-11-29): it waits until #103 merges, and whether it then goes as its own pull request or with Batch B is decided at that point. The text was shown to the operator in full at S467 and no edit was asked.** This file is the text of the pull request that would carry piece 3 of [`issue100-fixes-plan.md`](issue100-fixes-plan.md) (finding 2 of upstream issue #100), with the facts behind it beside it. Piece 3 was built at S463; this session (S464) wrote only the text and re-measured what the text states.

## What this is

- **The commit** is `2ff995d0` on the local branch `issue100-piece3` (one commit on `upstream/main` `d50ce290`; one file, `starter-kit/SESSION_RUNNER.md`; `git diff --numstat`: 9 added, 7 removed). It is not on the fork's `origin` and not on `KJ5HST/methodology`.
- **Its trigger** is finding 2 of #100 (the third bullet of its proposal, `install-hook` in `BOOTSTRAP.md` Step 10, is piece 10 and is not in this commit). Decision D8 held it until the maintainer answered on #95; he did on 2026-11-26.
- **Why it must not go first:** on `main` a fresh sync reads `OVER` (his own #95), so the new step would report a breach on every new project until #103 (or an equal fix) merges. The text says so in its second paragraph.

<!-- BEGIN PR TEXT -->
**Title:** Phase 0 step 5 runs `context_budget.py --status`, and close-out runs it again (refs #100)

**What this is for.** Finding 2 of #100 says no step in the runner runs `context_budget.py`: the tool gates as a pre-commit hook, `install-hook` is opt-in, and the Degradation row for failure mode #28 says "Stop and measure it (`wc -l`)". The tool's own header says a printed measurement "did not work": 15+ consecutive sessions read past the dashboard's size flag. You proposed that Phase 0 step 5 run `python3 context_budget.py --status` beside the dashboard, and that close-out run it again before the report. This pull request does those two, in the runner only: one commit, one file, 9 lines added and 7 removed, net -28 B.

**What is asked of you.** Review, and merge #103 first. On `main` today a fresh `bin/sync` makes `--status` read `OVER` (exit 2); that is #95. Until #103 merges, the new step would tell every new project at its first Phase 0 that it is over budget. From #103's head the same project reads `UNMEASURED` (exit 1), because `CLAUDE.md` and `LEARNINGS.md` do not exist yet; that is not a breach, and the step's wording lists `UNMEASURED` as a headline to report. The commit and #103 share no changed line (see Checks), so the order matters only for what a new adopter sees.

**The change** (the three edits are numbered by the commit's lines)
1. Phase 0 step 5 (line 17) now ends: "Then run `python3 context_budget.py --status` and report its headline (`OK`, `UNMEASURED`, `WARN`, `INSTRUMENT-FAILED`, `OVER`). With no `.context-budget.json` (exit 3), report that and go on; `../methodology/bin/sync .` installs the seed." Phase 0 stays read-only: the step reports, and `bin/sync` is named, not run.
2. Step 3F (line 286) gains one bullet: "**Re-run `python3 context_budget.py --status`** if you grew a file it measures; a file now `OVER` goes in the 3G report as a defect (failure mode #28)."
3. The Degradation row for failure mode #28 (line 365) now reads "Stop and measure it (`python3 context_budget.py --status`; `wc -l` for a file it does not list)."

**Paid for by five cuts.** The runner is 52,839 B on `main` and its ceiling in `.context-budget.json` is 53,122 B (18,900 tokens at 2.8107 bytes per token); the first form of these three edits was 393 B larger, so each is paid for by a clause the runner states again elsewhere. Line numbers are `main`'s.
- The last sentence of step 3E (line 274), "A self-assessment that notes 'no runtime verification' without treating it as a defect is failure mode #24 (build-passes-ship-it) in action." Failure mode #24's countermeasure (line 330) ends with the same sentence ("... is this failure mode in action"), and `ITERATIVE_METHODOLOGY.md:289` makes the same point.
- In the Vertical Slice Sessions introduction (line 151), the list "Phase 0 orientation, the Phase 1B stub, and all Phase 3 close-out steps are unchanged and non-negotiable". Failure mode #17 (line 323) holds that list, and `README.md:478` and `RECOMMENDED_SKILLS.md:37` cite that failure mode's anti-erosion clause, which is untouched. The introduction keeps "it removes no step (see FM #17's anti-erosion clause)".
- In failure mode #27's countermeasure (line 333), "for a backlog item, remove it from `BACKLOG.md` in the same commit" (67 B). Step 3F (line 282) says "For a completed backlog item, remove it from `BACKLOG.md` in the same commit."
- The last sentence of the slice test (line 174), "If the layers span two capabilities, two platform cutovers, or a plan + code — it is not a slice. Split it." Failure mode #26's countermeasure (line 332) says the same ("... it is this failure mode. Split it.").
- "The executor session had to discover all of them independently." from the planning-session anecdote (line 127); the next sentence and the rule above it carry the point.

A search of the whole tree except `CHANGELOG.md` for each cut clause finds no other quotation of it than the ones named here.

**Where this differs from your proposal**
- The step reports the tool's headline, not "exit 2". The headline has five words and exit 2 covers only two of them (`OVER` and `INSTRUMENT-FAILED`); exit 1 covers `UNMEASURED` and `WARN`, so a session told to watch for exit 2 would read past two of the four non-`OK` headlines.
- Close-out runs it "if you grew a file it measures", where your proposal says it runs again before the report. A session that grew nothing the tool measures cannot have changed its reading. If you want it unconditional, delete those seven words (31 B).
- The third part of your proposal, `BOOTSTRAP.md` Step 10 recommending `install-hook`, is not in this pull request.

**One cut is inside a failure-mode row** (#27's, the third above). `CLAUDE.md:90` says the failure modes are not to be weakened without strong justification; the clause removed there is repeated in step 3F, so no instruction is lost, but it is the one place you may want a say. Any cut of about 67 B elsewhere pays for the same text.

**Adopter impact.** `SESSION_RUNNER.md` and `context_budget.py` are both distributed (`bin/_manifest.py`), so an adopter's next `bin/sync` brings the step and the tool it runs together, and every session of every adopter reads the step. A project with no `.context-budget.json` gets the exit-3 line and goes on. Seeds are installed once and never overwritten, so an existing project keeps its own `.context-budget.json`, and its first reading is whatever that file says. In a project moved to `methodology/` by #99, the runner's own sentence "put `methodology/` in front of the tool" covers this command as it covers the dashboard's.

**Checks**
- The repository's own gates on a clean clone of the commit (`python3 starter-kit/quality_ratchet.py --run`): 12/12 pass, 0 fail, 0 unmeasured; `bin/tests.sh` passes 261 and fails 0, and 261 is the floor the gate holds.
- `python3 starter-kit/context_budget.py --status` on the commit's tree, with the repository's own `.context-budget.json`: the runner reads `ok` at 52,811 B (headroom 283 B on `main`, 311 B after).
- Merged with each open pull request head (`git merge-tree --write-tree`, attributes off, which is GitHub's view), the commit adds no conflict region that the head did not already have: #103, #102, #99 and #98 merge cleanly with and without it, and #96's one region is in `CHANGELOG.md`, with or without it. Merged with #99, the runner reads 53,072 B against #99's own ceiling of 53,166 B: headroom 66 B before this commit, 94 B after.
- The new step's command, run by hand in seven scratch projects (the files synced from `main` or from #103's head, this commit's runner on top):

| Project | Exit | Headline |
|---|---|---|
| stock files synced from `main` | 2 | `OVER` |
| stock files synced from #103's head | 1 | `UNMEASURED` |
| the same, plus the unedited template as `CLAUDE.md` and a `LEARNINGS.md` | 1 | `WARN` |
| the same, with a purpose of 800 B or more written | 0 | `OK` |
| the same, with one declared structure check no file can meet | 2 | `INSTRUMENT-FAILED` |
| the same, moved where `../methodology` does not exist | 1 | `UNMEASURED` |
| the tool with no `.context-budget.json` | 3 | "no .context-budget.json found at or above ..." |

  Every headline the step names, and the exit-3 line, was produced and read against the step's wording.
- The commit message ends with the `Co-Authored-By` line that the Disclosure Hook (`.githooks/commit-msg`) requires when an agent harness is detected; drop it before merging if you prefer. Issue #101 proposes removing the hook itself.

**Not shown.** That a session follows the step. Finding 2's own point is that sessions read past steps like this one and only the opt-in pre-commit hook refuses, so this adds a printed status and a bullet, not a gate. No session was run with the new runner; the command was run by hand in the seven projects, and the three edits were checked by reading. No `CHANGELOG.md` entry is carried: add one when you merge, if you want one.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
<!-- END PR TEXT -->

## Facts beside the text (fork-only)

**Where each statement in the PR text comes from** (re-derived this session, S464, from the commit, the heads or a command, not from the S463 record):

| Statement | Source |
|---|---|
| one commit on `main` `d50ce290`, one file, 9 added and 7 removed | `git rev-list --count upstream/main..issue100-piece3` is 1; `git diff --numstat upstream/main issue100-piece3` prints `9 7 starter-kit/SESSION_RUNNER.md` |
| finding 2's text and his three-part proposal | `gh issue view 100 -R KJ5HST/methodology`, finding 2, read this session |
| the tool's header: "MEASUREMENT ALONE WAS ALREADY PRESENT AND DID NOT WORK" and "15+ consecutive sessions read past it" | `git show upstream/main:starter-kit/context_budget.py \| sed -n 17,20p` |
| #95 reads `OVER` on `main` (exit 2); #103 makes it `UNMEASURED` (exit 1) | #95's body (Summary, exit 2 on day zero) and #103's body ("exits 1 with no row over budget ... `LEARNINGS.md` does not exist yet"), both read this session; and the scratch table rows 1 and 2 below |
| the three edits and their lines 17, 286, 365 | `git show issue100-piece3:starter-kit/SESSION_RUNNER.md \| grep -n` for each of the three phrases: 17, 286, 365 |
| the five cuts, their lines (127, 151, 174, 274, 333) and their other copies (330, 323, 332, 282; `ITERATIVE_METHODOLOGY.md:289`) | `git show upstream/main:starter-kit/SESSION_RUNNER.md \| sed -n <n>p` for each line, read this session; `git show upstream/main:ITERATIVE_METHODOLOGY.md \| sed -n 289p` |
| "no other quotation of a cut clause" | `git grep -n -i -F '<clause>' upstream/main -- . ':!CHANGELOG.md' ':!docs/archive'` for five clauses (the search without `docs` excluded gives the same lines): the executor sentence (`:127` only), "unchanged and non-negotiable" (`:151`, and `:323` which stays), "for a backlog item, remove it from" (`:333` only), "it is not a slice. Split it" (`:174` only), "a self-assessment that notes" (`:274`, `:330` and `ITERATIVE_METHODOLOGY.md:289`) |
| `README.md:478` and `RECOMMENDED_SKILLS.md:37` cite FM #17's anti-erosion clause | `git show upstream/main:README.md \| sed -n 478p` ("FM #17 (protocol erosion) gains an anti-erosion clause"); `sed -n 37p` of `RECOMMENDED_SKILLS.md` ("FM #17 anti-erosion clause") |
| 52,839 B to 52,811 B (-28 B); ceiling 53,122 B; headroom 283 B to 311 B; "first form was 393 B larger" | `git cat-file -s` on both blobs; the runner row of `upstream/main:.context-budget.json` (`max_tokens` 18900, `bytes_per_token` 2.8107); `piece4-merged-runner-check.sh issue100-piece3` (upstream/main row); the 393 B is S463's record of its first form (`issue100-fixes-plan.md` piece 3 block), not re-derived |
| the tool reads the runner `ok` at 52,811 B (and 52,839 B at `main`) | `git archive` of each ref into a scratch directory (`git init`, `git add -A`), `python3 starter-kit/context_budget.py --status`: `SESSION_RUNNER.md 52,811 B ok`; `52,839 B ok` |
| the 31 B clause; the 67 B cut | `printf ' if you grew a file it measures' \| wc -c` is 31; the FM #27 clause counted by `len(... .encode())` is 67 |
| `CLAUDE.md:90` | `git show upstream/main:CLAUDE.md \| sed -n 90p`: "do not remove or weaken them without strong justification" |
| merge trials: 0 regions added at #103, #102, #99, #98; #96's 1 is its own | `bash docs/planning/issue100-plan-evidence/piece3-merge-trials.sh`, re-run this session: its output equals `piece3-merge-trials-output.txt` line for line (heads `30cfc3d5`, `c93f1feb`, `47637be2`, `63f8cf28`, `b4af3293`, all read live at this session's Phase 0) |
| merged with #99: 53,072 B; ceiling 53,166 B; headroom 66 B and 94 B | `bash docs/planning/issue100-plan-evidence/piece4-merged-runner-check.sh issue100-piece3 'Then run `python3 context_budget.py --status`'`, the `#99 head 47637be2` row: runner at head 53,100 B, merged 53,072 B, ceiling 53,166, headroom 66 and 94, sentence 1x |
| the seven-project table | `bash docs/planning/issue100-plan-evidence/piece3-scratch-projects.sh`, re-run this session: equal to `piece3-scratch-projects-output.txt` except one temporary directory name |
| "800 B or more" purpose | S463's record of case (a) and #95's `protected_min_bytes` floor of 800 (`starter-kit/context-budget.json:34`, named in #95); not re-derived this session beyond the case's `OK` |
| 12/12 gates; 261 passed, 0 failed | `piece3-gates-output.txt`: `python3 starter-kit/quality_ratchet.py --run` on a `--no-local` clone of `2ff995d0` (hooks set, serial, tree clean after), 2026-11-29T05:19:48Z to 05:23:54Z (4 min 6 s; load average about 7): results `b49e29a9e5ea`, manifest `06181a10ec42`. **Saved output of S463, not re-run this session:** the commit is the same object. |
| both files distributed | `git show upstream/main:bin/_manifest.py \| grep -n -E 'context_budget\|SESSION_RUNNER'` (lines 43 and 52, both `TRACKED`) |
| #99's runner has "put `methodology/` in front of the tool" | `git show 47637be2:starter-kit/SESSION_RUNNER.md \| grep -c 'in front of the tool'` is 1; `upstream/main`'s runner has no "Where the files are" paragraph (count 0) |
| the Co-Authored-By line | `git log -1 --format=%B 2ff995d0 \| grep -c '^Co-Authored-By:'`, wording as in #102's live body |

**One defect in the built commit, found while drafting (not fixed here, not in the text above):** step 3F's new bullet (line 286) sits after the blank line that ends the three-bullet list, so the list reads as three tight bullets, a blank line, then the new bullet, then a blank line before "Then commit all changes". It renders as one loose list in CommonMark and is harmless, but it is the only 3F bullet set apart. Fixing it means amending `2ff995d0`, which changes its hash and every record that names it, and the gates and merge trials would be re-run on the new hash: the operator's call. The text above says nothing about it.

**Scan for the fork's codes.** The PR TEXT block, the commit's added lines and its message were scanned with `bash docs/planning/issue100-plan-evidence/fork-word-scan.sh issue100-piece3 docs/planning/issue100-piece3-pr-draft.md`, after the last edit of the text: the block (8,089 B as the script counts it, markers included) 0 hits; the commit message 0 hits; the added lines **1 hit, the known false one**: failure mode #27's row is rewritten whole, so its unchanged phrase "an upstream issue close" counts as an added line (the same phrase is at `upstream/main:starter-kit/SESSION_RUNNER.md:333`; `grep -o` of the added lines for the pattern prints that fragment and no other). Exit 1 is therefore expected and is not a clean scan to read by exit status alone. The positive control (the block with `the operator`, `BL-130`, `I` and `the fork` added inside the markers) exits 1 and names the block, run on the final text. An earlier control of this session appended those words after the END marker, outside the block, and read "no hit": a control that cannot reach the scanned region proves nothing, and it was redone.

**What stays his, each with the exact text shown first:** once #103 has merged, whether this goes as its own pull request or with Batch B (D10 decided only that it waits), then the push of the branch to the fork and the opening of the pull request; whether the 3F bullet's conditional ("if you grew a file it measures") stays or becomes unconditional before sending (the text offers it to the maintainer as his call; the operator may prefer to decide first); whether to amend the blank-line defect above.
