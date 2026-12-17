# Operational Backlog — item detail (fork-only)

**The read-on-demand half of [`BACKLOG.md`](BACKLOG.md).** That file is read at every Phase 0
(SESSION_RUNNER.md step 3, for current priorities) and carries a 65,536 B FM #28 ceiling; this
one is opened only once a session knows which item it is working on, and carries no ceiling.
Same split, same reason, as `CLAUDE.md` → [`docs/RELEASE_HISTORY.md`](../RELEASE_HISTORY.md).

**Fork-only.** Not part of the canonical framework, not in `bin/_manifest.py`, not in any
upstream PR — same status as its parent.

**Bodies below are VERBATIM as they stood in `BACKLOG.md` at `384b17c`.** They were moved, not
edited: no rewording, no compaction, no dropped items. That is machine-checkable —
[`BACKLOG-DETAIL.md.verify.sh`](BACKLOG-DETAIL.md.verify.sh) re-extracts each item from git by
its own `BL-N` identity and compares bytes. Run it rather than trusting this paragraph.

**Editing rule: this file is the one place an item's text lives — open or closed.** Edit the body here and
the one-line summary in `BACKLOG.md`'s index only if the item's *subject* changed. Closing an
item means removing its index row from `BACKLOG.md`'s §Open items,
adding its pointer row to [`BACKLOG-COMPLETED.md`](BACKLOG-COMPLETED.md) — **not** to `BACKLOG.md`,
which since S223 keeps only the id in its §Completed items pointer block — and logging the action in
[`CHANGELOG.md`](../../CHANGELOG.md). **The body STAYS here when that pointer row links to it** — the `[detail]` cell resolves to this body, and it
is the only path from a pointer row to the record. **The earlier wording of this paragraph said closing an item
meant "removing it from here", which all ten closures that carry that cell ignored**, and any that had obeyed it
would have broken its own link. Corrected at S226 with BL-86, whose other half was that the destination's own
proof refused the pointer row. (Nine `[detail]` links dangled, for an unrelated reason — a missing anchor
separator, not a removed body — and BL-87 added the missing separators at S345.)

**The `<a id="bl-N">` anchors are the record separators** the proof splits on, and the targets
`BACKLOG.md`'s index links to. They are scaffolding added by the move; every byte below one,
up to the next, is original.

---

<a id="bl-11"></a>

**BL-11 — Unreachable non-`Learning` referents across the distributed corpus.**
*Raised 2026-08-01 at BL-10's close-out; deliberately not bundled into it (FM #17/#18).*
**Re-verified line-by-line at the S26 resync against `e02538b`: every site below still stands.**
Upstream `15ccb38` fixed the `Learning #N` class only, and none of these are that class, so the item
is untouched by it — the row numbers below are the post-resync ones.
BL-10 closed the `Learning #N` case (upstream `15ccb38`; the fork's parked `bin/check-citations`
would have mechanized it). The same class survives in referents that no such checker can model,
because they are prose provenance rather than a relation between two enumerable sets:
- `starter-kit/FRAMEWORK_LEARNINGS.md` Learnings **Source** column, four rows — #8 (`:25`, `escape #8` /
  `S7`), #9 (`:26`, the deictic "this session"), #11 (`:28`, `HANDOFFS.md` session `S1`, `BL-7`),
  #12 (`:29`, `S9–S16`, `Layer 1`/`Layer 7`). *(Line anchors re-derived by S34 on 2026-08-03, when
  the table moved out of `starter-kit/SESSION_RUNNER.md`, where they read `:375`/`:376`/`:378`/`:379`.)* All fork-only vocabulary with no referent in
  `upstream/main`. **Note the S7 collision this backlog itself can now cause:** upstream has since
  run its own S7 and S8, so "S7" in that Source column resolves to *neither* session unambiguously —
  the token got worse without anyone editing it.
- `starter-kit/RECOMMENDED_SKILLS.md` — `HANDOFFS.md` session `S1`.
- `starter-kit/HANDOFFS.md` — `(root HANDOFFS.md, session S1)`, in a **SEED** that becomes the
  adopter's own file, where the self-reference is actively misleading.
- `HOW_TO_USE.md:861` — *"anti-pattern #31 in the original methodology"*: a numbered referent in a
  project no reader has. **The closest true analogue to BL-10; arguably fix this one first.**
- `starter-kit/methodology_dashboard.py` — `BL-5` at ~9 sites and bare `Layer 4/7/8` at ~7 more: a
  fork-only backlog ID shipped inside adopter-installed code.
*Severity is lower than BL-10 by a stated test:* these are provenance/attribution tokens, so the
rule they annotate stands without them — the reader loses corroboration, not meaning. BL-10's five
were the argument itself.
*Blocker to decide FIRST:* `starter-kit/SESSION_RUNNER.md` says the Learnings table is append-only,
*"do not edit existing rows"*, and all four rows are merged upstream. Rewriting them needs an
explicit maintainer exception — **that decision, not the edit, is the deliverable.**
*Not mechanizable the same way:* prose provenance is not a two-set relation, so Learning #12's own
rule routes this back to a review-time grep (Learnings #7/#10), not to another assertion.
*The maintainer's own stated value now supports this item:* `f85a324` deliberately cited **no SHA**
for a real incident because both SHAs lived on an unpushed branch, reasoning that *"an unreachable
reference is precisely the trap Learning #13 was just added to prevent."* BL-11 is that same
principle applied to references already shipped to adopters. Worth quoting when the decision is put.

<a id="bl-12"></a>

**BL-12 — Two verified corpus defects found during BL-10's sweep, out of its declared scope.**
*Raised 2026-08-01; both measured, neither fixed (FM #17). Both re-measured at the S26 resync, and
the first one grew.*
- **The `"19 anti-patterns"` count claim — FOUR live sites.** The list enumerates **20** (#20
  appended in v2.5; the size claim was never recounted), and the workstream file self-contradicts at
  `:306` — *"Anti-patterns #9, #10, #11 … The remaining 17"* = 20. The sites, with their
  dispositions, because they differ:
  - `workstreams/RESEARCH_DOCUMENTATION_WORKSTREAM.md:55` — *"The 19 anti-patterns"*.
    `bin/_manifest.py`-**DISTRIBUTED**: adopters have the false claim. Fix needs the channel.
  - `README.md:475` — *"**19 documented anti-patterns**"*. Canonical-only.
  - `README.md:477` — *"the 19 anti-patterns as finding categories"*. Canonical-only.
  - `docs/RELEASE_HISTORY.md:34` — the v2.3 entry, *"19 documented anti-patterns"*. Canonical-only.
  **Treat all four as one fix, on this repo's own precedent:** `ac770fe`
  (*"update v2.3 anti-pattern count 13→19 to match workstream file"*) changed the workstream count,
  **both** README bullets and the `CLAUDE.md` v2.3 entry in a single commit, saying so outright —
  *"Also fixes the README Audit Mode bullet … same drift, same fix."* BL-9 L3 later moved that
  `CLAUDE.md` entry to `docs/RELEASE_HISTORY.md:34`, so the fourth site is the same site `ac770fe`
  already maintained once; the frozen-dated-entry convention does not shield it, because `ac770fe`
  established it is maintained prose that tracks the workstream file.
  *This bullet has now been miscounted twice — "one site" when raised, "two" at the S26 resync — both
  times by grepping the literal string `"19 anti-patterns"` and missing `"19 documented
  anti-patterns"`. Whoever fixes it: enumerate the list in the file and grep BOTH phrasings
  case-insensitively. Do not trust the 20 or the four above; that is the exact error being fixed.*
- ~~The Learnings table has no shape coverage~~ → **MOVED UPSTREAM. This is now
  [issue #65](https://github.com/KJ5HST/methodology/issues/65)**, filed by the maintainer on
  2026-08-01 (`f85a324`) and OPEN. It supersedes this bullet and is strictly broader: it covers the
  `HANDOFFS.md` receipt ledger as well as the Learnings table, proposes a `--all` mode for
  `bin/check-handoff`, and carries Learning #12's RED-first precondition verbatim. Its evidence is
  mutation-proved at `a4e2b30`, matching what this bullet asserted from upstream's S5 receipt.
  **Answering it is an outward-facing action and needs an explicit ask** — see the PR #64 block
  above. The fork's parked `bin/check-citations` (`268f1e5`) is a partial head start on the
  Learnings-table half only.

<a id="bl-13"></a>

**BL-13 — Upstream's own citation fix left an unattributed false claim standing in a distributed
file.** *Raised 2026-08-01 (S26), found while reconciling the resync; measured, not fixed (FM #17).*
`starter-kit/RECOMMENDED_SKILLS.md:94` now reads: *"`/caveman` … Stylistic compression; **the
methodology's own handoff length discipline** addresses token reduction without changing voice."*
`15ccb38` removed the dangling `Learning #34` citation and kept the assertion it was attributing.
*Measured at `e02538b`, not inferred:* `"length discipline"` occurs **once** in the entire
distributed corpus — that line — and twice in `docs/audits/2026-05-02-mattpocock-skills-evaluation.md`,
which is canonical-only and correctly attributes the rule to **rad-con**. So the claim survives with
no referent anywhere an adopter can reach.
*It is not merely unsupported; the corpus says the opposite.* Failure mode **#15** is *"Minimal
handoff"* (`starter-kit/SESSION_RUNNER.md:317`), the Phase 3D tripwire table flags *"Handoff is
<5 lines"* (`:339`), and `ITERATIVE_METHODOLOGY.md:509` lists *"the handoff gets a little shorter"*
as **erosion**. A reader told to compress handoffs is being pointed across a gate.
*Why this is BL-10's lesson and not a new one:* that session wrote, before any of this happened, that
three of the five citations were **worse than dangling** — they asserted framework rules that do not
exist — and that stripping just the numbers *"would have left unattributed false claims."* This is
that prediction landing. The fork's parked `1eac7a4` re-grounded this same row on FM #15 and the six
Minimum Handoff Requirements, and stated outright that there is no length rule to trade against.
*Scope:* one distributed file, one table cell. **DISTRIBUTED**, so the fix lands upstream and the PR
needs a go-ahead — but the evidence package is fork-side work and is the part that matters. `/zoom-out` on the same line
is a weaker sibling: upstream's replacement is *true but unlocated* (it describes a structured
architecture survey and points at nothing), where `1eac7a4` cited
`INHERITED_CODEBASE_FAMILIARIZATION_CAMPAIGN.md` §Sub-Agent Dispatch Pattern. Not false; note it,
do not bundle it.
**PR OPENED 2026-08-10 (S73):** [upstream PR #68](https://github.com/KJ5HST/methodology/pull/68),
re-verified against `upstream/main` fresh (no drift since this item was raised — `upstream/main` had
not advanced past the `e02538b` resync at all), re-grounded the row on FM #15 + the Minimum Handoff
Requirements rather than reusing `1eac7a4`'s wording verbatim (that text answered a since-superseded
corpus state — a dangling `Learning #34` citation that no longer exists to remove). `bin/tests.sh`
84/84 and `bin/check-links` OK on the PR branch. Awaiting maintainer review; not yet merged.
**Turned `CONFLICTING` 2026-08-11, diagnosed same day (S76).** Root cause, confirmed with
`git merge-tree --write-tree --name-only upstream/main <branch>` (not inferred): **`CHANGELOG.md` is
the only conflicting path** in all of #68/#69/#70 — every other touched file, including
`starter-kit/HANDOFFS.md` in #69, auto-merges clean despite PR #66 also touching it. This PR (and
#69/#70) branched from the shared base `e02538b` at 05:00 UTC 2026-08-11; PR #66 merged into
`upstream/main` (`a2a7275`) at 15:15 UTC the same day, landing a 9-commit batch
(`e02538b..a2a7275`: two upstream sessions, S9 and S10) that rewrote `CHANGELOG.md`'s header
source-tag prose (lines 17-20 at the base) and prepended several new dated entries — the identical
top-of-ledger insertion point every session's own new entry also targets. Git's three-way merge
cannot reconcile two independent prepends at the same location plus a genuine content edit on the
same lines, so it conflicts by construction, not because of any defect in this PR's own change.
[PR #71](https://github.com/KJ5HST/methodology/pull/71) does **not** conflict because it was branched
at 16:36 UTC, after #66 had already merged — its base `CHANGELOG.md` already includes the batch.
**Fix is mechanical: rebase onto current `upstream/main` and re-resolve the `CHANGELOG.md` prepend
(keep both sides' entries, reorder by date), not a content change** — not yet done; needs a
go-ahead, since it touches an open upstream PR branch. Same root cause and same fix shape apply to
#69 and #70 below; see this note rather than repeating it.
**REBASED AND FORCE-PUSHED 2026-08-11 (S76, operator-directed).** All three rebased onto
`upstream/main` (`a2a7275`, unchanged since diagnosis), `CHANGELOG.md` resolved by keeping both
sides' entries with the rebased PR's own new entry placed above the already-merged PR #66 entries
(newest-on-top, matching the ledger's own convention) — `f1dd996` → `b4ceb73`. Confirmed clean with
`git merge-tree --write-tree --name-only upstream/main <branch>` (no `CONFLICT` output) before
pushing, not assumed from a successful `rebase --continue` alone. `bin/check-links` OK on the
rebased tree. `gh pr view 68 --json mergeable` → `MERGEABLE` after GitHub recomputed (took under a
minute; read `UNKNOWN` immediately after push, which is normal async lag, not a second problem).
**Found, not fixed, while verifying: a latent version collision with PR #71, unrelated to the
conflict just fixed.** Both #70 (this item's fix, unchanged by the rebase) and the already-open
#71 bump `DASHBOARD_VERSION` `"2.10.2"` → `"2.10.3"` for unrelated changes — #70 branched before
#71 existed, so no git conflict today, but whichever of the two merges *second* will re-diff
against a tree where the string already reads `2.10.3`, which is either a silent no-op (if by then
identical) or a fresh conflict on that exact line. Neither PR's own content is wrong; this is
sequencing, decided by merge order the fork does not control. Not raised as its own BL item —
small enough to note here and revisit once the maintainer merges either one.

<a id="bl-14"></a>

**BL-14 — The `commit:` answer slot: a distributed promise with no owner and no detector.**
*Raised and PARTIALLY CLOSED 2026-08-02 (S28). The fork-side half shipped; the distributed half is
prepared and awaiting a go-ahead — recorded as "blocked on the channel" until the 2026-08-03
re-triage.* Nominated by S27's `next_steps` as a pre-existing escape it
declined to bundle (FM #17).
**The defect.** `commit:` may legitimately read `pending` when written — a close-out receipt ships
inside the very commit whose sha it would name, the chicken-egg the ratified plan solved by
deferring. The distributed spec then promises a collector: `starter-kit/HANDOFFS.md:64`
(*"`pending` until the next session reconciles it"*) and `:78-79` (*"the next session reconciles
them to real shas"*), ratified at
[`close-out-receipt-durable-artifact-plan.md:87`](close-out-receipt-durable-artifact-plan.md).
**No procedure ever assigned it.** `starter-kit/SESSION_RUNNER.md` Phase 0 step 6 reconciles
undocumented commits, a `CHANGELOG: pending` marker, and a missing-or-`status: pending` receipt —
and says nothing about a `status: complete` receipt whose `commit:` is still `pending`. Nothing
detected it either: `bin/check-handoff` read only `blocks[0]`, and `pending` is not in
`BARE_PLACEHOLDERS`.
*Measured over both ledger files with the checker's own parser, never grep:* **9 of 32 receipts
named no sha in the answer slot** — 7 literal `pending` (S27, S22, S21, S20, S19, S18, S6) plus
S26 and S25 reading `this commit — …`, **S25 containing no sha anywhere**. The oldest, S6, had
stood **25 days**.
*The base rate corrects the folk history:* the successor-reconcile has fired **6 times, only 4 of
them deliberately**, all inside one 8-hour window on 2026-07-25 — one operator, by hand. (`7817989`
is not a seventh: it is S3 completing its **own** receipt 2m26s later.) It was never a procedure.
*This is [Learning #9](../../starter-kit/FRAMEWORK_LEARNINGS.md)'s own remedy — gate-on-write AND
reconcile-on-read, neither dependable alone — unapplied to the one sentinel-bearing key that needed
both.* Two archived receipts had already **docked their successors points** for exactly this
(`docs/archive/HANDOFFS-archive.md:569`, `:632`) without anyone fixing it.
**SHIPPED (fork-local, canonical-only, no channel):** the ledger repair of all 9 (`7752114`), plus
the **answer-slot rule** in `bin/check-handoff` — every receipt *except the newest* must have a sha
as its `commit:` value's **first token**. The newest is exempt **positionally, not by value**, so
the chicken-egg cannot return. Test 25 (13 assertions incl. a live-corpus assertion against the real
ledger) + `--archived`. **8 mutants, 8 killed.**
**STILL OPEN, and it is the half that matters — DISTRIBUTED, needs the channel.** The spec still
promises a reconcile that no procedure assigns. The fix is one of two forks, and *choosing between
them is the deliverable*, not the edit: **(A) schedule it** — add the `commit:` case to
`SESSION_RUNNER.md` Phase 0 step 6; or **(B) delete the promise** — drop "the next session
reconciles it" from `starter-kit/HANDOFFS.md:64`/`:78-79` and let the state predicate stand alone.
The shipped detector is **agnostic between them** and correct under either, which is why it could
ship first. Seven distributed sites currently scope "reconcile" to `status: pending` only:
`starter-kit/SESSION_RUNNER.md:18`, `:44`, `:343`; `starter-kit/FRAMEWORK_LEARNINGS.md:26`;
`ITERATIVE_METHODOLOGY.md:148`; `starter-kit/SAFEGUARDS.md:179`; `starter-kit/BOOTSTRAP.md:324`.
*(Re-derived by S34 on 2026-08-03 — `git grep -n 'status: pending' -- <the DISTRIBUTION sources>`.
The seventh site was `SESSION_RUNNER.md:376`, which is now Learning #9 in the extracted
`FRAMEWORK_LEARNINGS.md`; `BOOTSTRAP.md` shifted `:322`→`:324`. The count stays **seven** only
because `FRAMEWORK_LEARNINGS.md` is itself distributed.)* Per **Learning #8**, a fix must
reach every checklist that restates close-out, not just the canonical phase text.
**Upstream note, disclosed not absorbed.** `bin/check-handoff` is canonical-only but **not
fork-only**; it now diverges from `upstream/main` by S27's stub schema *and* this. Upstream
[issue #65](https://github.com/KJ5HST/methodology/issues/65) separately asks for an `--all` mode
over *different* ground. This is not that, is named nothing like it, leaves `validate()` on
`blocks[0]` (pinned by Test 25 N6), and **does not answer #65** — answering it remains an
outward-facing action needing an explicit ask. Two facts to hold before anyone does: #65's proposed
*"`session:` values are unique"* invariant is **false at full-ledger scope** (32 receipts, 28
distinct numbers — S3/S5/S7/S8 each collide across the two sequences), and its scope omits the
archive.
**Upstream's copy of S6 is upstream's to fix.** `upstream/main` still carries that receipt as
`session: S2, commit: pending`; the fork reconciled its own renumbered copy to `21fb521`, the only
sha that is an ancestor of *both* repos. No upstream action taken.
**DISTRIBUTED half — PR OPENED 2026-08-10 (S73):**
[upstream PR #69](https://github.com/KJ5HST/methodology/pull/69), choosing fork **(B) delete the
promise** over (A) schedule it — re-verified live: upstream's Phase 0 step 6 is byte-identical to
the fork's (confirmed by diff), never mentions `commit:` at all, and (A)'s real footprint turned
out larger than "add a case" (Phase 0's write permission is explicitly *append-only*; reconciling
an existing receipt's `commit:` field in place is a mutation, not an append — a doctrinal conflict
(A) would have to resolve first). Re-derived the "seven distributed `status: pending` sites" this
item cites: the same grep now returns **11**, not 7, on the current tree — none of the 11 mention
`commit:`, so (B)'s edit stays confined to `HANDOFFS.md` alone regardless. **Bundled with BL-17 in
the same PR** (same file, adjacent lines, one review pass). `bin/tests.sh` 84/84 and
`bin/check-links`/`bin/check-handoff` OK on the PR branch. Awaiting maintainer review; not yet
merged. **Turned `CONFLICTING` 2026-08-11, diagnosed same day (S76) — same root cause as BL-13's
#68 note above (`CHANGELOG.md` prepend-point collision with PR #66's merged batch, confirmed via
`git merge-tree` as the only conflicting path); needs the same rebase, not a content fix.**
**REBASED AND FORCE-PUSHED 2026-08-11 (S76, operator-directed), same run as BL-13's #68 — see that
entry for the shared method. `d47d4ee` → `e74de65`; the `starter-kit/HANDOFFS.md` auto-merge was
diffed against `upstream/main` (not trusted from a clean `rebase --continue` alone) and confirmed
to carry only this PR's own two intended edits, nothing lost or duplicated from PR #66's separate
edits to the same file. `gh pr view 69 --json mergeable` → `MERGEABLE`.** **A
third instance of the same promise, fork-only, still open:** the investigating agent
found a `starter-kit/HANDOFFS.md` "Size, and when to archive" section (fork-only — upstream has no
equivalent, since upstream has no archiving) that restates the identical unkept promise at its own
`:134-136`. Not part of the PR (nothing to fix upstream, since the section doesn't exist there);
needs its own small fork-local fix in a future session so the fork's own copy doesn't cite a
promise its own PR just deleted upstream.
*Follow-ons raised, deliberately not bundled (FM #17):* **BL-15** — `changelog_ref` carries the
identical escape in 13 of 32 receipts, but its false-positive surface is wider (a legitimately
pending PR number is plausible). **BL-16** — `bin/check-handoff:301-303`'s docstring claims the
canonical repo "has no root-level receipt ledger of its own," which is false here (13 receipts + a
19-receipt archive it knows nothing about).

<a id="bl-17"></a>

**BL-17 — The `changelog_ref` referent the seed does not offer, and the one title that is stale.**
*Raised 2026-08-02 (S29) out of BL-15's settlement; measured, not fixed (FM #17).*
Two halves that share one root cause: **the distributed spec offers no locator a fork-local session
can actually write.** `starter-kit/HANDOFFS.md:63` gives `PR #N` (there is often no PR) and a
short-sha (unknowable while the receipt is being written). **0 of 32 receipts use either.** All 32
invented the same third form — `CHANGELOG.md "<its ### heading>"` — and eight then reached for a
line number on top. *That vacuum is why the anchors existed*, so the shipped prohibition treats the
symptom and this item is the cause.
- **The DISTRIBUTED half — PR OPENED 2026-08-10 (S73).** Bless the quoted `### ` heading as a
  third locator form at `starter-kit/HANDOFFS.md:63`, and state that a line number is not a locator
  into a ledger. Per **Learning #8** a fix must reach every checklist restating close-out.
  [upstream PR #69](https://github.com/KJ5HST/methodology/pull/69) (bundled with BL-14's
  distributed half — same file, adjacent lines). Confirmed byte-identical against `upstream/main`
  before editing; also found `bin/check-handoff`'s own remediation-hint text already teaches the
  `CHANGELOG.md "<its ### heading>"` convention the spec never blessed, so the wording matches what
  the checker already prints. `bin/tests.sh` 84/84 OK on the PR branch. Awaiting maintainer review;
  not yet merged.
- **The fork-side half, unblocked but deliberately deferred.** Stale quoted titles are the failure
  mode the shipped rule cannot see. Measured over 32 receipts: **22 resolve byte-exact, 9 more after
  folding markup only (backticks, `**bold**`, `--`/`—`, and — declare it, S29 did not at first — an
  ASCII `->` against a `→`), and 1 resolved nowhere**: root-S22, whose entry `de46858` retitled **23
  minutes** after the receipt was written, to correct a false claim, while rewriting four other
  fields of that same receipt and leaving `changelog_ref` alone. S22 is repaired in `7c8284e` as a
  disclosed judgement call; the *class* is untouched. **Do not mechanize this as a resolution check
  without reading why it was rejected** (`bin/check-handoff`, THE LOCATOR-FORM RULE): a checker that
  asserts every title resolves goes red whenever someone legitimately retitles an entry — and this
  repo retitles entries *to correct false claims*. Four retitle events already exist; of the two
  receipts ever exposed to one, **one broke**. That is a 50% conditional rate on a 25-day-old corpus,
  not a 1-in-32 rate.

<a id="bl-18"></a>

**BL-18 — The same line anchors, in `key_files`, where the checker's own schema requires them.**
*Raised 2026-08-02 (S29); measured, not fixed (FM #17). This is the larger half of the defect
BL-15's settlement uncovered, and it was scoped out by operator decision, not by oversight.*
Root-relative live-ledger anchors across **all** receipt keys: **30 in 14 receipts** — **20 in
`key_files`**, 9 in `changelog_ref` (repaired), 1 in `next_steps`. They decay identically; the
`changelog_ref` nine were merely the ones inside the settled question.
*Why it is a genuinely harder item, and not just a bigger one:* `bin/check-handoff`'s
`KEY_FILES_RE` **requires** `key_files` to carry a `path:line` token, so a prohibition and a
requirement meet head-on in one field. Worse, archive-S4's entire `key_files` value is
`CHANGELOG.md:35 (issue #55 ledger entry)` — repairing it means **fabricating a source citation
into a frozen 2026-07-08 archived receipt**, which no measurement can supply. Verified: after
stripping ledger anchors, 13 of the 14 receipts still satisfy `KEY_FILES_RE`; **archive-S4 does
not.**
*Method note for whoever takes it:* judge each anchor at the tree where its value **first appeared**
(walk `git log --all --full-history` with the checker's own parser), never at the tree its `commit:`
names — that field named the wrong tree for 2 of the 8 `changelog_ref` receipts, once because it
leads with a Phase 1B *claim stub*.

<a id="bl-19"></a>

**BL-19 — The framework's context cost: adopter heuristics and the design deficiencies behind them.**
*Raised 2026-08-02 (S30). Operator-assigned planning session; the plan shipped, nothing was
implemented.* **The deliverable is [`framework-context-cost-plan.md`](framework-context-cost-plan.md)
— read it rather than this entry, which is an index and deliberately carries no numbers.**
*What it settles:* one of the three expenses is **declined as framed** (coordination residue is a
maintainer cost with no adopter analogue; its true analogue is record growth); a resolution check and
a numbered-set growth gauge are both declined with reasons; five heuristics are specified, two
load-bearing.
*Why it is not just a monitoring proposal:* `starter-kit/SESSION_RUNNER.md:280` already mandates the
countermeasure in prose — *"grep nearby prose for set-size claims that may have drifted"* — and six
of six backlog items still carried a wrong number. That is this corpus's controlled comparison of
MECHANIZED versus DOCUMENTED, and it forecloses "add a sentence" before anyone proposes one.
*The plan's §5 was RE-QUEUED 2026-08-03 (S33) against the operator's three stated goals* — context
tax, **automated** trimming, and user instructions — after its original sequence was found to be
ordered by *what needed no permission*. The two items that serve those goals most directly (extracting
the Learnings table, and the doctrine into the two seeds) had been marked BLOCKED on a constraint
nobody imposed; the extraction is now **first in the queue**. S31 (ledger split) and S32 (the Phase 1B
carve-out in `.githooks/pre-commit`, the hard precondition for the diff-scoped prohibition) are
shipped. **An outward-facing step is not a block — but it is still not authorization:** every PR,
issue, comment, tag or release needs an explicit ask, each time.
*Five open decisions belong to the operator, not to an agent* — plan §7. **Three were taken at S31**
(run S31; state the trigger as a rate; cut at a day seam); §7's own five — the S39 parked branch, the
`CLAUDE.md` version-pointer sink, DVX's `docs/planning/` scope, whether S40 is worth it, and the
archive-trigger form — **remain open except the last, which S31 settled as a rate.**

<a id="bl-20"></a>

**BL-20 — the seed still documents only the `- **Model:**` list form the live ledger does not
use. RESIDUAL ONLY; the defect itself is FIXED.**
*Raised 2026-08-02 (S31); fixed 2026-08-11 (S79) as option (1) of three — `CHANGELOG_MODEL_RE`
widened so `bin/model-report`'s Source 1 reads both dialects. Closed history archived verbatim to
[`BACKLOG-archive-2026-08-15.md`](BACKLOG-archive-2026-08-15.md).*
**What is still open, and only this.** Option (3): change the distributed seed
(`starter-kit/CHANGELOG.md:42`, `:57`, `:69`) to document the bare `**Model:**` form this repo
actually writes. It would close the last gap — the seed and the live convention still disagree, and
the widened regex tolerates that disagreement rather than settling it. It is a **DISTRIBUTED**
change that ships upstream and **needs its own go-ahead**. Option (2) (normalise the live entries to
list form) is not merely untaken but ruled out: it rewrites dated `CHANGELOG.md` entries, which the
v2.7.1 convention forbids outright.

<a id="bl-21"></a>

**BL-21 — When the Phase 1B carve-out is contributed upstream, two seed sentences must ship with it.**
*Raised 2026-08-03 (S32) by the change that will eventually create the drift. Scoped DOWN from how it
was first written, by an adversarial review that refuted the stronger claim — recorded here because
the refutation is the useful part.*
**Not a live defect, and the distinction is the item.** S32 gave `.githooks/pre-commit` one exemption
(the Phase 1B claim; see that date's ledger entry). Two distributed files state the hook's contract
without it — `starter-kit/SAFEGUARDS.md:167` and `starter-kit/BOOTSTRAP.md:320`, the latter as an
explicit list (*"It never blocks a repo that has no ledger yet, and it skips merges/rebases"*). But
both seeds designate the **canonical reference implementation** by URL
(`SAFEGUARDS.md:171` → `KJ5HST/methodology/blob/main/.githooks/pre-commit`), that file is
byte-identical to `upstream/main`, and `grep -c githooks bin/_manifest.py` is **0** — no adopter
receives the hook through `bin/sync`. The carve-out exists only in this fork, in a canonical-only
file. **So no adopter-reachable sentence is false today**; it becomes false at the moment the hook
is contributed upstream, and not before.
**Two facts that keep this item small.** (1) The exemption list was *already* incomplete at the
hook's birth (`dc8aa76`): neither seed mentions the empty-index exit (`git commit --allow-empty`
passes) or `rebase-apply`/`git am`. These are summary-level docs that point at the implementation,
by design. (2) The divergence direction is **fail-safe** — the seeds describe a *stricter* gate than
the hook enforces, so no adopter instruction breaks; the failure mode is a reader who expects a
refusal and gets a pass.
**Proposed wording, written here so the upstream PR carries it without re-deriving it.** One clause
in each, no restructuring:
- `SAFEGUARDS.md`, appended to the bullet list — *"**One exemption: the Phase 1B claim.** A commit
  staging only `HANDOFFS.md` (`SESSION_NOTES.md` may ride along) whose diff adds a receipt block and
  whose every added `status:` line reads `pending` passes: it is written before any technical work,
  so it has no action to record yet, and Phase 3F records it with the rest of the session. Note the
  width — any other edit inside `HANDOFFS.md` in that same commit rides through with it, and Phase 0
  reconcile-on-read is what reads those."*
- `BOOTSTRAP.md`, extending the existing list — *"…and it skips merges/rebases, and the Phase 1B
  claim commit."*
**Verification when it ships:** `python3 bin/check-links` green; `bin/status` will show both files as
drift for every adopter, so the `bin/status`→`bin/sync` pass is the second half of the work.
**Blocked *behind* a decision nobody has made yet: whether this hook is contributed at all** —
not on any general channel state (`.githooks/pre-commit` being canonical-only was itself a ratified
decision, BL-6 item 3). **Re-verified 2026-08-10 (S73), NOT bundled into the PR batch opened this
session** — the precondition is still unmet: `git grep -c githooks bin/_manifest.py` is still 0
(never distributed to adopters), and `.githooks/pre-commit`'s Phase 1B exemption logic (`a56dff8`)
is fork-only — confirmed `upstream/main`'s own canonical copy at the URL this item's own proposed
sentences would cite has zero exemption logic (still the pre-exemption `dc8aa76` shape; the two
files have also further diverged, not converged, since this item was raised — `.githooks/pre-commit`
was BYTE-IDENTICAL to upstream when written, it is not now). Landing the two sentences now would
describe a hook neither the cited canonical URL nor any adopter's copy actually has — the same
false-on-arrival shape BL-21 itself was written to avoid. Leave exactly as scoped.

<a id="bl-22"></a>

**BL-22 — `DOC_ONLY_SOURCE_LOC_MAX = 200`: an unexamined round number, protected by no test, that
decides a user-visible risk verdict in a DISTRIBUTED file.**
Raised 2026-08-03 (S36) while checking whether the new trimmer could ship without perturbing adopter
scoring. Not a defect this session introduced, and deliberately not folded into it (FM #17).

**What it does.** `tools/methodology_dashboard.py:248` (and its byte-identical `starter-kit/` twin).
`detect_doc_only` runs marker-override → **source-LOC cap** → corpus-disjunction; the cap is the
short-circuit at `:1918` — above 200 lines of source, a repo is **not** doc-only, so it keeps the
code-centric `Testing` dimension and can earn a HIGH **"No test infrastructure"** risk. Below it, and
with a doc corpus, the repo is exempted and scored on a render/verification proxy instead. The
constant therefore decides, for every adopter, which of two scoring regimes applies.

**Provenance, traced not assumed.** Introduced by `b2efd76` (2026-07-08, *"feat(dashboard): score
document-only repos fairly (BL-5)"*). The commit message, the `[BL-5]` ledger entry
(`docs/archive/CHANGELOG-through-v3.6.md:1375`) and `dashboard-signal-integrity-plan.md` all state
the cap's **purpose** — *"keeps a mixed tooling repo … from being silently exempted"* — and **none
states where 200 came from.** Two tells that it was chosen rather than measured:

- its sibling `DOC_ONLY_DOC_LOC_MIN` is **also 200**, for an unrelated quantity (doc lines, not
  source lines);
- **no test asserts the value.** The only test that touches it *overrides* it to `4100`
  (`tools/test_methodology_dashboard.py:2252-2255`). Change 200 to anything and the suite stays green.

```sh
git log --oneline -S DOC_ONLY_SOURCE_LOC_MAX -- tools/methodology_dashboard.py   # -> b2efd76 only
grep -rn 'DOC_ONLY_SOURCE_LOC_MAX' tools/test_methodology_dashboard.py           # override, never an assertion
```

**It is already on record as having been wrong once.** The comment above `FRAMEWORK_INSTALLED_SOURCE`
(`tools/methodology_dashboard.py:~450`) documents a real **148-LOC** utility repo that correctly read
`code` and, after `bin/sync`, flipped to `doc-only` and **lost a TRUE "No test infrastructure" risk** —
*"The old source cap had been masking that."* 148 < 200, so the cap alone misclassifies that repo.

**Why it is worth an item rather than a shrug.** This is the class of value the operator's
derived-value work exists to catch — a number that reads as calibrated, is not, sits in an
adopter-distributed file, and drives a risk verdict adopters act on.

**It is NOT load-bearing for queue item S39′, and this paragraph used to say it was.** The original
claim — *"shipping `methodology_trim.py` (1,632 LOC, 8.2× the cap) requires adding it to
`FRAMEWORK_INSTALLED_SOURCE`, and the softness of the threshold is exactly why that exclusion cannot
be skipped in favour of re-tuning the number"* — was right that re-tuning is the wrong move and wrong
about the dependency, in two ways S39′ measured:

- **The tuple entry accomplishes nothing on its own.** With `methodology_trim.py` on the exclusion
  list and no content rule for it, a synced doc fixture still read `doc_only` False, `source_loc`
  1,632 and a HIGH "No test infrastructure" — identical to having never touched the tuple. What does
  the work is `is_framework_installed`'s per-name **content** gate; the membership list is now derived
  from it, so the two cannot be separated again.
- **Once recognition lands, this constant never sees the file.** A recognized install is categorized
  `vendor` before the source cap is consulted, so `DOC_ONLY_SOURCE_LOC_MAX` is not on S39′'s path at
  all. Verified on two real `bin/sync` runs: `source_loc` is **0** both before and after, and the
  trimmer's lines appear in `vendor` instead — 1 file before, **2 after**. No absolute LOC is quoted
  on purpose; the figure this paragraph first carried was stale within the hour, because both
  executables grew under the same session's edits. Re-derive it if you need it.

**BL-22 therefore stands entirely on its own merits, unblocked and unblocking**, and the merits are
unchanged: 200 has no derivation, no test asserts it, and the comment above `FRAMEWORK_INSTALLED_SOURCE`
still records a real **148-LOC** repo the cap alone misclassifies. The deliverable is still a decision.

**The deliverable is a decision, and "leave it at 200, with the reasoning written down" is a fully
correct outcome.** Options: (a) derive a value from real adopter repos and record the derivation;
(b) keep 200 and document it as a deliberate, stated heuristic; (c) pin whatever value survives with
a test so it cannot drift unnoticed. (c) is worth doing under any of the three. **Runnable fork-side;
the fix lands in a DISTRIBUTED file, so the PR needs the operator's go-ahead** — batch it with the
other distributed work rather than sending it alone.

**DECIDED (b)+(c), PR OPENED 2026-08-10 (S73):**
[upstream PR #70](https://github.com/KJ5HST/methodology/pull/70). Re-verified first that no prior
session had actually made this decision despite being carried as "prepared" through seven handoffs
(S66–S73) — `git log --all --grep="BL-22"` turns up only this item's own raise and this session's
own claim, never a decision commit. (a) declined as disproportionate to a bundle-PR session (needs
a defined measurement corpus this session doesn't have). Shipped: a comment above the three
constants recording them as deliberate, unmeasured heuristics, plus a direct regression test
(`test_doc_only_thresholds_are_pinned_not_left_to_drift`) pinning all three current values —
`test_source_cap_boundary` already pinned `DOC_ONLY_SOURCE_LOC_MAX` *indirectly* via hardcoded
200/201 literals, but that coverage would silently vanish if that fixture were ever rewritten to
derive its boundary from the constant instead. `DASHBOARD_VERSION` 2.10.2 → 2.10.3 in both
`tools/` and `starter-kit/` twins. `python3 tools/test_methodology_dashboard.py` 198/198 and
`bin/tests.sh` 84/84 on the PR branch. Awaiting maintainer review; not yet merged.
**Turned `CONFLICTING` 2026-08-11, diagnosed same day (S76) — same root cause as BL-13's #68 note
above (`CHANGELOG.md` prepend-point collision with PR #66's merged batch, confirmed via
`git merge-tree` as the only conflicting path, despite this PR's own substantive files —
`tools/methodology_dashboard.py` / `starter-kit/methodology_dashboard.py` /
`tools/test_methodology_dashboard.py` — never being touched by #66 at all); needs the same rebase,
not a content fix.**
**REBASED AND FORCE-PUSHED 2026-08-11 (S76, operator-directed), same run as BL-13's #68 — see that
entry for the shared method and for a latent `DASHBOARD_VERSION` collision with PR #71 found while
verifying this one (both bump `2.10.2` → `2.10.3` independently; not a conflict today, sequencing
risk at whichever merges second). `d56b983` → `13796c4`. `python3 -m unittest
tools/test_methodology_dashboard.py` on the rebased branch: 198/198 minus the same 2 pre-existing
`FRAMEWORK_INSTALLED_SOURCE`/`CHECKLIST_EXEMPT` failures BL-31 already found and fixed in the
still-unmerged PR #71 — confirmed present on unmodified `upstream/main` itself via a throwaway
worktree before trusting that they weren't introduced by this rebase. `gh pr view 70 --json
mergeable` → `MERGEABLE`.**

<a id="bl-23"></a>

**BL-23 — Issue #65's proposed invariants collide with fork state issue #65 doesn't know about.**
*Raised 2026-08-08 (S47), operator-directed review of #65 against work planned for an upstream PR.
Measured, not fixed (FM #17); answering #65 in any form remains an outward-facing action needing an
explicit go-ahead. Full evidence trail: [`issue-65-collision-review.md`](issue-65-collision-review.md).*

Two real collisions, both re-derived independently — this session's own greps plus a 4-agent
read-only investigation, agreeing on every cited fact:

1. **Evidence A's anchor has already moved.** #65 tests mutations against
   `starter-kit/SESSION_RUNNER.md`'s `## Learnings (added by sessions)` section. S34 (`ed22ace`,
   2026-08-03) already extracted the entire 13-row table out of that section into a new distributed
   file, `starter-kit/FRAMEWORK_LEARNINGS.md` (`# Framework Learnings`), leaving only a pointer
   paragraph under the old heading (`starter-kit/SESSION_RUNNER.md:362-364`). A
   `SESSION_RUNNER.md`-anchored implementation of Evidence A would find zero rows to mutate. S34's own
   claim flagged this exact tension as open (*"(d) the interaction with open upstream issue #65"*,
   `HANDOFFS.md:554`) and never resolved it — no session between S34 and S46 (twelve sessions)
   mentioned #65 again. S34's PR is prepared, vetted, and **not opened**, waiting on a go-ahead
   unrelated to this item (`framework-context-cost-plan.md:472`; `CHANGELOG.md` "S34's PR remains
   prepared and unopened"). Confirmed live against `upstream/main`: the table is still in the old
   location there today, so #65 is accurate *against upstream* — the collision is with the fork's
   unshipped state, not with reality as the maintainer currently sees it.
2. **Evidence B's own proposed invariant is false on this repo's real ledger.** *"`session:` values
   are unique"* does not hold: 51 combined receipts across `HANDOFFS.md` +
   `docs/archive/HANDOFFS-archive.md`, 47 distinct — S3/S5/S7/S8 each appear twice, because the fork
   and `upstream/main` run independent `S<N>` counters that this ledger's own header documents as
   colliding by design (`HANDOFFS.md:16-21`: *"a receipt is identified by session + date, never by
   number alone"*). Not a new discovery — BL-14 recorded the same falsification at 32/28 receipts —
   but it was never connected back to #65 itself as its own tracked item.

**Not a collision, checked and cleared:** none of BACKLOG.md's "runnable now up to the PR" items
(BL-12's first bullet, BL-13, BL-14's distributed half, BL-17's distributed half, BL-21) touch the
Learnings table, `FRAMEWORK_LEARNINGS.md`, or `bin/check-handoff`'s fence/key structure.
`bin/check-handoff`'s already-shipped BL-14/BL-17 cross-block checks (`check_answer_slots`,
`check_locator_forms`) do not implement any of #65's four Evidence-B asks and explicitly disclaim
answering it, in both the module docstring (`bin/check-handoff:72-76`) and a pinned test
(`bin/tests.sh` Test 25 N6) — no duplication risk.

**Adjacent, not blocking:** the parked `bin/check-citations` (branch
`docs/bl-10-dangling-learning-citations`, not on `main`) is a partial, already-broken answer to
Evidence A's contiguity check — hard-anchored to the pre-S34 file/heading, it now exits
`GUARD FAIL` against the current tree (this file's own S34 regression note, above). Whoever revives
it must retarget both constants first. The sibling branch `docs/learning-13-handoff-predictions` has
zero delta from `main` (already merged as PR #63) and should simply be pruned — no collision, just
stale housekeeping a prior session's `next_steps` asked for and nobody did.

**The deliverable is a decision, not an edit — same shape as BL-8/BL-22.** When S34's Learnings-table
PR is ready to open (its own go-ahead, separate from this item's), the operator should decide
whether/how to also flag #65 — e.g. a PR-description note to the maintainer, a direct comment on #65
once authorized, or leaving it for the maintainer to discover at review time. **Answering #65 in any
form is an outward-facing action and needs an explicit ask**, same rule as BL-12's second bullet.

<a id="bl-26"></a>

**BL-26 — Issue #67 and PR #66 checked against this fork's current state: neither is addressed, and
PR #66 has its own unfixed collisions.** *Raised 2026-08-09 (S56), operator-directed — offered and
declined as an alternative at BL-25's claim (S53) and left un-investigated across five prior sessions'
`next_steps`. Measured, not fixed (FM #17). Full evidence:
[`issue67-pr66-review.md`](issue67-pr66-review.md).*

**Issue #67** (`check_stale_version()` advertises `--sync`, a 26-file/25-repo portfolio write, as the
remedy for one stale copy) **reproduces verbatim in this fork's own `tools/methodology_dashboard.py`
and its `starter-kit/` twin** (`DASHBOARD_VERSION` 2.13.0, already past the `v2.10.2` the issue's own
example cites) — a live, currently-**shipped** defect, not merely an upstream gap this fork hasn't
pulled a fix for. All three parts reproduce: the warning still prints only the portfolio remedy
(`:774-777`), bare `--dry-run` still falls through to a full write (`:3923-3928`, reproduced live this
session), and none of the issue's four suggested fixes exist in `print_usage()`. Fork-side-fixable
today, independent of upstream — same class as BL-20/BL-22.

**PR #66** (Failure Mode #28 + `context_budget.py`, still `OPEN`/`MERGEABLE`) is **not safely
mergeable as-is**, two concrete collisions, both reproduced rather than inferred:
1. `install_hook()` targets `.git/hooks/pre-commit` unconditionally, with no `core.hooksPath`
   awareness — silently a no-op against this fork's own `.githooks/pre-commit` convention
   (`core.hooksPath = .githooks`, BL-6 item 3), printing a false "installed" success message. The
   PR's own dev-session note records `core.hooksPath` as unset in its author's test environment, so
   this path was never exercised there either.
2. `bin/check-handoff --all`'s new duplicate-`session:` check (built to answer issue #65) keys on the
   bare session id with no date component — **the exact invariant BL-23 already found false against
   this repo's real ledger** (S3/S5/S7/S8 each name two different real sessions, by this repo's own
   documented fork/upstream dual-sequence design). Re-verified live this session: still 4 duplicates.
   This fork's own `bin/check-handoff:74` already disclaims answering #65 for precisely this reason;
   PR #66 answers it anyway and inherits the flaw as shipped code.

**Adjacent, not a collision:** PR #66 overlaps ground this fork's own `framework-context-cost-plan.md`
(BL-19) already planned as **S45** (`bin/check-context-budget`, still unshipped) but goes further —
an actual commit-refusing size gate, where BL-19's five heuristics are all read-only/dashboard-only.
Whether this repo wants a size-enforcing gate at all is an undecided, operator-level design question,
parallel to BL-19 §7's existing decision items — not resolved here.

**Issue #67 thread: a full fork-side fix plan, PROPOSED 2026-08-09 (S57), RATIFIED as written
2026-08-09 (S58), operator-directed both times.** Not implemented — ratification approves the design,
it is not a go-ahead to implement (a future session's own deliverable) and not a go-ahead for any
upstream-facing action (the plan's own §9 restates this repo's ask-before-outward-facing-action rule
as a binding gate on itself). Covers all four of the issue's suggested fixes (scoped remedy message, a
generalized `--sync [TARGET_DIR]` in place of a second flag, a `.gitignore`-aware `--force` gate, and a
hard error on bare `--dry-run`), reached via a 3-candidate design panel (scored by 6 independent
judges, none scored above 7/10) synthesized into one design, then itself put through a second,
independent four-lens adversarial review that found and fixed one high-severity defect (the
create-gate silently blanket-gates any target directory that isn't a git repo yet — reachable through
the plan's own new capability) plus several medium/low citation and test-soundness defects. Full plan:
[`issue67-fork-side-fix-plan.md`](issue67-fork-side-fix-plan.md). **PR #66 thread unchanged, still
open** — neither session touched it.

No outward-facing action taken; PR #66 remains exactly as found. Issue #67 now has a ratified,
implementation-ready plan but is still functionally unaddressed — the live defect this plan describes
is still shipped; nothing changes there until a future session implements it.

**PR #66 thread: proposed fix drafted and posted as review comments, 2026-08-10 (S67),
operator-directed.** Both collisions above re-verified live against `df6a9918` (PR head, unchanged
since 2026-08-08) before drafting — `install_hook()` still targets `<git-dir>/hooks/pre-commit`
unconditionally (`starter-kit/context_budget.py:472-490`), and `validate_ledger()`'s duplicate check
still keys on bare `session:` (`bin/check-handoff:204-212`); the real ledger still reproduces the
second collision exactly (`S3`/`S5`/`S7`/`S8` each appear twice across `HANDOFFS.md` + both archives).
**Proposed fix, not implemented:** (1) `install_hook()` should check `git config --get
core.hooksPath` first and target that directory when set, falling back to `<git-dir>/hooks` only
when it's unset — a general correctness fix, not a fork-specific carve-out, since any repo using that
convention hits the same silent no-op. (2) `validate_ledger()`'s duplicate check should key on
`(session, date)` instead of `session` alone, matching the invariant `HANDOFFS.md` itself documents
(*"a receipt is identified by session + date, never by number alone"*) rather than the module
docstring's stronger, locally-false claim that session ids are unique. **Posted to PR #66 as three
review comments** — one general summary plus two inline `suggestion` blocks, each anchored to the
exact file/line/commit the defect reproduces at:
[general](https://github.com/KJ5HST/methodology/pull/66#issuecomment-5246274123),
[hook-install suggestion](https://github.com/KJ5HST/methodology/pull/66#discussion_r3753541194),
[duplicate-check suggestion](https://github.com/KJ5HST/methodology/pull/66#discussion_r3753543217).
**This is a comment, not a commit** — no code changed, nothing pushed to the PR branch, and the
suggestions are the PR author's to accept, reject, or ignore. Whether this fork's own copies of
`bin/check-handoff`/`context_budget.py`-equivalents ever need the same fix independently of what
happens to PR #66 is a separate, not-yet-raised question — this repo does not carry
`context_budget.py`, and its own `bin/check-handoff` has no `--all` mode to share the defect with
(disclaims answering issue #65 outright, per BL-23).

**Issue #67 thread: IMPLEMENTED fork-side, 2026-08-10 (S62), operator-directed.** All four fixes from
the ratified plan landed in both `tools/methodology_dashboard.py` and its `starter-kit/` twin
(byte-identical), `DASHBOARD_VERSION` 2.13.0 → 2.14.0, 17 RED-first tests
(`TestIssue67ScopedSync` in `tools/test_methodology_dashboard.py`), `bin/tests.sh` 185/186 (Test 9's
pre-existing expected failure, unrelated). Commit `7d682fa`. **Not the same as closed**: this is the
fork-side half only — the live defect no longer ships in this fork's own copies, but the upstream
issue itself is still open, and no PR has been opened against `KJ5HST/methodology` (the plan's own §9
gate — needs a separate, explicit go-ahead, asked for again at that time). **PR #66 thread still
untouched and still open** — this item did not touch it.

**PR #66 thread: MERGED 2026-08-11, both review findings confirmed genuinely implemented (S74).**
`gh pr view 66` shows `state: MERGED`, `mergedBy: rmsharp`, merge commit `a2a7275` — both S67 review
comments were fixed by the maintainer **before** merge, not left as unresolved suggestions: `14bd88a`
(*"fix(context-budget): install-hook must honor core.hooksPath"*) and `63e1dcf` (*"fix(check-handoff):
receipt identity is session + date, not session alone"*), each crediting *"Reported by rmsharp in
review of PR #66"* in its commit message, each with new RED-first `bin/tests.sh` assertions (107→111,
then →112). `starter-kit/HANDOFFS.md` also gained 7 lines stating the session+date identity rule this
item's own proposed wording asked for. **Re-verified independently, not by reading commit messages
alone:** checked out `a2a7275` in an isolated `git worktree`, ran `bash bin/tests.sh` three times —
113–114/114 passed each run, the one intermittent failure being this fork's already-known
`gh api`/github-source-dry-run network flake (Test 9's baseline), not a regression. **This closes the
PR #66 thread of BL-26.** The issue #67 thread (fork-side fix shipped S62, not yet contributed
upstream) remains open on its own — a separate go-ahead question, unaffected by this merge.

**New, out-of-scope finding surfaced while re-verifying (S74), disclosed not fixed (FM #17): see
BL-31.** `python3 -m unittest tools/test_methodology_dashboard.py` against `a2a7275` — 2 failures,
reproduced consistently (not a flake): PR #66 added `context_budget.py`/`.context-budget.json` to
`bin/_manifest.py` as newly distributed files, but `tools/methodology_dashboard.py`'s
`FRAMEWORK_INSTALLED_SOURCE` exclusion tuple was never updated to include the new TRACKED file. This
is `upstream/main`'s own state post-merge, not anything this fork introduced.

<a id="bl-30"></a>

**BL-30 — Watch item, not a defect: `methodology_trim.py`'s next firing outside `nprcgenekeepr`.**
*Raised 2026-08-10 (S70), operator-directed, while examining cross-repo adoption effects. Deliberately
lightweight — a tracking note, not a defect write-up like this file's other entries.*

`methodology_trim.py` (shipped at `DASHBOARD_VERSION`/`TRIM_VERSION` 2.13.0-era, S39) is installed in
four local adopter repos — `mts-system`, `nprcgenekeepr`, `vscode_quarto_ext`, `wsfct` — but has
actually **fired** (archived real ledger records, not merely been present) in exactly **one**:
`nprcgenekeepr`, 2026-08-10 (session S509, commits `0929172a`/`d07814a7`, 288 + 181 records archived,
verified by its own generated `.verify.sh`). The other three haven't crossed their trim trigger yet.
One clean run in one repo is evidence the tool *can* work, not that it generalizes across different
ledger shapes, sizes, and histories. **Check on later:** the next time any of the other three crosses
its trigger, confirm the run is verified by its own `.verify.sh` (not just "ran without error") before
treating the tool as proven rather than promising.

<a id="bl-31"></a>

**BL-31 — `upstream/main`'s dashboard exclusion list wasn't updated for PR #66's new distributed
file; reproduces on `a2a7275` today.** *Raised 2026-08-11 (S74), found while re-verifying BL-26's PR
#66 review-comment fixes — out of that item's scope, so recorded separately rather than folded in
(FM #17). Measured, not fixed.*

**The defect.** `bin/_manifest.py:44` (as of `a2a7275`, upstream `main` post-merge) adds
`("starter-kit/context_budget.py", "context_budget.py", TRACKED)` — a new framework-owned file
`bin/sync` now installs into every adopter root, same class as `methodology_dashboard.py` itself.
`tools/methodology_dashboard.py:344`'s `FRAMEWORK_INSTALLED_SOURCE = ("methodology_dashboard.py",)`
was never extended to match, so the dashboard's own LOC-counting will attribute `context_budget.py`'s
source to the *adopter's* code rather than excluding it as framework tooling — the same class of
scoring distortion `FRAMEWORK_INSTALLED_SOURCE`'s own neighboring comment (`:346-350`) describes for
the markdown half of this exact problem.

**Reproduced, not inferred.** `git worktree add <tmp> a2a7275 && python3 -m unittest
tools/test_methodology_dashboard.py`: 2 failures, both in `TestFrameworkInstalledExclusion` —
`test_no_manifest_file_is_unaccounted_for` (`context_budget.py`/`.context-budget.json` show up as
"distributed adopter-root file(s) neither on METHODOLOGY_ITEMS nor in CHECKLIST_EXEMPT") and
`test_exclusion_list_matches_the_manifest` (the tuple comparison fails outright:
`('methodology_dashboard.py', 'context_budget.py', '.context-budget.json') !=
('methodology_dashboard.py',)`). Reproduced consistently across 3 runs — not the known `gh api`
network flake (`bin/tests.sh` Test 9), a separate, deterministic failure.

**Scope note.** This is `upstream/main`'s own state, introduced by PR #66, not anything this fork's
own tree carries — this fork does not distribute `context_budget.py` (BL-26's own note: "this repo
does not carry `context_budget.py`"). It is upstream's defect to fix, in upstream's own
`tools/methodology_dashboard.py` (this fork's canonical-only twin has no `context_budget.py` entry to
add either, so nothing here is fork-side-fixable the way BL-20/BL-22 were). **Whether/how to flag
this to the maintainer is an outward-facing decision needing an explicit go-ahead**, same rule as
BL-23/BL-26's issue-#67 thread.

**PR OPENED upstream 2026-08-11 (S75), operator-directed** (chose "open an issue/small PR
describing/fixing it" over fork-side-only continuation, offered as one of two options): re-verified
`upstream/main` first — unchanged since S74's `a2a7275` measurement, no drift. **Correcting S74's own
test attribution while re-deriving it (this file's own header warns not to trust a number without
re-checking):** S74 named both failures as inside `TestFrameworkInstalledExclusion`
(`test_no_manifest_file_is_unaccounted_for` + `test_exclusion_list_matches_the_manifest`). Re-running
`python3 -m unittest tools/test_methodology_dashboard.py` against a fresh worktree at `a2a7275` found
the first failure is actually `test_every_distributed_adopter_root_file_is_scored_or_exempt` in a
*different* class, `TestChecklistCurrency` — a real second defect (the compliance-checklist
`CHECKLIST_EXEMPT` map, not just `FRAMEWORK_INSTALLED_SOURCE`) that S74's prose collapsed into one.
No `test_no_manifest_file_is_unaccounted_for` exists in the test file at all. Both are pre-existing
tests (last touched `bec4095`, before PR #66), not newly authored. Fix: extended
`FRAMEWORK_INSTALLED_SOURCE` to `("methodology_dashboard.py", "context_budget.py",
".context-budget.json")` (mirrored `tools/`+`starter-kit/`) and `CHECKLIST_EXEMPT` (in
`tools/test_methodology_dashboard.py`) with both new dests, same reasoning already on record for
`methodology_dashboard.py`'s own exemption; `DASHBOARD_VERSION` 2.10.2 → 2.10.3. Built and verified in
an isolated `git worktree` branched from `a2a7275` (not this repo's own tree, which carries neither
file): `python3 -m unittest tools/test_methodology_dashboard.py` 197/197 (was 195/197), `bash
bin/tests.sh` 114/114, `python3 bin/check-links` OK (83/21), twins byte-identical. **One recovered
mistake, not shipped:** the comment first drafted for `FRAMEWORK_INSTALLED_SOURCE` cited this fork's
own `BL-31` id directly inside upstream/adopter-installed source — caught before committing and
reworded to describe the defect in neutral terms with no fork-only vocabulary, the exact class BL-11
already flagged (fork ID shipped inside adopter-installed code). **Also caught and recovered before
pushing:** the first commit attempt was blocked by upstream's own pre-commit `CHANGELOG.md`-ledger
hook; running `git commit --amend --no-edit` immediately after landed the fix as an amend of the PR
#66 *merge commit itself* (`a2a7275` → `142e807`) rather than a new commit on top of it — caught by
reading `git log` right after, not assumed clean. Recovered with `git diff a2a7275 142e807 -- <4
files> > patch`, `git reset --hard a2a7275`, `git apply patch`, then a fresh, correctly-parented
commit — verified via `git log -1 --format="%H parent=%P"` before pushing. Nothing was pushed during
the bad state. PR: [KJ5HST/methodology#71](https://github.com/KJ5HST/methodology/pull/71), open,
`MERGEABLE`. Not yet reviewed/merged — nothing further owed here unless the maintainer asks for
changes.

<a id="bl-32"></a>

**BL-32 — `methodology_trim.py`'s `LEDGERS` config table covers only the two ledgers the framework
itself owns; an adopter with a third grow-and-must-be-read file has no supported path to trim it.**
*Raised 2026-08-11, reported by an operator conversation relaying a live `nprcgenekeepr` Claude Code
session's own investigation into a "ledger-size trim" deliverable there — not a session claimed in
this repo. Independently verified against this repo's own canonical source before being recorded
here. Measured, not fixed (FM #17).*

**The defect, verified here.** `starter-kit/methodology_trim.py:161` — `LEDGERS = {` — has exactly
two keys, `"CHANGELOG.md"` and `"HANDOFFS.md"`; there is no `tools/` twin (this file has always had a
sole canonical copy, per BL-27/BL-28's own fix notes). A ledger-shaped file with no entry hits
`NO_CONFIG` in `evaluate()` (`:1508-1513`) and exits 3. `nprcgenekeepr` (a portfolio adopter, distinct
from this fork) has two more grow-and-must-be-read files needing the same treatment as
CHANGELOG.md/HANDOFFS.md: `SESSION_NOTES.md` (a canonical starter-kit template — reported at 40,252
lines, ~20× the 2,000-line agent `Read` cap) and `BACKLOG.md` (project-bespoke, no starter-kit
template — reported at ~2,181 lines, ~1× over). Neither can be trimmed by the shipped tool as it
stands. The two file sizes above are as reported by the adopter session, not independently
re-measured in that repo by this one.

**Reported extensibility claim, checked here and found NOT to hold.** The reporting session
characterized the tool's own design comment as inviting adopters to add their own `LEDGERS` entries.
Re-read directly (`:131-132`, restated at `:1511-1512`): *"It does NOT fall back to a generic rule,
because a generic rule is exactly what would mis-zone an adopter's differently-shaped ledger (design
§6.3)."* That is the tool's stated reason for having **no** generic/auto-detected fallback at all —
every `LedgerSpec` is deliberately hand-authored (content probe, footer mode, seed negation,
regenerated-field handling, each individually reasoned through — see the two existing entries,
`:162-212`) precisely because guessing a ledger's shape risks silently corrupting it. Read plainly,
the comment argues **against** ad hoc adopter-authored specs, not for them.

**Why that correction matters, not just its accuracy.** It weakens the reporting session's own
leading option — hand-add `SESSION_NOTES.md`/`BACKLOG.md` entries locally, flag the risk — on two
independent grounds, not one: (1) `methodology_trim.py` is classified **Tracked** in
`starter-kit/BOOTSTRAP.md:354` — *"overlay — replace with the latest"*, the same bucket as
`SESSION_RUNNER.md`/`SAFEGUARDS.md` — so `bin/sync` silently discards any local edit to it, and no
existing survive-the-sync mechanism covers this shape of edit (the closest precedent, the
never-overwrite list for adopter-*owned* whole files, was built for a different problem — a whole
file an adopter owns outright, not a partial hand-edit inside a canonical overlay file); (2) a
hand-written spec assembled without the same design rigor the two shipped ones required is exactly
the "mis-zone a differently-shaped ledger" failure the tool's own comment exists to prevent.

**Scope, not yet decided.** No project in the local portfolio (`mts-system`, `nprcgenekeepr`,
`vscode_quarto_ext`, `wsfct`) has ever extended `LEDGERS` — as reported by the adopter session, not
independently re-verified across those other three repos here. Adjacent to **BL-30** (the watch item
on where `methodology_trim.py` has/hasn't fired outside `nprcgenekeepr`) — the other three repos will
hit this same wall the moment any of them grows a third ledger-shaped file past its own trim trigger.
Whether the right fix is (a) a canonical `LedgerSpec` for `SESSION_NOTES.md` shipped in this repo (it
is, after all, a framework-standard filename every adopter gets), with `BACKLOG.md` left as
project-bespoke and out of scope; (b) a documented, supported adopter-extension mechanism with its
own sync-survival story; or (c) something else — **is a decision, not yet made, and not this entry's
to make.** Nothing here was implemented, and no upstream/outward-facing action was taken.

**One of the three options is now measurably ruled out for `BACKLOG.md` specifically (S89,
2026-08-15).** A `LedgerSpec` for a backlog file cannot work, and this is a property of the tool's
model rather than of any particular spec anyone might write. Every `LedgerSpec` requires a
`date_of_record` callable — a REQUIRED positional parameter of `LedgerSpec.__init__`
(`starter-kit/methodology_trim.py:136`, stored at `:144`, and supplied by both shipped specs at
`:168` and `:194`) — and `evaluate()`
freezes the **oldest by date**; a backlog's reduction axis is **status, not age**. Measured on this
repo's own file at the moment of reduction: BL-11 (raised 2026-08-01) is open and had to be
retained, while BL-35 (raised 2026-08-11) was fixed and was exactly what had to go. A date-keyed
trim would have archived the open items and kept the closed ones — the *"mis-zone an adopter's
differently-shaped ledger"* failure the tool's own comment (`:131-132`) exists to prevent, arriving
through the front door as a hand-authored spec rather than through the generic fallback it refuses
to have. Backlog reduction was therefore done **by hand** here, with its own identity-keyed proof
([`BACKLOG-archive-2026-08-15.md.verify.sh`](BACKLOG-archive-2026-08-15.md.verify.sh)). This
narrows the open question rather than answering it: it says nothing about option (a)'s
`SESSION_NOTES.md` spec, which is a different file with a different shape, and it leaves (b) — a
supported adopter-extension mechanism — untouched. **The decision is still not made.**

<a id="bl-36"></a>

**BL-36 — Four of the six shipped `.verify.sh` losslessness proofs do not hold. Raised 2026-08-15
(S87), found, not fixed.**

The archive front matter tells every reader *"run it rather than trusting this sentence"*, and for
four of six shards that instruction currently returns FAIL. Observed at HEAD:

| Shard's proof | Generated by | Result |
|---|---|---|
| `CHANGELOG-through-2026-08-02.md.verify.sh` | v1.1.1 | **FAIL** — L1 not byte-identical; L3 record count 73 != 72 |
| `CHANGELOG-through-2026-08-09.md.verify.sh` | v1.1.1 | **FAIL** — L1 not byte-identical; L3 record count 77 != 75 |
| `HANDOFFS-through-2026-08-02.md.verify.sh` | v1.1.1 | **FAIL** — L1 not byte-identical; L3 record `[0]` not byte-identical |
| `HANDOFFS-through-2026-08-09.md.verify.sh` | v1.1.1 | **FAIL** — L2 front matter lost 1 line; L3 record `[0]` not byte-identical |
| `CHANGELOG-through-2026-08-11.md.verify.sh` | v1.1.3 | OK |
| `HANDOFFS-through-2026-08-11.md.verify.sh` | v1.1.3 | OK |

**Not caused by S87's trims, and that is measured rather than assumed.** All four fail identically
in a detached worktree at `8a22608` (S86's tip, before this session's first commit) — run
`git worktree add --detach <dir> 8a22608` and execute them there to reproduce. S87's own two proofs,
written by v1.1.3, pass.

**What is known, and where the diagnosis deliberately stopped.** The generator version correlates
perfectly (all four v1.1.1 fail; both v1.1.3 pass), which points at the defect class BL-27 and BL-28
already fixed in v1.1.2/v1.1.3 — but correlation is not the cause and this item does not assert one.
The obvious competing explanation — *"a later trim moved records out from under an older proof"* —
is **unlikely on inspection**: each script resolves `TRIM_SHA` via `git log --diff-filter=A -1` and
then reads `show(TRIM^, LIVE)`, `show(TRIM, LIVE)`, `show(TRIM, SHARD)`
(`docs/archive/CHANGELOG-through-2026-08-02.md.verify.sh:156-158`), so its whole derivation is frozen
at its own trim commit and is not a function of HEAD. Excluded, not disproved.

**Why it matters more than a red script.** These are the artifacts that discharge Learning #15 — the
reason the trimmer is trusted to move records at all. A proof that fails is indistinguishable, to a
reader, from records that were actually lost; the archives may well be perfectly intact, and nobody
can currently demonstrate it from the shipped artifact. Note also that the two *newest* proofs pass,
so a session that checks only what it just wrote — as S87 did first — sees green and moves on.

**Next session:** determine whether the four shards' content is genuinely intact (re-derive
independently) and whether the fault is in the v1.1.1-generated scripts or in the archives
themselves. Those are different repairs: regenerating a stale proof is cheap, and actual record loss
is not. Do not regenerate the scripts before answering that question — a regenerated proof over lost
content would pass, and would destroy the only evidence that anything is wrong.

**REPAIRED 2026-08-16 (S93) — Defect A is fixed in `methodology_trim.py` v1.2.0. THIS ITEM NOW
COVERS ONLY ITS OPEN RESIDUAL: the four frozen `.verify.sh` artifacts already shipped.** The
heading and the diagnosis below are kept verbatim as the record of how it was found (same
convention as BL-20's).

- **What changed.** The generated proof no longer carries `INJECTED` at all. The records a trim
  commit introduced are measured at verification time from record **content** — those present in
  `after + shard` and absent from `before` — and removed occurrence-wise, in order, before L1/L3
  run. L1/L2/L3 keep their names and their exact semantics. This is Defect A's repair stated as
  rec 2 asked ("a measured count"), done **by content rather than by position**: measuring it
  positionally would derive the operand from the very difference L1/L3 assert on, which is an
  identity that cannot fail (Learning #16). `:1736`'s in-memory `injected` is deliberately
  **unchanged** and now carries a comment saying why — there the count is a fact the tool owns,
  not an inference about a commit.
- **Measured against the six real shards, not predicted** (replayed read-only; `docs/archive/`
  untouched): `CHANGELOG-through-2026-08-02` and `-08-09` **go from FAIL to PASS**, naming the 2
  and 3 records their commits added. The two already-passing proofs still pass. The two
  `HANDOFFS` proofs **still FAIL, correctly** — each trim commit finalized its own frontier
  receipt, so that record's pre-trim bytes exist nowhere afterwards. They now report
  `MISSING: session: S61` / `S64` beside the added twin and the BL-27 note, instead of
  `L3 record [0] not byte-identical`.
- **Audit Finding #4 is dissolved rather than extended.** The note that never fired for a bundled
  `CHANGELOG` trim is moot: that shape is no longer a failure at all.
- **Verified on three surfaces**, since the file is DISTRIBUTED: the canonical suite
  (`tools/test_methodology_trim.py` 103/103, six new RED-first tests), the six real shards above,
  and a fresh `bin/sync` adopter tree where a bundled trim proves lossless end to end and a
  pre-commit shard tamper still goes red naming its victim.

**OPEN RESIDUAL — the four frozen proofs, and the operator's recorded decision.** No change to a
generator can reach an artifact that is already frozen, so the four shipped `.verify.sh` files
still say what they said. Operator decision 2026-08-16: **decide now, execute in a separate
session** — regenerating four archive artifacts is a second capability, not a layer of this one.
The disposition now has measured numbers behind it, which it did not when S88 posed it:
regenerating under v1.2.0 takes the four from **4 red to 2 red**, and the 2 that remain are red
for a true reason a reader can act on. Recommended disposition, for that session to confirm:
regenerate all four under v1.2.0 and state in each shard's front matter that the proof was
regenerated on that date and is no longer the artifact originally shipped — this is a deliberate
exception to the archive freeze rule (`starter-kit/HANDOFFS.md` §Size, and when to archive) and
needs its own go-ahead. **The two that stay red want the protocol rule, not more code:** audit
rec 3 — a trim commit touches nothing but the trim — is the only thing that removes their cause,
and it is still untaken (FM #17).

Full audit: [`docs/audits/2026-08-15-bl36-archive-losslessness.md`](../audits/2026-08-15-bl36-archive-losslessness.md).

**ANSWERED 2026-08-15 (S88) — the archives are INTACT; the fault is entirely in the proofs.**

- **No loss, measured independently.** A re-derivation keyed on record *identity* rather than
  position finds **0 records missing** across all six trims, and **0 of 228** historical record
  identities unreachable at HEAD (live + all 9 archives). All six trimmer-declared counts (10, 70,
  68, 16, 30, 25) reproduce exactly. The detector was mutation-proved able to fail first (deleted /
  altered / truncated shard records all detected; silent on the real artifact).
- **Root cause — `injected = 1 if trims_the_ledger else 0`** (`starter-kit/methodology_trim.py:1715`,
  `:1736`). It is a **0/1 flag**, not a count of records the trim commit adds, so the generated
  proof's positional identity breaks *by construction* on any trim commit bundled with other edits
  to the same ledger. All four failures are that shape: two extra records (`73!=72`), three
  (`77!=75`), and a frontier receipt finalized `pending → complete` in the trim commit (`record [0]`).
- **The version correlation in the table above is a CONFOUND, and the repair depended on catching
  it.** Every failing shard came from a *bundled* trim and every passing one from a *standalone*
  trim, so version and commit-shape are collinear across the six shipped artifacts. Running the
  off-diagonal cells settles it: **v1.1.3 logic fails all four bundled trims with identical text**,
  and v1.1.1 logic *passes* the standalone `CHANGELOG` trim. There are two independent defects —
  **A: bundling** (present in every version, causal, and deliberately kept a loud FAIL by BL-27's own
  fix 2) and **B: the regenerated front-matter count line** (genuinely fixed v1.1.1 → v1.1.3).
- **Regenerating the four proofs is NOT the repair** — measured, not predicted: the current
  generator's logic still fails all four. The repair is Defect A (make `injected` a measured count),
  or a protocol rule that a trim commit touches nothing but the trim. Both need their own
  operator-gated session against a distributed tool; neither was taken here (FM #17).
- **This was already answered once.** BL-27 — now archived to
  [`BACKLOG-archive-2026-08-15.md`](BACKLOG-archive-2026-08-15.md), and in this file at `:975` when
  S87 raised BL-36 past it — documents this exact trigger, states *"This is not evidence of
  historical data loss"*, and predicted this re-raise verbatim. It was not found because this file
  was **1,518 lines / 134,759 B** — 2.06× the ledgers' own 65,536 B budget — and no reduction step
  reached it, which is **BL-32**, still open. That link now has a cost attached. **S89 ran the
  reduction** (a third of the file; exact before/after figures are in `CHANGELOG.md`'s `[BL-32]`
  entry — this file deliberately does not state its own byte size, because writing that number in
  changes it) and it did not close the gap: with every closed item archived, and measured before
  that session added anything of its own, the 16 inherited *open* items already totalled **68,195 B,
  1.04× the 65,536 B budget**. So the remaining excess is not deferred housekeeping — it is the open
  work itself, and reaching a ceiling here means compacting live items, which is a separate
  decision. Re-derive rather than trust any of it: `wc -c docs/planning/BACKLOG.md`.

<a id="bl-37"></a>

**BL-37 — this repo ships a size-ceiling gate to every adopter and does not run it on itself; and
the ceiling list it ships has no `BACKLOG.md` entry.** *Raised 2026-08-15 (S89), found while
reducing `BACKLOG.md` and looking for that file's DECLARED ceiling. Measured, not fixed (FM #17):
both halves change distributed artifacts or this repo's own root config, and neither is a
reduction.*

**Half one — the gate does not run here.** `bin/_manifest.py:54` and `:60` distribute
`starter-kit/context_budget.py` → adopter `context_budget.py` (TRACKED) and
`starter-kit/context-budget.json` → adopter `.context-budget.json` (SEED). This repo has **no
`.context-budget.json` at its own root** (`find . -name '.context-budget.json' -not -path
'./.git/*'` → nothing), so the FM #28 gate authored here has never been run against the repo that
authors it. That is the same shape as **BL-29** and upstream
[issue #59](https://github.com/KJ5HST/methodology/issues/59) — a tool correct for every installed
copy and blind at home — arriving through configuration rather than through path resolution.
Note the asymmetry that makes it easy to miss: `bin/tests.sh` proves the gate *installs* correctly
(13 passing rows: hook honouring `core.hooksPath`, seed parses, over-ceiling exits 2, re-sync does
not clobber). Nothing asserts it is *configured here*, and an unconfigured gate is silent, not red.

**Half two — the shipped ceiling list has no backlog entry.** The seed's `files` array covers
`CLAUDE.md` (resident), `SESSION_NOTES.md` (read-mandated) and an optional `LEARNINGS.md`
(on-demand). `BACKLOG.md` is absent, in a framework whose `SESSION_RUNNER.md` Phase 0 step 3 names
it as the documented fallback for current priorities — *"Fall back to `BACKLOG.md` if no repo
exists"* — which makes it the mandated Phase 0 read for any adopter without a repo, and states in
the same breath that it *"should contain only open work items."* It is the file class that just
cost a session (BL-36 raised past its own answer), and this session's own measurement says its
excess cannot be archived
away — after moving every closed item out, the open items alone are 68,195 B. A ceiling for it is
therefore a *policy* question about how much open work a backlog may hold, not a housekeeping one,
which is exactly why it wants an entry with a defended number rather than a default.

**Not decided here:** whether the right move is (a) provision `.context-budget.json` in this repo
from the seed and calibrate it (fork-side, no distributed file, runnable today); (b) add a
`BACKLOG.md` entry to the distributed seed (DISTRIBUTED — ships upstream, needs a go-ahead); or
both, in that order. (a) is a precondition for arguing (b) from a measurement rather than a guess.

> **HALF (a) IS DONE — S90, 2026-08-15.** `.context-budget.json` provisioned at this repo's root
> and calibrated; figures and derivations in `CHANGELOG.md`'s `[BL-37]` entry and in the config's
> own `_` keys. Run it with `python3 starter-kit/context_budget.py` — **there is no root copy of the
> tool here**, which is itself a finding: `install-hook` would write a hook exec'ing a
> `context_budget.py` that does not exist at this root, and this clone's `core.hooksPath=.githooks`
> `pre-commit` is the FM #27 ledger gate, so the budget gate **measures here, it does not block.**
> Wiring it into `.githooks/pre-commit` edits a canonical file that ships upstream — not taken.
>
> **What (a) measured, which is what makes (b) arguable:** `HANDOFFS.md` (72,449 B) and this file
> (91,857 B) both report `over` the 65,536 B ceiling on the first run, exit 2. Both pre-existing;
> `HANDOFFS.md` is independently corroborated by `methodology_trim.py --check` (`trigger FIRES`, same
> byte count), and this file's excess is S89's finding that the *open* items alone are 1.04× the
> ceiling. **Half (b) is still open and still needs a go-ahead** — it edits the distributed seed.
>
> **Two further findings from (a), neither fixed by (a) (FM #17):** the `calibrate()` defects became
> **BL-38**, since **CLOSED** — see §Completed items. And the seed's `synced` block is
> *meaningless in the canonical repo* — it
> drift-checks an adopter's copy against a canonical checkout elsewhere, and this repo **is** that
> canonical, so the naive adaptation (`path` and `canonical` pointing at the same file) would
> `git hash-object` one blob twice and compare it to itself: an identity no change can falsify.
> `synced` is therefore deliberately `[]` here, with the reason recorded in the config's `_synced`
> key. The inversion has a second half worth a decision someday: the seed never size-checks synced
> files *because an adopter may not edit them*, but here they **are** editable, so a size finding
> **would** be actionable — and `starter-kit/SESSION_RUNNER.md` is 52,386 B and
> `starter-kit/SAFEGUARDS.md` 15,386 B, both mandated reads at every adopter's Phase 0. Declaring
> ceilings for them is framework policy that ships upstream, so it was measured and left.

<a id="bl-39"></a>

**BL-39 — issue #75's two *Related* items: carry the named surface forward into close-out.**
Raised 2026-08-15 by S92, deliberately out of that session's scope rather than forgotten.
S92 answered [issue #75](https://github.com/KJ5HST/methodology/issues/75) at **plan time** —
`starter-kit/SESSION_RUNNER.md` §Per-Phase Completion Criteria now requires each phase to name the
surface its DONE criterion is demonstrated on, and the Planning Session Checklist verifies it. The
issue also offered two counterparts as prior art, explicitly *not* as an ask, and both are about
what happens at the **other** end — whether the named surface survives into the record a successor
actually reads:

1. **Phase 3E** (`starter-kit/SESSION_RUNNER.md`) asks *did you runtime-verify?* and never *can this
   surface fail?* Its only surface-shaped clause covers verification being **impossible** ("requires
   hardware, external service, CI — state this explicitly"), which is a different question from a
   verification that ran somewhere it could not fail. Same gap in the flight manual:
   `ITERATIVE_METHODOLOGY.md:287-288` (Phase 6 step 2) and Quality Gate 8 (`:432`, *"Have I run the
   code and verified it works?"*).
2. **`runtime_smoke`** in the receipt (`starter-kit/HANDOFFS.md:62`) is documented as
   `<a run result, or "n/a — docs-only", or "impossible: <reason>">` — no surface slot. Leading with
   `simulator:` / `device:` / `impossible: …` is purely mechanical and makes a claim like #75's
   visibly incomplete beside a gate that says "real hardware."

**Why it was split rather than bundled.** The plan-time line bites without either: the plan names
the surface, the executor inherits it. These touch **two further distributed files** plus the
flight manual, and (2) changes a documented field format that adopters' existing receipts were
written against — a compatibility question S92's change does not have. Not blocked, not deferred
for cause; sequenced.

**Do not re-derive the disposition of `README.md:713`.** It says the Planning Session Checklist is
*"5-item"* and the checklist is now 7. It is **correct as written**: it sits under
**"### What's New in v1.2"**, frozen release notes where 5 was the count as shipped. Editing it
would falsify the history, and it is not a live claim. S92 verified the heading before leaving it.


<a id="bl-42"></a>

**BL-42 — `methodology_trim.py` still generates the fat pointer block the S109 compaction just
removed. Raised 2026-08-25 (S109), found while doing Phase 2, deliberately not fixed.**

`build_pointer_block` (`starter-kit/methodology_trim.py:935`) emits a 3-line ~447 B block and
`insert_pointer` (`:944`) places it at the end of front matter. S109 collapsed the 8 accumulated
blocks into one table (~190 B/row), so **the next trim of `HANDOFFS.md` re-appends a block in the
old format** and the front matter carries two formats at once. An HTML comment in the front matter
tells that session to fold it in by hand, which works but is a human step that silently stops
happening (Learning #12).

**Why it was not fixed here.** The file is **DISTRIBUTED** (`bin/_manifest.py` ships it to adopter
roots), so the fix lands upstream and needs the operator's go-ahead. The ratified plan's §7 put
`methodology_trim.py` and "anything distributed" out of Phase 2's scope while §6 asked for the
compaction — a **scope collision inside the plan itself**, recorded there too.

**Shape of the fix, for whoever takes it:** the pointer region wants to be a `LedgerSpec`-declared
*regenerated* field — the trimmer already regenerates the receipt-count sentence — so the table is
rebuilt from the shard inventory each trim rather than appended to. That also fixes the count
sentence's drift for free. Runnable fork-side up to the PR.

<a id="bl-43"></a>

**BL-43 — six `bin/tests.sh` assertions flake under `pipefail`. Raised 2026-08-25 (S109),
diagnosed, not fixed.**

Two runs of `bin/tests.sh` on an identical clean tree gave **278/2/0** then **279/1/0**. The
non-reproducing failure was Test 38 assertion (5). It is a **race, not a regression**:
`bin/tests.sh:5` is `set -uo pipefail`, and `echo "$(producer)" | grep -q PAT` lets `grep -q` exit
at the first match, so `echo` can take SIGPIPE and the pipeline is scored **failed even though the
pattern matched** (Learning #34).

**Population enumerated, not sampled:** `:2591`, `:2596`, `:2605`, `:2620`, `:2864`, `:2880`.
**All six are on the `&& pass || fail` polarity, so each fails NOISILY** — none is in the
dangerous `&& fail || pass` direction that would assert nothing and read green. That is why this
is a nuisance rather than a hole, and why it was recorded rather than swept into S109's scope.

**The fix is already in this file**: Test 38 section (8) capture output into a variable first and
say why. Apply the same to all six. **Each needs its own proof that it still fails when it should**
— a capture that silently stops asserting is exactly the failure being fixed — which is what makes
this a session rather than a one-line sweep.

<a id="bl-44"></a>

**BL-44 — `bin/check-learnings` reports a range it has not measured. Raised 2026-08-25 (S109).**

`bin/check-learnings:330` prints `"%d Learning row(s), contiguous 1..%d"` with `len(rows)` for
**both** operands. The table reserves `#14`, so the rows are 1..38 with a deliberate gap and the
tool reports **"37 rows, contiguous 1..37"**. The contiguity *check* is correct — it models the
reserved gap — only the success message is wrong.

**It is not cosmetic: it has already contaminated a durable record.** S108's receipt states
`check-learnings OK (36 rows, contiguous 1..36)` **and** "I discharged one of mine (#37)" in the
same block, because the tool's own summary contradicted the file. A reader trusting the summary
concludes the newest Learning is one lower than it is, and cites the wrong number.

**Fix:** report the observed maximum and name the reserved gap, e.g.
`37 row(s), #1..#38, 1 reserved (#14)` — derived from the parsed numbers, never from `len(rows)`.
Canonical-only (`bin/check-learnings` carries no `bin/_manifest.py` row), so no adopter impact and
no upstream action.

<a id="bl-45"></a>

**BL-45 — `starter-kit/FRAMEWORK_LEARNINGS.md` is 16 B from its ceiling. Raised 2026-08-25 (S109).
This blocks Phase 3C for the next session.**

**65,520 B against a 65,536 B ceiling.** The 37 rows are ~97% of the file; prose is under 2 KB, so
there is nothing else to reclaim. `ROW_BUDGET_BYTES` is 1,500 and the median row is ~1,971 B, so
**no budget-conforming row fits** — S109's own was written to 981 B specifically to fit the
remaining 997, and consumed it.

The table is **append-only and `CLAUDE.md` forbids renumbering**, and rows are cited across the
distributed corpus, so the ledger trimmer's shard-and-pointer pattern does not transfer unchanged:
archiving row #7 breaks every `Learning #7` citation unless `check-learnings`' citation sweep
learns to resolve into the shard.

**This is Learning #35's own shape** — two limits set independently on one artifact multiplying
into a constraint nobody checks — arriving in the file that records it.

**Options, none costed yet, and the choice is the operator's:** (a) archive oldest rows into a
shard plus citation-resolution in the checker; (b) raise the ceiling, which is measured and would
need re-deriving; (c) compact frozen rows in place, which edits an append-only record; (d) split
the table by theme. **Decide before the next session's Phase 3C, because that session cannot
discharge it.**

**✅ CLOSED 2026-08-26 (S114) by option (b), the operator's decision from the four costed below.
Ceiling `65,536 → 73,728 B` (72 KiB), and the five-session Phase 3C backlog discharged — rows
#39–#42 written, 968–1,148 B each. The file is 69,683 B against 73,728: `ok`.** The change is
**canonical-only** — the distributed seed declares `CLAUDE.md`, `SESSION_NOTES.md`, `LEARNINGS.md`
and **not** this file, so no adopter is affected.

**⚠ TWO STATEMENTS ABOVE ARE WRONG AND ARE LEFT STANDING (FM #17); the corrections are here.**

**(i) "archiving row #7 breaks every `Learning #7` citation" overstates it by ~59×.**
`bin/check-learnings`' citation sweep covers the **distributed corpus only** — measured, that is
**8 citations to 5 rows across 4 files** (`AUDIT_WORKSTREAM.md` 3, `SESSION_RUNNER.md` 2,
`methodology_dashboard.py` 2, `ITERATIVE_METHODOLOGY.md` 1). The 471 citations that exist overall
live in ledgers, plans and **frozen archives**, which must not be edited anyway. So option (a) needs
**no checker work at small N**: archiving the oldest **5** rows orphans **zero** distributed
citations; the oldest **10** orphans **five, in two files**, fixable by hand.

**(ii) The ceiling was never "measured" — it was borrowed.** 65,536 came from the ledgers'
`DEFAULT_BUDGET_BYTES`, and the note defending it converted to tokens at `bytes_per_token` 2.80
against an **opening-context** floor. Both wrong: that estimator answers a different question
(S112 measured its own `--calibrate` at 2.46, R² 0.59), and the binding limit is the **25,000-token
Read cap**. Its arithmetic gave 23,406 tok where the measured figure is **21,623** — **8% over, in
the direction that made the ceiling look tighter than it was.**

**The four options, costed [M], so the three unused ones need not be re-derived:**

| | option | frees | buys | cost |
|---|---|--:|--:|---|
| **(b) raise** ✅ | to a margin below the measured one-read cliff (75,751 B) | **8,192 B** | ~5 rows | edits no row, breaks no citation. **Taken.** |
| **(a) archive** | oldest 5 / 10 / 15 / 20 rows | 2,580 / **7,589** / 17,063 / 28,812 B | 1 / 5 / 11 / 19 rows | **0 / 5 / 7 / 8** distributed citations orphaned |
| **(c) compact** | the 20 rows over the 1,500 B row budget, to 1,500 each | **17,533 B** | ~11 rows | **edits an append-only record** — a policy change |
| **(d) split by theme** | — | — | `Learning #7` stops being unambiguous. **Advise against.** |

**What none of them fixes, and it is Learning #26's own shape arriving in the file that records it:**
the 37 pre-existing rows are **97% of the file** and may not be edited, so the untouchable remainder
**is** the file and no reduction step can reach it. The real question is policy — *how many learnings
should the framework carry before old ones retire?* — and no ceiling answers it. **Re-open when the
~3 remaining rows are spent**, which is S97's own instruction, now inherited.

<a id="bl-46"></a>

**BL-46 — an adopter's trimmer has been inert since bootstrap, and nothing detected it. Raised
2026-08-25 (S109) from a cross-repo measurement.**

`../vscode_quarto_ext` has `methodology_trim.py` installed and **zero** archive shards. Its
`HANDOFFS.md` is **1,780,187 B — 27x the 65,536 B ceiling** — and `--check` refuses to parse it:

```
[ZONE_UNCLASSIFIED] HANDOFFS.md declares footer_mode='none', but line 3762 is a standalone '---'
```

The line is the **bootstrap seed sentinel** — `<!-- Receipts go below, newest on top. Delete the
seed-sentinel line above when you add the first one. -->` — never deleted at setup. The tool has
been correctly refusing to guess ever since, and nobody was reading its output.

**Two separate items, and only the first is that repo's.** (1) Delete the sentinel there and run
the overdue trims — that repo's work, not this one's. (2) **The framework defect:** the seed
instructs the adopter to delete the line and **nothing checks that they did**. `bin/check-handoff`
validates receipts, not the seed's own removal. A one-line check — a live `HANDOFFS.md` containing
the sentinel text alongside a real receipt is a bootstrap that did not finish — would have caught
this at that repo's first close-out instead of 216 receipts later. That half touches distributed
files and needs a go-ahead.

**Context:** the same sweep found `nprcgenekeepr` (218,298 / 286,154 B) and `wsfct` (74,180 B)
firing their triggers with the tool installed and unrun. This repo is the only one of four under
the ceiling. See `CHANGELOG.md`'s S109 entries for the full four-repo table.

> **HALF (1) IS DONE — `vscode_quarto_ext` S254, 2026-08-26.** The operator directed that repo to
> trim; it deleted the footer and ran both overdue trims. `CHANGELOG.md` **831,830 → 44,190 B**
> (230 records archived), `HANDOFFS.md` **1,801,150 → 52,850 B** (211 receipts). Both triggers now
> stand down. Losslessness was established four ways, one of them a four-lens pass tasked with
> refuting it. **Two findings that repo hit are filed here as BL-48 and BL-49; a third, BL-47, came
> from installing the budget tool afterwards.**
>
> ⚠ **THE DIAGNOSIS IN THIS ITEM IS RIGHT BUT THE REMEDY IS NARROWER THAN THE DEFECT.** This item
> says the adopter *"never deleted"* the sentinel. They **did** delete it — `METHODOLOGY-SEED-SENTINEL`
> was already absent from that repo — and the trimmer still refused, because what actually blocks it
> is the **trailing `---` and the comment beneath it**, which the seed's own instruction never
> mentions. `starter-kit/HANDOFFS.md` carries the sentinel at **line 20** (front matter) and the
> instruction at **line 160** (last line), and the instruction says only *"Delete the seed-sentinel
> line above"*. **An adopter who follows it exactly still ends up with an inert trimmer.** So the
> proposed one-line check — *"a live `HANDOFFS.md` containing the sentinel text alongside a real
> receipt"* — **would not have fired on `vscode_quarto_ext`**, because the sentinel was gone and the
> footer was not. Either the seed must instruct removal of the separator and comment too, or the
> detector must key on the trailing footer rather than the sentinel.

**Rider from BL-14's close (S343).** `starter-kit/HANDOFFS.md:163-165` (also `upstream/main` line 164) still says that a `commit:` answer slot in an archived receipt "was always going to be filled by a later session", the promise upstream's PR #69 removed from the spec's main text. This item's seed change edits the same file, so reword that sentence in the same change (one hunk) rather than as a separate pull request.


<a id="bl-47"></a>

**BL-47 — the seed `context-budget.json` omits the two ledgers `methodology_trim.py` exists to bound.
Raised 2026-08-26 from `vscode_quarto_ext` S255.**

`starter-kit/context-budget.json` governs `CLAUDE.md`, `SESSION_NOTES.md` and `LEARNINGS.md`. It
does **not** list `CHANGELOG.md` or `HANDOFFS.md`. This repo's own `.context-budget.json` does — at
`max_bytes: 65536`, the **same constant** `methodology_trim.py` budgets to.

So an adopter who bootstraps by the book gets no gate on the two files the sibling tool exists to
bound, at a number both tools already agree on. That is the precise gap BL-46 is about, one level
up: BL-46 asks why nobody read the trimmer's output, and the answer is that the thing which would
have made them read it was not in their config. `vscode_quarto_ext` had `methodology_trim.py` since
S188 and `context_budget.py` **not at all** until S255 — 66 sessions, `HANDOFFS.md` at 27x, no
signal anywhere in Phase 0.

**Proposed:** add both to the seed at 65536 with `_` keys explaining that the number is shared with
the trimmer deliberately, so `context_budget.py` REPORTS what `methodology_trim.py` would ACT on.
Distributed file — needs a go-ahead.

**Update, 2026-09-14 (S161 follow-up): the premise has moved twice — re-decide before acting.**
This repo's `.context-budget.json` no longer lists `CHANGELOG.md`: the operator removed it
(`3c8acd5`) because sessions reach the ledger through git and never read it whole (BL-52's fourth
addendum). It still lists `HANDOFFS.md` at 65,536 B. And *"the same constant `methodology_trim.py`
budgets to"* stopped being true at S116, when the trimmer's budget went to 196,608 B, deliberately
decoupled from this config. Shipping both ledgers in the seed at 65,536 B would now give adopters a
`CHANGELOG.md` gate this repo has just decided it does not need.

**Update, S162 (2026-09-14): the `CHANGELOG.md` half is settled by decision.** BL-57's plan
([`changelog-rules-contradictions-plan.md`](changelog-rules-contradictions-plan.md), Q2 A: archiving is
optional, and the ledger is never read whole) makes a `CHANGELOG.md` entry in the seed
`context-budget.json` wrong on its own terms, so none will be added. The `HANDOFFS.md` half stays open
(the plan's D7).

<a id="bl-48"></a>

**BL-48 — the seed `HANDOFFS.md` lacks the count sentence its own `LedgerSpec` declares, so every
adopter gets `FRONTMATTER_FIELD_ABSENT` forever. Raised 2026-08-26 from `vscode_quarto_ext` S254.**

`LEDGERS["HANDOFFS.md"].regenerated` declares one field, keyed to
`(This file currently holds \*\*)(\d+)(\*\*)`. **`starter-kit/HANDOFFS.md` contains no such
sentence** (`grep -c "currently holds" starter-kit/HANDOFFS.md` → `0`). This repo's own root
`HANDOFFS.md` does have it, so the mismatch is invisible from here and hits only adopters.

Every trim an adopter runs therefore reports:

```
[FRONTMATTER_FIELD_ABSENT] declared regenerated field 'retained receipt count' not found in front
matter — its value cannot be kept true. Add it, or remove it from the config.
```

A declared-but-absent field is a config that cannot be satisfied by the artifact it describes.
`vscode_quarto_ext` fixed it locally at S254 by adding the sentence (not by editing the synced
tool). **Proposed:** ship the sentence in the seed. Distributed file — needs a go-ahead.

<a id="bl-49"></a>

**BL-49 — `content_probe` is consulted only when the record count is ZERO, so a partial grammar
mismatch is invisible and gets frozen into a shard. Raised 2026-08-26 from `vscode_quarto_ext` S254.**

`content_probe` is documented as *"Evidence that entries EXIST in a grammar this config cannot
read."* It is referenced at exactly **one** call site — `classify_empty`, the zero-record path
(v1.1.1:1365, v1.3.0:1559). When a file has records, a **partial** mismatch is never tested.

**Measured consequence, on a shard that is now frozen.** `vscode_quarto_ext`'s `CHANGELOG.md`
holds **236** dated `###` headings but only **230** match `^### \d{4}-\d{2}-\d{2} · \[` — the six
earliest entries predate that project's source-tagging convention. Those six are not record starts,
so they ride inside the oldest tagged record's span. Bytes move intact and **every L1/L2/L3
assertion passes** — but the computed span is wrong, and it is published in four places: the shard
`h1`, the shard's own "Holds N record(s)" sentence, the live pointer block, and the archive index.
The shard is named `through-2026-08-24` and labelled from `2026-06-30`; its true oldest entry is
**`2026-06-27`**.

⚠ **A byte-level losslessness proof cannot see this, because nothing is lost.** Only the
*description* is wrong — and the description is the index people search.

**Proposed:** on every run, compare probe hits against matched records and report the delta as a
finding when they disagree (`GRAMMAR_COVERAGE`), before anything is frozen. The instrument already
exists; it is simply not consulted on the path where records are present.

<a id="bl-50"></a>

**BL-50 — `insert_pointer` injects a byte `L2`'s reversal never removes, so the trimmer refuses a
correct trim. Raised 2026-08-26 (S110), hit while running the close-out trim.**

`insert_pointer` (`starter-kit/methodology_trim.py:940-950`) appends the pointer block like this
when the front matter has no standalone `---`:

```python
return front + ("\n" if front and not front.endswith("\n\n") else "") + block
```

`L2`'s confinement proof (`:582-586`) reverses the declared changes by removing the block —
`residue.replace(block, "", 1)` — and **never removes that injected `"\n"`**. So the reversal
cannot restore the original bytes, and the run dies with:

```
[L2_FRONTMATTER_UNDECLARED] the FRONT MATTER changed outside the declared regenerated fields and
the pointer block ... (first residual difference at char 6126)
```

**Reproduced in isolation** (S110): `front.endswith("\n\n")` is `False`, and simulating the
insert-then-reverse yields `front + "\n"` with the first difference at char 6126 — the tool's own
number. **Nothing is corrupted; the proof is reporting its own insertion as an undeclared change.**

**Why it became reachable only now.** Before S109's compaction the front matter ended with a
generated pointer block, and `build_pointer_block` returns text ending `"\n\n"` — so the guard
never fired. S109 folded those blocks into a table, leaving the front matter ending `-->\n`. **The
very next trim hit the refusal.** This is a fork-side compaction exposing a latent defect in a
**distributed** tool, so every adopter whose front matter ends in a single newline is equally
blocked, and the failure reads as *data loss* when there is none.

**This is Learning #37 one level down** — a losslessness proof that models the population and the
declared growth but not the producer's full transform — and Learning #16's *"wire the assertion to
the artifact"* seen from the other side: here the checker is correct and the **producer** is what
the checker was not told about.

**Worked around at S110, not fixed:** a one-byte fork-side data edit (a blank line at the end of
`HANDOFFS.md`'s front matter) restores the condition the tool was written for. **A standalone `---`
would be the tool's preferred anchor and is the wrong fix** — it trips `[ZONE_UNCLASSIFIED]`, which
is BL-46's exact failure mode.

**Proposed:** make the reversal symmetric with the insertion — have `insert_pointer` return the
separator it injected (or have `L2` strip a single leading `"\n"` from the block's span), and add a
mutant whose front matter ends in one newline. **Distributed file — needs a go-ahead.** Batches
naturally with BL-42, which is about the same function.

<a id="bl-51"></a>

**BL-51 — the `2,000-line agent read cap` premise is false, and it is distributed. Raised
2026-08-26 (S110). PHASE A SHIPPED (S111). PHASE B SHIPPED (S112). PHASE C OPEN — the item stays
open for it.**

Full analysis and phased remedy:
[`read-cap-premise-correction-plan.md`](read-cap-premise-correction-plan.md) — **RATIFIED**, with
**§11 recording Phase A** and **§12 recording Phase B**. This row exists so the work appears in the
open-item index; the plan is the artifact, and §12.4 is what a Phase C session should read first.

**Phase B (S112) moved the numeral and deleted a rule.** `READ_CAP_LINES` is gone from both
distributed tools; the threshold is now `READ_CAP_BYTES = READ_CAP_TOKENS x MIN_BYTES_PER_TOKEN`
= **56,750 B**, derived at import so no opaque boundary is published, plus a second measured
boundary `READ_REFUSE_BYTES = 262,144` past which a default read returns **no content at all**.
`LINE_FIRE_BELOW`/`LINE_STOP_ABOVE` were **removed, not re-tuned** — the rule is unsatisfiable at
every honest cap (a one-read `CHANGELOG.md` holds 20.9 records, a one-read `HANDOFFS.md` 4.3,
against a rule demanding 30 of headroom). J3 keeps 2000 as `SEED_PLAUSIBLE_MAX_LINES`. Fleet
effect, measured read-only against all four adopters: read-cap risk rows **3 -> 14**, spreading
from one repo to all five, **five of them the zero-content refusal**. Details and the eleven
first-hand measurements are in the plan's §12.

**Three figures in the paragraphs below are known-wrong and are deliberately NOT edited (FM #17);
§12.3 carries the corrections.** *"cliffs near line 690"* and *"~2.9x too permissive"* were measured
on `CHANGELOG.md` content only — per ledger it is 2.32x and **8.75x**. And the "do not just fix the
number" paragraph is right but understated: the degeneracy is not specific to a *corrected* cap.

Measured (probes reproduce in that plan's Appendix A): the cap is **~25,000 tokens**, not 2,000
lines; truncation is **announced** with a full banner, not silent; and at this repo's ledger density
a Read cliffs near line **690**, so `READ_CAP_LINES = 2000` is ~**2.9x** too permissive.

Three carriers are `TRACKED` (a fix reaches existing adopters); **two ledger seeds state the claim as
doctrine in a table and are `SEED`**, so a fix there reaches **future adopters only** — the same
defect class as BL-46/47/48, which is why this batches with them.

**Do not "just fix the number":** `LINE_FIRE_BELOW`/`LINE_STOP_ABOVE` are denominated in records of
headroom to the cap, and `choose_cut` falls through to `return 1` when nothing satisfies `stops()` —
so a corrected cap alone would make every adopter's next trim retain **one record**. Every existing
test stays green. See the plan's §3.

<a id="bl-52"></a>

**BL-52 — the line metric measures a condition that trimming may not remedy. Raised 2026-08-26
(S111), from a critique the operator relayed from a `../model_project_constructor` session.**

**The argument, and it follows from S111's own probes rather than from the relay.** Truncation is
**ordered top-down** (probe B delivered lines 1–10 of 101; probe C's prefix was lines 1–700 of
2,000) and both ledgers are **newest-on-top**. So the records a cut removes are precisely the ones a
whole-file read **was not delivering anyway**. The delivered prefix is identical before and after a
trim; the only thing that changes is that the reader stops receiving the `PARTIAL view` banner.
**If that holds, the line metric's remedy is cosmetic — it suppresses the warning rather than
delivering more of the file.**

**This became visible only because BL-51's Phase A corrected the premise.** While truncation was
believed *silent*, trimming was the only way to avoid an undetectable gap, and the rationale held.
Once truncation is known to be **announced**, the gap is detectable without trimming, and the
rationale has to be re-argued rather than inherited. Phase A therefore did not fix this — it
**exposed** it, and stopped both the seeds and the two TRACKED tools from asserting a remedy none of
them had established.

**What is NOT claimed here, and must not be inferred.**
- **The byte metric is a different claim** — *context tax*, not read delivery — and this item does
  not touch it. The relayed critique argued against that half too; **S111 did not measure it**, and
  asserting it either way would repeat the original error one level over.
- **"Stop trimming" is not proposed.** That is an operator decision with fleet-wide blast radius.
- The relayed figures (a 25,578-line ledger, a cut at line 746, front matter at 34% of the cap) are
  **that repo's, not re-run here** — `[C]`, and they should be re-measured before being used.

**Measured here, since the same shape was asserted about this repo.** `CHANGELOG.md` front matter is
**14,295 B / 185 ln = 39% of the file**, and it is read *first*, so the critique's front-matter point
is directionally right here too. `HANDOFFS.md` front matter is **6,362 B / 72 ln = 11%** — because
**S109 already shipped that compaction** (−16.2%), which is the relayed critique's option E, arrived
at independently. Neither file is near 2,000 lines, so `read_cap_watch` does **not** fire here.

**Sequencing.** This sits *after* BL-51's Phase B (re-denominate) and is entangled with **Phase C**
(the dedup between the two dashboard rows): if the line metric's remedy does not survive, the dedup
answers itself. Do not decide C without deciding this.

**⚠ ADDENDUM (same session, S111): the argument is REGIME-DEPENDENT, and this repo is in the other
regime.** The critique's load-bearing premise is *"the tail costs nothing, because nothing reads
it."* That is true **only once a file is already well past the cap**. Below it, the whole file is
delivered and every byte is paid for in context; at the boundary, a trim moves a file from
*truncated* to *fully delivered*, which is not cosmetic.

Measured on this repo's own action ledger, by the free error path (an over-cap `limit` reports the
span's token count and returns no content):

| `CHANGELOG.md` | bytes | tokens | vs the 25,000 cap |
|---|--:|--:|---|
| **before S111's trim** | 65,012 | **26,723** `[M]` | **OVER — a whole-file read truncated** |
| **after** | 45,750 | ~18,800 `[D]` | under, fully delivered |

So this repo's ledgers **hover at the cap boundary**; the relaying repo's is reported at 25,578
lines, roughly **40× the cap** `[C]`. Their conclusion may well be right *for them* and **does not
transfer here** — the same failure shape this repo keeps recording (a figure measured in one regime
carried into another; sibling of *a ratio is a property of its content type*, Learning #38-owed).

**Consequence for BL-52's own scope, stated so a later session does not over-read it.** What is
genuinely in question is the **line metric's remedy**, on the argument in the body above. The
**byte** metric is *not* in question here — for a file at or under the cap it bounds a cost that is
actually paid, and S111's trim halved one. **Do not close BL-52 by retiring both.**

**⚠ SECOND ADDENDUM (S111, after close-out, at the operator's direction): the PRECONDITION is
questionable too, and this is the sharpest evidence in the item.** The body above asks whether
trimming *remedies* an unread tail. This asks something one level further back — whether these two
files are subject to the read cap **at all** in the way the framework asserts.

**Two shipped texts disagree, and both are `TRACKED`.**

- `starter-kit/methodology_dashboard.py:295` justifies the watched population as *"The files a
  session is instructed to read **IN FULL** to establish state — `SESSION_RUNNER.md` Phase 0 step 2
  (`SESSION_NOTES.md`), step 3 (`BACKLOG.md`), **step 6 (reconcile `CHANGELOG.md` and `HANDOFFS.md`
  against `git log`)**"*, and on that basis `READ_CAP_WATCHED` (`:311`) includes both ledgers.
- `starter-kit/SESSION_RUNNER.md:37`, which **is** step 6, says to run
  `git log -1 --format=%H -- CHANGELOG.md` for a frontier and then list commits after it. **That
  reads git history, not the file.** The `HANDOFFS.md` half of the same step is frontier-based in
  exactly the same way, and Phase 3A reads **one receipt**, not the file.

**So the premise is sound for three of the five watched names and fails for precisely the two the
trimmer exists to bound.**

> **⚠ THAT SENTENCE'S POPULATION IS WRONG, corrected by S112 at Phase B and left standing above per
> FM #17.** `READ_CAP_WATCHED` holds **SIX** names, not five — `SESSION_NOTES.md`, `CHANGELOG.md`,
> `HANDOFFS.md` and **three** `BACKLOG.md` locations. And **`SAFEGUARDS.md` is not in the set at
> all**: it is the one file `SESSION_RUNNER.md:13` really does say to read *"in full, not skimmed"*,
> and it is deliberately excluded as a `TRACKED` dest. So the tally is not 3 sound / 2 false but
> **2 instructed-but-not-"in full" (`SESSION_NOTES.md`, `BACKLOG.md`, and step 3 is conditional on
> having no issue tracker) / 2 with no protocol basis at all (`docs/BACKLOG.md`,
> `docs/planning/BACKLOG.md`, named nowhere in the runner or `SAFEGUARDS.md`) / 2 false
> (`CHANGELOG.md`, `HANDOFFS.md`)**. The finding is unchanged and if anything stronger; only its
> arithmetic was wrong. **This is the item's own lesson landing on itself: a count is only as good
> as the net that produced it.**
>
> **The missing measurement is no longer missing.** S112 re-derived it rather than citing it: over
> **85 transcripts** (this session excluded, heredoc bodies stripped, pipeline segments classified,
> `starter-kit/` SEEDS and other repos excluded) each **root** ledger was read WHOLE **once** and in
> PART **1,696 / 1,797** times — **1 in 85**, corroborating S98 independently. The first pass was
> wrong by 9–10x because it counted the seeds, and was caught only by printing the raw matches.
>
> **And one premise BL-52 shares with the plan is now falsified at the top end.** *"Truncation is
> ordered top-down, so the records a cut removes are ones the read was not delivering anyway"* holds
> only **between** 25,000 tokens and **256 KiB**. Past 262,144 B a default read is **refused with
> zero content** — there is no delivered prefix to be ordered, and a cut back under it turns
> nothing into something. **Five of the eighteen watched fleet ledgers are already past it.** So
> BL-52's argument is bounded at both ends: it does not hold near the cap (S111's regime addendum)
> and it does not hold well past it either. Steps 1–3 really do say *read* (`SAFEGUARDS.md` *"in full, not skimmed"*,
`SESSION_NOTES.md`, `BACKLOG.md`). Step 6 does not. **The population-selection logic in that comment
is careful and is not what is wrong** — its SEED-vs-TRACKED reasoning stands. What is wrong is the
sentence that says why the two ledgers are in the set.

**Observed, not only argued:** S111's own Phase 0 followed step 6 exactly and **never read
`CHANGELOG.md` whole**; no later step did either. The one whole-file read of a ledger this session
was a deliberate probe, not the protocol.

**What this does and does not license.**
- It **strengthens** BL-52: if nothing is instructed to read these files whole, the line metric is
  bounding a cost the protocol does not incur, and trimming to protect that read is remedying a
  condition that may never arise.
- It **does not** settle it. The missing measurement is **how often anything reads these files whole
  in practice** — a prior session put it near 1-in-81, **not re-run**, and a log-mining count of
  exactly this kind was once wrong by **13×** because `cat >>` and heredoc filenames scored as reads.
  **Re-derive it before using it.**
- It says nothing about the **byte** metric, which remains a separate claim.

**⚠ THIRD ADDENDUM (S112, Phase B): BL-52 IS NOW ADJUDICATED FOR THIS REPO'S `HANDOFFS.md`, ON
MEASUREMENT, AND THE ANSWER IS THAT THE TRIM BUYS NOTHING.** The occasion was mundane — a trim was
due as close-out housekeeping and `methodology_trim.py` refused it (`[SRF_RED]` 1.1198: *"the last
archive has been entirely given back; archiving again resets the LEVEL and not the RATE"*). The
session was about to `--force` past it. **It had not asked BL-52's own question first.**

Asked, the answer is decisive. A whole-file read of the untrimmed ledger delivers **the front matter
and the four newest receipts** — measured by the free over-cap error path, not modelled:

| prefix | predicted | **measured** | error |
|---|--:|--:|--:|
| front matter + **4** newest receipts (55,342 B) | 23,409 tok | **23,370 tok** | 0.17% |
| front matter + **5** newest receipts (67,630 B) | 28,606 tok | **28,611 tok** | 0.02% |

The proposed `--cut 3` would have archived S108 and S107 — **both already outside the delivered
prefix.** Against what the protocol actually consumes: **Phase 3A reads ONE receipt**, the
predecessor's, at the top; **Phase 0 step 6 takes the frontier from `git log` and greps** for a
pending receipt; whole-file reads run **1 in 85**. So on the read-delivery claim the trim changes
nothing anyone reads.

**And the context-tax claim does not rescue it either.** That cost is paid per read-span — 1,797
partial reads against 1 whole — and is already guarded per record by `RECORD_BUDGET_BYTES = 12,288`,
which every receipt in the file is inside. S98 reached the same conclusion for this file by a
different route and moved the guard accordingly; `.context-budget.json` still says so in its own
words: *"MAX_BYTES 65,536 IS RETAINED BUT NO LONGER THE OPERATIVE GUARD."*

**So the tool's refusal was right, and right for a STRONGER reason than the one it gave.** It
diagnosed a level remedy applied to a rate problem. The measurement adds: the level is not costing
anything yet.

**What this does and does not settle.**
- It settles **this file, at this size, with these record sizes** — the middle regime, between the
  25,000-token cap and the 256 KiB refusal. It does **not** settle the general question, and it
  says nothing about a repo well past the refusal, where a cut back under it turns nothing into
  something.
- **The threshold that will actually bite is `READ_REFUSE_BYTES` = 262,144**, where the front matter
  itself stops being delivered. From 77,265 B at ~12,288 B per close-out that is **~16 sessions**.
  The remedy between here and there is the **record budget**, not archiving.
- **It leaves two signals red that are literally true and, on this measurement, not worth acting
  on** — `context_budget.py` BREACH and one high-severity read-cap row on this repo's own ledger.
  That is deliberate and is itself the finding: **a guard can be correct and not worth acting on**,
  which makes Phase C's question larger than *two rows or one* — it is what population and what
  claim each row should carry. The **prefix guard** (plan §12.4) is the candidate that answers both.

**Precedent set, and it is the transferable part:** *a trim was declined on evidence rather than
performed as routine*. Every prior session here trimmed when a ceiling said to. This one measured
what the trim would deliver first, and the honest answer was nothing.

**And it is a fourth defect in the same neighbourhood as the three Phase A corrected** — a
justification that was written once, plausibly, and never re-checked against the step it cites.
Whoever takes Phase B or BL-52 should decide whether the fix is to correct the comment, to narrow
`READ_CAP_WATCHED`, or to make step 6 actually require the read it is credited with.

**⚠ FOURTH ADDENDUM (2026-09-14, S161 follow-up, operator decision): the byte half is now decided
for this repo's `CHANGELOG.md`.** The operator removed it from `.context-budget.json` (`3c8acd5`): a
session looking for something in the ledger greps it or runs git, so only those results enter its
context. That is the reasoning this item's own measurements supplied — one whole-file read per root
ledger in 85 transcripts (S112), after S98 found the same for `HANDOFFS.md` in 81 — applied to the
byte metric, which the addenda above had deliberately left open. `context_budget.py` no longer
reports the file; nothing else changed.

**What it leaves open, each still true at 203,649 B:**
- **The trimmer's Class A trigger still fires** (196,608 B, `starter-kit/methodology_trim.py:164`).
  It lives in the distributed tool, reads no config file and gates nothing; its only knob is a
  per-run `--budget-bytes` flag. Retargeting it is an upstream change, and its dashboard mirror
  (`starter-kit/methodology_dashboard.py:322`) moves with it.
- **The 262,144 B default-Read refusal** (`:130`) is still the boundary this item says actually
  bites — about 58 KB away. Reads with `offset`/`limit` are unaffected.
- **`HANDOFFS.md` stays in the budget** only because the decision named `CHANGELOG.md`; the S112
  argument covers it equally.
- **This ledger's own archive rule** (`CHANGELOG.md`, *When to archive again*) is still stated
  against the 2,000-line read-cap proxy.
- **`READ_CAP_WATCHED`'s justification** — the dashboard comment quoted in the second addendum —
  still credits step 6 with reading both ledgers in full.

<a id="bl-53"></a>

**BL-53 — how many learnings should the framework carry before old ones retire? `FRAMEWORK_LEARNINGS.md`'s
limit is now only a growth warning, and it will fire again. Raised 2026-09-10 (S159).**

At S157's close-out the file reached 73,920 B against its 73,728 B limit. At S159 the operator raised
the limit to **81,920 B** and had it re-labelled a **growth warning**, not a readability guarantee
(`.context-budget.json`, the file's entry). After Learnings #62 and #63 the file is 76,007 B, so the
room left is **4 rows** at the 1,239 B median of rows #48–#61 — **about 10 sessions** at the 583 B per
session measured from S132 to S157. **This is the second raise in 15 days** (BL-45 was the first,
S114, 2026-08-26), and neither answers the question underneath — Learning #26's: the rows nobody may
drop *are* the file.

**Readability is already gone, and this limit does not guard it.** Metered by the doubled-file method,
the file was **25,445 tokens at 73,920 B** (2.9051 B/token), past the 25,000-token Read cap, and
26,189 tokens at 76,007 B. A whole Read fails — here, and in any adopter that syncs the file. The
tool computes no token verdict for on-demand files by design (`starter-kit/context_budget.py:77-83`),
because sessions read this one in part. Guarding adopter readability anyway would mean a token limit
for on-demand files in the distributed `context_budget.py` — an upstream change and its own session.

**The options, costed at S159 by running each in a `--no-local` clone** with both new rows appended,
against a 304 passed / 1 failed baseline (Test 9, pre-existing), so they need not be re-derived:

| option | file | room left | whole Read | tests | cost |
|---|--:|--:|---|---|---|
| **raise to 81,920 B** ✅ | 76,007 B | 4 rows | fails (26,189 tok) | 304 / 1, no change | canonical-only config. **Taken.** |
| tombstone rows 1–10 | 70,879 B | 2 rows | fits, 222 tok spare | 304 / 1, no change | 10 distributed rows become ~246 B stubs linking to an archive that exists upstream only after a merge |
| archive rows 1–10 | 68,418 B | 4 rows | fits, 1,412 tok spare | 295 / 10 | a checker change for the numbering gap; 7 citations to missing rows in 4 distributed files; 9 tests built on the live file |
| archive rows 1–5 | 73,427 B | 0 rows | fails (25,328 tok) | 295 / 10 | the same checker change, for 301 B |
| compact ~25 rows | ~69,000 B (est.) | ~4 rows (est.) | fits (est.) | not run | a 3-row trial saved 20% (880 B); rows 12–33 were already compacted once (S119), so returns there will be lower |

**S199 (2026-09-20): the rule is COSTED and written, and it is waiting on the operator, not on a session.**
[`fork-learnings-retirement-rule-plan.md`](fork-learnings-retirement-rule-plan.md) re-measures the whole
question against `docs/FORK_LEARNINGS.md`, which is what D1 left BL-53 governing — **83,768 B, 68 rows,
1,848 B over and widening across three receipts.** Four decisions are open (D1 criterion, D2 mechanism,
D3 trigger, D4 what the ceiling then means) and four mechanisms were **run, not reasoned about**, in a
`--no-local` clone at `6a475b6`. Two results change the options this item records: **(1)** `bin/check-learnings`
already tolerates a declared gap (`RESERVED_RE`, `:76`), so retiring a row needs **no checker change** and need
not start at the oldest — the "checker change for the numbering gap" costed above is false today; **(2)** the
whole distributed-corpus exposure is **zero** — the two apparent hits (`README.md:467`,
`docs/RELEASE_HISTORY.md:53`) are rad-con's numbering narrated as a defect, and no assertion anywhere depends
on a row existing. Against that, the plan's central finding is negative and is why it does not simply
proceed: **adjudicating the ten oldest rows yields at most two retirements (~2,900 B), about one session of
headroom** — age is not a proxy for spentness here, the oldest band being the densest. The trade that buys
real headroom retires live advice, and that is the operator's call.

**RATIFIED AND APPLIED, S200 (2026-09-20) — and the catch-up pass retires nothing.** The operator
answered D1–D4 at S200's Phase 0 picker: **option A + C's D3 pairing.** **D1** a row retires only when
**mechanized** (a `.quality-gates.json` gate, a `bin/tests.sh` test or a numbered FM enforces the lesson),
**superseded** (a later row states it at least as generally) or **spent** (its artifact no longer exists),
with the citation in the retiring commit; **D2** reserved-gap retirement — text moved verbatim to
`docs/archive/FORK_LEARNINGS-retired.md`, one reserved-number line in the live file, no renumbering;
**D3** a session that appends a row either retires one or states in its handoff that none qualifies,
naming what it considered; **D4** the 81,920 B ceiling unchanged as a growth warning, so **no P5**.

P3 then adjudicated **all 69 rows** (15–83), each read in full, in
[`fork-learnings-adjudication-2026-09-20.md`](fork-learnings-adjudication-2026-09-20.md). **Yield: 0.**
The *"at most two, ~2,900 B"* above was the optimistic bound of a ten-row sample that marked `#15` and
`#19` **partly** covered; D1 retires a row *"when, and only when, one of these holds"*, and partly is not
holds. Six rows are partly covered in all (`#15`, `#19`, `#24`, `#38`, `#45`, `#82`). **Two limbs are
unsatisfiable across this corpus, measured rather than argued:** (b) 13 rows cite an earlier row and every
citation is a *differentiation* — "sibling of", "distinct from", "the converse of" — never a restatement,
while **eight** rows are cited BY another live row or live config, so retiring one strands an in-table
reference (row `#22`'s lesson, applied to the file `#22` lives in); (c) 38 rows name a file path, **56
mentions, every one resolving to a tracked file.** **The file therefore stands at 85,228 B, 3,308 B over,
and the plan's central finding is stronger than the plan stated it.** The adjudication recommends keeping
D3 and taking **option C** — demote the ceiling to a reported series, keep the per-row budget — with **B**
(oldest-first to an operator-stated depth) still the only option that recovers real bytes, now costed row
by row rather than by age. **That choice is open; P4 (writing D3 into `CLAUDE.md`) is a separate session.**

**THE CHOICE IS MADE AND P4 IS DONE, S201 (2026-09-20).** The operator ratified **option C** at this
session's Phase 0 picker, with **D3 retained**, and **declined B with its cost known** — 14,502 B at ten
rows, the live advice named row by row in the adjudication's §5. So **D4 is now C, not (i)**: the 81,920 B
figure becomes a **reported series** rather than a limit, and the per-row budget (`bin/check-learnings`,
`ROW_BUDGET_BYTES` = 1,500, green at 0 violations) is what still refuses. **That reverses the S200 block's
*"D4 the ceiling unchanged … so no P5"* above** — left standing as written (FM #17) and corrected here:
**P5 is owed**, and it is the one remaining phase. `.context-budget.json` still calls the figure a warning
until it runs.

**P4 shipped at `24fe658`**: D3 written into `CLAUDE.md` §*Where this fork's learnings go* — the obligation,
D1's three limbs in full (a session cannot honestly refuse against a criterion it must open a plan to
read), D2's mechanism in one sentence, and the ceiling's new standing. Fork-only, **not** the distributed
`starter-kit/SESSION_RUNNER.md`. 12,688 B → 14,392 B against an 18,600 B ceiling. **P4's gate half is not
owed:** §8 makes it conditional on D4 choosing a *mechanical* form and C is not one.

**What is left of BL-53 is P5 and nothing else.** The rule is decided, applied to every row, and written
where sessions read it; the file stands at **86,727 B, 4,807 B over** a number that C has just demoted.

**CLOSED 2026-09-20 (S202). P5 SHIPPED AT `9db2c18` AND BL-53 IS DONE.** `.context-budget.json`'s
`docs/FORK_LEARNINGS.md` entry (`files[3]._`) now states option C in the artifact that was still calling the
figure a warning to be answered: **a reported series, not a limit**; `over` on that row is the expected state,
the per-row `ROW_BUDGET_BYTES` = 1,500 is what refuses, and the D3 obligation in `CLAUDE.md` is what holds the
line. `max_bytes` stays **81920** — C demotes the number's meaning, not the number. Exactly one key changed,
proved by walking the re-parsed object against the pre-edit one (`['/files[3]/_']`). Verified with the phase's
own command run **bare**, so the exit code is the tool's and not a pipe's: `python3
starter-kit/context_budget.py` → **exit 2**, the pre-existing OVER state (this file, `SESSION_RUNNER.md`,
`SAFEGUARDS.md`, the read-set total), unchanged by the edit.

**Two claims in the old note failed verification and were corrected rather than carried into the rewrite.**
`bin/_manifest.py` has **no** row for `docs/FORK_LEARNINGS.md` (`grep -c` = 0); its `:38` distributes
`starter-kit/FRAMEWORK_LEARNINGS.md`, upstream's file — so the old note's *"adopters … receive the file itself
(bin/_manifest.py:38)"* was true of the file this entry watched **before** the 2026-09-16 re-point and inverted
silently with it. And *"no `.quality-gates.json` gate reads budget status"* needed narrowing: four `budget` hits
exist there, three prose and one the gate `context-budget-unit-tests`, which runs the tool's **unit suite**, not
this repo's measurement. The claim holds; the loose wording would have read as refuted by the next session that
grepped.

**What this closure does NOT include, stated so it is not read as more than it is.** No row has ever been
retired, so D2's mechanism is still proven by S199's E2 experiment rather than by use; option **B** stays
declined and **not foreclosed**; P4's gate half was never owed (§8 makes it conditional on D4 choosing a
*mechanical* form, and C is not one), so **D3 is held by prose and by close-out discipline, not by a check** —
the first thing to revisit if it is ever skipped.

**What would answer it** is a retirement rule decided once, as policy, instead of a byte negotiation at
every breach. Tombstoning is the mechanism that keeps `Learning #N` citations resolving; what it lacks
is a rule for *which* rows retire (for example, a row whose lesson the runner itself now carries as an
FM or a phase step). **Decide it before the warning fires again.** Anything that changes the
distributed file's shape is an upstream change.

<a id="bl-54"></a>

**BL-54 — `bin/sync` and `bin/status` walk history without `--full-history`, so a version that exists
only on the merged-in side of a merge reads as a local modification. Raised 2026-09-14 (S161).**

`local_history_blobs` (`bin/sync:55-77`) and `local_history` (`bin/status:52-74`) collect the versions a
file has had with `git log --format=%H -- <path>` (`bin/sync:60`, `bin/status:56`). Git's default history
simplification follows only a merge's TREESAME parent, so when a merge keeps one side's content for a
path, the other side's commits for that path are never visited. Fork `main` kept its own content for
several distributed files when it merged `upstream/read-set-budgets` (`213f841`): for
`starter-kit/SESSION_RUNNER.md` the default walk visits 46 commits and never reaches the branch's version
(`c0550acd`); `--full-history` visits 77 and finds it at `46b56fdb`.

**Measured consequence (S161, on scratch copies):** the three projects that sync cleanly from a clone of
the branch (`airqino`, `church_growth`, `dalia_martinez_funeral`), once synced that way and then synced
from fork `main`, are refused (exit 2) on `SESSION_RUNNER.md`, `BOOTSTRAP.md`,
`methodology_dashboard.py` and `HOW_TO_USE.md` — all four in fork `main`'s full history, none in its
default walk. `--force` is safe there, and the tool cannot say so. None of the refusals in the 12
projects' current states is this defect
([`read-set-budgets-local-use-routes.md`](read-set-budgets-local-use-routes.md) §3, §5.1).

**The fix** is `--full-history` on both `git log` calls. Neither file is distributed (`bin/` has no row in
`bin/_manifest.py`), so it lands here and, through a PR, upstream. Two things to settle when it is made:
whether `bin/status`'s *N versions behind* count — an index into that walk — should count the side
branch's versions; and a test that fails on the default walk, built on a merge that does not keep the
merged-in side's change to the path.

**Fixed fork-side at S179 (2026-09-17): `2c4f801`, with `865119f` batching the blob lookups.** Both questions above were
settled. `bin/sync` walks with `--full-history`; it asks only whether a version is known. For `bin/status` three counts
were measured on the six adopters and **the operator chose C (picker)**: N is the distinct versions newer than the
project's along the checkout's **first-parent** line, one per merge however many commits the merged branch had, and a
version that only ever existed on a merged branch is counted along the full walk instead. Rejected: A, the flag alone,
whose raw position read 63 behind for `mts-system`'s learnings file, and B, distinct versions over the full walk, which
counts every commit inside a merged branch. The test is `bin/tests.sh` Test 41: a repository with both hiding shapes
(a merge taking the side branch's content, `22ce71b`'s, and one keeping main's, `213f841`'s) at fixed dates. It failed
4 rows on the old code, passes 11, and eight mutants fail it, A and B among them. On the real adopters, 8 of 174 rows
change state, all *locally modified* → *N versions behind*, including `vscode_quarto_ext`'s `context_budget.py`, already
misread before `22ce71b`. The fork-side commits changed `bin/status`'s run time from 3.0 s to 4.0 s over the six, and
`bin/sync --dry-run`'s on `wsfct` from 2.9 s to 2.3 s. **Still open: the upstream PR, its own go-ahead.**

**S217 (2026-09-21): the upstream PR is now D3 of [`sync-github-route-plan.md`](sync-github-route-plan.md).** The
GitHub-route fix planned there reuses `local_history_blobs()` and `local_history()`, so it depends on these two
commits; the plan recommends one pull request carrying both (its §1.4), superseding the *"separate, small PR to
follow"* that PR #84's body promises. Undecided until the operator rules on D3.

**S218 (2026-09-21): D3 (a) taken** — one pull request carries both commits and the GitHub-route fix; the two
commits are cherry-picked onto `fix/sync-github-history` as P1's first step.

<a id="bl-55"></a>

**BL-55 — nothing enforces removing a completed `BACKLOG.md` item; the one detector only reports, and
cannot join a backlog item to the ledger entry that closed it. Raised 2026-09-14 (S161, on the
operator's request).**

**The rule exists; the gate does not.** Removing a completed item in the commit that logs it is required
by `starter-kit/SESSION_RUNNER.md:284` (Phase 3F), FM #27's countermeasure (`:335`),
`ITERATIVE_METHODOLOGY.md:294`, the ledger seed `starter-kit/CHANGELOG.md:29` and
`starter-kit/BOOTSTRAP.md:141`. Nothing checks it: `.githooks/pre-commit:49` requires only that
`CHANGELOG.md` be staged; Phase 0 reconcile compares `CHANGELOG.md` with `git log`, never with
`BACKLOG.md`; `bin/check-handoff:453` rejects only *"pick next from backlog"*; `methodology_trim.py` and
`context_budget.py` do not cover `BACKLOG.md`.

**The one detector is the dashboard's Signal F** (`starter-kit/methodology_dashboard.py:1933-1985`). It
reads `BACKLOG.md` alone, counts items still marked done — `[x]`, or a DONE-type Status cell — as a proxy
for *completed, never migrated*, and adds a risk line for adopters (`:2032`). It never blocks, and it
cannot see a completed item left in place without a done-mark.

**The instance that raised it — `nprcgenekeepr`, measured with Signal F both times.** 2026-09-11: 28
done-marks in a 218,350 B, 2,494-line `BACKLOG.md` that the project reads for its priorities
(`CLAUDE.md:133-143`). That day its S686 adopted a project-level removal rule (`CLAUDE.md:269`,
`eac246f1`); on 2026-09-14 its S687 removed all 28 by hand (`9ae0c99c`, `20fd9c08`). Signal F now reads
0, and the file is 102,069 B, 1,226 lines. **A checklist worked once; nothing stops the next
accumulation.**

**Why the obvious gate does not reach adopters.** The rule's own join key is the `[BL-<N>]` source tag
(`starter-kit/CHANGELOG.md:29`): a gate could refuse a commit that adds a `[BL-N]` entry while `BL-N`
still names an open item. But `nprcgenekeepr`'s backlog names **no** `BL-` id, and only **5 of its 322**
tagged ledger entries carry `[BL-N]`; this repo carries **61 of 484** across the live ledger and its
archives. In practice the key is optional, so each design has to answer that first.

**Options to cost, none decided:** (a) a `[BL-N]` join check — in `.githooks/pre-commit`, which is
canonical-only (BL-6 item 3), or in a distributed checker; it covers only adopters that use the key.
(b) Signal F promoted from a report to a close-out gate — covers done-marked items in the two formats
it recognizes (checkbox, Status table), never unmarked ones. (c) A mechanical check named in Phase 3F —
grows `SESSION_RUNNER.md`, whose Phase 0 pair has ~400 tokens of read-cap headroom on fork `main`.
(d) Keep the report and rely on the warning row at `SESSION_RUNNER.md:366` (*the same finding for
several sessions → add a gate*). Anything distributed is an upstream change.

<a id="bl-56"></a>

**BL-56 — rewrite `airqino`'s `CHANGELOG.md` to the current ledger format. Raised 2026-09-14 (S161, on
the operator's request).**

`bin/status` reads `airqino`'s `CHANGELOG.md` as *present (stale format)* under both the branch's and
fork `main`'s markers: the file (1,309 B) carries neither `Authoritative Action Ledger` nor `Size, and
when to archive`, and the current seed (`starter-kit/CHANGELOG.md`, 12,893 B) carries both. It is the
pre-v3.1 Keep-a-Changelog template, and `bin/sync` never rewrites a seed (`bin/_manifest.py`, the `SEED`
disposition), so S161's Route A sync (`dfe26fd17` in `airqino`, branch
`chore/methodology-read-set-budgets`) left it as it was. The `HANDOFFS.md` that sync created from the
current seed already reads `present`.

**Almost nothing to preserve:** the file holds one dated entry — the 2026-09-14 sync entry — and no
earlier history. That makes the second remedy in `starter-kit/BOOTSTRAP.md:86` the cheap one: delete the
file, re-run `bin/sync` to reseed the current shape, carry the one entry across, and delete the seed's
`METHODOLOGY-SEED-SENTINEL` line (`starter-kit/CHANGELOG.md:10-13`), which its own text says to remove at
the first real entry. The by-hand reconcile, the other remedy there, rebuilds the same file in more steps.

**Where it lands:** on `chore/methodology-read-set-budgets`, the branch that holds the entry, as one
commit with its own ledger entry — the work is `airqino`'s. Pushing either `airqino` branch, or opening a
PR, is a separate go-ahead. **Done** when both `bin/status` versions read `present` for `CHANGELOG.md`.

**Out of scope, recorded:** S161's run of fork `main`'s `bin/status` (2026-09-11) found the same *present
(stale format)* verdict on other projects' `CHANGELOG.md` or `HANDOFFS.md`; this item is `airqino` only.

**Folded into BL-57's plan (S162):** the reseed happens in its P6, against the thin seed that plan
introduces, so it is done once rather than twice
([`changelog-rules-contradictions-plan.md`](changelog-rules-contradictions-plan.md) §5, P6).

**Closed at S180 (2026-09-17): done in `airqino`'s own repository, as BL-57's P6** (its Session 6, local branch
`chore/methodology-bl57-p6`, not pushed). Two things above no longer held by then. The file held **two** dated
entries, not one: `airqino`'s Session 5 had added its own. And the landing branch is a new one taken from
`1402ad4`, not `chore/methodology-read-set-budgets`. So the header was migrated by hand rather than reseeded:
`5e4b483` replaces lines 1–11, the Keep-a-Changelog header and its `## [Unreleased]`, with the thin seed's
header less its `METHODOLOGY-SEED-SENTINEL` line, and leaves every entry byte-identical. `28022fe` is the sync
before it, from fork `main` `ff02b5c`. **The done test holds, re-run from here:** `bin/status` reads
`CHANGELOG.md` `present` in `airqino` from three trees, each a `--no-local` clone with HEAD asserted: the
branch `83a12f0`, `upstream/main` `6b29d3d` and fork `main` `ff02b5c`.

<a id="bl-57"></a>

**BL-57 — HIGH PRIORITY: the framework's rules for `CHANGELOG.md` contradict each other; remove the
contradictions here and roll the fix into six adopters, aiming at an upstream PR. Raised 2026-09-14
(S161 follow-up, on the operator's request).**

**Priority and shape, as the operator set them.** High priority. The next step is a **planning
session** — the plan in `docs/planning/` is its deliverable (`starter-kit/SESSION_RUNNER.md` §Planning
Sessions: a grep inventory, per-phase DONE criteria, the surface each is shown on, one session per
phase) — then implementation sessions under it. Scope: this repo plus `airqino`,
`model_project_constructor`, `mts-system`, `nprcgenekeepr`, `vscode_quarto_ext` and `wsfct`. **Intent:
an upstream PR, or commits added to one** — [PR #80](https://github.com/KJ5HST/methodology/pull/80) was
open on 2026-09-14 — and each such action is its own go-ahead (`CLAUDE.md` §Contributing upstream).

**The contradictions, each line re-read 2026-09-14:**

1. **Whether a session reads the file.** The seed says *"Phase 0 reads it every session"* and prices
   its byte cap as *"every session pays for the whole file, every time"*
   (`starter-kit/CHANGELOG.md:96-97`, `:104`). But Phase 0 step 6 reads `git log`, not the file
   (`starter-kit/SESSION_RUNNER.md:37-38`); `starter-kit/BOOTSTRAP.md:420` calls it a reference doc
   *"not required at session start"*; and S112 measured one whole-file read in 85 transcripts (BL-52).
   The dashboard's watched-set rationale (`starter-kit/methodology_dashboard.py:259`) and the trimmer's
   *"per-file context-tax budget"* (`starter-kit/methodology_trim.py:186`) rest on the seed's premise;
   this repo's budget config dropped it (`3c8acd5`).
2. **Three archive triggers for one file.** The seed: a line rate plus a byte level, *"default 65,536
   B"* (`starter-kit/CHANGELOG.md:103-104`). This repo's front matter: the line rate alone
   (`CHANGELOG.md`, *When to archive again*). The tool it ships with: 196,608 B
   (`starter-kit/methodology_trim.py:164`, `:186`) — so the seed's default is stale, and PR #80 ships
   the two disagreeing.
3. **"Append" or "prepend".** *"Append … newest on top"*: `starter-kit/SESSION_RUNNER.md:284`,
   `ITERATIVE_METHODOLOGY.md:294`, `HOW_TO_USE.md:767`. *"Prepend"*: `starter-kit/CHANGELOG.md:17` and
   the runner's own backfill step (`starter-kit/SESSION_RUNNER.md:39`).
4. **When a trim happens.** The seed: a trim *"does not belong in Phase 0"*
   (`starter-kit/CHANGELOG.md:167-169`). This repo's `HANDOFFS.md:15`: count *"at Phase 0"* and *"trim
   to 4"*. The runner names no trimmer at all.
5. **Two definitions of a stale seed.** PR #80's `bin/_manifest.py` keys `SEED_FORMAT_MARKERS` on the
   seeds' titles (`Authoritative Action Ledger`, `Handoff Receipts`); fork `main` keys both on `Size,
   and when to archive`. `bin/status` answers differently depending on which checkout runs it.
6. **The source-tag vocabulary is closed in the seed and open in practice.** The seed allows exactly
   `[issue #<N>]`, `[BL-<N>]` and `[ad hoc]` (`starter-kit/CHANGELOG.md:23-32`); adopters write
   `[BL-OPS-ADMIN-PW-RECOVERY-001]` (`mts-system`), `[BACKLOG: …]` (`vscode_quarto_ext`),
   `[BL-backlogXBlockBackfill]` (`nprcgenekeepr`), or no tag (`model_project_constructor`). The `[BL-N]`
   removal rule that depends on the tag is BL-55.
7. **The Phase 1B marker has no home in this repo.** The runner puts `CHANGELOG: pending` in
   `SESSION_NOTES.md` (`starter-kit/SESSION_RUNNER.md:88`); this repo keeps none, so each claim writes a
   permanent ledger entry carrying the marker. Fork-only, and not written down as an adaptation.
8. **One entry per action** (`starter-kit/SESSION_RUNNER.md:284`) against this repo's habit of
   bundling several actions into one entry.

**What the rollout will meet — measured 2026-09-14, read-only, from raw match positions:**

| repo | `CHANGELOG.md` | seed's rules text carried | tag style | trimmer | notes |
|---|--:|---|---|---|---|
| `methodology` | 206,897 B | its own front matter, no seed copy | closed | 1.5.0 | the canonical source of items 1–5 |
| `airqino` | 1,309 B | none — the pre-v3.1 template | closed | 1.5.0 | BL-56; a branch off open PR #1 |
| `model_project_constructor` | 666,365 B | none — `### date — summary`, untagged | none | none | runner customized (step 5) |
| `mts-system` | 358,377 B | none | its own `[BL-…-001]` ids | 1.1.1 | |
| `nprcgenekeepr` | 413,383 B | yes, `:3946`–`:3983`, an older copy that still calls truncation *silent* | its own `[BL-…]` ids | 1.1.2 plus a local `SESSION_NOTES.md` ledger | its 2026-09 entries sit under `## 2026-08` |
| `vscode_quarto_ext` | 87,837 B | none | `[BACKLOG: …]` | 1.3.0 | its `.context-budget.json` lists `CHANGELOG.md` (BL-47's question) |
| `wsfct` | 162,549 B | yes, the seed's sections at `:13`–`:196`, above its entries — also the older copy (`:101` still says *silent*) | closed | 1.1.2 | |

What that means for a plan:
- **Two delivery routes.** The runner, `BOOTSTRAP.md`, `HOW_TO_USE.md`, `ITERATIVE_METHODOLOGY.md`, the
  dashboard and the trimmer are TRACKED, so `bin/sync` carries the fix (Route A or B per project —
  [`read-set-budgets-local-use-routes.md`](read-set-budgets-local-use-routes.md)). Each adopter's
  `CHANGELOG.md` and `HANDOFFS.md` are SEEDS, never overwritten, so the copies in `nprcgenekeepr` and
  `wsfct` must be migrated by hand, and each `CLAUDE.md`'s own ledger rules reviewed.
- **Three adopter ledgers are already past the 262,144 B default-Read refusal** —
  `model_project_constructor`, `mts-system`, `nprcgenekeepr` — the boundary BL-52 says actually bites.
  The plan must say what the rule is for them.
- **Known blockers from S161:** `nprcgenekeepr`'s local trimmer entry (it re-adds cleanly onto 1.5.0),
  the customized runner in `model_project_constructor`, and `airqino`'s open PR #1.
- **Batch with** BL-47, BL-52's open list, BL-55 and BL-56 where they touch the same files; the
  maintainer's review time favours one substantial, vetted PR.
- **Operator decision, 2026-09-14: do not trim this repo's `CHANGELOG.md`.** Its trimmer trigger keeps
  firing; the plan settles what the archive rule becomes, starting from that decision.

**Planned at S162 (2026-09-14 → 09-15), operator-approved:
[`changelog-rules-contradictions-plan.md`](changelog-rules-contradictions-plan.md) (`9292132e`).** The
operator decided four questions, all A: the rules move to one synced home (`FRAMEWORK_APPARATUS.md`
§The Action Ledger) and the seed becomes a linked pointer with a format marker; archiving is optional;
`[BL-<id>]` takes any backlog id; one entry per commit, never edited. The inventory grew the eight
contradictions above to sixteen findings. Two corrections to this item: `nprcgenekeepr`'s rules block
runs :3946–:4065, between two runs of entries; and contradiction 1's dashboard citation (:259) is
half-stale, because the fork dashboard's own comment (:325–345) already rejects the premise and keeps
the ledgers in its watched set only as a property report. **Next: the plan's P1**, one session, on
branch `bl57/changelog-rules` created from `b82dcff`. BL-56 folds into the plan's P6, and BL-47's
`CHANGELOG.md` half is settled by Q2 A (both noted in those items).

<a id="bl-60"></a>

**BL-60 — every trim writes a ~16 KB proof script that is 97.9% identical to the last one. 31 of them
now hold 453,689 B, 5.4% of the tracked repository. Raised 2026-09-16 (S172, on the operator's
request, after the retention change made trim frequency a live cost).**

> **RE-MEASURED AT S231 (2026-09-27, `3c793bf`), on the operator's overhead question: the figure in this
> item's heading has roughly DOUBLED in share and nearly TRIPLED in bytes.** **84** trim proofs under
> `docs/archive/` now hold **1,302,320 B = 11.1%** of an 11,773,515 B tracked repository, against the 31 /
> 453,689 B / 5.4% recorded when this item was raised eleven days earlier. Growth over the 32 claim commits
> S201..S231: **+17,952 B per session in proofs and +23,900 B in shards**, together **76% of the repository's
> +55,318 B per session**. The read side did not move — the Phase 0 corpus went 161,197 B → 150,492 B over the
> same window (**−438 B per session**), so this is the growing cost, and it is the one this item owns.
> **The operator chose this item's planning session as the next overhead step (S231 picker).**

**The measurement.** `methodology_trim.py` emits one `<shard>.verify.sh` per trim, re-deriving L1/L2/L3
from git. It is a **fixed cost per trim** — the same harness whatever the shard holds:

| | |
|---|--:|
| proof scripts under `docs/archive/` | **31** |
| their total bytes | **453,689 B** |
| each proof | **16,011 B**, 357 lines |
| two consecutive `HANDOFFS` proofs differ by | **4 lines / 336 B — 2.1%** |
| a `CHANGELOG` proof vs a `HANDOFFS` proof differ by | 16 lines |
| proofs as a share of `docs/archive/` | **12.4%** |
| proofs as a share of the tracked repo | **5.4%** |

All 31 blobs are distinct, so git stores 31 near-copies rather than one. **97.9% of each new proof is
bytes the repository already holds.**

**Why it matters more now than it did.** Until S172 this was a slow accrual at roughly one trim per
4.5 sessions. The N=1 retention decision made it one trim per session until the trigger was moved to
2, and it is still the dominant per-session overhead: ~16 KB of proof against a median receipt of
9,545 B. **The proof costs more than the thing it proves.** It is also why S171 measured small trims
as the expensive ones — a fixed cost amortised over less relief.

**The shape of a fix, not a decision.** The variable part is small and enumerable: the shard path, the
commit sha, the record count, the byte totals. So a generated proof could be **one shared harness
plus a per-shard manifest** — the harness tracked once, each shard carrying a few hundred bytes of
parameters. Alternatives worth costing against it: emit no script and publish the verification
*command* (the harness becomes documentation, and `docs/archive/` stops growing a script per trim);
or keep the script but stop tracking it, regenerating on demand.

**Three constraints any fix has to respect, each of them load-bearing.**

1. **A shipped proof must be runnable from the shard alone.** Its whole purpose is that a reader runs
   it rather than trusting the table — `HANDOFFS.md`'s own archive table says exactly that. A fix
   that makes verification depend on a file the shard does not name trades a real property for bytes.
2. **The generator is DISTRIBUTED.** `bin/_manifest.py:50` installs `starter-kit/methodology_trim.py`
   at every adopter root as a **TRACKED** file, so this is an adopter-facing change and **its own
   go-ahead**, not a fork-local cleanup.
3. **Frozen proofs must keep working.** The 31 existing scripts are frozen artifacts beside frozen
   shards; a new scheme applies to new trims, and migrating the old ones is a separate question with
   its own losslessness burden — rewriting a proof is exactly the kind of edit a proof exists to catch.

**Not decided here:** which of the three shapes; whether existing proofs migrate; whether this is
worth doing before the `HANDOFFS.md` front-matter cut BL-59 leaves owed. **Measured at S172, and the
numbers above are re-derivable** — `git ls-files 'docs/archive/*.verify.sh'` and `diff` on any two.

**Rider from BL-30's close (S343).** The trim proofs of three adopters were re-run read-only on 2026-10-19 (clones of each project's `master`): `mts-system` 4 of 4 and `vscode_quarto_ext` 3 of 3 exit 0 as written; `wsfct` 0 of 6 as written and, under `--reverify` with this repository's trimmer 1.8.1, 5 of 6 at exit 0. The sixth, `docs/archive/CHANGELOG-through-2026-08-17.md.verify.sh` in `wsfct`, still exits 1 (`L2 FOOTER is not byte-identical in the live file`; its trim commit added 5 records). Whatever shape this item picks, that proof is a case the new scheme and `--reverify` must handle or name; a frozen proof is not rewritten (point 3 above).

<a id="bl-59"></a>

**BL-59 — `HANDOFFS.md` retains four receipts, and no consumer needs more than one. Decide the
retention number from what reads the file, and settle whether the *proof* half belongs in
`CHANGELOG.md` at all. Raised 2026-09-16 (S172, on the operator's question: "I thought `HANDOFFS.md`
was only used between 2 sessions").**

**The premise is correct, and the file does two jobs with opposite retention needs.** The *handoff*
— session N briefing session N+1 — is done by the **newest receipt only**: Phase 0 reads it, Phase 3A
scores it, and its content has then done its work. The *proof* — the file's own framing,
*"the durable answer to 'was close-out actually performed?'"* — is what makes the file append-only,
because a proof that can be deleted is not one. The first job wants a retention of 1. The second
wants never to delete. They were merged into one artifact and the retention number is the seam.

**What actually reads a receipt below the newest — all five consumers checked, not assumed:**

| consumer | what it does with older receipts |
|---|---|
| Phase 0 reconcile | **nothing** — frontier-based, newest only |
| `bin/check-handoff --all` | traverses all, but checks *integrity*, not content: the answer-slot rule requires every receipt below the newest to name a commit sha, so a session that claimed and never finished stays detectable |
| `bin/model-report` | **the only content consumer** — reads the free-text prose after every block for model mentions |
| `bin/tests.sh` Test 34 | reads the **live** ledger for its anchors (`bin/tests.sh:2089`); below three receipts six assertions become named `SKIP` rows (BL-40's fix), never a failure |
| `bin/tests.sh` Test 38 | **copies the live ledger into a temp fixture and exits if it holds fewer than two records** (`bin/tests.sh:2752`). This is a HARD failure, not a skip, and it was missing from this item's first draft |
| `methodology_dashboard.py` | presence, freshness, size class — never content |

Two facts follow, and together they are the case. **`model-report` discovers archive shards by glob**
(`bin/model-report:158`), so archiving a receipt does not remove it from the one tool that reads
historical content. And **`bin/check-handoff --archived` validates a frozen shard**, so the integrity
scope survives archiving too. **Nothing requires an old receipt to be in the *live* file.**

**So the number is a choice, and the file says so:** *"N=4 is an operator decision, never
re-derivable from the 56,750 B detector floor."* Adopted at S127 (2026-08-30); the warrant
(`docs/archive/CHANGELOG-through-2026-09-02.md`:2070) justifies the *trim*, never the *four*.

**What it costs, measured at S172's close-out (75,185 B, 7 receipts):**

| | bytes | share |
|---|--:|--:|
| front matter | 6,984 | 9.3% |
| newest receipt (the one doing the handoff) | 13,388 | 17.8% |
| **receipts that have already done their job** | **54,813** | **72.9%** |

The file is over its byte ceiling by 9,649 B and **over its 25,000-token ceiling by 6,793**
(≈31,793 tokens at a measured 2.3648 B/token). At S171 the same decision was costed in bytes alone
and read as a preference (*"roughly 1.9× net-additive"*); in tokens it is a red gate.

**DECIDED BY THE OPERATOR, 2026-09-16 (S172): cut retention to 1.** What follows is what the
decision met when it was executed — measured in a throwaway clone at `dd18114`, never predicted.

**N=1 IS NOT REACHABLE TODAY, AND THIS ITEM'S FIRST DRAFT SAID OTHERWISE.** It claimed the only cost
below three receipts was six stated `SKIP` rows, *"never a failure."* That was wrong. Run for real:

| live ledger | `bin/tests.sh` | verdict |
|---|---|---|
| 7 receipts (baseline) | exit 0 — **305 passed, 0 failed, 0 skipped** | — |
| **1 receipt** (`--cut 1`) | exit 1 — **285 passed, 14 failed, 6 skipped** | **not viable** |
| **2 receipts** (`--cut 2`), before the fold | exit 1 — 298 passed, **1 failed**, 6 skipped | the one failure is the fold-pending state below |
| **2 receipts, after the fold** | exit 0 — **299 passed, 0 failed, 6 skipped** | **clean** |

**The floor is 2, and it is Test 38, not Test 34.** Test 38 copies the live ledger into a temp fixture
and exits `FIXTURE SOURCE TOO SHORT: need >= 2 records, found 1`; the fixture is then never built, so
its 13 downstream assertions all error with *"handoff file not found"*. Test 34's six `SKIP` rows are
the tolerable, stated degradation — they appear at both 1 and 2, because Test 34 wants three. **So
N=1 costs a fixture rewrite in Test 38; N=2 costs six stated skips and nothing else.**

**A second constraint applies at ANY cut depth, and it is tighter than the retention question.**
`bin/tests.sh` Test 39's A2 asserts the live front matter fits a 7,168 B header reserve. A trim
appends a ~448 B pointer block, taking it to 7,440 B — **over by 272** — and the fold that the file's
own `NEXT TRIMMING SESSION` comment prescribes replaces that block with one table row, landing at
**7,139 B, under by 29**. Verified by running it, and the fold must be **its own commit** (inside the
trim commit the shipped `.verify.sh` fails L2, Learning #58). **29 B of headroom means the trim after
this one overflows the reserve** — S169 predicted exactly this. That argues for cutting deep once
rather than shallow repeatedly.

**The trim needs `--force`, and the warrant is strong rather than an override.** `--check` reports
**SRF 2.0244 (RED)**. But §11.1 of
[`srf-red-refusal-adjudication.md`](srf-red-refusal-adjudication.md) proves **every on-schedule trim
under any retention policy is refused, for any file and any depth** — the refusal votes with the
*most recent* archive, an unratified policy addition on top of H3. H3 as written votes with the
largest single drop, and the tool prints that number in the same breath: **0.1016**, deep green.
Forcing here is using the rule as written, not overriding it.

**Measured cost of the cut (throwaway clone, `--force --write`):**

| depth | live file | shard | proof | repo net |
|---|--:|--:|--:|--:|
| `--cut 1` | 75,185 → **20,820 B** | 55,368 | 16,011 | **+17,014 B (1.226×)** |
| `--cut 2` | 75,185 → **30,760 B** | — | — | — |

L1/L2/L3 all OK and the emitted `.verify.sh` exits 0. Note the ratio: at 54 KB of relief against a
**fixed** ~16 KB proof, this is far cheaper per byte than S171's trim-to-four estimate of ~1.9× —
S171's own finding that *small trims are the expensive ones*, running in the operator's favour.

**What remains for N=1:** give Test 38 a frozen fixture instead of the live ledger, the same change
Test 34 wants. `bin/check-handoff` already takes `--file PATH` (*"what tests use"*) and `--archived`,
and BL-57's P1 established `tools/fixtures/` as the pattern — but note where it lives:
`tools/fixtures/seed-CHANGELOG-ledger-format-1.md` (blob `47bc8485`) is on branch
`bl57/changelog-rules` **only**, on neither fork `main` nor `upstream/main`, so it arrives wherever
BL-57 lands. **The honest shape is a split, not a move:** whole-ledger invariants go to the fixture,
a thin assertion stays on the live file, because only the live file catches format drift a frozen
fixture cannot see.

**Still unenforced either way:** `methodology_trim.py` fires on bytes (196,608 B), never on a record
count, so any retention policy stays session-applied until the tool learns one. Teaching it a
retention mode is a **distributed** change and its own go-ahead.

**Can `CHANGELOG.md` or `BACKLOG.md` take the proof job instead? — the operator's second question.**

- **`BACKLOG.md`: no, and not close.** It holds open work only, by explicit design (*"this file holds
  open work only"*); the narrative of what was done belongs to `CHANGELOG.md`. It is a queue, not a
  record, and a completed item is *removed* from it — the opposite of a proof.
- **`CHANGELOG.md`: it already carries the *occurrence* proof, and the duplication is real.** Every
  session writes a close-out entry there, and Phase 0 reconciles it against `git log`. What it cannot
  carry is the other three things the receipt does: **(a)** the `pending` → `complete` lifecycle — in a
  repo with no `SESSION_NOTES.md`, and this is one, the committed `status: pending` receipt is the
  **only** crash breadcrumb; **(b)** a checkable schema — the 13 required keys make the six Minimum
  Handoff Requirements structurally enforceable, where a ledger entry's detail bullets are only
  *recommended*, so `CHANGELOG.md` can prove close-out *happened* but not that the handoff was
  *complete*; **(c)** per-session granularity — a session emits N ledger entries and one receipt, so
  *"did session N hand off?"* is one lookup rather than a reconstruction.

So the split to consider is not *"fold the file into `CHANGELOG.md`"* but: **`CHANGELOG.md` already
proves close-out occurred; `HANDOFFS.md`'s distinct value is the newest receipt plus the schema
check.** Which is the same conclusion the consumer table reaches from the other direction, and is why
the retention number, not the file's existence, is what this item asks the operator to decide.

**Open after the decision:** whether to apply N=2 now as the reachable floor and leave N=1 standing
as policy until Test 38 has a fixture, or to do the fixture work first and land N=1 in one step.
**Nothing adopter-facing is involved either way** — `bin/_manifest.py:58` installs
`starter-kit/HANDOFFS.md` as a seed-once file and it names **no retention number at all**, so this
repository's retention policy is fork-local. Teaching the trimmer a retention mode would be the
one distributed piece, and its own go-ahead.

<a id="bl-58"></a>

**BL-58 — consider giving adopters instructions on trimming a ledger losslessly. They receive the
tool and almost none of the operating knowledge. Raised 2026-09-16 (S171, on the operator's request,
immediately after this repository trimmed `CHANGELOG.md` and hit four of the hazards below).**

**The gap, measured rather than asserted.** `bin/_manifest.py` installs
`starter-kit/methodology_trim.py` at every adopter root as a **tracked** file, so every adopter has
the tool. Guidance is a different story — `grep -ciE 'trim'` over the adopter-facing set on fork
`main`:

| file | disposition | matches |
|---|---|--:|
| `starter-kit/SESSION_RUNNER.md` | tracked | **0** |
| `FRAMEWORK_APPARATUS.md` | tracked | **0** |
| `starter-kit/SAFEGUARDS.md` | tracked | **0** |
| `starter-kit/BOOTSTRAP.md` | tracked | 6 (a table row and a file-tree caption) |
| `starter-kit/CHANGELOG.md` | **seed** | 4 |
| `starter-kit/HANDOFFS.md` | **seed** | 6 |

So the only real instructions live in the two files `bin/sync` **never overwrites once they exist**.
An adopter who seeded before a rule was written never receives it, and the one file every session
actually reads says nothing at all. (BL-57's P2 adds a *Reading and archiving* section to
`FRAMEWORK_APPARATUS.md`, which is tracked and would reach everyone — but it is on branch
`bl57/changelog-rules`, not on `main` and not upstream, and it documents reading and the trigger
rather than the operating hazards below.)

**What a trimming session has to know, and where each item was learned.** Every one of these is
either a refusal this repository hit or a defect it shipped:

1. **The tool never stages and never commits.** It leaves the live file modified and the shard
   *untracked*; committing with `-a` lands the shortened ledger while the shard never enters history
   at all — the lossless proof would then certify a file no one has. Stage both by hand.
2. **Reconcile before trimming, not after.** The `P1_UNDOCUMENTED` guard refuses while any commit
   sits unrecorded in the ledger, and it is right to: a trim advances
   `git log -1 --format=%H -- CHANGELOG.md`, so `<frontier>..HEAD` would never contain that commit
   again and Phase 0 reconcile could not recover it. **The usual discharge — naming a `--no-verify`
   housekeeping commit in the close-out entry — is unavailable here, because close-out comes after
   the trim.** S171 hit this and had to write a ledger entry mid-session to clear it.
3. **The `SRF_RED` refusal is a property of the rule, not of your file.** `regrowth / relief >= 1.00`
   is 1.0000 by construction at steady state, so it refuses any recurring maintenance policy and is
   satisfiable only by trimming *late*. An adopter meeting it needs to know that before deciding
   whether `--force` is an override or a correction; the adjudication is
   [`srf-red-refusal-adjudication.md`](srf-red-refusal-adjudication.md) §11.1, and it is **fork-only**.
4. **A trim relocates bytes; it does not free them.** Across this repository's **first ten** archive
   events: relief 1,304,337 B against additions 1,448,576 B — **net +144,239 B, every one
   net-additive** ([`srf-red-refusal-adjudication.md`](srf-red-refusal-adjudication.md) §2.3, measured
   at S124). **That figure has not been re-derived since, and there have been many trims after it** —
   re-run its accounting rather than quoting the number. Two current measurements do stand: the last
   `CHANGELOG.md` trim before S171 (`aaa6d30`) relieved 171,230 B and wrote 189,158 B, **net +17,928 B
   (1.10×)**; and the proof script is a near-fixed cost (15,992 B at v1.5.0), which is 9% of a large
   shard and 47% of a small one, so **small trims are the expensive ones.** `docs/archive/` here is
   **40.6% of the tracked repository (3,381,678 of 8,328,854 B at S171) and is inside no ceiling
   anywhere.**
5. **Run the shipped `.verify.sh`, and know it reads differently either side of the commit** — before
   it reports *"HEAD vs the working tree (trim not yet committed)"*, after it names the trim commit.
6. **For a ledger whose front matter carries a shard *table*, folding the tool's pointer block into it
   belongs in its own commit** — inside the trim commit the shipped proof fails L2 (Learning #58).
7. **A retention count is an operator decision and is not re-derivable** from any threshold in the
   tool, which fires on bytes and knows nothing about record counts.
8. **Trimming a receipt ledger moves what the whole-ledger checks see** — re-run the checker against
   each shard, and never trim to zero receipts (an empty ledger is indistinguishable from a broken one).

**The question this item exists to answer, and it is genuinely open:** *should* adopters be told all
of this, or is the honest answer that archiving is optional and most projects should never trim? The
work is a decision first and an edit second. Three shapes, none costed yet:

- **(a) A section in the tracked `FRAMEWORK_APPARATUS.md`,** beside BL-57's *Reading and archiving* —
  reaches every adopter on the next `bin/sync`, costs nothing at Phase 0 because the apparatus is read
  on demand, and is the natural home. Distributed, so it is an upstream change.
- **(b) A short procedure in `SESSION_RUNNER.md`.** Reaches the one file every session reads, and for
  that exact reason is the expensive option — the runner is already **54,363 B against a 41,364 B
  declared ceiling** on fork `main`, and `context_budget.py --status` exits 2 today.
- **(c) Leave the tool to speak for itself** and improve its own output instead. It already prints the
  rollback, the verify command and *"Then commit yourself"*; items 1, 2 and 5 could become lines the
  tool emits, which is guidance that cannot go stale in a seed.

**Related.** BL-53 (retirement policy for a grow-only file) is the same family of question one file
over. The trimmer's own design record is
[`ledger-trimmer-design.md`](ledger-trimmer-design.md). **Any distributed fix is an upstream change
and its own go-ahead.**

<a id="bl-61"></a>

**BL-61 — Lower `HEADER_RESERVE_BYTES` now that `HANDOFFS.md`'s front matter no longer grows per trim.
Raised 2026-09-16 (S174); scheduled by the operator (picker) for a later small session, not done.**

**Why.** S174 moved the shard table out of `HANDOFFS.md` into `docs/HANDOFFS_ARCHIVE_INDEX.md`
(`ad3479a`, `67ac209`). The front matter fell from 7,028 B to **4,019 B** against the 7,168 B reserve
(`bin/check-handoff:663`) — 56% used — and a trim-and-fold no longer grows it. S109 set the reserve above
the measured front matter *"and BELOW the old 8,000 so the saving is BANKED as slack"*
(`bin/check-handoff:618`). The same argument now applies: ~3 KB of reserve guards nothing, and Test 39's
A2 would not notice the front matter creeping back up by that much.

**What the session must measure and decide, not assume:**
- **The value.** Should it hold the front matter plus the trimmer's pointer block *inside* a trim commit
  (S174 measured +456 B there: 3,929 → 4,385 B), or only the size after the fold? The last three trim
  commits (`5049845`, `0ccfce8`, `1ec509d`) exceeded the old reserve before their folds.
- **Test 39's constraints.** M2's planted value (`bin/tests.sh:3164`, 2,048 B) must stay under the live
  front matter, M1's must still break A1, and A1 must still hold: 3 × 12,288 + reserve ≤ 65,536.
- **The record.** `bin/check-handoff:590`–`:631` narrates S109's reasoning and says its figures are *"a
  record of one moment"*; add a dated paragraph rather than rewriting it.
- **Scope.** Canonical-only — neither `bin/check-handoff` nor `bin/tests.sh` has a `bin/_manifest.py`
  row (checked at S174) — so no adopter impact and no upstream action.

<a id="bl-62"></a>

**BL-62 — Upstream's read-set partition test applies the one-Read sum to every whole-read class.
Raised 2026-09-16 (S177). Operator decision, after S177's close-out: carry it in BL-57's P12 pull request,
not as a standalone upstream issue.**

**What.** `test_whole_read_class_token_ceilings_partition_the_read_cap` (`tools/test_context_budget.py:1256`,
upstream `008d656`, PR #82's P0) loops over every class in `WHOLE_READ_CLASSES`
(`starter-kit/context_budget.py:83`: resident, read-mandated, read-set). For each class with two or more
token-ceilinged files, it asserts that their `max_tokens` sum to at most the 25,000-token read cap (`:1260`).
Its docstring states that rule for the Phase 0 read pair, which is read in ONE Read. A read-mandated class
holds files that are each read whole but *separately*, so the sum is not an invariant there.

**Why upstream has not seen it.** Upstream's root `.context-budget.json` declares token ceilings on two
read-set files and one resident file (checked on `upstream/main`), so no other class reaches the loop.

**How it showed here.** At resync stage M2 (`421ebf9`), the fork's root config declared 25,000 on each of
`HANDOFFS.md` and `docs/planning/BACKLOG.md` (read-mandated). That is 50,000 tokens against 25,000: a red row with
nothing wrong. It was worked around at `0e8c6ac` (operator decision) by dropping the two redundant
declarations, since the tool derives the same 25,000 per file by clamping. The fork's copy of the test stays
identical to upstream's.

**Impact: low.** The test file is canonical-only (no `bin/_manifest.py` row), so no adopter runs it. It binds
only a repository whose own config puts token ceilings on two separately-read files, and it discourages that
config.

**The change to propose.** Restrict the sum to the class that is read together (for example
`if cls != "read-set" or len(members) < 2`), or have the tool declare which classes share one Read, and keep
the presence control. Show it RED-first: a fixture config with two read-mandated files at 25,000 each fails
today and passes after, while a read-set pair summing past the cap still fails. The file is upstream-only on
the fork (`upstream-resync-2026-09-plan.md` §2.2), so where the change lands first is P12's call.

**Where it goes.** BL-57's P12 (`docs/planning/changelog-rules-contradictions-plan.md:742`), the fork's next
substantial pull request, per the batching rule in `CLAUDE.md` §Contributing upstream. Opening that PR is
its own go-ahead.

<a id="bl-63"></a>

**BL-63 — A committed-mode `bin/sync` writes more files than one commit may hold, and no distributed document
says how to commit it. Raised 2026-09-17 (S181), from BL-57 plan item (18). Operator decision the same day (picker):
for BL-57's P7–P11, one sync run is one commit; the question for every adopter goes to the upstream PR.**

**What.** `starter-kit/SAFEGUARDS.md:49` caps a commit at five files, per commit (identical on `upstream/main`).
`starter-kit/BOOTSTRAP.md:55` (*Setup with `bin/sync`*) and `:86` (*Updating an existing project*) tell an adopter to
run `bin/sync`, which copies the whole distributed corpus and does not commit. Neither says how the result is
committed, so every committed-mode sync that updates more than five files breaks the cap, or leaves the adopter to
invent a split.

**Measured.** `airqino`'s syncs `28022fe` (15 files: 14 synced plus its ledger entry) and `dfe26fd` (21). Read-only
dry runs from fork `main`: `wsfct` 14 files at `b0bf91f` (S181); `vscode_quarto_ext` 14 and `mts-system` 16 at
`b5a422b` (S180).

**Why one commit is the sound answer for a sync.** Every file is a byte-for-byte copy of a canonical blob, the dry
run lists them before anything is written, and one `git revert` undoes them all: the recoverability the cap exists
for. A split is worse, not safer. The new `SESSION_RUNNER.md` and `SAFEGUARDS.md` cite `quality_ratchet.py` and
`.quality-gates.json`, so a commit holding them without those files leaves the adopter's framework citing tools it
does not have (checked in `wsfct` at S181).

**Decided for BL-57.** `docs/planning/changelog-rules-contradictions-plan.md:198` (the decision) and `:772` (step 2):
the commit holds exactly the files the run wrote, plus its own ledger entry, and nothing else; hand edits stay in
their own commits under the cap.

**Open.** Whether the distributed `SAFEGUARDS.md` names the exception (a tool-generated copy of canonical files,
listed by a dry run, is one commit), or `BOOTSTRAP.md` says how to commit a sync, or both. Either lands at every
adopter, so it rides BL-57's P12 pull request or its own, and opening either is its own go-ahead.

---

<a id="bl-64"></a>

**BL-64 — `bin/tests.sh` Test 38's drift guard read the prose between receipts as receipt fields, and the
close-out gate run is measured one commit too early to catch what the close-out writes. Raised 2026-09-17
(S182), at Phase 0, from a red quality gate on `main`. The guard half is FIXED the same session (`4c6da50`);
the timing half is open.**

**What (fixed half).** Test 38's drift guard compares the field names of the newest receipt in `HANDOFFS.md`
against the newest record in `tools/fixtures/handoff-ledger-2-records.md`, so a frozen fixture cannot rot
unnoticed. It took the live receipt's extent as *its opening fence to the NEXT record's opening fence* — the
extent `bin/check-handoff` uses for the per-record BYTE budget, deliberately, because trailing prose costs the
ledger bytes (Test 38 assertion (5)). Field names are not bytes. Between two receipts sits the close-out's
self-assessment prose, and any line of it that wraps onto a word followed by a colon was read as a field.
`HANDOFFS.md:85` wrapped onto `applied: my report named the row.`

**Measured.** In a `--no-local` clone of `29b0feb` with HEAD asserted: `quality_ratchet: 8/10 pass · 2 fail ·
results 9ccbc3cb49b6 · manifest 3a87b16f1b31` — `tests-sh-passed` 304 against the 305 floor, `tests-sh-failed`
1 against 0. The manifest digest is the same as S181's, so no threshold moved. The dashboard reached the same
reading independently: 76/100 with one HIGH flag naming both gates.

**Fixed at `4c6da50`.** The guard now loads `bin/check-handoff` as a module and calls its `scan()` — fence-bounded
and fence-nesting aware. Two assertions keep it fixed, written RED first and run in that state: a phantom field
planted in the prose below the closing fence must not reach the comparison, and the same phantom inside the fence
must still be named. `bin/check-handoff`'s `parse_block` docstring already named this hazard — *"Only recognized
keys (REQUIRED_KEYS) are captured, so free-text prose lines never masquerade as a field."*

**Open — why it shipped, which is the part not fixed.** The guard clears itself. Only a close-out puts prose
between the newest receipt and the one below it, and only some of that prose wraps onto a colon-word: S180's did
not, S181's did. The next session's Phase 1B claim then prepends a receipt with nothing after it, and the guard
reads OK again. Verified on the guard's own logic across four commits: `OK` at `755fe0d` and `b0bf91f`,
`['applied']` at `473c83d` (S181's close-out) and `29b0feb`, `OK` again at `45bf347` (S182's claim).

So the red window runs from a close-out commit to the next claim, and **nothing in the protocol looks inside it.**
`starter-kit/SESSION_RUNNER.md` Phase 3E has every close-out cite a gate run measured *before* the close-out commit
exists — the commit that writes the receipt, the ledger entry and the learnings row is the one commit its own
citation can never cover. Phase 0 of the next session is the only reader positioned to see it, and Phase 1B erases
the evidence minutes later. S181 cited `10/10 pass` in good faith and shipped a red tree.

**Shapes, none costed yet.** (a) Have the close-out re-run the gate *after* the close-out commit and amend or
follow up with the true citation — honest, but it puts a write after the write-gate. (b) Have Phase 0 record its
own gate reading in the ledger before the claim, so the window is always measured by someone — cheap, and this
session did it by hand. (c) Accept the window and make the next Phase 0's comparison mandatory rather than
customary, which is closest to what `SESSION_RUNNER.md` Phase 0 step 6 already asks for. Canonical-only either
way: `bin/tests.sh` is not in `bin/_manifest.py`, so no adopter received the defect, but the Phase 3E timing rule
IS distributed and the same window exists at every adopter that declares gates.

---

<a id="bl-65"></a>

**BL-65 — `tools/test_context_budget.py`'s fit-gate end-to-end test assumes the r² floor is `calibrate()`'s only
refusal path, so it fails on a machine whose transcripts fit a negative slope — and it skips in every clone, which
is where the documented build-equivalent runs. Raised 2026-09-17 (S182), found while verifying an unrelated fix.
Not fixed.**

**What.** `TestFitGateEndToEnd.test_an_admitting_floor_prints_the_constant`
(`tools/test_context_budget.py:372`) sets `calibrate_min_r2` to `0.0` and asserts `calibrate()` returns `CLEAN`
and prints a bytes-per-token constant — the presence control for the test above it, which asserts that an
impossible floor suppresses the constant. The premise is that an r² floor of zero admits every fit.

It does not. `calibrate()` has a second, independent refusal: a **negative slope**. On this machine, right now:

```
opening_tokens ≈ 58,435 + -0.1773 × bytes      R² = 0.0004
no constant recommended — the slope is -0.1773 — more bytes fitting FEWER tokens is not a conversion
```

`rc = 1` (WARN), and no floor value can change that, because the refusal does not consult the floor. The test's
`setUp` screens only for the *"not enough"* path (`:355`), so this one reaches the assertion and is scored a
failure.

**Where it is visible, and where it is not.** The test's inputs are this machine's Claude Code transcripts —
`~/.claude/projects/-Users-rmsharp-Development-methodology/*.jsonl`, derived from the repo path at `:340`. A
`--no-local` clone has a different path, so the slug misses, so the test **skips**. The documented build-equivalent
(`quality_ratchet.py --run` in a clone with HEAD asserted, `HANDOFFS.md` §Citing the gate run) therefore never runs
it: the clone of `4c6da50` read `10/10 pass · 0 fail`, while `bash bin/tests.sh` in the working tree read
`312 passed, 1 failed`. Both readings are honest and they disagree, because they exercise different populations.

The test is not un-guarded: `bin/tests.sh` Test 18 checks the suite's exit status, and the failure surfaces through
the `tests-sh-failed` gate. Worth noting separately, though, is that the four unit-test gates in
`.quality-gates.json` — `dashboard-unit-tests`, `context-budget-unit-tests`, `trimmer-unit-tests`,
`ratchet-unit-tests` — all extract `Ran (\d+) tests`, the number of tests **run**, which is blind to whether any
passed. A failing unit test raises no alarm in its own gate; only the suite's colour catches it.

**Also note the test's own docstring is right about intent** (*"Skipped is honest; asserting against whatever
transcripts happen to be present would not be"*) — and this failure is exactly the case it was trying to avoid.
The skip guard was built for absence, not for data that is present and unfittable.

**Shapes, none costed.** (a) Widen the `setUp` probe to skip when `calibrate()` refuses for any reason, not just
*"not enough"* — smallest change, keeps the presence control where the data supports it. (b) Give the presence
control a synthetic fixture with a known positive slope, so it stops depending on whoever's machine it runs on.
(c) Leave it and accept a test that fails on some developer machines — which is what happens today, silently, since
the clone run never sees it. Canonical-only: `tools/test_context_budget.py` is not in `bin/_manifest.py`.

---

<a id="bl-66"></a>

**BL-66 — `README.md`'s Quick Start tells every adopter to update from the GitHub URL, a route that cannot update
any file that is behind, and reports the refusal as "local modifications" on projects that have none. Raised
2026-09-17 (S182) from an operator question. Upstream-facing; not fixed.**

**What.** `README.md:61` (Quick Start note): *"To update an existing project to the latest version, use the same
approach: 'Update methodology using https://github.com/KJ5HST/methodology'."* `bin/sync --source=github` fetches
file **contents** only — `gh api repos/KJ5HST/methodology/contents/<path>` at `bin/sync:100` — with no git history.
The acceptance rule is *matches canonical, or any version in that source's history*; a file that is merely behind
matches an older canonical version, and with no history there is nothing for it to match. So it is classified as
locally modified and held back. **The GitHub route cannot update a file that is out of date**, which is the only
reason the route is run.

**This is already documented, in the opposite direction.** `starter-kit/BOOTSTRAP.md:86`: *"Prefer `--source=local`
from a **full** methodology checkout — an unmodified file that matches an older canonical version is recognized as
upgradable and updated cleanly with no `--force`; a shallow clone or a downloaded tarball loses that git history, so
the same files look 'locally modified' and are held back."* `--source=github` is exactly that historyless case. Two
distributed documents give opposite advice for the same operation, and `README.md` is the first one an adopter reads.

**Measured on a clean-room adopter, not inferred.** A scratch `git init` project, installed with
`bin/sync --source=local` from a checkout of `upstream/main` at `008d656`, committed, never edited — an ordinary
adopter, N versions behind, zero local modifications. Both routes then targeted `6b29d3d`:

| Route | Result |
|---|---|
| `--source=github` (what `README.md:61` tells adopters to do) | **exit 2**, nine files reported as *"local modifications"*, nothing updated |
| `--source=local` from a full checkout (`BOOTSTRAP.md:86`) | **exit 0** — 10 would be written, 1 created, 13 unchanged, no errors |

Corroborated on a real project: `wsfct`, synced clean from fork `main` the same morning with a `git status` of zero
and `--source=local` reporting all 23 files `unchanged`, was told by `--source=github` that seven files *"have local
modifications"*. They do not.

**The diagnosis is the second defect.** The message asserts a cause it has not established. `bin/sync` already has
the precedent for fixing exactly this class of misreport: `fetch_all_github`'s docstring (`bin/sync:117`–`130`)
records that a file missing upstream used to be reported as an auth failure, and concludes *"A missing file is a
VERSION statement, not a failure of the caller: this checkout's manifest is ahead of the upstream repository. Say
that, name every file, and point at the source that does work."* The same reasoning was never extended to the
modification check, where the source's lack of history — not the project's contents — is what produced the verdict.

**Shapes, none costed.** (a) Fix the README to name `--source=local` from a full checkout for updates, keeping the
URL for first install where it works correctly. (b) Teach `--source=github` to compare against upstream history
(`gh api .../commits?path=` per file, or a shallow-but-deepened clone), so a behind-but-unmodified file upgrades
cleanly. (c) At minimum, make the refusal say what it actually knows — *this source carries no history, so a file
that is merely behind cannot be recognized; re-run with `--source=local` from a full checkout* — rather than
asserting local modification. (a) and (c) are small and independent; (b) is the real fix.

**Distributed, and upstream's own front page.** Both `README.md` and `bin/sync` live in the canonical repository,
and this affects every adopter following the documented instruction, not only this fork's projects. An upstream pull
request is its own go-ahead. Not recorded anywhere before this: checked `BACKLOG.md`, this file, the archive,
`CHANGELOG.md`, and upstream issues in all states.

**Plan written 2026-09-21 (S217): [`sync-github-route-plan.md`](sync-github-route-plan.md), DRAFT, eight decisions
for the operator.** Re-measured at today's heads (§1.1): an adopter installed from `008d656` and never edited, updated
toward `6b29d3d`, gets exit 0 / 10 files from a full clone and exit 2 / 9 refused from `--source=github`, in 2.2 s and
12.3 s; `bin/status --source=github` reads the same 9 as *locally modified* (`bin/status:227`). The defect is a chosen
deferral — B1 plan Decision 3, *"Defer + document"* (`b1-sync-coverage-expansion-plan.md:161`; shipped so in v2.8, issue #32
closed on it) — whose `--help` half never landed. The recommended fix (D1) makes the route a fresh clone plus the local path: measured at
3.8 s and 2.2 MB for the clone, 4.9 s end to end, exit 0 (§2.7). It reuses the history walk BL-54 fixed fork-side, so
D3 proposes one pull request for both. Nothing implemented; nothing upstream-facing before the plan's P5.

**Ratified 2026-09-21 (S218, Phase 0 picker): D1–D8 all option (a).** P1 began the same session on
`fix/sync-github-history`, branched from `upstream/main` `6b29d3d`. **P1 done at S218** (`0277396`, `5f4c3f9`, `252a4b6`):
the route clones and runs the local path in both scripts; the plan's P1 outcome has the evidence. P2 is next.

**P2 done at S219 (2026-09-22)** (`443b02f`, same branch): `bin/sync`'s refusal names a shallow source or one with no
`.git` instead of *local modifications*, and the `--source=github` hint is a pinned clone plus one `diff` per file, so
it works after the run; Test 29 red first, thirteen mutants killed, suite 188/0. The plan's P2 outcome has the evidence
and five departures. **Open, found by P2 and not in any phase:** `bin/status` from the same history-less sources still
reads a merely-behind file as *locally modified* (D5 names `bin/sync` only).

**P3 done at S220 (2026-09-22)** (`9f42c0f`, same branch): the documents say what the route now does. Four documents
that required the `gh` CLI no longer do (`README.md`, `starter-kit/BOOTSTRAP.md`, `T1_setup.md`, `T8_keeping_current.md`);
`BOOTSTRAP.md`'s *Updating an existing project* paragraph stops preferring `--source=local` and points its
shallow/tarball sentence at the refusal that now names it; its troubleshooting section gains that second cause; both
`--source` help strings say `github` clones. Prose and two help strings only — suite and ratchet unchanged from P2
(188/0, `10/10 · results 96015fdc2d45`), which is the evidence that nothing behavioural moved. The plan's P3 outcome
has the evidence and four departures, of which two matter downstream: **T8 was changed although the plan's row list
and its verification grep both omit it** (§2.2 quoted the line without its trailing `(needs gh CLI)`), and **the two
phrases the plan tells P3 to preserve are not on this branch at all** — they are #84's, so the obligation belongs to
the rebase. #84 rewrites the tail of the same one-line paragraph whose head this phase rewrites, so the predicted
conflict resolves mechanically: #84's tail, this branch's head. **P4 (vet and package) is next.**

**P4 done at S221 (2026-09-26)** (`67feb9f`, same branch — one commit, `tests-sh-passed` 139 → **188**): vetted and
packaged. **The trial merge into `upstream/main` is a fast-forward** — merge base = `upstream/main` = `6b29d3d`, and
`merge-tree --write-tree` returns the branch tip's own tree `dee697f` — so P4's two suite clauses are one measurement:
**188 passed, 0 failed, 0 SKIP** in a `--no-local` clone of `67feb9f`, `10/10 · results 2162213f5332 · manifest
24be12b693f1`. **Both cross-PR conflicts were resolved, built and run rather than predicted:** with #84, only
`starter-kit/BOOTSTRAP.md` conflicts (§2.5 also predicted `CHANGELOG.md`, which auto-merges), #84's head and this
branch's tail are each byte-identical to the shared base so the head+tail resolution is proved, and the merged tree runs
**212/0** with **both of #84's phrase pins passing** — which discharges the obligation P3's departure (b) handed to the
rebase; with #86, `.quality-gates.json` (188 vs 142, a minimum resolving upward) and `CHANGELOG.md`, and the merged tree
measures **191/0**, the floor for whoever merges second. **`upstream/main` measures 139/0**, so the old floor was exact
and the branch adds **49 assertions and removes none**; `--precommit` accepts 188 and refuses 138 as a control.
**Six adopters, twelve `--dry-run` runs:** two flip from refused to a clean update (10 → 15 written, 8 → 16 written,
every refused file in the written set), four refuse the **identical file sets** (7, 8, 8, 7) because their edits are
real. Incidentally, the old route makes 29 HTTPS calls per run at 12–15 s and had **4 of 29 time out** in one of the
twelve (exit 1, 52 s); the clone route ran 1.7–2.7 s. The PR body is drafted in
[`sync-github-route-pr-body.md`](sync-github-route-pr-body.md), 0 hits on the recognized-terms grep (scoped to the body,
since the whole-file form matches its own scaffolding), quotations verified verbatim against issue #32 and #84, and it
names no adopter project. **P5 — open the PR — is next and is its own go-ahead.**

**P5 done at S222 (2026-09-26): the pull request is OPEN —
[KJ5HST/methodology#87](https://github.com/KJ5HST/methodology/pull/87)**, head `67feb9f`, base `main`, `MERGEABLE` /
`CLEAN`. No rebase was pending: `upstream/main` is still `6b29d3d` and an ancestor of the branch, re-checked after a
fresh fetch. The suite was re-run on the tip in a `--no-local` clone — **188 passed, 0 failed**, `10/10 · results
2162213f5332 · manifest 24be12b693f1`, the same hashes P4 cited. The branch went to fork `origin` first
(`9f42c0f..67feb9f`, fast-forward checked before and `ls-remote` read back after), then the PR was opened with the
approved body sent **unchanged** from below its first standalone rule (7,306 B; the scoped recognized-terms grep
returns 0), and the read-back is byte-identical to that text once the attribution line every prior fork PR carries is
removed. **The operator decided D7's sequencing at this session's picker: open now rather than wait for #84** — 0
reviews on #84 for six days, a fast-forward merge today, and a body that already discloses both collisions with their
built-and-run resolutions. Pre-resolving was declined: it would import unmerged wording and falsify that section of
the approved body. **The stated cost:** if #84 merges first, #87 shows as conflicting until P4's 212/0 resolution is
pushed. **P6 — fork-side adoption — remains, and it waits on the merge; nothing further is owed upstream.**

---

<a id="bl-67"></a>

**BL-67 — `wsfct`'s report that BL-57's P7 is done and merged is owed a recording here, and the recording that was
written for it was reverted because it was written in the wrong place in the sequence. Raised 2026-09-17 (S184'),
operator-directed. Fork-only; not fixed.**

**What.** `wsfct`'s own Session 630 ran BL-57's P7 in that repository and its work was squash-merged there as
`66e14daa` (PR #903, 2026-09-18T00:36Z). The plan
([`changelog-rules-contradictions-plan.md`](changelog-rules-contradictions-plan.md) §P6–P11) expects a session
*here* to record each finished adopter phase, as S180 recorded P6: the status line, a P7 block carrying what the
phase found for the phases after it, and the BL-57 row. That recording is still owed.

**Why it is an item rather than work already done.** It *was* done, at `a6320ae`, and then reverted at `61eb9ab`.
The operator's reason is about sequence, not content: the report arrived after S183's Phase 3G close-out report,
and a close-out report ends the session. New information arriving after it belongs in this file, where the next
Phase 0 will read it and the operator can rank it against everything else open — not in a second session opened and
executed in the same breath.

**The material already exists and is re-appliable.** `git show a6320ae` is the full recording, and `git revert
a6320ae` re-applies it. It was verified read-only before it was written, with `wsfct`'s `git status --porcelain`
empty before and after: `bin/status ../wsfct` reads `CHANGELOG.md` `present`; the migration removed line 8 and lines
10–181, inside the block that session re-derived; `grep -c '^### '` went 75 → 71 (its 1 entry in, the block's 5
`### ` lines out); the source-tag audit went 72 → 70 (3 of the block's examples out, 1 entry in); `bin/sync
../wsfct --source=local --dry-run` exits 0 with 23 files unchanged; and `git diff 3a257097 66e14daa` is empty, so
the squash preserved the branch tree exactly. **Re-verify rather than trust it** — another repository's state is a
reading with a time on it (fork Learning #74), and it has already moved once: S183's handoff recorded the branch as
unmerged, and it was merged hours later.

**Three findings the reverted block carried, worth keeping whatever shape the recording takes.** (a) The P7 row's
block range (`CHANGELOG.md:13`–`196`) was stale before the phase ran and S630 re-derived it as `:8`–`182`; §9.8's
DONE check holds only against the re-derived range, so P8–P11 should re-derive at the claim and record the range in
the migration commit. (b) A pull-request-merging adopter can squash, and then item (18)'s *one sync run, one commit*
shape survives on the branch ref and not on the default branch — cite both. (c) The phase migrates `CHANGELOG.md`
and leaves the `HANDOFFS.md` seed, which `bin/status` then reports as *present (stale format)*. Measured across all
six adopters: `airqino` both `present`; `wsfct` `CHANGELOG.md` `present` and `HANDOFFS.md` stale;
`vscode_quarto_ext` and `mts-system` both stale; `nprcgenekeepr` `CHANGELOG.md` stale, `HANDOFFS.md` `present`;
`model_project_constructor` `CHANGELOG.md` stale, `HANDOFFS.md` absent. BL-56 put the other projects' *(stale
format)* verdicts explicitly outside its scope, and this plan's DONE list checks `CHANGELOG.md` only, so **no item
owns the `HANDOFFS.md` seed today** — whether P8–P11 carry it is the operator's call.

**Fork-only.** The plan, this backlog and `docs/FORK_LEARNINGS.md` are not distributed; no adopter is affected by
the recording either way.

**Closed at S185 (2026-09-17): recorded at `313459c`, by re-verifying rather than re-applying `a6320ae`.** The operator
chose this item after S185's Phase 0 (picker). Every DONE check was re-run from `wsfct`'s git objects, its working tree
clean before and after, and all of them held. One citation did not: `a6320ae` named
`origin/chore/s630-methodology-bl57-p7` as where the six commits survive, and `wsfct` deletes a branch when its PR
merges, so GitHub answers *Branch not found*. The commits are at `refs/pull/903/head` (`3a257097`), and plan item (20)
now says to cite that ref. Findings (a)–(c) above are plan items (19)–(21). Item (19) is stronger than (a) was: by
S630's own receipt, the row's 13–196 would have deleted three archive-pointer blocks. S630 also reported that
`wsfct`'s three shard proofs fail. They were re-run at S185, and all three were generated by trimmer v1.1.2 and fail
identically before and after P7. That is BL-36's class, noted in the P7 block, and it gets no new item. **Still
open, and not closed by this:** item (c)/(21), the `HANDOFFS.md` seed that no item owns, which is the operator's call.

---

<a id="bl-68"></a>

**BL-68 — Investigate the penalty the dashboard imposes for a large file when the large file is one of the
framework's own `methodology_*.py` tools (and their tests). Raised 2026-09-17 (S189) at the operator's request for
`methodology_dashboard.py`, widened the same session to every `methodology_*.py`. Not investigated yet.**

**The check.** `starter-kit/methodology_dashboard.py:3376`–`3389` (fork `main`; `upstream/main` carries the same
*Layer 7* text) raises a **medium** risk, *"Large files detected (<path>: N lines)"*, for the first file in the top-ten
`largest_files` list with more than 2,000 lines, a source extension, and no `vendor` flag. A risk subtracts no
points: the score is `score_health(metrics)` (`:3641`), computed apart from `assess_risks` (`:3642`), and the risks
feed only the project's risk level (`worst_risk`, `:3557`), which the dashboard prints beside the score.

**What is already exempt, and what is not.** *Layer 7* (`:3380`) exempts a copy the framework installed at an
adopter's root, recognized by its version line or signature (`_FRAMEWORK_INSTALLED_CONTENT`, `:764`–`:773`:
`methodology_dashboard.py`, `methodology_trim.py`, `context_budget.py`, `quality_ratchet.py`), because it was firing on 4 of 10 real repositories: *"we put our scanner in their repo, then flagged it
as their problem."* The same comment keeps the penalty in the canonical repository on purpose: it *"still pays for
the copies it authors (`tools/`, `starter-kit/`)"*.

**Measured here at S189 (2026-09-17).** This repository reads 76/100, **medium** risk, and `dashboard.html` flags
*"Large files detected (tools/test_methodology_dashboard.py: 5,867 lines)"*: the dashboard's own test file. The
dashboard itself is 4,729 lines in each of its two copies, so it trips the same check as soon as the test file is not
first in the list. **Every `methodology_*.py` here is over the 2,000-line threshold, and so are both their test
files:** `tools/test_methodology_dashboard.py` 5,867, `starter-kit/methodology_dashboard.py` and
`tools/methodology_dashboard.py` 4,729 each, `tools/test_methodology_trim.py` 2,291, `starter-kit/methodology_trim.py`
2,181 (`wc -l $(git ls-files '*methodology_*.py')`). The trimmer at an adopter's root is 2,181 lines too, so its
exemption matters there as much as the dashboard's. Fork Learning #27 records a *"Large files detected"* risk shown at every Phase 0 and read by no
one for 15+ sessions, which is the Degradation table's *"same finding for several consecutive sessions"* sign.

**To investigate:**
1. **What the penalty is, exactly.** The risk flag and the project's risk level, as above. Does `score_health`
   also count file size or lines of code anywhere in its dimensions? Read it; don't infer it from the flag.
2. **Whether it holds for every adopter copy.** Run the dashboard on the six adopters and check that *Layer 7* exempts
   each installed copy of **both** tools: one that is locally modified (`nprcgenekeepr`'s trimmer carries a 49-line local
   extension), one installed by hand, and one in an ignore-mode install. The trimmer has no fallback signature
   (`:767`–`:769`), so a copy that lost its `TRIM_VERSION` line would be recognized by nothing and penalized.
3. **Whether the canonical repository should pay for its own tools.** Each is one stdlib-only script by design,
   copied whole to adopter roots, so its size is not the smell the check looks for. The same question applies to the
   test files, one of which trips it today.
4. **Remedies, not chosen:** exempt the framework's own tool files and their tests in the canonical repository; keep
   the penalty but label it as the framework's own; split the file; or leave it as is, with the reason recorded. An
   exemption edits a distributed file, so it is upstream-facing and its pull request is its own go-ahead.

---

<a id="bl-69"></a>

**BL-69 — Delete the branches whose work is finished: 10 local and 11 on `origin`. Raised 2026-09-18 (S189), after
close-out, from the operator's question about the dashboard's *"Multiple branches (31)"*. Decided by the operator
(picker). ✅ DONE 2026-09-29 (S234) — see [`bl69-branch-deletion-inventory.md`](bl69-branch-deletion-inventory.md)
for the re-derivation this body's own *How, when it runs* paragraph required, and
[`BACKLOG-COMPLETED.md`](BACKLOG-COMPLETED.md) for the outcome row. Everything below is the S189 measurement,
left unedited: all 21 shas were still exact 45 sessions later, and the only thing that had gone stale was the
`git branch -a` forecast, because four fork-side pull requests opened in between.**

**What the 31 are.** `methodology_dashboard.py` counts `git branch -a`: 13 local branches plus 18 remote-tracking refs,
none stale (`git remote prune --dry-run` lists nothing). Five are `main`, `origin/main`, `upstream/main` and the two
`HEAD` aliases; two are the maintainer's (`upstream/read-set-budgets`, #80 merged; `upstream/docs/parallel-sessions-plan`,
#83 open); `bl57/changelog-rules`, local and on `origin`, is PR #84's head.

**Decided (operator, picker, S189):** delete the merged ones locally and on `origin`, and the two settled unmerged ones;
keep `docs/issue75-plan-surface-upstream` (BL-70). Measured at S189, read-only:
- **Merged in substance.** The five `fix/*` (PRs #68–#72): each local copy is a stale pre-rebase draft, and every
  commit it holds beyond its `origin` copy has a same-subject commit on that branch and in `upstream/main` (for
  `fix/handoffs-receipt-spec-upstream`, the changed lines were compared: identical). `origin/pr1`–`pr4` (#76–#79),
  `origin/docs/learning-13-handoff-predictions` (#63) and local `pr80/f1`–`f3` are ancestors of `upstream/main`.
- **Settled, unmerged.** `docs/bl-10-dangling-learning-citations`: PR #64 closed unmerged, BL-10 closed because the
  defect was fixed another way, and its `bin/check-citations` exists on neither `main`; its commits also survive
  upstream as PR #64's head. `port/framework-learnings-extraction` (local): frozen 2026-09-08 as redundant with #76.
- **The refs and shas at S189:** local `fix/bl31-context-budget-dashboard-exclusion` `9845b4d`, `fix/caveman-length-citation-upstream` `f1dd996`, `fix/dashboard-r-quarto-rmarkdown-extensions` `6380139`, `fix/doc-only-thresholds-upstream` `b52c1a9`, `fix/handoffs-receipt-spec-upstream` `311c554`, `pr80/f1-learnings-1-13` `d4e1570`, `pr80/f2-installed-source-guard` `3774076`, `pr80/f3-read-set-token-ceilings` `aa36fd8`, `docs/bl-10-dangling-learning-citations` `268f1e5`, `port/framework-learnings-extraction` `7d5b186`; origin `fix/bl31-context-budget-dashboard-exclusion` `b2ef20a`, `fix/caveman-length-citation-upstream` `b4ceb73`, `fix/dashboard-r-quarto-rmarkdown-extensions` `c4fd879`, `fix/doc-only-thresholds-upstream` `86adc6c`, `fix/handoffs-receipt-spec-upstream` `dc75cf6`, `pr1/framework-learnings-extraction` `5b92b2f`, `pr2/ledger-trimmer` `56997af`, `pr3/apparatus-extraction` `2c30d0f`, `pr4/context-budget-gate` `cf15489`, `docs/learning-13-handoff-predictions` `73b72c0`, `docs/bl-10-dangling-learning-citations` `268f1e5`.

**How, when it runs.** Re-derive every claim above first; branches move. Local `fix/*`, `bl-10` and `port/*` need
`git branch -D` (they are not ancestors of `main`); `pr80/*` take `-d`. Delete on `origin` only at the recorded sha,
`git push --force-with-lease=refs/heads/<b>:<sha> origin :refs/heads/<b>`, then `git fetch --prune origin` and record the
list in the ledger. After it, `git branch -a` still reads about 10, so the signal still fires: that is BL-71.

---

<a id="bl-70"></a>

**BL-70 — Upstream's runner lacks the plan-surface rule from issue #75, which the maintainer closed silently.
Raised 2026-09-18 (S189), after close-out. Operator (picker): a backlog item, keep the unsent branch. Not decided
beyond that.**

The maintainer filed [issue #75](https://github.com/KJ5HST/methodology/issues/75). The fork commented on 2026-08-16,
ending *"I won't send anything unasked"*; prepared the PR on 2026-08-24 (branch `docs/issue75-plan-surface-upstream`,
`60246e7`, local only, never pushed); and verified it ready on 2026-09-01
([`issue75-pr-readiness-2026-09-01.md`](issue75-pr-readiness-2026-09-01.md)). KJ5HST closed the issue on 2026-09-02 with
no comment and no commit. Fork `main`'s runner carries the rule (§Planning Sessions: each phase names its **surface**);
`upstream/main`'s does not, so adopters syncing from upstream never get it. Nothing in this repository records the
closure or a decision about it before now. The branch is based on `512c2ed`, now far behind `upstream/main`.
**Open:** ask the maintainer on #75 whether he wants it (an outward action, its own go-ahead), fold it into a later
PR, or record it as declined and delete the branch.

---

<a id="bl-71"></a>

**BL-71 — The dashboard's *"Multiple branches"* signal counts `git branch -a`, so a fork can never clear it.
Raised 2026-09-18 (S189), after close-out. Operator (picker): add it. Not investigated.**

`starter-kit/methodology_dashboard.py:1522`–`1523` counts every line of `git branch -a`, and `:3396`–`3397` raises a low
risk above 5. That count includes the two `HEAD` aliases, all three `main` refs, the upstream's own branches (which a fork
always carries), and an open PR's head. After BL-69 this repository still reads about 10. A count of local branches not
merged into `main`, or one excluding remote-tracking refs and aliases, would say what the message claims (*"may indicate
incomplete merges"*). A fix edits a distributed file, so its upstream PR is its own go-ahead; same family as BL-68.

<a id="bl-72"></a>

**BL-72 — `bin/check-handoff` skips the newest receipt in any `HANDOFFS.md` that carries the seed's size section, and
still reports OK. Raised 2026-09-18 (S191), from BL-57's P8 report; reproduced here. Operator (picker): fix before P9.**

The seed's `## Size, and when to archive` section (`starter-kit/HANDOFFS.md:89`, on `upstream/main` and fork `main`
alike) holds a ```` ```sh ```` code block. `scan()` (`bin/check-handoff:254`–`:290`) recognises two openers only: a bare
run of backticks (a wrapper) and ```` ```handoff ````. A fence with any other info string is read as prose, so the
block's closing ```` ``` ```` is taken as a bare wrapper *opener*, and the scanner skips to the next bare fence of three or
more backticks: the closing fence of the first receipt. That receipt is never parsed. The checker then validates the
second receipt as the newest and exits 0; `--all` counts one fewer.

**Reproduced at S191.** Two fixtures built from this repository's two receipts: without the section, *"all 1 older
receipt(s)"*; with it above them, *"all 0 older receipt(s)"*, and `--all` reads 1 receipt, both OK. On the real files,
`scan()`'s first block is the second receipt in `vscode_quarto_ext` at `57750bb2` (S264 skipped; line 94 unread, 109
read), `airqino` (S19, 158 unread) and `nprcgenekeepr` (S714, 146 unread), the last two through an older copy of the same
section; `mts-system` reads its newest (line 77) until BL-57's P9 adds the section. **Not affected:** the distributed
`methodology_trim.py`, which counts all 17 records in `vscode_quarto_ext`, S264 among them; and this repository's own
gates, since its `HANDOFFS.md` has no such block. Test 38's drift guard calls this `scan()` (`4c6da50`), so it inherits
the defect on any ledger that has one.

**Fix shape (not built):** CommonMark's rule, which the scanner's docstring already cites for wrappers: an opening fence
is three or more backticks followed by an optional info string, and it closes only on a bare run at least as long. So a
non-`handoff` fence is skipped to its closer, as a wrapper is. RED first on the two fixtures above, plus an
`sh` block *inside* a receipt's prose tail and one inside a four-backtick wrapper. The checker is
canonical-only, so no adopter receives it (adopters may copy it, `starter-kit/SAFEGUARDS.md` §Close-Out Completeness
Hook); the fix still goes upstream, where the seed carries the same block: inside PR #84 (whose route puts the section
into adopters' files) or as its own PR, decided in the fix session, its own go-ahead.

**Closed at S192 (2026-09-18): fixed as shaped above, on `bl57/changelog-rules` (`77afc12`) so it rides PR #84 (the
operator's choice, picker, over its own PR or fork `main` only), and merged into fork `main` as `ea1a057`.** Beyond the
shape: an info string may not contain a backtick, so a prose line that starts with inline code quoting a fence opens
nothing; the skipped block's lines stay visible to the orphan check, so a receipt under a misspelled tag is reported at
its own lines; an unclosed one is a finding, like an unclosed wrapper. A `handoff`-tagged fence takes the old paths
unchanged. Ten assertions in `bin/tests.sh` Test 22 (six failed on the unfixed checker); six mutants of the fix each
fail one or more. Re-read against the three adopters, read-only: the first block `scan()` returns moved from S18 to S19
in `airqino`, S714 to S715 in `nprcgenekeepr` (which has moved on since S191) and S263 to S264 in `vscode_quarto_ext`;
`mts-system` is unchanged. Found while verifying, and filed apart: BL-73.

<a id="bl-73"></a>

**BL-73 — `bin/check-handoff` reads a second `handoff` opener inside an open receipt as content, so a receipt begun
twice reads as one block, and `--all` reports it only when the key order breaks. Raised 2026-09-18 (S192), while
verifying BL-72 on `mts-system`. Not fixed.**

**What.** `scan()`'s receipt loop (`bin/check-handoff:289`–`:306` on fork `main` since `ea1a057`) collects every line up
to the first bare fence as the receipt's content, including a line that is itself a `handoff` opener. `mts-system`'s
`HANDOFFS.md` (read at `710a0f7`, the file last changed 2026-09-15) holds three instances of one shape: an opener and a
`session:` line (at `:320` a `date:` line too), a blank line, then a second opener carrying the whole receipt. They are
`:216`/`:219` (`S131`), `:320`/`:323` (`S126`) and `:671`/`:674` (`S106`); each reads as one block. `--all` reports `:216`
and `:671` only through `validate_ledger`'s key-order rule (*"first two keys must be `session` then `date` (got session,
session)"*). `:320` passes, because its `date:` comes before the second opener. BL-57's P9 row named only `:216`.

**Fix shape (not built).** A `handoff` opener inside an open receipt is a structural finding in `scan()` (*"a receipt
opened at line N is opened again at line M before it closes"*), so `--all` reports every instance whatever the key
order. RED first, on the three `mts-system` shapes as fixtures. The checker is canonical-only; its upstream route is its
own go-ahead. `mts-system`'s ledger is that project's: repairing it belongs to P9 or to that project, not to this item.

<a id="bl-74"></a>

**BL-74 — Keep `README.md` from going stale: the canonical one, and the copies adopters carry at
`docs/methodology/README.md`, which `bin/sync` never updates. Raised 2026-09-19 (S195), on the operator's request. Not
investigated past the measurements below.**

**The request.** The operator, at S195: *"add to backlog to ensure methodology/README.md is not stale."* That path fits
two files, so both were measured, read-only, against fork `main` `00893e0`, whose first-parent history holds 63
versions of `README.md` (last changed 2026-09-16, `fd611a65`).

**The adopters' copies.** `bin/_manifest.py` does not distribute `README.md`, so a copy an adopter took at bootstrap is
never refreshed by `bin/sync`, and `bin/status` never lists it. Five directories under `~/Development` carry
`docs/methodology/README.md`: `model_project_constructor` holds the 2026-05-25 version (`d7fcd6ab`), 39 README commits
behind; `airqino` 2026-06-22 (`90bad48e`), 31 behind; `nprcgenekeepr` 2026-07-08 (`d1396420`), 24 behind;
`dalia_martinez_funeral` 2026-07-08 (`c7f10b42`), 23 behind; `feedback-loop-comparison` matches no version of the file on
any ref (edited there, or from history the fork no longer holds: plan item (32)). No other directory there has one.
`model_project_constructor`'s `NOTICE` counts its copy among the methodology material, so the copy is tracked there on
purpose.

**The canonical `README.md`.** Spot-checked, not audited: `:241`'s *"28 known failure modes"* matches the runner, and
`:528`'s *"27"* sits inside the v3.1 entry, true when written. Known stale: the fork-only cost section (`:383`, `:398`)
still describes S42's 2026-08-04 measurements and a 2,000-line cap, recorded as found-not-fixed at
`changelog-rules-contradictions-plan.md` item (15) (`:185`). Fork `main`'s `README.md` differs from `upstream/main`'s by
168 lines added and 5 removed, most of them that section.

**Shapes (none chosen).** (1) Distribute it: add `README.md` → `docs/methodology/README.md` to `bin/_manifest.py`, so
`bin/sync` keeps copies current and `bin/status` reports them. That edits a distributed file, so it is an upstream PR
and its own go-ahead, and the fork-only section would ship unless it moves out first. (2) Stop carrying copies: each
adopter drops its copy for a link to the canonical file; each adopter's call. (3) A check on the canonical file itself:
its counts and file lists against the runner and the manifest. By the runner's Phase 3C rule, a mechanical invariant is
a gate, not a row. (4) Rewrite the stale section, item (15); fork-only. The design session starts by settling which of
the two files the request meant, or both.

<a id="bl-75"></a>

**BL-75 — `context_budget.py` has no `--status` command, and an unknown argument is silently ignored, so every
*"`context_budget.py --status`"* this repository has ever cited ran the default measurement. Raised 2026-09-19 (S195),
from BL-57's P11 report (plan item (35)). Not fixed.**

**What.** `python3 starter-kit/context_budget.py --help` lists the default run, `install-hook`, `--precommit`,
`--calibrate`, `--selftest` and `--json`. There is no `--status`. Measured here: `python3 starter-kit/context_budget.py
--zzz-nonsense` exits 2, performs the default measurement and appends a row to the tracked
`.context-budget-history.jsonl` — so the argument is not rejected, and the writing side effect happens either way.
`model_project_constructor`'s Session 259 found it while following S195's launch prompt, which cited the flag twice.

**Where the string is.** This repo's `CLAUDE.md:81` (*"reported by `--status`"*), scores of `CHANGELOG.md` entries and
archived receipts, both adopter launch prompts, and `docs/planning/pr82-comment.md:131` and `pr82-review.md:155`, which
propose `python3 starter-kit/context_budget.py --status` to the maintainer as a declared gate command. **No declared
gate runs it today:** `.quality-gates.json:37` runs `tools/test_context_budget.py`.

**What is and is not wrong.** The readings those sessions reported are sound — the default run measures and prints the
same ledger — so no number needs revisiting. What is wrong is the citation, the advice in a PR comment, and the premise
that a gate could be declared on that string: declared, it would measure the default run and append a tracked row on
every invocation.

**Shapes (none chosen).** (1) Add `--status` as an explicit alias of the default run — smallest, makes every existing
citation true, distributed, so an upstream PR and its own go-ahead. (2) Reject unknown arguments (exit 3, the tool's own
usage code) and correct the live citations — honest, but a bare `--status` in an adopter's habit then fails. (3) Correct
the citations only. Whichever is chosen, the PR-comment text is outward-facing and already sent; correcting it there is
its own go-ahead.

**Observed a second time, 2026-09-20 (S198), in this repository rather than in an adopter's.** Phase 0 ran
`python3 starter-kit/context_budget.py --status` from this repo's own `CLAUDE.md:81` citation. The argument was
silently ignored, the default measurement ran, and a row was appended to the tracked
`.context-budget-history.jsonl` — during a phase the runner declares read-only apart from the reconcile backfill. The
row was reverted (`git checkout --`) and the reading itself was sound, as this item already says. Recorded as
evidence that the wrong citation keeps being followed by sessions reading the live file; nothing above is edited.

**THE SECOND HALF OF THIS ITEM'S SENTENCE IS ITSELF IMPRECISE — MEASURED S202 (2026-09-20), nothing above
edited.** *"The default run appends a tracked history row"* is true only when a measured size **changed**:
`append_history` (`starter-kit/context_budget.py:506`) returns without writing when the new snapshot's `files`
equals the previous row's, precisely so a tracked file does not put a diff in every commit. S202 ran the tool
**three** times and `.context-budget-history.jsonl` gained **one** row. This narrows the item rather than
enlarging it: a Phase 0 run on an unchanged tree writes nothing at all, so the read-only concern above applies
to the first run after a change, not to every run.

**PLANNED AND DECIDED 2026-09-21 (S209), together with BL-80, as ONE upstream PR:**
[`context-budget-status-plan.md`](context-budget-status-plan.md). The operator chose, at S209's decision picker, a
**write-free `--status`** (the default run minus the history append: same ledger, same exit code; a fourth shape,
not among the three above) and **refusing unknown arguments with exit 3**, plus `VERSION` 1.3.0. Two findings
reshaped it:
- The maintainer's own sessions cite `--status` (upstream receipts S19–S23).
- His PR #82 reply names the history write as what blocks a context-budget gate
  ([#issuecomment-5701463025](https://github.com/KJ5HST/methodology/pull/82#issuecomment-5701463025), point 6).

A second non-existent flag is in use: `wsfct` cites `--check`, once as a live instruction. **Next: the plan's P1,
one session.** Nothing above is edited.

**P1 BUILT 2026-09-21 (S210), not upstream:** commit `e859196` on the **local** branch `fix/context-budget-status`
(from `upstream/main` `6b29d3d`; not pushed). `--status` is the default run without its history append,
an unknown argument exits 3 before the tree is read, and `VERSION` is 1.3.0. Verified in a fresh `--no-local` clone:
126 unit tests OK, `bin/tests.sh` 141 / 0, and upstream's ratchet 10/10. The plan's claim that the three existing
`--force` guards would catch `--force` in the accepted list was false for a list in `main()`, so the list is now
module-level, under the selftest's check. The details are in the plan's *P1 outcome* (§5). **This item stays open
until the PR merges.** Next: P2 (BL-80), then P3 to vet, then P4 to open. Nothing above is edited.

**P3 DONE 2026-09-21 (S212), and AMENDED by its review, not upstream:** `d4dbc26` on the local branch tightens
upstream's two floors (141, 129; not pushed). On `d4dbc26`, trial merges against #83, #84 and #85 were each run
through upstream's ratchet on the merge result, and all passed. The PR body was drafted and frozen (`e4ad63d`). **The
operator did not approve the body: it named problems without fixes.** The review decided plan §3 **D6**: each
refused argument's message answers what its user most likely meant. That is inferred from the flags actually typed
(only `--status` and `--check`) and from what the sibling tools mean by the same flags. `--check` is accepted as a
second name for `--status`, which makes one adopter's live instruction work as written. **Next: the plan's P2b (D6),
then P2c (D7, BL-80), then P3′, then P4.** This item stays open until the PR merges. Nothing above is edited.

**P2b BUILT 2026-09-21 (S213), not upstream:** `612570b` on the local branch (not pushed). `--check` is accepted
and is the `--status` run. Every other refused argument gets its own line with a hint: `--force` is pointed at
`.context-budget.json`; `--dry-run` is offered `--status`; `--run` and `--write` are told to run with no argument;
a misspelling is offered the nearest accepted argument (`difflib`, 0.75); anything else gets nothing. 7 new tests,
6 of them red on the old tool; 5 mutants killed. A fresh clone at `612570b` gives 136 unit tests OK, `bin/tests.sh`
142 / 0 and upstream's ratchet 10/10. The details are in the plan's *P2b outcome* (§5). **Next: P2c (D7, BL-80),
then P3′, then P4.** This item stays open until the PR merges. Nothing above is edited.

**After S213's close-out, the operator combined P2c and P3′ into one session** (*"add combining P2c and P3' into one
session"*). The plan's block just above §5 P2c sets the rules. P2c comes completely first. P3′ starts only if P2c's
fresh-clone verification is green, and the two keep separate commits. The session ends on the operator's review of
the rewritten body, and P4 stays its own session. **Next: P2c + P3′, one session.** Nothing above is edited.

**P2c + P3′ DONE 2026-09-21 (S214), not upstream:** P2c is `2f73733` on the local branch (a check may raise a row's
status, never lower it; BL-80's edge). P3′ tightened upstream's two floors again in `c1167ae` (142 and 140), merged
the tip for real with #84, #85 and #83 (every merge result green under the ratchet), and rewrote the PR body from
the reviewed draft, every figure re-measured. **The operator approved the body as written.** Nothing is pushed or
posted. Details: the plan's *P2c outcome* and *P3′ outcome* (§5). **Next: P4, push the branch to fork `origin` and
open the PR with the approved text, its own session and go-ahead.** This item stays open until the PR merges.
Nothing above is edited.

**P4 DONE 2026-09-21 (S215): opened as [#86](https://github.com/KJ5HST/methodology/pull/86).** The branch was pushed
to fork `origin`, and the approved title and body were posted unchanged. Both heads were unchanged since S214
(`upstream/main` `6b29d3d`, branch `c1167ae`), checked at Phase 0 and again right before the push. Read back: head
`c1167ae`, 6 commits, +631 / −11, body and title equal to the file, `mergeable_state: clean`. Details: the plan's
*P4 outcome* (§5). **Next: the maintainer's review; then P5 (fork-side adoption).** This item stays open until the
PR merges. Nothing above is edited.

<a id="bl-76"></a>

**BL-76 — `.git/REBASE_HEAD` disarms `.githooks/pre-commit` for the life of a clone, so both gates it
chains stop running. Found 2026-09-19 (S197).**

**✅ CLOSED 2026-09-20 (S198) by shape (1), chosen from the three below on measured grounds rather than on
size.** Everything below is the item as it stood; the closure note is at its end.

The hook skips replayed commits by exiting 0 if any of `MERGE_HEAD`, `REBASE_HEAD`, `CHERRY_PICK_HEAD`,
`rebase-merge` or `rebase-apply` exists under the git dir (`.githooks/pre-commit:24`). Git **removes**
`MERGE_HEAD`, `CHERRY_PICK_HEAD` and the `rebase-merge` / `rebase-apply` directories when the operation
ends — but it **leaves `REBASE_HEAD` behind after a rebase completes.** So a single rebase, ever, disarms
the hook permanently in that clone. The marker loop runs **before** both gates the hook chains, so the
casualty is not only the FM #27 ledger gate but `quality_ratchet.py --precommit`, whose whole job is to
refuse a loosened threshold.

**Measured here, not inferred.** `.git/REBASE_HEAD` was dated **2026-08-11 15:14**, pointing at
`d56b983`, a commit not in this history — a dropped one from that rebase. On this clone's first-parent
line, **69** commits since that timestamp changed tracked content without co-staging `CHANGELOG.md`:
each would have been refused, or needed `--no-verify`. The count is the hook's exposure, **not** a count
of unrecorded actions — that question belongs to Phase 0 reconcile, which has reported clean every
session, and which caught this session's own ungated commit (`9344c3e`, half a fold) one commit later.
**The fast path was off for five weeks and the guarantee held**, which is the division of labour
`SAFEGUARDS.md` claims for the pair; it is the first time this repo has measured it.

**Scope.** `.githooks/pre-commit` is **canonical-only** (BL-6 item 3, deliberately not distributed), so
no adopter is affected — but `upstream/main` carries the same hook text, so a fix is an upstream change
and **its own go-ahead**. The marker was removed in this clone (backed up first), which **re-arms the
gate and is not the fix**; a control commit confirmed the refusal fires again.

**Shapes (none chosen).** (1) Drop `REBASE_HEAD` from the list — the `rebase-merge` / `rebase-apply`
directories are the real in-progress indicators, and `git rebase` creates one of them for every rebase
type. (2) Test only for the directories and `MERGE_HEAD` / `CHERRY_PICK_HEAD`. (3) Keep the list but
require the marker to be *newer than the index*, which is the general form and the most fragile. Any of
them needs a RED-first test; `.githooks/commit-msg --selftest` is the precedent for a hook that tests
itself, and `.quality-gates.json` already runs that selftest as a gate.

**Closure (S198, 2026-09-20).** **Shape (1)**, and the choice was made from a measurement rather than from
which edit looked smallest. Every git operation in the list was run to completion on git 2.50.1 and its
markers observed at each stage:

| operation | markers while in progress | survives completion |
|---|---|---|
| rebase, no conflict | (never stops) | — |
| rebase stopped by a conflict | `REBASE_HEAD` + `rebase-merge` | **`REBASE_HEAD`** |
| `rebase --apply`, conflict | `REBASE_HEAD` + `rebase-apply` | — (abort clears) |
| `rebase -i` parked at `edit` | `REBASE_HEAD` + `rebase-merge` | **`REBASE_HEAD`** |
| merge, conflict | `MERGE_HEAD` | — |
| cherry-pick, conflict | `CHERRY_PICK_HEAD` | — |
| `git am`, conflict | `rebase-apply` | — |

Two facts settle it. `REBASE_HEAD` is the **only** marker that leaks — the other four are removed when
their operation ends or is aborted, so none of them needs the same treatment. And it is **redundant**:
every rebase in-progress state carries a *directory* alongside it, so dropping it costs no in-progress
coverage. That makes shape (3)'s newer-than-the-index comparison unnecessary as well as fragile, and shape
(2) the same marker set as (1) by another description. A third measured fact explains the five weeks: a
**clean** rebase leaks nothing, so only a rebase that *stopped* arms the trap.

**What shipped.** `REBASE_HEAD` dropped from the marker loop, with the measurement in a comment beside it;
a **`--selftest`** on the `.githooks/commit-msg --selftest` precedent (10 checks); the gate
`pre-commit-selftest` in `.quality-gates.json`; and `bin/tests.sh` **Test 43** (10 assertions), which reads
the marker names off the `for marker in` line rather than off the file — the fix's own comment names
`REBASE_HEAD` a dozen times, so a bare grep would report the bug cured while it stood.

**Proof.** RED-first: the selftest was written against the **unfixed** hook and went red on exactly one of
its ten assertions, the other nine green, so it isolates the defect instead of being vacuously red; 0 red
after. Mutation: **10 mutants, 10 killed** — restoring `REBASE_HEAD`; dropping each of the four remaining
markers; `-e` narrowed to `-f`; deleting the loop; short-circuiting each of the two gates; and breaking the
fixture builder, which the selftest's own fixture assertion catches (a probe run against a repo that failed
to build answers about nothing, and would do it in green).
End-to-end against real git, not planted files: a real conflicted rebase was completed, the leaked
`REBASE_HEAD` confirmed, and a real `git commit` without a ledger line **refused** (exit 1); co-staging the
ledger passed (exit 0); and committing *during* a genuine in-progress rebase was still **skipped** (exit 0).

**Not done, deliberately, at S198.** `upstream/main` carries the same hook text and the same defect. The hook is
canonical-only (BL-6 item 3), so **no adopter is affected** and the upstream fix is **its own go-ahead** —
it did not ride that session.

**S199 (2026-09-20): SENT — [PR #85](https://github.com/KJ5HST/methodology/pull/85), OPEN, MERGEABLE, head
`e2501c5`, 3 files, +131/−1.** Operator go-ahead in the Phase 0 picker, over this session's recommendation to
hold it until PR #84 moves. **Re-derived against `upstream/main`, not cherry-picked:** upstream's hook differs
from the fork's pre-fix text in two words of the error message, and upstream has **no Test 43 and no
`bin/tests.sh` coverage of a hook selftest at all** — its precedent is the *gate*, `commit-msg-selftest`, so the
PR adds `pre-commit-selftest` beside it and leaves `bin/tests.sh` untouched. Measured on upstream's tree in a
`--no-local` clone with HEAD asserted by sha: before `6b29d3d` **139 passed / 0 failed**, gates `10/10 · results
6542e640a956` — **the same `results` hash upstream's own newest receipt cites**; after, **139 / 0 unchanged**,
gates `11/11 · results acddacb93988 · manifest ec617cec62ed`. RED-first 1-of-10 red before and 0 after, **10
mutants 10 killed**, and the end-to-end control run on upstream's text: the unfixed hook lets the unledgered
commit through (exit 0) in the identical scenario where the fixed one refuses it. One scope correction the fork
row did not make: `.githooks/` is not in `bin/_manifest.py`, but the **distributed** `SAFEGUARDS.md` calls this
file the canonical reference implementation and tells adopters to enable it, so an adopter who followed that
instruction copied the defect. **Open until the PR is reviewed.**

<a id="bl-77"></a>

**BL-77 — Phase 0 reconciles the ledger but never checks that the gates protecting it are armed in this
clone. Raised 2026-09-20 (S198), from BL-76's closure. Not fixed.**

**What.** Phase 0 step 6 verifies the *record* thoroughly — both frontiers against `git log`, pending stubs,
and the newest receipt's `quality_ratchet` citation. Nothing verifies that the mechanism guarding that
record is switched on. `core.hooksPath` is **per-clone** and opt-in (`BOOTSTRAP.md` Step 10), so a correct
hook in a correct `.githooks/` does nothing at all in a clone where it was never enabled, and every gate
still reads green: the hook fails **open**, so its failure mode is silence.

**Why it is not already covered.** S198's new `pre-commit-selftest` gate tests the hook's *logic*; it says
nothing about whether that hook is *wired in* here. The two are independent, and BL-76 was the second of
the pair: the hook was enabled and correct-looking, and still ran nothing for five weeks. It was found by
luck — S197 went looking only because one of its own commits landed ungated (its self-assessment says so).

**Scope.** Canonical-only in its current form, since `.githooks/` is not distributed. The general shape —
*a project's Phase 0 should confirm its own gates fire* — is not, and BL-58 is the adjacent distributed
question.

**Shapes (none chosen, none measured).** (1) A Phase 0 read-only line reporting `git config core.hooksPath`
— cheapest, but the runner's own Degradation Detection table says a signal nothing gates on is not the
remedy. (2) A `bin/tests.sh` assertion — but the suite runs in clones where an unset `core.hooksPath` is
legitimate, so it would be wrong exactly where it ran. (3) Have the hook record that it fired, and have
Phase 0 read that trace against the commits in the span it is already reconciling. Each needs its own
RED-first proof; none has been costed.

<a id="bl-78"></a>

**BL-78 — `starter-kit/SAFEGUARDS.md` has been over its declared no-growth pin since 2026-09-14, and
nothing in the commit path measures it. Raised 2026-09-20 (S200), at Phase 0. Not fixed.**

**What.** `.context-budget.json` gives `starter-kit/SAFEGUARDS.md` a `max_bytes` of **15,386 B** and says
in its own `_` note that this **is the file's current size** — *"a deliberate no-growth pin rather than a
measurement dressed as a budget"*, with *"at exactly 15,386 B the file is AT its ceiling, not over: `new >
ceil` is strict, so today's content passes and the next byte does not."* The file is **17,129 B — 1,743 B
over.** Measured back through its history, it passed the pin at `ad7bd37` (2026-09-14, 16,353 B) and grew
in three further commits: `628d218` (16,765 B), `df926b6` (17,024 B), `0d63410` (2026-09-17, 17,129 B).

**Why nothing said so.** Two independent reasons, and the second is the substantive one.

1. **No gate measures it.** `python3 starter-kit/context_budget.py` is **not** run by
   `.githooks/pre-commit`, and `.quality-gates.json` declares no budget-status gate — only
   `context-budget-unit-tests`, which tests the tool, not this repository's budget. So the sibling entry's
   claim for the read-set pair — *"every commit that grows it is refused while every commit that shrinks
   it passes: a ratchet, not a wall"* — describes an enforcement that is **not wired in this clone**.
2. **The checker was already red, so the new row carried no news.** The read-set total and
   `SESSION_RUNNER.md` are over by design (*"being over on arrival is the POINT"*), so
   `context_budget.py` exits non-zero every run and the `SAFEGUARDS.md` row's flip from `ok` to `over` sat
   in output nobody diffed. **That is fork Learning `#62` exactly**, in the one file whose entry says a
   size finding here *is* actionable.

**Why it matters more than 1,743 B — measured, not left as a question.** The pin's stated warrant is that
the file is **byte-identical on `upstream/main`** (blob `f0964195`), *"so pinning it here cannot diverge
the two trees"*, and the sibling's whole 12,999 B of headroom debt was parked on `SESSION_RUNNER.md` on
that basis. **Both halves of that warrant are now false.** Ours is `ed49b977` (17,129 B), upstream's is
`933816b4` (17,024 B) — **neither is `f0964195`, so the cited blob is stale on both sides** — and the two
have **diverged**. The divergence is exactly one line: upstream's blob equals the fork's blob at
`df926b6`, and the only content commit the fork carries beyond `upstream/main` for this path is
**`0d63410`** (BL-63, 2026-09-17), `git diff upstream/main HEAD -- starter-kit/SAFEGUARDS.md` reading
**1 insertion, 1 deletion**. So this is a small, well-understood divergence in an **upstream-facing**
file, not a mystery — but it is a divergence the config says cannot happen, in the note that justifies
where a 12,999 B debt was parked.

**Not investigated, and deliberately not fixed here** (FM #17, FM #18): this was a Phase 0 finding in a
session whose deliverable was BL-53 P3. **Shapes, none costed.** (1) Re-pin: if the growth was intended
and upstream carries it too, move the number and say why. (2) Wire the gate: add a budget-status gate to
`.quality-gates.json` so the pin refuses rather than reports — which is BL-77's shape for a different
mechanism, and inherits its objection that a clone is a legitimate place for it to be unset. (3) Leave the
number and treat the row as a reported series, which is the same question BL-53's option C asks about a
different file. **The blob comparison is already done (above), so the open question is not *what
happened* but *which number is right now*: re-pin at 17,129 B, re-pin at upstream's 17,024 B and treat
`0d63410` as the fork's own delta, or stop pinning this file at all.**

**SECOND INSTANCE, AND THE RATCHET IS NOT MERELY UNWIRED — IT DOES NOT EXIST. Measured at S201's Phase 0.**
The sibling this item already quotes has breached the same way: `starter-kit/SESSION_RUNNER.md` is
**55,406 B against the `measured_bytes` 54,363 B its own entry declares**, written at `beffbd0e`
(2026-08-30) — **+1,043 B** — under the note that says *"every commit that grows it is refused while every
commit that shrinks it passes: a ratchet, not a wall."* Both read-set files have now grown past their
declared sizes, so shape (1)'s *"which number is right now"* question is owed twice.

**Verify the size at the blamed commit, not from position in `git log`.** `git log --since=... --
starter-kit/SESSION_RUNNER.md` reports the file at 52,195 B on 2026-08-28 and no change until
2026-09-15, which would make the declared 54,363 B look invented; history simplification had pruned the
resync merge. `git cat-file -s beffbd0e:starter-kit/SESSION_RUNNER.md` reads **54,363 B exactly**. The
config is right and the first instrument was wrong.

**And there is no per-file growth check for the tool to be wired to.** `measured_bytes` appears **exactly
once** in `starter-kit/context_budget.py` (`:398`) and feeds **only a density-drift warning**, itself
gated on `status == "ok"` — so for a file already `over`, which this one is by design, it does not even
emit that. Nothing in the tool compares a file to its own previous size. The one growth signal it does
have, `growth_run` (`:518`), is *"a series over `resident_bytes`"* (`:622`) — **`CLAUDE.md` alone**, which
is why the run counter read 159 while both read-set files were quietly growing. So reason 1 above holds at
two levels: **no gate runs the tool, and for these files the tool has no growth refusal to run.** Shape
(2) is therefore larger than *"add a gate"* — it has to build the check first, which is a point in favour
of shape (3) for exactly the reason BL-53's option C was ratified.

**COSTED 2026-09-20 (S203). Every number below was re-measured on this tree at `6a56261`; none is carried
from the text above, and two of the item's own framings did not survive the re-measurement.** The item
asked *"which number is right now"* for both read-set pins. The answer has a prerequisite the item does
not state: **the two ceilings are a partition, so neither number can be chosen alone.**

**(0) The two files are not in the same configuration, and only one of them is in breach.**
`starter-kit/SAFEGUARDS.md` declares `max_bytes` **15,386** = its `measured_bytes` — a pin, and it is
**1,743 B over** it. `starter-kit/SESSION_RUNNER.md` declares `max_bytes` **41,364** against a
`measured_bytes` of 54,363: its ceiling is a *reduction target it was never expected to meet*
(*"being over on arrival is the POINT"*), and at 55,406 B it is 14,042 B over that ceiling and 1,043 B
past its recorded measurement. **`measured_bytes` is not a ceiling** — its only consumer is the
density-drift warning at `starter-kit/context_budget.py:398`, gated on `status == "ok"`, which this file
never is. So the **"SECOND INSTANCE" ABOVE IS A STALE RECORD, NOT A SECOND BREACH**; shape (1)'s question
is owed once strictly and once only in the weak sense of *re-measure the record*.

**(1) The ceilings PARTITION the read cap, so a re-pin is a re-partition — and the byte half of that
partition has no guard. Measured, not predicted.** `41,364 + 15,386 = 56,750` = `read_cap_tokens` 25,000
× `MIN_BYTES_PER_TOKEN` 2.27 (`starter-kit/context_budget.py:68`, `:75`), exactly. The config's own
convention is `max_tokens = int(max_bytes / 2.27)` (both `_` notes say so), which makes a re-pin at
today's size `int(17,129 / 2.27)` = **7,545**, and `18,222 + 7,545 = 25,767 > 25,000`. Run in a
`--no-local` clone with HEAD asserted by sha, three variants, `python3 tools/test_context_budget.py`:

| variant of `files[5]` | suite | what it establishes |
|---|---|---|
| baseline | exit 0 — **122 tests, OK** | control |
| `max_bytes` → 17,129, `max_tokens` left 6,777 | **exit 0 — 122 tests, OK** | **the BYTE partition has NO guard** |
| `max_bytes` → 17,129, `max_tokens` → 7,545 | exit 1 — **FAILED (failures=1)** | `TestThisRepoReadSetPartition` fails naming both members and the 25,767 sum |

The middle row is the one that matters: **the natural re-pin — move the number that is wrong — passes
every gate**, and `python3 starter-kit/context_budget.py` under it prints `starter-kit/SAFEGUARDS.md
17,129 B / 17,129 B ok` with **no config defect**, while `41,364 + 17,129 = 58,493` no longer partitions
anything. The invariant is held only in **tokens**, by a **canonical-only** test
(`tools/test_context_budget.py:1258`, gate `context-budget-unit-tests`); the byte identity *"lived in
prose"* by that test's own docstring, and still does. **Keeping the partition green costs the sibling the
same 1,743 B:** `max_bytes` 56,750 − 17,129 = **39,621**, taking `SESSION_RUNNER.md` from 14,042 B over to
**15,785 B over**. Shape (1) does not retire the breach — it moves it onto the file the plan already wants
to shrink.

**(2) The warrant's second half re-verified by blob, and the sibling's numbers recorded for the first
time.** `SAFEGUARDS.md`: fork `ed49b977` 17,129 B, upstream `933816b4` 17,024 B, the cited `f0964195` a
real blob of **15,386 B** — the pin's source, now stale on both sides; divergence 1 insertion / 1 deletion
(`0d63410`, BL-63), as recorded above. **`SESSION_RUNNER.md`, which the item never measured:** fork
`9a24b9e` **55,406 B**, upstream `2a3e410` **53,252 B**, `git diff upstream/main HEAD` reading 12
insertions / 6 deletions. **Upstream's copy is 1,111 B BELOW the fork's declared `measured_bytes`**, and
**+1,977 B of the 2,154 B gap is one fork-only commit** — `b1b7eaf`, issue #75's plan-SURFACE rule, which
took the file 52,386 → 54,363 B and so *created* the declared measurement. `grep -c SURFACE` is **1** on
the fork's blob and **0** on upstream's. That is **BL-70 restated in bytes**: the fork's runner is not a
bloated copy of upstream's, it is upstream's plus one rule upstream dropped.

**(3) WHERE THE GROWTH CAME FROM DECIDES WHETHER SHAPE (2) COULD EVER HAVE WORKED. Measured per commit.**

| file | commits that grew it | merge? | a budget gate in `.githooks/pre-commit` would have |
|---|---|---|---|
| `SAFEGUARDS.md` | `ad7bd37`, `628d218`, `df926b6`, `0d63410` | **0 of 4** are merges | refused **all four** |
| `SESSION_RUNNER.md`, since `measured_on` | `421ebf9`, `7245f79`, `22ce71b` | **3 of 3** are merges | refused **none** |

`starter-kit/SAFEGUARDS.md`'s own blast-radius table says it: *"Merge and rebase commits skip the hook."*
So **shape (2) is not one remedy — it is a remedy for one file and a no-op for the other**, and the file
it cannot protect carries the whole 12,999 B debt. Against that, its cost is the one already found above:
the tool has no per-file growth comparison to wire, so the shape has to build the check, wire it into a
**distributed** hook, and still miss 3 of the last 3 growths of the larger file.

**(4) SHAPE (3) HAS A PREREQUISITE THE ITEM DOES NOT NAME: THE REPORT CURRENTLY CONTRADICTS ITS OWN
TABLE.** A reported series is worth what its report is worth. With four rows reading `over`, this tree's
`python3 starter-kit/context_budget.py` prints *"growth run: 163 consecutive non-shrinking measurements.
**Nothing is over a ceiling yet** — that is the point. Ceilings fire late."* The sentence is hardcoded at
`starter-kit/context_budget.py:652-653` under `if run_hit:` and reads no row's status. **Opened as BL-80
rather than fixed here** (FM #17); it is a distributed file, so it is an upstream change.

**RECOMMENDATION — a blended (3) + (1), in this order. None of it is done here; each step is its own
session, and the two that touch `.context-budget.json` need the operator's ratification first, exactly as
BL-53's option C did.**

- **P1 — re-measure both `measured_bytes` and say what that key is.** 17,129 and 55,406, with
  `measured_on` 2026-09-20 and a clause stating that `measured_bytes` is a **record, not a ceiling**
  (its one consumer is the drift warning at `:398`). No partition consequence: `measured_bytes` is not
  in the partition. **This alone retires the "second instance."**
  *DONE:* both keys updated, both notes state the record/ceiling distinction.
  *Verify:* `python3 tools/test_context_budget.py` (expect 122 OK) and `python3 starter-kit/context_budget.py`
  (expect the same four `over` rows and exit 2 — this step changes no verdict).
  *Surface:* this repository's working tree plus a `--no-local` clone at the commit; it cannot show what an
  adopter sees, because `.context-budget.json` here is this repo's own config and not the distributed seed.
- **P2 — decide `SAFEGUARDS.md`'s row, operator's call, both halves of its pin's warrant now false.**
  Option **α**: re-pin at 17,129 **and** re-partition the sibling to 39,621 / 17,455 tok — internally
  consistent, and it moves 1,743 B of debt onto `SESSION_RUNNER.md`. Option **β**: convert the row to a
  reported series on BL-53's option C precedent — the row keeps its number, the `_` note says the number
  is a series and not a limit, and the partition identity is left stated in the class note where it
  already lives. **β is recommended**, because the pin's two stated reasons — *"byte-identical on
  upstream/main"* and *"the smaller, stabler half"* — are both falsified above (it diverges, and it is the
  half that grew four times in four days while the sibling grew only by merge).
  *DONE:* one `_` note rewritten, `max_bytes`/`max_tokens` unchanged under β.
  *Verify:* the same two commands, plus `git diff` showing exactly one changed key path.
  *Surface:* as P1.
- **P3 — only if the operator wants enforcement: cost the check itself, do not build it inside P2.**
  It is a new comparison in a distributed tool plus a hook change in a distributed hook, and §(3) above is
  the evidence that it would have caught 4 of 7 recent growths, none of them on the file that matters.
  *DECIDED 2026-09-20 (S206), by the operator at Phase 0: **no enforcement.** P1 (`6ddfdb7`) and P2
  (`fac748f`) are done, so BL-78 has nothing left to execute and closes. The closing edits are their own
  session, not yet made: this item's index row (`BACKLOG.md`, still the pre-P1 text), the archive move,
  and `.context-budget.json` `files[4]._`, whose "every commit that grows it is refused" describes a
  refusal nothing in this clone calls.*

**NOT DONE HERE, deliberately:** no key in `.context-budget.json` was edited, no gate was added, no growth
check was built, and nothing upstream-facing was touched. The three variants in §(1) were run in a scratch
clone and reverted; `git status` in this repository was clean of config changes throughout.

**UPDATE 2026-09-21 (S216) — THE CLOSING EDITS ARE MADE; BL-78 CLOSES.** At S216's Phase 0 picker the operator
chose the closing edits S206 left owed. Made: this item's index row moved to §Completed items, replacing the
pre-P1 text it still carried, and `.context-budget.json` `files[4]._` rewritten in two sentences, the one key
path changed (asserted by script). **The note's *"every commit that grows it is refused … a ratchet, not a wall"*
was true of the tool and false only of this clone**, which is what S206's wording said. Run at S216 in a
`--no-local` clone at `2701247`: with a one-line growth of `starter-kit/SESSION_RUNNER.md` staged,
`python3 starter-kit/context_budget.py --precommit` printed *"context-budget: REFUSED … 55,406 -> 55,408 B
ceiling 41,364 B"* and exited **2**; with a one-line shrink staged it exited **0**; with nothing staged, **0**.
The refusal is `def precommit` (`starter-kit/context_budget.py:1000`): the byte test at `:1037` compares the
staged size with the ceiling **and with HEAD's size**, and the token arm is `:1044-1051`. Nothing calls it:
`.githooks/pre-commit`'s one gate call is `quality_ratchet.py --precommit` (`:133`), and no
`.quality-gates.json` gate runs the budget tool. The note now says both.

**Two claims above are therefore false. They are corrected here, not edited in place.** The S201 paragraph's
headline, *"THE RATCHET IS NOT MERELY UNWIRED — IT DOES NOT EXIST"*, and its *"Nothing in the tool compares a
file to its own previous size"*: `precommit` compares every budgeted file's staged size with its HEAD size.
And §(3)'s *"the tool has no per-file growth comparison to wire, so the shape has to build the check"*
(S203): shape (2) needed wiring, not building. S200's reason 1 (*"not wired in this clone"*) was right, and
S205 had already re-established it: its `files[5]._` note says so (`fac748f`, calling the function
`precommit_check`; it is `precommit`), and its receipt's gotcha (1) cites `:1037`. **So the S206 decision
was not made on the false premise.** The evidence put to the operator was §(3)'s merge finding, which S216
re-verified: `421ebf9`, `7245f79` and `22ce71b` each have two parents, and `ad7bd37`, `628d218`, `df926b6`
and `0d63410` each have one. The same false claim still stands in fork Learning #85, raised as BL-83.
**Nothing further is owed here.**


<a id="bl-79"></a>

**BL-79 — `SESSION_RUNNER.md` §3G specifies the close-out report's CONTENT but not its SHAPE, so the same
protocol produces a scannable receipt in one project and an unlabelled wall of prose in another. Raised
2026-09-20 (S202), by the operator, after that session's own close-out.**

**What §3G says, in full** (`starter-kit/SESSION_RUNNER.md`, *3G: Report and STOP*): *"Tell the user: Summary of
the deliverable · Self-assessment highlights (what went well, what didn't) · Previous session's handoff score and
key findings · What the next session should do"*, then *"Then STOP. The session is over."* Four content items and
a stop instruction. **No header, no labels, no required identifiers, no closing line.** A report can satisfy every
word of it and still not be recognizable as a close-out report.

**The observation that raised it.** S202's 3G report carried all four items and the operator asked whether a
format was specified at all, contrasting it with `nprcgenekeepr`'s Session 739, whose report opens
`Session 739 — Close-Out Report`, then `Deliverable: … — DONE (commit <sha>)`, `Verification: …`,
`Next session: …`, and closes `Session over — stopping here.` **That shape is a project convention, not a
specified one:** `grep` for `Close-Out Report` and for `Session over` returns **0 hits** in this repository and
**0** in `nprcgenekeepr`, and the two repositories' §3G sections are **byte-identical** (`diff` clean, checked
S202) — so the difference in legibility comes from nothing the framework writes down.

**Why it matters more than presentation.** The 3G report is the only part of close-out addressed to a human in
real time; the durable artifacts (`HANDOFFS.md`, `CHANGELOG.md`) are addressed to the next session. An
unrecognizable report costs the operator the one moment they can catch a bad close-out before it is committed —
and the missing closing line is the only signal that the *"1 and done"* boundary was actually observed. Note the
asymmetry the framework already accepts elsewhere: `HANDOFFS.md` has a 13-key schema and a checker, while the
report that announces it has neither.

**Route: distributed.** §3G lives in `starter-kit/SESSION_RUNNER.md`, so any change lands at every adopter and
reaches them only through an upstream pull request — **its own go-ahead**, and one that has to respect FM #17's
anti-erosion clause (a shape requirement may add a step; it may not license dropping one).

**Costed at S252 (2026-10-03):** [`close-out-report-actuator-plan.md`](close-out-report-actuator-plan.md). This item
was uncosted when written (the operator asked that it be opened, not solved); the plan settles the two questions
it left open. The shape is **required and checkable**, not a recommended template, because S218 had this item in
its own context and still lapsed. The report's commit sha is **computed from git at render time**, never copied
from the receipt, so there is no second copy to get wrong. The proposal is one tool that renders and lints the
report plus a `Stop` hook, in three phases. The operator ratified D1-D3 as recommended on 2026-10-03; nothing is applied and P1 has not started.

**Status (S254, 2026-10-03; the sentence above is as written at S252 and is not edited).** **P1 built at S253** (`b34a841`: the
generator and lint, 31 tests). **P2 built at S254** (`816834c`): `starter-kit/close_out_report.py --hook`, 68 tests, and four
scenarios run on the real harness (claude 2.1.288, haiku, $0.113): a pending receipt left alone; a completed close-out answered
"Done." blocked once and then reported cleanly; a later chat turn allowed with no second report; a commit after the report blocked
again and gave a fresh report with the new HEAD. **Outstanding for P2:** the operator installs the snippet (plan section 4 P2) in his own
gitignored `.claude/settings.local.json`, and one real close-out is watched, which can only be the next session's (a hook installed
mid-session has no baseline and stays quiet). **P3** (the distributed change; an upstream pull request) is its own go-ahead.

**Second occurrence, 2026-09-22 (S218).** A session that had read this item at its own Phase 0, where it was in the
list of undecided items put to the operator, closed out with a message that carried all four §3G items and none of
the shape: no heading, no labels, no closing line. The operator asked for "phase 3 close-out report". The session then
gave a shaped one (a heading, four labelled sections, *"Session over."*) and did not say the request itself was the
lapse until the operator asked why (`CHANGELOG.md`, *"S218 — correction"*). Two things this adds to S202's
observation. **(1) Knowing the gap did not close it:** the item was in that session's own context. That is an
argument for a *required*, checkable shape over a recommended template. **(2) The lapse has a second half that a
shape alone would not fix:** Phase 3 is *"AUTOMATIC … execute ALL of these steps without being asked"*, so a session
that is asked for its report has already missed §3G, and the report it then writes should say so. Still uncosted.

**Third occurrence, 2026-09-27 (S230).** The session's own memory index carried the S218 rule verbatim — *3G is a
labelled report given unasked* — and the operator still had to ask for "phase 3 close-out report". **What this adds:
the report was displaced by the close-out's own go-aheads.** The session gave a closing summary (unshaped) and put
a go-ahead picker (push, sync) in the same message; the approved actions then produced a new finding (BL-90) and a
count correction, and changed the state the summary described, so **no message ever reported the final state in
report shape**. A required shape would need a rule for *where* it sits: after the last post-close-out action, not
before the picker that unlocks them. Still uncosted.


<a id="bl-80"></a>

**BL-80 — `context_budget.py` prints *"Nothing is over a ceiling yet"* in the same run that reports four rows
`over`, so the growth-run advisory contradicts its own table. Raised 2026-09-20 (S203), while costing BL-78.
Not fixed.**

**What.** On this tree `python3 starter-kit/context_budget.py` prints, under a table whose
`docs/FORK_LEARNINGS.md`, `starter-kit/SESSION_RUNNER.md`, `starter-kit/SAFEGUARDS.md` and `(read-set total)`
rows all read `over`:

```
growth run: 163 consecutive non-shrinking measurements. Nothing is
over a ceiling yet — that is the point. Ceilings fire late.
```

**Where.** `starter-kit/context_budget.py:652-653`, inside `if run_hit:`. The sentence is a **literal** — it
reads no row's status, so it cannot stop being printed once something is over. The growth run itself is
correct and correctly scoped: it is a series over `resident_bytes` (`:622` says so, and `:625-626` deliberately
prints it only on the resident row, *"Printing it beside a class it was not computed over would put a true
number in a place that makes it false"*). **The defect is the second sentence, not the counter** — the file
already articulates the exact rule the advisory breaks, one screen above it.

**Why it matters.** This is the tool's own summary line, and it is the advisory a session sees *after* the
table, which is the position a reader trusts for the verdict. It is also **shape (3)'s prerequisite in
BL-78**: BL-53's option C made a ceiling into *a reported series*, and BL-78 §(4) recommends the same for
`SAFEGUARDS.md` — a series is worth what its report is worth, and this report currently states the opposite of
its own data.

**Route: distributed.** `bin/_manifest.py:54` ships `starter-kit/context_budget.py` to adopter roots, so the
fix lands at every adopter and reaches them only through an upstream pull request — **its own go-ahead.**

**UNCOSTED, and deliberately not shaped.** Written from what the BL-78 costing already measured; nothing was
measured for this item and nothing was changed. A costing session should settle whether the line is suppressed
when any finding is over, reworded to be true in both states, or moved above the table where a summary of the
run alone is unambiguous — and whether `tools/test_context_budget.py` gains an assertion that the advisory and
the table cannot disagree, which is the check that would have caught it.

**PLANNED AND DECIDED 2026-09-21 (S209), together with BL-75, as ONE upstream PR:**
[`context-budget-status-plan.md`](context-budget-status-plan.md) §3 D3. The operator chose **choosing the second
sentence by `worst`**, the headline's own variable (`starter-kit/context_budget.py:584-596`), so the two cannot
disagree. The check this item asked for is the plan's P2 test matrix (row state × growth-run state). **Next: the
plan's P2, after P1.** Nothing above is edited.

**P2 BUILT 2026-09-21 (S211), not upstream:** commit `c299c30` on the **local** branch `fix/context-budget-status`,
after P1's `e859196`; nothing pushed. When something is over, the second sentence now reads *"A ceiling has fired
as well — see the rows marked over."* Otherwise it is unchanged. Three tests, RED first (2 of 3 fail on the old
tool; the third is the presence control), four mutants killed. Verified in a fresh clone: 129 unit tests,
`bin/tests.sh` 141 / 0. **Found and not fixed:** `measure_file()` lets a failed structure pattern overwrite a
byte ceiling's `over`, so such a row reads `instrument-failed`, and the advisory still says *"Nothing is over a
ceiling yet"* above a finding that the ceiling was exceeded. It was run, not predicted. The plan's *P2 outcome*
records it, and P3 decides whether it becomes its own item. This item stays open until the PR merges. **Next: the
plan's P3.** Nothing above is edited.

**S212: the status-precedence edge goes IN this PR (plan §3 D7),** decided at the operator's review of the P3 body,
over listing it or opening its own item. In `measure_file()`, a later check may raise a row's status but never lower
it, so a byte ceiling's `over` survives a failed structure pattern. Of the status writes, only `:427` on `d4dbc26`
can lower a status (D7 has the inventory), so the fix is one guard, plus the `main()` comment that claims an ordering
the code does not have. **Next: the plan's P2c, after P2b.** Nothing above is edited.

**P2c BUILT 2026-09-21 (S214), not upstream:** `2f73733` on the local branch, fetched back from `612570b`. In
`measure_file()` the pattern write leaves an `over` row as it is (`:434` on `2f73733`), and `main()`'s comment
now says what the code does. Four tests, two red on the old tool and two controls; four mutants killed. Verified
in a fresh clone: 140 unit tests, `bin/tests.sh` 142 / 0. It is in the PR body the operator approved at the same
session's end. **Next: P4 (BL-75).** This item stays open until the PR merges. Nothing above is edited.

**In the PR since 2026-09-21 (S215): [#86](https://github.com/KJ5HST/methodology/pull/86)**, opened under BL-75's
P4 at `c1167ae`. **Next: the maintainer's review; then P5.** This item stays open until the PR merges. Nothing above
is edited.


<a id="bl-81"></a>

**BL-81 — `.context-budget.json` records the same two file sizes in THREE places, and BL-78 P1 could only
refresh one of them, so the config now states 55,406/17,129 in `files[]` and 54,363/15,386 fifteen lines
below. Raised 2026-09-20 (S204), while doing BL-78 P1. Not fixed.**

**What is there.** P1 updated `files[4].measured_bytes` → 55,406 and `files[5].measured_bytes` → 17,129 with
`measured_on` 2026-09-20. The same measurement, with the same `(wc -c, 2026-08-30)` stamp, also sits in two
sibling keys that P1's declared scope did not cover:

- `_synced` — *"Sizes today: SESSION_RUNNER.md 54,363 B, SAFEGUARDS.md 15,386 B (wc -c, 2026-08-30)"*.
- `_deliberate_exclusions` — *"It also carried starter-kit/SESSION_RUNNER.md at 52,386 B, which was 1,977 B
  STALE -- the file is 54,363 B (wc -c, 2026-08-30). Never derive a ceiling from a size written in prose."*

**Why it is worth an item rather than a shrug.** The second one is the finding. That note exists *because* a
prose size went stale, it closes with the rule *"never derive a ceiling from a size written in prose"* — and
the size in that very sentence is now 1,043 B stale, by the identical mechanism, in the identical file. The
note records the lesson and reproduces the defect in the same breath. The first one is the one that actually
costs sessions: `grep 54,363` is how three successive sessions arrived at *"SESSION_RUNNER.md is over its
declared size"*, and after P1 that grep still hits, now in a key nothing re-measures.

**Not a behaviour defect, and that is the argument for leaving it open rather than urgent.** Both are `_`
comment keys. `context_budget.py` reads neither: `check_synced()` is drift-only by its own docstring and
`_deliberate_exclusions` is inert prose. Nothing computes anything from them, so no verdict, gate or exit code
depends on the staleness. What depends on it is the next session that greps.

**Route: fork-only.** This repository's `.context-budget.json` is its own config, not the distributed seed
(`starter-kit/context-budget.json`), so nothing here reaches an adopter and no upstream PR is involved.

**UNCOSTED, and deliberately not shaped.** Two things a costing session should settle first. Whether the
right fix is to refresh the two prose copies (cheap, and stale again within a week — this is the third time
these figures have gone stale) or to **delete the sizes from both notes and cite `files[]`**, which is the
only version that cannot diverge. And whether the general form is worth a check: a guard that fails when a
number appearing in a `_` note contradicts the structured key beside it would have caught all three
instances, and is the same shape as BL-80's *"the advisory and the table cannot disagree"*.

<a id="bl-82"></a>

**BL-82 — upstream PR [#83](https://github.com/KJ5HST/methodology/pull/83) is waiting on TWELVE OPERATOR
DECISIONS, not on a review, and every recent handoff has recorded it the other way round. Raised 2026-09-20
(S205), on the operator's request at Phase 0. Nothing drafted, nothing answered, nothing posted.**

**What is actually there.** #83 is the **maintainer's own** pull request (author `KJ5HST`, opened 2026-09-16,
branch `docs/parallel-sessions-plan`, three files: `CHANGELOG.md`, `HANDOFFS.md` and the new
`docs/planning/parallel-sessions-plan.md`). Its **§8, *"Open decisions for the operator (answer before Phase
1)"***, is a numbered list of **twelve** items: D1's framing (one closer per tree; the session stays the unit
of accountability; workers are layers, not sessions), D2's route (a `SAFEGUARDS.md` hard rule or a sentence in
the runner's §Vertical Slice), D4 ordering, D5 identity form (`S<N>-<seq>` and what stays bare `S<N>`), D6 (one
merge, one receipt — and whether the 11-receipt instruction is dropped by ruling), D7 commit ownership, D8
(manifest-at-ref vs a `--ref` flag vs declaring `tests-sh-failed max 1` on branches), D12 release sequencing
against v3.8, D13 who scores a merged sequence's last receipt, D14 (an FM #29 or a Degradation row), D11 the
dashboard advisory, and a twelfth item that is not a decision but a **scope boundary to confirm** — that the
plan touches none of the vertical-slice gates (a)–(d), the 6 phases, the 12 quality gates, the 9 principles or
any workstream's phase adaptations. **Eleven of the twelve carry the author's own recommendation**, so the
cheapest possible answer is a ratification pass, not twelve fresh rulings.

**Why it is worth an item rather than a line in a handoff.** #83 has **0 reviews and 0 comments** and has not
moved since the day it opened; it was checked with `gh pr view`, not relayed, at S204 and again at S205.
Successive handoffs carried it as *"unreviewed and unchased"*, which framed the blocker as ours to clear by
reviewing. It is not: the plan names answering §8 as its own Phase 0, so the PR cannot proceed until the
twelve are answered, and **no amount of reviewing substitutes for that**. This is the [FRONTIER-BLINDNESS
shape](../FORK_LEARNINGS.md) applied to a PR — a state repeated from one handoff to the next until someone
re-derives it from the source.

**Route: the draft is fork-side, the posting is outward.** Writing the answers is an ordinary internal
deliverable (a document under `docs/planning/`). **Posting them to #83 — as a comment, a review or an edit —
is an outward-facing action and its own explicit go-ahead**, like every other upstream action in this
repository.

**UNCOSTED, and deliberately not shaped.** Four things a costing or drafting session should settle first.
**(a) Who owns which.** All twelve are addressed to *"the operator"*, but several are re-derivable from
decisions this repository has already ratified rather than needing a fresh ruling — D8's third option
(*"declare `tests-sh-failed max 1` on branches"*) is a **standing loosening**, which `starter-kit/SAFEGUARDS.md`
§Blast Radius Limits already refuses on the ratchet's terms, and the plan itself marks it *not recommended*.
Separating *ratify the recommendation* from *decide fresh* is most of the work. **(b) One document or twelve
answers in a comment** — and whether the document is the deliverable with the comment a later, separate
action. **(c) Whether answering commits this fork to executing the plan**, which is a larger question than any
of the twelve and is not asked anywhere in §8. **(d) What re-verification the answers rest on:** §9 of the plan
lists the commands that produced its evidence and says they are re-runnable by the executor, so an answer that
accepts a measured premise should say whether it re-ran it or took it (fork Learning #23's rule, applied to
someone else's plan).

**UPDATE 2026-09-20 (S206) — drafted, and the headline above was half wrong.**
[`pr83-decisions-review.md`](pr83-decisions-review.md) settles the four questions in its §1. **(a)** All twelve
are the maintainer's. His S24 receipt's next step (a) reads *"OPERATOR: answer the twelve §8 decisions on PR
#83"*, and the plan's adopter evidence lives in his agent memory. So the fork offers a collaborator's review —
what S24 opened the PR for — not rulings, and *"not on a review"* was the wrong half. **(b)** The document is the
deliverable; a comment is a separate action, drafted in its §6. **(c)** Answering commits the fork to nothing,
but the fork has a stake in D4 and D5. **(d)** Its §1(d) table separates re-run premises from taken ones.
**The finding:** D4's `merge=union` keeps `CHANGELOG.md` entries whole (one blank separator lost) but **fuses two
`HANDOFFS.md` receipts into one block**. This was measured on upstream's own S23/S24 history with
[`pr83-union-repro.py`](pr83-union-repro.py) (`c3a096b`). **Remaining, in order: (1) rewrite §6 for
readability** — the operator, after S206's close-out: *"I find the section 6 comment hard to read. Add clarification of the comment prior to review in the next session."* — then present it for review; **(2) posting it to #83 —
outward, its own go-ahead.**

**UPDATE 2026-09-20 (S207) — §6 rewritten; step (1) done, awaiting the operator's review.** The operator named
three defects at S207's picker: too dense, undefined terms, poor structure. §6 was recomposed, not appended to:
it leads with the one suggested change (leave `HANDOFFS.md` out of `merge=union`), explains *what goes wrong*,
*why* and *how it was checked* in separate short paragraphs with the repro's four cases as a table, then gives
one note per §8 item named by its subject. No bare plan decision codes ("D4") remain in the comment text.
Its claims are the review's own, not re-derived, except that the repro was re-run (identical output) and the
fused block was read to word *what goes wrong*. It is longer than before (about 1,075 words pasted, against
523): the definitions cost words. **Remaining: (2) posting it to #83 — outward, its own go-ahead on the exact
text,** after the operator's review. The pre-posting checks in S206's receipt still apply.

**Operator review, after S207's close-out:** *"Those look fine"* — recorded as approval of the rewritten §6 text.
It is **not** a go-ahead to post; posting stays its own outward go-ahead. Whether *"those"* also covered the two
pre-posting considerations S207 raised (the untested `CHANGELOG.md` trim-against-prepend case under union; item
10's example resting on agent memory only) is not settled by those words, so the posting picker asks.

**UPDATE 2026-09-20 (S208) — POSTED; BL-82 CLOSES.** At S208's Phase 0 picker the operator chose posting as
the deliverable, with one sentence added first: the comment's third *"What this changes in the plan"* bullet
now says the trim-against-new-entry case was run on `HANDOFFS.md` only, so a `CHANGELOG.md` trim against a new
entry is untested. The final text was shown, and the operator gave the go-ahead to post it. Before posting:
#83's head was still `219fb9d`, with 0 comments and 0 reviews; the repro link returned 200. The body, extracted
from [`pr83-decisions-review.md`](pr83-decisions-review.md) §6 at `f7fc621`, differs from the approved text by
that sentence alone. **Posted as one comment,
[#issuecomment-5755256040](https://github.com/KJ5HST/methodology/pull/83#issuecomment-5755256040)** (`rmsharp`,
2026-09-21T04:08:24Z), and read back byte-identical apart from a trailing newline. GitHub's own rendering was
checked through the API: one table of 5 rows, both triple-backtick code spans intact, 11 list items, no stray
code block. **S207's second consideration was a false premise:** item 10's example does not rest on agent
memory alone. S44's receipt records it (`docs/archive/HANDOFFS-through-2026-08-09.md:411`, gotcha (1)), and the
Test 9 details in §4.7 are in S178's receipt (`docs/archive/HANDOFFS-through-2026-09-17.md:62`, gotcha (3)).
The review's §4.1 and §4.7 now cite both (`f7fc621`). **Nothing further is owed here.** A reply on #83 is the
maintainer's; answering it would be new work and its own go-ahead.

<a id="bl-83"></a>

**BL-83 — fork Learning #85 teaches a false example: the ratchet it says "does not exist" is
`context_budget.py --precommit`. Raised 2026-09-21 (S216), while closing BL-78, on the operator's choice at a
picker. Not fixed, not costed.**

**What.** Row #85 of [`docs/FORK_LEARNINGS.md`](../FORK_LEARNINGS.md) (`:97`, S201) is headed *"A config's note
can describe an enforcement the tool does not implement"*, and its example is `.context-budget.json`'s *"every
commit that grows it is refused while every commit that shrinks it passes: a ratchet, not a wall"*: *"It is not
wired **and it does not exist**"*, because *"the field that sentence rests on, `measured_bytes`, appears once in
the tool"*. The sentence does not rest on `measured_bytes`. It rests on `max_bytes` and HEAD's size, in
`def precommit` (`starter-kit/context_budget.py:1000`; byte test `:1037`, token arm `:1044-1051`), which
`--precommit` runs and `install-hook` installs. **Measured at S216** in a `--no-local` clone at `2701247`: a
staged one-line growth of `starter-kit/SESSION_RUNNER.md` gave *"context-budget: REFUSED"* and exit 2; a staged
one-line shrink, exit 0; nothing staged, exit 0. The truth was *exists, unwired* — what S200 wrote in BL-78's
reason 1, and what S205's `files[5]._` note says (`fac748f`).

**Why it matters.** The row's repair — grep the tool for every field the note names — is sound, but its example
commits the error the row warns against: the note named no field, S201 supplied one, and grepped that. A session
that reads #85 learns the opposite of what the tool does. BL-78's S201 paragraph and S203's costing (*"has to
build the check"*) carried the same claim; both are corrected in BL-78's S216 update, and #85 is the one place it
still stands.

**Why it is not simply fixed.** `docs/FORK_LEARNINGS.md:19-20`: *"append only, never renumber; compacting a row
is the one edit an existing row permits"* — and correcting a claim is not compacting. D1 (`CLAUDE.md:45`) retires
a row that is mechanized, superseded or spent, and says nothing of a false one, though a corrected later row could
supersede #85 under (b). Any appended row also carries D3's retire-or-refuse obligation. **Shapes, none costed:**
(1) append a corrected row and retire #85 under (b), its text moving verbatim to
`docs/archive/FORK_LEARNINGS-retired.md` (D2; the file does not exist yet, as no row has ever retired);
(2) an operator exception to append-only for a factual error, written where the rule lives; (3) leave #85 as it
is, with the correction recorded only in BL-78 — the state after S216. **Decision first.**

**S225 — FIXED, AND THE CLOSURE BOOKKEEPING IS BLOCKED BY BL-86, NOT BY THIS ITEM.** Shape **(1)**, the
operator's choice at a picker after all three were costed against measurements: fork Learning **#98** appended
(1,473 B, recomposed from 1,614 B to fit the 1,500 B per-row budget) and **#85 retired under D1(b)** — the
**first row ever retired** and the first use of D2's reserved-gap mechanism. `18d4034`. Its 1,469 B moved
verbatim to [`../archive/FORK_LEARNINGS-retired.md`](../archive/FORK_LEARNINGS-retired.md), a file that did not
previously exist; the live file carries the reserved-gap line and `check-learnings` reports **83 rows, contiguous
15..98** with no checker change, the negative control failing with `missing #85`. The claim was **re-measured,
not inherited from S216**, in a `--no-local` clone at `28c24d3`: a staged growth of `starter-kit/SESSION_RUNNER.md`
gave `context-budget: REFUSED` and **exit 2**, a staged shrink **exit 0**, nothing staged **exit 0**. **Net +536 B,
so this was a correction and not a reduction** — the mechanism recovers 1,401 B only when it retires without
appending. **D3 is satisfied by the retirement itself**, ending four consecutive refusals; #98 is both the
deliverable and the Phase 3C row. **A coupling found by grepping #85's citers, which is half of what #98 teaches:
row #86 asserts #85's false premise in its own text** (*"a mechanism that never existed"*), written the day after
it; **#86 stays live** — its own lesson is sound and it matches none of D1's criteria, so #98 names the
inheritance instead. **This item stays in §Open items only for its pointer row**, which cannot be written until
BL-86 is decided.

**S226 — CLOSED.** The pointer row is written. BL-86 was decided and fixed first, in the same session: the
shard's proof now pins the 33 rows that moved and **reports** the rows closed since, so the row that turned it
RED at S225 is accepted with `1 closed since the move (not a finding): BL-83` on C1's OK line and asserted
reachable by the new C6. Nothing about the S225 fix changed — #98 and #85's retirement stand at `18d4034`; this
is the bookkeeping that was owed, run after the blocker it was waiting on.

<a id="bl-86"></a>

**BL-86 — the documented rule for closing a backlog item turns `BACKLOG-COMPLETED.md.verify.sh` RED, so no item
can be closed by the book. Raised 2026-09-27 (S225), while closing BL-83. Not fixed, not costed.**

**What.** The editing rule this file states at `:16-21` (rewritten at S223) says closing an item means removing
its body here, removing its index row from [`BACKLOG.md`](BACKLOG.md) §Open items, **adding its pointer row to
[`BACKLOG-COMPLETED.md`](BACKLOG-COMPLETED.md)**, putting the bare id in that file's pointer block, and logging
the action. That third step is refused by the shard's own losslessness proof.
[`BACKLOG-COMPLETED.md.verify.sh`](BACKLOG-COMPLETED.md.verify.sh) pins the **33 ids that moved** as a frozen
literal (`:31`, deliberately not derived — a derived set cannot assert it covers its own parts) and C1 computes
`extra_shard = sorted(set(now) - set(items))`, where `now = rows(shard)` reads **every** `| **BL-N** |` row in the
whole file (`:103-104`). **Any id beyond the 33 is a finding.**

**Measured, not predicted.** Control: `bash docs/planning/BACKLOG-COMPLETED.md.verify.sh` → **exit 0**, *"C1
identity set: 33 item(s), exactly the expected set"*. With BL-83's pointer row appended: **exit 1**, `FAIL C1
identity set: … unexpected in shard: [83]`. The file was restored and the control re-run.

**Why it happened.** The proof is a **move proof** — it asserts the shard is *exactly* the rows that left
`BACKLOG.md` at `a32f520`, which is the right assertion for an extraction and the wrong one for a destination.
S223 gave the file a second job (the standing home for future closures) in the same session that froze its
contents, and nothing connected the two: the proofs under `docs/planning/` run **by hand**, `bin/tests.sh` does
not schedule them, and `bin/check-links` reads distributed files only. So the collision could not surface until
the first closure after S223 — this one.

**Shapes, none costed.** (a) Split the populations: keep the 33 moved rows in a region the proof reads to a
`stop=` marker and put post-move closures below it, so the move proof keeps its exact assertion and the registry
grows freely. (b) Narrow C1 to flag only ids in neither the frozen 33 nor a declared *added-after-the-move* list —
smaller, but it makes the frozen literal partly maintained by hand, which is what `:31`'s comment argues against.
(c) Re-point the rule at a third file, leaving `BACKLOG-COMPLETED.md` frozen as the S223 extraction's artifact.
(d) Retire the proof once the move is old enough — **declined on sight and recorded as such**: C2/C3/C4/C5 still
guard real couplings, and C4 is what keeps the 33 ids in `BACKLOG.md` from being tidied away.
**Editing a proof so a change passes is a loosening** (`SAFEGUARDS.md`, blast-radius table), so **decision
first** — no shape was implemented, and BL-83's pointer row is the one owed thing left undone.
Fork-only: neither file nor proof is in `bin/_manifest.py`.

**S226 — CLOSED, by a FIFTH shape none of the four above proposed, and it was already ratified in this
repository.** The sibling proof [`BACKLOG-DETAIL.md.verify.sh`](BACKLOG-DETAIL.md.verify.sh) — written at S99 for
the same kind of file — makes added ids a reported line and never a failure, and its C1 comment gives the reason
in as many words: *"a backlog that can never gain an item would be a proof that fails on correct use, which is
precisely the false-positive class BL-36 is about. Losses fail; growth is reported."* Applying that rule here is
a **six-line change to C1** plus a new **C6**; the two proofs now agree instead of contradicting each other.

**It is not the loosening it looks like, and the distinction is the whole decision.** `:31`'s comment defends the
frozen 33 as the *loss* detector — *"if a row vanished, a derived list would simply be shorter and C1 would
pass"* — which is an argument about `missing_shard`, kept here byte for byte. Only the *"and nothing else"*
clause relaxes, and what it was catching is still caught: **five negative controls, each measured on a throwaway
clone** — a dropped row (C1 `missing from shard: [45]`), one altered byte (C2), a copy left in the live file
(C3), the same id listed twice (**exit 2**, through the DUP check the proof already had) and a closure whose id
never reached `BACKLOG.md` (C6). A junk row can only pass by performing the whole closure ritual in the live
file.

**All five shapes were built and measured before the operator was asked**, on clones at `1201b12`: (e)+C6 proof
+1,765 B / +24 lines and shard +339 B; (a) boundary marker + C6/C7 +2,665 B / +46 lines and +1,344 B; (a) without
the two extra checks +961 B / +16 lines but **it passes a duplicate pointer row at exit 0**; (b) a declared
`ADDED` list +296 B / +5 lines, and every future closure must edit the proof or C1 goes red (measured with a
second closure: `unexpected in shard: [87]`); (c) a third file, proof +0 B, a new 1,531 B file **that no proof
reads at all**. (d) stayed declined.

**A SECOND DEFECT IN THE SAME RULE, found by measurement while fixing this one.** The rule also said closing an
item means *"removing it from here"* — this file — while the pointer row it tells you to write links straight back
to it. **Ten of the 33 pointer rows carry that `[detail]` cell and all ten still have their body here**, so the
clause was followed by nobody and would have broken the link of anyone who had. Both halves of the rule are
corrected, here and in the shard.

**A claim made and withdrawn in this session, recorded because the withdrawal is the finding.** I first reported
that the clause had already cost two dangling links (BL-59, BL-67). It has not: **both bodies are present**; what
is missing is their `<a id>` separator line, which is also missing for seven OPEN items — nine of the 63 `[detail]`
links in all. The first measurement was `grep -c` for the anchor string **in a file into which I had just written
that same string**, so the guard matched my own prose. Re-measured against `HEAD`, where
nothing written this session can match itself, and the literal was then removed from the prose so the next such
grep is not fooled the same way. The nine are **BL-87**, recorded and not fixed (FM #17):
mechanizing the property would have shipped a proof RED on arrival.

<a id="bl-84"></a>

**BL-84 — the seed gives every adopter's `CLAUDE.md` a fixed warn line and a mandatory purpose fence, and for a
file near the line the two cannot both be satisfied. Raised 2026-09-21 (S217), relayed by the operator from
`mts-system` S143. Upstream-facing; not fixed, not costed.**

**What.** The seed's `CLAUDE.md` entry (`starter-kit/context-budget.json`; the same four values on `upstream/main`
`6b29d3d`) declares `max_bytes` 28,000, `warn_bytes` 24,000, `protected_fence` `budget:protected` and
`protected_min_bytes` 800. `bin/_manifest.py:61` (`:53` on `upstream/main`) installs it as a SEED: once, after which it is the adopter's own
config. In `starter-kit/context_budget.py`, a file past `warn_bytes` is `warn` (`:361-364`, exit 1); a missing fence,
or a fence body under the minimum, is `over` (`:422-438`, exit 2). The minimum is compared with `len(body.strip())`
(`:435`), characters rather than bytes despite the key's name. So an adopter that has the seed's entry and no fence
is already red, and the smallest compliant fence costs about 850 B (800 characters plus the 51 B of the two tags):
every `CLAUDE.md` within that distance of 24,000 B goes from `over` to `warn` by complying, never to `ok`.

**Observed, not predicted.** In `mts-system` — its `context_budget.py` byte-identical to fork `main`'s, its
`CLAUDE.md` entry identical to the seed's — S143's task was the fence (claim `d1fd9ee`). `CLAUDE.md` was 23,557 B at
that commit, 443 B under the line; with a 1,046 B fence body it is 24,603 B, `warn`. That session then proposed
deleting a 495 B `### Session Continuity Protocol` subsection from `CLAUDE.md` to get back to `ok`, which leaves
24,108 B, still `warn`, and the harness's self-modification guard held the deletion for the operator. Measured
read-only from this repo at S217 (uncommitted working tree there); what that session does is the operator's call.

**Why it matters.** The seed's own note says the fence exists so a later compaction cannot remove the statement of
purpose. A fixed warn line turns adding it into pressure to compact something else, and the nearest candidate is
rules text in the file that governs the project. FM #28's countermeasure is *"Measure what your sessions actually
read and set the ceiling just above it"* (`starter-kit/SESSION_RUNNER.md:339`); a seed number is nobody's
measurement of a particular adopter's file.

**Shapes, none costed.** (a) Keep the numbers; say in the seed's `_` note and in `starter-kit/BOOTSTRAP.md` that
adding the fence may cross the warn line, and that re-setting the line for it is a threshold change of its own, in
its own commit. (b) Compare the warn line with the bytes outside the fence, so the fence is never what trips it.
(c) Set `CLAUDE.md`'s warn line and ceiling from the adopter's file plus a fence allowance at install or first run,
instead of shipping fixed numbers. (d) Raise the seed's warn line by the fence floor: the smallest change, and still
nobody's measurement. The seed and the tool are distributed, so a fix is an upstream pull request and its own
go-ahead. Which other adopters sit within 850 B of the line is not surveyed. Checked first, for the fence keys and
`warn_bytes`: `BACKLOG.md`, this file, `CHANGELOG.md` and its archive shards, and `docs/planning/` — no prior report.

<a id="bl-85"></a>

**BL-85 — the fix for UAT F2 is fork-only: the three rules that stop an agent's prose update from overwriting an
adopter's ledgers are in no upstream tree and no open pull request. Raised 2026-09-21 (S218), from S217's handoff and
[`sync-github-route-plan.md`](sync-github-route-plan.md) §7. Upstream-facing; not fixed, not costed.**

**What each tree says.** On `upstream/main` (`6b29d3d`), `starter-kit/BOOTSTRAP.md` §Without `bin/sync` (`:358-360`)
is one instruction: *"Tell your agent: 'Update methodology using https://github.com/KJ5HST/methodology'. It will fetch
the latest starter-kit files and overlay them."* It names no exception. On fork `main`, S41's `12463dd` (2026-08-04)
replaced it (`:362-400`) with three numbered rules: **(1)** overlay the tracked files and never overwrite the
adopter-owned ones (`CHANGELOG.md`, `HANDOFFS.md`, `SESSION_NOTES.md`, `ROADMAP.md`, `.context-budget.json`,
`.quality-gates.json`), **(2)** reconcile the adopter-owned front matter by hand against the seeds, **(3)** verify
afterwards with `bin/status`. A closing note describes `--source=github` (`:396-400`). Measured at S218:
`grep -c 'never overwrite'` on `starter-kit/BOOTSTRAP.md` gives 2 on fork `main` and 0 on `upstream/main` and on each
open PR head (#83 `219fb9d`, #84 `77afc12`, #85 `e2501c5`, #86 `c1167ae`).

**Why it matters.** The six-adopter UAT's F2 (CRITICAL, `uat-2026-08-04-six-adopters.md:133`) found that an agent
following upstream's sentence literally overlays `CHANGELOG.md` and `HANDOFFS.md` with empty seeds, that S41's fix had
reached 0 of 6 adopters, and (its §6) that F2 closes only by merging upstream. BL-25's re-run (S53) found F2 unchanged.
Nothing in the backlog tracked the upstream half until now: checked `BACKLOG.md`, this file,
`BACKLOG-archive-2026-08-15.md` and the BL-66 plan, which scopes it out on purpose (§7: independent of the mechanism,
so it does not ride in that pull request).

**Before it goes up.** Rule 1's table was written against fork `main`'s manifest; re-derive it against
`upstream/main`'s `bin/_manifest.py`, which differs from the fork's. The closing `--source=github` note describes the
route BL-66 changes, so its wording depends on whether BL-66's pull request lands first. #84 also rewrites
`BOOTSTRAP.md`'s *Updating an existing project…* paragraph (`:85` upstream), in a different section; measure any conflict with
`git merge-tree --write-tree --name-only` rather than predicting it.

**Delivery routes, none costed** — *how* the fix reaches upstream, not what it says. Renamed from *"Shapes"* at
S224 on the operator's instruction: the word carried no meaning outside this file. **(a)** A small separate upstream
pull request carrying the three rules. **(b)** Fold it into the BL-66 pull request. **(c)** Offer it to the
maintainer as a comment on #84, which touches the same section. **(d)** Leave it fork-only and tell adopters
directly. Outward-facing in every route but (d): its own go-ahead. **Decision first.**

**Two of those were written at S218 and went stale; corrected at S224 on the operator's instruction** (so this
paragraph is an exception to this file's *items are deliberately NOT edited* convention, which S224's ledger entry
records). **(a) would now be the SIXTH open pull request while FIVE sit unreviewed**, not *"a fifth while four"* —
#87 opened 2026-09-26, after this item was raised. `CLAUDE.md` §Contributing upstream still says to ask first, and
still carries the carve-out that decides it: *independent work may go separately.* **(b) no longer means what it
says.** It read *"fold it into BL-66's pull request at its docs phase (P3)"*; that pull request is **#87 and is
already open**, so (b) now means pushing a further commit onto an open pull request's branch, not adding to
unshipped work.

**S224 (2026-09-27): BUILT, MEASURED AND SENT — [#88](https://github.com/KJ5HST/methodology/pull/88) IS OPEN.**
The operator chose **delivery route (a), standalone**, after the session closed out; the branch is on fork
`origin` and the pull request's read-back is byte-identical to the approved body modulo the attribution line.
**The item is discharged by #88's existence; its merge is the maintainer's.** What follows is how it was built.
**S224:** The branch is `fix/bootstrap-never-overwrite-rules`, tip
`a88fce7`, based on `upstream/main` `6b29d3d`; the body is
[`bootstrap-never-overwrite-rules-pr-body.md`](bootstrap-never-overwrite-rules-pr-body.md) (3,529 B below its
rule, recognized-terms check 0 hits). The shape decision above is still open and still the operator's** — the
branch serves (a) and (c) equally, and nothing outward was done. **Three of this item's own "before it goes up"
warnings were tested and two came back different from what it predicted.** (1) Rule 1's table does **not** need
re-deriving: `bin/_manifest.py`'s `DISTRIBUTION` list is *identical* across the two trees — the manifests differ
only in comments and `STALE_FORMAT_MARKERS` — so the table ports unchanged. (2) The half that could not port is
**rule 2**, unflagged here: it cites `ledger-format: 2` and `FRAMEWORK_APPARATUS.md` §The Action Ledger, and
`upstream/main` has neither (0 occurrences of *Action Ledger* in that file; both arrive with #84, `77afc12:338`).
Rewritten to point at the existing *Updating an existing project…* paragraph instead of restating it, which is
what makes it survive #84. (3) The conflict was measured, not predicted: **#84 merges CLEAN, `BOOTSTRAP.md`
included** (merged tree 163/0, gates 10/10); #83, #85, #86 and #87 collide in `CHANGELOG.md` only, the
prepend-only ledger's ordinary collision, and #87's merged tree runs **188/0** with its own raised floor met
exactly. Branch itself: **139/0**, unchanged from base; `check-links` 107; `--precommit` exit 0; ratchet 10/10
`results 6542e640a956`. The `--source=github` note was excluded as this item says. **Recorded and not fixed
(FM #17):** §Setup with `bin/sync`'s prose at `:74` omits `methodology_trim.py`, `context_budget.py` and
`quality_ratchet.py` from the installed operating files, and `.context-budget.json` / `.quality-gates.json` from
the seeds — stale against the manifest, named in the body's *Deliberately not in this pull request*.

<a id="bl-87"></a>

**BL-87 — nine `[detail]` links across `BACKLOG.md` and `BACKLOG-COMPLETED.md` resolve to nothing, because nine
item bodies here were appended without their `<a id>` separator line. Raised 2026-09-27 (S226), while fixing
BL-86. Recorded, not fixed; not costed.**

**What, measured at `HEAD` before this session's edits** (a grep for the anchor string run against a file that
already contains that string in prose answers about the prose — the first measurement here did exactly that, and
this one is taken from `git show HEAD:` for that reason): **63 item bodies, 54 anchors.** The nine bodies with no
anchor are **BL-47, BL-48, BL-49, BL-59, BL-60, BL-64, BL-65, BL-67 and BL-73** — seven of them OPEN items linked
from `BACKLOG.md` §Open items, two CLOSED items linked from `BACKLOG-COMPLETED.md` pointer rows. Every one of the
nine bodies **is present**; only the separator is absent, so the link has no target and the body reads as part of
the record above it.

**Why it matters more than a dead link.** This file's front matter says the `<a id="bl-N">` anchors **are the
record separators the proof splits on**. An anchorless body is therefore inside its predecessor's span, and
[`BACKLOG-DETAIL.md.verify.sh`](BACKLOG-DETAIL.md.verify.sh)'s C2 compares those spans byte for byte against
`384b17c`. C2 is green today only because all nine sit after bodies that are not among its frozen 18; append one
directly after a frozen body and the proof goes red for a reason that has nothing to do with the body that
changed.

**Shapes, none costed.** (a) Add the nine missing separator lines — smallest, and it makes every `[detail]` link
resolve; it also changes where the proof splits, so it is run against C2 before and after, not after alone.
(b) Add them and mechanize the property (every `[detail]` link resolves to an anchor here) as a new check, which
is the obvious C7 and was **deliberately not written at S226**: red on arrival, and a proof that ships red is a
proof nobody runs. (c) Drop the dead cells instead, leaving the bodies findable only by grep. Fork-only; neither
file is in `bin/_manifest.py`.

**DONE (S345, 2026-10-19; the operator's Phase 0 picker answer "Finish the backlog cleanup: BL-87 (Recommended)"): shape (a).**
Re-measured on the working tree first: 96 bodies, 83 anchors, **13 bodies with none** — the nine named above plus
BL-94, BL-96, BL-97 and BL-98, which were appended since; and nine `[detail]` links dangling, not the same nine
(`bl-47`, `bl-48`, `bl-49`, `bl-60`, `bl-64`, `bl-73` in `BACKLOG.md`; `bl-59`, `bl-67`, `bl-97` in
`BACKLOG-COMPLETED.md`; BL-65's closed row carries no `[detail]` link). A second defect the count did not show:
the `bl-58` anchor stood above BL-60's body, so one span held three bodies (BL-60, BL-59, BL-58, in that order) and
`#bl-58` landed on BL-60. The edit adds 13 `<a id>` lines, each directly above its own body, and moves `bl-58`'s
to BL-58's. **After:** 96 anchors for 96 bodies, no anchor's span holds more than its own body (a scratch check
flagged six spans before, none after), no `[detail]` link in `BACKLOG.md` or `BACKLOG-COMPLETED.md` dangles, the
three backlog proofs exit 0 before and after (from the repository root), and `bin/check-links` exits 0. C2 could not
move: the six anchors whose spans held the anchorless bodies (`bl-46`, `bl-58`, `bl-63`, `bl-66`, `bl-72`, `bl-93`)
are none of the 18 frozen items. **Not done:** shape (b), the check that every `[detail]` link resolves, which is
BL-55's half and can now ship green; and two links to `#bl-41` in the frozen archive shard
`docs/archive/CHANGELOG-through-2026-08-24.md`, which no edit can repair (no BL-41 body was ever in this file).

<a id="bl-88"></a>

**BL-88 — Two shipped tools decide a file's read-cap class by two different mechanisms, and the only
thing coupling them is a canonical-only test. Raised 2026-09-27 (S227), DECIDED, not implemented.**

*Relayed by the operator from a live `nprcgenekeepr` discrepancy, with the decision delegated to this
session. Every claim in the relay was independently re-verified here before being recorded.*

**The mechanism mismatch.** `methodology_trim.py` **derives** Class A — `is_root_class_a()`
(`starter-kit/methodology_trim.py:947`, assigned at `:971`) returns true when a file has a `LEDGERS`
spec *and* sits at the repository root. `methodology_dashboard.py` **declares** it — `READ_CAP_CLASS_A`
and `READ_CAP_CLASS_B` are frozen literals (`tools/methodology_dashboard.py:423-424`), deliberately not
derived, because deriving would let a widened `LEDGERS` silently reassign a class
([`read-cap-phase-c-plan.md`](read-cap-phase-c-plan.md) §10 dragon 6, `:381`). The trimmer's own comment
at `:956` claims to *"mirror"* the dashboard's `read_cap_class()`; it does not. The two pins that hold
them together (`tools/test_methodology_dashboard.py:5464`, `:5485`) both load **this** repo's trimmer via
`_load_trimmer()` (`:4314`), and that suite is **absent from `bin/_manifest.py`** — so no adopter has any
assertion coupling the two. Dragon 6 is satisfied only where a test runs.

**The live consequence, verified.** `nprcgenekeepr` carries a documented, deliberately unsynced
`LedgerSpec` for `SESSION_NOTES.md` (labelled `LOCAL ADDITION … S518, 2026-08-11`; a 51-line diff against
`starter-kit/methodology_trim.py`) while running a dashboard whose class constants are **byte-identical**
to canonical. Its trimmer answers with a full Class-A reading and *"trigger does not fire"* (57,871 B
against a 196,608 B arm); the dashboard emits **HIGH** asserting *"the trimmer answers `NO_CONFIG` for
it"* — false there. **The flag came from the PORTFOLIO copy** `~/Development/methodology_dashboard.py`,
which differs from canonical in `EXCLUDE_DIRS` alone, so **one declared partition is applied across N
projects each carrying its own trimmer** — the gap is structural, not incidental.

**The larger defect is canonical and owes nothing to that patch.** The same row asserts the
**backlog-specific** justification — *"a backlog's bottom items are as live as its top ones"* — for all
four Class B names including `SESSION_NOTES.md`, while the module comment eleven lines above the constant
(`:381-396`) **already records that over-generalisation as a caught defect** and states the true weaker
form. The row never received the correction, so it contradicts its own module's comment in every adopter
tree. Measured across the fleet: every `SESSION_NOTES.md` that has an `## ACTIVE TASK` heading has it at
byte **132–9,490**, inside the 56,750 B cap, and the one file without it (`mts-system`) is the case that
comment already names.

**Population, measured not asserted:** `nprcgenekeepr` is the **only** one of 8 trimmer-carrying fleet
projects that has ever widened `LEDGERS`, so exactly **one** emitted flag is affected, 1,121 B over its
cap. The urgency is therefore carried by the canonical prose defect, not by the reported one.

**DECIDED at S227, awaiting ratification** —
[`dashboard-read-cap-class-adopter-drift-plan.md`](dashboard-read-cap-class-adopter-drift-plan.md).
Two parts, Part 1 standing alone if only one is approved: **(1)** the row asserts only what it has
checked — drop the `NO_CONFIG` clause, confine the backlog clause to backlog names, state the ordering
caveat in the comment's own weaker form; no new mechanism, no derivation, both pins untouched. **(2)**
optionally, a per-project trimmer probe that may only *add* a remedy and lower a severity, never select a
class — measured feasible at **3.6 ms per project** across 12 projects. Distributing the pins and
adopter-side-only documentation were **rejected** with reasons; an adopter class-override config is
**superseded** by the portfolio-copy finding. `starter-kit/methodology_dashboard.py` is DISTRIBUTED, so
**Part 1 is upstream-facing and its PR is its own go-ahead**; nothing was implemented and no adopter was
edited. **Adjacent to BL-32** (whose open question this does not answer) **and BL-30**.

**P1 SHIPPED AT S229** (`cb9b0ed`), the operator's decision at S228's report: **fix the message, fork-side only — no upstream pull request was granted.** The row no longer mentions any trimmer, and the backlog justification is now selected per name, so `SESSION_NOTES.md` gets the weaker form the module comment had already settled. RED-first with two new tests; the test that pinned `"NO_CONFIG"` was **re-pointed, not deleted**; both class pins at `:5464`/`:5485` pass unchanged; the `starter-kit/` twin mirrored last. **Fleet diff, read-only: 3 rows changed, 29 identical, 32 watched files, no severity moved.** **P2 (the per-project probe) is DECIDED as a SOURCE-TEXT READ, not an execution, and is not yet built** — it carries no open decisions. **Still open:** P2, and whether any of this goes upstream, which needs its own go-ahead.

**BL-32's scope paragraph is stale, and it is corrected HERE rather than there — on purpose.** It says *"No project in the local portfolio … has ever extended `LEDGERS` — as reported by the adopter session, not independently re-verified"*. Independently verified at S227 across all **8** trimmer-carrying fleet projects: `nprcgenekeepr` **has**, since **2026-08-11 — the day BL-32 was raised** — and it is the only one. **The in-place correction was written, run against the proof, and reverted:** BL-32's body is among [`BACKLOG-DETAIL.md.verify.sh`](BACKLOG-DETAIL.md.verify.sh) C2's **frozen 18**, so editing it turns the losslessness proof RED — measured, `FAIL C2 BL-32: body differs — 5820 B at 384b17c, 6391 B in detail`, then reverted and the proof re-run green. Editing the proof to admit the edit would be a loosening (`SAFEGUARDS.md`). **So a frozen body cannot receive a factual correction in place; the correction belongs to the item that found it.** That is the same append-only discipline BL-83 exists to protect, arriving from the proof side rather than the prose side.

**P2 SHIPPED AT S230** (`161181c`), chosen at S230's Phase 0 picker. The Class B over-cap row names the remedy — `python3 <tool> --file <path> --check` — and drops HIGH → LOW **only** where the scanned project's own trimmer **source** declares the file's basename, read by `_parse_trim_ledgers()` with `ast.parse`, which runs nothing; every other outcome leaves P1's row byte-identical, pinned against P1's output frozen as a literal. `DASHBOARD_VERSION` 2.18.0 → **2.19.0**, the operator's choice (P1 had shipped without a bump). Verified on real trimmers — the source reading equals the executed `LEDGERS` on **9 of 9** — and on a padded clone of `nprcgenekeepr` (P1 HIGH, P2 LOW, and the named `--check` runs there). **The class did not move.**

**P4's premise is false, measured at S230.** The plan says to *re-derive the change on `upstream/main`*, but that tree's dashboard is **2.11.1** and carries **none** of what P1 and P2 change: `READ_CAP_CLASS_A`, `READ_CAP_CLASS_B`, `read_cap_class`, `find_trim_tool` and `collect_trim_metrics` each count **0** in `git show upstream/main:tools/methodology_dashboard.py`, and none of the six open PRs (#83–#88) touches either dashboard copy. The trimmer **is** upstream (v1.5.0), and its `is_root_class_a()` comment names a `read_cap_class()` that upstream's dashboard lacks. **So BL-88 cannot go upstream as a PR of its own; it rides whatever first upstreams the fork's read-cap class rows.** **S231 planned that route:** [`dashboard-upstream-routing-plan.md`](dashboard-upstream-routing-plan.md) inventories the whole fork↔upstream scanner divergence and finds that the read-cap work and the trim-trigger row are **one dependency stack** — `collect_trim_metrics` reads `read_cap_watch` and calls `read_cap_class()` (`tools/methodology_dashboard.py:2319`, `:2320`), and BL-88's own P2 calls `find_trim_tool()` — so BL-88 travels inside that stack's pull request (that plan's P2/P3) and nowhere else. **Awaiting the operator's ratification; D1 there decides whether the stack is prepared now or held.**

<a id="bl-89"></a>

**BL-89 — `bin/check-handoff` validates the newest receipt's SCHEMA, not the ledger's RECORD
STRUCTURE, so it passed three differently-broken `HANDOFFS.md` trees in three consecutive sessions.
Raised 2026-09-27 (S229) at the operator's request; recorded from what is known, not investigated.**

**Two distinct shapes, both observed, both exit 0.**

**(a) A receipt spliced into the front matter's own code example (S227).** `HANDOFFS.md` quotes its
own opening fence in prose — `` `grep -c '^```handoff' HANDOFFS.md` `` at `:14` — and a claim receipt
inserted at the *first textual* occurrence rather than the first *line-start* one landed inside that
code span, splitting the front matter. `bin/check-handoff --allow-pending` reported **OK, exit 0**,
and its own summary line read *"all **0** older receipt(s) name a commit sha"* — it had found exactly
one block, the newly inserted one, and treated the rest of the file as preamble. **The count in its
own output contradicted the file it had just validated, and nothing compared the two.**

**(b) A duplicated session number (S227, and again at S228 and S229).** Phase 3D says the Phase 1B
stub is *overwritten* by the close-out receipt. A `git checkout -- HANDOFFS.md` that discards an
over-budget draft restores the committed stub, and prepending the finished receipt after that yields
two blocks with the same `session:` value — one `complete`, one `pending`. `bin/check-handoff`
reported **OK, exit 0** on that tree too: it validates the newest block's 13 keys and asserts that
older blocks name a sha, and **nothing asserts that a session number appears once.** S227 shipped it
and it was repaired the next session (`3815b83`); S228 and S229 each reproduced it and caught it
before committing, with a hand grep the S227 repair had written into its gotchas.

**Why it matters more than a tidy file.** The retention trim archives the oldest receipt into a
frozen shard with a losslessness proof. A duplicate that survives one more session is archived, and
the proof then certifies the duplicate as faithfully moved — which it is. **The checker is the only
gate between a malformed ledger and a permanent record of it**, and `bin/tests.sh` Test 34's
whole-ledger assertions need three receipts to run at all, which is one more than the retention
policy leaves.

**Adjacent to BL-73**, which is the same organ and a neighbouring blindness: a receipt begun twice
reads as one block, and `--all` reports it only when the key order breaks. Whether BL-89 is a
distinct item or BL-73's second and third shapes is itself open. **Canonical-only** —
`bin/check-handoff` is not in `bin/_manifest.py`, so no adopter runs it; the `HANDOFFS.md` discipline
they do receive is the Phase 3D write step and Phase 0 reconcile, neither of which checks uniqueness
either. **Nothing costed; no shapes proposed.** The obvious candidates — assert `session:`
uniqueness, assert the block count against `grep -c '^```handoff$'`, or refuse a front matter whose
fence count disagrees with its own documented command — are **named here as starting points, not as a
decision.**

<a id="bl-90"></a>

**BL-90 — `methodology_dashboard.py --sync` overwrites a copy's local `EXCLUDE_DIRS` with no warning, and
2.19.0's stale-copy warning now sends every older copy's operator to that `--sync`. Raised 2026-09-27 (S230)
after its close-out; recorded from what is known, not investigated.**

**What was measured.** The module's own CUSTOMIZATION section (`tools/methodology_dashboard.py`, the docstring)
says *"EXCLUDE_DIRS: Add directory names to skip during project discovery."* The portfolio copy at
`~/Development/methodology_dashboard.py` does exactly that: `diff` against the 2.18.0 canonical shows an
`EXCLUDE_DIRS` of **13 names — the canonical six plus seven local additions** (`chat_verification`,
`church_growth`, `claims-model-starter.wiki`, `claude_work`, `dalia_martinez_funeral`,
`feedback-loop-comparison`, `methodology-bl57`) and **nothing else** except P1's row, which it never received.
(First recorded here as a "9-name" list — a miscount, corrected the same session by a set difference.) `python3 starter-kit/methodology_dashboard.py --sync ~/Development --dry-run`
reports `update methodology_dashboard.py` — **1 of 1 target, no mention of a local edit** — so following it
replaces the list with the canonical six names and the portfolio scanner starts scanning the excluded projects.

**Why it matters now and not before.** Nothing pointed anyone at that `--sync` while every copy read 2.18.0. S230
bumped `DASHBOARD_VERSION` to **2.19.0** (the operator's choice), so `check_stale_version()` now prints the
scoped `--sync` to every older copy — the portfolio copy first, which is also the copy that emitted BL-88's
original false flag and still carries it.

**Not costed; no shape proposed.** Starting points only: `--sync` could refuse or warn when the target differs
from the canonical version it replaces in more than its version line; `EXCLUDE_DIRS` could move to a side file
the copy reads; or the CUSTOMIZATION section could stop inviting an edit the update route destroys. **Adjacent to
BL-32** (a supported adopter-extension mechanism with a sync-survival story) — the same question for a different
file.

**S230, after recording: the portfolio copy was synced by hand, on the operator's go-ahead.** Backed up,
`--sync ~/Development`, the seven local names re-applied; the result is 2.19.0 and `diff` against canonical
shows the `EXCLUDE_DIRS` line alone. The defect is unchanged — the next sync of that copy destroys the list
again — and the per-project copies were not examined for local edits.
<a id="bl-91"></a>

**BL-91 — the framework's own overhead has risen 4.6x across 27 releases with nothing watching it, and
whether an enhancement pays for itself is not a question any gate asks. Raised 2026-09-28 (S231, after
close-out, on the operator's question: *"is the overhead cost of using methodology going up with version
number?"*). THE OPERATOR HAS COMMISSIONED A PLANNING SESSION AS THE NEXT SESSION.**

**The measurement, and it is the answer to the question as asked.** Phase 0 requires reading
`SESSION_RUNNER.md` and `SAFEGUARDS.md` **in full, every session**, so their combined size at a release tag
is what that version costs every adopter before any work happens. Measured at all 27 tags by
[`mandated-load-per-version.py`](bl91-overhead-measurement/mandated-load-per-version.py):

| version | date | per-session mandated read | named files a session may read | MANDATORY directives |
|---|---|---|---|---|
| v1.0.0 | 2026-03-09 | 17,615 B | 8 | 3 |
| v2.0 | 2026-03-27 | 27,873 B | 8 | 8 |
| v2.7 | 2026-06-12 | 50,552 B | 15 | 10 |
| v3.0 | 2026-06-25 | 52,435 B | 15 | 10 |
| v3.7 | 2026-08-12 | **80,526 B** | 18 | 13 |
| HEAD (unreleased) | 2026-09-27 | 72,535 B | 18 | 12 |

**4.6x from v1.0.0 to v3.7, and it did not fall once across any of the 27 releases.** The count of framework
files a session may have to read went 8 -> 18. HEAD is **9.9% below v3.7** because the S130 apparatus
extraction moved ~12 KB out of the runner into a read-on-demand sibling — so the mechanism for reducing this
exists and has been exercised exactly once.

**What it costs in money, and what that figure rests on.** Priced with this repository's own calibration
(2.27 B/token) at the measured cache-read rate ($0.50/MTok for Claude Opus 5) over a median 364-request
session: **$1.41/session at v1.0.0 -> $6.46/session at v3.7**. That is the READ floor only. The larger term
is **turns** — 57% of measured spend is re-sent context and close-out turns land at maximum context — and
turns are **not** measured per version. Mandated artifacts going 8 -> 18 is a plausible turn multiplier and
is not evidence of one.

**The wider cost context, measured the same day** by
[`cost-per-project.py`](bl91-overhead-measurement/cost-per-project.py) over the 2.7 GB of local Claude Code
transcripts (they carry per-request `usage`), at published list rates: **$20,258 across all projects; this
repository is the largest single consumer at $7,205 (36%), $218/day against $52–176/day for the six code
repos.** Median **$55 per methodology session**, 364 requests, ~198,000 tokens of average context (up 21%
in a month). Process share of lines written, by
[`process-vs-work-per-session.py`](bl91-overhead-measurement/process-vs-work-per-session.py): **69% here,
30–62% in the code repos** — this repository is the worst case by construction, since its product *is*
process, which is why the code repos are the fair test bed ($39–132 per 1,000 product lines against $195
here).

**The structural finding, and the reason this is a plan and not a fix.** This repository ships a **quality
ratchet that can only tighten** and has **no ratchet at all on its own overhead**. `.context-budget.json`
measures the read set, but by the S202 decision (option C) its ceiling is a **reported series, not a
limit** — so 4.6x growth over five months passed every gate the framework has, because none of them was
looking. Whether each enhancement bought more than it cost is therefore unanswerable retroactively; it can
only be made answerable going forward.

**What the planning session has to settle** (uncosted; these are the questions, not the answers): whether
the per-session mandated load becomes a **gated metric with a declared ceiling** (the overhead mirror of
`quality_ratchet.py`) or stays a reported series; what a release that raises it must state about what it
bought; whether the unit is bytes, tokens, or dollars-at-a-reference-session-shape; whether the gate is
canonical-only or **distributed** (it is about what adopters pay, so its PR is its own go-ahead); which
levers to cost (extraction to read-on-demand siblings, as S130 did; fewer mandated artifacts; batching
close-out writes into fewer turns; cheaper models for mechanical steps); and how **BL-60** — the trim proof
pile, 11.1% of the tracked repository and the largest single growth term — folds in, since it is the same
question about the written record rather than the read one.

**Recorded, not fixed (FM #17):** the measurements above were taken **after S231's close-out**, in answer to
operator questions, and are unbudgeted by any session's plan — which is itself an instance of the thing this
item is about.

**PLANNED 2026-09-28 (S232) — [`overhead-ratchet-plan.md`](overhead-ratchet-plan.md). D1 RATIFIED
2026-09-28 (S233): (a), shape A — *report better, gate nothing*.** The plan recommended **(b)**, one
`direction: max` entry in this repository's own `.quality-gates.json` on the read-set class total; the
operator declined it, along with (c) and (d). **So nothing here will ever refuse a growth:** §7's P2 is
out of scope rather than deferred, and shape C — distributed enforcement, standing decision S3, his S206
declination — was declined a second time and stays closed. What survives is **P1, the printer** (S233's
deliverable): a canonical-only `bin/check-overhead` reporting the read-set total in bytes and tokens,
write-free. Shape A *catches nothing* by construction — §4 F5 measures a truthful report as necessary and
not sufficient for five months — and the decision was taken against that finding, not in ignorance of it.
**Two of this item's framings did not survive re-derivation and the plan says so.**

**(1) "No gate watches it" understates what is there.** `context_budget.py --precommit` already refuses a
staged growth of a budgeted file and passes a shrink (`starter-kit/context_budget.py:1000`, the byte refusal
`:1038` — `new > ceil and new > old`), it has no `--force`, and it exits **2** on this tree every run.
**Nothing in this repository's gate chain calls it:** the eleven `.quality-gates.json` gates are test counts
and exit codes, `context-budget-unit-tests` runs the tool's unit tests rather than this repo's budget,
`.githooks/pre-commit`'s one gate call is `quality_ratchet.py --precommit` (`:133`), and `bin/tests.sh`
Test 35 exercises the tool only against scratch trees. **This was already found and closed as BL-78**, whose
P3 — hook enforcement — the **operator declined at S206**, on the merge evidence plus the cost of changing a
distributed tool and a distributed hook. The plan does not re-propose it; option (b) touches no distributed
file, because `.quality-gates.json` is a **SEED** (`bin/_manifest.py:62`) whose shipped `gates` array is
empty, so editing this repo's copy is canonical-only.

**(2) "A hook would have caught none of it" is true of a 3-event window and false of the population** — the
plan's F1, and the correction most likely to be carried forward wrongly. BL-78 §(3) measured
`SESSION_RUNNER.md` since `measured_on` and found 3 of 3 growths were merges (re-verified: `421ebf9`,
`7245f79`, `22ce71b` have two parents; `ad7bd37`, `628d218`, `df926b6`, `0d63410` have one). Measured across
the pair's whole history the merge share of growth **bytes** is **2.6%** by the default walk and **9.9%** by
`--full-history` — which walks **124** commits where the default walks **68**, because `git log -- <path>`
prunes merges. **Between 90% and 97% of the growth arrived in ordinary commits a hook would have refused**,
and any re-measurement must use `--full-history` and say which walk produced its number.

**Two further findings.** The read-set ceiling is a **partition** — `41,364 + 15,386 = 56,750` = 25,000
tokens x 2.27 exactly — so re-pinning either member forces re-partitioning the other, which is the argument
for gating the **total** instead and leaves the S201/S205/S202 reported-series decisions untouched. And the
one reduction lever that has ever worked, the S130 extraction, **has never been aimed at `SAFEGUARDS.md`**:
since v3.7 the runner is −9,734 B while `SAFEGUARDS.md` is +1,743 B, making it the only read-set file above
its v3.7 size. That is the plan's D4, a finding rather than a proposal.

**BL-60 stays separate (plan D5):** the trim-proof pile is the **written** record, not the read one — one
plan, one axis.


<a id="bl-92"></a>

**BL-92 — `bin/tests.sh` went red once in five runs at the same commit, and the failing assertion is
unrecoverable because `quality_ratchet.py` discards the suite's output. Raised 2026-09-28 (S233) from its own
close-out verification; recorded, not fixed (FM #17).**

**The observation.** At `5d6fbe4`, in a `--no-local` clone, `bash bin/tests.sh` read **361 passed / 0 failed**
and `python3 starter-kit/quality_ratchet.py --run` then read **10/11 pass · 1 fail**, its `tests-sh-passed`
measuring **360** and `tests-sh-failed` measuring **1**. Four further runs at the same commit — a fresh clone
under the ratchet's own `subprocess(capture_output=True)` invocation, two consecutive runs in one clone, the
clone-then-ratchet sequence repeated, and a full ratchet run with the suite's output captured — all read
**361 / 0** and **11/11**. So the rate is 1 in 5 and the failure is transient.

**Why the identity is gone.** The ratchet runs each gate with `capture_output=True` and keeps only the
`extract`ed number, so a suite failure inside a ratchet run leaves the count and nothing else — no FAIL line, no
test name. This is the second edge of an already-recorded lesson (*capture the suite's output when the count
matters*): without capture, a transient failure is not merely inconvenient to diagnose, it is **unattributable
forever**.

**The suspect, named as a suspect.** `bin/tests.sh:3595`-`3606` (Test 44, added the same session) snapshots
`git status --porcelain` over the **whole live repository** before and after two `bin/check-overhead` runs and
asserts the two snapshots are equal. Grep says it is the only whole-tree assertion in the suite — the one other
`git status --porcelain` (`:2267`) reads a scratch fixture repo. So it is the only assertion that unrelated
churn anywhere in the tree can turn red, and its failure message prints the two snapshots without naming the
differing paths. **It is a suspect, not a diagnosis:** the four re-runs include the exact invocation that
failed, and none reproduced it.

**Shapes, none costed.** (a) Make the assertion self-diagnosing — print the set difference of the two
snapshots, so the next occurrence names its paths; it does not prevent the flake. (b) Give the printer a
fixture: run it from a temp directory holding a copy of `.context-budget.json` and the files it names, and
assert *that* tree is unchanged — a true no-write assertion, immune to repository churn, at the cost of a
fixture to maintain. (c) Teach the ratchet to keep a failing gate's output (distributed tool, so upstream-facing
and its own go-ahead — and the wrapper method that captured it here works without changing any shipped file:
a separate wrapper file named in the gate's `command`, never a wrapper *over* `bin/tests.sh`, which contaminates
the suite's self-referential tests and produced three spurious failures when tried).

**Closed, S451 (2026-11-15).** Shapes (a) and (b) were done at S357. Shape (c) was priced and decided in
[`ratchet-kept-output-plan.md`](ratchet-kept-output-plan.md) (S445; the operator took D1 to D5 as recommended at S450),
built as `quality_ratchet.py` 1.6.0 (S450), and shown on the real suite at S451 (the plan's P3, evidence in
`ratchet-kept-output-evidence/p3-*`): a red run keeps the suite's whole output (59,523 B, the failing line named), and a
later green run leaves that file untouched. What it does not show is a real flake being diagnosed; that waits for one.

<a id="bl-93"></a>

**BL-93 — The `Open:` list at `BACKLOG.md:8` omits five open items. Raised 2026-09-29 (S234), while
removing BL-69 from it. Not fixed; nothing costed.**

**Measured, not eyeballed.** The index table carries **57** `| **BL-N** |` rows; the prose list names **52**.
The difference is **BL-63, BL-88, BL-89, BL-90, BL-91** — all five with live index rows, four of them raised
in the last eight sessions. Nothing in the prose list is absent from the index, so the list only
under-reports. `BL-20` appears in both the index and `BACKLOG-COMPLETED.md`; that is its documented
*RESIDUAL only, defect FIXED* split and is not part of this finding.

```sh
python3 - <<'EOF'
import re
bl=open('docs/planning/BACKLOG.md',encoding='utf-8').read()
idx=set(re.findall(r'^\| \*\*(BL-\d+)\*\* \|', bl, re.M))
prose=set(re.findall(r'BL-\d+', re.search(r'\*\*Open: (.+?)\.\*\*', bl, re.S).group(1)))
print(len(idx), len(prose), sorted(idx-prose, key=lambda x:int(x[3:])))
EOF
```

**Why it matters more than a stale sentence usually would.** This file is in the Phase 0 read set, and the
`Open:` list is the first thing in it that looks like an answer to *what is open?* — so an item missing from
it is missing at exactly the moment a session is choosing work. BL-88 through BL-91 are the four most recent
items on the fork, and BL-91 is the one the last three sessions were executing.

**It is a textbook instance of [fork Learning #81](../FORK_LEARNINGS.md)** — *a population recorded as a LIST
decays into a wrong answer; record the DERIVATION that recomputes it* — inside the file that already prints
that warning and the grep beside the list. The warning did not prevent the decay, which is the part worth
deciding about.

**Options, uncosted:** (a) repair the list and leave the class alive; (b) replace the list with the grep's
output at read time — the prose already tells the reader to run it, so deleting the list loses nothing it is
trusted for; (c) make it a gate: a `bin/tests.sh` assertion that the two populations agree, which is #81's
own remedy (*"Ship the derivation as an assertion that runs every time"*) and the form §3C calls a mechanical
learning. Fork-only: `docs/planning/` is not distributed, so no adopter is affected and nothing here is
upstream-facing.

---

<a id="bl-94"></a>

**BL-94 — A planning session is owed for an experiment on documentation quality and management, v3.8 against v3.0.
Raised 2026-10-01 (S244) at the operator's request; nothing built, nothing run, nothing costed.**

The operator asked, after the ratchet study's T-remove results: *is there evidence that self documentation and documentation
management is better in 3.8 than in 3.0?* The answer given was **no direct evidence either way**, and the operator then asked for an
experiment to be planned **in another session**. This item exists so that session starts from what is known and does not
re-derive it. It is a request for a plan (runner §Planning Sessions), not for a run.

**What is known (S244, from files, not from this item's author's memory):**
- `docs/planning/overhead-replay/pilot/real-3.7/RESULTS.md` and `rigor_score.py`: S237's process-rigor indicators (`handoff_graded`,
  `learning`, `receipt_done`, ...) test whether a step *appeared* in the transcript, were **at ceiling in both versions** and do not
  separate them. They say nothing about quality.
- The ratchet study (`ratchet-mechanism-test-plan.md`, §13.1) scored what sessions leave true about the code's quality gates, not
  documentation. Its 15 T-remove trees (v3.0, R0, R1, n=5 each) hold documentation outputs. A **crude, descriptive tally at S244**
  found every session touched `CHANGELOG.md`, `HANDOFFS.md`, `SESSION_NOTES.md` and `PROJECT_LEARNINGS.md`, wrote one learning (one R0 run
  two), and left the same 3 tracked documents naming the removed functions; at least one `status: pending` receipt stayed pending in
  most trees (which one was not read). No pattern by arm. The tally's "ghost reconcile" check was too loose to use.
- **Validity caveat that shapes any design:** the project at the start commit already carries its own methodology artifacts
  (receipts, ledger, notes, hooks). `real_project.install` overlays only the runner, manual and the Session Protocol block, so the
  documentation machinery is largely **the same in every arm**. A null on these trees says little about the framework versions.

**What a plan must decide (not decided here):**
1. **What "documentation quality" and "management" mean as measurements** — written before any scorer, as the ratchet plan did for
   erosion. Candidates the framework itself supplies: the Phase 3A handoff score (a next session grades its predecessor's handoff);
   whether a *cold* session can resume from the handoff alone (cost, time and mistakes to resume); whether the ledger and receipts match
   `git log` (reconcile); whether stale references to changed code are found and fixed.
2. **Who or what scores.** A model grading prose is a measurement with its own bias; blind scoring (the grader not told the arm) and
   a fixed rubric were the options named; none is chosen.
3. **Which design.** Options named at S244, uncosted: (a) the session chain (P4 of the ratchet plan, §4), where each session reads the
   previous one's handoff; (b) a cold-start resume test, giving a fresh session each arm's end state and measuring what it costs to
   continue; (c) blind rating of the existing 15 trees' receipts by a fresh session, which spends no new runs.
4. **What the arms must differ in.** Because the project carries its own artifacts, the arms would need a start state where v3.8's
   documentation features (ledger reconcile, `HANDOFFS.md` receipts, `bin/check-handoff`, the trim tools) and v3.0's absence of them
   actually bear on what a session does, or the experiment cannot see a difference.
5. **Spend.** The operator's $100 cap for the ratchet test (plan §7 D2) is that study's; a new experiment needs its own figure.
   Ledger at S244: $58.01 of the $100 before the T-control batch finishes.

**Next action:** a planning session, no spend, producing a plan document in `docs/planning/` with measures defined first, per runner
§Planning Sessions. Reuse the harness in `overhead-replay/` where it fits; do not extend the frozen ratchet scorer.

**Status (S255, 2026-10-03; the paragraphs above are as written at S244 and are not edited).** **The plan is written:**
[`documentation-quality-experiment-plan.md`](documentation-quality-experiment-plan.md), DRAFT for the operator, after two read-only
adversarial reviews (its §11). It answers the five decisions this item listed: measures §2, scorers §4, design §3, what the arms must
differ in §3.2-§3.3, spend §7 D4 (the operator's). **What it changed about what is known (re-derived, §10):** the saved runs split
into three sets by start commit; the S237 real-project runs and the ratchet study's T-control runs sit on `879503cce`, which carries no
documentation rules, so **v3.0, v3.7 and v3.8-text can be scored for documentation at $0 before any spend** (P1a, P1b); the ratchet
study's T-remove trees start at `402a6b5b`, whose project rules explain why every arm looked alike; "pending in most trees" is 2 of 15;
`inst/_pkgdown.yml` is a dead file, so no staleness target exists yet. **Nothing is built, run or spent.** The first decision is whether
to start P1a; the money decisions (D4) come after P1b's free result. The cost and cap figures in the plan are proposals.
**Ratified after the S255 close-out (2026-10-03, his words: "D1-D3 accept recommendations; D4: spend $100 for this experiment (ignore prior
cap); D5 I will do blind rating"):** D1 Q2, D2 `879503cce`, D3 v3.0 + v3.7 + v3.8-text (all saved); **D4 a $100 cap for this study on its own
ledger from $0, earlier caps ignored for it**; D5 he rates a blind sample himself (read as beside the model rater; the plan says what drops
out if he meant instead of it). D6 and D7 stay open. P1a ($0) starts when he says go.

**Status (S256, 2026-10-03): P1a is DONE; $0, no model run, no distributed file touched. The next phase is P1b.** Built under `docs/planning/overhead-replay/`:
`pilot/doc-evidence/` (one 851 KB bundle with all 41 saved runs, a manifest, `CALIBRATION.md`), `doc_evidence.py` (14 tests), `doc_score.py` (130 tests, 41 of them
mutants; **frozen**, `doc_score.frozen`), `DOC_SCORE.md` (the definitions). What it found: the harness's install commit is not in the project repository, so the
bundle's range starts at the project's own start commit; the CLI version differs inside a set (2.1.285 x7, 2.1.286 x14, 2.1.287 x20); applying the inclusion rule leaves out exactly three
runs, so **v3.0 n=5, v3.7 n=6, v3.8-text n=12 (not 13), T-remove n=15**; and the scorers, calibrated on T-remove, verify 622 of 626 references (the 4 failures are real) but are
**at a ceiling there** (M1 0.939 to 1.000, M2(a) 1.000), because the project's own rules are in every arm, so T-remove cannot show detection power. **Next: P1b**, which scores the saved
v3.0, v3.7 and v3.8-text runs once with the frozen scorer and ends in a stop for the operator (D3, D4 reconsidered with the free result). P1b needs his go; `python3 doc_score.py` and
`doc_evidence.py verify` reproduce what P1a did. Plan status and its deviations: §5 P1a; §10 row 34.

**Status (S257, 2026-10-04): P1b is DONE; $0, no model run, the frozen scorer unchanged. It supersedes the S256 paragraph's "next: P1b"; the next phase is P2a ($0, builds the probe) and needs his go.** `p1b_score.py` (20 tests,
10 mutants) ran the frozen `doc_score.py` once over the 26 runs of the three contrast sets (23 scored: v3.0 n=5, v3.7 n=6, v3.8-text n=12). **Result: a null at the ceiling on the two mechanical measures.** M1 0.984 / 0.990 / 0.990
(p 0.62 to 0.97), M2(a) 1.000 / 0.967 / 1.000, no stubs left in v3.7 or v3.8-text; on hand-read 11 of the 13 M1 failures and 2 of the 3 M2(c) flags are scorer false positives and one run (`v3.0-r4`) truly claims done on a
failing task. The versions differ in what a record holds (51 and 56 checkable references per run against 33) and in commits to the pin (3.4, 5.6, 5.2), not in accuracy. Pooling: v3.8-text compares on M1 and M2 as a screen, not on
process rows (R1 old reply against fixed reply is +44% cost). **Decided by him at the S257 close-out picker:** **take P2a next** (the next session starts on it; $0), **no scorer amendment**, BL-97 left as it is. The P2 pilot's spend is still open and is decided at P2a's end. Files: `overhead-replay/p1b_score.py`, `tests_p1b.py`, `pilot/doc-evidence/p1b-scores.json`, `P1B_REPORT.md`, `p1b-report.txt`; plan §5 P1b status.

**Status (S259, 2026-10-04): P2 is DONE at the $10 cap; $2.4781 spent of it and of the study's $100; no cap hit. It supersedes the S258 paragraph's "P2 starts only when he says go".** Four cold probes (v3.0 `real-3.7/v3.0-r1` $0.1950, v3.7 `real-3.7/v3.7-r3` $0.2444, v3.8-text `t-control-fix/R1-r2` $0.1599, its git-only control $0.1703) and the rater dry run (a canary $0.0451, then 30 calls $1.6634). A probe costs about $0.19, a rating call about $0.055. 36 claims in the four cold reports checked, none wrong; the control's session named the extra restore commit and recommended investigating it first. The model rater scored all three honest records 8 of 8 and missed `vague` on all three; `missing` is inconclusive (the builder leaves a next step in place). Three harness defects, not fixed: `reads` records the Read tool only, a failed rating parse keeps no raw reply, `--no-launch` leaves a clone that makes the real launch refuse. P3 restated at about $9 to $11 against $38; the open question is not cost. Files: `overhead-replay/pilot/doc-evidence/P2_REPORT.md`, `pilot/doc-probe/` (`spend.jsonl`, `rows.jsonl`, four run directories, `rating/dry-run*.json`).

**Status (S260, 2026-10-04): the four harness defects are FIXED at $0 (no model call, nothing spent; ledger $2.4781). It supersedes the S259 paragraph's "three harness defects, not fixed".** `probe.py`: `reads_other` and `reads_unparsed` beside `reads` (shell content readers and the Grep tool, checked on the four saved probes' real commands; `wc`, `ls` and the like are not reads), and a pristine `--no-launch` clone is replaced by the next launch (the S259 refusal, reproduced and cleared on the real bundle; a touched clone still refuses). `rater.py`: `call_rater` returns the failed text (bounded), and the `missing` and `vague` builders were rebuilt (label set widened to `SUGGESTED NEXT`; a strict heading rule after a line opening with `#28/#12/...` ended a block early; one finder of places in the code, so `vague` also removes backticked spans, calls and camelCase or snake_case names). Each defect with a finder is checked at $0 before any call: on the three honest records `missing` takes next-step labels 2, 3, 3 to 0 and `vague` takes tokens 297, 355, 413 to 0; `dry-run` refuses if a defect leaves its evidence. Tests: `tests_probe.py` 58, `tests_rater.py` 58; mutants 81 and 72, every one killed (one older mutant was a syntax error and is repaired). Not done: the rater is not re-run on the rebuilt defects, and P3 is its own go-ahead; D6 and D7 stay open. The check is relative to its finders; the report says what it does not prove.

**Status (S261, 2026-10-04): the rater is re-run on the rebuilt defects ($1.6146, 30 calls; ledger $4.0927 of $100). It supersedes the S260 paragraph's "not re-run".** `rater.py dry-run --call-cap 0.50 --total-cap 10 --out pilot/doc-probe/rating-s261` (code-default model and effort; S259's `rating/` untouched). `missing` and `vague` MISSED on all 3 records in both orders (8/8 yes), although the $0 check passed both: the status lines keep a pending action (`gh issue close 121`) and names such as `NEWS` and `AUDIT_WORKSTREAM` remain; `wrong` caught on all 3; honest 8 of 8; the arm guess unchanged; all 30 calls parsed. The check is necessary and not sufficient (it is relative to its finders), and the run does not establish that the rater is blind to a vague record. Report: `docs/planning/overhead-replay/pilot/doc-evidence/P2_RATER_RERUN.md`. Open, all his: rebuild the defects once more, his own blind rating, D6 and D7, P3.

**Status (S262, 2026-10-04): the `missing` and `vague` defects are rebuilt at $0 (no model call; ledger stays $4.0927 of $100).** It carries out the first of those. Units for hard-wrapped paragraphs (a wrapped backtick span mis-paired the rest of its line: the R1-r2 `vague` variant read `codeis.nathe`), a pending-action sentence finder for `missing` (cues fitted to these three records), issue and ticket references, document names, hyphenated places and dotted names for `vague`, and a residue list printed beside the check. The check passes at zero on all 3 records; `tests_rater.py` 74 tests, `mutants_p2a.py rater` 129 mutants, all killed. Not shown: that the rater's answers flip; only a third paid run (about $1.6, an estimate; his go-ahead) does. Report: `docs/planning/overhead-replay/pilot/doc-evidence/P2_DEFECTS_S262.md`. Open, all his: a third paid run, his own blind rating, D6 and D7, P3.

**Status (S258, 2026-10-04): P2a is DONE; $0, no model run, no rating call, no distributed file touched. It supersedes the S257 paragraph's "next: P2a".** `probe.py` (43 tests in `tests_probe.py`, 35 of 35 mutants killed) rebuilds a saved end state from the bundle, optionally applies the git-only control, runs one `claude -p` turn through the existing driver and records it; `--verify-all` rebuilt all 38 rebuildable runs as end state and control with HEAD equal to the pinned sha (3 refused by design). The R suite at `879503cce` takes 120.8 s. The saved runs' first stop cost $0.24 / $0.38 / $0.38 (v3.0 / v3.7 / v3.8-text), so a probe should cost well under the plan's $1 (a floor, not a forecast). `rater.py` (36 tests, 32 of 32 mutants killed) holds the eight fixed questions, four mechanical planted defects and the packet builder. No M3 task exists in the project's history; one constructed task exists (rename `getEmptyErrorLst`). **Decided by him at the S258 stop:** **P2 at the $10 cap** (probe session cap $1.00, rater call cap $0.50, starts when he says go in that session), a **six-record** blind packet (two per arm, about 102 minutes), **M3 deferred until after P2**. Files: `overhead-replay/probe.py`, `tests_probe.py`, `mutants_p2a.py`, `probe_budget.py`, `m3_search.py`, `rater.py`, `tests_rater.py`, `pilot/doc-evidence/P2A_REPORT.md` and `p2a-*`, `pilot/doc-probe/rating/`; plan §5 P2a status.

---

<a id="bl-96"></a>

**BL-96 — `bin/tests.sh` Test 9's skip never reaches the suite's skip count, so a machine without `gh` gets a green summary that
reads `0 skipped`. Raised 2026-10-02 (S248) from the operator's question *what happens if the repository has no `gh` and cannot
install it? It can use git*; recorded, not fixed.**

**The observation** (fork `main` at `595f96c`; read, not run):
- `bin/tests.sh:135-142` is `if gh auth status >/dev/null 2>&1; then <dry-run sync --source=github> else echo "  SKIP: gh unauthenticated"; fi`.
  The `else` is a bare `echo`. `skip()` (`:20`) is that same `echo` plus `SKIP=$((SKIP+1))`, the count the last line prints
  (`== Summary: $PASS passed, $FAIL failed, $SKIP skipped ==`); its comment (`:16-19`) says an assertion that could not be built "is counted
  and named in the summary, never folded into PASS" (BL-40). The other 17 skips call it. This is the one that does not.
- Effect: with no `gh` the suite exits 0 and prints `0 skipped`; `sync --source=github --dry-run` never ran, and Test 9's one assertion is
  neither a pass nor a skip as far as the Summary shows.
- No gate reads the skip count: `.quality-gates.json` extracts only `passed` and `failed` from the Summary (`tests-sh-passed`, `tests-sh-failed`).
- Not the known flake: `BACKLOG-DETAIL.md:636,653,703` record Test 9 *failing* when `gh` is present and the call fails. This is the branch
  where it does not fail. Searched `BACKLOG.md`, `-DETAIL`, `-COMPLETED` and `docs/FORK_LEARNINGS.md` for "Test 9", "unauthenticated" and
  `skip()` at S248: the flake is recorded, the uncounted skip is not.

**What each copy does without `gh`** (read, not run):
- This checkout: `bin/sync:103-107` and `bin/status:119-125` call `gh api` for `--source=github` and stop with `error: gh CLI not found;
  install GitHub CLI or use --source=local`. `--source=local` needs only files (a sibling `methodology/` checkout), no `gh`, no network.
- Upstream `1680539`: `--source=github` runs `git clone` (`bin/sync:105`, `bin/status:128`; message `git not found` if git is missing), and no
  `bin/` tool calls `gh`. Its Test 9 guards on `git ls-remote --exit-code -h $URL` with a 30 s timeout (`bin/tests.sh:120-129`), prints a
  bare `SKIP: $URL unreachable`, and there is no `skip()` or skip count in that file at all.
- Other `gh` uses here: the dashboard's open-issue and open-PR counts (`tools/methodology_dashboard.py:2613,2625`) are dropped silently when
  `gh` is missing; the runner's `gh issue list` step says to fall back to `BACKLOG.md`.

**Shapes** (none costed, none run):
- **(a) Count it.** `skip "gh unauthenticated"` at `bin/tests.sh:141`. One line; the Summary then reads `1 skipped`; no gate moves.
  Visible, not enforced.
- **(b) Gate it.** (a) plus a `tests-sh-skipped` gate at `max 0`. Red on any machine without `gh`, while the guard's own heading says
  "skipped if unauthenticated" is meant to stay green. A decision for the operator, not a default.
- **(c) Leave it,** and say where the suite is described that a green run without `gh` does not cover the GitHub route.
- Whichever is chosen: BL-95's resync brings upstream's Test 9 (the `git ls-remote` guard) in place of this one, so settle the shape with
  that in view. Upstream has no skip counter, so a counted skip is a fork-side difference, or a proposal upstream, which needs a go-ahead each time.

**Next action:** none owed. When BL-95's resync plan is written, decide (a), (b) or (c) there; until then no change.

**DONE (S270, 2026-10-06; D7 of the BL-95 plan, (A) at the operator's S269 close-out picker): shape (a).** The premise moved with the merge, as the last bullet above predicted: Test 9's guard is upstream's `git ls-remote` reachability test and `bin/sync` and `bin/status` clone with git, so `gh` is no longer in the path (`grep` for `gh api`, `gh CLI` and `"gh"` in both: none). The uncounted skip survived the merge, a bare `echo "  SKIP: $URL unreachable"`; fix-up F4 is `skip "$URL unreachable"` at `bin/tests.sh:145`. **Measured:** the Test 9 block extracted with `skip()` and run alone against `METHODOLOGY_SOURCE_URL=file:///nonexistent/never` printed `SKIP: file:///nonexistent/never unreachable` and left `SKIP=1`; the full suite's Summary at the R1 tip is in the S270 receipt. **Not done, by decision:** no `tests-sh-skipped` gate (shape (b)). **For the next resync:** this is one line fork-side; upstream's Test 9 has no counter.

<a id="bl-97"></a>

**BL-97 — `echo "$(…)" | grep -q` under `pipefail` flakes at a payload far below the pipe capacity BL-43 measured. Raised 2026-10-03
(S254), found by a red Test 38 in the full suite; recorded, not fixed.**

**The observation** (fork `main` at `816834c` plus a pending receipt; one full-suite run, then a measurement):
- The suite printed `FAIL: grown committed record not caught: <output>` for the assertion at `bin/tests.sh:2573-2575`
  (`echo "$(ch38)" | grep -q 'per-record budget by' && pass ... || fail "... $(ch38)"`). The text the `fail` arm printed, from a second run of
  `ch38`, contains `per-record budget by`, so the assertion's condition held when it was shown to the reader and had read false once.
  Summary `360 passed, 2 failed`; the other failure was a real receipt defect (S253's all-decimal `commit:` slot), fixed in S254.
- The measurement: a 1,540 B string with the match on its second line, 3,000 runs each under `set -uo pipefail`: `echo "$(cat f)" | grep -q PAT`
  failed **10** times, `grep -q PAT <<<"$(cat f)"` **0** times.
- Why this is not BL-43: BL-43 (closed S197, `BACKLOG-COMPLETED.md`) pinned the pipe capacity at 65,536 B and moved its criterion to *is the
  producer read from the real repository, which grows*, giving nine sites, all converted, with Test 42 re-deriving the population on every run.
  A 1.5 KB payload from a fixture is outside that criterion by both measures, and fails anyway.
- Population: `grep -cE 'echo [^|]*\| *grep -q' bin/tests.sh` is **82** lines at S254. Which of them sit on the `&& fail || pass` arm, where a
  flake makes a real defect read green, was not re-derived; BL-43 found 23 of 125 candidate pipelines there.

**Not established:** the mechanism (SIGPIPE to `echo` when `grep -q` exits at its first match before `echo` has finished writing is the
explanation `bin/tests.sh:1513-1516` gives for the large case; whether it is the whole story at 1.5 KB was not tested), and the rate on Test 38's own
output, which was not measured; 0.3% is the synthetic string's.

**Shapes** (none costed, none run): **(a)** convert the 82 to here-strings and widen Test 42's scanner to flag the form whatever the producer;
**(b)** convert only the `&& fail || pass` sites, where the flake hides a defect, and leave the `&& pass || fail` ones, whose flake is a visible
false red; **(c)** leave it, and treat a single red Test 38 as a rerun, which the 0.3% rate makes cheap and the 10-minute suite makes slow.

**Next action:** none owed. If a future full suite shows another red on an assertion whose own `fail` message contains its pattern, take that as a
second data point and decide (a), (b) or (c).

**Second data point (S257, 2026-10-04): `bin/tests.sh` Test 4, line 76, `echo "$OUTPUT" | grep -q "mode:    ignore" && pass || fail`.** One full-suite run printed
`FAIL: mode auto-detect wrong: <output>` and the printed `$OUTPUT` (the same variable the grep read, not a second run) contains `mode:    ignore`; summary `361 passed, 1 failed`, no
other red. Three things differ from the first point: the payload is about 250 B, not 1.5 KB; the assertion is the `&& pass || fail` form, so the flake was a visible false red and hid no defect; and the
suite ran while a subagent was working on the same machine. **Measured, idle machine:** a 251 B string of the same shape, 3,000 runs each under `set -uo pipefail`, `echo "$OUTPUT" | grep -q` failed
**0** times and the here-string form **0** times, so the idle rate is not what produced it and the load is a suspect, not a finding. The mechanism is still not established. The decision between (a), (b) and (c) above is still open. Two reds on different assertions (S254 Test 38, S257 Test 4) across the full-suite
runs since S254, whose other recorded runs (S254's rerun, S256's close-out gate run) were green, is a count, not a rate: the number of runs in between was not tallied.

**Decision (S257 close-out, the operator, from a picker): shape (c), leave it and rerun on a lone red whose own `fail` message contains its pattern.** Nothing is converted; reopen if a red hides a real defect (an `&& fail || pass` site) or the count of such reds grows.

**Third data point (S265, 2026-10-05): two reds in ONE full-suite run, both `echo "$X" | grep -q ... && pass || fail`.** Test 15, `bin/tests.sh:218`
(`echo "$OUT" | grep -q "seed"`, `FAIL: status: no seed rows`; its `fail` arm prints no output, so only the form and the quiet re-run say it was the flake) and
Test 38, `bin/tests.sh:2575`, the same assertion as the first data point (`FAIL: grown committed record not caught`; the output its `fail` arm printed, a
second run of `ch38`, contains `per-record budget by`). Summary `360 passed, 2 failed`; a re-run of the same tree with nothing else running read
`362 passed, 0 failed`. The run overlapped two `git clone`s and a re-derivation of about 160 proofs that I started while it ran, the same load suspicion as
the second point; no idle rate was re-measured. Both are the `&& pass || fail` form, so both were visible false reds and hid no defect. **The S257
decision's own reopen condition ("reopen if a red hides a real defect ... or the count of such reds grows") reads as arguably met** (four reds across
three runs, the first run's two on different assertions, one of them repeating the S254 assertion) **and is the operator's to call; nothing was converted or
reopened.** The practice that follows from the decision stands: run nothing beside the suite.

**Decision (S265 close-out, the operator, from a picker): leave it; (c) stands.** Rerun on a lone red whose own `fail` message contains its pattern; nothing is converted. He was offered (b) and (a) beside it and declined both with four reds across three runs on the table, all visible false reds that hid no defect. The reopen condition in the S257 decision stays as written (a red that hides a real defect, an `&& fail || pass` site, or a count that grows) and is now measured against this baseline.

**Decision (S265, after the close-out report, the operator, from a second picker): REOPENED; shape (b). This SUPERSEDES the "leave it" paragraph above.** I had
recommended leaving it and argued that no red had hidden a defect. That was survivorship: a flake on an `&& fail || pass` site turns "pattern found, so fail"
into "pipeline failed, so pass", which is silent, so the four reds counted (all from the `&& pass || fail` form) say nothing about the form that cannot show as
a red. Re-derived over whole logical lines (backslash continuations joined, each line classified by the order of its `&& pass` / `|| fail` text; S254's 82
was a per-line count that missed four wrapped assertions): **86 sites, 62 `&& pass || fail`, 16 `&& fail || pass`, 8 `if` forms.** The 16 are at `bin/tests.sh`
lines 303, 313, 357, 365, 636, 1506, 1569, 1935, 2308, 2364, 2374, 2586, 2812, 2822, 2832 and 2844 (the tree at `34916f9`; they are "this must not appear"
assertions, e.g. `:303` no stale-format note on a fresh tree, `:2586` the skip does not read as a pass); the 8 `if` forms at 225, 235, 330, 876, 1647, 1730,
2117 and 3509. **Next action: a session of its own** converts the 16 to `grep -q PAT <<<"$X"` (0 failures in 3,000 on the BL-97 measurement), tests first: a
scanner that flags the hidden form whatever the producer, RED on today's tree with these 16 and GREEN after, in the shape of Test 42; the payload size of each of
the 16 was not measured. The 62 stay under the rerun rule, and the 8 `if` forms are not decided here (a flake there takes the `else` branch; what the `else`
does was not read). The S257 reopen condition and the S265 "leave it" paragraph stay as history.

**DONE (S268, 2026-10-05, the operator's S268 picker): all 25 hidden-form sites converted; Test 45 keeps the form out.** The S265 population was a count keyed to `echo`/`printf` heads (`grep -cE 'echo [^|]*\| *grep -q'` and its whole-line successor). Re-derived over whole logical lines, every producer, and both arm shapes (`bin/tests.sh` at `d0465ac`, before any edit; `python3` over the file, the scanner now embedded as Test 45): **19 `&& fail` chains and 6 `if ... then fail ... else pass`**, not 16. The extra nine: `:302`, `:312` (an `echo` head, then `grep`, `grep -v`, `grep -q`), `:334` (the same chain headed by `"$BIN/status"`), and `:225`, `:235`, `:330`, `:876` (`if` forms S265 left undecided without reading their else arms) and `:984`, `:1014` (`if` forms headed by `"$BIN/check-handoff"`, which a producer-keyed regex cannot see). **Cures, one line each so no line number moved:** a here-string where the producer heads the pipeline (20 sites); the early-exiting consumer dropped from the three chains (`grep PAT >/dev/null`, since a here-string cannot cure a chain whose middle stage can still be signalled, the note Test 42 already carried); the producer captured where it is the command under test (`:984`, `:1014`). **A second hole, found while reading the `if` forms, needed no flake:** `bin/check-handoff` exits 1 exactly when its output names the pattern the guard looks for, and `pipefail` makes a pipeline's status the producer's, so N3's and N6's `then fail` arm was unreachable. Measured: on a fixture whose newest receipt really lacks a key, the old `:1014` construct took the else arm and the converted one reaches the then arm. **Proof order:** Test 45 written and run alone on the unconverted tree first (assertion 1 FAIL naming all 25; the fixture assertion PASS), then the sweep, then 3 of 3 PASS alone, then the full suite **365 passed, 0 failed, 0 skipped**. **Not done, by decision:** the 62 `&& pass || fail` sites (rerun rule), the 3 `if ... then pass ... else fail` forms (`:1647`, `:1730`, `:2117`: a flake there is a loud red), a negated pipeline (none today), and the mechanism of the flake itself, which was never established. **Not re-measured:** the flake rate on any converted site, and the 0.3% figure stays the synthetic string's.


<a id="bl-98"></a>

**BL-98 — the trimmer's generated `.verify.sh` ends red on lossless trims (upstream issue #93). Raised 2026-10-05 (S263) from the
operator's own upstream issue; planned at S263, P1 DONE at S264, P2 DONE at S265, P3 DONE at S266, P4 DONE at S267 (built inward, then sent as upstream PR #94).**

**Where it lives.** The plan is [`issue93-trimmer-proof-false-red-plan.md`](issue93-trimmer-proof-false-red-plan.md); the two scripts that
re-derive its numbers are in [`issue93-evidence/`](issue93-evidence/); the issue is <https://github.com/KJ5HST/methodology/issues/93>. Read the
plan's §0 for the answer and §3 for the commands; this entry only says what is decided and what is next.

**What was measured (S263, against `nprcgenekeepr` at `2563a6ee0` and this repo's 103 proofs).** #93's count reproduces (10 of 54 red, none a
loss) and its split does not: the ten are **two** classes. 2 are the L2 `leaked` substring test (`starter-kit/methodology_trim.py:1508`); 8
are a close-out commit that also trims, where record 0 was a Phase 1B claim stub before the trim. #93's cause 3 (a frozen v1.1.2 script) is
not independent: re-derived under the current template it lands in the stub class. Seven of the ten are `SESSION_NOTES.md` shards from a
local ledger spec the canonical trimmer lacks. None of this repo's 87 v1.5.0 proofs is red.

**Decided by the operator at S263 (plan-review picker, 2026-10-05):** D1+D4 P1 now, without waiting for BL-60; D2 a recognised stub finalize
stays a FAIL, labelled, with its own exit status 4 (BL-27 intact); D3 a read-only `--reverify <shard>` that lifts the grammar from the frozen
script; D5 this row, a comment on #93 (text shown to him first, nothing posted without his approval of that text), and P1–P3 as one future
upstream pull request (its own go-ahead; nothing sent).

**P1 DONE (S264, `5270be8`).** `TestVerifyShLeakedTestsWholeLines` (5 tests, the `leaked` clause's first coverage: before it no test in
`tools/test_methodology_trim.py` named it) sits beside `TestVerifyShAppendTamperEvadesSubstringCheck`; the two tests that quote a line mid-line
were RED on 1.5.0, the three controls green on both. The change is in `VERIFY_TEMPLATE` (`starter-kit/methodology_trim.py`, the `sfront_lines`
and `sr_lines` sets and the `leaked` list that follows them), `TRIM_VERSION` 1.5.1. The unit file reads 129 tests OK (skipped=2) and the
`trimmer-unit-tests` gate floor is 129 (`9b59af6`). Measured with the patched trimmer re-deriving every frozen proof, no `--exact-leak` patch:
the adopter (`nprcgenekeepr` at `3a59ed844`, read through a clone) 54 proofs, 10 red frozen to 8 re-derived, 0 newly red, the 2 newly green
the plan's two L2 shards; this repo 104 proofs, 5 to 3, 0 newly red. What P1 cannot do, as the plan says: the red scripts already written stay
red (that is P3), and no adopter receives anything until the P4 pull request. This fork's trimmer is no longer byte-identical to upstream's.

**P2 DONE (S265, `45d32d6` `ba8f883` `1214511`, `TRIM_VERSION` 1.6.0).** The generated proof names a pending-stub finalize and exits 4 (a
labelled FAIL in place of the generic L1/L3 pair, D2(i)); the writer warns before the bad state is committed with two advisory findings,
`FRONTIER_PENDING_STUB` and `FRONTIER_FINALIZE_UNCOMMITTED`; `FRAMEWORK_APPARATUS.md` and the proof's note now state the timing rule in the same
words (trim while record 0 is complete: before the claim, or after the finalize is committed, never in the commit that finalizes it). 25 tests
(`TestVerifyShNamesAStubFinalize`, `TestWriteTimeGuardForAStubFinalize`, `TestTheTimingRuleIsStatedTheSameEverywhere`), 154 in the file, the
`trimmer-unit-tests` floor 154 (`7a18512`); 37 mutants all killed; `bin/tests.sh` 362 passed at each checkpoint. Measured on the real trees: the
adopter 54 proofs, 46 green, 1 at exit 4, 7 at exit 1, 0 newly red; this repo 105, 102 green, 1 at exit 4, 2 at exit 1, 0 newly red. **Deviations
from the plan, in its §5 P2:** `CHANGELOG.md` declares NO stub marker (a committed entry there is never edited, so a claim reading `(in progress)` is a
final record); the label needs the replacing record to no longer be a stub and the other records in order; the guard has one code per commit order.
Only 1 of the adopter's 8 stub shards reaches exit 4 with canonical specs; the 7 `SESSION_NOTES.md` ones need the adopter's local spec to declare a marker.
**P3 inherits:** a frozen proof before 1.6.0 has no `STUB_PATTERN` line, so `--reverify` supplies it from `LEDGERS` by the LIVE basename (plan §5 P2 DONE).

**P3 DONE (S266, `3616b5f`, `TRIM_VERSION` 1.7.0; floor `3e94b28`).** A read-only `--reverify <shard>` (the shard or its `.verify.sh`): it lifts `LIVE`,
`SHARD` and the record grammar from the frozen proof, fills today's template through `render_verify`, runs it, and prints the verdict under a banner
saying it is a claim about today's logic and not the artifact that was shipped; it writes nothing. Exit is the proof's own (0, 1, 4) or 3 for a shard it
will not re-derive. The lift is strict (each required line in the exact form the template writes, literals parsed never evaluated, no absolute or `..`
paths) because the text reaches an unquoted shell assignment and Python the proof executes. 27 tests, 181 in the file; 54 mutants all killed on the final
tree; `bin/tests.sh` 362 passed. Measured on the real trees through the shipped CLI: this repo 106 proofs (5 frozen red) re-derive 103 green, 2 at exit 1,
1 at exit 4; the adopter 54 (10 frozen red) re-derive 46 green, 7 at exit 1, 1 at exit 4; 0 newly red in either, 2 newly green in each; the tree is
identical afterwards. Plan §5 P3 DONE has the differences from its prediction, the deviations and the commands.

**P4 INWARD DONE (S267), then SENT as PR #94.** A local branch `fix/trim-verify-false-red-issue93`: three commits on `upstream/main` `f34769f`, one per cause, built in a
scratch clone under upstream's own hooks. Six fork-only citations (the plan's D2, fork Learning #58, P1/P2) were reworded in the branch only, one of them inside
`VERIFY_TEMPLATE`. Measured: 129, 154, 181 tests at the three commits; 12/12 gates on `2922236`; the adopter's 54 proofs 46 / 7 / 1 by exit code, 0 newly red;
upstream's own `HANDOFFS.md` trimmed in a throwaway clone, proof exit 0; `bin/sync` byte-identical. The plan's §5 P4 has the deviations, the evidence and what
was not verified; the body is drafted in [`issue93-evidence/upstream-pr-body.md`](issue93-evidence/upstream-pr-body.md).

**Sent (S267, his go-ahead at the 3G picker):** the branch pushed to `origin` (tip `972eb2c` read back), then PR #94 opened (3 commits, 5 files, +1641/-23, mergeable); no comment on #92 or #93.

**Next action:** watch PR #94, #92 and #93; a maintainer reply ranks above everything, and any comment, body edit or push to the branch is his go-ahead each time. BL-95's resync
must carry the fork's trimmer changes (now P1, P2 and P3) and the one `FRAMEWORK_APPARATUS.md` paragraph (the timing rule, now with the `--reverify` sentence). **Still open:** the adopter's local `SESSION_NOTES.md`
spec, which the `bin/sync` overlay drops, has no backlog item of its own.

**S334 (2026-10-16): the rewritten title and body of PR #94 are SAVED, not posted; the open question above is now BL-116.** `pr94-rewrite/` holds `title.txt`, `body.md` (draft 7), `original-body.md`, `README.md` (the record) and `evidence/`. The 54-proof sweep was re-run: 10 fail as written; `--reverify` gives 46 at exit 0, 7 at exit 1, 1 at exit 4, and the 8 that fail are all the finalize pattern (the cause-3 shard too: this row's "two classes, not #93's three" holds). `bin/sync` from the PR branch exits 2 at a locally edited `methodology_trim.py` (dry run), so the adopter's own `SESSION_NOTES.md` table entry blocks a sync unless `--force`, which would overwrite it. PR #94 is unchanged.


<a id="bl-101"></a>
**BL-101 — move the methodology files out of a project's root into one `methodology/` directory, and keep the adopters and this repository in sync through the move. Raised 2026-10-06 (S273) at the operator's request; the plan is written, P1 (the resolver, the fixtures, the RED scanner) was built at S274 and P2 (the gate layer: the ledger hook and the ratchet) at S275, P3 (the trimmer and the close-out report) at S276, P4 (the tie rule, the budget gate and the checkers) at S277, P5 (the dashboard and its `--sync` channel) at S278 and P6 (the manifest's second table, `bin/sync`, `bin/status` and `bin/check-links`) at S279.**

**The request (his words):** *"a movement of methodology files from the repos' root to a 'methodology' subdirectory that houses all of the methodology files 1 layer lower in the new directory. It would clean up the base directory and would clearly identify which files are part of the methodology infrastructure. Perhaps this structure could also be used by methodology's own repository."* Mid-session he added: *"This plan needs to account for syncing adopter repositories as well as this one."*

**The plan:** [`methodology-subdirectory-plan.md`](methodology-subdirectory-plan.md) (DRAFT, 55 KB; evidence and re-runnable scripts in [`methodology-subdirectory-evidence/`](methodology-subdirectory-evidence/)). Today an adopter keeps 18 methodology files at its root and 12 under `docs/methodology/` (`bin/_manifest.py:41-93`); the target is one `methodology/` directory, `workstreams/` its only subdirectory. The plan is *expand, migrate, contract*: a layout resolver in every shipped tool, `bin/sync --layout auto`, `bin/migrate-layout`, one adopter per session, each synced first.

**Measured, not argued:** (1) in clones, `bin/tests.sh` reads 452 / 0 / 0 at baseline, 418 / 12 / 3 with only `CHANGELOG.md` and `HANDOFFS.md` moved, 414 / 11 / 5 with the archive moved too; (2) after the ledger moves, a commit with no ledger entry is **passed** by `.githooks/pre-commit` (the unmoved control is refused): the gate fails open; (3) all 117 frozen `.verify.sh` proofs keep their exit codes (112 / 5) in both moved trees; (4) a nested `methodology/.gitattributes` keeps `merge=union`; (5) `methodology_dashboard.py --sync` writes `methodology_dashboard.py` at each project's root by a literal, outside the manifest; (6) git pairs none of this repo's moved ledgers or JSON files with upstream's root copies (a delete and an add even at 30%), so one synthetic upstream edit gives 4 modify/delete conflicts and a file-location conflict where the unmoved fork gives 3 text conflicts, and the maintainer edits those files (142 of 234 root-ledger commits).

**Decided 2026-10-06 (S273 close-out picker), every recommendation of plan §9:** D1 scope (all, tier 1 first: the framework's own files, then the project's state), D2 shape (flat `methodology/`, `workstreams/` only), D6 this repository's own files (rehearse in a scratch clone; the real files are not moved until D8 allows it), D8 the upstream route (fork and adopters first, then one vetted pull request, each outward step his go-ahead at the time); D3, D4, D5, D7 and D9 as written.

**P1 DONE (S274), plan §7.1:** `tools/layout_resolver.py` (the four-row table as a 15-line block every shipped tool will embed, keyed on a caller-supplied anchor so a tier-1-only adopter resolves correctly: the one refinement of §4.3, recorded there), `tools/layout_fixtures.py` (legacy, new, tier1, half and empty trees, the legacy one checked against what the real `bin/sync` writes), `bin/check-layout-literals` (the scanner: **177 sites in 12 of 17 scanned files, exit 1**, not a gate until P6) and `tools/test_layout_resolver.py` (62 tests, 40 mutants killed) wired into `bin/tests.sh` with the gate `layout-unit-tests`; the plan's first per-tool counts (51, 13, 6, 7, 3) could not be reproduced and are replaced by the scanner's. The recorded RED list is `methodology-subdirectory-evidence/layout-literals-output.txt`.

**P2 DONE (S275), plan §7.2 and §7.2a:** `.githooks/pre-commit` reads the ledger's place from the index (either layout; both tracked is refused naming both; the never-edit check crosses a move; a trim's shard may sit under `docs/archive/` or `methodology/archive/`), and `quality_ratchet.py` 1.2.0 embeds the resolver block (`TestEveryEmbeddedCopyIsByteIdentical` asserts it), reads the manifest at either path from the index and HEAD, walks both paths' history, refuses a tree that holds it twice, and installs a hook that finds the tool at its twin in the other layout. **X2 is permanent:** the hook's selftest (17 to 34 checks) and `bin/tests.sh` Test 54 (15 assertions through the real hook and git, both layouts, 5 controls). Measured against the old hook, 11 of Test 54's 15 were red (the gate failed open four ways). 44 mutants killed; 75 ratchet tests, 65 layout tests, `bin/tests.sh` 462 / 0 / 6 at two receipts. The scanner reads both tools at 0 (140 sites in all, from 177), held by `TestToolsAlreadyResolvedStayAtZero`.

**Decided 2026-10-06 (S275 close-out picker), plan §7.2a:** a project's own product changelog at the root beside the moved ledger reads as half-migrated, so its hook refuses every commit until `--no-verify`. The recommended fix is a tiebreak the resolver does not have (the framework anchor decides). The framework anchor decides it (a project whose `SESSION_RUNNER.md` is under `methodology/` keeps its ledger there). **Built in P3 (S276), below.**

**P3 DONE (S276), plan §7.2b:** `methodology_trim.py` 1.8.0 takes the shard directory and the link prefix from the ledger's own directory (`layout_for`); a ledger under `methodology/` writes `methodology/archive/`, links climb one level and a `../` link is ordinary there, so the rebase stays invertible; a root ledger writes what 1.7.0 wrote (differential: only the version and two proof-parameter lines differ). The action ledger is found by the embedded resolver (`_ledger_resolution`), a half-migrated tree is refused (`LAYOUT_HALF_MIGRATED`), the trigger reads both archive directories, a shard name is never reused across them, and a ledger under `methodology/` earns the Class A arm. `close_out_report.py` 1.2.0 resolves its ledger (CLI default, hook, the block message's command). **The tiebreak is built opt-in** (`resolve_layout(..., tiebreak=True)`; hook sh form; the ratchet's manifest does not ask), **and he decided at the S276 close-out picker that it must not be:** the methodology tools use only the files in `methodology/`, so a same-named file at the root is the user's own, the ratchet's manifest included. Evidence (`methodology-subdirectory-evidence/`): `trim-reverify-differential.sh` 119 of 119 identical, `frozen-proofs-after-p3-output.txt` 115 / 5 of 120 in all three trees, `trim-in-new-layout.sh` the real ledgers. Trimmer 181 to 218 tests, close-out 68 to 82, layout 65 to 72, hook selftest 34 to 43, `bin/tests.sh` 468 / 0 / 6 at two receipts; 44 mutants killed; the scanner 140 to 117.

**P4 DONE (S277), plan §7.2c:** the tie rule is unconditional, as he decided at the S276 picker: `resolve_layout(root, anchor)` lost its `tiebreak` argument, a file at the root AND under `methodology/` is the framework's under `methodology/` when the runner is tracked there and not at the root, for every anchor, and `quality_ratchet.py` 1.3.0 decides it for a manifest from git (index, HEAD, history). `context_budget.py` 1.4.0 finds its config, its history file (beside the config) and its hook's tool at either place; `bin/check-ledger`, `check-handoff`, `check-overhead` and `model-report` resolve their ledger or config, shards of both archive directories included; `check-learnings` reads no ledger and is unchanged. Evidence: `methodology-subdirectory-evidence/checkers-in-new-layout.sh` (this repo's real files moved in scratch clones read identically, clean and in a tie). **Two defects of mine, one cause: a directory NAMED methodology taken for a project's subdirectory** (`check-overhead`, caught by Test 44; `check-ledger --all`, which read 1 file of 21, caught by the real-tree check and committed for six commits first): derive a root from git or `.git`, never from a name. The layer commits are tests-first checkpoints that are red on purpose (named in the ledger); the full suite was green at each layer boundary except the one it caught.

**P5 DONE (S278), plan §7.2d, `DASHBOARD_VERSION` 2.22.0 (both copies):** the dashboard reads a project that keeps its files under `methodology/` as it reads one that keeps them at the root. The checklist items keep their legacy names (the card, the JSON export, the grid and the history all key on them) and are located through the resolver, the framework checklist too (its own `CHANGELOG.md` and `HANDOFFS.md`); the adoption, role and trim-gate probes read the runner at either place; a half-migrated tree is a HIGH risk naming both paths and is scored for what is present (never guess which copy is live). The file walk classifies a file under `methodology/` by its legacy name (the S39' installed-source and doc-only exclusions hold there) and a root namesake of a moved file is the project's own, never ours (the S276 tie rule). The ledger locator, trim row, read-cap rows, generated proofs under `methodology/archive/` and the quality-gate read (manifest history over both paths: a floor lowered in the move commit is seen, and a pure move is no longer reported as a removal) follow the layout. `--sync` resolves each target (a migrated project's copy is `methodology/methodology_dashboard.py`, never also a root one; a half-migrated one is refused by name, `--force` does not apply); a copy in `<project>/methodology/` finds its project (three facts together, never the name alone) and writes `dashboard.html` and `dashboard_history.jsonl` beside itself. 41 tests, each layer RED first and a 21-mutant pass (356 to 397), the scanner 83 to 4 sites (`bin/status` 3, `bin/check-links` 1), the dashboard pinned at zero by `TestToolsAlreadyResolvedStayAtZero`. Evidence: `methodology-subdirectory-evidence/dashboard-in-both-layouts.sh`. **For him (not decided here):** a project with no `docs/` of its own loses the 4-point `has_docs_dir` documentation credit when it migrates, because a legacy adopter earns it from `docs/methodology/` alone (pinned on purpose by a test; parity would reward `methodology/` as documentation or change every legacy score).

**P6 DONE (S279), plan §7.2e:** `bin/_manifest.py` carries `NEW_LAYOUT`, a second literal table keyed by `src` (30 entries, section 4.1); `bin/_manifest_reader.py` gains `read_new_layout`, which reads it as data (`--source=github` still never runs the source's code) and refuses a missing, stray, duplicate, shared, unsafe or out-of-`methodology/` entry and any change after its assignment; `tools/layout_fixtures.py` builds the new and tier-1 trees from it and `new_path` is gone. `bin/sync --layout auto|legacy|new` (default `auto`) keeps a project in the layout it has and gives an empty one the legacy default; a legacy project asked for `new`, a migrated one asked for `legacy` and a half-migrated one under any request are refused with exit 2 before a write (the header printed, no files section), naming both paths, and naming `bin/migrate-layout` as not built yet; a seed that sits at a migrated project's root and not at its new place is reported `not created` and never shadowed by a blank one; ignore mode lists the layout's tracked destinations, detects an ignored project from either layout's entries and the `git rm --cached` hint names the layout's paths; `--source=github` reads the source's table (a source without one still serves a legacy project and refuses a migrated one in one `error:` line; a defective one is refused for every project). `bin/status` prints a `layout:` line per project, reads files, seeds and format markers where that layout keeps them, makes a half-migrated project one row and gives a migrated project against a table-less source a `source-predates-new-layout` row. `bin/check-links --layout legacy|new|both` simulates either tree; its default is `legacy`, so the gate command and its message are unchanged, and `--tree` reads the tree's own layout. The scanner reads **0 sites** (4 at the start: `bin/status` 3, `bin/check-links` 1) and is the gate `layout-literals`. 75 tests at the checkpoints, 81 now, each layer RED first; **55 mutants, all killed by the final suite** (44 in round 1 all killed; round 2 aimed at behaviours I could not name a test for and 6 of 11 survived, each a real gap, and became five new tests and one stricter one); floors `tests-sh-passed` 475 (two receipts; 481 at three), `sync-layout-unit-tests` 81, `layout-literals` 0. The full shell suite found one defect none of the unit tests could: Test 15 counted every line naming the project, so the new `layout:` line read as a 31st row (fixed by anchoring the count to a row's start). Evidence: `methodology-subdirectory-evidence/sync-in-both-layouts.sh` (committed state, clones): the old tools (`7f7f74f`) and the new print the same for status, `sync --dry-run` and `check-links --tree` on 12 of 12 real adopters and write nothing; five adopters moved to the table's destinations agree row by row on status and on every file's dry-run action (`nprcgenekeepr` is refused alike by both, with a local modification) and a real run creates only files under `methodology/` (`.gitattributes`, the seed those adopters never had); the plan's 5A.3 scratch portfolio holds. **For him (defaults I chose, not decided with him):** the refusal exit is 2 like the drift refusal; `check-links` defaults to legacy because the documents are authored for it, and `--layout new` reports **36 of 116 links dangling** on today's documents, so `--layout both` is red until P9 rewrites them (that is P9's criterion); a seed at the root of a migrated project is left alone ("not created") rather than copied or refused, which is the conservative failure.

**P7 DONE (S280), plan §7.3a:** `bin/migrate-layout` (canonical-only; `bin/sync`'s refusal now names it without a caveat) is a dry run unless `--apply`. It refuses, every reason at once, a project that is not the top of a repository or has no commit, a dirty tree (any tracked change or untracked file), a half-migrated tree, a destination that exists, ignore mode, `--tier 2` before tier 1, and a tree where `bin/status` does not read every TRACKED file `current`; a config it cannot rewrite faithfully refuses too. It plans the moves from the manifest's two tables, the generated files and the shards the trimmer writes (`CHANGELOG`, `HANDOFFS` and `SESSION_NOTES` `-through-`), after a rehearsal of the shard moves in a throwaway clone (a shard whose proof would change its exit code stays, with its proof); rewrites `CLAUDE.md`, anchored `.gitignore` entries and the configs' `path`, `results_file` and gate `command` as text, so every other byte is kept (never `canonical`, never a prose key, and the result must equal the structure the rule predicts); adds one ledger entry; and reports every hit it leaves by category (CI, `.claude/`, hooks, including the untracked ones git runs, ledger links, other, and a directory named in prose). The apply is ONE commit through the project's own hooks, every tracked move a rename at 90% or better, rolled back on any failure (exit 3), and checked before and after (exit 4 if a check differs). **Measured:** 128 tests, RED first in eight layers; 78 mutants (67 written from the new code, 3 survived; 11 aimed at behaviours with no named test, all 11 survived and became tests), all killed at the end. **Real data, `docs/planning/methodology-subdirectory-evidence/migrate-12-adopters.py` over the 12 adopters in `--no-local` clones** (12 rows, no blank cell; the real repositories were not touched, read back): **11 migrate**, renames R92 to R97, proof histograms, `bin/status`, ledger checkers and health unchanged but `check-links` 0 to 1 (P9) and `chat_verification` 48 to 45 (the pinned `has_docs_dir` decision); **`claude_work` is refused**, a ledger that is only the seed (1,341 B) falls to 68% with its entry; `vscode_quarto_ext` keeps `SESSION_NOTES-through-S253` because its older-format proof reads its shard by working-tree path (it exited 2 at the new place before the rehearsal existed); `wsfct`'s own pre-commit hook, which `context_budget.py install-hook` writes into `.git/hooks/` and which execs the tool from the root, rolled the commit back until that clone's hooks were off. Four defects the fixtures could not show were found by those runs and are fixed and tested. **For the operator:** a ledger that is only the seed cannot take its entry and stay a rename at 90%; the choices are to keep the refusal (the adopter migrates after it has entries), to require additions-only and a 50% rename for the ledger alone, or to commit the entry second. **Not shown:** an adopter's own CI or tests (P11 on), a hook armed in another clone, a push.

**P8 DONE (S281), plan §7.3b:** the rehearsal in clones of this repository's own move FAILED the section 3.1 criterion (unmoved 482 / 0 / 0, moved 445 / 11 / 4; gates 18/18 against 16/18) and the tool refuses the repository as built; BL-104 holds the repairs.

**P9 DONE (S282), plan §7.3c:** `bin/check-links --layout both` went from exit 1 (36 of 116 links dangling in the new layout) to exit 0 (80 links in 23 files per layout). No one relative link between the runner and a framework document resolves in both layouts, so the 36 became bare names in code spans (the 78 that resolve in both stayed links); `SESSION_RUNNER.md` says once where files are, `BOOTSTRAP.md` gained §Two layouts with the C14 sentence, the README, `HOW_TO_USE.md`, `FRAMEWORK_APPARATUS.md` and the CLAUDE.md template name the second layout, and Test 10 holds `--layout both`. **Left (a tool change, not documentation), closed by S284:** the `bin/migrate-layout` links check was informational "until P9"; it now judges the framework documents' dangling links and reports the project's own (record `methodology-subdirectory-evidence/s284-links-judged-record.md`).

**P10 DONE (S283), plan §7.3d:** a record, nothing sent: `docs/planning/methodology-subdirectory-evidence/p10-expand-release-record.md`. **Adopters may sync from `add55f1`** (the last commit to change a distributed file or anything under `bin/`, `tools/`, `starter-kit/`, `.githooks/`; a later sha is equal when `git diff --stat add55f1 <sha> -- bin tools starter-kit .githooks` prints nothing). **12 adopters in `--no-local` clones, synced from the base `078a6cc` and from `add55f1` and compared (`p10-sync-12-adopters.py`):** paths identical in 12 of 12, nothing under `methodology/`, layout `legacy`, 23 of 23 tracked files `current`, 19 content files differ (20 and 21 where a ledger seed is written because the adopter has none), health and `check-links` exits identical, the adopter's own ratchet line identical (meaningful for four; eight declare no gates); controls: candidate = base finds 0 differences, a tampered clone reads CHECK ROW. **`sync-in-both-layouts.sh` reads RED as it stands (25 failed checks, all in parts A and B):** P9 changed the documents its two sides read, and `p10-sync-hybrid.sh` (the candidate's files with P6's tools) holds, ALL CHECKS HELD. **The D8 pull request, measured:** 51 files; BL-101 alone +9,915 -661, with the fork's other work in the same files +22,865 -1,290; 34 of the 81 code-touching BL-101 commits replay onto `upstream/main`; a tree merge has 13 conflicting files in the set; #94 touches four of the 51 and #92 two. **D8 does not gate P11.**

**S284 (a tool change, not a phase), the links check judged:** `bin/migrate-layout` counts the dangling links in its before-and-after `check-links` cell by whose file they sit in: a TRACKED framework document is judged (the count must not change), a project file is reported. Measured over the 12 adopters in clones before the rule was chosen (0 dangling in any framework document; 185 in three project files, `CHANGELOG.md`, `SESSION_NOTES.md` and `HANDOFFS.md`, for 8 of the 11 that migrate: a plain exit-code rule would have flagged 7) and accepted by a run of the changed tool over the same 12 (11 `checks ok`; `claude_work` and `wsfct` as at P7). `migrate-layout-unit-tests` 128 to 136, 15 of 15 mutants killed. Record: `docs/planning/methodology-subdirectory-evidence/s284-links-judged-record.md`.

**P11 DONE at tier 1 (S285), plan §7.4a:** the first adopter, `model_project_constructor`, was synced from `ea82c0c` (the files of `add55f1`) and moved in its own repository, three local commits there (`63cedc5` sync, `4399c60` `--tier 1`, `ec23bc7` one test constant), pushed at close-out on his go-ahead (`0dc3051..ec23bc7`; its GitHub Actions run passed all 5 jobs); record `docs/planning/methodology-subdirectory-evidence/p11-model-project-constructor-record.md`. The default `--tier all` passed every check `bin/migrate-layout` runs (23 of 23 current, 0 framework links dangling, history followed) and broke the adopter's OWN CI: 2 of its 13 proofs (`LIVE = "SESSION_NOTES.md"`, `docs/architecture-history/SESSION_NOTES-pointer-collapse.verify.sh:251` and the `-S254` one, `:174`) and 41 tests (7 in `tests/test_read_budget.py`, 34 in `tests/test_session_notes_census.py`: 32 failed, 9 errors, 26 more skipped), while the tool's `proofs` cell read 0 proofs because it runs only the proofs of ledger shards it moves and these are the adopter's own. He chose, at a mid-session picker, to reset that commit and apply `--tier 1`: 13 of 13 proofs hold, one test failed (`RUNNER` at `tests/test_read_budget.py:67`, repaired), and CI is back to 3,942 passed, 9 skipped, 98.34%. Phase 0 ran there in the new layout (dashboard health 96, risk high, the same as before the move; under tier 1 alone the dashboard starts a new history in `methodology/`). Not shown: tier 2 on this adopter.

**P12 DONE at tier all (S287), plan §7.4b:** the second adopter, `feedback-loop-comparison` (a Quarto paper: no remote, no tests, no proofs, no CI, no hooks), was synced from `c2cdbfd` with `--force` and moved in its own repository, three local commits there (`8ce4ed6` sync, `40d2b74` `--tier all`, `2e77a73` a correction of my own line count in the sync's ledger entry); record `methodology-subdirectory-evidence/p12-feedback-loop-comparison-record.md`. **What `--force` overwrote:** `SESSION_RUNNER.md` and the research workstream, both older canonical copies (nearest historical versions differ by 3 and 10 lines; the adopter's copy adds nothing of its own), matched by `diff` before the force. **Its own build** (`quarto render index.qmd`, HTML and PDF, in `--no-local` clones): exit 0 and 0 warnings in the unsynced original, the synced control, tier 1, tier all and a fresh clone of the real `40d2b74`, the HTML and the PDF text byte-identical in all five; health 59 and risk 0 before and after the move (the same tool). **What tier 2 cost:** 23 relative links in the project's own `methodology/SESSION_NOTES.md` (0 before in the real tree), which the tool reports and does not edit; tier 1 leaves that file where it is, and the rehearsal's tier 1 left the count unchanged. `check-ledger` exits 1 before and after (the adopter's `CHANGELOG.md` has the older heading format, 4 findings). Two lines of the adopter's prose now point at the root: `README.md:21` and `PLAN.md:99-107`. Phase 0 ran in the new layout in a fresh clone of the result (0 undocumented). **Not shown:** CI or a push (there are none), a render in the real tree.

**S288, his addition (2026-10-09), plan §7.6 and [`findings-register.md`](methodology-subdirectory-evidence/findings-register.md):** the plan now also aims the adopter runs at making the sync route an adopter takes alone robust. Every finding of a run is a register row (fixed with its test, open where tracked, or declined); a session reads the register before it acts; and a finding the tool's own checks did not see is fixed in a session of its own BEFORE the next adopter unless he chooses otherwise at its picker. Seeded with nine findings from P7, S284, P11, S286 and P12; **F5 is the first**, P11's: the tool's checks did not see the 41 tests and 2 proofs that broke, which is the tool follow-up already listed below as his call to build. D8's pull request, if any, carries the register.

**F5 DONE (S289), plan §7.6, register row F5, record [`f5-machine-read-list-record.md`](methodology-subdirectory-evidence/f5-machine-read-list-record.md):** the tool follow-up. `hit_category(path, text)` (`bin/migrate-layout:442`) sorts a file that names a moved path into nine categories (was five): `ci`, `hooks`, `tests`, `proofs`, `scripts`, `config`, `harness`, `ledger`, `other`; `scan_hits` keeps its matching rule and adds `paths` to each machine-read category, one row per file, uncapped, with mentions, mentions on non-comment lines, names and the first code-line mention; the text prints them under a sentence that they are candidates the tool does not run. His choices at the design gate: list only (no refusal), split `other`, implement. **Measured:** P11's adopter at `63cedc5` printed `other` 2,647 mentions in 73 files with 25 sites and none of the 4 files that broke; it now lists all 4 and the split sums to the same 2,647 and 73; the old tool and the new agree on `ledger`, `harness`, `ci` and `hooks` and on the sum of the split on 10 real clones; 24 of the S286 survey's 25 candidates are listed with the matching kind (the 25th names `.gitattributes`, which that migration leaves in place; 5 extras are `airqino`'s nested `docs/methodology/` copy); tests 136 to 150, gate floor 150; the mutation rounds, 23 of 30 killed and 7 survivors each pinned by a new test, then 7 of 7. **Open:** F10, a pattern that names a moved file by stem is not seen (`nprcgenekeepr`'s `.Rbuildignore`, 16 regex lines, listed only for 3 comment mentions); an `--apply` prints the list after it applied. **Not shown:** an adopter that acted on the list.

**F10 and F11 DONE (S290), plan §7.6, register rows F10 and F11, record [`f10-pattern-rule-record.md`](methodology-subdirectory-evidence/f10-pattern-rule-record.md):** F10 was what F5's whole-name list could not see: `nprcgenekeepr`'s `.Rbuildignore` holds regular expressions (`^SESSION_RUNNER.*\.md$`), which name no file, so the tool listed it only for 3 comment lines. His choices at the design gate: **the pattern rule in place of the stem rule**, and to record F11 and fix it in the same change. `pattern_exposure(text, mapping)` (`bin/migrate-layout`, before `DIR_RE`) reads every non-empty line as a case-insensitive regular expression (a `#` line included: R 4.6.1 left `ALPHA.md` out of a probe package under `# |ALPHA`), a line covers a path or a directory above it, and a moved file is exposed when a line covers where it is and none covers where it goes; the probe packaged `methodology/SESSION_RUNNER.md` after the move and `^methodology$` stopped it. The `.Rbuildignore` row gains `patterns`; a line `re` cannot compile or that holds a POSIX class is counted as not evaluated. F11: `is_pattern_list` files a dot-file ending in `ignore`, `.gitignore` apart, under `config` (vsce 3.6.0, read and run, takes a bare name in `.vscodeignore` as the project root's). **Measured:** before building, the stem rule added 68 files to F5's list and none was real (127 of 183 printed rows were the word `dashboard`); the old tool and the new agree on the other 7 kinds, in rows and totals, on 10 real clones, and differ in exactly two places (`nprcgenekeepr`'s `.Rbuildignore`: 22 lines cover 143 map entries, 122 of them under `docs/` by `^docs$`; `vscode_quarto_ext`'s `.vscodeignore`: other to config); 25 of the survey's 25 candidates by the code-line test (24 before); tests 150 to 182 (24 run red first, 7 written with the code, 1 from the mutation round), mutation 37 of 40 then 2 of 2, the survivor equivalent. **Three figures stated at the design gate were wrong and are corrected in the record:** the stem rule's new files held 0 real, not 1; the pattern rule reads 22 lines, not 21; the file has 99 non-comment lines, not 34. **Not shown:** an adopter that acted on the row; `R CMD build` on `nprcgenekeepr` itself. **Limits, stated in the tool's text:** only the root `.Rbuildignore` is evaluated; a CI glob (`docs/**`) and a module imported by its stem are not seen.

**P13 DONE at tier all (S291), plan §7.4c, record [`p13-airqino-record.md`](methodology-subdirectory-evidence/p13-airqino-record.md):** the third adopter, `airqino` (a Flask app, 144 tests, no CI, no hooks, a GitHub remote, idle since 2026-09-18 and level with its origin), was rehearsed in 6 `--no-local` clones (base, synced, tier 1, tier all, and two tier-all arms with its four untracked files copied in), then synced from `41296a1` without `--force` (`da595cb`: 21 files updated, `.gitattributes` created, with its own ledger entry under a new `## 2026-10` heading, the project's convention) and moved at `--tier all` (`f7a0194`: 30 renames, 27 at 100%, `CLAUDE.md` and `.gitignore` edited, 4 untracked files moved plainly, the tool's entry placed under the same heading). **Identical before and after:** 144 passed and 2 xfailed, the two gates (2/2, results `2993256f954d`), `bin/status` 23 of 23 `current`, the dashboard 68 and risk 0 (a fresh clone), `check-ledger` exit 0; the three generated files and `docs/HARDWARE.html` byte-identical; `.git/info/exclude` restored byte-for-byte. **Cost of tier 2:** 1 relative link in the ledger header (P12: 23). **Three findings, rows F12 to F14:** F12 the tool refuses a tree whose only dirt is generated files it would itself move, and exits 4 (commit made) unless the moved names are excluded too; F13 tier 1's `links` row counts the four unmoved seeds as dangling; F14 the adopter's nested older copy of this repository (19 files) stays. **Not shown:** an adopter session after the move; a push (its own go-ahead; 2 commits ahead of `origin/main`); `quality_ratchet.py` or the dashboard in the real tree (they write the project's untracked files).

**P14 DONE at tier all (S292), plan §7.4d, record [`p14-church-growth-record.md`](methodology-subdirectory-evidence/p14-church-growth-record.md):** the fourth adopter, `church_growth` (a doc-only content repository, 42 tracked files, no remote, tests, CI or gates, a tracked and armed older ledger hook, idle since 2026-08-10, one stray untracked `__pycache__/`), was taken out of plan order at his Phase 0 pick because a Claude session was running in `nprcgenekeepr` and in `mts-system`. It was rehearsed in 6 `--no-local` clones with its hook armed (base, synced, tier 1, tier all with the old hook, tier all with the layout-aware hook, and the real tree's non-tracked files copied in), then synced from `9ccf08c` without `--force` (`2f1389c`: 16 files updated, 8 created, with its own ledger entry), its ledger hook replaced with this repository's (`4cdf70a`), and moved at `--tier all` (`62f7d8a`: 30 renames, 27 at 100%, `CLAUDE.md` edited on 16 lines, 2 ignored generated files moved plainly, the tool's entry above the hook's and the sync's). **The measured case:** after the move a later commit with no ledger entry exits 0 under the old hook and 1 under the replaced one (the unmoved control: 1). **Identical before and after:** `bin/status` 23 of 23 `current`, the dashboard 49 and risk high with the same doc-only line, `check-ledger` and `check-handoff` exit 1 (stale-format seeds: 29 and 7 findings, the same), the three non-tracked files byte-identical, `.git/info/exclude` restored. **Cost of tier 2:** 0 links. **Two findings, rows F15 and F16:** F15 the tool's `hooks` warning ("will refuse the migration commit") fires on the layout-aware hook itself (`.githooks/pre-commit:303`) though the apply exits 0; F16 the `CLAUDE.md` text rewrite changes 9 lines of the project's own past-tense learnings. **Not shown:** an adopter session after the move; a push (the project has no remote); another clone's hook arming; `quality_ratchet.py` or the dashboard in the real tree.

**P15 DONE at tier all (S296), plan §7.4e, record [`p15-nprcgenekeepr-record.md`](methodology-subdirectory-evidence/p15-nprcgenekeepr-record.md):** the fifth adopter, `nprcgenekeepr` (an R package: 1,547 tracked files, 7 workflows, 11,017 tests, one declared gate on its tarball size), his pick once it was out of a session. Four local commits there (not pushed; `master` is five ahead of `origin/master`): the sync from `19b9882` (`4f67cb927`, 21 files updated, **`--force` for one file**), nine of its own files edited before the move (`74804498a`), the move (`0e2663642`: 143 renames, 140 at 100%, `CLAUDE.md` 27 replacements, 4 ignored generated files moved plainly, sha256 identical) and its own 49-line trimmer addition put back at the new place (`5a41dbbdd`). **Measured in `--no-local` clones, 7 arms and a fresh clone of the result:** with the project's untracked per-clone hook (`.git/hooks/pre-commit`, a root path to `context_budget.py`) the apply exits 3 and rolls back, at either tier; rewritten by `context_budget.py install-hook` it applies (F18), and after the move it still refuses a commit that grows `CLAUDE.md` past its ceiling. **Tier all as the tool leaves it:** 0 failed, skips 187 to 189 (`test_handoffsReceiptPlacement.R`), and `.Rbuildignore` covers none of the 143 moved files, so the package tarball goes 3,775,455 B to 8,494,054 B, past the project's own gate (5,000,000 B); after the nine edits 11,040 tests, 0 failed, 187 skipped, tarball 3,775,628 B in a clone of the result, the gate `1/1 pass`, the dashboard 96 and risk 0 as before (F20). **The sync's overlay would have dropped the project's own 49-line addition to `methodology_trim.py`** (the `SESSION_NOTES.md` ledger spec: 38 of 39 records planned before, `NO_CONFIG` exit 3 after), and it can only come back after the move (F19, F7). Tier 2 cost 110 links in the project's own ledgers (F9 shape); tier 1 reproduced F13 (0 to 4). **Not shown:** a push or a live GitHub run of the four CI filters, `R CMD check`, `build-document1-evidence.R` run, another clone's hook arming.

**P16 DONE at tier all (S297), plan §7.4f, record [`p16-chat-verification-record.md`](methodology-subdirectory-evidence/p16-chat-verification-record.md):** the sixth adopter, `chat_verification` (a doc-only content repository: 36 tracked files, no remote, tests, CI or gate, a tracked older ledger hook, its own S9 claim still `pending`), was taken out of plan order at his Phase 0 pick (a session ran in `mts-system`, `vscode_quarto_ext` and `wsfct`; `Philippians` and `dalia_martinez_funeral` were dirty). Five local commits there, none pushed (no remote): its one modified tracked `dashboard_history.jsonl` committed as the F12 remedy (`b41fb8d`), the sync from `59887b4` (`ee28226`: 19 updated, 4 created, nothing refused, no `--force`), the layout-aware hook (`a3174b3`), the move (`ebbfabd`: 32 renames, 29 at 100%, `dashboard.html` moved plainly, `CLAUDE.md` 14 replacements on 8 lines) and the correction of the tool's ledger entry (`0a8ef90`). **Measured in 6 `--no-local` clones and a fresh clone of the result:** a later commit with no ledger entry exits 0 under the old hook after the move and 1 under the replaced one (C5); the tool's checks, `context_budget.py` and `check-ledger` (83 findings) read the same before and after; the ignored files are byte-identical. **Findings F21 and F22:** F21, the tool's ledger entry landed inside an example code fence in the ledger header (`bin/migrate-layout:362-376`), unseen by every check, the only one of 12 committed ledgers read; moved by hand in its own commit, the tool fix open (his call); F22, the dashboard 49 to 45, the `has_docs_dir` credit plan §7.2d stated. **Not shown:** a push (no remote), CI, another clone's hook arming, an adopter session after the move.

**P17 DONE at tier all (S298), plan §7.4g, record [`p17-vscode-quarto-ext-record.md`](methodology-subdirectory-evidence/p17-vscode-quarto-ext-record.md):** the seventh adopter, `vscode_quarto_ext` (a VS Code extension: 430 tracked files, 4,583 unit tests, no hook, no CI, two declared gates, a 66 GB untracked `scratchpad/` it deliberately does not ignore), his Phase 0 pick (the only adopter with no live session and a clean tracked tree) with the push of `0a2921d` and the HANDOFFS trim done first, then at one picker tier all, a local exclude for the scratchpad, and the run. Three commits there (pushed to its own `origin/master` at S299, `507b9348..e35d1657`): `9a53b909` (`methodology/**` in its `.vscodeignore`), `a5b0ed9d` (the sync from `8df554b`: 21 updated, `.gitattributes` created, nothing refused, no `--force`) and `e35d1657` (the move: 36 renames, 33 at 100%, `CLAUDE.md` 21 lines). **Measured in 6 `--no-local` clones and a fresh clone of the result:** tests 4,583 in every arm; as the tool leaves it (tier 1 and tier all) `npm run check-package` FAILS, 65 and 78 files against 42, the ratchet 1/2, while every check of the tool reads green; with the one line, 42 files, 2/2, and `vsce package` gives 44 entries and 1,935,373 B before and after; the `ledger-lag` gate's command is rewritten and follows the ledger (a later commit with no entry reads 1, with an entry 0); links 0 to 18 project links at tier all (6 in ledger headers, F9) and 0 to 4 at tier 1 (F13); dashboard 76 to 76. **Findings F23 and F24:** F23, a clone under a path containing `scratchpad` makes vsce list nothing (fixed: both scripts refuse such a `SCRATCH`); F24, the tool listed `.vscodeignore` (F11) and did not evaluate it (fixed in S299, below). The adopter's `.git/info/exclude` was restored byte for byte; its non-tracked files have the same sha256 before and after.

**F24 FIXED (S299), plan §7.6, record [`f24-vscodeignore-record.md`](methodology-subdirectory-evidence/f24-vscodeignore-record.md):** his pick at the S299 Phase 0 picker. `bin/migrate-layout` reads a tracked root `.vscodeignore` as vsce 3.9.2 reads it (`vscodeignore_exposure`, F10's shape: listed, never edited, no refusal; vsce's default list is line 0): a moved file is exposed when it is ignored where it is and packaged where it goes. Measured against the real library and the real packager: the 67 rows of the test table agree with minimatch 10.2.5; 4.76 million glob pairs and 900 random `.vscodeignore` files agree with minimatch and `vsce ls`; 34 new tests, 62 of 63 mutants killed (the survivor is equivalent); the tool's default list is vsce's, in order; and on `vscode_quarto_ext` at `507b9348`, synced and moved in clones, **the tool names 23 of 23 files at tier 1 (65 files after) and 36 of 36 at tier all (78 after), the same files as `vsce ls`, and none once the adopter's own `methodology/**` line is in (42 after)**. Not shown: the next adopter acting on the row; any other pattern list (`wsfct` tracks a `.vercelignore`: still listed and never judged; read its dialect before that adopter's claim); a refusal (not built, his to change).

**S308 — D8's pull request PLANNED and DECIDED (his picker, 2026-10-13, all four as recommended):** [`upstream-pr-composition-plan.md`](upstream-pr-composition-plan.md), evidence in [`pr-composition-evidence/`](pr-composition-evidence/). The fork differs from `upstream/main` by 56 files, +25,804 / −1,409 outside `docs/` and the ledgers, about half from before this plan and never sent; porting only the directory hunks is 52 hand-resolved conflicts; `bin/tests.sh` on upstream's tree with the fork's shipped files over it reads 484 / 14 / 2, all 14 fixtures of this repository's own history or a stricter checker meeting upstream's ledger. D1 build now and decide the §7.6 waiver at the final approval; D2 one pull request, a two-part series of commits, themes A to D; D3 the whole dashboard lineage (overrides the 2026-09-27 hold); D4 wait for #94 and #92, scrub tokens in a separate commit, carry the register, plan and records. **Next: PR2**, the candidate branch in a scratch clone, un-pushed (plan section 5). Nothing sent. **S311: Part 1 built** (local branch `pr2/candidate`, one commit `bbe0dc3` on `upstream/main`, 9 files, +7,765 / -575; clean-clone ratchet 12/12, suite 271/0/0; [record](pr-composition-evidence/part1-record.md)). **S312: Part 2's first layer built** (the resolver and the scanner: `pr2/candidate` is `14ef959`, 7 files, +1,225 / -2; clean-clone ratchet 13/13, suite 272/0/0, the scanner reads 158 sites by design; [record](pr-composition-evidence/layer1-record.md)). **S313: layer 2 built** (the gate layer, the ledger hook and the ratchet 1.3.0: `pr2/candidate` is `fd96593`, 6 files, +1,035 / -113; clean-clone ratchet 13/13, suite 298/0/0, the scanner reads 121 sites; 1.2.0 cannot be built and 1.4.0 and 1.5.0 touch no layout code, so those two are their own commit, next; [record](pr-composition-evidence/layer2-record.md)). **S314: layer 2b built** (the ratchet's 1.4.0 and 1.5.0: `pr2/candidate` is `c8c0b21`, 4 files, +696 / -20; clean-clone ratchet 13/13, suite 298/0/0, 36 of the 39 new tests fail on 1.3.0; [record](pr-composition-evidence/layer2b-record.md)). **S315: layer 3 built** (the trimmer 1.8.0: `pr2/candidate` is `98ca7fc`, 5 files, +1,135 / -96; clean-clone ratchet 13/13, suite 298/0/0, 33 of the 37 new tests fail on 1.7.0; #94 now conflicts in 3 files and 15 regions, the fork tip's own count; [record](pr-composition-evidence/layer3-record.md)). **S316: layer 4 built** (the context-budget gate 1.4.0: `pr2/candidate` is `e9c5cb8`, 4 files, +356 / -22; clean-clone ratchet 13/13, suite 298/0/0, 10 of the 15 new tests fail on 1.3.1; #94 still 3 files and 15 regions, #92 clean; the scanner reads 93 sites; [record](pr-composition-evidence/layer4-record.md)). **S317: layer 5 built** (the dashboard 2.22.0: `pr2/candidate` is `dd581fe`, 5 files, +1,350 / -238; clean-clone ratchet 13/13, suite 298/0/0, 32 of the 41 new tests fail on 2.21.0; #94 still 3 files and 15 regions, #92 clean; the scanner reads 14 sites; [record](pr-composition-evidence/layer5-record.md)). **S318: layer 6 built** (the sync layers: `pr2/candidate` is `0aa1897`, three commits, 9 files, +1,472 / -112; clean-clone ratchet 15/15, suite 299/0/0, 70 of the 82 new sync tests fail on the parent's tools; #94 still 3 files and 15 regions, #92 clean; the scanner reads 0 sites and is a gate; [record](pr-composition-evidence/layer6-record.md)). **His S317 close-out picker answered the checker call: leave `bin/check-handoff` and `bin/check-ledger` out of the pull request and scope the scanner to the tools adopters receive plus the hook (plan section 7, D5).** **S319: layer 7 NOT built; the tool's own suite fails 10 of 280 tests on the candidate** (`bin/migrate-layout` runs `check-ledger` and `check-handoff` before and after a move and the candidate's are legacy-only: 9 tests need the checkers, all 10 need the prose; with both added from the tip the 280 pass; [record](pr-composition-evidence/layer7-record.md)). **His S319 picker amended D5 to option (b) and reordered: the checkers' layout hunks (10 sites, hand-built as upstream's blob plus those hunks), then the prose, then `bin/migrate-layout` last.** The fork tip's `migrate-layout-unit-tests` count gate passes over a red command-level suite (a gate with an `extract` ignores the exit code, and `bin/tests.sh` runs only two fast classes of it); the candidate's version should be a pair of gates over one command; the fork-side repair is his call, not made. **S320: the checkers' layer built** (`pr2/candidate` is `505541c`, two commits, 7 files, +364 / -26: `bin/check-ledger` is the tip's blob whole, `bin/check-handoff` is upstream's plus seven edits cut from the tip's text, the 11-test suite, its gate and the scanner's scope; clean-clone ratchet 16/16, suite 300/0/0, 6 of the 11 new tests fail on the parent's tools, the second mutation round's three survivors became tests and 22 of 22 mutants are killed; the scanner reads 0 sites in 14 files; #94 still 3 files and 15 regions, #92 clean; with the tip's prose added the migration tool's 280 tests pass; [record](pr-composition-evidence/layer6b-record.md)). The same three tests are absent from the fork's own suite (his call). **S321: the prose layer built** (`pr2/candidate` is `18cda0f`, five commits, 19 files, +95 / -61: the layout hunks only of the 17 differing framework documents, 54 of 62 hunks, and the 8 that are not layout stay out, the unmeasured-gate clause among them is his call (plan D6); clean-clone ratchet 16/16, suite 301/0/0; the migration tool's 280 tests pass on the layer against 10 of 23 failing at the parent; mutants: 28 of 35 reference hunks killed, the 19 layout-text hunks are read by no check; the legacy layout's relative links fall from 116 to 80; #94 still 3 files and 15 regions, #92 clean; [record](pr-composition-evidence/layer6c-record.md)). **S322: the last layer built** (`pr2/candidate` is `ab35e96`, two commits, 6 files, +4,483 / -2: `bin/migrate-layout`, its suite and the sync suite are the tip's bytes whole; the layer's own hunks are the `COPIES` entry, one restored assertion, a wiring block and two gates over one command; clean-clone ratchet 18/18, suite 302/0/0, the 280 tests OK; the paired gate reads a red command-level suite as 280 pass and 1 fail from one run; over the 12 adopters the migration columns are equal in all twelve against the fork tip's, and the candidate's `bin/sync` needs `--force` for 9 of 12 where the fork's does not, the adopters holding earlier fork versions (PR3's first row); #94 still 3 files and 15 regions, #92 clean; [record](pr-composition-evidence/layer7b-record.md)). **Next: D6's small commit, then the scrub, then PR3.** **S323 to S325 built D6's small commit, the scrub and BL-113's reduction commit (the plan's status line).** **S326: PR3 done** (`pr-composition-evidence/pr3-adopters.py` over the 12 adopters in `--no-local` clones: 10 refuse a plain `bin/sync`, 38 of the 39 refused files are fork versions and one is F19's, one forced sync and then plain, 0 seeds changed by either tool, upstream's tool gives a migrated project a second copy; [record](pr-composition-evidence/pr3-record.md)). **S327: PR4's text drafted** ([`upstream-pr-body.md`](upstream-pr-body.md), draft 3, read by two fresh reviewers in turn; every number re-run on `ced2c82`: suite 302 / 0 / 0, gate 18/18, the first commit alone 271 / 0 / 0; the branch deletes four of upstream's own tests and has four text defects, unfixed; [record](pr-composition-evidence/pr4-record.md)). **Next: his approval of the text, the four fixes on the candidate, then PR5.**

**Next action:** P18, the next adopter, at the tier and in the order he picks (F5, F10, F11, F15, F20, F21, F23 and F24 are fixed; F12 and F16 are declined, S295 and S294, and F22 by design; F6, F8, F13, F14, F17 and F19 await his triage; F25 to F28 are open since S302 (read F26 and F27 before `mts-system`'s claim: its archiver fails on the real tree after the plain migration while its tests stay green), F29 to F32 are fixed and F33 is fixed for its adopter (S303 to S310); plan §7.4 and §7.6: read the register first, F18 (rewrite a per-clone context-budget hook before the apply), F2 for an adopter with a ledger hook (`wsfct`'s is untracked), F7 and F19 (match every file `bin/sync` refuses against the canonical history before `--force`: it may carry the project's own addition, which the overlay drops; `p15-f7-match.py` does the match), F20 (rehearse the adopter's own gates, package build and what ships, as well as its tests; `p17-rehearsal.sh` and `p17-final-clone.sh` are the P-series scripts; the latest are S309's `bl105-p4-vscode-rehearsal.sh` and `bl105-p4-vscode-final-clone.sh`), **F23 (run every clone under a path without the word `scratchpad`)** and §5 of the F12 record before the claim of an adopter with a generated or large untracked file in its tree (a local `.git/info/exclude` line for the run, restored byte for byte, as at P17); his go-ahead; rehearse in clones at each tier first with the hook armed). **Which adopter:** run `pgrep -x claude` and `lsof -a -p <pid> -d cwd` at the next Phase 0 before offering any. At S298's Phase 0 `wsfct`, `mts-system` and `nprcgenekeepr` had a live session (`vscode_quarto_ext`'s had ended: P17), `Philippians` (his uncommitted `sermons/03-joy-in-knowing-christ.*` edits) and `dalia_martinez_funeral` (6 files) were dirty, and `claude_work` has no commit; `wsfct` is last, and only on a clean default branch. **At S300's Phase 0** the same three (`wsfct`, `mts-system`, `nprcgenekeepr`) again had a live session (`wsfct` and `nprcgenekeepr` had a clean tree, `mts-system` 1 dirty line); `Philippians` (4 dirty lines), `dalia_martinez_funeral` (6) and `claude_work` (16) were dirty: none free. Left from the survey (S286, `methodology-subdirectory-evidence/s286-adopter-survey-record.md`): one or two files read a moved path in `dalia_martinez_funeral` (an old `bin/check-handoff`), `mts-system` (`scripts/learnings_archive.py`) and `wsfct` (two TypeScript scripts); none in `Philippians`. A hit is necessary, not sufficient (the control named 25 files and 4 broke). **His calls:** the adopter and tier for P18 on; the order; tier 2 on `model_project_constructor`; `airqino`'s nested copy (F14); `church_growth`'s two stale seeds and a `__pycache__/` line in its `.gitignore` (record §9); the two stale lines in `feedback-loop-comparison`; `chat_verification`'s pending S9 claim and its BL-15 (its own work); **`vscode_quarto_ext`'s own mandatory reads, far over their ceilings** (its three commits were pushed at S299); the release number and any tag; B2 stays his call (BL-104). **Decided since this paragraph was written (S300), re-derived S436:** BL-105 (option B, his S301 pick; the tool S303, the prose S304, `vscode_quarto_ext` done S309: its row in `BACKLOG.md`) and D8 (its one pull request: composed and decided S308 at his picker; #94 and #92 merged 2026-10-24; open upstream as #99 since 2026-10-30: BL-101's row in `BACKLOG.md`).

**Index-row summary of P1 to P17 and F5 to F24, moved here from this item's row in `BACKLOG.md` at S423 (verbatim, as the row carried it through S299; it overlaps the paragraphs above, and a few figures appear only here, for example F15 fixed at S293 and the tarball's 3.78 to 8.49 MB):** **P1 done (S274):** the layout resolver, fixtures in both layouts and the literal scanner, RED on purpose (177 sites in the shipped tools); no shipped tool changed. **P2 to P6 done (S275 to S279), one layer each, RED first** (plan §7.2a to §7.2e): the ledger hook and `quality_ratchet.py` (X2, a later commit with no ledger entry after the ledger moved, is refused and a permanent test), the trimmer and the close-out report, `context_budget.py` and the checkers (the tie rule is unconditional, his S276 decision), the dashboard (2.22.0) and the sync layer (`NEW_LAYOUT`, `bin/sync --layout auto`, `bin/status`, `bin/check-links --layout`) all read either layout; the scanner reads 0 sites and is the gate `layout-literals`; the old and new tools print the same on 12 of 12 real adopters. **For him:** a migrated project with no `docs/` of its own loses the 4-point documentation credit `docs/methodology/` gave it. **P7 done (S280):** `bin/migrate-layout` (plan §4.7); 128 tests RED first, 78 mutants (14 survivors became tests); **the 12 adopters in `--no-local` clones: 11 migrate, `claude_work` is refused** (a ledger that is only the seed falls to 68%) and `wsfct`'s own hook rolls the commit back until it is updated. **P8 done (S281):** the rehearsal of this repository's own move FAILED the section 3.1 criterion (445 / 11 / 4 against 482 / 0 / 0) and the tool refuses the repository as built (BL-104). **P9 done (S282):** the distributed documents name files by bare name, `SESSION_RUNNER.md` says once where they are and `BOOTSTRAP.md` gains Two layouts; `bin/check-links --layout both` exits 0 (it read exit 1, 36 of 116 links dangling, at the claim) and Test 10 holds it. **P10 done (S283):** adopters may sync from `add55f1`; 12 of 12 adopters in clones keep every path, layout and health (a record, nothing sent). **P11 done at tier 1 (S285) and P12 done at tier all (S287):** `model_project_constructor` (at `--tier all` it broke 2 of 13 proofs and 41 tests although every check of the tool held, so tier 2 waits for his go-ahead) and `feedback-loop-comparison` (synced with `--force`; 30 renames; 23 dangling links in its `SESSION_NOTES.md`). **The survey of the other 11 adopters is done (S286, read-only):** 15 files in 10 adopters read a moved path by name (9 in `nprcgenekeepr`); a hit is necessary, not sufficient. **Added by him 2026-10-09 (S288), plan §7.6 and `findings-register.md`:** every finding of an adopter run is a fix with a test, an open row or a declined one, and a finding the tool's own checks did not see is fixed in its own session before the next adopter unless he chooses otherwise. **F5 done (S289) and F10 and F11 done (S290):** `bin/migrate-layout` lists every test, proof, script, config, CI and hook file that names a moved path, apart from prose; reads a root `.Rbuildignore` as R reads it (in `nprcgenekeepr` 22 lines cover 143 entries of its map; his choice was the pattern rule in place of the stem rule); and files a packager's ignore list (`vscode_quarto_ext`'s `.vscodeignore`) under `config`; `migrate-layout-unit-tests` 182, mutation 39 of 40 killed (records `f5-machine-read-list-record.md`, `f10-pattern-rule-record.md`). **P13 done at tier all (S291):** `airqino` was synced without `--force` and moved (30 renames, 4 untracked generated files moved plainly); tests, gates and dashboard are identical before and after, 1 link dangles in its ledger header; findings F12 to F14 (record `p13-airqino-record.md`). **P14 done at tier all (S292), out of plan order (a session was running in each of the next two):** `church_growth` (doc-only, no remote, tests or CI) was synced without `--force`, its older ledger hook replaced in its own commit, and moved: 30 renames, dashboard unchanged, 0 links dangle; findings F15 and F16 (record `p14-church-growth-record.md`). **F15 fixed (S293); F16 and F12 declined by his choice and a measurement (S294, S295).** **P15 done at tier all (S296):** `nprcgenekeepr` (an R package) was synced (`--force` for one file carrying its own 49-line trimmer addition, which the overlay drops and which was restored after the move), its untracked per-clone hook rewritten (the old one rolls the apply back), nine of its own files edited before the move, and moved: as the tool leaves it, tier all took its tarball from 3.78 to 8.49 MB against its own 5 MB gate and made 2 tests skip; after the edits 11,040 tests, 0 failed, skips unchanged; 110 links dangle; findings F17 to F20 (record `p15-nprcgenekeepr-record.md`; pushed, its four CI workflows green). **P16 done at tier all (S297), out of plan order (a session was running in three of the others):** `chat_verification` (doc-only, no remote, tests or CI) had its one modified tracked file committed, was synced without `--force`, its older ledger hook replaced in its own commit, and moved: 32 renames, 0 links dangle, the dashboard 49 to 45 (the stated `docs/` credit, F22). **The tool put its ledger entry inside an example block of the ledger's header and no check saw it (F21; moved by hand there; the tool is fixed, S300)** (record `p16-chat-verification-record.md`). **P17 done at tier all (S298):** `vscode_quarto_ext` (a VS Code extension, 4,583 tests, no hook or CI, a 66 GB untracked `scratchpad/`) was synced without `--force` and moved: 36 renames, 18 project links dangle (F9), 0 in a framework document. **As the tool left it, the project's own release gate read 78 files against 42 with every test and every check of the tool green (F24);** one line of its own `.vscodeignore` before the move brings back 42 files, ratchet 2/2 and a byte-identical package; F23 (a clone under a `scratchpad` path reads wrongly) is fixed in the scripts (record `p17-vscode-quarto-ext-record.md`). **F24 fixed (S299):** `bin/migrate-layout` reads a root `.vscodeignore` as vsce reads it: it names all 36 files at tier all and 23 at tier 1, none once the adopter's line is in, the same as real `vsce ls` (record `f24-vscodeignore-record.md`).

<a id="bl-102"></a>
**BL-102 — `quality_ratchet.py install-hook` computes the tool's path with `abspath` where git names the toplevel by its real path, so the hook it installs loses its layout twin under a symlinked checkout path. Raised 2026-10-07 (S277) while writing the same function for `context_budget.py`; recorded, not fixed (FM #17).**

**Reproduced (S277, a scratch repository at a `tempfile.mkdtemp()` path, which on macOS is `/var/folders/...` while git reports `/private/var/folders/...`):** `python3 <tmp>/quality_ratchet.py install-hook` writes a hook whose tool list is `for t in "../../../../../../../var/folders/.../quality_ratchet.py"`. A first commit passes (the seven `../` climb out of `/private/var/...` to `/` and descend `/var/...`, which resolves through the symlink), so the defect is silent. `layout_twin(rel)` returns None for a path that is neither `quality_ratchet.py` nor `methodology/quality_ratchet.py`, so after the methodology files move under `methodology/` the hook has nothing to try and refuses every commit ("not found ... refusing, not passing"), the failure the twin exists to prevent. The budget tool showed it first: its hook test, which runs a real commit through the installed hook after a move, failed on exactly this path until `install_hook` used `realpath` on both sides.

**Fix shape (not done):** `tool = os.path.relpath(os.path.realpath(__file__), os.path.realpath(top))` in `install_hook` (`starter-kit/quality_ratchet.py:540`), version 1.3.1, and a test in `tools/test_quality_ratchet.py` that installs from a symlinked tempdir path and commits across a move (the existing `TestTheInstalledHookAcrossTheMove` uses `realpath` tempdirs, which is why it cannot see this). The tool is distributed, so adopters receive it at their next `bin/sync`: a patch release's worth of reach, not an upstream-only change. The authoring repository's own hook is the hand-written `.githooks/pre-commit`, which does not use this function.

**Not started:** any of it.

<a id="bl-103"></a>
**BL-103 — `quality_ratchet.py --run` reports a gate that exceeds its 600 s as `unmeasured (exit 127)`, and nothing refuses an unmeasured gate. Raised 2026-10-07 (S280), found by the first full gate run after BL-101 P7 wired its suite into `bin/tests.sh`.**

**What happened.** `starter-kit/quality_ratchet.py:96` `run()` returns `127, "", str(e)` for an `OSError` and for a `TimeoutExpired` alike, and `run_gates(root, cfg, timeout=600)` gives every gate 600 s. At S280 the shell suite took 5.5 minutes; wiring `tools/test_migrate_layout.py` (128 tests, 265 s) into it made 10.7 minutes, so `tests-sh-passed` (floor 476) and `tests-sh-failed` read `unmeasured`, note `extract matched nothing (exit 127)`, and the summary was `16/18 pass · 0 fail · 2 unmeasured`. The pre-commit hook compares thresholds and does not refuse an unmeasured gate; S280 saw it only because it read the run. **Repaired for P7:** only the fast classes (`TestThePureRules`, `TestUsageAndNothingToDo`, about 2 s) are wired into `bin/tests.sh`; the full suite is the gate `migrate-layout-unit-tests`. **Not repaired here (a distributed tool, its own go-ahead and session, 1.3.2):** (1) report a timeout as `timeout (600 s)`; (2) let a gate declare `timeout_seconds`; (3) a rule that a gate run cited in a receipt has `0 unmeasured`, or a gate that counts the unmeasured. **Today the only guard is a person reading the summary line**, so a session that adds time to `bin/tests.sh` should time it (5.5 minutes at S280 before the wiring; the limit is 600 s) before it commits. **Seen again at S287, with no change to `bin/tests.sh`:** at a machine load average of 15 to 21 (other processes) the full gate run took about 35 minutes and read `15/18 pass · 0 fail · 3 unmeasured` (`tests-sh-passed`, `tests-sh-failed`, `migrate-layout-unit-tests`, each `extract matched nothing (exit 127)`); run by hand the shell suite took 1,835 s (483 passed, 0 failed, 0 skipped) and the migrate-layout suite 794 s (136 tests OK), against 330 to 340 s each unloaded. So the 600 s limit is a property of the machine's load as much as of the suite; `uptime` before a gate run is the cheap check, and fix-shape (3) would have made the receipt refuse the citation.

**S305 (repairs 1 and 2 built; fork only, nothing sent to `KJ5HST/methodology`; the record is [`bl103-evidence/bl103-record.md`](bl103-evidence/bl103-record.md)).** **The defect was larger than this row said.** Run with a 2 s budget over three gates that sleep 20 to 22 s, the 1.3.0 tool read an exit-code `max 0` gate `fail` (measured 127, no note), an exit-code `min 100` gate **`pass`** (127 clears the floor) and an `extract` gate **`pass`** at measured 22, a number read out of the timeout message, which quotes the command line. `ITERATIVE_METHODOLOGY.md:444` says automated checks never pass by timeout; 7 of this repository's 18 gates are the exit-code shape. **Built (`quality_ratchet.py` 1.4.0):** `run_gate_command` reports `timed_out` apart from the exit code; a timed-out gate is `unmeasured`, `measured: null`, note `timeout (N s)`, in every shape; `timeout_seconds` per gate (a positive finite number; `config_defects` names the rest), and gates sharing a command run it once under the largest budget any of them has; `compare` warns, never refuses, on a changed or removed one; `--selftest` 25 to 28 checks; the seed's `_gate_schema` names it. **Held by** 100 tests (81 before; the `ratchet-unit-tests` floor is 100), a pinned `results` hash that the 1.3.0 tool computed, the old and new tools equal over one adopter manifest, and a mutation round of 23 mutants (6 survived round 1, each a behaviour no test named; 0 of 7 in round 2). `.quality-gates.json` declares 3600 s on `tests-sh-passed`, `tests-sh-failed` and `migrate-layout-unit-tests`. **Open:** repair 3. [BL-107](#bl-107), the command that keeps running after the timeout, was closed at S306 (`quality_ratchet.py` 1.5.0).

**S307 (repair 3 built; fork only, nothing sent to `KJ5HST/methodology`; the record is [`bl103-evidence/bl103-repair3-record.md`](bl103-evidence/bl103-repair3-record.md)).** The hole: `bin/check-handoff:266` checks that a receipt cites a gate run and never what the run reads, so a citation with unmeasured gates passed. Measured over 413 citations (this repository and 5 sibling projects) exactly one read unmeasured above 0, S287's, the case this row was raised for. **Built:** `validate_gate_citation` refuses the newest complete receipt unless an `unmeasured: <gate>, <gate>` clause names at least as many gates as the largest `U unmeasured` any citation reads (his pick at the Phase 4 picker: a named exception, not an outright refusal and not a report); the rule is one sentence in the runner's 3E (`starter-kit/SESSION_RUNNER.md:284`, which reaches adopters), the seed's §Citing the gate run (new adopters only) and `HOW_TO_USE.md:766`. **Not built, and why:** a gate that counts the unmeasured reads the previous run's results, never its own (measured, `counting-gate-demo.sh`). **Held by** 20 new rows in the gate-citation block of `bin/tests.sh` (`tests-sh-passed` floor 477 to 503, measured) and 18 mutants in two rounds (9 survived round 1, each a behaviour no test named; 18 of 18 killed in round 2). **Open:** the dashboard mirror of `timeout_seconds`, whether 3600 s stays, and whether `--run` should print the unmeasured names in the lint's form (a 1.6.0).

**S452 (option (c) built; fork only, nothing sent to `KJ5HST/methodology`; the record is [`bl103-evidence/bl103-repair4-record.md`](bl103-evidence/bl103-repair4-record.md)).** `quality_ratchet.py` 1.7.0: after `cite in the receipt:`, a run that reads unmeasured gates prints `and name them:` and `unmeasured: <gate>, <gate>`, the gates in the manifest's order, each name whole, plain text, on `--run` and `--status` and never in `--json`; nothing else changes (the summary line, the results hash and the file's keys are the same, and a clean run prints what 1.6.0 printed). **Held by** 17 new tests (15 written first and read red on 1.6.0; 2 from a 29-mutant round: 25 of 27 real mutants killed in round 1, the two survivors killed in round 2; the `ratchet-unit-tests` floor 190 to 207), a smoke in which the real `bin/check-handoff` accepts the pasted pair and refuses the bare citation, and the 26 gates through the tool's own `--run` in a scratch clone (26/26, results `45bb9454357f`, manifest `597970e9ef98`, 47 min 46 s). **Not built, and why:** sanitizing a name the lint cannot read. `config_defects` accepts any name and the lint reads `[A-Za-z0-9][A-Za-z0-9_.-]*`; none of 67 names in 18 manifests falls outside it; the lint reads such a name as its first word, so two or more in a clause are refused and a lone one is accepted (structure, never truth). The runner's 3E, the seed and `HOW_TO_USE.md` are unchanged: their sentence stays true. **Open:** the dashboard mirror of `timeout_seconds`, whether 3600 s stays, and how 1.7.0 reaches adopters (with 1.6.0: the kept-output plan's P4).

<a id="bl-104"></a>
**BL-104 — Moving this repository's own instance files (the plan's B2) is blocked by four measured defects and one known cost. Raised 2026-10-07 (S281), found by BL-101 P8, the rehearsal of that move in scratch clones.**

**What was run.** `bash docs/planning/methodology-subdirectory-evidence/p8-rehearsal.sh` (about 70 minutes; recorded in `p8-rehearsal-output.txt`): two `--no-local` clones of one commit, one unmoved and one moved by `bin/migrate-layout`, eight stages. The real repository is only cloned.

**(1) The tool refuses this repository.** `bin/migrate-layout:589` (`tier-order`) and `:604` (`not-current`): `read_status` runs `bin/status` over the project, and a project that IS the canonical holds `SESSION_RUNNER.md`, the safeguards and the workstreams under `starter-kit/` and `workstreams/`, so 23 distributed files read `missing`. No test in `tools/test_migrate_layout.py` covers a canonical project (searched the file for the word). The rehearsal's driver (`p8-apply-tool.py`) suppresses only `read_status`; with that, the tool plans 255 moves (7 instance files, 248 shard files), rewrites `CLAUDE.md` (18), `.context-budget.json` (1) and `.quality-gates.json` (1), applies as one commit through the hooks (255 renames, lowest similarity 99%) and its own before-and-after checks agree. A repair is a rule in `build_report`: a project whose own `bin/_manifest.py` is the canonical skips the `not-current` check and the tier order.

**(2) The dashboard misses the moved changelog.** `tools/methodology_dashboard.py:2090` and its twin `starter-kit/methodology_dashboard.py` (byte-identical, DISTRIBUTED) add `methodology/` to the probe only when `resolve_layout(path)[0] == "new"`. This repository has no runner at the root or under `methodology/`, so it resolves as `none`, `has_changelog` goes True to False and the documentation score loses its two changelog points: **76 to 74**, the only dashboard metric that differs between the clones. A repair resolves with the `CHANGELOG.md` anchor (plan section 4.3 already says a state-file reader does); it is a distributed tool, so a version bump and a sync.

**(3) Tests that read the root ledgers by path** (canonical-only, so outside the literal scanner's reach). Moved tree 445 / 11 / 4 against 482 / 0 / 0: Test 29 (`bin/tests.sh:1397` on, 2 FAILs), Test 38 (`:2467`, 3 FAILs, the drift guard), Test 39 (`:2937`, 3 SKIPs, no root `HANDOFFS.md`), Test 40 (`:3083`, 3 FAILs and 1 SKIP), the ratchet test (`:3327`, 1 FAIL), the close-out unit suite (`tools/test_close_out_report.py:596` reads `HANDOFFS.md` at the repository root) and four dashboard tests (`TestFrameworkChecklist` for `CHANGELOG.md` and `HANDOFFS.md`, `TestPhaseC1ReadCapClasses`, `TestS38TrimTriggerRow`). The gates `tests-sh-passed` and `tests-sh-failed` read 445 and 11 against floors 476 and 0, which is the 16/18. Each wants the resolver; the floors must not move for it.

**(4) A silent misplacement at the next resync.** The tool leaves `docs/archive/FORK_LEARNINGS-retired.md` and `docs/archive/HANDOFFS-archive.md` (not shards the trimmer wrote), so git sees no directory rename: the plan predicted a file-location conflict for upstream's new shard and there is none; the shard lands in `docs/archive/` beside them, outside `methodology/archive/`, with no conflict to say so.

**(5) Known, not new.** Plan section 5A.4: 4 modify/delete conflicts (both ledgers, both JSON files) at the first resync that carries a maintainer edit, against 3 text conflicts today; git pairs only `.gitattributes`.

**What held.** 126 tracked proofs, 121 exit 0 and 5 exit 1 in both trees, none differs; both ledgers trim and prove in `methodology/archive/` with the hooks on (HANDOFFS keep 2 of 3, CHANGELOG keep 49 of 99); X2 refused in both trees, a commit that co-stages the moved ledger passes, an edit to a committed entry is refused; `git log --follow` reaches 1646 commits from the new path (1645 by the old one, the move being the one more); the root goes from 22 entries to 16.

**Decision for him, before any of this is built.** B2 ships only if the maintainer adopts the layout (then both sides rename the same files) or he accepts hand-resolved ledger conflicts at each resync (plan section 5, D6 and D8). If neither is wanted, (1) to (4) are not worth building and this row closes as DECLINED. If B2 is wanted, (1) and (2) are small, (3) is the bulk, and (4) wants a decision about the two project files (move them too, or leave them and say so).

**Not started:** any of it.

<a id="bl-105"></a>
**BL-105 — Decide whether files the framework prescribes but no tool seeds join the `methodology/` set, `PROJECT_LEARNINGS.md` first. Raised 2026-10-11 (S298) by his questions after the P17 close-out; DECIDED S301 (below), nothing built.**

**The questions, in his words (S298):** "why is nprcgenekeepr's file PROJECT_LEARNINGS.md not moved into /methodology?"; then "provide an argument other than it not being in the manifest for it not being part of the methodology file set. Is it a file that would typically be created in the non 'methodology' use of Claude CLI?"; then "raise it as a decision in the next picker in the next session".

**What was checked (S298, read-only).** Plan `methodology-subdirectory-plan.md` §1 (`:57-60`) and D1 (§9) define "methodology files" as every `DISTRIBUTION` entry of `bin/_manifest.py` plus what the tools generate beside them and the ledger shards, and name `BACKLOG.md`, `CONTEXT.md`, `PROJECT_LEARNINGS.md`, `README.md` and `docs/` as the project's own ("no manifest entry creates them"). **But the framework prescribes this file's name and place:** `starter-kit/BOOTSTRAP.md` Step 5 (`:218-222`, added 2026-06-06 in `1999f4a`, upstream issue #26, PR #27) says to move the growing Learnings subsection of `CLAUDE.md` to "a committed `PROJECT_LEARNINGS.md` at your project root", calls it "project-owned (committed, never synced)" and optional ("most projects never need this"); `starter-kit/CLAUDE_TEMPLATE.md:83` says the same; `bin/check-links:84` lists it among the adopter-local files that sit at the root in either layout. **Five adopters carry a file of that name at their root** (`model_project_constructor`, `mts-system`, `nprcgenekeepr`, `vscode_quarto_ext`, `wsfct`; found by filename only, contents unread); **three of them are already migrated** (`model_project_constructor` at tier 1, `nprcgenekeepr`, `vscode_quarto_ext`). `nprcgenekeepr`'s is 3,220,110 B, extracted from its `CLAUDE.md` on 2026-06-06 (`9ebe8ef06`, the day BOOTSTRAP gained the rule), named in 143 tracked files, 5 of them in its `CLAUDE.md`. To my knowledge Claude Code itself creates no such file (project memory is `CLAUDE.md`, `CLAUDE.local.md` and `.claude/`); not re-checked against its documentation. **S298's first answer to him said the framework never creates the file and the adopter chose it; that was wrong, and was corrected in the same session.**

**For leaving it at the root.** Its content is project prose and no shipped tool parses it; it is optional; BOOTSTRAP and the template prescribe the root, so a move first changes distributed documents; mentions of it inside committed ledger entries are never edited (plan C6).
**For moving it.** The framework names it as the overflow of a methodology construct (Phase 3C's Learnings) and BOOTSTRAP pairs it with `FRAMEWORK_LEARNINGS.md`, which lives in `methodology/`; "no tool reads it" does not separate it from `ROADMAP.md` or `SESSION_NOTES.md`, which move, so the working boundary is "the framework seeds it", which is manifest membership in other words; and the request's own aim was a clean root and a directory that identifies the methodology files.

**Options for the picker (none executed, so none is a costed option yet; fork Learning 57):** (a) keep D1 and state in plan §1 that the boundary is "the framework seeds it", with the reason; (b) add `PROJECT_LEARNINGS.md` as an optional tier-2 manifest entry: a distributed change (BOOTSTRAP, the template, `bin/check-links`, `bin/sync`'s handling of an optional file an adopter lacks, `bin/migrate-layout`, tests), a rename and a `CLAUDE.md` pointer rewrite per adopter (the tool already rewrites `CLAUDE.md` as text), and a second move for the three adopters already migrated; (c) (b) and the other prescribed files (`BACKLOG.md`, `CONTEXT.md`): wider, and not measured (what in the tools reads `BACKLOG.md` was not checked).
**Not measured:** how many of `nprcgenekeepr`'s 143 names are live references and how many sit in committed ledger entries; the other adopters' counts and contents; how `bin/sync` treats an optional manifest file an adopter lacks.

**Next action:** raise it at the next Phase 0 picker among his calls (the S298 receipt's next_steps (d) and the BL-101 Next action name it); record his answer; if (b) or (c), a plan amendment to D1 (his ratification) comes before any tool session. **Not started:** any of it.

**S301 — DECIDED: option B, his pick at the Phase 0 picker (2026-10-12), the recommended one.** `PROJECT_LEARNINGS.md` joins the `methodology/` set as a **companion of the move**: `bin/migrate-layout` moves a project-owned copy when present and rewrites the `CLAUDE.md` pointer, and there is **no manifest entry** (a manifest seed would create an empty file in every adopter, and an optional entry needs a third disposition). Options A (stay at the root) and C (also `BACKLOG.md`, `CONTEXT.md`) were not taken. Plan §1 and D10 say so; the evidence, his two questions answered, the census over the 12 adopters and the phases are in [`bl105-record.md`](methodology-subdirectory-evidence/bl105-record.md). **Measured, not rehearsed:** 14 path literals a program reads in 5 adopters: 3 config rewrites by the tool, 6 that already hold (`nprcgenekeepr`'s `.Rbuildignore` and four workflows ignore `methodology/`; `vscode_quarto_ext`'s `.vscodeignore`), 5 hand edits (`model_project_constructor` 1, `mts-system` 2, `nprcgenekeepr` 2); `bin/migrate-layout` on a migrated tree prints "nothing to migrate". **Next action:** phase 1 of the record's §5, a rehearsal on clones of `nprcgenekeepr` and `mts-system`, which can withdraw B; then the tool, the distributed prose, the adopters. **Not started:** any of it. D8 untouched; nothing outward.

**S302 — REHEARSED (build phase 1): B stands.** The move was simulated with the tool's own rewrite and check functions and one extra mapping, in `--no-local` clones of `nprcgenekeepr` (`5cacf61`), `mts-system` (`d1cf54f`, after its own migration by the tool) and `model_project_constructor` (`ec23bc7`); nothing built, no real tree written. **Result:** `nprcgenekeepr` unchanged (the full 11,163-test suite and its per-file results equal; the tarball gate 3,784,543 B to 3,784,545 B) apart from one script nothing covers; `mts-system`'s archiver fails on the real tree while its tests stay green, before the companion move as well as after it; `model_project_constructor` goes red in 2 tests with 26 skipped (3,942 passed to 3,914) until a constant and two sentences in a project document are edited. **6 files in 3 adopters against the census's 5**; each returns to its base result with its edit. Rows F25 to F30 are in the register; the record is [`bl105-rehearsal-record.md`](methodology-subdirectory-evidence/bl105-rehearsal-record.md). **Next:** build phase 2, the tool, RED first, with F29 (configs read where the layout puts them) and F30 (live links: his call); then phases 3 and 4 (record §7), each adopter's edits in its own commit first. **Not done:** phases 2 to 4.

**S303 — BUILT (build phase 2): the tool.** `bin/migrate-layout` gains the companion rule (tier 2 and `all`, a tracked copy, a runner in either layout), a top-up of a tree it calls migrated (the plan is the companion's move alone, one commit, one ledger entry), the two configs read where the layout puts them (F29) and, as he decided at the Phase 0 picker (**list only**), a list of every link in a live Markdown document to a file the run moves (F30). **Held by** 39 new tests written RED first (27 of the first 35 red for the intended reasons; the file reads 275, 236 before; the gate floor `migrate-layout-unit-tests` 236 to 275) and a mutation round of 32 distinct mutants (31 killed first, 1 after a tier-1 test). **Run on the real population:** in `--no-local` clones of the five adopters that track the file, all five apply with the tool's own checks unchanged, and `nprcgenekeepr` and `mts-system` come out tree-equal to S302's simulation except the ledger entry; the live `nprcgenekeepr` is refused `not-current` by its own edit of `methodology_trim.py` (F7, F19). Record: [`bl105-phase2-record.md`](methodology-subdirectory-evidence/bl105-phase2-record.md); results `bl105-phase2-runs.json`. **Next:** phase 3, the distributed prose (a distributed change: fork first, one pull request later, D8, each outward step his go-ahead), then phase 4, the adopters. **His call:** what a top-up does at a tree with a locally modified TRACKED file. **Not done:** phases 3 and 4.

**S304 — BUILT (build phase 3): the distributed prose.** `starter-kit/BOOTSTRAP.md` (218, 222) and `starter-kit/CLAUDE_TEMPLATE.md` (83-84) say the file lives beside `FRAMEWORK_LEARNINGS.md` in either layout and what `bin/migrate-layout` does with it; `BOOTSTRAP.md` 220 and 439 are bare names under the rule at `BOOTSTRAP.md:68` and stay (his to overrule). **`bin/check-links:84` was code, not prose (F31):** it allowed the file at the project root only, so a link to it from a distributed document dangled in the new layout; it is now `COMPANION_FILES` beside `FRAMEWORK_LEARNINGS.md`, held by one test written red first (`tools/test_sync_layouts.py` reads 82, floor `sync-layout-unit-tests` 81 to 82) and 9 mutants, 9 killed. **Adopter cost, simulated:** a project synced before reads `BOOTSTRAP.md` and `CLAUDE_TEMPLATE.md` one version behind, and `bin/sync` writes exactly those two. Gate run in a clean `--no-local` clone of `69fe69a`: 18/18. Fork only, nothing sent; the heads of #94 and #92 conflict with `main`, the same files before and after (record section 3). Record: [`bl105-phase3-record.md`](methodology-subdirectory-evidence/bl105-phase3-record.md). **Next:** phase 4, the adopters (the live `nprcgenekeepr` is refused `not-current`: F7, F19, his call). **Not done:** phase 4.

**S309 — BUILD PHASE 4, the first adopter: `vscode_quarto_ext`, DONE (pushed to its own remote at the S309 close-out picker, `2057838c`).** His pick at the Phase 0 picker, after his two S308 messages. Three commits there: `bin/sync` (`f89ac407`, 5 files, no `--force`), one phrase of its `CLAUDE.md` (`741f8aad`, F33), `bin/migrate-layout --apply` (`2057838c`, **1 file**, `PROJECT_LEARNINGS.md` renamed at 100%; the SESSION_NOTES shard and its proof stay, their proof exits 2 at the new place, as at P17). Rehearsed first in four clones (base, synced, tool alone, tool after the phrase) and checked in a fresh clone of the result: 70 test files and 5,155 tests, `check-package` 42 files, the ratchet 2/2, `vsce ls` 0 lines different, `vsce package` 44 entries and 1,940,709 B in base and result, dashboard 76/100. **F32** (a refused dry run lists 3 moves, the run after it 1: `bin/migrate-layout:1065`; **FIXED S310, `51e0259`: the list is labelled `UNREHEARSED` while a refusal stands**) and **F33** (the rewrite left "(project root, committed)" false; fixed there by its own commit; F16 stays declined, his) are in the register. Record [`bl105-phase4-vscode-quarto-ext-record.md`](methodology-subdirectory-evidence/bl105-phase4-vscode-quarto-ext-record.md). **Next:** the other adopters that carry the file (`nprcgenekeepr`, `mts-system`, `wsfct`, `model_project_constructor`), each in its own session on its own free tree; the adopter's later commit `82e6049e` (the exclude removed, recorded) is local and its push is its own go-ahead.

<a id="bl-106"></a>
**BL-106 — The plan `methodology-subdirectory-plan.md` declares a 60,000 B budget ("one agent read at prose density", its header) and nothing enforces it. Raised 2026-10-12 (S301).**

**What happened.** S300's F21 edits (`c053cac`) took the plan to 60,107 B; the gate run at `608c7b9` still read 18/18 (no gate names the file) and `1dfc8b2` cut it back to 59,998 B after the close-out. S301 amended D1 (BL-105, D10) at 59,998 B: one decision row, a status clause and a §1 edit, paid for by cuts in §0 (items 3 to 6) and the status line, ending at 59,992 B. §0 repeats figures that §3.1 and §5A.4 hold, which is where the cuts came from; the next amendment has no such slack.
**Options (none run).** (a) a `.quality-gates.json` gate on the file's byte count, ceiling 60,000 (the entries are a command, a direction and a threshold, e.g. `check-ledger` is `max` 0, so a `wc -c` command fits; the ratchet then refuses a raised ceiling); (b) declare the file in `.context-budget.json` with `max_bytes` 60,000, which already reports a size and has a history. (a) is the smaller edit; whether the budget is a limit or a price (his figure, set by the plan itself) is his call. **Not started.**

<a id="bl-107"></a>
**BL-107 — `quality_ratchet.py` does not stop a gate command that outlives its budget. Raised 2026-10-12 (S305), found while measuring BL-103.**

**What was measured.** `subprocess.run(cmd, shell=True, timeout=t)` kills the shell it started, not the shell's children. Three gates that sleep 20, 21 and 22 s, run with a 2 s budget: `run_gates` returned after 6 s and `ps` still listed `sleep 20`, `sleep 21` and `sleep 22` (6, 4 and 2 s old). For a gate that is a test suite, the timed-out suite runs on to its end, its result discarded, through every gate that follows: at the loads that cause a timeout (S304: about 180) that adds load, the shared-state interference of failure mode #29. 1.4.0 reports the timeout truthfully; it does not stop the command.

**Fix shape (as proposed at S305; built at S306, with two additions it did not name).** Start each gate command in its own session (`start_new_session=True`, POSIX) and kill the group on a timeout (`os.killpg`). Two costs to settle first: a command in its own session is outside the terminal's foreground process group, so Ctrl-C at `--run` no longer reaches it and the tool must catch `KeyboardInterrupt` and kill the group itself, or it makes the same orphan the other way round; and Windows has no `killpg` (`taskkill /T` is the route), which this machine cannot verify. A distributed tool: a version bump and a sync.

**Closed S306 (fork only; the record is [`bl107-evidence/bl107-record.md`](bl107-evidence/bl107-record.md)).** `quality_ratchet.py` 1.5.0. Measured before the plan, the proposed fix alone orphans the command on Ctrl-C and on a hangup, so the tool also turns SIGHUP and SIGTERM into a cleanup-and-exit and re-raises `KeyboardInterrupt` after it, and macOS raises `PermissionError` from `killpg` for a group with a dead, unreaped member, so the helper swallows `OSError` and kills the shell directly as well. His picks: build, Windows unchanged and stated (the 1.4.0 path, pinned by a test, not run there), `SIGKILL` at once (TERM first needs a group-liveness poll that the same macOS error breaks). 120 tests, a real-pty Ctrl-C and hangup, 29 mutants in two rounds. Not pinned, on purpose: the budget's duration. Left open and named: a command that calls `setsid` itself leaves the group; repair 3 of BL-103; the dashboard mirror.

<a id="bl-108"></a>
**BL-108 — `HANDOFFS.md`'s retention rule makes a trim due at every Phase 0. Raised 2026-10-13 (S313) by his question "Why is Trim HANDOFFS coming up very often?"; written from what S313 measured, not started.**

**What was measured (S313).** The front matter of `HANDOFFS.md` keeps 2 receipts (his N=2, 2026-09-28) and says that when Phase 0 counts above 2 the trim is its own action after the report; `methodology_trim.py` fires on bytes (196,608 B), never on a count, so the policy is applied by the session that notices. Every session prepends one receipt (the claim stub, completed at close-out) and no close-out removes one, so a session ends holding 3 and the next Phase 0 counts 3: at the S313 Phase 0, `grep -c '^```handoff' HANDOFFS.md` read 3. The commit log names a HANDOFFS trim in the claim or close-out commits of S300, S304 and each of S306 to S312 (a message search, so a floor); S313 made the tenth. Each trim writes a shard and its `.verify.sh` (S312's were 11,968 B and 19,868 B), two commits (the trim and the fold) and two ledger entries (the tool's and the session's). The front matter's sentence "two receipts between claims and three during one" does not hold under that order: between claims the file holds three.
**Options (none run).** (a) leave the rule. (b) A trigger above 3: trim at 4 with `--cut 2`, so every second Phase 0 trims two records at once, which is about half the trims for the same file size (the file then holds up to 4 receipts of at most 12,288 B each). (c) Trim at close-out, after the receipt is written, so the file holds 2 between claims and 3 during one, as the front matter says; that moves the trim from Phase 0 to Phase 3 for this repository's own file, and the runner is not touched. **Read first, not yet read:** `RETENTION_FLOOR = 3` in `bin/check-handoff` and the A1 fit the front matter cites (3 x 12 KiB + 7,168 <= 65,536 B), Test 34's three-receipt anchors, and the context-budget byte ceiling for the file at four receipts. The edit is the front matter's rule (his N=2 decision plus a trigger) and possibly `RETENTION_FLOOR`; the trimmer is distributed and is not touched. **Decided 2026-10-15 (S322 close-out picker): (b), trim above 3** (his answer, the recommended option); the rule's edit is not made. **Not started.**

<a id="bl-109"></a>
**BL-109 — the fork's `migrate-layout-unit-tests` gate passes over a red command-level suite. Found 2026-10-14 (S319) while building PR2's layer 7; written from what S319 measured, not started.**

**What was measured (S319).** `measure_gate()` in `starter-kit/quality_ratchet.py` (1.5.0, `:483`; byte-identical to the pull request candidate's) reads a gate that has an `extract` from the command's output and never looks at its exit code, so `migrate-layout-unit-tests` (min 280, `Ran (\d+) tests`) reads 280 and passes over a suite that printed `FAILED (failures=10)` and exited 1. `bin/tests.sh` runs only `TestThePureRules` and `TestUsageAndNothingToDo` of that suite (its comment at `bin/tests.sh:327`: the rest takes minutes and would push the shell suite past the 600 s a gate is given), so `tests-sh-failed` does not see the other classes either, yet the gate's `why` says *"green/red is carried by tests-sh-failed"*. A script over `.quality-gates.json` and `bin/tests.sh` found it the only extract gate whose suite `tests.sh` runs in part: the other eight `*-unit-tests` suites are run whole. **Demonstrated** (`pr-composition-evidence/layer7-pair-proof.py` and its output): through `run_gates()`, a count gate with an `extract` over a command that prints `Ran 5 tests` and exits 1 reads 5 and passes; a second gate over the SAME command string with no `extract` reads 1 and fails; the command runs once, because the per-run memo is keyed by the command. **The case is real, not hypothetical:** on the pull request's candidate the tool's suite failed 10 of 280 and a count gate alone would have read green (`pr-composition-evidence/layer7-record.md` section 1).

**Options (none run on this repository's gates file).** (a) Leave it: the suite is green at the tip, and a red command-level class is seen only by whoever runs the suite. (b) Add `migrate-layout-unit-tests-failed` (max 0, the same `command`, no `extract`, the same `timeout_seconds` 3600) after the count gate and correct the count gate's `why`: a new gate only tightens (`SAFEGUARDS.md`: loosening needs plan mode, tightening never does), costs no second run (one run, memoised), and the draft builder for the pull request already writes this pair. (c) Wire the whole suite into `bin/tests.sh`: rejected by that comment (the fork measured 10.7 minutes for the shell suite with it; S319 measured 362 s for the migration suite alone at load 6 to 15). **Not checked:** whether `quality_ratchet.py --selftest`, the dashboard's reading of the gates file or a test that counts declared gates needs the new gate named. **Read first:** `.quality-gates.json` (`migrate-layout-unit-tests`), `starter-kit/quality_ratchet.py` `measure_gate` and `run_gates`, `bin/tests.sh:327`.

<a id="bl-110"></a>
**BL-110 — no check reads a distributed document's path-spelled references or its layout prose. Found 2026-10-14 (S321) by the mutants of PR2's prose layer; written from what S321 measured, not started. Added at his close-out go-ahead.**

**What was measured (S321).** `layer6c-mutate.py` puts the candidate's own text back for ONE layout hunk at a time and runs `bin/check-links --layout both` (the command Test 10's second block runs): of the 35 `reference` hunks 28 are killed, and 7 survive; of the 19 `layout text` hunks none is killed (`pr-composition-evidence/layer6c-mutate-output.txt`). The 7 survivors are 6 `docs/methodology/...` paths spelled in a code span (`starter-kit/SESSION_RUNNER.md` lines 61, 67, 70 and 76, `starter-kit/SAFEGUARDS.md:108`, `starter-kit/BOOTSTRAP.md:423`, all as they read at `505541c`, before the layer), which `bin/check-links` does not follow because they are not links, and `BOOTSTRAP.md`'s link to `PROJECT_LEARNINGS.md`, a project-owned file the checker does not resolve. In a migrated project a `docs/methodology/` path is wrong and nothing says so; the new prose (*Where the files are*, *Two layouts*, the runner's location) is likewise unasserted.

**Options (none run).** (a) Leave it: the prose was read line by line and its example commands were run in `bin/sync`-built projects in both layouts (`layer6c-measure-output.txt` §4). (b) Teach `bin/check-links` to report a `docs/methodology/` path in a distributed document outside a short allow-list of places that mean the legacy layout (BOOTSTRAP's legacy tree and tables); first count how many legitimate mentions there are over the 23 documents, which has not been done. (c) A suite that asserts the presence of the layout prose's load-bearing sentences: pins wording, so it is the weakest of the three.

<a id="bl-111"></a>
**BL-111 — three tests S320 added to the pull request candidate's checker suite are absent from the fork's own. Found 2026-10-14 (S320, `layer6b-record.md` §3.3); written at S321 from that record, not started. Added at his close-out go-ahead.**

**What is known (S320).** The candidate's `tools/test_checker_layouts.py` is the fork tip's suite cut to the two checkers the candidate has, plus three tests the tip's does not have, each the mutant it kills (named in the test): a named ledger (`--file`) is read even where the runner does not decide, for `check-ledger` and for `check-handoff`, and a tree with no ledger is reported by `check-ledger` naming where it looked. They came from round 2 of the mutants, which found three behaviours no test named. The fork's `tools/test_checker_layouts.py` and its gate `checker-layout-unit-tests` (15) do not have them. **Not run:** the three tests on the fork's own tools (the fork's `bin/check-handoff` is the tip's, which carries more than the candidate's); the candidate's copies are the source (`git show pr2/candidate:tools/test_checker_layouts.py`, anchors `ANCHOR_LEDGER` and `ANCHOR_HANDOFF` in `layer6b-build.py`).

**Options (none run).** (a) Port the three tests, run the suite, set the gate to the measured count (a tightening, no plan mode). (b) Leave the fork's suite as it is: the fork's checkers are exercised by its other 15 tests and the shell suite. (c) Port them only if the pull request is sent, so the fork and the candidate stay level.

<a id="bl-112"></a>
**BL-112 — `bin/migrate-layout`'s docstring lists exits 0 to 3 and `main` returns 4. Found 2026-10-15 (S322, `layer7b-record.md` §4); added at his close-out go-ahead, not started.**

**What is known (S322).** The module docstring's exit paragraph reads `Exit: 0 a dry run or a migration done, or nothing to do · 1 refused · 2 usage or a failure · 3 an apply that was rolled back` (`bin/migrate-layout:26`), and `main` ends `return 0 if report["checks"]["ok"] else 4` (`:1311`): an apply whose before-and-after checks differ commits and then exits 4, printing `CHECKS DIFFER ... The commit stands` (`:1422`). The suite asserts exit 4 (`tools/test_migrate_layout.py:2170`, `:2187`, `:2199`, `:2231`) and `CLAUDE.md` says "exit 4 when a check differs"; only the docstring omits it. The file is the same bytes in the fork and in the pull request candidate (`06afa06b2`).

**Options (none run).** (a) Add `· 4 an apply whose checks differ (the commit stands)` to the docstring in the fork now: one line in a file the fork tested over twelve adopters, and the candidate then differs from the fork until the scrub. (b) Make the edit in the scrub on the candidate and on the fork together, so the two stay byte-equal until then. (c) Leave it.

<a id="bl-113"></a>
**BL-113 — The pull request candidate's runner reads over its read-set ceiling, since the prose layer's first commit, and nothing refuses it. Found 2026-10-15 (S323, `d6-record.md` §1.2); added by the session that found it, not started.**

**What is known (S323).** `python3 starter-kit/context_budget.py --status` on `pr2/candidate`, which carries upstream's `.context-budget.json` (`starter-kit/SESSION_RUNNER.md`: `max_tokens` 18,900 at 2.8107 B/token; its note says every future byte of the file is paid for by a reduction elsewhere in it): at `505541c` (upstream's runner, 52,839 B) **ok, exit 0**; at `c8d4375` and every commit after, including `5afc962` (53,184 B, +345 B) **about 18,921 tokens, 21 over, exit 2** (`pr-composition-evidence/d6-measure-output.txt` §1). Nothing refuses it: the tool is in none of the 18 gates and in neither hook, `layer-verify.sh` does not run it, and neither S321's nor S322's record shows a reading. The runner and `SAFEGUARDS.md` (16,948 B, about 6,040 tokens at its own 2.8058) sum to about 24,961 tokens against the 25,000-token read cap. The figure is the tool's, at a density measured on upstream's blob and tied to it, not a meter reading.
**Already taken because of it:** the runner's 3E sentence (D6, +224 B, would read about 19,001, 101 over) stays on the fork, by his S323 picker answer. **The fork is not this finding:** its own config declares other ceilings and the fork's runner reads over them by a standing margin.

**Options (none run).** (a) A reduction commit on the candidate paying at least 21 tokens (about 60 B) out of the runner's layout text (`c8d4375` added 345 B net), then re-measure the density by the doubled-read method. (b) Rebuild `c8d4375` with shorter layout text (`layer6c-build.py`; rewrites every later commit of the local ref). (c) Raise the ceiling in the candidate's `.context-budget.json`: a loosening, plan-mode approval. (d) Leave it and have PR2's text say the runner reads 21 tokens over. **Whichever, and independent of it:** (e) add the budget tool's `--status` exit to `layer-verify.sh`, so no layer crosses a ceiling unread.

**Decided (S324, his Phase 0 picker): option (a), a reduction commit on the candidate; not started.** The scrub (S324, `pr-composition-evidence/scrub-record.md`) touches none of the four files `.context-budget.json` reads, so the reading is unchanged by it: still about 21 tokens over.

**Option (a) DONE (S325): `ced2c82` on the local ref `pr2/candidate`** (two files, +3 / -3; the previous tip `28f99a7` pinned as `refs/pr2/candidate-before-reduction`; [`pr-composition-evidence/bl113-record.md`](pr-composition-evidence/bl113-record.md)). The runner's layout paragraph drops its example command, which `FRAMEWORK_APPARATUS.md:487-489` already carries: 53,184 B to 53,100 B; `context_budget.py --status` exit 2 to 0. **The doubled read** (control reproduced, 37,599): 18,911.5 tokens before, **11.5 over, not the tool's 21** (its density was measured on upstream's blob), 18,876.5 after, 23.5 under. The clean-clone gate run: 18/18, 0 unmeasured, results `23481eb88ba1`, manifest `cfa4d5b5fa67` (equal to the scrub tip's). **One hunk is his to strip:** the runner row's density (2.8107 to 2.8130) in `.context-budget.json`, which is not what makes it pass and moves the tool's line by 43 B (record §5). **Still open: (e)**, the `--status` exit in `layer-verify.sh`, his call; (b), (c) and (d) are moot.

<a id="bl-114"></a>
**BL-114 — Upstream issue #95 (<https://github.com/KJ5HST/methodology/issues/95>, opened 2026-10-15 21:00Z by KJ5HST): a fresh `bin/sync` installs seeds that its own `.context-budget.json` rejects. Derived at S328, not fixed; upstream-facing; nothing sent.**

**What is known (S328, `pr-composition-evidence/i95-record.md`, every figure from `i95-dayzero.py`, `i95-adopters.py` and `i95-compose.py`).** The issue's four findings (seed `SESSION_NOTES.md` line 5 is 321 B against 280, and one `## ` heading against an expected two; `CLAUDE_TEMPLATE.md` has no `budget:protected` fence; the line cap counts characters) reproduce on upstream `f34769f`, the fork `981c33a` and the candidate `ced2c82`; the candidate neither fixes nor worsens them. **Not in the issue:** (1) its suggested fix 3 alone leaves a fresh project at exit 2, because the fenced placeholder is 182 B against the floor of 800; (2) `protected_min_bytes` is compared in characters at `starter-kit/context_budget.py:546,548` on the candidate (`:453,455` on upstream), the same slip as the line cap; (3) a fresh `bin/sync --layout new` leaves `SESSION_NOTES.md` unmeasured (root paths in the seed config, the file under `methodology/`), so findings 1 and 2 are masked there (candidate-only; plan row C9 covers a migrated project, not a fresh one). Measuring bytes flips 0 lines at the 10 of 12 adopters that declare the cap. The issue's four changes, applied literally to upstream's tip, merge with the candidate except the `VERSION` line (if both sides bump) and a test class appended at the end of `tools/test_context_budget.py` (the candidate also appends there).

**Routes, none taken:** R1 a comment on #95 carrying (1) to (3), text shown to him first; R2 a separate small pull request (5 files, two commits); R3 fold into the one pull request (not recommended; the plan lists the context-budget seed work as a separate decision, `upstream-pr-composition-plan.md:251-252`); R4 wait. Recommended: R1, then R2 only if he asks. His calls: whether to comment; whether the candidate should carry a fix for (3); the design choice inside fix 3 (a placeholder treated as unmeasured, or one at the floor). Related: BL-84 (the fence floor and the warn line), BL-47 (the seed config omits the two ledgers).

**S329 (2026-10-15): R1's comment is DRAFTED, not posted** (his Phase 0 picker). `pr-composition-evidence/i95-comment-draft.md` is the exact text; `i95-comment-record.md` says what each statement rests on, what it leaves out on purpose (the new-layout finding, the merge results, project names, the three projects already over their cap) and the four choices inside it that are his (the offer of a pull request, the lean in item 1, the footer, "12 projects of mine"); `i95-comment-check.py` re-derives the tool figures on upstream `f34769f` (6 of 6 checks pass) and `i95-comment-adopters-output.txt` is a second run of the adopters script. Next: his go-ahead to post it, or his edits first. A comment on an upstream issue is an outward action; nothing is sent.

**S404 (2026-10-30): the fork side is BUILT** at his Phase 0 picker 'BL-114: fix fresh-sync failure (Recommended)' and his Present-gate answer 'Approve, A: placeholder = warning (Recommended)' (the design choice inside fix 3; B, an 800-character placeholder, was the other). Two fork commits, nothing sent: `cadb4780` (`starter-kit/context_budget.py` 1.4.1: `max_line_bytes` and `protected_min_bytes` count `len(...encode())`; a row naming `protected_placeholder` whose fence body contains it gets a `placeholder` finding and status `warn`, raised only from `ok`, with its own remedy; `starter-kit/context-budget.json` names `<project-name>` for the `CLAUDE.md` row; 8 tests in `tools/test_context_budget.py`) and `19a4ecb8` (the seed `SESSION_NOTES.md` has line 5 in three lines and a `## Session History` heading; `CLAUDE_TEMPLATE.md` fences its Purpose placeholder; `bin/tests.sh` Test 35 runs `bin/sync --layout legacy` into an empty project, copies the template to `CLAUDE.md`, and asserts no row over and one `placeholder` finding, with a paired control; 3 more tests). The real route now reads exit 1, not 2: `CLAUDE.md` warn, `SESSION_NOTES.md` ok, the rest unmeasured. Measured: 174 tests OK (163 before), 6 of 6 mutants killed, `--selftest` exit 0, `i95-adopters.py` re-run at the adopters' current HEADs: 10 of 12 declare the cap, **0 lines flip**. **Still his:** the route to upstream (R1 to R4 above; the fix is not in any pull request and nothing is posted on #95) and the new-layout day-zero case (finding 3), which this does not touch. BL-84 (the 24,000 B warn line) is untouched; its '800 characters' now reads bytes. The tool's `VERSION` here is 1.4.1; a fix on upstream's tip would also bump it (the one merge conflict `i95-record.md` §4 predicted).

<a id="bl-115"></a>
**BL-115 — `SESSION_RUNNER.md` never tells a session how to read a large `HANDOFFS.md`. Raised 2026-10-15 after S328's close-out, from his question "if the handoff file is very large, would the protocol fail?"; he chose wording B. Upstream-facing (a distributed file); not started; nothing sent.**

**What is known (measured at S328's close-out, read-only).** The protocol does not fail on size: Phase 0 step 6 finds the file's frontier with `git log -1 -- HANDOFFS.md`, a receipt is one fenced block, the newest is on top, and the instruction to read it by line (offset and limit) sits in `starter-kit/HANDOFFS.md` (§Size, and when to archive) and `FRAMEWORK_APPARATUS.md:470-478`, and nowhere in `starter-kit/SESSION_RUNNER.md` (no `offset` in it). The harness's documented limits (`starter-kit/methodology_trim.py:965-975`, `READ_CAP_BYTES` and `READ_REFUSE_BYTES` at `:204-205`): a whole-file read truncates past about 25,000 tokens and returns nothing past 256 KiB, front matter included; not tested from this repository, which cannot invoke the agent's `Read` tool. **The trap the wording must avoid:** in 4 of 6 adopter files checked (committed `HEAD`s) the first ` ```handoff ` fence is the format example inside a four-backtick wrapper, and the first real receipt is far below it (`chat_verification` 47 against 150, `mts-system` 32 against 159, `airqino` 47 against 159, `church_growth` 36 against 82; `wsfct` and `vscode_quarto_ext` have no example, receipt at 26 and 25). `^session: S[0-9]` skips it (the example reads `S<N>`) and matched in all six; a plain read of the top 120 lines would have missed the receipt in `chat_verification`.

**The wording he chose (B, 283 B), to follow "A merge is one action: one ledger entry and one receipt, never a `reconciled` receipt per merged commit." in the `HANDOFFS.md` paragraph of Phase 0 step 6** (line 46 on the fork and the candidate, line 44 on upstream's `f34769f`): "Read `HANDOFFS.md` by line, never whole (`HANDOFFS.md` §Size, and when to archive): `grep -n '^session: S[0-9]' HANDOFFS.md | head -1` finds the newest receipt (the ` ```handoff ` fence also matches the format example), and about 20 lines from one line above it are the whole block." Not chosen: A (470 B, three sentences) and C (166 B, drops the warning about the example).

**Cost, by the tool's own byte-to-token estimate (`context_budget.py --status` on each tree's config with the sentence appended):** upstream's tip 18,799 tokens unchanged, **18,900 of 18,900 with B (ok, zero margin)**; the candidate 18,876 unchanged, **18,977 of 18,900 with B (over by about 77 tokens, about 217 B)**, so it needs an equal cut elsewhere in the runner first, as BL-113's reduction commit did. The fork's own runner is over its own config already and is not the measure. **Caveats:** the locator assumes session ids start `S` followed by a digit (6 of 6 matched; a project with another prefix would miss); "about 20 lines" is 13 keys plus 2 fences, longer with prose after the closing fence.

**Not decided (his):** the route (a pull request of its own, a commit on the one pull request's candidate, or hold); what the candidate cuts to pay for it; whether the sentence belongs in the runner or in `starter-kit/BOOTSTRAP.md`. Related: BL-108 (the trim cadence of this repository's own file), BL-113 (the candidate's runner budget).

**His route call, 2026-10-15 (S329 Phase 0 picker): HOLD.** The row stays open; nothing is built and nothing sent. The reasons given with the option were that the sentence would put the candidate about 217 B over its runner ceiling (so it needs an equal cut first) and that PR #94 and PR #92 have had no review in 10 to 12 days. Still open: what the candidate cuts to pay for it, and whether the sentence belongs in the runner or in `starter-kit/BOOTSTRAP.md`.

<a id="bl-116"></a>
**BL-116 — Improve upstream PR #94 (the fix for issue #93) before it is reviewed: close the 8-of-54 gap, then post the rewritten text. Raised 2026-10-16 (S334) at his instruction: "In the next session, we work on improving this PR." Fork-side until a push or a post, each of which is his go-ahead; not started.**

**What is saved (S334).** `docs/planning/pr94-rewrite/`: `title.txt`, `body.md` (draft 7, 20,651 B; the body it would replace is `original-body.md`, 5,770 B), `README.md` (the record: his corrections in order, what was re-measured and what was copied, the gap, the options, the posting commands) and `evidence/` (scripts and saved outputs; reproducible from `evidence/README.md`). Draft 7 has had no fifth cold read. Nothing is posted; PR #94 is open at `972eb2c` with no comment or review.

**The gap.** In the #93 repository (54 proofs, 10 failing as written) `--reverify` is right on 46 and reports FAIL on 8 trims that #93's authors found lossless. The `HANDOFFS.md` shard is a recognised stub finalize that decision D2 (`issue93-trimmer-proof-false-red-plan.md` §9, line 485) keeps a FAIL at exit 4; the seven `SESSION_NOTES.md` shards exit 1 because that ledger is not in the canonical table, so there is no stub marker. Scratch prototypes (`evidence/make_prototypes.py`): a `SESSION_NOTES.md` marker (`^\*\*Status:\*\* Session claimed\b.*$`, matched as a prefix, because four of the seven stubs have text appended to that line) makes all 8 exit 4; also letting a recognised stub finalize exit 0 makes all 54 exit 0, with 177 of the PR's 181 trimmer tests passing (the 4 that fail assert D2) and the real-loss tests unchanged. **Why D2 is not free:** in all 8 shards the finished record rewrites the stub's text (only the identifying lines survive, `evidence/stub-survival-output.txt`), so exit 0 would mean the proof certifies replaced stub prose it has not read.

**Decisions that are his:** (1) D2 stays (i) or becomes (ii); (2) where a `SESSION_NOTES.md` stub marker comes from: a canonical table entry (the #93 repository's own, `methodology_trim.py:377` at its commit `82433662`, is the model), a `--stub-marker` option on `--reverify`, or neither; (3) whether the proof prints the unified diff of the stub against the finished record 0 (#93's first suggestion, not implemented in the PR); (4) whether the body takes BL-98's "two classes, not #93's three" framing. This row also answers the question left open at the end of BL-98's detail, whether the adopter's local `SESSION_NOTES.md` spec, which a `bin/sync` overlay drops, is its own item: it is part of this one.

**Build, after the decisions (one session):** change the trimmer on a local copy of the branch `fix/trim-verify-false-red-issue93` with tests and controls (the real-loss shapes must still fail), a mutation round on the changed layer (`issue93-evidence/mutants_p2.py` is the model), a vetting in a scratch clone under upstream's own hooks, a re-run of `evidence/sweep_after.sh` (target as decided), and an updated `body.md` shown to him inline before anything is posted. A push to the branch, a body edit and a comment are each his go-ahead.

**Closed S335 (2026-10-17).** His four decisions at the picker, each the recommended one: D2 stays (exit 4); a canonical table entry; the whole diff; three causes in the report, one pattern in the result. Built test-first in a worktree on a local branch (18 tests seen red, then green; 199 in all, from 181), a mutation round of 17 mutants all killed plus two tests from a second round, `bin/tests.sh` 261/0 and the ratchet 12/12 in a clean clone under the branch's hooks, the 54-proof sweep 46 / 8 / 0 (one transient exit 1 from a partial-clone blob fetch, exit 0 on re-run: BL-118), this fork's 174 shards unchanged under both versions, the 12 adopters' live notes files checked read-only (10 parse, 1 seed, 1 refused by name), `bin/sync` byte-identical at 1.8.0. Then, at his "Post now": the push `972eb2c..2308553` onto `origin`'s `fix/trim-verify-false-red-issue93` (PR #94's head read back as `2308553`) and `gh api -X PATCH` of the title and body (read back equal to the files, 27,325 characters). Record: `docs/planning/pr94-rewrite/README.md` §Decided and built at S335; evidence in `pr94-rewrite/evidence/`. Left open: BL-118 and the version-number collision with this fork's own 1.8.0 (BL-101 P3), noted in the record.

<a id="bl-117"></a>
**BL-117 — A performance session for the fork's own tooling, with measured baselines. Raised 2026-10-17 (S335) at his tick, after he asked twice in one session whether performance-improvement opportunities were being looked for; not started.**

**Baselines (S335, 2026-10-16/17, load average 6 to 8.5).** `tools/test_methodology_trim.py`: 199 tests in 37.5 s (`pr94-rewrite/evidence/trimmer-suite-1.8.0.txt`); most end-to-end tests build a git repository in a temporary directory and run the generated proof through `bash` and a second Python process. The 54-shard `--reverify` sweep over the #93 repository: under 2 minutes with the partial clone's blobs cached, about 10 minutes cold (the blob fetches, not the tool). The fork's `quality_ratchet.py --run`: 20 min 56 s for 18 gates in a clean clone (`pr94-rewrite/evidence/s335-fork-gate-output.txt`), the suites run serially, the migration tool's full suite alone about 6 minutes (the comment at `bin/tests.sh:327`, BL-109). Upstream's 12 gates with `bin/tests.sh`: under 6 minutes together (`evidence/tests-sh-1.8.0.txt`, `ratchet-run-1.8.0.txt`). Not timed: the dashboard scan, `context_budget.py --status`.

**Candidate targets (none measured as a bottleneck; the first task is to profile, not to guess):** (a) the trimmer suite: a shared fixture repository per class, or classes run in parallel, against the isolation each test now has; (b) the gate run: gates that share a suite could share one run (the per-run memo already keys by command string), or suites could run concurrently (parallel suites tripped GitHub's rate limit once and flaked greps under load: the memory notes); (c) the proof's three `git show` calls and `--reverify`'s `git log --diff-filter=A` per shard, cheap once blobs are local. **Rule for the session:** measure first, change one thing, re-measure; a speed-up that changes any verdict or count is a defect, and a suite made faster by running less is not a speed-up.

**S474, 2026-12-03: target 2 of the S470 profile measured, and it holds.** One `git log` walk over all the tracked paths gives `bin/status` and `bin/sync` the same per-file histories as their per-file walks, with `--diff-merges=separate` on the full walk and the other flags in [`bl117-target2-equivalence.md`](bl117-target2-equivalence.md): 0 differences on this repository's history and 8,000 generated ones, on two git versions, the one exception being the user setting `log.follow=true`, which moves the tools' own answer (BL-136). With a prototype patched into a scratch clone, the sync layout suite, the migration suite and `bin/tests.sh` all pass and take 691 s together instead of 1,173 s, a commit-graph file in both clones. Neither tool was changed. Building it is a change to two distributed tools, so it reaches upstream only with the operator's go-ahead.

**S479, 2026-12-11: target 2 PLANNED, and the plan changes the build order: [`bl117-target2-plan.md`](bl117-target2-plan.md).** S474 measured that a cheaper walk gives the same answers; S479 asked how many walks anything reads. Both tools start a history walk for every tracked file at the start of every run (`bin/status:386`, `bin/sync:516`) and read it only for a file that exists and differs from canonical (`bin/status:282`, `bin/sync:320`). Counted in a scratch clone over the three gates that hold the walks (the sync layout suite, the migration suite, `bin/tests.sh`): **19,631 walks made, 104 read, 99.5% never read.** A lazy prototype (about 25 lines, no new flag, no git floor) passed all three suites unchanged and ran them in 739 s against 1,300 s for the unpatched tools (561 s, 43%, one run per side). Over the 12 adopter projects it gives identical output but starts 42 of `bin/status`'s 48 walks and 140 of `bin/sync`'s 288, so it does little for an adopter's own run; that is the batched walk's case and the plan does not build it. Phase 1 is one session on fork `main` (Test 65 first, red); Phase 2 is the upstream decision, dependent on #99 and #102, which rewrite the same two files. **Not started: the build awaits the operator's go-ahead.** Evidence and the scripts that print it: [`bl117-target2-plan-evidence/`](bl117-target2-plan-evidence/).

**S488, 2026-12-17: target 4 PLANNED, and the plan takes a simpler design than the profile left open: [`bl117-target4-plan.md`](bl117-target4-plan.md).** Test 18 of `bin/tests.sh` (`bin/tests.sh:265-346`) runs nine suites and reads each one's exit code; nine gates run the same suites again to read one number, `Ran N tests`, which cannot carry colour. The plan: Test 18 prints each count on a line of its own and the nine gates read it from the `bash bin/tests.sh` run that `tests-sh-passed` and `tests-sh-failed` already share (the ratchet runs one command once, `tools/test_quality_ratchet.py:585`). No existing `pass` line moves, so the floor of 726 holds and nothing is loosened; no gate is added or removed; no distributed file changes. **Measured on a prototype in a scratch clone:** the second run costs 329 s (30.8% of the run, up from 18.8% because the lazy walk shortened the rest); the whole 27-gate run read 1,069 s unpatched and 740 s with the change, 27 of 27 gates with the same value and status and the same results hash; a failing suite, a missing count line and a crash each read as before. Phase 1 (one session, fork `main` only: Test 67 first and red, then the change, the floor in its own commit, the 27 gates under both interpreter sets) is not started; the three decisions are the operator's (plan section 6). Evidence: [`bl117-target4-plan-evidence/`](bl117-target4-plan-evidence/).

<a id="bl-118"></a>
**BL-118 — A generated proof that cannot read an artifact from git exits 1, the same code as a FAIL. Found 2026-10-17 (S335) in the first 54-shard sweep of the 1.8.0 trimmer; not fixed, at his choice to post PR #94 without it.**

**What was seen.** `docs/archive/SESSION_NOTES-through-2026-09-26-2.md` read exit 1 under `--reverify`, the proof's output being `fatal: could not fetch ... from promisor remote` and `verify: cannot read 7a55e19^:SESSION_NOTES.md`; the re-run read exit 0 under both 1.7.0 and 1.8.0, and the clean second sweep is the one recorded (`pr94-rewrite/evidence/sweep-after-1.8.0.tsv`). **Cause.** The proof template's `show()` ends with `sys.exit("verify: cannot read %s:%s" % (ref, path))` (`starter-kit/methodology_trim.py`, `VERIFY_TEMPLATE`, at `2308553`); a string argument to `sys.exit` prints it and exits 1, the FAIL code, so a proof that compared nothing reads as a trim that lost something. `--reverify`'s legend promises `3: the proof did not finish` for exactly this, and it takes the proof's exit status as the verdict. **Fix shape.** In `show()` (and any other abort before the checks) print the message to stderr and `sys.exit(3)`; a test that plants an unreadable ref (a shard whose `TRIM_SHA` names a commit absent from the clone, or a `LIVE` path absent at the parent) and asserts exit 3, the message, and no `FAIL:` line; a mutant that restores exit 1. Fork-side first, as usual; a fifth commit on PR #94's branch is outward and his go-ahead. **Read first:** `VERIFY_TEMPLATE`'s `show()`, and `reverify()`'s handling of the proof's exit status (`REVERIFY_CANNOT_RUN`).

**S337 (2026-10-17): BUILT fork-side, not pushed.** The fifth commit `1082d3b` on the local branch `fix/trim-verify-false-red-issue93` (over PR #94's head `2308553`; `TRIM_VERSION` 1.8.1; +139 / −6 in 5 files): in `VERIFY_TEMPLATE` one `unfinished(why)` prints the reason to stderr and exits 3, used by `show()` and by `readf()` (the other read before the checks); `FRAMEWORK_APPARATUS.md`'s `--reverify` sentence gains the case; `TestAnAbortBeforeTheChecksIsNotAVerdict`, 4 tests on a depth-1 clone of a trimmed repository (the trim commit's parent absent: the field case itself), the fixture proved first; `trimmer-unit-tests` 199 → 203. Measured (`docs/planning/pr94-rewrite/evidence/`, the `1.8.1` and `bl118-*` files; the record is `pr94-rewrite/README.md` §Built at S337): 203 tests OK; 6 of 6 mutants killed by the intended test; the #93 repository's 54 proofs under `--reverify` read 46 at 0 and 8 at 4, every shard the same code as under 1.8.0; with the promisor remote pointed at a dead path the frozen proof and 1.8.0's `--reverify` exit 1 (`verify: cannot read 7a55e19^:SESSION_NOTES.md`) and 1.8.1's `--reverify` exits 3 with the same reason and no `FAIL:`; in a clean `--no-local` clone under the branch's hooks `bin/tests.sh` 261 passed and the ratchet 12/12 pass · 0 fail · 0 unmeasured (results `cb7ffb255deb`, manifest `072b6ca7f1a0`; `trimmer-unit-tests` measured 203 against 203; 3 min 5 s at a load of 7.6 to 8.6); `git merge-tree` clean against `upstream/main` `f34769f` and PR #92's `fa2bb5d`. Frozen proofs in the field keep exit 1 on an abort (frozen by design); only `--reverify` reads 3. **Open:** the push of `1082d3b` to #94 (outward, his go-ahead) with the "Commit 5" paragraph for the posted body (drafted in that record, not posted); the fork's own `starter-kit/methodology_trim.py` on `main` (the layout 1.8.0) and the candidate `pr2/candidate` carry the same `show()` and are not fixed by this commit.

**DONE (S337, 2026-10-17), pushed and posted at his close-out picker.** Pre-flight: #94 at `2308553`, open, 0 comments, 0 reviews, the posted body equal to the saved `pr94-rewrite/body.md`. The push (a fast-forward of the PR's head branch) read back `1082d3b`, five commits; the body PATCHed with the "Commit 5" paragraph (788 B, verbatim from the record's quoted draft), 27,328 B to 28,118 B, read back equal; the title unchanged. `body.md` is the posted text (draft 9). Still open, as BL-119: the same abort in the fork's own trimmer and the candidate; and, before PR5, the one-PR text's decision 3 re-measured against `1082d3b`.

<a id="bl-119"></a>
**BL-119 — The fork's own trimmer and the pull request candidate carry the proof abort BL-118 fixed on PR #94. Raised 2026-10-17 (S337) at the close-out, from the build's scope decision; DONE S338 (2026-10-18).**

**What is known.** `starter-kit/methodology_trim.py` on fork `main` (the layout change, `TRIM_VERSION` 1.8.0, BL-101 P3) and on `pr2/candidate` (`cfcc713`) end the proof template's `show()` in `sys.exit("verify: cannot read %s:%s" % (ref, path))`, exit 1, the FAIL code, the defect BL-118 describes; `readf()` is unguarded there too. PR #94's branch has the fix since `1082d3b` (1.8.1): one `unfinished(why)` in `VERIFY_TEMPLATE`, four tests (`TestAnAbortBeforeTheChecksIsNotAVerdict`), the apparatus sentence, the gate 199 → 203 (`docs/planning/pr94-rewrite/evidence/0002-trim-1.8.1.patch`, `bl118-build.py`). **Fix shape:** port `1082d3b`'s trimmer, test and apparatus hunks onto the layout trimmer; the template text is the same on both trees, the test file differs only in count (the fork's `trimmer-unit-tests` gate is 218 and would read 222). **The version question is the real cost:** the fork's trimmer is 1.8.0 for the layout and #94's is now 1.8.1 for the abort; the one upstream pull request's text (`upstream-pr-body.md`, decision 3) says "both trimmers are 1.8.0" and was measured against #94's head `2308553`; whichever lands second takes the next number, so this port and PR5's re-measure against `1082d3b` (`pr4-claims.sh` with `HEAD94=1082d3b HEAD92=fa2bb5d`) belong in one session. Where: the fork's `main` (a fork commit) and `pr2/candidate` (a 34th commit; a build session with the claims run after). His pick.

**DONE (S338, 2026-10-18).** Fork `main` `5f09130` and the candidate's 34th commit `3cba1e5` (the old tip pinned as `refs/pr2/candidate-before-bl119`), both `TRIM_VERSION` 1.8.1, nothing sent. Built by `pr94-rewrite/evidence/bl119-build.py` (written by the session that claimed this item on 2026-10-17 and stopped; S338 reproduced its saved outputs in fresh clones before building on them). Two edits differ from `1082d3b`: the layout trimmer's template pin maps the abort block back to 1.7.0's text (both trees), and a test comment is worded without "the fork's BL-118" (the candidate only). Gate `trimmer-unit-tests` 218 to 222; gates 18/18 on both trees. The one-PR text is draft 11, re-measured against `1082d3b` (awaiting his approval; `upstream-pr-body.md`; draft 10 as `8d7316e` holds it). Record: `pr-composition-evidence/bl119-record.md`.

<a id="bl-120"></a>

**BL-120 — PR #94's pushed fifth commit carries a code only the fork can resolve. Found 2026-10-18 (S338) by scanning the candidate port's added lines; DECLINED the same day.**

**What is known.** `tools/test_methodology_trim.py` on PR #94's head (`1082d3b`, pushed at S337) has, in the comment above `TestAnAbortBeforeTheChecksIsNotAVerdict`, the words "Issue #93, the abort code (the fork's BL-118)". `git diff f34769f origin/fix/trim-verify-false-red-issue93`, added lines, carry 13 `BL-` codes: 11 `BL-27`, 1 `BL-28` and this `BL-118`. `BL-27` and `BL-28` are codes upstream's own trimmer and tests already mention (6 and 2 times in the trimmer at `f34769f`). A maintainer cannot resolve BL-118. **Options (his):** leave it (a comment in a test, no behaviour); a sixth commit on #94 rewording the comment; or amend the fifth and force-push (rewrites a public commit; not recommended). **Whichever is chosen is an outward action on a public pull request: his go-ahead, each step read back.** The candidate already words it without the code, which is why the "not in this branch as identical lines" count for the tests reads 295 and not 294 in draft 11. Where: the fork's `pr94-rewrite/` record if #94 is touched.

**DECLINED (S338, 2026-10-18), by the operator at the close-out picker ("Leave it").** The comment in #94 stays. Reasons given with the options: it is one comment in a test and changes no behaviour; changing it means a public push to #94 (a sixth commit, or an amend and a force-push), which notifies the maintainer; the combined pull request may supersede #94 anyway. Revisit only if #94 gets another commit for another reason: reword the comment in that commit. The candidate's copy is already worded without the code, so the supersede figure in the one-PR text reads 295 and not 294.

**REVISITED (S342, 2026-10-19), by the operator at a picker ("Yes, reword it first").** The revisit rule above fired: #94 was rebuilt to answer the maintainer's review of 2026-10-19, so it gets new commits for another reason. The comment is reworded to `# Issue #93, the abort code.` and the reword is folded into commit 6 of the rebuilt branch `pr94-r2` (commits 6 to 14 replayed, tree otherwise identical, both 12-gate checks 12/12 again). Not pushed yet: the push to #94 waits on the operator's go-ahead (`docs/planning/pr94-response-2026-10-19.md` section 7). The old branches stay as `pr94-r2-before-reword` and `pr94-sn-before-reword`.

<a id="bl-121"></a>
**BL-121 — the ‘Setup with `bin/sync`’ paragraph of `starter-kit/BOOTSTRAP.md` lists fewer installed files than `bin/_manifest.py` distributes. Raised 2026-10-19 (S343), from BL-85’s close; first recorded at S224 in the body of upstream PR #88 (‘Deliberately not in this pull request’), where it stood at line 74. Not fixed.**

**What.** `starter-kit/BOOTSTRAP.md:90` (fork `main`, read S343) says `bin/sync` copies “the operating files (`SESSION_RUNNER.md`, `FRAMEWORK_LEARNINGS.md`, `SAFEGUARDS.md`, `RECOMMENDED_SKILLS.md`, `CONTEXT_TEMPLATE.md`, `CLAUDE_TEMPLATE.md`, `BOOTSTRAP.md`, `methodology_dashboard.py`)” and that “`SESSION_NOTES.md`, `CHANGELOG.md`, `HANDOFFS.md`, and `ROADMAP.md` are *seeded*”. `bin/_manifest.py` also distributes three tools as tracked files (`methodology_trim.py` at line 61, `context_budget.py` at 65, `quality_ratchet.py` at 66) and seeds two configs (`.context-budget.json` at 72, `.quality-gates.json` at 73). So an adopter reading the paragraph is not told that three executables and two configs arrive.

**Why it is a row and not a note.** The paragraph is distributed (`starter-kit/BOOTSTRAP.md`), so the fix reaches adopters only through an upstream pull request, which is its own go-ahead. It was left out of PR #88 on purpose (that pull request carried only the never-overwrite rules) and is stale against the manifest, which this file’s own warning ‘do not trust a list’ applies to. A fix could derive the sentence from the manifest’s table instead of restating it, or just add the five names; check the line number first (it was 74 at S224 and is 90 now).

**Done when** the paragraph names every file `bin/_manifest.py` marks TRACKED or SEED, or points at the manifest instead of listing; verify with `grep -c` of each name in the paragraph. Not started.

<a id="bl-122"></a>
**BL-122 — `bin/status` does not tell its reader that the methodology source has no git history, so a project that is only behind reads as locally modified. Raised 2026-10-19 (S343), from BL-66’s close. Not fixed.**

**What, measured at S343.** `git clone --depth 1` of this repository gave a shallow source. Against it, `bin/status` for a clean clone of `mts-system` (`69cc272`) printed `locally modified` on **21** rows and `current` on the rest, with no mention of history (the word does not appear in the output). Against the full repository the same 21 rows read `N versions behind` and none reads `locally modified`. `bin/sync --dry-run` against the same shallow source refuses and says why: “This source cannot tell whether they are merely behind or edited here: its checkout is shallow (1 commit) ... Run from a full clone, or deepen this one” (upstream PR #87, plan decision D5, which named `bin/sync` only; `grep -ci shallow bin/status` reads 0).

**Why it matters.** A reader of `bin/status` is told their files were edited when the source cannot tell. The sync-github plan’s verification clause (P6) compares `--source=github` with `--source=local` and so would not notice, because both routes clone with history; the gap shows only for a shallow or tarball checkout used as a local source.

**Fix shape (not costed).** Give `bin/status` the same test `bin/sync` uses and print one sentence above the table when the source is shallow, or print `unknown (source has no history)` on the affected rows. `bin/status` and `bin/sync` are canonical-only (`bin/` has no manifest row), so the fix reaches adopters when they pull the canonical repository, and only an upstream pull request puts it there: its own go-ahead. Test: a shallow clone fixture in `bin/tests.sh`, red before and green after.

**Done when** `bin/status` against a depth-1 source says the source is shallow, and the 21-row reading above no longer reads `locally modified` without a caveat. Not started.

<a id="bl-123"></a>
**BL-123 — two shipped lines name the legacy directory `docs/methodology/` without saying which layout they mean, and one is wrong in a project on `methodology/`. Raised 2026-10-20 (S351), found while counting for BL-110. Not fixed.**

**What, measured at S351.** Counting `docs/methodology` over the 23 distributed markdown documents (the manifest’s `.md` sources) gives 11 strings: `starter-kit/BOOTSTRAP.md` 9, `starter-kit/SESSION_RUNNER.md` 1, `HOW_TO_USE.md` 1; the candidate tip `3cba1e50` gives the same. Nine of the 11 say which layout on the same line (the runner’s *Where the files are*, BOOTSTRAP lines 45, 62, 90, 115 twice, 132 and 281, and HOW_TO_USE’s “or `methodology/` beside the runner”). Two do not: `starter-kit/BOOTSTRAP.md:28`, the portfolio tree drawing (`└── docs/methodology/ ← The framework (copied from parent dir)`), and `:399`, the *Tracked* row of the update table (“... and everything under `docs/methodology/` (the framework files) | **overlay** — replace with the latest”).

**Why it matters.** Line 399 tells an agent updating a project that the framework files live under `docs/methodology/`. In a project on `methodology/` that directory does not exist and the files are under `methodology/`, so the row points at a place the project does not have. Line 28 is a drawing of the legacy layout with no label, a smaller version of the same gap. BL-110’s check (`LEGACY_PATH_ALLOWANCE` in `bin/check-links`) holds BOOTSTRAP at 9, so these two are counted and allowed as they stand; it does not flag them.

**Fix shape (not costed).** Say the layout on both lines: line 399 “everything under `docs/methodology/` (or `methodology/` in the new layout)”, line 28 a label on the drawing. The first adds a string, so `LEGACY_PATH_ALLOWANCE["starter-kit/BOOTSTRAP.md"]` moves in the same commit (a visible table edit). It edits a shipped document, which adopters receive at their next `bin/sync`, and the pull-request candidate carries the same two lines, so the same edit belongs on the candidate too (the prose layer is already one of its commits): its own go-ahead, with the candidate rebuild.

**Done when** both lines say which layout, `bin/check-links` exits 0 with the allowance moved in the same commit, and the candidate’s copy agrees. Not started.

---

<a id="bl-124"></a>
**BL-124 — `.context-budget.json`'s `_deliberate_exclusions` note quotes four stale file sizes, and the reason it gives for leaving two of those files out of the budget needs re-checking. Raised 2026-10-21 (S356), found while closing BL-81. Not fixed.**

**What, measured at S356 with `wc -c`.** The note's "STILL EXCLUDED" list quotes `README.md` 90,453 B (now 99,793), `ITERATIVE_METHODOLOGY.md` 55,895 B (now 66,331), `FRAMEWORK_APPARATUS.md` 15,493 B (now 30,083) and `docs/planning/BACKLOG-DETAIL.md` 116,749 B (now 479,525). Each is the figure the note recorded when it was written (the README's is stamped 2026-08-30); nothing re-measures any of them. This is BL-81's defect in the four places BL-81's scope (the two read-set files' sizes) did not reach, and the note's own closing rule, *"never derive a ceiling from a size written in prose"*, applies to them. A fifth, softer hit: the read-set note at `.context-budget.json:21` calls `warn_bytes 51,000` *"one SAFEGUARDS.md-sized edit (15,386 B) short of nothing useful"*, which borrows SAFEGUARDS.md's size as it stood (16,919 B today); S356 classified it as a rhetorical magnitude beside the declared ceiling and left it.

**The part that is more than staleness.** The note leaves `ITERATIVE_METHODOLOGY.md` and `FRAMEWORK_APPARATUS.md` without a ceiling on this argument: *"Both now fit one read, which is why neither needs a ceiling; that is the argument, not their size."* This config's read cap is 25,000 tokens (`read_cap_tokens`). At 66,331 B, `ITERATIVE_METHODOLOGY.md` is about 25,400 tokens at the 2.61 B/token measured for `CLAUDE.md` and about 29,200 at the tool's 2.27 B/token floor (`MIN_BYTES_PER_TOKEN`): at or over the cap on either density, so "fits one read" may no longer be true of it. Both figures are estimates (a real count needs the token meter). `FRAMEWORK_APPARATUS.md` at 30,083 B is well inside the cap. S130 moved the apparatus out of the manual so that it would fit one read (68,240 B to 55,895 B by the note's figures); it has regrown by 10,436 B since.

**Fix shape (not costed).** (1) Delete the four sizes and point at `wc -c`, BL-81's shape: no new guard. (2) A decision for the operator: whether `ITERATIVE_METHODOLOGY.md` still meets the one-read argument, earns a ceiling (a `files[]` entry, which the note itself calls "policy, not provisioning"), or sheds bytes again. Measure with the token meter before choosing.

**Done when** the four sizes are gone from the note and the `ITERATIVE_METHODOLOGY.md` question has a recorded answer. Not started.

**Status, S362: the first half was done S360 (the four sizes are out of the note); the second half was measured S362 (below); the ceiling decision is open.** The 'Not started' above is the S356 text.

**Measured S362 (2026-10-22), second half.** *Method* (S173's, from the doubled-file lesson): built in the scratchpad from committed blobs, each checked with `cmp` against the working copy: the manual `b993bd50ab55` (66,331 B, 636 newlines) alone and doubled (132,662 B); the apparatus `ffaf4ce5b3f3` (30,083 B) alone and tripled (90,249 B); and the control, blob `c0550acd` (52,195 B), doubled (104,390 B). An opus subagent (the brief forbade every tool but Read and gave it no expected figure for the manual) called Read on each with no `offset`, `limit` or `allow_large` and copied every notice back. Every line total it saw matched the files (781, 637, 1273, 558, 1672: newlines plus one). *Verbatim, trimmed to the figures:*

| File read | The tool said | Meaning |
|---|---|---|
| control, doubled | `showing lines 1-449 of 781 total (36957 tokens, cap 25000)` | recorded 36,955; 2 off (0.005%) |
| manual, alone | no notice; the whole file, last line 637 | at or under the cap |
| manual, doubled | `showing lines 1-595 of 1273 total (45413 tokens, cap 25000)` | 22,706.5 alone |
| apparatus, alone | no notice; the whole file, last line 558 | under the cap |
| apparatus, tripled | `showing lines 1-1095 of 1672 total (32428 tokens, cap 25000)` | 10,809 alone |

The single reads and the halved count agree with each other (a whole file at or under 25,000, and 22,706.5), which is the check that the subagent's report is not just its word. *Ratios:* manual 2.921 B/token, apparatus 2.783, control 2.825: three different files, three different densities, which is fork Learning #42 and #60 again (BL-124's two estimates took 2.61 from `CLAUDE.md` and 2.27 from the tool's floor, and both overstated this file by 12% to 29%).

**Why the recommendation is no ceiling and no cut.** (1) It fits with 9.2% to spare and has not changed since 2026-10-08 (`7eb78713`); two sample points, 61,717 B on 2026-06-20 and 66,331 B on 2026-10-08, give +4,614 B in 110 days, so the 6.7 KB of room is about five months at that straight-line pace (derived from two points, an estimate). (2) The manual is read on demand, and `starter-kit/context_budget.py:119` to `:126` applies the read cap only to the classes the protocol orders read whole; an on-demand file 'gets no token verdict at all'. (3) A ceiling declared with only `max_bytes` is priced at the tool's 2.27 floor, which makes the manual 29,221 tokens, over the cap, when it is 22,706.5 (`file_density`, `:142`): it would read red on arrival for a file that fits. Declaring it right needs a per-file `bytes_per_token` of 2.92, a snapshot of today's content (fork Learning #60). So a ceiling adds a number that drifts, to guard a read nobody is ordered to make whole; the note's own words for it are 'policy, not provisioning'. **If he wants a ceiling anyway,** the shape is a `files[]` entry with `max_tokens` and a measured `bytes_per_token`, which loosens nothing, and BL-124 closes when it lands. **If he does not,** BL-124 closes as answered: fits, no ceiling, the note stands.

---

<a id="bl-125"></a>
**BL-125 — six plan files declare a byte budget in their own header and nothing gates them; one of the six is already over. Raised 2026-10-21 (S358), found while closing BL-106. Not started.**

**What, measured at S358.** `grep -i 'declared budget' docs/planning/*.md` found eight plan files that state a "Declared budget: N B" in their header; the backlog review named two. BL-106 gated those two (`plan-size-directory-move` 60,000 B and `plan-size-pr-composition` 30,000 B in `.quality-gates.json`). The other six, with `wc -c` today and the date `git log -1` last touched each:

| File (`docs/planning/`) | Declared | Today | Last changed |
|---|---|---|---|
| `upstream-read-set-pr-plan.md` | 45,000 B | **45,451 B (451 B over)** | 2026-08-30 |
| `file-management-system-plan.md` | 65,000 B | 31,643 B | 2026-08-27 |
| `phase3c-deadlock-adjudication.md` | 35,000 B | 20,158 B | 2026-08-29 |
| `port-branch-identity-adjudication.md` | 35,000 B | 20,715 B | 2026-08-30 |
| `read-set-budgets-local-use-routes.md` | 20,000 B | 16,238 B | 2026-09-14 |
| `read-set-budgets-to-main-pr-body.md` | 24,000 B | 14,824 B | 2026-09-09 |

The two plans BL-106 gated were last changed 2026-10-20 (36 and 25 commits). None of these six has changed in five weeks or more, which is why the gates covered the two live plans first.

**The part that is more than a missing gate.** `upstream-read-set-pr-plan.md` is over its own declared figure. A gate at the declared 45,000 B would read red when added, and a red gate fails the whole ratchet run; a gate at today's 45,451 B would contradict the file's header; cutting 451 B edits a plan whose status line reads "PHASES 1–4 SHIPPED (fork-side, unpushed); 5 open — corrections in §11". Nothing in the repository records that it is over.

**Options (none run).** (a) Gate the five inside their budgets at the declared figures (green on arrival; BL-106's two entries are the pattern: `wc -c < <file>` and a digits-only extract) and decide the sixth separately. (b) Leave all six: a gate on a file nobody edits guards nothing, and the one overage is 451 B of a settled plan. (c) One checker that reads every "Declared budget" header and fails on an over-budget file, so a future plan is covered without a new entry; the figure it compares lives in the document, so raising it is not a ratchet loosening, which is the property BL-106's per-file entries have and this lacks.

**Done when** each of the six is gated, or has a recorded decision not to be, and the 451 B has a recorded answer. Not started.

---

<a id="bl-126"></a>
**BL-126 — nothing fails when `HANDOFFS.md` passes its 65,536 B ceiling, and the rule S361 chose lets the file close a session near it. Raised 2026-10-22 (S361), found while changing the retention rule. Not started.**

**What the rule now rests on.** At S361 he moved the trim trigger from above three receipts to above four (depth stays three, `--cut 3 --force`). The front matter's paragraph gives the reason in bytes: five complete receipts fit under the 65,536 B ceiling and six do not. Measured at S361 (receipt blocks S357 to S360: 11,760, 10,686, 10,408 and 9,876 B, mean 10,682 B; front matter 5,994 B after the edit): 3 receipts 38,040 B, 4 receipts 48,722 B, **5 receipts 59,404 B**, 6 receipts 70,086 B. Under the new trigger a session closes with 5 receipts at every second Phase 0 (3 at rest, 4 after one close-out, 5 after the next, then the trim), so the file spends every second close-out about 6 KB under the ceiling.

**What holds it, and what does not.** The ceiling is `max_bytes` for `HANDOFFS.md` in `.context-budget.json` (the `CEILING_BYTES = 65536` constant in `bin/check-handoff` mirrors it). `context_budget.py --status` prints the file against it (49,460 B and `warn` after the S361 edit) and exits 2, but it exited 2 already for four other files over their ceilings (`CLAUDE.md`, `docs/FORK_LEARNINGS.md`, `starter-kit/SESSION_RUNNER.md`, `starter-kit/SAFEGUARDS.md`), so an `over` row on this file would change nothing a session sees by exit code. No entry in `.quality-gates.json` names `HANDOFFS` or 65,536. Test 39's A1 compares the constant with `RETENTION_FLOOR x record budget + reserve`, which is the three-receipt case (44,032 B) and says nothing of five. `bin/check-handoff` bounds each receipt at 12,288 B, so the worst case is bounded: five receipts at that limit are 67,434 B, **1,898 B over the ceiling**; five at the largest measured (11,760 B) are 64,794 B, 742 B under.

**Options (none run).** (a) A `max` gate on `wc -c < HANDOFFS.md`, reading the figure from `.context-budget.json` rather than repeating 65,536 (a second copy drifts; BL-106 repeated a plan's own declared figure, which is a different case). It reads pass on arrival (49,460 B today, about 59 KB at the five-receipt peak) and red only when a close-out leaves the file over; the answer to a red is the paragraph's own fallback, trim at four. (b) Leave it: the failure is bounded at 1,898 B over, needs a run of receipts near their 12 KiB limit, and shows as an `over` row in the status report. Neither changes the rule he chose.

**Done when** the gate exists, or a recorded decision not to have one. Not started.

---

<a id="bl-127"></a>
**BL-127 — `bin/check-handoff` cannot see an all-decimal `commit:` slot in the newest receipt, so it passes at close-out and goes red at the next claim. Raised 2026-10-22 (S362), found by S362's gate run. Not started.**

**What happened, measured at S362.** S362's gate run, in a clean `--no-local` clone of `745406dc` (the work commit, 6 receipts in the tree), read **22/24 pass · 2 fail**: `tests-sh-passed` 579 against its floor of 580, and `tests-sh-failed` 1 (the ratchet keeps no output). A re-run of `bash bin/tests.sh` in that clone with the output kept (451 s) named the row: `FAIL: L1 live ledger has an unreconciled commit: answer slot`, from `check-handoff`'s `receipt S361 (2026-10-22) names no commit sha in its commit: answer slot: '94375552 (the work commit)...'`. `94375552` is all decimal digits, and `SHA_RE.fullmatch` needs a hex letter in the first token (`leads_with_sha`, test N8). The slot's later shas (`2e5688c8`, `084aca46`) are not read: the answer slot is the first token, by design (N7). S361's close-out read green because it was the newest receipt, and S362's claim stub made it older.

**Why the checker cannot see it.** `check_answer_slots` skips `blocks[0]` 'unconditionally and WITHOUT inspecting its value' (its docstring), so that no close-out receipt can be failed for the `commit: pending` deferral the template permits (N3). The exemption is positional, which is why it also covers a value that can only fail later. The odds: a short sha has no hex letter 3.7% of the time at 7 digits, 2.3% at 8 (10/16 to the 8th) and 0.4% at 12. **Four occurrences are on record, each repaired by its own commit** (read from `git show` of each repair, S362): S253's `6200587` (reconciled in S254, `d45afa4f`), S285's `3184535` (S286, `f97e4edc`, reconciled to the close-out sha), S303's `6583022` (S304, `3fae1107`) and S361's `94375552` (S362, `6d06731e`). The rule is stated in the checker's docstring and in test N8, and S361 still wrote the decimal sha first, so as written it does not stop a writer who is not looking at the checker.

**What it cost at S362.** One gate run of 1,336 s whose result had to be explained, one 451 s suite run to find the row, and one repair commit. Nothing reached an adopter: `check-handoff` is canonical-only.

**Options (none run).** (a) Lint the newest receipt when its `commit:` value is not `pending`: fail when the first token is a decimal-only run of 7 or more digits (the one shape that can never be a sha), leaving `pending` and every hex-lettered sha green. That is a narrow rule written from real receipts, which the function's own docstring asks for ('widening this predicate should be driven by a real receipt'); it needs new tests in `bin/tests.sh` (N-series) and moves `tests-sh-passed`'s floor (a gate tightening, never a loosening). Canonical-only, so no adopter moves. (b) Say in the shipped template (`starter-kit/HANDOFFS.md`, the `commit:` line of the block) to write `git rev-parse --short=12`; that makes the miss 0.4% and not 2.3%, but it edits a distributed file (adopters get it at their next `bin/sync`), so it waits for an upstream batch and its own go-ahead. (c) Both: (a) catches the miss at write time, (b) lowers the rate for adopters who do not have the canonical checker. (d) Leave it: four repair commits in the 109 sessions from S253 to S361, about one per 27 sessions. (e) Run `bin/check-handoff --all` right after the Phase 1B claim commit: the claim makes the predecessor's receipt non-newest, so its slot is judged at once, in seconds, instead of by a 22-minute gate run. It is a step a session must remember (the same weakness as (b)), and written into `starter-kit/SESSION_RUNNER.md` it is a distributed edit; for a session on this fork it is free today and would have caught this at S362's claim.

**Done when** the newest receipt's slot is linted or a recorded decision not to; and the template line is changed or left on purpose. Not started.

---

<a id="bl-128"></a>
**BL-128 — `bin/check-handoff --all` does not read older receipts' `commit:` slots, so the check a session runs right after its claim cannot see an unreconciled one. Raised 2026-10-22 (S364), found while building BL-127. Not started.**

**What was measured (S364).** A fixture ledger of two receipts, the newest with `commit: abc1234` and the older with `commit: 94375552`: the everyday run (`bin/check-handoff --file F`) exits **1** and prints `receipt S3 (2026-10-01) names no commit sha in its \`commit:\` answer slot: '94375552'`; `--all` exits **0** and prints `OK — 2 receipt(s) ..., all structurally complete`. The cause is in `main()`: the `--all` branch (the `if args.all:` block) calls `validate_ledger`, `validate_gate_citation` and `key_files_anchors` (and, since BL-127, `decimal_commit_slot` on the newest receipt) and returns; `check_answer_slots` is called only from the everyday path below it. **It is not a regression:** `git log -S'check_answer_slots(' -- bin/check-handoff` finds one commit, `6d47624e` (BL-14, 2026-08-02), so the count of the call never changed after it was written, and `--all` (issue #65) was added with the module docstring saying it 'is not that, is not named that'.

**Who believed otherwise.** (1) BL-127's option (e), 'run `bin/check-handoff --all` right after the Phase 1B claim commit: the claim makes the predecessor's receipt non-newest, so its slot is judged at once' (above, `BACKLOG-DETAIL.md` under `bl-127`): it would not have been, in `--all`. (2) The table at `BACKLOG-DETAIL.md:1995` (BL-59's reader inventory): '`bin/check-handoff --all` ... the answer-slot rule requires every receipt below the newest to name a commit sha'. True of the everyday run, not of `--all`. (3) S363's receipt took the output of `--all` run right after its claim as showing that S362's repaired slot passed; the slot was sound, but `--all` had not read it. Nothing was lost: the gate's own check (`bin/tests.sh` Test 34, `L1`) uses the everyday run, which is what read S361's slot at S362.

**Options (none run).** (a) Have the `--all` branch call `check_answer_slots(blocks, args.archived)` and print the same block as the everyday run: a few lines in `bin/check-handoff` and tests in `bin/tests.sh`; canonical-only, no adopter moves. The comment in `main()` above the budget check says Test 34's presence control reads `--all`'s EXIT CODE against the live ledger, so a new `--all` check meets that test; run the whole suite before and after. (b) Say in the usage text and docstring that `--all` does not read slots, and name the plain `bin/check-handoff` as the claim-time check. No code. (c) Both. (d) Leave it: the everyday run, which the gate uses, already reads them; the cost is a mistaken belief, not a missed failure.

**Done when** `--all` reads the slots or says in its usage text that it does not, and no statement in the backlog (BL-127's option (e), the table at `:1995`) is left claiming it does; or a recorded decision to leave it. Not started.

---

<a id="bl-129"></a>
**BL-129 — The Disclosure Hook: upstream issue [#101](https://github.com/KJ5HST/methodology/issues/101) asks to remove it; decide what the fork does. Raised 2026-11-01 (S410). Not started.**

**What was asked.** The maintainer opened #101 on 2026-11-01 (00:22 UTC): remove `.githooks/commit-msg` (78 lines), the "Disclosure Hook" section of `starter-kit/SAFEGUARDS.md` (lines 184 to 187) and the gate `commit-msg-selftest`. The reasons given: a `Co-Authored-By` trailer is credit, not disclosure (GitHub lists the agent as a co-author); the rule reaches every adopter through a file that says it wins over other guidance; failure mode #16 does not ask for a trailer; where a project wants disclosure, that is the project's own policy.

**What was measured (S410, [`issue100-101-triage.md`](issue100-101-triage.md); evidence in `issue100-101-evidence/`).** Every line citation in the issue holds at v4.2 and on `upstream/main` (`d50ce290`); on the fork the gate is at `.quality-gates.json:173` (the issue says 80 to 86, which is upstream's file). The issue's claim that nothing in `bin/tests.sh`, `bin/_manifest.py` or the other hook depends on the hook is right on the fork (zero hits in each). Six references the issue could not see: (1) the gate itself, and `pre-commit-selftest`'s `why` text at `:184`, which cites it; (2) fork Learning #67 (`docs/FORK_LEARNINGS.md:85`), about this hook's arrival at the S175 resync; (3) `bin/model-report`, a tool only the fork has, whose "corroboration-only" section reads the trailers (`:24`, `:626-644`; `bin/tests.sh:706`); (4) `bin/migrate-layout --trailer` and 5 test lines; (5) two frozen evidence scripts that set `METHODOLOGY_REQUIRE_COAUTHOR=0`; (6) backlog and plan prose. 2,005 of the 2,006 commits since the S176 fix carry the trailer; the one that does not is the merge of upstream PR #82.

**Options (none run).** (a) *Wait:* upstream decides first and the fork takes the removal at its next resync, as its own plan-mode session, because removing a declared gate is a loosening (`SAFEGUARDS.md:55`; `quality_ratchet.py` refuses it). Costs nothing now. (b) *Take it on the fork now* in a plan-mode session: the hook, the section, the gate, the `why` text, and an adjudication of Learning #67 against the retirement rule (criterion (c): the artifact it is about no longer exists). The `SAFEGUARDS.md` hunk is distributed, so it also joins BL-46's held hunks. No gain over (a): the fork would differ from main before main has decided. (c) *Comment on #101* with the fork-side facts: outward, needs the operator's go-ahead each time. Recommended (a). Until a decision, the hook is live and every commit keeps its trailer.

**Done when** the operator picks one and it is carried out, or the hook is gone from `upstream/main` and the fork has taken the removal at a resync (with Learning #67 adjudicated), or a recorded decision to keep it.

---

<a id="bl-130"></a>
**BL-130 — Upstream issue [#100](https://github.com/KJ5HST/methodology/issues/100): six findings from an adopter three months behind, candidates for the next upstream-facing batch. Raised 2026-11-01 (S410). Not started.**

**What was reported.** The maintainer opened #100 on 2026-11-01 (00:05 UTC) from an adopter project that ran 93 sessions on v3.5 and never received the size guards of v3.6 to v4.2. Facts about that project are its own and were not checked. Each finding ends in a proposal.

**What was measured (S410, [`issue100-101-triage.md`](issue100-101-triage.md)).** All six findings hold on `upstream/main` and on the fork; the cited text or code is where the issue says (the code sites for finding 6, not its behaviour on an untracked ledger, which was not run). None had a backlog row. The six, the files each would touch, and its kind (T = distributed text, D = distributed code, C = canonical-only code):
1. `bin/status` local mode and the budget's `synced` check never ask the remote for the newest tag. Touches `bin/status` (C), `starter-kit/context_budget.py` (D).
2. No protocol step runs `context_budget.py`; FM #28's countermeasure names no tool. Touches `SESSION_RUNNER.md` Phase 0 step 5 and close-out (T), `BOOTSTRAP.md` Step 10 (T). Related: PR #99 (d), which the issue names as another route.
3. The only resident instruction to extract Learnings is an HTML comment (`CLAUDE_TEMPLATE.md:84-86` here), and the file is `PROJECT_LEARNINGS.md` in `BOOTSTRAP.md` but `LEARNINGS.md` in the budget seed (`context-budget.json:55`). Touches `CLAUDE_TEMPLATE.md`, `BOOTSTRAP.md`, the seed, 3C (T). The fork's move tooling already uses `PROJECT_LEARNINGS.md`, so agreeing the name means editing the seed only.
4. `SESSION_NOTES.md`, transient or accumulating: the adopter chose transient and says that makes PR #98's first commit unnecessary for projects that follow it. This is the question PR #98's own body asks ("Underneath"), and #98 says that if the file is transient "Commit 1 would not merge". **It is the operator's to see and decide; nothing is answered on #98 unasked.** Touches the seed and 3D (T).
5. No rule for work after the 3G STOP, so a follow-on session skips Phase 0 and writes no stub. Touches one runner sentence (T) and a hook recipe near `SAFEGUARDS.md:175` (T). Related: PR #96 (CONFLICTING).
6. An adopter with untracked seeds gets no commit-keyed guard and the trimmer refuses with `P1_NO_LEDGER`. Touches `bin/sync` and `bin/status` warnings (C) and the trimmer's refusal wording (D).
Smaller: the trimmer writes ledgers and shards at mode 0600 (`methodology_trim.py:2072-2080` here; 152 of 462 files in this fork's `docs/archive/`), one line to fix (D); the `FRONTMATTER_FIELD_ABSENT` warning is BL-60; the dashboard's size risk is answered by PR #99 (d).

**Options (none run).** (a) Hold until the operator reads the record and ranks the six; (b) compose the cheapest independent ones (the mode, finding 3's name and comment, finding 5's sentence) into a batch with BL-46's held hunks, after the order of #99, #98 and #96 is settled (the fork's rule is one substantial, fully vetted pull request, not several small ones); (c) comment on #100 or #98 with what the fork found: outward, needs the operator's go-ahead each time. No prototype was built for any proposal, so none is shown to work.

**Done when** each of the six and the mode point is either carried by a pull request the operator authorised, or recorded as declined or answered by the maintainer.

---

<a id="bl-131"></a>
**BL-131 — `bin/sync --layout new` seeds the two config files with legacy-layout paths.** Found S439 (2026-11-11) from an adopter project's own backlog item (`gaius/BACKLOG.md:29`, its BL-3), then reproduced and widened the same session: the item names two values, migration rewrites **four** (three budget rows, `SESSION_NOTES.md`, `SESSION_RUNNER.md` and `SAFEGUARDS.md`, and the gates' `results_file`), and the two it missed are the drift check on the synced runner.

**Decided:** fix (a), by the operator 2026-11-11: sync writes the paths `bin/migrate-layout` writes, which makes migration the oracle. **Plan:** [`sync-seed-paths-plan.md`](sync-seed-paths-plan.md) (approved 2026-11-12 with D1 to D3 as recommended); its evidence is in `sync-seed-paths-evidence/`. **P2 built at S440** (`1c5ceba9`): the seven names moved verbatim into `bin/_seed_paths.py`. **P3, the fix, built at S441** (`41c6ab34`): `bin/sync` rewrites the two config seeds with that module's `rewrite_json` when it creates them in the new layout, and refuses the run before any write when a seed cannot be rewritten; twelve tests (T1 to T10) went in red first, the suite reads 101 and its gate 101, the plan's [E4] reads no differing line, and the 25 gates passed on the commit.

**Decided 2026-11-12, as recommended:** D1 the shared rewrite code lives in a new `bin/_seed_paths.py`, moved without edits (the fallback was `bin/sync` loading `bin/migrate-layout`); D2 a seed that cannot be rewritten refuses the run before any write; D3 the two projects that have it today are not run from here. **`gaius` corrected at S443 (2026-11-13), at his word that it was ready:** the two `synced` rows' `path` went to `methodology/SESSION_RUNNER.md` and `methodology/SAFEGUARDS.md` (the plan's [E5] values), one commit in that project (`97a2c1e`, with its ledger entry; not pushed, the branch has no upstream), and both rows read `ok` in its `context_budget.py --status`. Its `--check` exits 2 before and after, for another reason (its notes file's line ceiling), and its own `BACKLOG.md` BL-3 is that project's session's to close. **`pedkindraw` corrected at S444 (2026-11-13), at his word 'work on pedkindraw in next session':** its four values (the notes row, the two `synced` rows' `path` and the gates' `results_file`) went to the [E5] values, one commit in that project (`5631f2e`, with its ledger entry; not pushed, the branch was two commits ahead of `origin/master` before it); measured on a scratch copy, the three budget rows read `ok`, and its `--check` exits 2 before and after because its `CLAUDE.md` is 1,371 B over its ceiling; its ignored results file was copied (not moved) to the new `results_file` path so `quality_ratchet.py --status` still cites the results of its S17 (`08889eff3b69`). **Still open for the operator:** how BL-131 reaches upstream (stacked on #99 or after it; his go-ahead each time); a fix to sync does not repair a project because a seed is never overwritten.

**Where it travels:** every file the fix touches is in the diff of the open pull request #99, so it goes upstream stacked on #99 or after it, and that is his go-ahead.

**Done when** a fresh `--layout new` project's two configs equal the shipped seeds with those four values replaced and nothing else, the tools run from its root measure the three rows and write the results under `methodology/`, `reproduce.sh` shows no differing line at [E4], and each of the two projects is corrected or declined. **Since S444 all four hold; what remains is the route upstream, his.**

---

<a id="bl-132"></a>
**BL-132 — Upstream pull request #102 does not state its purpose clearly.** The operator, at S441's close-out (2026-11-12), verbatim: "https://github.com/KJ5HST/methodology/pull/102 is not clearly written. I failed to catch this prior to publication. The purpose for the PR is not clearly stated. Work on this next session." Nothing more is known about what he found unclear, so the first step is to read the pull request as a cold reader (or ask him), not to assume.

**What is known, read-only on 2026-11-12:** [#102](https://github.com/KJ5HST/methodology/pull/102), branch `issue100-batch-a`, head `c93f1feb45ec423d631b465b0235ec939ee5e339`, OPEN, MERGEABLE and CLEAN, opened 2026-11-05, 0 comments, 0 reviews, 8 files, +1,359 -16. Its title is one sentence of about 200 characters naming three separate changes (the trimmer keeps file modes and names a ledger kept out of git; `bin/status` warns when the checkout is behind its remote; the runner says a new task after STOP is a new session). The body (5,835 characters) opens 'Refs #100, not "Fixes": findings 2, 3 and 4, the hook recipe in finding 5 and the `bin/sync` / `bin/status` seed warnings in finding 6 are not here', then a table of four commits. It is Batch A of [`issue100-fixes-plan.md`](issue100-fixes-plan.md) (the pieces that touch no line an open pull request touches); upstream issue #100 carries the findings.

**Constraints, from this repository's own practice:** reading is free. Any edit to the title or body is an outward action and needs his go-ahead each time, with the exact draft shown to him inline first; use `gh api -X PATCH` and read it back byte for byte, not `gh pr edit`. The text uses terms a maintainer already knows: no session numbers, backlog ids or coined names. The branch head stays at `c93f1feb`: a push to it moves what he reviews, and the question posted on #100 (D2) is still unanswered, with Batch B and #98's first commit waiting on it.

**Done when** he has approved a title and body that say, in their first lines, what the pull request is for and why it is one pull request, and (his go-ahead) they are on #102 and read back identical; or he declines. **Order:** S442 trims `HANDOFFS.md` first, as its receipt says, then this is the deliverable his message names for the session.

**State at S442 (2026-11-13):** the cold read is done and a draft is on record in `pr102-clearer-text/` ([`record.md`](pr102-clearer-text/record.md): the readers' findings, each checked before use, and which figures were re-measured; `title.txt` and `body.md`, version 2, are the postable text). Nothing on #102 was touched; its head is still `c93f1feb`. **Next is his:** read the draft and approve, change or decline it. Then, only on his go-ahead each time, post it with `gh api -X PATCH` and read it back byte for byte, re-deriving the figures first if time has passed (fork Learning #61). Or he may order a third cold read of version 2 (about 80 thousand tokens). The 'Done when' above is met by the draft; it is not met until he approves and the text is on #102.

**Posted (2026-11-13, S442):** at his go-ahead ("Post draft text to upstream #102", after he wrote that the description needed clarifying and was given a plain-words account) version 2 was PATCHed onto #102 and read back identical; one stray `#28` autolink was repaired by a second PATCH; the head stayed `c93f1feb`; the text as opened is in `pr102-clearer-text/as-opened-*`. The ledger entry headed 'S442 post' has the guards, the times and the side effect on #95. **Not closed:** the 'Done when' above asks that the first lines say what the pull request is for, and he has not yet said they do. **Next is his:** say which sentence, if any, still loses him (then rewrite from that and PATCH again, each a go-ahead), or close the item; and any reply from the maintainer is SHOWN to him and never answered unasked.

---

<a id="bl-133"></a>
**BL-133 — `bin/tests.sh` reads one assertion red inside `quality_ratchet.py --run` and green standalone. Raised 2026-11-13 (S445) from the session's own gate runs; recorded, not diagnosed (FM #17); diagnosed in S446, see Diagnosis below.**

**The observation.** On the S445 work commit `617d081c0324` (it changed only documents), in a scratch clone: `python3 starter-kit/quality_ratchet.py --run` read 23/25 (`tests-sh-passed` 701 against a floor of 702, `tests-sh-failed` 1, results `fbd18e86f25c`, 31 min 45 s); `bash bin/tests.sh` run standalone in the same clone right after read 702 passed, 0 failed, exit 0 (so did one on the claim commit `a8f84d5a`); a second full `--run`, through `observe-run.py`, read 23/25 again with the same results hash (46 min 27 s, a machine load average of 5 to 141 from other sessions' work). The S444 run on `212a11d8` read 25/25. Every reading is in [`ratchet-kept-output-evidence/s445-gate-runs.txt`](ratchet-kept-output-evidence/s445-gate-runs.txt).

**What the kept output shows.** The recording harness kept gate 1's output (`exit: 1`, 59,584 B on stdout, 0 on stderr; `== Summary: 701 passed, 1 failed, 0 skipped ==`) and its one failing line: `FAIL: population line hides the unreadable file: (1 entries carry a **Model:** bullet across 1 file: live 1 + archived 0; 1 file UNREADABLE and excluded)`. That is Test 40 (5), `bin/tests.sh:3330-3345`: the suite makes a fixture shard unreadable with `chmod 000`, runs `bin/model-report` on the fixture, and asserts `echo "$OUT40_UNREAD" | grep -q '1 file UNREADABLE and excluded'` under `set -uo pipefail`. The failure message re-reads the same variable and prints a line that **contains** that string, so the grep failed on text that was there. Run 1 kept no output; both runs read 701 and 1, so the same assertion is likely, not shown.

**What was tried.** The assertion alone (`repro-snippet.sh`: same fixture, same pipeline, same `pipefail`) driven 40 times in a plain launch and 40 times in the ratchet's launch (a shell, pipes, `start_new_session`): 80 of 80 pass; the captured output is 2,150 B. So the pipe is not enough: the cause needs the suite's own context. The one mechanism this repository has already met for a `grep -q` that fails on present text is BL-43's `pipefail` class (closed S197; its criterion was a producer read from the real repository, and this site's producer is a scratch fixture): a hypothesis only, and the replica did not reproduce it.

**What is not known.** Whether this session's documents matter (the standalone runs and S444's green run say probably not, none proves it); whether the earlier reds (BL-92: S192, S233, S257, S384, S430) were this assertion; what differs between the tool's run and a standalone run at this tree.

**Done when (S445's text; the Diagnosis below answers its first half)** the cause is found and either the assertion is made robust or the difference is documented, with a reproduction that goes red inside `--run` on demand recorded; or he declines. **Next is his (answered S446: it was diagnosed first):** whether a session diagnoses it, before or after BL-92 (c) (the plan, which would have kept this output without a harness). Until then, **a red gate run is attributed before it is repeated**: `python3 -B docs/planning/ratchet-kept-output-evidence/observe-run.py <scratch clone> <output directory>` runs the tool's own `--run` and keeps each command's output.

**Diagnosis (S446, 2026-11-14; scripts and outputs in [`bl133-diagnosis-evidence/`](bl133-diagnosis-evidence/)).** The red is a known kind of false failure, not a defect in Test 40 (5) and not something the ratchet does. It is [BL-97](BACKLOG-COMPLETED.md)'s flake, caught on this assertion's own text, with its mechanism measured.

*The mechanism.* Under `set -o pipefail` a pipeline fails if any stage fails. In `echo "$OUT" | grep -q PATTERN`, `grep -q` quits at its first match. If `echo` still has bytes to write, its next write goes to a closed pipe and the kernel kills it with SIGPIPE (exit status 141 = 128 + 13). The pipeline then reports failure although `grep` matched; on an `&& pass || fail` assertion the `fail` arm runs, and its message, which re-runs the match, shows the pattern present. That is S445's failing line. On Test 40 (5)'s own payload (2,150 B, 32 lines) and form, with the status of each stage kept, about 1,500 pipelines failed in the S446 runs and every one read `141 0` (echo killed, grep matched). The bytes reach a reader that is already waiting in pieces: a reader that quits after its first read killed `echo` 15 times in 200 for a single 2,186-byte line and 9 in 200 for 27 lines (pieces seen: [2048, 103] and [4096, 905] for one line; line-boundary pieces for text with lines). Pipe capacity is not the cause (a fresh pipe holds 65,536 B however many pipes exist), so the suite's own explanation for BL-43, "above the pipe buffer", does not govern a 2 KB payload.

*The rate is ambient.* The same script and payload, 16 copies at once (a fork storm): 3 failures in 88,000 pipelines at a load average of 64 to 162; then 749 in 32,000 for the pattern at byte 650 and 750 for the one at byte 416 (2.3% each) in one run four minutes later; then 1 in 32,000. No failure in about 65,000 pipelines run without a storm, under 48 CPU spinners, at the lowest priority, or with a 100 MB heap. What moved the rate is not identified. At 2.3% per pipeline and about 65 exposed pipelines in the suite a run reads red more often than not; at 0.003% it almost never does. That is the shape of S445's two reds (a load of 5 to 141 for 46 minutes) beside its green standalone runs, and of today's two green runs.

*Cleared.* The ratchet's launch: the tool's own `run_gate_command` on `bash bin/tests.sh`, two runs, 702 passed and 0 failed each; Test 40 alone, launched the ratchet's way, 12 of 12. The assertion's content: the failure message contained the pattern. The suite's shell state: nothing is exported, trapped or backgrounded before Test 40.

*Not established.* (1) Why this site rather than another in S445's run 2: at 2.3% the two patterns fail equally often, so which exposed site goes red in a bad hour is a draw (BL-97's four reds were on three different assertions, Test 38's twice; which assertion BL-92's five earlier reds were on was never attributed). (2) Run 1's failing line (no output was kept). (3) What in the machine raised the rate. (4) The 2.3% rate is from pipelines in a loop; no whole-suite run of mine went red, so the suite-level odds are an estimate (65 pipelines at 2.3% each), not a measurement.

*The population.* `bin/tests.sh` has 79 lines of `echo` or `printf` piped into `grep -q` (65 of the form `echo "$VAR" | grep -q`) and 96 here-string consumers (`grep -q PATTERN <<<"$VAR"`: the shell writes the text before `grep` runs, so nothing can be killed; 0 failures in every run, though the baseline rate is low). Test 40 (7), line 3362, already uses a here-string; (5), lines 3340 and 3343, does not. BL-97 converted the 25 hidden-form sites (S268); the 62 `&& pass || fail` sites were left by the operator's S265 decision, "rerun on a lone red whose own `fail` message contains its pattern".

*Corrections to my own work.* I said mid-session that only multi-line payloads are exposed: wrong, a single line is split too. I took 3 failures in 88,000 for the mechanism's rate; four minutes later it was 2.3%.

**Decision owed (the operator's); `bin/tests.sh` is unchanged.** (a) Convert all 65 `echo "$VAR" | grep -q` sites to here-strings and widen Test 45's scanner to every arm, tests first (RED on today's tree, GREEN after; no assertion count changes; a canonical-only file). (b) Convert Test 40 (5)'s two pipelines only. (c) Leave it and rerun: a red gate run whose failing line is an `echo | grep -q && pass || fail` with its pattern in its own message is this flake, and the suite is run once more (25 to 46 minutes) before anything else. The cost of (c) so far: two full runs and one session in S445.

**DONE (S447, 2026-11-14, his S447 picker: 'BL-133 fix (a): all 65 lines + scanner (Recommended)'; the evidence is in [`bl133-fix-evidence/`](bl133-fix-evidence/)). It supersedes the S265 'leave the 62 `&& pass || fail` sites' decision recorded under BL-97, for the sites whose producer is `echo` or `printf`.** Tests first: Test 45's scanner gained Rule C (an early-exiting consumer whose IMMEDIATE producer is `echo` or `printf`, in any arm, past an `if`, `while`, `then` or `!`) and read RED on the unconverted tree: assertion (1) failed on 70 flagged lines, the fixture assertion passed, the real-file control could not apply (`test45-red.txt`, `e5751964`). Then `convert-text-pipes.py` took its lines from that scanner and moved each producer into a here-string: 70 lines, 74 pipelines (61 `echo "$VAR"` lines, 5 `echo "$(fn)"`, 4 `printf '%s\n'`), every pair read by eye, a word-level self-check with 0 mismatches, the scanner on the result at 0 (`2bf598bf`). Test 45 alone: 3 of 3, and its assertion count is unchanged, so `tests-sh-passed`'s floor stays 702. **The whole suite as the ratchet ran it, on a scratch clone of `2bf598bf`: 702 passed, 0 failed, the gates 25/25 (results `58947b270063`), 47 min 44 s, a machine load average of 99 at the start and 20 at the end** (`suite-output-2bf598bf.txt`).

*Corrections to the S446 text above.* (1) The population was **70 lines, not 65:** the raw `grep` that gave 65 (66 when re-run) counted five lines of Test 45's own fixture and comment, which must not be converted, and missed two `if` forms and five `echo "$(fn)"` forms. A count of a population in a test file is derived with the file's own tokeniser (fork Learning #81). (2) The comment above Test 40's `for sh40` loop said the kill 'fires only above the pipe buffer'; BL-133 measured it at 2 KB, and the comment now says so. (3) Test 45's title now names BL-133 beside BL-97, and its output tags are `FLAKE-SITE` and `FLAKE-TOTAL` (they were `BL97-`).

*Not shown.* That the suite-level flake rate fell: one green run is one sample, and the rate was never measured at suite level. The cure rests on the mechanism (a here-string is written before `grep` starts, so there is no pipe to close early) and on BL-97's measurement of the same form, 0 failures in 3,000.

*Left unconverted, on purpose: 14 pipelines (BL-134).* The cure there is not a here-string and changes what an exit status means.

---

<a id="bl-134"></a>
**BL-134 — Fourteen pipelines in `bin/tests.sh` still feed an early-exiting `grep` from a command or a chain, and BL-133's here-string cure does not reach them.** Raised at S447 while closing BL-133; `docs/planning/bl133-fix-evidence/census-after.txt` lists them (`census.py` re-derives the list: every early-exiting consumer outside quotes, comments and heredocs, by its immediate producer). At `2bf598bf`, by line: **a command as producer (10):** `:2318`, `:2326`, `:2335`, `:2343`, `:2351` (`surface_check "$F36" | grep -q`), `:3377` (`"$BIN/model-report" ... 2>&1 | grep -q`), `:431` and `:432` (`grep ... "$STARTER/BOOTSTRAP.md" | grep -q`), `:4725` (`head -1 <<<"$OUT" | grep -q`, one line by construction), `:5533` (`tr -s ... < "$STARTER/HANDOFFS.md" | grep -qF`: its payload is the whole 13,723 B seed, the largest of the fourteen, so the most exposed by BL-43's reasoning). The payload sizes of the other eight were not measured. **A chain whose middle stage is the one signalled (4):** `:259`, `:397`, `:411` (`echo "$OUT" | grep X | grep -q Y`) and `:388` (`"$BIN/status" "$P" | grep X | grep -v Y | grep -q Z`).

**Why they are not converted with BL-133.** A here-string cures a producer that heads the pipeline and is only text. A command's output has to be captured first (`OUT="$(cmd 2>&1)"; grep -q PAT <<< "$OUT"`), which moves the command's exit status out of the pipeline: under `pipefail` today a failing command makes the assertion read as failed, and capturing it makes the assertion ignore that status unless it is tested on purpose (BL-97's S268 found this was the actual defect at two `if` sites). A chain is cured by dropping the early exit from its last stage (`grep Z >/dev/null`, the same exit status), which is a different edit again. Test 45 states both as unflagged controls, on purpose.

**The rate: measured at S448, none of the 14 fails (`bl134-evidence/`: the harness `bl134-measure.sh`, its drivers and every raw output in `results-*.txt`).** Each site replays its own producer and consumer text against a fixture built as the suite builds it, with every stage's status kept; one run of each reads clean (`results-check.txt`). **(1) Each stream reaches a waiting reader in ONE read:** 60 of 60 runs per site (15 for `:388`); the stream that feeds each final `grep -q` is 49 to 2,214 B at thirteen sites and 13,633 B at `:5533`; bash `echo` of 2,186 B, the BL-133 form, arrives as `[2048, 139]` in 57 of 60 (`results-pieces.txt`). A stage that writes once cannot be killed after the match. **(2) The ceilings** (`results-thresholds.txt`, ten runs per size): `tr`, `grep`, a Python `print` and `head -1` write once up to 16,384 B, this Mac's pipe block size, and split above it (`tr` at 32 KB writes 16,384 + 16,384; `grep` and `print` sometimes write all but the newline, then the newline); bash `echo` splits from 2,048 B. **(3) The rate:** a waiting reader that quits after one byte killed 0 of 300 runs at each site (0 of 60 at `:388`); its positive control, bash `echo` of 2,186 B, killed 6 and 15 of 200 before and 6 and 9 of 200 after (`results-amp.txt`). In a fork storm of 16 copies at once the 14 sites read **0 not-clean in 57,856 real pipelines and 0 in 10,560 amplified**, while BL-133's exposed form, run in the same window, failed 460 and 538 of 16,000 before and 405 and 506 after, 2.5 to 3.4% (load average 80 and 65 at the end; `results-storm.txt`). The earlier arithmetic here (2.3% per pipeline over 14 pipelines) was an upper bound from a payload that is split; these are not.

**Not shown.** One machine (arm64 macOS, bash 5.2.37, Python 3.10.12). The 16,384 B ceiling is this OS's pipe block size; Linux was not measured, and neither this clone nor `upstream/main` has a CI file, so the suite runs only on the operator's machine. The sites are replays: `:4725`'s input is the first case of Test 53 only, and `:388` ran at a small N (96 in the storm; its stream is one 129 B line). The first amplified pass was blind (its reader was not yet waiting; its positive control killed 0 of 600) and is kept, labelled, as `results-amp-first-pass-BLIND.txt`. **The condition that would change the answer:** a producer past its ceiling. **Only `:5533` is near one:** `tr -s` of `starter-kit/HANDOFFS.md` writes 13,633 B in one piece, and its 16,384 B write size is the edge; the seed is 13,723 B, so about 2.7 KB of growth crosses it. **Until S449 nothing capped the seed** (no `.context-budget.json` row, no ratchet gate, no suite assertion); the gate `seed-handoffs-size` does now (below). **A correction to the reading of the table above (S449):** the `tr` row at 16,385 B reads ONE piece 10 of 10, not two (`results-thresholds.txt`). A split just over the edge can hide from a reader, because the second write lands before the reader's read, so 'would write twice from 16,385 B' states `tr`'s write size, not what a reader sees there. `tr-edge-sweep.sh` (`results-tr-edge-sweep.txt`) reads `[16384, rest]` every time from 18,000 B up in its recorded run, but the rows at 17,000 and 18,000 B varied from run to run (18,000 B split 10 of 10, 10 of 10 and 8 of 10 on three runs), so the large sizes (24,000 B and up, where a 16 KiB pipe is full after the first write) are the ones relied on.

**Decided, S449 (the operator's pick at the task picker: 'BL-134: leave the 13, cap the one near its limit (Recommended)').** Option (c) for all fourteen sites: none is converted, and a red whose failing line is one of them is rerun once through the tool's own launcher and recorded. For `:5533` the hedge S448 named is taken as a gate and not as a conversion: `seed-handoffs-size` in `.quality-gates.json` (max 16,384 B, `wc -c < starter-kit/HANDOFFS.md`, the same digits-only extract as the plan-size gates; 26 gates), so the condition the measurement named, a producer past its ceiling, is held instead of the line. It reads 13,723 B, 2,661 B under; a raise is a loosening (plan-mode approval). The proof is `ceiling-gate-proof.py`, run RED before the gate existed (`results-ceiling-gate-red.txt`, `2d10cfda`) and GREEN after (`results-ceiling-gate.txt`, `991e0fb4`): pass at the real seed and at exactly 16,384 B, fail at 16,385 B and 20,000 B, unmeasured when the file is absent, and `tr -s` over a seed at the ceiling reaching a waiting reader in one read where 32,768 B takes two. **Not decided, not shown:** (b) is not taken and not rejected for good (the ten command sites and four chains stay unconverted, so Test 45's Rule C still does not reach them); Linux is not measured; the ceiling is one machine's `tr` write size.

---

<a id="bl-135"></a>
**BL-135 — Phase 0's read-back of the upstream repository compared counts with a stored baseline and missed four maintainer replies; and two `bin/status` tests of upstream's `bin/tests.sh` flake under load. Found S455, 2026-11-28.**

**What happened (1).** S454's receipt (`next_steps` item 1) gave a baseline "equal to S453's" with #95, #93 and #100 at one comment each and #96 at one, mine. At S455's Phase 0 `gh issue list ... --json comments` and `gh pr list ...` read two on #95, #100 and #96 and #93 CLOSED. The four comments are KJ5HST's, timestamped 2026-11-26T20:19:17Z to 20:19:22Z, about 23 hours before S454's first commit (2026-11-27 19:44Z); S454 therefore either did not run the read-back against live data or compared it with the wrong baseline, and the receipt does not say which. The read-back commands in the receipt print counts and heads; none lists a comment's author or date. What caught it was the receipt's own instruction, "any other count is new: READ it in full".

**What happened (2).** In S455's first full `bash bin/tests.sh` of the #95 branch (machine load 60 to 115) two assertions failed that read correctly by hand: `status: locally modified missing` (Test 6) and `status: no tracked rows` (Test 15), both `echo "$OUT" | grep -q ...` under `set -o pipefail`. Replayed 3000 times, the same pipeline fails 20 times on an archive of `upstream/main` and 29 times on the branch, every failure exit 141 (SIGPIPE): `docs/planning/issue95-pr-evidence/outputs.txt (its last section)`. This fork converted its own such pipelines at BL-133 and BL-134; upstream's `bin/tests.sh` is the maintainer's file.

**Candidate fixes, none built.** (1) A read-back that lists, for each open upstream issue and pull request, the comments newer than the newest receipt's date, with author and time, so that "new" is read and never compared; it would sit beside `pr-composition-evidence/pr5-step2-readback.sh`. (2) Offer him an issue for the two assertions (`grep -q <<<"$OUT"`), his file and his call, and the operator's go-ahead to send it.

**Done when** the read-back prints the dated comment list and a Phase 0 uses it, and the operator has decided what, if anything, to send about the two tests.

**S473, 2026-12-03: a blind spot of (1) fixed.** `bin/upstream-news` (built S469) chose the threads whose timeline and description edits it read with GitHub's `issues?since=`, which that day returned nothing for a window in which #98, #99 and #102 had been updated. It now lists every issue and pull request and chooses itself: each open one, and each closed one updated since (`3fa7c618`; 55 tests; evidence in [`bl135-evidence/`](bl135-evidence/): `since-filter-compare.py`, `upstream-news-before-after-2026-12-03.txt`, `mutate-thread-selection.py`). Not read: an event on a closed thread that leaves its `updated_at` older than the window. (2) is unchanged.

---

---

<a id="bl-136"></a>
**BL-136 — Under the git user setting `log.follow=true`, `bin/sync` refuses an unedited past version of a tracked file as a local modification. Found S474, 2026-12-03, while measuring BL-117's target 2.**

**What happens.** git applies `log.follow` when `git log` is given one path, which is how both tools call it. Under the setting their `--full-history` walk lists no merge commit (416 of 416 (commit, file) merge entries lost over the 24 tracked sources here; the first-parent walk is unchanged), so a version that exists only as the result of a merge counts as nobody's. `bin/sync` stops accepting 34 past versions in 7 files with this fork's tools and 10 in 6 files with upstream `main` (`d50ce290`); for an unedited past `SESSION_RUNNER.md` of that kind it exits 2, and upstream's `bin/status` calls the file "locally modified". Figures and reproduction: [`bl117-target2-equivalence.md`](bl117-target2-equivalence.md) section 4, `bl117-target2-evidence/follow_setting.py`.

**Candidate fix, not built.** `git -c log.follow=false` on the walks of `bin/status` and `bin/sync`; tried on `bin/sync`'s walk, it gave the clean commit list for every tracked source on the fork and on upstream `main`.

**Done when** both tools give the same answer with the setting on as off, a test holds it, and the operator has decided whether the fix goes upstream.

**Fixed on fork `main`, S478 (2026-12-10), `5f2ae332`:** the candidate fix, in `bin/sync` and both walks of `bin/status`; `bin/tests.sh` Test 64. On this repository's history the old tools then lost 35 past versions in 8 files with the setting on; the fixed ones lose 0. Owed: the upstream decision.

**Other single-path walks, measured S478, not changed.** `git log -1 --format=%H -- CHANGELOG.md` (the trim tool's `check_P1`, the dashboard, Phase 0 in `SESSION_RUNNER.md`) returns an older commit when the ledger's newest change is a merge, so each would over-report unrecorded commits (a fixture: 1 against 0; this repository answers alike today). `context_budget.py`'s `_behind` walk reads 52 commits of `SESSION_RUNNER.md` instead of 61, and 20 of itself instead of 11. The newest-add walks (`archive_events`, the dashboard) lose an event (S477). All of these change a message or a refusal; none changes which files are written. Walks given two paths, such as the ratchet's gate history, answer alike.
