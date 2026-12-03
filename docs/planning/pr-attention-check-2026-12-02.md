# Attention check of the open pull requests on KJ5HST/methodology (2026-12-02)

Fork only; not distributed. Written for the question "does another pull request need attention?". The check itself only
read `KJ5HST/methodology`. **After it, on the operator's word "all", the three drafts of section 7 were sent and read
back identical.** `upstream/main` is `d50ce290`. Sections 1 to 6 describe the state before the sending.

## 1. Answer

| Pull request | Needs attention? | What |
|---|---|---|
| #98 (trimmer warnings) | **Yes** | The rework the maintainer asked for is done and no comment says so; the description holds one decision for them (finding 1) |
| #99 (`methodology/` folder) | **Yes** | Its description is out of date about #98 and about which pull requests are open (finding 2) |
| #102 (outdated-checkout warning) | **Yes, small** | One sentence says finding 4 of issue #100 waits on a question the maintainer has answered (finding 3) |
| #96 (close-out report tool) | No | The operator's reply of 2026-12-02 22:28Z is the last comment; the maintainer has a question to answer |
| #103 (seed-file budget fix) | No | The three changes asked on issue #95 are in the diff (section 4) |
| #104 (handoff notes step) | No | Nothing found out of date |

Issues: #95 and #100 end on the maintainer's comments of 2026-11-26, answered by #103, #104 and the #98 rework. #97 and
#101 are the maintainer's own, with no comment and no request to the operator.

## 2. Criteria and surface

| # | Criterion | How |
|---|---|---|
| A | Who spoke last, and is anything asked unanswered? | comments of each pull request and linked issue, read in full on #93, #95, #96, #100 |
| B | Does the description still match what moved after it was written? | edit and push times (GraphQL), then each statement about another head, an issue or the list of open pull requests |
| C | Conflicts between every pair of heads, as GitHub sees them | `merge-matrix.py`: `git merge-tree` with attributes off; controls with the `merge=union` driver |
| D | Upstream's own size budget at each head | `piece7-budget-at-heads.sh` (upstream's `context_budget.py` on an export of each head) |
| E | Upstream's own gates at each head | `gates-at-heads.sh`: `quality_ratchet.py --run`, serial, a fresh `--no-local` clone per head of a mirror fetched from GitHub |

Surface: one Mac (Darwin 27.2.0, git 2.56.0). It cannot show Windows, the maintainer's machine, or GitHub's own merge
button beyond the `mergeStateStatus` it reports.

## 3. Findings

### Finding 1 (moderate): #98's rework is done and unreported

- **Asked:** issue #100, 2026-11-26 20:19:17Z, the maintainer: "Please withdraw #98's first commit and rebase the other
  two on `main`." Their closing comment on #93 a second later: "#98's other two commits continue there."
- **Done:** force-push 2026-11-28 22:30:38Z; title and description rewritten 22:30:53Z and 22:30:54Z. Verified at
  head `63f8cf28`: two commits on `d50ce290` (`5b90339d`, trimmer 1.8.3; `63f8cf28`, 1.9.0); the withdrawn commit
  (`39825279` on the old head `65990cda`) is gone and `SESSION_NOTES.md` is not in the head's ledger table.
- **Unreported:** #98 has 0 comments; #100's last comment is still the maintainer's.
- **Open decision:** follow-up 1 of the maintainer's #94 comment: for a shard of a file that is not in the ledger table,
  should `--reverify` report it and re-derive (as built) or refuse with exit 3?
- **Impact:** the maintainer may not know the branch is ready. Whether GitHub notified them of the force-push is not known.
- **Recommendation:** one short comment (section 7, draft C).

### Finding 2 (moderate): #99's description has gone out of date

Created 2026-10-30 15:07Z and never edited. #98 was force-pushed on 2026-11-28; #102, #103 and #104 were opened later.

| Statement in the description | Now |
|---|---|
| "`65990cd`, the head of #98" (twice: the introduction and decision 3) | head is `63f8cf28` |
| "#98 and #96 are my two other open pull requests" | five others: #96, #98, #102, #103, #104 |
| "none of #98's three commits (`SESSION_NOTES.md` ...)" | #98 has two; that commit was withdrawn |
| "#98's first commit" names the trimmer 1.9.0 | it is now #98's second commit |

Measured again, and still true: #98 conflicts with #99 in 3 files and 5 regions at the new head, as at the old
(trimmer 3, its tests 1, `.quality-gates.json` 1). #96 with #99 is 2 files and 3 regions **under the `merge=union`
driver**; as GitHub sees it (attributes off) `CHANGELOG.md` is a third file, at #96's old head too, so the third commit
on #96 did not change it. #102, #103 and #104 merge cleanly with #99.

**Impact:** decision 3 asks the maintainer to choose an order between #99 and #98 using a head and a commit list that no
longer exist. On #96 the maintainer pointed out a stale figure themselves.
**Recommendation:** replace three passages (section 7, draft A).

### Finding 3 (minor): one stale sentence in #102

Last edited 2026-11-13. It says "Finding 4 depends on the answer to the question about `SESSION_NOTES.md` in my comment on
#100." The maintainer answered on 2026-11-26 ("(a), transient"), and #104 carries the change. Its merge statements
still hold, and also hold for #103 and #104. **Recommendation:** replace two passages (section 7, draft B).

## 4. What was checked and needs nothing

- **#103:** base `d50ce290`; the added lines of `bin/tests.sh` use no `--layout`; the guard is `^## ACTIVE TASK` with
  `expect_min: 1`, `max: 1`; the template's comment names the 800-byte floor. It still merges cleanly with #98's new head.
- **#104:** lines 239 and 262 of the runner and line 27 of the seed read as described; its merge statements hold at
  today's heads.
- **#96:** 298 and 850 lines as described; `SAFEGUARDS.md` +544 B. It reads `OVER` for `SAFEGUARDS.md` (about 6,240
  tokens against 6,100) at `b4af3293` and merged into `main`, as the operator's comment says. Every other head reads `OK`.
- **#99:** 47 files, +18,367 -1,098, 33 commits, 27 of them with a `cherry picked from` line; runner plus safeguards
  244 B larger; `bin/check-links --layout both` reads 80 links in each layout (116 on `main`); 138 acknowledged literals;
  the eight evidence scripts and the commits `c8b9ddd` and `e7b389f` it cites are on the fork's pushed `main`.

## 5. Merge matrix (attributes off)

Only these pairs conflict; every other pair of open heads, and every head but #96 against `main`, merges cleanly. Output:
`pr-attention-evidence/merge-matrix-output.txt`.

| Pair | Files and regions |
|---|---|
| #98 with #99 | 3 files, 5 regions |
| #96 with #99 | 3 files, 4 regions (`.quality-gates.json` 2, `bin/tests.sh` 1, `CHANGELOG.md` 1) |
| #96 with `main`, #98, #102, #103, #104 | `CHANGELOG.md`, 1 region |

## 6. Upstream's gates at each head

All seven runs exited 0 with 0 failed, 0 unmeasured and a clean tree afterwards (2026-12-02 23:52Z to 2026-12-03
00:32Z; load 4.6 to 15.8). Every gate result and test count that a description states for its head matches. Output:
`pr-attention-evidence/gates-at-heads-output.txt`.

| Head | Gates | Shell checks | Unit-suite counts that differ from `main` |
|---|---|---|---|
| `main` `d50ce290` (control) | 12/12 | 261 | dashboard 229, budget 148, trimmer 227, ratchet 45 |
| #104 `f9af858f` | 12/12 | 261 | none |
| #103 `30cfc3d5` | 12/12 | 263 | budget 161 |
| #102 `c93f1feb` | 12/12 | 261 | budget 177, trimmer 256 |
| #98 `63f8cf28` | 12/12 | 261 | trimmer 251 (2 skipped); results `f8ff173e21f4` and manifest `6da008344f60`, both as described |
| #96 `b4af3293` (older base) | 13/13 | 262 | close-out report 89; trimmer 124 at that base |
| #99 `47637be2` | 18/18 | 302 | dashboard 397, budget 163, trimmer 265, ratchet 120, layout resolver 76, checker layouts 11, sync layouts 82, migration 280 |

`bash bin/tests.sh` was run once more at #99's head for the skip count: 302 passed, 0 failed, 0 skipped.

## 7. The drafts, and what was sent

Sent on 2026-12-03 UTC after the operator read the texts and answered "all". Each was read back through the REST API
and compared with the committed draft:

| Draft | Done | Read back |
|---|---|---|
| A, #99 description | edited 03:50:12Z | equal; 22,000 B, sha256 `44a4a1bb2a0f`; title, head `47637be2` and state unchanged |
| B, #102 description | edited 03:50:23Z | equal; 12,025 B, sha256 `c42a6c29ec1b`; title, head `c93f1feb` and state unchanged |
| C, comment on #98 | posted 03:50:34Z, <https://github.com/KJ5HST/methodology/pull/98#issuecomment-7366993934> | equal; 816 B, sha256 `f80ca1202b5e` (`pr-attention-evidence/pr98-comment-posted.md`) |

Before the first edit, read at 03:49:57Z: 0 events by anyone since 00:00Z, both live descriptions still equal to the
copies the drafts were derived from, no comment on #98. After the comment, read at 03:50:37Z: one event, the comment.

- **A, #99 description:** `pr-attention-evidence/pr99-body-proposed.md` (22,000 B; live 21,751 B), derived by
  `build-description-edits.py`, three passages.
- **B, #102 description:** `pr-attention-evidence/pr102-body-proposed.md` (12,025 B; live 11,995 B), two passages.
- **C, a comment on #98:** `pr-attention-evidence/pr98-comment-draft.md`, the block between its two markers.

Sent in that order, each read back before the next. No comment was drafted for #99 or #102: nothing was asked there.

## 8. Not checked

- Figures that depend only on one head and `main`, both unchanged since they were written, beyond the gates and the
  spot checks above: the 12-project runs (#98, #99), the latency timings (#102), the real-harness scenarios (#96).
- Whether any figure was wrong when written, other than those re-measured here.
- Windows; a second machine.
