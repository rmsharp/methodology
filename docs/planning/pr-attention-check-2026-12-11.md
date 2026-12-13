# Attention check of the open pull requests on KJ5HST/methodology (2026-12-11)

Fork only; not distributed. Written for the operator's question "are there any PRs that we need to augment?" and
his request for a very short nudge to the maintainer. The check only read `KJ5HST/methodology`; **nothing was
posted, edited or sent**. It follows [`pr-attention-check-2026-12-02.md`](pr-attention-check-2026-12-02.md), which
found three stale descriptions and sent three corrections on 2026-12-03; this one asks what moved after them.

**SUPERSEDED 2026-12-12: do not post the nudge in section 4.** The maintainer merged #96, #98, #102, #103 and #104 on
2026-12-12 at 21:56Z and answered #99's questions in a comment; the one open pull request is #99, and its next step is
[`pr99-maintainer-comment-2026-12-12.md`](pr99-maintainer-comment-2026-12-12.md). The sections below are what was true on 2026-12-11.

## 1. Answer

**No pull request needs augmenting, and no description is out of date.** All six heads and the base are the commits
they were when the 2026-12-02 check ended, and nobody but the operator has spoken on any thread since. What is
open is the maintainer's side: three pull requests hold a question for him, three wait for review. He last wrote on
2026-11-26 (15 days ago) and last committed to `main` on 2026-10-25 (47 days ago), so the useful thing is a short
nudge, not another edit. The draft is in section 4.

| Pull request | Age | Head | State | What waits on the maintainer |
|---|---|---|---|---|
| #96 close-out report tool | 52 d | `b4af3293` | DIRTY, 3 comments, ours last (2026-12-02) | one question: cut the 544 B `SAFEGUARDS.md` bullet in a further commit, or settle it at merge |
| #98 trimmer warnings | 46 d | `63f8cf28` | CLEAN, 1 comment, ours (2026-12-03) | one question: should `--reverify` refuse a shard of a file outside the ledger table (exit 3) or keep re-deriving |
| #99 `methodology/` folder | 42 d | `47637be2` | CLEAN, 0 comments | decisions 1 to 4 in its description; decision 3 is the order against #98 (and #96) |
| #102 outdated-checkout warning | 36 d | `c93f1feb` | CLEAN, 0 comments | review and merge |
| #103 seed-file budget fix | 13 d | `30cfc3d5` | CLEAN, 0 comments | review and merge |
| #104 handoff-notes step | 11 d | `f9af858f` | CLEAN, 0 comments | review and merge |

DIRTY on #96 is the `merge=union` gap, known: only `CHANGELOG.md` conflicts as GitHub sees it (the 2026-12-02 report,
section 5), and he merges locally, where upstream's own attributes apply.

## 2. What was read, and how it was checked

| # | Question | Read | Result |
|---|---|---|---|
| A | Did any head or the base move? | `git ls-remote` of `refs/pull/*/head`, `gh pr list`, `upstream/main` | no: `d50ce290`; #96 `b4af3293`, #98 `63f8cf28`, #99 `47637be2`, #102 `c93f1feb`, #103 `30cfc3d5`, #104 `f9af858f`, as on 2026-12-03 |
| B | Did anyone but the operator speak? | `bin/upstream-news --since 2026-12-11T19:44:53Z`, read 22:41:56Z; the six comment lists | 0 events by anyone else; comments #96 3, #98 1, the rest 0, the same authors and ids as before |
| C | Does any body say something now false about another head, issue or pull request? | all six live bodies, every `#N` and every hex sha, then the sentence around each | none: #99 names the other five (true), #98's head `63f8cf2`, the withdrawn `65990cda`, #102's "#103 is open for it" and "#104 carries the change", and each description's merge statements all hold |
| D | Do the gate and test counts still hold? | not re-run: a count that depends only on a head and a base cannot go stale while both stand (the 2026-12-02 report ran upstream's gates at all seven) | not re-run, stated |

## 3. Why none is augmented now: three fixes sit on the fork, unsent

Three fixes exist on fork `main` only and each would add a commit to a pull request or open a new one. All three are
the operator's go-ahead, and the one he has answered is **hold for a batch**.

| Fix | Fork commit | Touches | Depends on |
|---|---|---|---|
| issue #97 (trim proof reads OK after delete and restore), trimmer 1.9.1 | `9c335f03` | the trimmer and its tests | #99 and #98 (both rewrite it as 1.9.0): the seven hunks apply to #99's head; on `main` only the version-line hunk fails |
| the trimmer's `SRF` refusal removed, 1.10.0 | `4f060d6b` | the trimmer | the same two |
| `log.follow` turned off in `bin/sync` and `bin/status` | `5f2ae332` | the two tools | #99 (and #102 for `bin/status`); the hunks apply to `main` and to #99's head |

None is on `upstream/main` (`git merge-base --is-ancestor` for each: no). Sending any of them first would add
conflict regions against #99, #98 and #102 that those descriptions say they do not have. The nudge therefore does not
mention them.

## 4. The draft nudge

One comment, from the operator's account, in the voice of his earlier comments. **Recommended place: the conversation
on #99**, which holds the order decision and already names the other five; a comment there puts a "mentioned" line on
each pull request it names. The opening `@KJ5HST` is the one thing that makes it visible beyond the repository watch;
strike it if unwanted. About 700 B.

<!-- nudge:begin -->
@KJ5HST: a short check-in on my open pull requests. None of them has changed since 3 December.

- #104, #103 and #102 need only your review.
- #98 and #96 each hold one question for you: whether `--reverify` should refuse a shard of a file outside the ledger table (my comment of 3 December on #98), and what to do about the `SAFEGUARDS.md` bullet (my comment of 2 December on #96).
- #99, the `methodology/` folder, is the large one. Its third decision asks which of #99 and #98 should land first; I rebase the other.

A one-line answer on any of them is enough for me to continue.
<!-- nudge:end -->

The wording uses only terms the maintainer already knows from those threads (`--reverify`, the ledger table, the
`SAFEGUARDS.md` bullet, the `methodology/` folder, "decision"). It carries no session number, backlog code or fork-only
name.

## 5. The `SAFEGUARDS.md` choice on #96, measured (asked after the draft was shown)

The operator asked what argues against pushing the further commit our comment of 2026-12-02 offers (it cuts the bullet to fit).

| Fact | Value |
|---|---|
| `starter-kit/SAFEGUARDS.md` on `upstream/main` / #99 / #96 | 16,965 B / 16,948 B / 17,509 B |
| the ceiling (`.context-budget.json`: 6,100 tokens at 2.8058 B/token) | about 17,115 B, so 150 B of room on `main` and 167 B at #99 |
| the bullet #96 adds | 544 B; to fit it must shrink to about 150 B, losing about 394 B (72%) |
| #99's change to the file | one path edit 70 lines above the bullet, 17 B shorter: the same cut works in either merge order and the two do not conflict there |
| the same content elsewhere | `BOOTSTRAP.md` Step 10 (lines 345 to 350 at #96's head) already has the copy instruction and the hook settings; the bullet alone says what `--check FILE` and `--hook` do |
| the two read-set ceilings (18,900 + 6,100) | sum to the 25,000-token read cap and a test holds the sum, so more room for one means less for the other |
| gates | none fails on it: #96's gates read 13 of 13 with the budget tool reporting `OVER` |

Against pushing now: it moves a head the maintainer has already merged locally and found clean; it chooses for him among cut, drop
(point at `BOOTSTRAP.md` only) and re-split; it needs #102, #103, #104, #98 and #99's merge statements about #96's head re-measured
and #96's gates re-run; nothing is red. For: additive (no force-push), and it removes the one thing known to make him hesitate on
a 52-day-old pull request. **Recommendation recorded: hold the commit until he answers, and put the choice in the nudge itself**,
for example "cut it by 394 B in a further commit, or settle it at merge" in place of "what to do about". Whether to change that line
was asked of the operator and is not yet answered; section 4 is the text as shown.

## 6. Not checked

- Windows, a second machine, GitHub's own merge button beyond the `mergeStateStatus` it reports.
- Whether GitHub notified the maintainer of the 2026-12-02 and 2026-12-03 comments: not knowable from here; it is the
  reason the draft carries an `@`-mention.
- The fork-only fixes were not re-applied to any head in this session; section 3 repeats earlier sessions' measurements
  (`git merge-base --is-ancestor` was re-run).
