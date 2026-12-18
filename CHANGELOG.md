# Changelog — Authoritative Action Ledger

The cumulative, append-only record of **actions taken in this repository** — across backlog
items, repository issues, and ad-hoc work. It is the authoritative answer to *"what was done
here, ever?"*, distinct from the release narrative in [`CLAUDE.md` §Versioning](CLAUDE.md#versioning).

This repository dogfoods its own methodology: every session records its actions here at
close-out (`starter-kit/SESSION_RUNNER.md` Phase 3F), and Phase 0 reconciles the ledger against
`git log` and backfills anything a crashed or out-of-band session missed. Taking an action — any
commit, or any non-commit action (release, tag, PR, upstream issue close, access grant, grooming
decision) — and not recording it is failure mode #27. The rules for this file live in
[`FRAMEWORK_APPARATUS.md` §The Action Ledger](FRAMEWORK_APPARATUS.md#the-action-ledger); the reusable
seed, [`starter-kit/CHANGELOG.md`](starter-kit/CHANGELOG.md), points there.

**Source tag — exactly one per entry.** This enumerates every logged action across the live file
and its archives, and proves all three sources landed:

```
cat CHANGELOG.md $(git ls-files 'docs/archive/CHANGELOG-*.md') \
  | grep -cE '^### [0-9]{4}-[0-9]{2}-[0-9]{2} · \[(issue #[0-9]+|BL-[^]]+|ad hoc)\]'
```

It is anchored to the entry heading, and it reads the archives, for two separate reasons. The
unanchored single-file form published here before the v3.6 split returned **78** against 64 actions —
it also matched the three tag definitions just below and eleven in-prose mentions of a tag — and after
the split it would have stopped counting the archived entries at all. It lists the shards with
`git ls-files`, not a bare glob, because zsh aborts a glob that matches nothing; it is the audit in
§The Action Ledger, which counts the same in zsh and bash.

- `[issue #<N>]` — a repository issue. Issues live in `KJ5HST/methodology`; the fork
  `rmsharp/methodology` has Issues disabled, so entries — authored from either side — cite an
  **absolute URL**, never a bare `#<N>`, and resolve identically from both.
- `[BL-<id>]` — a backlog item, removed from the backlog in the same commit. That backlog is
  [`docs/planning/BACKLOG.md`](https://github.com/rmsharp/methodology/blob/main/docs/planning/BACKLOG.md)
  on fork `main` only — **upstream has no `docs/planning/BACKLOG.md`** — so a `[BL-<id>]` entry
  records work whose origin lives in the fork.
- `[ad hoc]` — work with no backlog or issue origin: releases, tag/branch ops, PR opens, upstream
  issue closes, access grants, and decline/wontfix/grooming decisions.

**Claims.** A session's claim commit carries an *(in progress)* entry here, and its close-out adds its
own (§The Action Ledger, *Lifecycle*). This repo keeps no `SESSION_NOTES.md`, so the Phase 1B crash
breadcrumb is the claim's `status: pending` receipt in [`HANDOFFS.md`](HANDOFFS.md). The pre-commit hook
exempts no claim: one that stages no entry is refused like any other commit.

**Boundary vs. `CLAUDE.md` §Versioning — so the two ledgers cannot diverge.** §Versioning owns
*released-version semantics* (one narrated entry per shipped version); `README.md` §What's New is
its public restatement. This ledger is the *per-action operational timeline*, including
non-release work (housekeeping, doc-only PRs, adopter coordination, backlog grooming) that
otherwise has no home but raw `git log`. Where the two overlap — a release — this ledger carries a
**one-line pointer** into §Versioning, never a re-narration (cite, don't restate). §Versioning still
owns that semantics and still answers at the `CLAUDE.md#versioning` anchor every entry below cites;
as of BL-9 L3 its **narrated per-version list** lives one hop further on, in
[`docs/RELEASE_HISTORY.md`](docs/RELEASE_HISTORY.md), so the always-loaded `CLAUDE.md` stays lean.
The boundary itself is unchanged — the pointer moved, not the ownership.

Reverse-chronological, newest on top; prepend-only; grouped into `## YYYY-MM` sections. Prepend
under the topmost `## YYYY-MM`, and when the month changes open a new one above it. Entries stay at
`###`: never demote them beneath the month headings, because `_DATED_ENTRY_RE`
(`starter-kit/methodology_dashboard.py`) and `CHANGELOG_ENTRY_RE` (`bin/model-report`) both key on
exactly that level.

**Everything below the most recent cut is archived, and a cut boundary is POSITIONAL unless the cut
was given a date.** The trimmer's computed cut is positional, not a calendar seam: `2026-08-30`
carries records on *both* sides of it, so a shard's dated filename is in general a **span label, not
a day boundary**; `methodology_trim.py` says so itself (`CUT_STRADDLES_DAY`, design §2.3). **The
newest cut is the other kind** — `--cut 2026-09-17` (S196) took a clean day seam, so that shard's
name *is* a boundary and this file holds 2026-09-18 onward. Read the shard's own front matter, or
the row in the entry that made it, rather than inferring which kind a name is. Every shard is listed in a pointer block below, and **no count is written here** —
the one that was (*"across two shards"*, plus *"this file holds that day forward"*) went stale
eight trims and 24 days ago and was still being read as current at S132. The two earliest spans are
[`docs/archive/CHANGELOG-through-2026-08-01.md`](docs/archive/CHANGELOG-through-2026-08-01.md)
(2026-07-27 → 2026-08-01) and
[`docs/archive/CHANGELOG-through-v3.6.md`](docs/archive/CHANGELOG-through-v3.6.md)
(2026-06-25 → 2026-07-26) — same format, same `## YYYY-MM` grouping, same newest-on-top order, frozen
at write. **The sections are the calendar; the file boundary is not.** The v3.6 shard was cut at a
release frontier, a cut nothing can ever be written back into. The 2026-08-01 shard was cut at a
**day**, because no release had shipped since v3.6 and the next calendar seam was measured and bought
5 entries; that shard's own front matter labels the departure and says when to prefer a release
again. Archiving is safe by construction: the FM #27 pre-commit gate matches the literal staged path
`CHANGELOG.md`, Phase 0 reconcile is frontier-based (`git log -1 --format=%H -- CHANGELOG.md`), the
dashboard's `_find_action_ledger` resolves the root file only, and `_find_changelog` scans only
`(<root>, <root>/docs)` — so no shard in `docs/archive/` can shadow this file by sort order.

**`bin/model-report` used to be the one consumer that lost coverage here. Since S133 (2026-08-31)
it does not.** Its Sources 1 and 2 now read the live ledger **plus every `docs/archive/` shard** by
default, so a split no longer shrinks what it sees. `bin/model-report --changelog <shard>` still
narrows to one file — an **explicit path means exactly that file** and discovers nothing.

**No population figure is written here, deliberately.** A first draft of this paragraph published
*"247 entries across 11 files (live 9 + archived 238)"* in the present tense. It was **already
false when committed**: 247/live-9 was the tree *before* the fix, and the fix commit and this one
each add an entry carrying a `**Model:**` bullet, so the tool reported **249/live-11** at the
moment the sentence was written. An always-read file, a number that rots on the next commit —
the exact defect the rest of this paragraph is about, reintroduced by the session fixing it. **Run
the tool, or the command below.**

**Two claims that stood in this paragraph were stale, and both are recorded rather than quietly
deleted.** It said Source 1 *"matches only the seed's list form `- **Model:**`"* and *"cannot parse"*
this file's bare form, and that a bare run *"reports an empty Source 1"*. Both were true when written
(`020ba3f0`, 2026-08-02) and **false from 2026-08-11**, when `b434183` fixed **BL-20** by widening
`CHANGELOG_MODEL_RE` to accept either dialect. It stood false for **20 days**, during which
**61 receipts** were written (`cat HANDOFFS.md docs/archive/HANDOFFS-*.md | grep -cE '^date: 2026-08-(1[1-9]|2[0-9]|3[01])'`).
The 2026-08-31 entry below says *"roughly ten sessions"* — a guess, stated as a fact, wrong by
6x, in the very entry that criticises an unchecked sentence. It stands there (this ledger is
append-only) and is corrected here and in the entry that follows it. Measured, not recalled. Its cited `bin/model-report:51` had drifted too. **BL-20's residual option
(3) remains open**; only the parser defect closed. The form itself did drift at `1298af7`
(2026-08-02) and has held unbroken since. Count both dialects, never one — a single literal is a
sample, not a population, and the command below is the independent check on the tool's own number
(it counts *lines*, where the tool counts *entries carrying* a bullet; `bin/tests.sh` Test 40 votes
the two against each other rather than merely computing them):

```sh
grep -cE '^-?[[:space:]]*\*\*Model:\*\*' CHANGELOG.md docs/archive/CHANGELOG-*.md
```

**When to archive — the operator's decision, not a rate.** Archiving is optional (§The Action Ledger,
*Archiving is optional*), and `methodology_trim.py --file CHANGELOG.md --check` is the only statement of a
trigger. **The operator decided on 2026-09-14 not to trim this file at that trigger** (`3745748`) and
reaffirmed it at S177 (2026-09-16); **that decision ran to its stated end on 2026-09-19 (S196), and the trim
it deferred was taken** (`0dfca7e`, the entry below). It held until the file came within less than one
session's writing of the 262,144 B hard read refusal (`READ_REFUSE_BYTES`) — 6,284 B at that session's
Phase 0 — and the trim was raised there rather than after the refusal. **What it leaves behind is the same
rule, not a rate:** `--check` firing is not by itself a reason to trim, and a trim is raised with the
operator as this file approaches the refusal — never later than it, since past that line a default read
returns no content at all. Nothing reads this file
whole: Phase 0 takes its frontier from `git log`, close-out prepends under the topmost month, and a
lookup greps; past the refusal, read the top with an offset and a limit. The rate rule that stood here
(archive below 15 entries of headroom to a 2,000-line `READ_CAP_LINES` proxy) went with the seed's
two-cap rule at BL-57's P2; `git show cba2166:CHANGELOG.md` recovers it, with the 2,090-line overrun it
recorded.

**Reconcile-on-read entries below — the compact form, and the method stated once.** Each
`[ad hoc] Reconcile-on-read` entry records one Phase 0 discharge of BL-14's shipped half
(`starter-kit/SESSION_RUNNER.md:39`/`:42`): the predecessor session's `HANDOFFS.md` receipt shipped
with `commit: pending`, and the very next session named the real sha, always before its own Phase 1B
claim unless the entry says otherwise. **The derivation method is identical in every entry below and
is stated here, once, not per entry:** the target sha is the first commit — walking
`git log --all --full-history -- HANDOFFS.md` (all refs), read with `bin/check-handoff`'s own
`extract_blocks`/`parse_block` — whose named session's block reads `status: complete`; the claim stub
is the analogous first commit reading `status: pending`; the two are always distinct commits (S29's
gotcha 3, true in every case below); `git rev-list --count --no-merges <target-sha>..HEAD`, taken at
the time of reconcile, is `0` unless an entry says otherwise (no ghost session, no backfill owed).
**Precedents are not restated per entry** — in this prepend-ordered file, every Reconcile-on-read
heading *below* a given entry already is that entry's precedent list; nothing is lost by not
repeating it. The ordinal is reproducible, not incremented on faith:

```sh
grep -cE '^### [0-9]{4}-[0-9]{2}-[0-9]{2} · \[ad hoc\] Reconcile-on-read' CHANGELOG.md docs/archive/CHANGELOG-*.md
```

counts every discharge below plus the one bulk repair; subtract the repair to get the discharge
ordinal. **Each entry below states only what the method above cannot supply:** the two shas, whether
the order was taken before or after the discharging session's own claim, and any adjudication or
measurement unique to that reconcile (a two-answer derivation, a frontier disagreement, a G2/SRF
reading). Nothing quantitative recurs on purpose — the `HANDOFFS.md` SRF/byte-size series that runs
through several entries is the same kind of point-in-time reading the paragraph above already asks
you to re-run, never recall. **This is the norm new entries must stay inside** — `bin/tests.sh`
Test 29 fails a new discharge entry whose body exceeds a fixed line budget, so this cannot silently
erode back into prose the way it did before this compaction. The before/after figures for that
compaction are recorded in the action ledger entry below that performed it, not restated here.

**Archived 10 record(s), 2026-08-02 → 2026-08-02** into [`docs/archive/CHANGELOG-through-2026-08-02.md`](docs/archive/CHANGELOG-through-2026-08-02.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-02.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-02.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.1.1.

**Archived 70 record(s), 2026-08-03 → 2026-08-09** into [`docs/archive/CHANGELOG-through-2026-08-09.md`](docs/archive/CHANGELOG-through-2026-08-09.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-09.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-09.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.1.1.

**Archived 68 record(s), 2026-08-02 → 2026-08-11** into [`docs/archive/CHANGELOG-through-2026-08-11.md`](docs/archive/CHANGELOG-through-2026-08-11.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-11.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-11.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.1.3.

**Archived 28 record(s), 2026-08-12 → 2026-08-15** into [`docs/archive/CHANGELOG-through-2026-08-15.md`](docs/archive/CHANGELOG-through-2026-08-15.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-15.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-15.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.2.0.

**Archived 26 record(s), 2026-08-15 → 2026-08-17** into [`docs/archive/CHANGELOG-through-2026-08-17.md`](docs/archive/CHANGELOG-through-2026-08-17.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-17.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-17.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.3.0.

**Archived 23 record(s), 2026-08-18 → 2026-08-24** into [`docs/archive/CHANGELOG-through-2026-08-24.md`](docs/archive/CHANGELOG-through-2026-08-24.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-24.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-24.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.3.0.

**Archived 12 record(s), 2026-08-25 → 2026-08-25** into [`docs/archive/CHANGELOG-through-2026-08-25.md`](docs/archive/CHANGELOG-through-2026-08-25.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-25.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-25.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.3.0.

**Archived 58 record(s), 2026-08-26 → 2026-08-30** into [`docs/archive/CHANGELOG-through-2026-08-30.md`](docs/archive/CHANGELOG-through-2026-08-30.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-08-30.md.verify.sh`](docs/archive/CHANGELOG-through-2026-08-30.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 54 record(s), 2026-08-12 → 2026-09-02** into [`docs/archive/CHANGELOG-through-2026-09-02.md`](docs/archive/CHANGELOG-through-2026-09-02.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-02.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-02.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 65 record(s), 2026-09-02 → 2026-09-14** into [`docs/archive/CHANGELOG-through-2026-09-14.md`](docs/archive/CHANGELOG-through-2026-09-14.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-14.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-14.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 104 record(s), 2026-09-14 → 2026-09-16** into [`docs/archive/CHANGELOG-through-2026-09-16.md`](docs/archive/CHANGELOG-through-2026-09-16.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-16.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-16.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 126 record(s), 2026-09-16 → 2026-09-17** into [`docs/archive/CHANGELOG-through-2026-09-17.md`](docs/archive/CHANGELOG-through-2026-09-17.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-17.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-17.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 79 record(s), 2026-09-18 → 2026-09-19** into [`docs/archive/CHANGELOG-through-2026-09-19.md`](docs/archive/CHANGELOG-through-2026-09-19.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-19.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-19.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 54 record(s), 2026-09-20 → 2026-09-20** into [`docs/archive/CHANGELOG-through-2026-09-20.md`](docs/archive/CHANGELOG-through-2026-09-20.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-20.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-20.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 48 record(s), 2026-09-20 → 2026-09-21** into [`docs/archive/CHANGELOG-through-2026-09-21.md`](docs/archive/CHANGELOG-through-2026-09-21.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-21.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-21.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 85 record(s), 2026-09-21 → 2026-09-22** into [`docs/archive/CHANGELOG-through-2026-09-22.md`](docs/archive/CHANGELOG-through-2026-09-22.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-22.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-22.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 89 record(s), 2026-09-26 → 2026-09-30** into [`docs/archive/CHANGELOG-through-2026-09-30.md`](docs/archive/CHANGELOG-through-2026-09-30.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-09-30.md.verify.sh`](docs/archive/CHANGELOG-through-2026-09-30.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.5.0.

**Archived 336 record(s), 2026-08-10 → 2026-10-04** into [`docs/archive/CHANGELOG-through-2026-10-04.md`](docs/archive/CHANGELOG-through-2026-10-04.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-04.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-04.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.7.0.

**Archived 132 record(s), 2026-10-05 → 2026-10-06** into [`docs/archive/CHANGELOG-through-2026-10-06.md`](docs/archive/CHANGELOG-through-2026-10-06.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-06.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-06.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.0.

**Archived 66 record(s), 2026-10-07 → 2026-10-07** into [`docs/archive/CHANGELOG-through-2026-10-07.md`](docs/archive/CHANGELOG-through-2026-10-07.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-07.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-07.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.0.

**Archived 88 record(s), 2026-10-07 → 2026-10-08** into [`docs/archive/CHANGELOG-through-2026-10-08.md`](docs/archive/CHANGELOG-through-2026-10-08.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-08.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-08.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.0.

**Archived 101 record(s), 2026-10-08 → 2026-10-11** into [`docs/archive/CHANGELOG-through-2026-10-11.md`](docs/archive/CHANGELOG-through-2026-10-11.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-11.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-11.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.0.

**Archived 167 record(s), 2026-10-12 → 2026-10-14** into [`docs/archive/CHANGELOG-through-2026-10-14.md`](docs/archive/CHANGELOG-through-2026-10-14.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-14.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-14.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.0.

**Archived 126 record(s), 2026-10-14 → 2026-10-15** into [`docs/archive/CHANGELOG-through-2026-10-15.md`](docs/archive/CHANGELOG-through-2026-10-15.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-15.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-15.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.0.

**Archived 89 record(s), 2026-10-16 → 2026-10-19** into [`docs/archive/CHANGELOG-through-2026-10-19.md`](docs/archive/CHANGELOG-through-2026-10-19.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-19.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-19.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 110 record(s), 2026-10-19 → 2026-10-20** into [`docs/archive/CHANGELOG-through-2026-10-20.md`](docs/archive/CHANGELOG-through-2026-10-20.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-20.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-20.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 101 record(s), 2026-10-20 → 2026-10-23** into [`docs/archive/CHANGELOG-through-2026-10-23.md`](docs/archive/CHANGELOG-through-2026-10-23.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-23.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-23.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 76 record(s), 2026-10-23 → 2026-10-27** into [`docs/archive/CHANGELOG-through-2026-10-27.md`](docs/archive/CHANGELOG-through-2026-10-27.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-27.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-27.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 63 record(s), 2026-10-27 → 2026-10-28** into [`docs/archive/CHANGELOG-through-2026-10-28.md`](docs/archive/CHANGELOG-through-2026-10-28.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-28.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-28.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 90 record(s), 2026-10-28 → 2026-10-30** into [`docs/archive/CHANGELOG-through-2026-10-30.md`](docs/archive/CHANGELOG-through-2026-10-30.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-10-30.md.verify.sh`](docs/archive/CHANGELOG-through-2026-10-30.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 75 record(s), 2026-10-30 → 2026-11-03** into [`docs/archive/CHANGELOG-through-2026-11-03.md`](docs/archive/CHANGELOG-through-2026-11-03.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-11-03.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-03.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 57 record(s), 2026-11-03 → 2026-11-06** into [`docs/archive/CHANGELOG-through-2026-11-06.md`](docs/archive/CHANGELOG-through-2026-11-06.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-11-06.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-06.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 70 record(s), 2026-11-06 → 2026-11-11** into [`docs/archive/CHANGELOG-through-2026-11-11.md`](docs/archive/CHANGELOG-through-2026-11-11.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-11-11.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-11.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 64 record(s), 2026-11-11 → 2026-11-14** into [`docs/archive/CHANGELOG-through-2026-11-14.md`](docs/archive/CHANGELOG-through-2026-11-14.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-11-14.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-14.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 90 record(s), 2026-11-14 → 2026-11-28** into [`docs/archive/CHANGELOG-through-2026-11-28.md`](docs/archive/CHANGELOG-through-2026-11-28.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-11-28.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-28.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.8.1.

**Archived 96 record(s), 2026-10-03 → 2026-12-02** into [`docs/archive/CHANGELOG-through-2026-12-02.md`](docs/archive/CHANGELOG-through-2026-12-02.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-12-02.md.verify.sh`](docs/archive/CHANGELOG-through-2026-12-02.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.10.0.

**Archived 110 record(s), 2026-10-20 → 2026-12-13** into [`docs/archive/CHANGELOG-through-2026-12-13.md`](docs/archive/CHANGELOG-through-2026-12-13.md) — same format, same order, frozen.
Losslessness is proved by [`docs/archive/CHANGELOG-through-2026-12-13.md.verify.sh`](docs/archive/CHANGELOG-through-2026-12-13.md.verify.sh), which re-derives L1/L2/L3 from git; run it rather
than trusting this sentence. Written by `methodology_trim.py` v1.12.0.

---

## 2026-09

## 2026-11

## 2026-12

### 2026-12-17 · [ad hoc] S489 evidence, outputs 2 of 2 -- the 12 adopter projects' dry run against the apply (rows and tables, with and without the tool's own checks)

`s489-adopters-rows-skip-checks.json` and `-table-skip-checks.txt` (all 12 projects, `--skip-checks`), `s489-adopters-rows-with-checks.json` and `-table-with-checks.txt` (the five that had header links, the tool's before-and-after checks on: all exit 0) in `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`, written by `s489-adopters-dry-run-vs-apply.py` from `--no-local` clones of each project's committed HEAD; nothing in a real tree was written. The rows hold file names and link targets only.

### 2026-12-17 · [ad hoc] S489 evidence, outputs 1 of 2 -- the two whole-ratchet runs on `f1fa1d23` (older and standard interpreter sets) and their done-files

`s489-gate-run-older-f1fa1d23.txt` (macOS's own tools, 18/18, 03:37:27Z to 04:05:51Z) and `s489-gate-run-standard-f1fa1d23.txt` (18/18, 04:06:05Z to 04:29:20Z) in `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`, each with its `.done.txt` (exit 0, end time, 0 changed paths in the clone). Written by `run_ratchet.sh` from the same directory; the ANSI colour codes are left in, as in the S485 files.

### 2026-12-17 · [ad hoc] S489 pull request 99's three owed pieces BUILT on the local branch `feat/methodology-directory` (`f1fa1d23`, four commits on `a90490cc`); 18/18 gates under both interpreter sets; nothing pushed, posted or sent to `KJ5HST/methodology`

The description of #99 promises three things its branch lacked; S485's receipt had written them as "owed after his answer", which nobody imposed (the operator's only hold was on the reply text and ended when it was posted; only the rename floor's value depends on the maintainer). Built on the LOCAL branch in a scratch worktree, each test red first: `dda5cdf7` `bin/migrate-layout` re-aims the links in a ledger's header (`CHANGELOG.md`, `HANDOFFS.md`, before the first record, outside fences) at the files' new place (14 tests: 12 of the first 13 red, the 14th by mutation); `51451fa3` the dry run rehearses the commit in a `--shared` clone and names every move below `RENAME_FLOOR` (90), one `weak_moves` for the dry run, the apply and the message (8 tests, all red); `baf09f25` `migrate-layout-unit-tests` 282 to 304; `f1fa1d23` the one ledger entry for the whole pull request, last. 46 commits, 50 files, +19,362 / -1,108; a merge into `upstream/main` `85b8d403` exits 0.

**Whole ratchet on `f1fa1d23`, serial, `--no-local` clone: 18/18, 0 unmeasured under macOS's own bash 3.2.57 / Python 3.9.6 / Apple git 2.54.0 (28.4 min) and under bash 5.2.37 / Python 3.12.15 (23.2 min), both results `860148a40c7d`.** On the 12 real adopter projects (`s489-adopters-dry-run-vs-apply.py`) the dry run and the apply agree on all 7 plans (5 had nothing to do), none warned, none rolled back, and the header links the dry run listed (4, 0, 8, 2, 0, 8, 7 = 29: 5 to `FRAMEWORK_APPARATUS.md`, 24 to `docs/archive/` shards) equal the ledger lines the applied commit changed; with the tool's own checks on, the five that had links applied with exit 0. Decisions that are his or the maintainer's to flip, and the 11 statements in the live description the new head would make false, are in `pr99-maintainer-comment-2026-12-12-evidence/s489-record.md`. **Not done, each his go-ahead:** the push (lease pinned to `a90490cc`, read from `origin`), the description refresh, a comment; the floor (50% or 90%) is still the maintainer's.

### 2026-12-17 · [ad hoc] S489 claim (in progress) -- #99's three owed pieces, local branch only: the ledger-header link rewrite, the dry-run warning for the rename floor, the one ledger entry last; nothing sent to `KJ5HST/methodology`

Claimed after a Phase 0 report and two rounds at the picker. Phase 0 (read 2026-12-17T21:00Z to 21:40Z): 0 undocumented commits, 0 merges, no pending receipt, `check-ledger` and `check-handoff` exit 0; `bin/upstream-news --since 2026-12-17T22:11:00Z` read 3 threads and found 0 events by anyone but the operator; `upstream/main` still `85b8d403`; #99 still `a90490cc`, CLEAN, MERGEABLE, 2 comments (his 2026-12-12, ours 2026-12-15), 0 reviews, 0 checks, the only open PR; `git merge-tree` of its head with `upstream/main` exits 0. His first answer to the picker was a question (is #99 ready to merge as it stands): it is mergeable but lacks three things its description promises. His second asked why they were not done: the records show S485's plan wrote "owed after his answer on the floor", repeated by S486 to S488; nothing from him or the operator says to wait, and only the floor's constant depends on his answer. He then chose to build them locally (the recommended option). The fork's push was answered "nothing": no push. `HANDOFFS.md` was trimmed 5 to 3 receipts and folded before this claim (the two entries below).

### 2026-12-17 · [ad hoc] S489 fold the `HANDOFFS.md` pointer block into the archive index

Followed the trim entry below, in its own commit as the front matter's note requires (inside the
trim commit the shipped `.verify.sh` fails L2). Deleted the 4-line pointer block the trimmer left in
[`HANDOFFS.md`](HANDOFFS.md) (61,279 B → 39,139 B at the trim, 38,682 B after the fold) and added one row
to [`docs/HANDOFFS_ARCHIVE_INDEX.md`](docs/HANDOFFS_ARCHIVE_INDEX.md): 2 records, 2026-12-13 → 2026-12-13,
`HANDOFFS-through-2026-12-13-2.md`, trimmer v1.12.0. `HANDOFFS.md` now holds three receipts (S488, S487, S486).

### 2026-12-17 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-13-2.md` (2 record(s), 61,279 B → 39,139 B)

**Written by:** `methodology_trim.py` v1.12.0 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-12-13 → 2026-12-13) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-13-2.md`](docs/archive/HANDOFFS-through-2026-12-13-2.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-13-2.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-13-2.md.verify.sh)
rather than trusting a digest printed here. Live file 61,279 B → 39,139 B (−36.1%).

### 2026-12-17 · [ad hoc] S488 close-out (final) -- BL-117 target 4 is planned and measured on a scratch-clone prototype; the build is the operator's call; nothing sent upstream

Receipt written (`HANDOFFS.md`, S488, status complete, self 8, predecessor 9). Deliverable: `docs/planning/bl117-target4-plan.md` (commit `b4e22069`) with its evidence directory (`0e7d0c00`, `fa80da81`, `041b6e31`, `ce021644`) and the BL-117 row and detail (`ce021644`; `BACKLOG.md` 53,931 B to 53,914 B). The plan: Test 18 of `bin/tests.sh` prints each of nine suites' test count and the nine count gates read it from the `bash bin/tests.sh` run the ratchet already shares between `tests-sh-passed` and `tests-sh-failed`, so each suite runs once per gate run; no existing `pass` line moves (floor 726 holds), no gate is added or removed, no distributed file changes. Measured on a prototype in two scratch clones: the second run costs 329 s (30.8% of the run); the whole 27-gate run read 1,069 s unpatched and 740 s patched, 27 of 27 gates with the same value and status and the same results hash `4b535e3db801`; the three controls read as before. The prototype is not in the repository (`make_proto.py` and `prototype.patch` regenerate it). Phase 1, the build, is NOT started: the operator decides whether it is next, the order against target 3, and that no upstream send is made. **Final gate run** in a clean `--no-local` clone of `ce021644` (hooks set, commit-graph written): quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results b93a7f1ba939 · manifest 457d991d4d1b, 17 min 55 s, exit 0; against the run on `f748fee0` exactly one gate moved, `backlog-size` 53,931 to 53,914, which is why the results hash differs from `4b535e3db801`. The local `.quality-gates-results.json` (gitignored) was replaced with that run's file. Memory updated outside the repository (`project_bl117_performance_profile_s470.md` and its index line). No Learning row was appended to `docs/FORK_LEARNINGS.md`, so no retirement is owed: the lesson (re-measure a profile figure at plan time; a count gate cannot read colour) is recorded in the plan and the memory note. Nothing was pushed, opened, commented or tagged; the fork's local commits are 12 ahead of `origin/main` `bd3d1ef1`, none with a `#N` in its message. Slips, stated in the receipt: 24 new files written before the first commit (every commit held 5 files or fewer); a helper's wrong path left one stray `CHANGELOG.md` prepend, restored after its diff was checked; no independent cold read of the plan.

### 2026-12-17 · [BL-117] S488 BL-117 row and detail -- target 4 PLANNED (BACKLOG.md 53,931 B to 53,914 B)

`docs/planning/BACKLOG.md` row BL-117 gains the rider **S488: target 4 PLANNED** with a link to the plan, and loses the parenthesis that retold why the row was raised (the detail keeps it), so the file shrinks 17 B (86 B of headroom under its 54,000 B gate). `BACKLOG-DETAIL.md` gains one paragraph at the end of BL-117's section (the numbers, the design, what is and is not decided). The prototype's results file (27/27, results `4b535e3db801`, manifest `6167e2470c50`) is added to the evidence. Checked after the edit: `backlog-detail-proof`, `backlog-anchors` and `backlog-completed-proof` all read OK.

### 2026-12-17 · [BL-117] S488 target 4 evidence, outputs 4 of 4 -- inventory-output.txt, suite-times-unpatched.txt, suite-times-prototype.txt, results-unpatched.json

Evidence for `docs/planning/bl117-target4-plan.md`: the inventory's saved output, Test 18's ten commands timed one at a time on each clone (the nine suites 329.4 s unpatched, 328.7 s prototype; Test 18 itself 332.8 s and 329.9 s), and the unpatched whole run's results file (27/27, results `4b535e3db801`, manifest `457d991d4d1b`). The prototype's results file follows with the backlog row. Four files plus this ledger file.

### 2026-12-17 · [BL-117] S488 target 4 evidence, scripts 3 of 4 -- shim_count.sh, compare_results.py, precommit_compare.py, inventory.sh

Evidence for `docs/planning/bl117-target4-plan.md`: the invocation-counting shim Phase 1 will use (tried on a two-gate manifest: 2 starts before, 1 after), the gate-by-gate comparison of two results files, the ratchet's own `compare()` on the prototype's manifest change (0 refusals, 18 warnings), and the inventory greps. Four files plus this ledger file; nothing in the tooling changed.

### 2026-12-17 · [BL-117] S488 target 4 evidence, scripts 2 of 4 -- setup_clones.sh, run_all.sh, time_suites.py, controls.py

Evidence for `docs/planning/bl117-target4-plan.md`, in `docs/planning/bl117-target4-plan-evidence/`: the scripts that build the two scratch clones, run the serial measurement with hard limits and a done-file, time Test 18's ten commands, and run the three controls. Four files plus this ledger file (the five-file cap); nothing in the tooling changed.

### 2026-12-17 · [BL-117] S488 target 4 plan written -- run the nine suites once; measured on a scratch-clone prototype; nothing built in the repository, nothing sent to KJ5HST/methodology

Deliverable: `docs/planning/bl117-target4-plan.md`, the plan for BL-117 target 4 (the nine unit-test suites that run once inside `bin/tests.sh` Test 18 and once more as gates). The design: Test 18 prints each suite's count (`  suite-count: <gate> <N>`) and the nine count gates take `bash bin/tests.sh` as their command and read that line, so the ratchet's per-run memo runs each suite once; no existing `pass` line moves, the floor 726 holds, no gate is added or removed, no distributed file changes. **Measured on a prototype in two scratch clones of `f748fee0`:** the second run costs 329 s (30.8% of the run, up from 18.8% since the lazy walk shortened the rest); the whole 27-gate run read 1,069 s unpatched and 740 s with the change, 27 of 27 gates with the same value and status and the same results hash `4b535e3db801`; three controls (a failing suite, a missing count line, a crash) read as before. The prototype lives only in the scratch clones. This commit: the plan, `make_proto.py`, `prototype.patch` and `saved-outputs.txt`; the other evidence files follow in the next three commits (the five-file cap). Phase 1 (build, one session) is NOT started; the three decisions are his (plan section 6).

### 2026-12-17 · [ad hoc] S488 claim (in progress) -- BL-117 target 4: plan how to stop running nine test suites twice in the 27-gate run; plan only, no code; nothing sent to `KJ5HST/methodology`

Claimed after a Phase 0 report and the operator's choice at the picker (the first option, recommended). Phase 0 (read 2026-12-17T21:07Z): 0 undocumented commits, 0 merges, no pending receipt, `check-ledger` and `check-handoff` exit 0; `HANDOFFS.md` held 4 receipts (not above 4, so no trim); `bin/upstream-news --since 2026-12-17T16:37:00Z` read 3 threads and found 0 events by anyone but the operator; `upstream/main` still `85b8d403`; #99 still `a90490cc`, CLEAN, 2 comments (his 2026-12-12, ours 2026-12-15), 0 reviews, the only open PR; open issues #97 and #100 unchanged; fork `main` 5 commits ahead of `origin/main` `bd3d1ef1`, none of their messages holds a `#N`, not pushed. The local `.quality-gates-results.json` is stale (head `2755366d`); S487's citation (27/27, results `4b535e3db801`) is backed by the saved output `docs/planning/issue97-port-evidence/fork-ratchet-on-8bca1734.txt`. Dashboard 72/100, 0 high-or-above risks. The deliverable is the plan for target 4 of `docs/planning/bl117-performance-profile.md` section 4 (351 s, 18.8% of the S470 run); building it is a separate session.

### 2026-12-17 · [ad hoc] S487 close-out (final) -- the issue-97 port is built and vetted on a local branch from `upstream/main`; it interacts with pull request 99, so the sequence is the operator's call; nothing sent upstream

Receipt written (`HANDOFFS.md`, S487, status complete, self 8, predecessor 8). Deliverable: branch `fix/trim-proof-newest-add-issue97`, one commit `37238caa` on `upstream/main` `85b8d403`, trimmer 1.9.1, 14 new tests (11 red on upstream's 1.9.0), whole upstream ratchet 12/12, whole fork ratchet 27/27 on `8bca1734` (same tree as the evidence commit `f25c48eb`), results `4b535e3db801`. **Open decision (his, next Phase 0 picker):** hold the branch until #99 is decided and rebase it (1.10.1, floor 334, refresh the frozen proof-template fixture #99 adds), or open it now and let #99 carry the refresh; the pull request body is deliberately not drafted. **Not done, each his go-ahead:** push of the fork's five local commits, push of the branch, the PR, any comment. **3C:** no fork-learnings row appended, so no retirement owed (nearest rows #31, #41, #43; the lesson, that `git merge-tree` reads text and cannot see a test that freezes a copy of the merged artifact, went to memory). **Ledger:** `HANDOFFS.md` holds four receipts (S487, S486, S485, S484), 50 KB of 65,536 B; S488 does not trim, S489 does. `CHANGELOG.md` about 115 KB, no trim. No backlog row exists for the port, so `BACKLOG.md` is untouched (53,931 of 54,000 B).

### 2026-12-17 · [ad hoc] S487 issue-97 port built on a local branch from `upstream/main`, tests red first, whole upstream ratchet 12/12; nothing pushed, opened or sent

Branch `fix/trim-proof-newest-add-issue97`, one commit `37238caa` on `upstream/main` `85b8d403` (trimmer 1.9.0 to 1.9.1; `starter-kit/methodology_trim.py`, `tools/test_methodology_trim.py`, `.quality-gates.json`, `CHANGELOG.md`; 410 added lines, 0 hits for fork codes or session numbers, scanner positive control 1). **It is not `9c335f03` cherry-picked:** that commit renames a fixture and edits tests that exist only on the fork (the fork's `tools/fixtures/trim-verify-template-1.8.2.sh`, the layout tests), so it conflicted in three files; the trimmer hunks were taken by hand (only the version comment conflicted), the test hunks 1 to 5 of 8 applied (hunks 6 to 8 are the layout tests, left out), and the ledger entry was rewritten for upstream. **Results:** the 14 new tests read 11 red against upstream's own 1.9.0 trimmer, 14 green on 1.9.1; the whole test file 294 tests OK (2 skipped, both upstream's own fixture skips), floor 280 to 294; the issue's own repro script exits 0 under 1.9.0 after delete and restore and 1 under 1.9.1, naming the missing record; the issue's first suggestion, the oldest add, was run as a variant of the walk and reads exit 0 (a false OK) in the revert-and-trim-again case; `quality_ratchet.py --run` in a `--no-local` clone of the branch: 12/12 pass, results `1a98a299a2fc`. **Interaction with PR #99, measured, not guessed:** `git merge-tree` against #99's head `a90490cc` reports two textual conflicts, both mechanical (the version comment, 1.10.0 on #99 so this becomes 1.10.1, and the floor, 320 plus 14 is 334); the proof-template hunks merge clean; but a trial merge's trimmer tests read 334 tests with ONE failure, `test_the_proof_template_differs_from_1_9_0_in_its_parameter_lines_only`, which #99 adds and which compares the live proof template with a frozen copy (`tools/fixtures/trim-verify-template-1.9.0.sh`): any change to the template trips it, so whichever of the two lands second must refresh that fixture. Evidence: `docs/planning/issue97-port-evidence/` (red, green, whole-file, repro under both versions, the oldest-add variant, the ratchet output, the trial merge, the patch). The trial worktree was removed; the branch worktree is in the scratchpad and the branch stays in this repository. Nothing was pushed to the fork or to `KJ5HST/methodology`, no pull request was opened, and no comment was posted.

### 2026-12-17 · [ad hoc] S487 claim (in progress) -- upstream issue 97: port the trim-proof fix onto `upstream/main` as its own pull request branch, tests red first, built and shown to the operator; nothing sent to `KJ5HST/methodology`

Claimed after a Phase 0 report and the operator's choice at the picker (option A, the issue-97 port, recommended; the fork commit is `9c335f03`, trimmer 1.9.1, and our reply on #99 promises the port as its own pull request). Phase 0 (read 2026-12-17T16:37Z): 0 undocumented commits, 0 merges, no pending receipt, `check-ledger` and `check-handoff` exit 0; `bin/upstream-news --since 2026-12-16T17:36:00Z` read 3 threads and found 0 events by anyone but the operator; `upstream/main` still `85b8d403` (trimmer 1.9.0 there); #99 still `a90490cc`, CLEAN, 2 comments (his 2026-12-12, ours 2026-12-15), 0 reviews, the only open PR; open issues #97 and #100 unchanged. His first answer at the picker asked for a short benefits text instead; it was answered in the conversation and changed no file. Then, at his two go-aheads, each in its own commit and read back: **(1)** `bd3d1ef1` (S486's close-out) pushed to the fork's `origin/main` (`ff948212..bd3d1ef1`; no `#N` in its message); **(2)** `HANDOFFS.md` trimmed 5 to 3, `ce61bc1d` (58,474 B to 40,552 B, proof L1, L2, L3 OK), and its pointer block folded into `docs/HANDOFFS_ARCHIVE_INDEX.md`, `16127f1f`. `bash bin/tests.sh` after both: 726 passed, 0 failed, 0 skipped. Nothing was sent to `KJ5HST/methodology`; the pull request branch stays local until he says otherwise.

### 2026-12-17 · [ad hoc] S487 fold the `HANDOFFS.md` pointer block into the archive index

Followed the trim entry below, in its own commit as the front matter's note requires (inside the
trim commit the shipped `.verify.sh` fails L2). Deleted the 4-line pointer block the trimmer left in
[`HANDOFFS.md`](HANDOFFS.md) (58,474 B → 40,552 B at the trim, 40,103 B after the fold) and added one row
to [`docs/HANDOFFS_ARCHIVE_INDEX.md`](docs/HANDOFFS_ARCHIVE_INDEX.md): 2 records, 2026-12-12 → 2026-12-13,
`HANDOFFS-through-2026-12-13.md`, trimmer v1.12.0. `HANDOFFS.md` now holds three receipts (S486, S485, S484).

### 2026-12-17 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-13.md` (2 record(s), 58,474 B → 40,552 B)

**Written by:** `methodology_trim.py` v1.12.0 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-12-12 → 2026-12-13) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-13.md`](docs/archive/HANDOFFS-through-2026-12-13.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-13.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-13.md.verify.sh)
rather than trusting a digest printed here. Live file 58,474 B → 40,552 B (−30.6%).

### 2026-12-16 · [ad hoc] S486 close-out (final) -- BL-117 Phase 1 is built, measured and pushed to the fork; nothing sent to `KJ5HST/methodology`; #99 unchanged and waiting on the maintainer

The `HANDOFFS.md` receipt is written whole (`status: complete`, self-score 8, predecessor S485 scored 8). **Actions this session, each its own commit:** `c2f8d9e0` the `CHANGELOG.md` trim (110 of 154 records, 198,249 B to 98,168 B); `f016843c` the claim; `5d756c81` the tools and Test 66; `0117306c` the floor 716 to 726; `ea214842` and `d7407767` the evidence; `ff948212` the plan's status block and the BL-117 row; this commit, the receipt, this entry and `gate-run-ff948212-final-standard.txt`. **Non-commit actions, each at the operator's own yes at a picker:** `bf950c2a` pushed to the fork's `origin/main` at Phase 0 (`0b4b2f0a..bf950c2a`); `ff948212` pushed at close-out (`bf950c2a..ff948212`; no `#N` in any message of either push). **Final whole ratchet** on `ff948212`, `--no-local` clone, hooks set, commit-graph written, serial, stdin closed, standard interpreters: `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 4b535e3db801 · manifest 457d991d4d1b` in 19 min 10 s (the results hash differs from the two runs on `0117306c` because `backlog-size` reads 53,931 B where it read 53,881 B). **Upstream re-read at 2026-12-16T17:35Z:** `bin/upstream-news --since 2026-12-15T01:12:00Z` read 3 threads, 0 events by anyone but the operator; `upstream/main` `85b8d403`; #99 `a90490cc` CLEAN, 2 comments, 0 reviews; issues #97 and #100 unchanged. **3C:** no fork-learnings row appended, so no retirement owed (rows #70, #56 and #97 considered; Test 66 is the enforcement). `HANDOFFS.md` now holds five receipts: the next session trims it (`--cut 3 --write`, own commit, fold apart). This commit is local.

### 2026-12-15 · [ad hoc] S486 docs -- `docs/planning/bl117-target2-plan.md` gains its S486 status block; the BL-117 row in `docs/planning/BACKLOG.md` says Phase 1 is built

Two files plus this entry. The plan's status block states what was built (commits `5d756c81` and `0117306c`), that the test is 66 and not 65, the red count (4 of 10), the 27/27 under both interpreter sets, the 1,320 s to 754 s of the three gates, the 12-adopter comparison (identical output; walks 48 to 44 and 288 to 145) and that Phase 2 is the operator's. The BL-117 row's tail changed from "the build awaits his go-ahead" to "S486: Phase 1 BUILT"; `BACKLOG.md` reads 53,931 B of 54,000 B (69 B left), and both backlog proofs (`BACKLOG-DETAIL.md.verify.sh`, `BACKLOG-COMPLETED.md.verify.sh`), `bin/check-backlog-anchors`, `bin/check-links` and `bin/check-ledger` read OK. BL-117 stays open: its targets 1, 3, 4 and 5 and BL-136's remainder are not done. Nothing sent to `KJ5HST/methodology`.

### 2026-12-15 · [ad hoc] S486 evidence B -- the 27 gates read 27/27 on `0117306c` under both interpreter sets; the three gates take 754 s, not 1,320 s

Three files under `docs/planning/bl117-phase1-evidence/`. **`gate-run-0117306c-standard.txt`** and **`gate-run-0117306c-older.txt`**: `python3 starter-kit/quality_ratchet.py --run` in a `--no-local` clone of `0117306c`, hooks set, commit-graph file written, serial, stdin closed, a 5,400 s limit. Both read `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results b79d72d6d5e3 · manifest 457d991d4d1b` (the same results hash under both), `tests-sh-passed` 726 against a floor of 726, `migrate-layout-unit-tests` 282, `sync-layout-unit-tests` 101. Standard: bash 5.2.37, Python 3.12.15, git 2.56.0, **19 min 9 s**. Older: `PATH=/usr/bin:/bin:/usr/sbin:/sbin`, `/bin/bash` 3.2.57, Python 3.9.6, Apple git 2.54.0, **20 min 54 s**; S478's full gate run took 27 min 45 s at an earlier head and another load, so the two do not rank. **`gate-wall-seconds-new-vs-old.txt`**: the three gates the plan's section 3 counted, standard interpreters, serial, one run per side, `0117306c` against `f016843c` (the tree before the change; its shell suite reads 716 passed, this one 726): `tools/test_sync_layouts.py` 64 s to 15 s, `tools/test_migrate_layout.py` 529 s to 171 s, `bin/tests.sh` 727 s to 568 s; **together 1,320 s to 754 s, 566 s (43%) off**, the plan's prototype read 1,300 s to 739 s. Load averages at the start were 8.0 (new) and 6.3 (old) with other work on the machine; the plan's section 7 puts a gate's run-to-run spread at about 6%, so the 566 s is good to about a tenth. A report and not a gate. Nothing sent to `KJ5HST/methodology`.

### 2026-12-15 · [ad hoc] S486 evidence A -- Test 66 red and green, and the 12-adopter read-only comparison, saved under `docs/planning/bl117-phase1-evidence/`

Three files. `test66-red-on-unchanged-tools.txt` (the tree at `f016843c`, Test 66's final text: 4 of 10 failed, 48 and 24 `git log` walks over a current project, 74 and 49 git calls in all by the two controls) and `test66-green-on-lazy-tools.txt` (10 of 10). `adopters-output.txt`: `docs/planning/bl117-target2-plan-evidence/adopters_compare.py` over the 12 adopter projects, read-only (`bin/status` writes nothing; `bin/sync` ran `--dry-run`), a `git` shim counting each `log` call, a clone of `f016843c` against a clone of `0117306c`: **`bin/status`** printed an identical 388 lines, exit 0 both, and started **48 walks, 44 lazy**; **`bin/sync --dry-run`**, one project at a time, gave an identical output and exit code for **12 of 12** (exit codes 0 for 11, 2 for 1) and started **288 walks, 145 lazy**. The plan's prototype read 42 and 140; the 12 projects have moved since, and a file that differs from canonical needs its history, which is why an adopter's own run gains 8% (`bin/status`) or 50% (`bin/sync`) and the gates 99%. Nothing sent to `KJ5HST/methodology`.

### 2026-12-15 · [ad hoc] S486 floor -- `tests-sh-passed` 716 to 726 for Test 66's ten assertions, set before the run that measures it

Its own commit, as the plan's section 5 asks. A tightening: `quality_ratchet.py --precommit` accepts it. If the measured count is not 726 this commit is wrong and is amended before anything cites it. Nothing sent to `KJ5HST/methodology`.

### 2026-12-15 · [ad hoc] S486 BL-117 Phase 1 built -- `bin/status` and `bin/sync` walk a file's history when something first reads it, Test 66 red first; fork `main` only

`bin/status` (`LazyHistory`, `report()` now stores one per tracked source) and `bin/sync` (`LazyHistoryBlobs`, the entries loop now passes one to `classify_target`) start a file's `git log` walks the first time `file_status` or `classify_target` reads that file's history, which is only for a project file that exists and differs from canonical. `local_history` and `local_history_blobs` are unchanged: the same walks, flags and silent-failure behaviour, 19 lines added to each tool and nothing else. **Test 66** (`bin/tests.sh`, 10 assertions, after Test 65) was written first and read RED on the unchanged tools: 4 of its 10 failed, `bin/status` over a project whose every file is current started **48** `git log` walks and `bin/sync --dry-run` **24** (with one file edited, 48 and 24 again, against 2 and 1 wanted); the other 6 held (the two controls that the shim saw the run's other git calls, 74 and 49 of them, and the three that the output and the verdict row are the same with the shim as without). On the lazy tools it reads 10/10: 0 and 0 walks over a current project, 2 and 1 with one edited file, the edited file still `3 versions behind` and still named for upgrade. The two outputs are `docs/planning/bl117-phase1-evidence/test66-red-on-unchanged-tools.txt` and `test66-green-on-lazy-tools.txt` (each run from a standalone harness holding the suite's own header, the fixture builder and Test 66's text; the text is in `bin/tests.sh` verbatim). The plan numbered this test 65; Test 65 was taken at S482, so it is 66. **Not done yet in this entry:** the floor (its own commit), the whole shell suite, the two unittest suites, the 27 gates in a clean clone under both interpreter sets, and the 12-adopter read-only comparison. Nothing sent to `KJ5HST/methodology`.

### 2026-12-15 · [ad hoc] S486 claim (in progress) -- BL-117 Phase 1: the lazy history walk in `bin/status` and `bin/sync`, Test 66 red first, fork `main` only; nothing pushed, posted or sent past the two actions below

Claimed after a Phase 0 report and the operator's choice at the picker (BL-117 Phase 1, recommended; the plan is `docs/planning/bl117-target2-plan.md` section 5, and he chose Phase 1 as a next task at S480). Phase 0 (read 2026-12-15T21:35Z): 0 undocumented commits, 0 merges past the frontier, no pending receipt, `check-handoff` and `check-ledger` exit 0; `bin/upstream-news --since 2026-12-15T01:12:00Z` read 3 threads and found 0 events by anyone but the operator; `upstream/main` still `85b8d403`; #99 still `a90490cc`, CLEAN, 2 comments (his 2026-12-12, ours 2026-12-15), 0 reviews; open issues #97 and #100 unchanged. Two actions before this claim, each in its own commit: **(1)** at his yes at the picker, `bf950c2a` (S485's final close-out) pushed to the fork's `origin/main` (`0b4b2f0a..bf950c2a`; its message holds no `#N`); nothing went to `KJ5HST/methodology`. **(2)** `CHANGELOG.md` tripped its byte trigger (198,249 B against 196,608 B), so `methodology_trim.py --write` (no `--cut`) archived 110 of 154 records to `docs/archive/CHANGELOG-through-2026-12-13.md` (98,168 B live), shard proof `L1`, `L2`, `L3` OK, commit `c2f8d9e0`; the trimmer left no pointer block in this ledger, so there is nothing to fold. `HANDOFFS.md` held four receipts (47,188 B), under its trigger; this claim makes five, so S487 trims it (`--cut 3 --write`, own commit, fold apart). Workstream: `workstreams/DEVELOPMENT_WORKSTREAM.md`. Deliverable: Phase 1 of the plan, one reversible intent. Not in it: any send to `KJ5HST/methodology`, the Phase 2 upstream decision, the batched walk (Phase 3, not planned), any change to #99's branch.

### 2026-12-15 · [ad hoc] Ledger trim: `CHANGELOG.md` → `docs/archive/CHANGELOG-through-2026-12-13.md` (110 record(s), 198,249 B → 98,168 B)

**Written by:** `methodology_trim.py` v1.12.0 — a tool action, not a session's judgment.
Moved the oldest **110** record(s) (2026-10-20 → 2026-12-13) out of [`CHANGELOG.md`](CHANGELOG.md) into
[`docs/archive/CHANGELOG-through-2026-12-13.md`](docs/archive/CHANGELOG-through-2026-12-13.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/CHANGELOG-through-2026-12-13.md.verify.sh`](docs/archive/CHANGELOG-through-2026-12-13.md.verify.sh)
rather than trusting a digest printed here. Live file 198,249 B → 98,168 B (−50.5%).

### 2026-12-15 · [ad hoc] S485 close-out (final) -- #99 is complete and waiting on the maintainer; whole ratchet on fork `main` 27/27; the receipt rewritten whole; `CHANGELOG.md` will trip its trigger at the next Phase 0

The first close-out (2026-12-13) was written before the description, the reply and the pushes; its receipt had been patched three times and contradicted itself, so S485's receipt in `HANDOFFS.md` is rewritten whole for the final state (12,143 B of the 12,288 B record budget; `bin/check-handoff` OK, four receipts, file 47,157 B). **Whole quality ratchet, fork `main` `0b4b2f0a619d`, standard interpreters, `--no-local` clone, serial, stdin closed: `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 3b0bace4353a · manifest c1534e83a551`**, exit 0, 30 minutes, 0 changed paths in the clone, the same hashes as the run on `87e60618` as expected: between the two only 50 paths under `docs/planning/` and the two ledgers changed (checked with `git diff --name-only`). Saved as `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/s485-gate-run-fork-main-0b4b2f0a-standard.txt`. The older-interpreter run of fork `main` was not repeated. Read at 2026-12-15 20:36Z: #99 open, CLEAN, `a90490cc`, 2 comments (his of 2026-12-12 and ours of 2026-12-15), 0 reviews, the only open pull request; `upstream/main` `85b8d403`; `bin/upstream-news --since 2026-12-15T01:12:00Z` read 3 threads and found 0 events. Self-score 8 to 7. Phase 3C: no fork-learnings row appended, so no retirement is owed (nearest rows #47, #56, #97 considered; the lesson, that same-kind reads of a long text sample its defects and a count that does not fall means a change of method, is in `pr4c-record.md` and the two audit scripts). **For the next session: this entry takes `CHANGELOG.md` past 196,608 B, so Phase 0's `--check` will report the trigger; trim it as its own action and own commit (dry run, then `--write`, no `--cut`), fold the pointer block in a second commit; `HANDOFFS.md` is not trimmed until S487.** The close-out commit is local: nothing in it is a push record, so it is not pushed without a go-ahead.

### 2026-12-15 · [ad hoc] S485 the reply posted on pull request 99, comment 7719625591, at the operator's go-ahead; read back exactly equal

The operator said "yes" after the order was set out and the description was in place. Checked just before posting: #99 open, CLEAN, head `a90490c`, one comment and it his (2026-12-12 21:57:32Z), `upstream/main` still `85b8d40`, `git merge-tree` of the branch with it clean, the live description equal to draft 15, the reply file equal to the marked text of `docs/planning/pr99-maintainer-comment-2026-12-12.md`, `pr4c-reply-audit.py` clean. Posted with `gh api` as a comment on the pull request: id 7719625591, 2026-12-15 01:11:58Z, 5,579 characters. Read back: the comment body equals the file exactly (no carriage returns), the author is the fork's owner, #99 now has 2 comments (his, then ours), is otherwise unchanged, and all 9 commit links in the text return 200 under the upstream repository. The reply says three things we now owe: both smaller fixes go in this branch unless he prefers a follow-up, the one ledger entry will be its last commit, and `9c335f03` goes as its own pull request on #97; each is a later action with its own go-ahead, and the first waits for his answer on the 50% or 90% floor. **Watch #99; any maintainer comment is shown to the operator before anything is answered.**

### 2026-12-15 · [ad hoc] S485 the description of pull request 99 replaced with draft 15 (44,671 B), at the operator's go-ahead; read back equal; the reply is not posted

The operator said "yes" after the order was set out. Just before the edit: #99 open, CLEAN, head `a90490c`, one comment (his), and the live body byte-equal to the saved copy `pr-composition-evidence/pr4c-draft12-live-before.md`; the file to send was the audited one (44,671 B, `pr4c-draft15-audit.py` clean). The edit was `gh api -X PATCH` on the body only, the title unchanged. Read back: the JSON `body` equals the file exactly (44,663 characters, no carriage returns); #99 is otherwise unchanged (head `a90490c`, CLEAN, 42 commits, 49 files, one comment, 0 reviews) and the timeline shows no new event. The live body started and still starts with a mention of the maintainer, so no new mention was made. **The reply is NOT posted: it needs its own go-ahead, a check just before it for a new comment, a changed head or a changed `main`, and a read-back.** The old body stays the revert copy.

### 2026-12-14 · [ad hoc] S485 fork main pushed to the fork, `f1bed4c0..0f9b0940`, 51 commits, at the operator's go-ahead; the 15 evidence files the description cites all fetch

The operator said "yes, push the fork main" after the order was set out: push the fork, then replace the description, then post the reply. The push was a fast-forward (0 behind, 51 ahead): 23 commits are the maintainer's own merged work, 28 are ours; none of the 28 names a `#N`, and the 18 of the 51 that do are upstream's own (for issue 100, the one thread checked, all ten already show as references). GitHub read the fork's `main` as `0f9b0940`, and each of the 15 evidence files the description and the reply cite, and both directory links, returned 200. Pull request 99 was unchanged by the push (head `a90490c`, clean, one comment). The description is still NOT replaced and the reply is still NOT posted; each needs a separate go-ahead, in that order.

### 2026-12-14 · [ad hoc] S485 the held reply on pull request 99 rewritten for the post-rebase state, 5,585 B; audited; not posted

The reply in section 6 of `docs/planning/pr99-maintainer-comment-2026-12-12.md` was written before the rebase: it said the branch was not changed yet, linked commits of this fork's `main`, counted nine hunks and promised a gate run. It is rewritten as a whole: the branch is rebased and pushed (head `a90490cc`, 42 commits, merge clean), his 15/18 is reproduced on the old head and the head reads 18/18 under both interpreter sets, each of the five points names its commit on the branch (links under `KJ5HST/methodology`, each resolving), the two ratchet commits and the 3600 s budget are stated as a choice of his, and his R088 example is used for the floor. `pr4c-reply-audit.py` checks the links, paths, vocabulary and that every figure also appears in the refreshed description. Read again: #99 open, CLEAN, head `a90490cc`, `upstream/main` still `85b8d403`, one comment (his). Order: PATCH the description, read it back, then post the reply. Read by no one but the author. Nothing posted, patched or pushed.

### 2026-12-14 · [ad hoc] S485 draft 15: the asks list names the current time budget and explains the 90% rename floor against 50%; 44,671 B; nothing posted

The operator asked for the current time budget in the first ask and for the purpose and effect of the similarity floor in the second. The two shell-suite gates set no budget before `a90490c`, so each ran on the ratchet's 600 s default (now 3600 s). The asks are a numbered list; the floor's meaning, from `bin/migrate-layout` and the saved 85% check, is in ask (2) and item 4: similarity is the share of a moved file left unchanged, the apply rolls back if any file is under 90%, a project with a short ledger fails it because the new ledger entry is a large part of the file, and 50% is git's own default for `--follow`. `pr4c-draft15-build.py` (new asks block and bullet). The text after this change has had no reader. Nothing posted, patched or pushed.

### 2026-12-14 · [ad hoc] S485 draft 15 second question test, one Fable reader: all 14 correct; seven passages fixed; an audit flaw found; 43,010 B plus 22,035 B; nothing posted

One Fable reader answered the same 14 questions on the fixed text: all correct. The passages it marked were checked before any edit (`pr4c-draft15-build.py`, 7 more exact-once edits): the list of asks gained the ledger-header link choice; three details-document references that pointed into the description now say so; the fourth scanner test is skipped where no older Python exists (read in `tools/test_layout_resolver.py`); "only if", "the runner's text twice" and "the head is 42 commits" were reworded; the commit numbers 22 to 33 and 34 to 42 now carry hashes. The audit script counted `pr4c-record.md` as evidence and so stopped flagging `664` after the record mentioned it; the record is excluded, and the figures it then listed were adjudicated (`117` links at upstream's tip and line 823 are saved in `pr4c-draft15-facts-output.txt`). The text after these fixes has had no reader. Nothing posted, patched or pushed.

### 2026-12-14 · [ad hoc] S485 draft 15 -- the description shortened to 42,730 B with a linked details document, a mechanical audit, and a two-model question test; nothing posted

Seven same-kind cold reads found 38, about 35, 14, 9, 13, 20 and 21 passages and the count did not fall (13 of the sixth read's 20 were in text earlier readers had passed), so at the operator's choice the method changed. `pr4c-draft15-build.py` makes the description and `pr4c-draft15-details.md` from draft 14 (reference material moved out); `pr4c-draft15-audit.py` checks section references, hashes, test names, cited files, vocabulary, sums and every number against the saved evidence, and found `664 s` is saved only in the other evidence directory (now cited); `pr4c-draft15-facts.sh` saves figures that had been computed and not kept. A question test, 14 questions with a key written from the repository first, was answered by two readers of other models (Opus and Fable): all 14 correct, and their overlapping lists of passages read twice were fixed, among them a sentence of mine that was wrong (which scanner tests fail under which tools: three under macOS's, a different one under the newer tools, none under both). The text after the fixes has had no reader. Nothing posted, patched or pushed.

### 2026-12-14 · [ad hoc] S485 draft 14 sixth cold read applied; the whole ratchet RUN on the old head: 15/18, the maintainer's count, and my "four failing gates" claim was WRONG; 61,908 B; not posted

A sixth cold read of the cleaned text found 20 passages; each was checked against the repository before an edit (`pr4c-draft14-clarity8.py`, 26 edits; `-clarity9.py`, 7). CORRECTION of a claim in every draft since the first: "I ran the gates' commands one by one: four failed (layout-literals, layout-unit-tests, sync-layout-unit-tests, dashboard-unit-tests) ... at least four, not three". The reader asked why the author's count differed from the maintainer's 15/18; I ran the whole ratchet on the old head under macOS's tools (`pr4c-old-head-ratchet.sh`, 23 minutes): 15/18 pass, 1 fail (layout-literals, exit 2), 2 unmeasured (tests-sh-passed and tests-sh-failed: the suite stops at point 1's syntax error before it prints a summary). The four red tests turn no gate red: a unit-test gate extracts `Ran N tests`, the count of tests that ran (76, 82, 397), so "the dashboard-unit-tests gate failed" (point 3) and "only points 1 to 3 made a gate fail" were wrong too. Also corrected: "fails with the fix taken away under both sets of tools" (the controls for points 1 to 3 ran under macOS tools only and for 4 and 5 under the standard tools only; `pr4c-why-effective-4.sh` runs the rest and the four new scanner tests with the old scanner); where the maintainer's four answers and two smaller points were raised (his comment of 2026-12-12); why the rebase had no dashboard hunks (his dashboard is unchanged since the branch's base); the 7 seed-source lines that make the 18,909; only the dashboard was timed. The held reply's 15/18 wording must be replaced before it is posted. Nothing was posted, patched or pushed. Record: `pr4c-record.md`, section "The sixth cold read, and the whole ratchet on the old head".

### 2026-12-14 · [ad hoc] S485 draft 14 proofread by me before any further cold read -- one claim I wrote in the last pass was WRONG and is corrected; 57,287 B; not posted

The operator pointed out that a sixth cold read makes no sense on text I already concluded is not clean. I read the whole draft against the seven defect kinds and checked every unmeasured claim first (`pr4c-why-effective-3.sh`). CORRECTION to the entry below: it says the backtick case "could not be reduced"; Test 38's own dirty control in bin/tests.sh is that example (under bash 3.2 `bash -n` exits 0 and the body is mangled; under bash 5 and through a temp file it prints got:3). Also corrected: Test 38 does not see a `$(` opened on an earlier line than its heredoc; "it finds three sites" in main's close_out_report.py had no evidence and is now measured (lines 108, 217, 264); "0 such lines and 139" contradicted itself; the four tests that hold point 4 are named. `pr4c-draft14-clarity7.py` (27 exact-once edits) also splits each of points 1 to 5 so the reason and proof are a paragraph of their own. Nothing was posted, patched or pushed. Record: `pr4c-record.md`, section "Own proofreading before the sixth read".

### 2026-12-14 · [ad hoc] S485 draft 14 why-and-effective -- each fix in the refreshed #99 description now says why it was chosen and how the reader can tell it works, measured with the fix taken away; fifth cold read applied; 55,364 B; NOT posted

At the operator's request the description had to explain why each change was chosen and why it is effective. Points 1 to 5 said what failed and what the fix is, not why this fix or that it works. `pr4c-why-effective.sh` ran, under both interpreter sets, the check that holds each fix on the head and the same check with the fix taken away (the old head's tests.sh, scanner, dashboard test and trimmer; upstream main's close_out_report.py): every check passes on the head and fails without the fix, and each failure was read for its reason (line 1856 syntax error; the utf-8 decode error; `['SESSION_NOTES.md'] is not None`; REVERIFY_SHARD_MISMATCH; the silent hook). `pr4c-why-effective-2.sh` adds the old and new scanner printing the same report on 3.12, a lone backtick being a syntax error under bash 3.2 (the clean-parse case seen on the fork could not be reduced; the text says so), and the four fast gates running exactly their thresholds (205, 320, 103, 80). A fifth cold read, given a seventh question (a change without its reason or proof), found 13 passages; each was checked before an edit and `pr4c-draft14-clarity5.py` and `-clarity6.py` (7 and 17 exact-once edits) apply them. Corrected as wrong, not only unclear: the scanner was said to show that no tool assumes the old layout (it finds root-path literals only); "the gate had no verdict" (exit 2 fails the gate); the order of events (fixes written on the fork first, brought onto the rebased branch, points 4 and 5 two commits each); the saved-output sentence. The 3600 s value is stated as my choice, with the reason. The draft grew from 48,402 B to 55,364 B. The final text has had no cold read; nothing was posted, patched or pushed. Record: `pr4c-record.md`.

### 2026-12-14 · [ad hoc] S485 draft 14 clarity passes -- four cold reads and two of the reader's own complaints fixed across the whole refreshed #99 description; 48,402 B; NOT posted

The operator said the deep-dashboard-test point was very unclear (its heading read as "a test failed because 3.9 gave the right answer": the test was wrong, 3.9 was right) and then asked of point 5 whether a hook "opened a file that was no longer there" should say it failed to open it. It should: `decide()` in `close_out_report.py` opens the root `HANDOFFS.md`, the open raises, and `--hook` catches every exception on purpose, so nothing is printed or logged and the session ends. Each complaint was treated as a defect of its class. Four cold reads of the file (an agent given only the file and the maintainer's vocabulary) found 38, about 35, 14 and 9 defects in turn; every finding was checked against the source before an edit, and the edits are five chained scripts in `docs/planning/pr-composition-evidence/` (`pr4c-draft14-build.py`, then `-clarity.py` to `-clarity4.py`: 44, 22, 19 and 12 edits, each exact-once, refusing on a miss). Corrected as wrong, not only unclear: the opening said all five points fail because of macOS's tools (points 4 and 5 are migration faults found in the same run); "current" meant the old layout in three places; the 15/18 sentence is now honest that my per-gate runs show four failing gates against the three it implies; "about 8 minutes" stood beside 633 s; the dashboard's 17 conflicts were not from the rebase. One reader challenge was wrong and the text right (the runner's 23.5 tokens under is a measured count, the cut removed 35 tokens): the text now says how it was measured. The draft grew from 40,859 B to 48,402 B. The count of defects falls each pass but did not reach zero, and the final text has had no cold read. Commit hashes in the text all resolve (27); no session numbers, backlog codes or failure-mode numbers were added. Nothing was posted, patched or pushed; the held reply still carries the old specifics. Record: `pr4c-record.md`, section "Draft 14, clarity passes".

### 2026-12-14 · [ad hoc] S485 draft 14 -- the refreshed #99 description recomposed so each observation says what it means for a user; 40,859 B; read cold once and revised; NOT posted

At the operator's correction: draft 13's descriptions (the 3600 s paragraph was the example) gave counts, timings and results without saying why they matter or how they affect use, performance and understanding of the framework. Draft 14 (`pr4c-draft14.md`, built by `pr4c-draft14-build.py`: 58 edits on draft 13, each keyed and exact-once) restates each point as what a person using the framework would see, what breaks or is gained, and what the pull request does. The facts behind the new sentences were read from the commit messages, the dashboard's own comments, the gate files at both heads and the fixture output, not assumed. **One claim of mine was wrong and is not in the text:** the fix commit for `bin/tests.sh` says bash 3.2 'could not start' the suite; it runs the tests before the bad block and then stops (old head run under `/bin/bash` 3.2.57; a six-line reproduction). A cold read (only the file, the audience's vocabulary, the three-part test) found 16 gaps and 12 unclear places, mostly in text not yet rewritten; all are applied. Two sentences are commitments in the maintainer's voice and are the operator's to keep or strike (adding the two smaller points to the branch; the ledger entry as the last commit). **Changed/added:** `pr4c-draft14.md`, `pr4c-draft14-build.py`, `pr4c-record.md`. Nothing was posted, edited or sent to `KJ5HST/methodology`.

### 2026-12-14 · [ad hoc] S485 draft revised again -- four more wrong specifics found in draft 13's new or changed text and corrected; draft 13 is 27,687 B; NOT posted

After the Known gaps, every new or changed sentence of draft 13 that carries a figure (108) was traced to a source. **Wrong, now corrected:** the dry run's one ledger line reads 35 mentions on this head, not 34 (copied from the held reply's old-head measurement); the migration suite takes 472 s on the standard interpreters and 633 s on his, not "about 6 minutes" (re-timed, serial, alone); the `≈` f-string is at line 994 of `starter-kit/context_budget.py` on this head, 823 having been the old head's; the cost is about 87 tokens, not 90. **Re-checked and kept:** 17 conflict places in each dashboard copy (`pr4-mergefile.sh`, same inputs), the 18/12 and 11/7 splits (upstream's manifest), the 271 and 354 thresholds, the trimmer's 320 and the migration suite's 282 (the gate run), 81 links across 23 files. The held reply carries two of them (the line 823 and the 34) and is not yet drafted. **Changed:** `pr4c-draft13.md`, its builder (33 exact-once edits), `pr4c-record.md`; **added:** `pr4c-repro-links-output.txt`, `pr4c-mergefile-output.txt`, `pr4c-migrate-suite-times.txt`. Nothing was posted, edited or sent to `KJ5HST/methodology`.

### 2026-12-14 · [ad hoc] S485 draft revised -- the six Known gaps of the refreshed #99 description re-run on the head; draft 13 is 27,469 B; NOT posted

The operator asked why the Known gaps were not corrected. They had been carried over from the live text unchanged, on the reasoning that the files behind each gap were unchanged; the rebase had changed several, and the staleness search looked only for old numbers, which those sentences do not contain. **Re-run** (`docs/planning/pr-composition-evidence/pr4c-gaps.sh`, output `pr4c-gaps-output.txt`): one scratch project per gap, built with the head's tools and, for the hook, upstream's `main`. **All six still hold; three were wrong or too narrow.** (1) The older-format ledger: the migration puts its entry ABOVE the first dated entry, not at the end (the same 4 `check-ledger` findings before and after); the old text came from the first rehearsal of the tool. (2) The warning that a hook 'will refuse the migration commit': shown, and the migration applied, with the budget hook and with upstream's `.githooks/pre-commit`; the text now says both. (3) The hook that fails open is upstream's `.githooks/pre-commit` as it is on `main` (refused a no-ledger commit before the move, passed it after); this branch's hook refused it after; the 'earlier copy in `SAFEGUARDS.md`' wording is gone. Gaps for the sync refusal and the second dashboard history are unchanged; the list of a project's own files is now described by kind. The intro's '18 at the root, 12 under `docs/methodology/`' was checked against upstream's manifest (30 entries). **Changed:** `pr4c-draft13.md` (26,735 B to 27,469 B), its builder (31 exact-once edits), `pr4c-record.md`. A first test with a ledger too small to move (1,305 B) rolled back at the 90% floor and was discarded. Nothing was posted, edited or sent to `KJ5HST/methodology`.

### 2026-12-14 · [ad hoc] S485 draft correction -- `pr4c-record.md` said 28 of fork `main`'s commits name a `#N`; the count is 18

The 28 was the number of matching lines of a `git log` grep, not of commits; `git log origin/main..main --grep='#[0-9]'` lists 18 commits, the figure the S485 close-out entry already gave. Only the record changed; the draft description itself never carried the figure. Nothing was posted, edited or sent to `KJ5HST/methodology`.

### 2026-12-14 · [ad hoc] S485 draft -- the refreshed #99 description (draft 13) written and checked, NOT posted; saved in the evidence directory

At the operator's 'yes; draft the refreshed #99'. The live description was the old head's (33 commits, 12 gates, #96/#98/#102 to #104 open, his four decisions posed as questions). **Method:** the established one: re-run the claims at the new heads (`a90490cc`, upstream `85b8d403`), then exact-once edits to the live text by a builder that refuses on any miss. **Result** (`pr4c-record.md`): 25 edits, 22,001 B to 26,735 B; every hash cited (26) resolves, 24 on the branch, one on `upstream/main`, two on fork `main`; no session number, backlog code or fork vocabulary in the added text; a search of the whole text for the old head's figures finds none left. **The one figure that moved in a way that matters:** the head's `bin/sync` refuses 79 files in 11 of the operator's 12 projects, not 52 in 10 (78 are the fork's own versions, 1 a project's edit); the rest of that paragraph reproduces. **Not done:** no cold-reader review; the saved outputs are not on GitHub until fork `main` is pushed; the description is the operator's to post. **A defect found in passing:** a `SyntaxWarning` at `tools/test_layout_resolver.py:429`, on the branch, harmless to the run. Nothing was posted, edited or sent to `KJ5HST/methodology`.

### 2026-12-14 · [ad hoc] S485 push -- #99's rebased branch force-pushed to the fork's `origin` at the operator's go-ahead; #99 reads head `a90490cc`, CLEAN; nothing posted, edited or sent to `KJ5HST/methodology`

The operator answered the close-out's question ('push the rebased branch to my fork'). **First attempt refused, by my error:** I typed a made-up tail for the lease's expected sha, so `--force-with-lease` saw stale info and rejected the push; nothing changed (the remote still read `47637be2`). **Second attempt:** the expected sha read from `git rev-parse origin/feat/methodology-directory` (`47637be21425e5a5ad3603e85a4a0d4259f8f2e7`), the remote confirmed equal to it first, then `git push --force-with-lease=feat/methodology-directory:<that sha> origin feat/methodology-directory`: `+ 47637be2...a90490cc (forced update)`, exit 0; `git ls-remote` reads `a90490cc4ee473691ff7321c0f7e877672536ee6`. **Read back from GitHub** (`gh pr view 99`, read only): head `a90490cc`, `CLEAN`, `MERGEABLE`, 42 commits, 49 files, +18,909 / -1,108 (equal to the local diff), 1 comment (his, 2026-12-12), 0 reviews; it is still the only open PR. The push marks #67 and #73 upstream (two old commit messages name them), as the old head did. **Not done, each still the operator's separate go-ahead:** the refreshed #99 description, the held reply (four edits), the push of fork `main` (37 commits ahead of `origin/main`, 18 of them naming a `#N`: not pushed, and this entry does not ride a push), keep-or-drop of `a90490cc`. The review document's status block and the S485 receipt carry a note that the push is done.

### 2026-12-13 · [ad hoc] S485 close-out -- #99's branch rebased onto `upstream/main` locally, 18/18 gates under both interpreter sets, nothing pushed, posted or sent; quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured on 87e60618

The operator chose candidate A at the Phase 0 picker (the rebase, local only). **Local `feat/methodology-directory` is `a90490cc`, 42 commits on `upstream/main` `85b8d403`; `origin` and #99 still hold `47637be2`, kept locally as `feat/methodology-directory-before-s485`.** Fork `main` is `87e60618478b` plus this close-out commit, 0 behind upstream, 36 ahead of `origin/main` (18 of those commits name a `#N`), nothing pushed. **Gate runs of this close-out** (the whole ratchet in `--no-local` clones, serial): fork `main` `87e60618`, standard interpreters, exit 0, `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 3b0bace4353a · manifest c1534e83a551` (saved as `s485-gate-run-fork-main-87e60618-standard.txt`); the branch `a90490cc` on both sets, 18/18, 0 unmeasured, in the rebase entry above. **Predecessor S484 scored 8:** its baseline, its trim command (the dry run matched it) and its candidate list were exact and saved a re-derivation; what it could not know was that 'four files, nine hunks' was the net merge and the replay is five stops and eleven hunks, that a test ported from the fork carries the fork's distribution model (its manifest ships `close_out_report.py`, upstream's does not), and that the new shell test is Test 38 on the branch, not 65. **Self 8:** the deliverable is complete and verified under both sets, the oracle checks held, and the one finding that cost time (the shell suite takes 664 s under bash 3.2, past the 600 s default, so a first older run read 16/18) was found by running the other set at all; against it, a first estimate from a one-sided trial rebase was low, my own edits under a running suite produced four false reds, and my first draft of the ledger entry said all ten untouched files equal upstream's, which a check I ran before committing refuted (8 do, two are changed on purpose). **Fork Learnings:** no row appended, so none retired and none owed; the lessons went to memory. **Owed, each the operator's separate go-ahead:** the push of the rebased branch to his fork (a force push; it marks #67 and #73 upstream, the two `#N` in old commit messages, as the old head already did), then, each shown in full first, the refreshed #99 description and the held reply with its four edits; keep or drop my budget commit `a90490cc`; the push of fork `main`; `CLAUDE.md` room (about 600 B) for upstream's two rows; the #97 port; BL-117 Phase 1. `HANDOFFS.md` closes at four receipts (44,745 B): S486 does not trim, S487 does.

### 2026-12-13 · [ad hoc] S485 rebase -- #99's branch replayed over `upstream/main`, the five fixes and a test through the real migration ported onto it, 18/18 gates under both interpreter sets; committed locally, nothing pushed, posted or sent

**The branch:** local `feat/methodology-directory` is `a90490cc`, 42 commits on `upstream/main` `85b8d403` (49 files, +18,909 / -1,108; a merge with `upstream/main` is clean). `feat/methodology-directory-before-s485` keeps the old head `47637be2`, which `origin` and #99 still hold; the branch is checked out nowhere (the work ran in a scratch worktree, since removed). **The replay:** 33 commits, five stops, 11 hunks in four files, each read on both sides and none taken whole: `.quality-gates.json` 4 (every floor takes the larger side), `bin/tests.sh` 1 (both added blocks kept), `starter-kit/methodology_trim.py` 4 and `tools/test_methodology_trim.py` 2 (this branch's trimmer is **1.10.0** with upstream's 1.9.0 history kept below it; the two `PREFIX` messages take upstream's wording, 'written for a different layout'). A trial rebase that took one side at every stop read 3 stops and 6 hunks, not 5 and 11: resolving a stop changes the later ones. **Oracle:** the files the rebase changed against the old head are exactly the 22 upstream changed since the base, no other; of the 10 of those the PR did not touch, 8 equal upstream's at the new head and the other two are `close_out_report.py` and its tests, which the port changes on purpose. **Nine commits on top, ported by hand, not cherry-picked** (the fork's commits carry fork-only text and, in the tests, fork-only fixtures): `d4067a9a` the shell suite parses under `/bin/bash` 3.2 and Test 38 holds it (RED: `bash -n` exits 2 on the old file, the scan finds the one site, his line); `9e5a6285` `check-layout-literals` reads f-strings the same on 3.9 and 3.12; `dfc1f608` the deep dashboard case; `09fd1bae` `--reverify` reads a shard the move carried (two unit tests and one through the real migration, red on the old trimmer); `7dc56597` the frozen proof template regenerated as `trim-verify-template-1.9.0.sh` from `upstream/main`'s own `build_verify` (the same call reproduces the old 1.8.2 file byte for byte, so the method is the original's); `4a049783` `close_out_report.py` 1.2.0 through the layout resolver (the scanner read his three sites before, 0 after; 103 tests under 3.9 and 3.12); `c6faa4bd` the hook after a real migration (red with `upstream/main`'s copy: silent, as he said; the fork's version of this test assumed the tool is distributed, upstream's is canonical-only, so it copies the tool in first); `8750d2bf` six floors raised to the measured counts; `a90490cc` a 3,600 s budget on the two shell-suite gates. Added lines and the nine messages carry no session or backlog code, no `#N` and no fork wording (scanned). The per-commit no-loosening check over all 42 commits reads 0 refusals and 2 warnings (the budget change), gates 12 to 18.

**Gate runs** (the whole ratchet in `--no-local` clones, hooks set, serial, stdin closed; outputs in `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/s485-*`): `c6faa4bd` standard 18/18; `8750d2bf` standard 18/18; **`8750d2bf` on bash 3.2.57, Python 3.9.6 and Apple git 2.54.0: 16/18, 0 fail, 2 unmeasured: both shell-suite gates timed out at the 600 s default.** The suite alone under those interpreters: 309 passed, 0 failed, 0 skipped, **664 s** at a load of 9 to 24, past the default, so on his machine the same run can read 16/18. `a90490cc` (the budget commit): **older set 18/18 and standard 18/18, 0 unmeasured, both `results 621c0c67e9d3 · manifest 2699b43f0370`.** **A decision of mine for the operator to keep or drop:** the budget commit changes gate configuration (a warning to the ratchet, not a refusal, and the branch already gives the migration suite's two gates the same 3,600 s); it is its own commit; dropping it returns the older set to 16/18 on a loaded machine. **A false red of my own, recorded:** `test_sync_layouts` read 5 failures in a background run because I edited tracked files in the worktree while it ran (`bin/status` compares a project's copy against committed history); 4 of the 5 were that, the fifth was his third point before the port; in clean clones it reads 82 passed.

**Not done, and why:** nothing pushed (#99 and `origin` hold `47637be2`); the reply on #99 is not posted (held until the push, with four edits); the description refresh and the one ledger entry he allowed are not written; the #97 port, fork `main`'s push and `CLAUDE.md`'s two rows are untouched. The review document `docs/planning/pr99-maintainer-comment-2026-12-12.md` gains a status block for this session.

### 2026-12-13 · [ad hoc] S485 claim (in progress) -- rebase #99's branch onto `upstream/main`, port fixes 1 to 5 and Test 65, verified, committed locally; nothing pushed, posted or sent

Claimed after a Phase 0 report and the operator's choice of candidate A (S484's list). Phase 0 (read 2026-12-14T02:19Z, local 2026-12-13 20:19 CST): 0 undocumented commits, 0 merges past the frontier, no pending receipt, `check-handoff` and `check-ledger` exit 0; `bin/upstream-news --since 2026-12-13T20:37:07Z` read 3 threads and found 0 events by anyone but the operator; `upstream/main` still `85b8d403`, #99 still `47637be2` (DIRTY, 1 comment, 0 reviews), the only open PR; open issues #97 and #100. **Done before the claim, each its own commit:** the `HANDOFFS.md` trim (`520d5a35`, six receipts to three; shard proof OK) and its fold (`5779bb55`); `bin/tests.sh` read **716 passed, 0 failed** in a clean `--no-local` clone of `5779bb55` (equal to the floor). The local `.quality-gates-results.json` is gitignored and stale (head `2755366d`, 2026-12-03), so S484's cited line was checked against its two saved gate-run outputs instead, which carry it verbatim. **Deliverable:** #99's branch (`feat/methodology-directory`, 33 commits on `d50ce290`) rebased onto `upstream/main`, the five fixes and Test 65 ported onto it with the fork's session and backlog vocabulary left out, verified under both interpreter sets, committed LOCALLY. **Out of scope, each his go-ahead:** pushing the branch, posting the held reply, the #97 port, pushing fork `main`.

### 2026-12-13 · [ad hoc] S485 fold -- the trim's pointer block leaves `HANDOFFS.md`, one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

Own commit, after `520d5a35` (the trim, whose shard proof reads OK on the committed trim: 6 records = 3 retained + 3 archived; it archived S481, S480 and upstream's S45). The 445 B pointer block is deleted from the front matter and one row (`3 | 2026-11-26 → 2026-12-12 | v1.12.0`) is appended to the table. `HANDOFFS.md` now holds three receipts (S484, S483, S482). Nothing sent to `KJ5HST/methodology`.

### 2026-12-13 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-12.md` (3 record(s), 58,261 B → 35,457 B)

**Written by:** `methodology_trim.py` v1.12.0 — a tool action, not a session's judgment.
Moved the oldest **3** record(s) (2026-11-26 → 2026-12-12) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-12.md`](docs/archive/HANDOFFS-through-2026-12-12.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-12.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-12.md.verify.sh)
rather than trusting a digest printed here. Live file 58,261 B → 35,457 B (−39.1%).

### 2026-12-13 · [ad hoc] S484 close-out -- `upstream/main` merged into fork `main`, verified under both interpreter sets, committed locally, nothing pushed; quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured on 0b0bb4e8

Fork `main` is `0b0bb4e894ef`: `upstream/main` `85b8d403` (23 commits) merged, 0 behind upstream, 31 ahead of the fork's `origin/main`, nothing pushed, posted or sent. **Gate runs** (the whole ratchet in `--no-local` clones of that commit, hooks set, serial): standard (bash 5.2.37, Python 3.12.15) 21:52:14Z to 22:20:00Z, and older (bash 3.2.57, Python 3.9.6, Apple git 2.54.0) 22:20:12Z to 22:54:47Z, both exit 0 with `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 3b0bace4353a · manifest c1534e83a551`; saved as `s484-gate-run-default-output.txt` and `s484-gate-run-his-output.txt` in `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`. An earlier run on `fdc1e61c` was stopped about two minutes in, by pid, when the `CLAUDE.md` overage was found (see the correction entry); it produced no result. **Predecessor S483 scored 9; self 8** (the merge verified on both sets and two defects caught before `main` moved; but the `CLAUDE.md` overage was my own addition and cost a gate run, and a first kill missed three pids). **3C: no fork-learnings row appended, so no retirement is owed;** rows considered: 62, 67, 69, 82, 90, 94, each already stating the lesson at least as generally (criterion (b) of `docs/planning/fork-learnings-retirement-rule-plan.md` is about retiring, here nothing is added). **Owed, not done:** the two `CLAUDE.md` rows (about 600 B of room first); a trim of `HANDOFFS.md` (six receipts, 58,261 B) as S485's first Phase 0 act; the documents' 'canonical-only: copy it' text against the manifest (his call); closing BL-79 now that pull request 96 is merged. The 31 unpushed commits are 8 of the fork's own (none names an issue number) and 23 of upstream's own (18 name one), and a push is the operator's go-ahead.

### 2026-12-13 · [ad hoc] S484 correction -- the merge's two `CLAUDE.md` rows are taken back out: they put the resident class 604 B over its ceiling

The S484 merge entry below says `CLAUDE.md`'s row for `close_out_report.py` states the fork/upstream difference. That row, and the one for `tools/test_close_out_report.py`, were the merge's own additions (upstream's pull request 96 added them; this fork's `CLAUDE.md` had neither), and together they are 606 B: `python3 starter-kit/context_budget.py --status` read `CLAUDE.md` 19,204 B of 18,600 B and the resident total over, where the commit before the merge read 18,598 B and 18,598 B, 2 B inside. Found while waiting for the first gate run, which was stopped at once (a run of `fdc1e61c` would have verified a tree that is not the one to become `main`), and restarted on this commit. `CLAUDE.md` is now byte for byte the file of `3888dbd4` (`git diff 3888dbd4 -- CLAUDE.md` is empty): no ceiling was raised, no unrelated text was cut. **Owed, not done:** the two rows still belong in the `CLAUDE.md` tables, as they are upstream's; they need about 600 B of room first (the long dashboard-test row of the Tools table is the largest candidate), which is its own change. The other ceilings the status reports over (`SESSION_RUNNER.md`, `SAFEGUARDS.md`, `FORK_LEARNINGS.md`, the read-set total) were over before the merge and are not worse (read-set total 72,497 B before, 72,469 B now).

### 2026-12-13 · [ad hoc] S484 ratchet -- two floors raised to what the merged tree measures: `context-budget-unit-tests` 190 to 205, `trimmer-unit-tests` 284 to 337

Each is the `Ran N tests` of the gate's own command on merge commit `f843fb34`, measured before the gate runs (`python3 tools/test_context_budget.py`: 205; `python3 tools/test_methodology_trim.py`: 337, 2 skipped). Tightening only; no gate removed or loosened. `close-out-report-unit-tests` (103), `ratchet-unit-tests` (207) and `upstream-news-unit-tests` (55) measure equal to their floors and stay. `tests-sh-passed` (716) is measured by the full run, and raised after it if the merged tree passes more.

### 2026-12-13 · [ad hoc] S484 merge -- `upstream/main` `85b8d403` merged into fork `main` (23 commits: the maintainer's merges of pull requests 96, 98, 102, 103 and 104); on branch `merge-upstream-s484`, nothing sent to `KJ5HST/methodology`

Merge base `d50ce290`. Twelve files conflicted, 36 hunks, the count computed before the merge and found equal; `CHANGELOG.md` and `HANDOFFS.md` merged without a marker and were still wrong. Every hunk was resolved by reading both sides, none by taking a side whole:

- **`starter-kit/methodology_trim.py` is `TRIM_VERSION` 1.12.0.** The fork's 1.9.0 to 1.11.0 (layout, the add-walk fix, the refusal removed, the `--reverify` fix) and upstream's 1.8.3 and 1.9.0 (the reworded messages; the `FRONTIER_FRONT_MATTER_UNCOMMITTED` warning) share no number, so neither side's version could stand; the header comment keeps both histories, each labelled. The messages are upstream's wording on the fork's layout-aware strings. `tools/test_methodology_trim.py` holds both sides' tests (no name in both). The frozen proof template changed in one comment (upstream's exit-3 wording), so `tools/fixtures/trim-verify-template-1.9.1.sh` is regenerated from the merged template and renamed `trim-verify-template-1.12.0.sh` (98% rename; the name is the version at which the template last changed).
- **`starter-kit/close_out_report.py` and its tests are the fork's.** The fork's 1.2.1 is upstream's 1.1.1 plus the layout resolver; upstream's three docstring rewordings were carried over, and every test name upstream has is in the fork's 103.
- **`context_budget.py` 1.4.1 and its tests take upstream's changes** (the purpose floor and the line cap counted in bytes; the structure assertion; two tests): 205 tests; the gate's floor is upstream's 190 (the fork's was 174), raised to 205 in the next commit.
- **Pull request 104's `SESSION_NOTES.md` seed and `CLAUDE_TEMPLATE.md`** are upstream's; the seed no longer carries the fork's `## Session History` heading (nothing reads it).
- **Pull request 101's removal is NOT taken, by the operator's answer** ('Keep all three on the fork'): `.githooks/commit-msg`, the `SAFEGUARDS.md` Disclosure Hook section and the `commit-msg-selftest` gate stay; the auto-merge had dropped the first two and the gate block, and they were restored byte for byte from `HEAD`. 27 gates, no duplicate; upstream's own `close-out-report-unit-tests` (89) was not added beside the fork's (103).
- **`CHANGELOG.md`:** the union driver put 1,148 lines in 426 ranges into the middle of entries (51 `check-ledger` findings), because 104 of upstream's 126 entries not in the fork were records the fork had already archived into its shards. The ledger is rebuilt: the fork's 105 entries unchanged, plus upstream's 22 entries that exist in neither the base nor the fork, placed by date; 127 entries, no duplicate heading, `check-ledger` OK.
- **`HANDOFFS.md`:** the fork's file, plus upstream's complete S45 receipt (2026-11-26; the earlier merge took S41 to S44 the same way). Upstream's S46 is still pending upstream and is NOT copied; it stays readable at `upstream/main:HANDOFFS.md`. Six receipts, 48,469 B of 65,536 B: the next Phase 0 trims (`--cut 3 --write`, its own commit).
- **`bin/tests.sh`:** the fork's text, with upstream's `--layout legacy` on the commit-mode `bin/sync` call. 62 `Test` headings; upstream added none since the base.
- **One difference the merge leaves in the documents, not fixed here:** the `README.md`, `BOOTSTRAP.md` Step 10 and `SAFEGUARDS.md` text that came from upstream's pull request 96 calls `close_out_report.py` "canonical-only: copy it", while this fork's `bin/_manifest.py` distributes it (the fifth executable; the operator's parked call of S354 and S355). `CLAUDE.md`'s row for it says so.

Measured on the merged tree before the gate runs: `test_context_budget.py` 205, `test_methodology_trim.py` 337 (2 skipped), `test_close_out_report.py` 103, `test_quality_ratchet.py` 207, `test_upstream_news.py` 55, `test_layout_resolver.py` 79, `test_checker_layouts.py` 18, all OK; `check-links`, `check-ledger`, `check-learnings` OK. The five-file cap of `.githooks/pre-commit` does not apply: a merge commit skips that hook, and it is one atomic operation. Not done, by scope: no push, `main` not yet moved, pull request 99's branch not rebased, the held reply not posted.

### 2026-12-13 · [ad hoc] S484 claim (in progress) -- merge `upstream/main` into fork `main`, verified, committed locally; nothing pushed, posted or sent

Claimed after a Phase 0 report and the operator's 'merge upstream/main into fork main' (S483's list named it candidate B). Phase 0 (read 2026-12-13T21:11Z): 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, `HANDOFFS.md` 4 receipts (no trim); `bin/upstream-news --since 2026-12-13T20:37:07Z` read 3 threads and found 0 events by anyone but the operator; `upstream/main` still `85b8d403`, #99 unchanged. **Computed, not predicted:** `git merge-tree --write-tree --name-only HEAD upstream/main` at `aeb0781a` reads 12 conflicted files, 36 hunks (`.quality-gates.json` 4, `CLAUDE.md` 2, `HANDOFFS.md` 1, `bin/tests.sh` 3, `starter-kit/CLAUDE_TEMPLATE.md` 1, `starter-kit/SAFEGUARDS.md` 1, `starter-kit/SESSION_NOTES.md` 1, `starter-kit/close_out_report.py` 7 (add/add), `starter-kit/methodology_trim.py` 3, `tools/test_close_out_report.py` 9, `tools/test_context_budget.py` 3, `tools/test_methodology_trim.py` 1); 23 commits, 18 plain and 5 merged pull requests. **The operator's decision, asked in a picker with a recommendation: KEEP `.githooks/commit-msg`, the 'Disclosure Hook' section of `starter-kit/SAFEGUARDS.md` and the `commit-msg-selftest` gate on the fork** (the option 'Keep all three on the fork (Recommended)'; the other was 'Follow upstream: remove all three', which would have been the plan-mode approval for a gate removal). No gate is loosened by this merge as decided; if a floor cannot hold on the merged tree the session stops and asks. Plan: merge on a work branch, resolve each conflict by content (fork's layout-aware tools and higher floors kept, upstream's additions taken on top), run the whole gate set serially in clean clones under the standard and the bash 3.2 / Python 3.9 interpreters, and only then fast-forward `main`. Out of scope: any push, the rebase of #99's branch, posting anything, the #97 port. Nothing is pushed, posted or sent to `KJ5HST/methodology`.

### 2026-12-13 · [ad hoc] S483 decision -- the operator holds the reply on #99 until the rebase push; nothing posted

Asked in the turn after the close-out receipt, as that receipt's next step (2) says, with the text shown in full and three options (post now, hold until the rebase push, edit). The operator's answer, verbatim: 'hold it until the rebase push'. **The hold is his decision, made 2026-12-13, and it has a release:** the rebase push of #99's branch. At that push the reply is converted (four edits, listed in section 7 of `docs/planning/pr99-maintainer-comment-2026-12-12.md`, item 1, now recomposed to record the decision), re-checked against the head then, shown to him in full, and posted only at his separate go-ahead; the release is an action of its own and gets its own entry. Until then #99 has no reply from us and the maintainer's 2026-12-12 comment stands last on the thread. No other work waits on the hold: the rebase (merge `upstream/main` into fork `main` first) is the next candidate and is not started. Nothing was pushed, posted or sent to `KJ5HST/methodology`. **Model:** Claude Sonnet 5.5.

### 2026-12-13 · [ad hoc] S483 close-out -- the reply to the maintainer's comment on #99 is rewritten and not posted; quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured on d10e4f02

Deliverable: the operator's pick 'A: rewrite the #99 reply (Recommended)', answered by section 6 of `docs/planning/pr99-maintainer-comment-2026-12-12.md` (committed `d10e4f02`; the entry below it has the detail). **Answer:** the reply is a report of five fixes, not five promises, in 4,247 B, each claim re-measured; it was SHOWN to the operator in full and NOT posted; section 7 recommends holding it and posting once with the rebase push. **The gate run:** `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 464adb42cf09 · manifest 885231949db1` in a `--no-local` clone of `d10e4f02005c` with the standard interpreters, 2026-12-13T20:34:37Z to 2026-12-13T21:02:48Z; the saved output is `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/s483-gate-run-output.txt`. S482's handoff scored 9, mine 8. The claim entry's 'read 2026-12-13T20:2xZ' is wrong (Phase 0 ran at 06:57Z; the claim came about 13 hours later, after the operator's pick); upstream was re-read at 20:37:07Z: 0 events by anyone but the operator, nothing moved. `HANDOFFS.md` holds four receipts (no trim at the next Phase 0; S485 trims). Computed for the next candidate: a merge of `upstream/main` into fork `main` conflicts in 12 files and 36 hunks at `d10e4f02`. No fork-learnings row appended; rows considered: none appended, so the retirement rule is not triggered. **Model:** Claude Sonnet 5.5.

### 2026-12-13 · [ad hoc] S483 -- the reply to the maintainer's comment on #99 is rewritten: section 6 of `docs/planning/pr99-maintainer-comment-2026-12-12.md`, 4,247 B, shown to the operator in full and NOT posted

Deliverable: the operator's pick 'A: rewrite the #99 reply (Recommended)'. The first draft (3,264 B, S481) promised the five fixes; S482 made them on fork `main`, so the text is recomposed as a whole, not corrected: the five points in his numbering, each with its commit link (`6e1420b9` and `10ec0d73`, `45c7825d`, `8897ba00`, `67227bd6`, `20922e58`, all on `origin/main` and resolving under both `rmsharp/methodology` and the `KJ5HST/methodology` URL), what differs from his suggestion (point 4 is narrower than 'same file name'; point 2's fix is in the caller of `_segment`), the gate result under his interpreters, the rebase conflicts and the trimmer's number. The status block at the head of the document and section 7 are recomposed to match; sections 1 to 5 and 8 are left as the record of 2026-12-12. **Re-measured for this text, not carried over:** Test 65's scan on `47637be2:bin/tests.sh` reads one site, line 1669 (fork `main`: none); `bash -n` under 3.2.57 exits 2 at its line 1856; `bin/check-layout-literals` prints byte-identical reports under 3.9.6 and 3.12.15 (0 sites, 161 acknowledged); the trial merge of `47637be2` into `upstream/main` (`85b8d403`, unchanged) reads 4 files, 9 hunks (4, 1, 3, 1); `bin/upstream-news` read 3 threads and found 0 events by anyone but the operator. **Two intentions in the text are outward actions that still need his go-ahead when they happen** (the rebase push; `9c335f03` as its own pull request on #97), and the recommendation in section 7 is to hold the reply and post it once, with the rebase push. No cold-reader review was run: the author's scans only. Nothing was pushed, posted or sent to `KJ5HST/methodology`. **Model:** Claude Sonnet 5.5.

### 2026-12-13 · [ad hoc] S483 claim (in progress) -- rewrite the reply to the maintainer's 2026-12-12 comment on pull request #99, from S482's status block; drafted and SHOWN, not posted

Claimed after 'go', a Phase 0 report and the task picker's answer 'A: rewrite the #99 reply (Recommended)' (the other options were: merge `upstream/main` into fork `main` and rebase #99, port `9c335f03` as the #97 pull request, BL-117 Phase 1). Phase 0 (read 2026-12-13T20:2xZ): 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, S482's gate citation (27/27, results `464adb42cf09`, manifest `885231949db1`) matches `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/gate-run-output-after-fixes.txt`; `upstream-news --since 2026-12-13T01:13:27Z` read 3 threads and found 0 events by anyone but the operator (5 'referenced' entries on #99, from the operator's own pushed commit messages); #99 is the only open PR, DIRTY, one comment (the maintainer's), 0 reviews; `HANDOFFS.md` holds 3 receipts (no trim), `CHANGELOG.md` 125,626 B of 196,608 B (trigger does not fire). Deliverable: ONE rewritten reply, section 6 of `docs/planning/pr99-maintainer-comment-2026-12-12.md`, shown in full to the operator in this turn and not posted; whether to post it is asked in the NEXT turn. Out of scope: posting, any push, the rebase of #99's branch, merging `upstream/main`, the #97 port. Nothing is pushed, posted or sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 push -- fork `main` pushed to `origin` at the operator's 'Yes, push fork main (Recommended)': `5f08ec5f..f14136d7`, 23 commits, read back equal

Asked after the close-out receipt, as that receipt's next step (2) says. `origin` is `rmsharp/methodology`; nothing went to `KJ5HST/methodology` directly. Five of the pushed commit messages say `#99` (four of S481's, one of S482's), so upstream #99's timeline gains five 'referenced' entries; that was said in the question. This entry is the push record, pushed under the standing grant for ledger-only push records.

### 2026-12-12 · [ad hoc] S482 close-out -- the five blockers on #99 are fixed on fork main; 27/27 gates under bash 3.2 and Python 3.9 and under the standard interpreters on 49ccae05

Deliverable: the operator's 'A: fix #99's five blockers (Recommended)', done on fork `main` (`6e1420b9`, `10ec0d73`, `45c7825d`, `8897ba00`, `67227bd6`, `20922e58`; floors `2103bfc6`; evidence `49ccae05`); each fix's entry is below. **#99's branch is not changed, and the reply drafted by S481 is not posted:** it is stale in points 2, 4 and 5 and in its trimmer numbering, as the status block at the head of `docs/planning/pr99-maintainer-comment-2026-12-12.md` says. **Gate runs on `49ccae05`**, each in a `--no-local` clone (hooks set, commit-graph written, serial, clean tree after), saved in `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`: under `PATH=/usr/bin:/bin:/usr/sbin:/sbin` (bash 3.2.57, Python 3.9.6, Apple git 2.54.0) `27/27 pass · 0 fail · 0 unmeasured · results 464adb42cf09` (`ratchet-run-under-his-interpreters.txt`, 03:29Z to 04:02Z); under this shell's interpreters (bash 5.2.37, Python 3.12.15, git 2.56.0) the same line (`gate-run-output-after-fixes.txt`, 04:02Z to 04:28Z); the gate tables are identical row for row. **S481's handoff scored 8** (the receipt says why). **No fork-learnings row appended** (Test 65 and the cross-interpreter test enforce the lessons), so the retirement rule is not triggered. `HANDOFFS.md` holds three receipts. Nothing pushed, posted or sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 evidence -- the runs under the maintainer's interpreters, the hook check, and a status note on the #99 review

`docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`: scripts `run_ratchet.sh` (every gate in a `--no-local` clone, `his` or `default` interpreters, hard limit 90 min), `run_suite.sh` (the shell suite alone under bash 3.2 / Python 3.9 / Apple git) and `hook_after_migrate.py` (the close-out hook after a real `bin/migrate-layout --apply`, with an optional other copy of the tool as positive control); outputs `ratchet-run-first-under-his-interpreters.txt` (`2103bfc6`: 25 of 27 pass, the two shell-suite gates unmeasured), `first-run-shell-suite-death.txt` (that run's `bad substitution` at Test 38 and the jump), `suite-run-under-his-interpreters.txt` (`10ec0d73`: **716 passed, 0 failed, 0 skipped**, 03:13Z to 03:27Z) and `hook-after-migrate-output.txt` (the shipped copy blocks under 3.12.15 and 3.9.6; `upstream/main`'s copy is silent under both). **`docs/planning/pr99-maintainer-comment-2026-12-12.md`** gains a status block at its head: which blocker is fixed by which commit, that #99's branch is unchanged, and that the drafted reply (section 6, NOT posted) is now out of date in points 2, 4 and 5 and in its trimmer numbering. Measured for that note: #99's own `bin/tests.sh` has one heredoc inside `$( )`, at his line 1669. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fix 1, second part -- no heredoc inside a command substitution anywhere in `bin/tests.sh`; Test 65's rule widened to that

**Found by the first gate run under the maintainer's interpreters** (`2103bfc6`, `PATH=/usr/bin:/bin`: bash 3.2.57, Python 3.9.6, Apple git 2.54.0): 25 of 27 pass, and the two shell-suite gates are unmeasured, because the suite died without its summary line. Under bash 3.2, Test 38's `OVER38` heredoc inside `$( )` failed **at run time** (`bad substitution: no closing ')'`) although `bash -n` passed; bash 3.2 then scanned on for a closing paren, resumed about 2,000 lines later inside Test 53's code (one stray `FAIL: github sync: a '..' dest`), and exited on `S: unbound variable` (`bin/tests.sh:4720`). **Measured on probes:** bash 3.2 reads a heredoc body inside `$( )` as shell text; a backslash-quote there is a syntax error `bash -n` sees, but an odd backtick count inside double quotes either fails to parse or, as here, **mangles the body with exit 0 and a clean `bash -n`** (a one-line body that should print 3 printed nothing). So fix 1's rule (no backslash-quote in such a body) was too narrow. **Fix:** the four remaining heredocs inside `$( )` (Tests 29 twice, 38 and 60) are written to a temp file and run from there, as Test 45's was. **Test 65 rewritten:** the scan counts every heredoc opened inside `$( )` on its own line (must be 0); its control names the dirty control's opener and passes the same body through a temp file; where `/bin/bash` is bash 3, the file parses under it, and the dirty control passes `bash -n` yet answers `got:` where the clean control answers `got:3`. Still 4 assertions, so the floor 716 stands. **Red** on the committed file: 3 passed, 1 failed, naming lines 1435, 1489, 2747 and 5424 (and its `bash -n` passes: the blindness the test documents). **Green:** 4 of 4 under bash 5.2.37 and 3.2.57. The whole run under his interpreters is repeated on the commit after this one. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 floors -- four gates tightened for the tests the five fixes added: 716, 79, 284, 282

`.quality-gates.json`, note `_s482_tightening_pr99_blockers`: `tests-sh-passed` 712 to 716 (Test 65; on a machine whose `/bin/bash` is not bash 3 two of its four are one SKIP, so 714 there), `layout-unit-tests` 75 to 79, `trimmer-unit-tests` 282 to 284, `migrate-layout-unit-tests` 280 to 282. The two unit-test counts were read from their suites' runs before the edit; the shell suite's and the migration suite's are set before the runs that measure them. Tightening only: no approval needed, and the hook's `--precommit` accepts it. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fix 5 of 5 -- fork `main`'s `close_out_report.py` already follows the move; a test through the real migration holds it (the maintainer's fifth blocker on #99)

**Finding, no tool change:** the maintainer's point is about `upstream/main`'s copy (1.1.1), which names `HANDOFFS.md` by root path at `:108`, `:217` and `:264`; fork `main`'s copy (1.2.x, `a0dd2452`) resolves its ledger through the layout resolver (`starter-kit/close_out_report.py:141`), reads 0 sites in `check-layout-literals`, and `tools/test_close_out_report.py` (103 of 103 under 3.12.15 and 3.9.6) already runs the hook in both layouts on fixtures. What no test did was run it **after the real `bin/migrate-layout --apply`**. **New test, `tools/test_migrate_layout.py` `TestTheCloseOutHookAfterTheMove`:** a project with a pending receipt is migrated, the moved tool's `--hook` records the session start, the receipt is completed and committed, and a Stop with 'Done.' must be blocked with a reason naming `methodology/HANDOFFS.md`. **Green** with the shipped copy under 3.12.15 and 3.9.6; **red with `upstream/main`'s copy** put in `starter-kit/` (restored, `cmp` equal): 'the moved hook allowed a close-out with no Phase 3G report: it is silent', the maintainer's claim reproduced. So the test guards the merge of `upstream/main` into fork `main`, where the two copies meet. For #99 the fix is the port of fork `main`'s copy at the rebase, not this session's. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fix 4 of 5 -- `methodology_trim.py --reverify` reads a shard the move into `methodology/` carried; trimmer 1.11.0 (the maintainer's fourth blocker on #99)

**Cause:** a frozen proof names its shard where the trim wrote it (the legacy archive directory); `reverify` compared that path with the shard's path now, so after `bin/migrate-layout` every shard read exit 3 `[REVERIFY_SHARD_MISMATCH]`. **Fix, narrower than comparing by file name (S481's tried change):** `moved_into_new_layout` accepts exactly the migration's move (legacy archive directory to `methodology/archive/`, same name); the proof is re-derived against the paths it names, as git recorded them at the trim, and a new finding `[REVERIFY_SHARD_MOVED]` says so. Any other difference, a same-named shard in another directory included, is still refused. `TRIM_VERSION` 1.10.0 to **1.11.0** (minor, by the tool's own rule: a refusal now proceeds, one new finding code; a trim writes what it wrote). **Tests (RED-first):** `tools/test_methodology_trim.py` `TestReverifyAcrossTheLayouts`, 2 new: a committed legacy trim moved by `git mv` re-derives with exit 0 and the note names the old path (red before: exit 3); the control, the same move into `elsewhere/archive`, is refused. `tools/test_migrate_layout.py` `TestTheChecks`, 1 new, end to end: the project's own trimmer's shard re-derives before the real `migrate-layout --apply` and, after it, with the project's copy and with `starter-kit`'s (red on the unfixed trimmer: exit 3 `[REVERIFY_SHARD_MISMATCH]`; green after). **Green:** the trimmer suite 284 of 284 (2 skipped) under 3.12.15 and 3.9.6; `check-layout-literals` 0 sites under both. The floor `trimmer-unit-tests` (282) and `migrate-layout-unit-tests` (280) rise before the suite run. Distributed: an adopter's copy reads as behind until synced. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fix 3 of 5 -- the dashboard's 'pathologically deep' test accepts the right answer where the parser can read the source (the maintainer's third blocker on #99)

`tools/test_methodology_dashboard.py` `test_the_reading_ABSTAINS_rather_than_guesses` demanded `None` from `_parse_trim_ledgers` for a source with 100,000 nested `not`s on every interpreter. On 3.12 the parser gives out and the reading abstains; **on 3.9.6 the source parses** and the reading returns `['SESSION_NOTES.md']`, which is what the source says, so the test was wrong and the function right. The case leaves the abstain table for an assertion of its own: `None` or `['SESSION_NOTES.md']`, never an exception or another answer. **Red before** under 3.9 (`['SESSION_NOTES.md'] is not None`), green under 3.12; **green after** on both: the test, and the whole suite at 397 of 397 (4 skipped) under 3.9.6 and 3.12.15. The distributed dashboard and its twin are not changed, so the twin test and the floor (397) are untouched. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fix 2 of 5 -- `bin/check-layout-literals` reads f-strings the same on Python 3.9 as on 3.12 (the maintainer's second blocker on #99)

**Cause, measured on both interpreters:** before 3.12 the ast gives an f-string's literal parts the whole f-string's span, and the nodes inside its braces columns shifted off their text; at `starter-kit/context_budget.py:823` (`f"≈{r['tokens']:,} tok"`) the shifted cut landed inside the 3-byte `≈`, so 3.9 printed `cannot be scanned` and exited 2. Top-level f-string spans agree on both versions. **Fix:** `_inside_fstrings` maps every node inside an f-string to its outermost f-string, which is read once through `_segment`, its shape taken from its literal text. **Measured:** `--all` on this repository printed byte-identical reports under 3.9.6 and 3.12.15 after the fix (21 files, 0 sites, 161 acknowledged, 246 prose), equal to 3.12's report before it; 3.9 had read 157 and 235 with the error line. **Tests (RED-first), `tools/test_layout_resolver.py` `TestAnFStringReadsTheSameOnEveryPython`, 4 new:** a fixture of seven f-strings (the `≈` case, a path, a message, a two-line concatenation, a name inside the braces, a nested format spec) must give no problem and sites at exactly lines 3, 4, 6, 7, 8; and where an interpreter older than 3.12 runs (`/usr/bin/python3` on macOS, or `LAYOUT_OLD_PYTHON`), it must read the fixture and this repository's `--all` report the same as the running one, else a named skip. **Red on the unfixed scanner:** 3.9: 2 failures and 1 error of 4; 3.12: 1 failure (the cross-interpreter test). **Green after:** `tools/test_layout_resolver.py` 79 of 79 and `tools/test_sync_layouts.py` 101 of 101, each under 3.9.6 and 3.12.15. The floor `layout-unit-tests` (75) rises with the others before the suite run. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fix 1 of 5 -- `bin/tests.sh` parses under macOS's /bin/bash 3.2 again; Test 65 holds it (the maintainer's first blocker on #99)

**Cause, measured on scratch probes:** bash 3.2 cannot parse a heredoc inside `$( )` whose body holds a backslash-quote; an odd quote or a paren in such a body parses, and bash 5 parses all of them. The one such heredoc was Test 45's mutation script (`PYM45`, then `bin/tests.sh:4325`); bash 3.2 reported the error 600 lines later, at 4925. **Fix (his remedy):** the script is written to a temp file by `cat` and run from there. **Test 65 (new, RED-first):** a scan finds every heredoc opened inside `$( )` and counts the body lines holding the pair; a dirty control is named at its line and a clean control (the same body through a temp file) passes; where `/bin/bash` is bash 3 the file and the clean control parse under it and the dirty control exits 2, elsewhere that half is a named SKIP. **Red on the unfixed file** (`HEAD`'s copy): 2 passed, 2 failed (the scan names line 4329; `/bin/bash -n` exits 2). **Green after:** 4 of 4 under bash 5.2.37 and under /bin/bash 3.2.57; Test 45, whose script moved, reads 3 of 3 under both. `bash -n` and `/bin/bash -n` exit 0 on the file. The floor `tests-sh-passed` (712) is not raised here: it rises once, for all five fixes, before the suite run. Test 65 takes the number BL-117's plan names for its own new test (`docs/planning/bl117-target2-plan.md:120`); that plan's test becomes the next free number. Nothing sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S482 fold -- the trim's pointer block leaves `HANDOFFS.md`, one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

Own commit, after `959bca11` (the trim, whose shard proof reads OK, run on the committed trim: 5 records = 3 retained + 2 archived). Nothing sent to `KJ5HST/methodology`. **Dates:** the claim entry below is headed 2026-12-13, the UTC date of its Phase 0 read (01:13Z); the trimmer and this entry use the local date, 2026-12-12 (CST), as S481's entries did. The claim entry is not edited; the close-out receipt carries the local date.

### 2026-12-12 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-11.md` (2 record(s), 40,936 B → 27,407 B)

**Written by:** `methodology_trim.py` v1.10.0 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-12-10 → 2026-12-11) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-11.md`](docs/archive/HANDOFFS-through-2026-12-11.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-11.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-11.md.verify.sh)
rather than trusting a digest printed here. Live file 40,936 B → 27,407 B (−33.0%).

