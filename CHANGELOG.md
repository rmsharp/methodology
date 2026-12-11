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

---

## 2026-09

## 2026-11

## 2026-12

### 2026-12-11 · [ad hoc] S480 fold -- the trim's pointer block leaves `HANDOFFS.md`, one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

Own commit, after `b2586437` (the trim, whose shard proof reads OK, run on the committed trim). Nothing sent to `KJ5HST/methodology`.

### 2026-12-11 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-10.md` (3 record(s), 42,972 B → 21,615 B)

**Written by:** `methodology_trim.py` v1.10.0 — a tool action, not a session's judgment.
Moved the oldest **3** record(s) (2026-12-03 → 2026-12-10) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-10.md`](docs/archive/HANDOFFS-through-2026-12-10.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-10.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-10.md.verify.sh)
rather than trusting a digest printed here. Live file 42,972 B → 21,615 B (−49.7%).

### 2026-12-11 · [ad hoc] S480 evidence -- `docs/planning/pr-attention-check-2026-12-11.md`: no open pull request needs augmenting; three wait on the maintainer's answer; a 583 B nudge is drafted and NOT posted

The operator asked whether any pull request needs augmenting and for a very short nudge to the maintainer. Read, nothing written outward: all six heads and `upstream/main` (`d50ce290`) are the commits the 2026-12-02 check ended on (`git ls-remote` of the pull-request refs and `gh pr list`); `bin/upstream-news --since 2026-12-11T19:44:53Z`, read 22:41:56Z, counted 0 events by anyone but the operator; every `#N` and sha in the six live bodies was read in its sentence and none is now false (#99 names the other five open pull requests; #98's head and its withdrawn `65990cda`; #102's "#103 is open for it" and "#104 carries the change"). The gates were not re-run: no head or base moved. What waits on the maintainer: #96 (our comment of 2026-12-02 asks whether to cut the `SAFEGUARDS.md` bullet or settle it at merge), #98 (our comment of 2026-12-03 asks the `--reverify` question), #99 (its decisions 1 to 4, the third being the order against #98), and review of #102, #103 and #104; he last wrote on 2026-11-26 and last committed to `main` on 2026-10-25. The three fork-only fixes (issue 97 `9c335f03`, the SRF refusal removal `4f060d6b`, the `log.follow` fix `5f2ae332`) are on no upstream branch and stay held for a batch (his answer), so they are not an augmentation now. The draft nudge (one comment, recommended on #99, with an `@`-mention) carries no fork term (scanned: session numbers, backlog codes, 'fork', 'operator', 'session', 'plan', 'Learning': 0). Posting it is his separate go-ahead, asked after the text is shown. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-11 · [ad hoc] S480 claim (in progress) -- review the six open pull requests on `KJ5HST/methodology` for what each needs, and draft one very short nudge for the maintainer; nothing posted, nothing sent

Claimed after 'go', a Phase 0 report and the task picker's free-text answer: 'are there any PRs that we need to augment? Develop a very short text to use as a nudge to the maintainer for the PRs that need his attention. We will work on BL-117 next session'. Phase 0: 0 undocumented commits (the frontier was HEAD, `5f08ec5f`), 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0; S479's gate citation (27/27, results `8b0504c0848f`) matches `docs/planning/bl117-target2-plan-evidence/gate-run-output.txt`, and the local `.quality-gates-results.json` was not read; dashboard 72/100, 0 high risks (the snapshot rides this claim); `context_budget.py --status` reads 5 ceilings over, `starter-kit/SAFEGUARDS.md` 16,919 B of 15,386 B and the read-set total 72,497 B of 56,750 B, reported and gated by nothing. Upstream: `bin/upstream-news --since 2026-12-11T19:44:53Z` read 10 of 104 threads at 2026-12-11T22:41:56Z and counted 0 events by anyone but the operator; `upstream/main` `d50ce290`; #104 `f9af858f`, #103 `30cfc3d5`, #102 `c93f1feb` and #99 `47637be2` CLEAN at 0 comments, #98 `63f8cf28` CLEAN at 1 (ours), #96 `b4af3293` DIRTY at 3 (the last ours). `HANDOFFS.md` held five receipts before this claim and holds six with it (trim above four) and `CHANGELOG.md` read 197,855 B against its 196,608 B trigger: both trims are owed this session, each its own action after the report. The receipt stays `status: pending` until Phase 3D. `CHANGELOG: pending` until close-out.

### 2026-12-11 · [BL-117] S479 push record -- fork `main` to `origin`, `10f411dc` to `0d61744e`; the plan's decision 2 answered

The operator's words: 'Yes, push (Recommended)' and, for the plan's decision 2 (an adopter-facing speed-up, S474's batched walk), 'No, not for now (Recommended)'. 6 commits, fast-forward, read back by `git ls-remote origin` as `0d61744e`. None of the commit messages carries a hash-number reference; `bin/upstream-news` read at 2026-12-11T21:24:09Z counted 0 events by anyone but the operator since 2026-12-11T19:44:53Z (10 of 104 threads). Decision 2 is recorded in the plan's section 6 as asked and answered: the batched walk stays measured and unplanned (its Phase 3) until an adopter finds the tools slow. Decisions 1 (is Phase 1 the next build session) and 3 (upstream timing) are not asked here: 1 is the next Phase 0 picker's, 3 waits on the decision for #99. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-11 · [BL-117] S479 close-out -- a plan for BL-117 target 2: walk lazily first; 27/27 gates on 0156e032

**Deliverable:** `docs/planning/bl117-target2-plan.md`, committed `0156e032` (plan only; the tools, tests, gates and floors are unchanged; nothing was sent to `KJ5HST/methodology`; nothing is pushed). **Gates:** quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 8b0504c0848f · manifest c4cd5b45bec1, on a `--no-local` clone of `0156e03243e6` (hooks set, commit-graph written, serial, 20:54:22Z to 21:20:27Z, clean tree after): `docs/planning/bl117-target2-plan-evidence/gate-run-output.txt`. **The result in one line:** 99.5% of the 19,631 history walks the three heaviest gates start are never read, a lazy prototype ran them in 739 s against 1,300 s (561 s, 43%, one run per side, every verdict the same), and over the 12 adopter projects it saves little, so the batched walk is not planned. **Scores:** S478's handoff 9, this session 8 (receipt in `HANDOFFS.md`). **Next:** the operator's answers to a push question and the plan's decision 2 are recorded in the next entry; the Phase 0 trims of `HANDOFFS.md` (five receipts) and `CHANGELOG.md` (past its 196,608 B trigger with this entry) are the next session's, each its own action after its report.

### 2026-12-11 · [BL-117] S479 plan -- BL-117 target 2: walk lazily first, not batched; the build awaits the operator's go-ahead

**The deliverable:** `docs/planning/bl117-target2-plan.md` (about 19 KB; plan only, no tool, test, gate or floor changed, nothing sent to `KJ5HST/methodology`), with `BACKLOG.md`'s BL-117 row (+14 B, 119 B of room left under 54,000 B) and `BACKLOG-DETAIL.md`'s BL-117 body pointing at it. **The finding that changes the build order:** both tools start a history walk for every tracked file at the start of every run (`bin/status:386`, `bin/sync:516`) and read it only for a file that exists and differs from canonical (`bin/status:282`, `bin/sync:320`); in the three gates that hold the walks, 99.5% of 19,631 walks were never read. A lazy prototype (about 25 lines, no new flag, no git floor) ran those gates in 739 s against 1,300 s unpatched with every verdict the same (561 s, 43%). **The limit it states:** over the 12 adopter projects the lazy tools start 42 of `bin/status`'s 48 walks and 140 of `bin/sync`'s 288, so an adopter's own run is barely faster; S474's batched walk is what serves that, at the price of seven extra options, a git floor of 2.31 and an all-or-nothing failure, and it is not planned. **Phases:** (1) the lazy walk on fork `main`, Test 65 first and red, one session; (2) the upstream decision, dependent on #99 and #102 (both rewrite these tools), no code. Three decisions are the operator's (the plan's section 6). Checks: `check-links`, `check-backlog-anchors` and both backlog proofs exit 0.

### 2026-12-11 · [BL-117] S479 evidence (3 of 3) -- the lazy prototype over the 12 adopter projects, and an independent count of the tools' walks

Two saved outputs in `docs/planning/bl117-target2-plan-evidence/`. `adopters-output.txt`: the original and the lazy tools give identical output over the 12 adopter projects (read-only; 388 lines from `bin/status`, 12 of 12 `bin/sync --dry-run` runs), and the lazy ones start 42 of `bin/status`'s 48 walks and 140 of `bin/sync`'s 288, so it does little for an adopter's own run. `shim-check-output.txt`: a `git` shim on `PATH` counts the tools' own walks in the sync layout suite as exactly 1,800 unpatched and 7 lazy, the figures the instrumented run gave as made and read. Nothing in the repository's tools or tests changed.

### 2026-12-11 · [BL-117] S479 evidence (2 of 3) -- the lazy prototype, the 12-adopter comparison script, and the counted and timed runs of the three gates

Four new files in `docs/planning/bl117-target2-plan-evidence/`: `lazy_prototype.py` (patches a scratch clone, never this repository: a `LazyHistory` object in `bin/status`, a `LazyHistoryBlobs` object in `bin/sync`), `adopters_compare.py`, and two saved outputs. **Counted** (`walk-counts-output.txt`, a scratch clone of `58df2383` with a commit-graph file): across the sync layout suite, the migration suite and `bin/tests.sh`, 19,631 walks made and 104 read (99.5% never read); 101 tests, 280 tests and `712 passed, 0 failed, 0 skipped`. **Timed** (`timing-output.txt`, one run per side): unpatched 1,300 s, lazy prototype 739 s, same verdicts. Nothing in the repository's tools or tests changed.

### 2026-12-11 · [BL-117] S479 evidence (1 of 3) -- the scripts that count a history walk made against a walk read, and time the three gates

Four new files in `docs/planning/bl117-target2-plan-evidence/`: `instrument.py` (patches the two tools of ONE scratch clone to log a line where a walk starts and where it is read; it refuses to touch this repository), `summarize.py` (prints made against read per suite), `run_suites.sh` (clone, commit-graph, instrument, run the three gates serially, each under a hard limit) and `run_lazy.sh` (the same recipe, unpatched or with the lazy prototype). Nothing in the repository's tools or tests changed.

### 2026-12-11 · [BL-117] S479 claim (in progress) -- a plan for BL-117's target 2, one batched git-history walk in place of per-file walks; plan only, nothing built, nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and the task picker's 'Plan BL-117 target 2 (Recommended)'. Phase 0: 0 undocumented commits (the frontier was HEAD, `10f411dc`), 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0; the newest receipt's gate citation (27/27, results `e928af54b3f5`) matches `docs/planning/bl136-evidence/gate-run-output.txt` lines 5 and 36 (the local `.quality-gates-results.json` is an older run, head `2755366d`, so it neither confirms nor contradicts it); dashboard 72/100, 0 high risks (the snapshot rides this claim); `context_budget.py --status` reads the read-set total OVER (72,497 B of 56,750 B), reported and gated by nothing. Upstream: `bin/upstream-news --since 2026-12-10T21:38:47Z` read 10 of 104 threads at 2026-12-11T19:44:53Z and counted 0 events by anyone but the operator; `upstream/main` `d50ce290`; #104 `f9af858f`, #103 `30cfc3d5`, #102 `c93f1feb` and #99 `47637be2` CLEAN at 0 comments, #98 `63f8cf28` CLEAN at 1 (ours), #96 `b4af3293` DIRTY at 3 (the last ours). `HANDOFFS.md` held four receipts, so no trim; this claim makes five, so S480 trims. `CHANGELOG.md` read 190,326 B of its 196,608 B trigger. The receipt stays `status: pending` until Phase 3D. `CHANGELOG: pending` until close-out.

### 2026-12-11 · [BL-136] S478 push record -- fork `main` to `origin`, `9f387e71` to `1ed71d3d`; the upstream send is on hold

The operator's words: 'Yes, push (Recommended)' and, for sending the fix upstream, 'Hold for a batch (Recommended)'. 7 commits, fast-forward, read back by `git ls-remote origin` as `1ed71d3d`. No commit message among them carries a hash-number reference; `bin/upstream-news` read at 2026-12-11T19:31:35Z counted 0 events by anyone, me included. BL-136 stays open for the batch: `BACKLOG.md` and its detail still say the upstream decision is owed, and it is now made. Nothing was sent to `KJ5HST/methodology`. This entry's own commit follows to `origin` under the standing grant for a `CHANGELOG.md`-only push record.

### 2026-12-10 · [BL-136] S478 close-out -- `bin/sync` and `bin/status` ignore `log.follow`; 27/27 gates on `5747f3ee`

`HANDOFFS.md`: the S478 receipt is complete (self 7, predecessor 8). No fork-learnings row, so the retirement rule is not triggered. Upstream read at 21:38Z: 0 events by anyone; nothing sent to `KJ5HST/methodology`. This file is under its 196,608 B trigger: no trim. Not pushed at the time of this entry.

### 2026-12-10 · [BL-136] S478 evidence -- `docs/planning/bl136-evidence/`: the before and after run on real history, the other-walk measurement, the gate output

`quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results e928af54b3f5 · manifest c4cd5b45bec1`, on a `--no-local` clone of `5747f3ee`, 21:09:52Z to 21:37:37Z, tree clean after. Nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [BL-136] S478 record -- the backlog row reads fixed on the fork, the detail records the other walks, and `tests-sh-passed` goes 703 to 712

BL-136 stays open for the upstream decision. The floor is the nine assertions of Test 64, set before the gate run that measures it. Nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [BL-136] fix -- `bin/sync` and `bin/status` turn git's `log.follow` off on their history walks

Under the user setting `log.follow=true`, `git log` of one path lists no merge commit, so a version that exists only as a merge's result counted as a local edit. Both walks now pass `-c log.follow=false`. `bin/tests.sh` Test 64 (new, 9 assertions): 3 failed before the fix (`sync` on both merge-only versions, `status` on the side-branch one), 0 after. On this repository's history the old tools lost 35 past versions in 8 files with the setting on; the fixed ones lose 0. Not changed: other single-path walks (detail in `BACKLOG-DETAIL.md#bl-136`). Fork `main` only; nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [BL-136] S478 claim (in progress) -- under git's `log.follow=true`, `bin/sync` refuses unedited past file versions as local modifications; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and the task picker's 'Fix log.follow bug (Recommended)'. Phase 0: 0 undocumented commits (the frontier was HEAD, `9f387e71`), 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0; the newest receipt's gate citation (27/27 on `6b5dc08e`) matches `docs/planning/srf-red-removal-evidence/gate-run-output.txt`; dashboard 72/100, 0 high risks; `context_budget.py --status` reads OVER on `docs/FORK_LEARNINGS.md`, `SESSION_RUNNER.md`, `SAFEGUARDS.md` and the read-set total; `bin/upstream-news` since 2026-12-10T20:34:23Z: 10 of 104 threads read, 0 events by anyone; `upstream/main` still `d50ce290`. `HANDOFFS.md` held five receipts: trimmed and folded before this claim (`195af89d`, `c470fee5`).

### 2026-12-10 · [ad hoc] S478 fold -- the trim's pointer block leaves `HANDOFFS.md`, one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

Own commit, after `195af89d` (the trim, whose shard proof reads OK). Nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-03.md` (2 record(s), 43,692 B → 28,475 B)

**Written by:** `methodology_trim.py` v1.10.0 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-12-03 → 2026-12-03) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-03.md`](docs/archive/HANDOFFS-through-2026-12-03.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-03.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-03.md.verify.sh)
rather than trusting a digest printed here. Live file 43,692 B → 28,475 B (−34.8%).

### 2026-12-10 · [ad hoc] S477 push -- fork `main` to `origin`, `51efef4a` to `c8664ed4`

The operator's words: 'yes, push to origin'. 10 commits (the claim, the deliverable change, the fix, the docs, the retention rule, the gate floor, three evidence commits and the close-out), fast-forward, read back by `git ls-remote origin` as `c8664ed4`. No commit message among them carries a hash-number reference, so no reference note is expected on any upstream thread (not checked on the threads themselves). Nothing was sent to `KJ5HST/methodology`. This entry's own commit follows to `origin` under the standing grant for a `CHANGELOG.md`-only push record.

### 2026-12-10 · [ad hoc] S477 close-out -- the trim tool no longer refuses a trim on SRF; 27/27 gates on `6b5dc08e`

`HANDOFFS.md`: the S477 receipt is complete (self 6, predecessor 7). Gates on a `--no-local` clone of `6b5dc08efdfd`: `quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results c34b3501c532 · manifest 7494acf2e676`, 19:57:18Z to 20:34:00Z (`docs/planning/srf-red-removal-evidence/gate-run-output.txt`). Runtime smoke on real data, dry runs on the state before the 2026-12-02 `CHANGELOG.md` trim: 1.9.1 refuses (`SRF_RED`, exit 2), 1.10.0 exits 0 and would archive 90 of 150 entries (`smoke-output.txt`). No fork-learnings row, so the retirement rule is not triggered. Upstream read at 20:34Z: 0 events by anyone; nothing sent to `KJ5HST/methodology`. Not pushed at the time of this entry. Next session: `HANDOFFS.md` holds five receipts, so its retention trim is due after the Phase 0 report.

### 2026-12-10 · [ad hoc] S477 evidence (3 of 3) -- the walk outputs, and section 12 of `docs/planning/srf-red-refusal-adjudication.md`

`walk-cost-output.txt` (241 `HANDOFFS.md` shards: 9.79 s for the newest-add walk, 11.86 s for every add, 10.05 s topo-ordered, at load near 10; 37 `CHANGELOG.md` shards 1.1 to 1.6 s; no shard has more than one add) and `walk-repro-output.txt` (the lost archive event: 1 event after the trim, 0 after a delete and restore, 0 under `log.follow=true`, `[SRF_UNDEFINED]` and a dashboard `None` both times). The adjudication document gains a pointer under its title (its verdict, *the refusal stands*, is S124's and is superseded) and section 12: what 1.10.0 changed, the measured table behind the removal, why moving the refusal to the largest-drop boundary would leave it unable to fire, why "bought nothing" overstates what SRF measures, and four things it does not establish (no live retention trim yet, the `CHANGELOG.md` per-entry budget of section 11.5 (1) still owed, the sibling walks untouched, nothing sent upstream). `check-links`: OK.

### 2026-12-10 · [ad hoc] S477 evidence (2 of 3) -- the saved outputs of the SRF history and the growth measurement

`srf-history-changelog-output.txt` (10 trims since 2026-10-20, 5 faced SRF 1.00 or more against the most recent archive, 0 against the largest-drop archive), `srf-history-handoffs-output.txt` (240 trims, 123 and 2; the two are August 2026, before the retention policy) and `growth-output.txt` (`CHANGELOG.md` front matter 28,693 B with 35 pointer blocks; 152 live entries, mean 1,005 B; 7,259 B per session at a median 7 entries; 275 proof scripts 5,085,798 B, 8.9% of the 57,140,489 B tracked repository). Run from the root at `56fcd3d8`, `python3 -I`, a hard time limit, input closed; each exit 0. The first two print the figure of each row as the one the NEXT trim faced.

### 2026-12-10 · [ad hoc] S477 evidence (1 of 3) -- four scripts under `docs/planning/srf-red-removal-evidence/`

`srf_history.py` (the SRF each trim of a ledger faced, against both boundaries, using the trimmer's own `archive_events`), `growth.py` (front-matter, entry and per-session sizes; proof and shard bytes), `walk_cost.py` (three forms of the per-shard add walk, timed) and `walk_repro.py` (the dropped walk fix's defect, reproduced: the trigger's and the dashboard's archive event is lost after a shard delete and restore, and under `log.follow=true`). All four are read-only, take the checkout as an argument and run with `python3 -I`. Their saved outputs and the addendum to `docs/planning/srf-red-refusal-adjudication.md` follow in the next two commits, because a commit carries at most five files.

### 2026-12-10 · [ad hoc] S477 gate floor -- `trimmer-unit-tests` 279 to 282, measured on `4f060d6b`

`.quality-gates.json`: the gate's own command, `python3 tools/test_methodology_trim.py`, read `Ran 282 tests in 106.302s ... OK (skipped=2)` on the 1.10.0 commit. Net +3: one test removed on purpose (the refusal it pinned is gone), four added; the note `_s477_tightening_srf_refusal` says so. No other floor moves: the dashboard gate still reads 397 (its pin test changed, its count did not) and `tests-sh-passed` 703 is re-measured by the gate run.

### 2026-12-10 · [ad hoc] S477 docs -- the fork's retention rule no longer calls for `--force`: `HANDOFFS.md` front matter, `bin/check-handoff`'s note and Test 56

`HANDOFFS.md` (front matter, the retention rule): `--cut 3 --force` and "the force is warranted, not an override" become `--cut 3`, with one sentence saying trim tool 1.9.1 and earlier needed `--force` because its `SRF_RED` refusal fired on every on-schedule retention trim (BL-59), that 1.10.0 removed it, and that `--force` is still accepted and does nothing. `bin/check-handoff`: the over-ceiling note now reads `(--cut 3 at this writing)`. `bin/tests.sh` Test 56: the assertion that pinned the old note text now greps `(--cut 3 at this`, which the old text did not contain; same assertion count. Checked directly on an oversized scratch copy of the ledger: the note prints the new wording once; `check-handoff` exits 0 on the live ledger (38,190 B of 65,536 B). The full `bin/tests.sh` runs in the gate run for the last code commit. Left as history on purpose: the receipts and ledger entries of earlier sessions that say `--cut 3 --force`, and the planning documents (`srf-red-refusal-adjudication.md` and others). Nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [ad hoc] S477 docs -- the adopter-facing guidance and the dashboard comment stop describing the removed SRF refusal; `methodology_dashboard.py` 2.23.1

`FRAMEWORK_APPARATUS.md` (distributed, under the trim tool's `--check` section): the paragraph said the tool "refuses to fire" when a file has regrown what the last archive removed and that `--force` overrules it. It now defines SRF, says the tool reports it and never refuses on it (it reads 1.00 at every scheduled archive and carries no time), names the growth rate as the lever, and says what trim tool 1.9.1 and earlier did, and that `--force` is still accepted and does nothing. `tools/methodology_dashboard.py` and its byte-identical twin `starter-kit/methodology_dashboard.py`: a comment (the row that names `--check` rather than `--write`) cited the SRF refusal as a reason `--write` can decline; it now cites only the undocumented-set refusal and notes the removal. No dashboard output changes; the version goes 2.23.0 to 2.23.1 because that file's rule is to bump on any change, and `tools/test_methodology_dashboard.py` pins it twice (the module and the twin's source), both moved. Not touched: `tools/fixtures/seed-CHANGELOG-ledger-format-1.md` carries the old paragraph and is a frozen copy of an old seed format that tests read on purpose. Dashboard suite before the pin moved: 397 tests, 1 failed (`test_dashboard_version`, the pin), 4 skipped, 112 s; the pin test and its two siblings pass after. Nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [ad hoc] S477 fix -- `methodology_trim.py` 1.10.0 removes the `SRF_RED` refusal; SRF is still reported, defined on its line, and nothing acts on it

`starter-kit/methodology_trim.py`: the refusal block (was `:2668`), the `SRF_RED` constant and its "H3" wording are gone; the SRF line now says what the figure measures (the share of what that trim removed that has grown back, with no time in it) and that no trim is refused on it; the first boundary name reads "the largest-drop archive"; `--force` is accepted and ignored (its help says so), so every existing command, including the retention trim's `--cut 3 --force` and the `--reverify` clash check, still runs. A comment above the SRF computation defines SRF and records why the refusal went. `tools/test_methodology_trim.py`: the refusal test is replaced by four (a trim at SRF 1.00 or more proceeds without `--force`, exit 0; `--force` changes neither output nor exit code; the help says it is ignored; the threshold is gone), and the two-boundary test now asserts the new wording; tests first: 5 of the 6 targeted tests failed on 1.9.1 (the fixture read SRF 1.0140, `[SRF_RED]`, exit 2), all 6 pass on 1.10.0. Trimmer suite: 282 tests, 0 failed, 2 skipped (279 before), 111 s at load 6.6. Not changed here: `archive_events` and the dashboard's `_newest_archive_sha` still take the newest add of a shard, so after a delete and restore their figures drop out; with no refusal that only misprints a figure. Docs, the front matter rule, `bin/check-handoff` and the dashboard comment follow in their own commits. Nothing sent to `KJ5HST/methodology`.

### 2026-12-10 · [ad hoc] S477 deliverable changed (in progress) -- remove the `SRF_RED` refusal from the trim tool instead of fixing the newest-add walk; nothing sent to `KJ5HST/methodology`

The claim below (2026-12-07) named the walk fix. After the operator asked what SRF is, whether its trim refusal is sound, and whether the trimming rules should change, this session measured and read: `docs/planning/srf-red-refusal-adjudication.md` section 11.1 (S132) proves the refusal sits at SRF 1.0000 at every scheduled trim; against the most recent trim 5 of the last 10 `CHANGELOG.md` trims and 123 of 240 `HANDOFFS.md` trims read 1.00 or more; against the largest drop `HANDOFFS.md` reads 0.075 or less since 2026-11-13 and `CHANGELOG.md` about 0.3, so that boundary cannot refuse either; `--force` overrides only this refusal (`starter-kit/methodology_trim.py:2668`). The walk fix would have repaired a printed figure and made the refusal fire in more cases, so it is dropped; its `archive_events` and dashboard walks stay as they are. The operator answered 'yes' to making the removal this session's deliverable. This entry supersedes the claim's deliverable; it does not amend it.

### 2026-12-07 · [issue #97] S477 claim (in progress) -- fix, on fork `main`, the same newest-add walk in the trim tool's trigger (`archive_events`) and the dashboard's copy; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and the task picker's 'Fix sibling walk (Recommended)'. Phase 0: 0 undocumented commits (the frontier is HEAD, `51efef4a`), 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0; the newest receipt's citation (27/27 on `ac686cc3`, results `d8f835c72670`, manifest `6b751dc8aec0`) matches `docs/planning/issue97-evidence/gate-run-output.txt`; dashboard 72/100, 0 high risks; `context_budget.py --status` exit 2 on the same ceilings; `HANDOFFS.md` held four receipts, so no trim; this file 174,351 B; `bin/upstream-news` since 2026-12-07T20:56:00Z: 10 of 104 threads read, 0 events by anyone; `upstream/main` still `d50ce290`. Found: open PRs 98 (`63f8cf28`) and 99 (`47637be2`) each carry a trim tool numbered 1.9.0, and fork `main`'s 1.9.1 is built on 99's.

### 2026-12-07 · [ad hoc] S476 push record -- fork `origin/main` `73c08b12..9215ea13`, at the operator's 'Yes, push (Recommended)'; nothing opened or commented on in `KJ5HST/methodology`

6 commits (claim, fix, gate floor, two evidence commits, close-out), a fast-forward, pushed 21:00:25Z and read back equal with `git ls-remote`. No pushed commit message contains a `#N`; `bin/upstream-news` since 20:59Z, read at 21:00:30Z over 10 threads (issue 97 among them), counted 0 events by anyone, me included. This record is pushed on the standing grant for a `CHANGELOG.md`-only push record.

### 2026-12-07 · [issue #97] S476 close-out -- the trim proof judges the trim, not the newest add; 27/27 gates on ac686cc3

Receipt in `HANDOFFS.md` (self 6, predecessor 8). Delivered: `methodology_trim.py` 1.9.1 (`9c335f03`), the gate floor (`7bc252f2`) and the evidence (`eb085401`, `ac686cc3`, and `docs/planning/issue97-evidence/gate-run-output.txt` with this entry): quality_ratchet 27/27 pass, 0 unmeasured, results `d8f835c72670`, manifest `6b751dc8aec0`, on a clean clone of `ac686cc3`, 20:23:07Z to 20:55:22Z. The self-score reflects a fix broader than the issue asked, against a full suite run left hung for three days (a test of mine read inherited stdin, and I ended my turn waiting on a notice a hung process never sends) that the operator had to ask about. No row was added to `docs/FORK_LEARNINGS.md`; the two lessons are memory notes. Upstream read at 20:56Z: no event by anyone since 2026-12-04 16:16Z. Fork `main` only; nothing sent to `KJ5HST/methodology`.

### 2026-12-07 · [issue #97] S476 evidence, part 2 -- the reproduction scripts

`docs/planning/issue97-evidence/`: `scenarios.py` (delete and restore, revert and re-trim, a merge-only add, each with the oldest-add variant), `follow.py` and `follow2.py` (`log.follow=true`), `events.py` (the trigger's archive walk after a restore). Their 1.9.0 output is in that folder's `README.md`. Nothing sent to `KJ5HST/methodology`.

### 2026-12-07 · [issue #97] S476 evidence, part 1 -- the README and the proof sweep before and after the fix

`docs/planning/issue97-evidence/`: `README.md` (what each script shows and the unchanged tool's output), `reverify_all.py`, and its two results, `reverify-1.9.0.tsv` and `reverify-1.9.1.tsv`: 275 proofs, every column equal. The reproduction scripts follow in part 2 (five files a commit). Nothing sent to `KJ5HST/methodology`.

### 2026-12-07 · [issue #97] S476 gate floor -- `trimmer-unit-tests` 265 to 279, as measured on the fix commit

`.quality-gates.json`, with the reason in `_s476_tightening_issue97`: the suite read `Ran 279 tests ... OK (skipped=2)` on `9c335f03`. A tightening; no threshold was loosened. Nothing sent to `KJ5HST/methodology`.

### 2026-12-07 · [issue #97] S476 fix -- the trim proof judges the change that moved records into the shard, not the newest commit that added it; `methodology_trim.py` 1.9.1

<https://github.com/KJ5HST/methodology/issues/97>. The proof took `git log --diff-filter=A -1 -- <shard>`, the newest add, for the trim commit, so after a delete and restore it judged the restore commit (nothing archived, every shard record "added") and a lossy trim printed OK. It now lists every add (`--topo-order`, `log.follow=false`) and judges the newest change that took records out of the ledger and put them in this shard: the working tree against `HEAD` first, then each add against its parent, recognising records by their first two content lines so that a lossy trim is still chosen and L1/L3 report the loss. The issue's first suggestion, the oldest add, fails a case the issue did not name: a trim reverted and written again reuses the shard name, the oldest add is the reverted trim, and the second trim's loss passes (a test holds this). Also closed: a shard whose only add is a merge commit, or added after its records had left the ledger, printed OK having compared nothing, and is now a FAIL naming that no trim was found (exit 3 in a shallow clone); under the git setting `log.follow=true` a lossless trim failed because git read the new shard as a copy of the ledger. 14 tests in `TestTheProofJudgesTheTrimNotTheNewestAdd`, 11 of them red on 1.9.0 for the reason named; the frozen template fixture becomes `tools/fixtures/trim-verify-template-1.9.1.sh` and its test compares the whole proof. The test helpers `sh` and `run_trim` now give their commands `stdin=/dev/null`: the new `git hash-object --stdin` call inherited the suite's input and hung the first full run from 2026-12-04 to 2026-12-07 with no output. Trimmer suite 279 tests, 0 failed, 2 skipped (both pre-existing). Proofs already written keep the old walk; `--reverify` over all 275 here gives the same exit, figures, source and FAIL lines as 1.9.0. Not changed: the trigger's `archive_events` and the dashboard's copy of it use the same newest-add walk and drop an archive from the SRF figures after a delete and restore (measured: 1 event to 0). Fork `main` only; nothing sent to `KJ5HST/methodology`.

### 2026-12-04 · [issue #97] S476 claim (in progress) -- fix, on fork `main`, the trim proof that reads OK after a lossy trim when the shard is later deleted and restored; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and the task picker's 'Fix issue 97 (Recommended)'. Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0; the newest receipt's citation (27/27 on `7be85399`, results `8e4acdb4134a`, manifest `bc6737c51b1f`) matches `docs/planning/upstream-resync-2026-12-evidence/gate-run-output.txt` and today's gate list, and the local results file is older (S473's run); dashboard 72/100, 0 high risks; `context_budget.py --status` exit 2; `HANDOFFS.md` held three receipts and this file 168,069 B, so no trim; `bin/upstream-news` since 2026-12-03T23:19:00Z: 10 of 104 threads read, 0 events by anyone; `upstream/main` still `d50ce290`. Found: S475's receipt says the batched history walk takes about 17 minutes off a gate run; its source, `docs/planning/bl117-target2-equivalence.md` section 3, says it saves about 8 and the run would then take about 17. Measured: of 275 shards under `docs/archive/` that have a proof script, none was added by more than one commit.

### 2026-12-03 · [ad hoc] S475 push record -- fork `origin/main` `493d0f1a..ab2f7b70`, at the operator's 'Yes, push'; nothing opened or commented on in `KJ5HST/methodology`

37 commits, 9 of this session's and the 28 upstream commits merged; a fast-forward, pushed 23:58:20Z and read back equal with `git ls-remote`. The push question said the upstream commits' numbers (91 to 94, 97) were expected to add no reference note, unverified; checked after the push: the timelines of those five threads hold no event of any kind at or after 23:57Z (read about four minutes after), and `bin/upstream-news` at 00:01:50Z (2026-12-04) counted 0 events by anyone on the 10 threads it read. This record is pushed on the standing grant for a `CHANGELOG.md`-only push record.

### 2026-12-03 · [ad hoc] S475 close-out -- `upstream/main` `d50ce290` is merged into fork `main`; 27/27 gates on `7be85399`

Receipt in `HANDOFFS.md` (self 7, predecessor 8). Delivered: the merge `a7022c99` of the 28 upstream commits, verified by `bin/tests.sh` 703/0 before and after and the 27 gates 27/27, 0 unmeasured, results `8e4acdb4134a`. The fork's trim tool, its tests and fixture now equal pull request 99's head files. Entries for the merge, the two trims and folds, the claim, the push and the evidence are below. No row was added to `docs/FORK_LEARNINGS.md`. The self-score reflects a first task recommendation that did not survive the operator's question, a Phase 0 account of what the fork lacked that missed upstream's 1.8.0, and one reason offered for merging now (newer proofs might read differently) that checked out empty. Local `main` is not yet pushed past `493d0f1a`; the push question follows. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-03 · [ad hoc] S475 evidence -- after the merge the 27 gates read 27/27 on `7be85399` and `bin/tests.sh` 703 passed; the merged trim tool re-derives all 275 archive proofs with the same verdicts as the old one

Saved in `docs/planning/upstream-resync-2026-12-evidence/`. `bin/tests.sh`: 703 passed, 0 failed, 0 skipped both at `5c5bef63` (before) and at `7be85399` (after), in `--no-local` clones; the sorted assertion lines differ only in data (one more shard, a smaller live receipts file, test-made commit ids). `quality_ratchet.py --run` at `7be85399`: 27/27 pass, 0 fail, 0 unmeasured, results `8e4acdb4134a`, manifest `bc6737c51b1f`, 22:42:42Z to 23:17:05Z on a machine loaded by another project's test runs (load average up to 98 seen), tree clean after. `--reverify` over every `docs/archive/*.verify.sh`: 272 exit 0, 1 exit 4 (`HANDOFFS-through-2026-08-02`), 2 exit 1 (`HANDOFFS-through-2026-08-09`, `-08-25`), identical under the pre-merge and merged tools, so upstream's 1.8.2 review fixes changed no verdict in this repository; that was one of the reasons given to the operator for merging now. `BACKLOG.md`, the BL-11 row: its count of fork codes re-measured with its own command, 22 in the trim tool on fork `main` (was written 25) and 22 on `upstream/main` (19), 6 in `quality_ratchet.py` (5); byte length unchanged. Read-only upstream check at 23:19Z (`bin/upstream-news` since 21:57Z, 10 of 104 threads read): no event by anyone; `upstream/main` still `d50ce290`; #104, #103, #102, #99, #98 CLEAN and #96 DIRTY at unchanged heads and comment counts. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-03 · [ad hoc] S475 fold -- the second trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block became the index table's new last row, for `HANDOFFS-through-2026-12-02-2.md` (6 records, v1.9.0). Own commit, as the index's rule says (fork Learning #58). It follows the trim `c33adb9e`, run after the merge so that upstream's five receipts leave the live file again (the shard holds S472 and upstream's S44 to S40, read from their `session:` lines; the live file keeps S475, S474 and S473; 45,480 B to 23,129 B before the fold). The shard's `.verify.sh`, written by the merged 1.9.0 tool, read OK after the trim commit. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-03 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-02-2.md` (6 record(s), 45,480 B → 23,129 B)

**Written by:** `methodology_trim.py` v1.9.0 — a tool action, not a session's judgment.
Moved the oldest **6** record(s) (2026-10-18 → 2026-12-02) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-02-2.md`](docs/archive/HANDOFFS-through-2026-12-02-2.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-02-2.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-02-2.md.verify.sh)
rather than trusting a digest printed here. Live file 45,480 B → 23,129 B (−49.1%).

### 2026-12-03 · [ad hoc] S475 merge -- `upstream/main` `d50ce290` merged into fork `main` (28 commits: the maintainer's merges of pull requests 92 and 94, with the v4.2 release text); nothing sent to `KJ5HST/methodology`

Merge base `f34769f3`; six files conflicted. `starter-kit/methodology_trim.py` and `tools/test_methodology_trim.py` are byte for byte the files at pull request 99's head `47637be2`, where this fork had already combined upstream's 1.8.2 with its folder-layout work (version 1.9.0), with `tools/fixtures/trim-verify-template-1.8.2.sh` replacing `-1.7.0.sh`. Checked against a three-way merge from upstream's 1.7.0 (`972eb2cd`): that mechanical result fails 3 of the 4 tests in `TestReverifyAcrossTheLayouts` (`--reverify` refuses a proof written for a ledger under `methodology/`, exit 3), which the files taken pass 4 of 4; otherwise the code differs in the version number, comments and message strings that no longer name this fork's plan codes. `.quality-gates.json`: the `trimmer-unit-tests` floor, 222 here and 227 upstream, is 265, as measured; 27 gates, none removed, no other threshold moved. `FRAMEWORK_APPARATUS.md`: upstream's wording in both paragraphs. `CLAUDE.md`: the fork's side; the v4.2 entry went verbatim to `docs/RELEASE_HISTORY.md`. `CHANGELOG.md` and `HANDOFFS.md`: rebuilt from both parents with `docs/planning/upstream-resync-2026-10-evidence/fold-ledger.py` (32 upstream entries and 5 receipts, S40 to S44, added; checked: no fork entry or receipt changed, none duplicated). `README.md` merged by itself. A correction to this session's Phase 0 report: the fork's trimmer 1.8.1 was not upstream's 1.8.1, so besides upstream's 1.8.2 review fixes the fork also lacked upstream's 1.8.0, the diff of record 0 in a proof. Before this commit: 265 trimmer tests (2 skipped) and 397 dashboard tests pass; `check-layout-literals`, `check-links`, `check-learnings`, `check-ledger`, `check-handoff --all --allow-pending` and `check-backlog-anchors` exit 0. The pre-merge baseline of `bin/tests.sh` at `5c5bef63` read 703 passed, 0 failed.

### 2026-12-03 · [ad hoc] S475 claim (in progress) -- merge `upstream/main` `d50ce290` (28 commits) into fork `main`; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and a picker of two questions. The task question was answered with a question ('Why is option 1 preferred over 2'; option 1 was a fix for upstream issue 97, option 2 this merge) and the push question with 'Yes, push (Recommended)'. The answer reversed the ranking after checking it, and the operator then chose 'merge'. Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, the newest receipt's citation (27/27 at `92e8dd48`, results `d706bf2d1218`) matches the saved output in `docs/planning/bl117-target2-evidence/gate-run-output.txt` (the root results file is S473's, S474 having run in a clone), dashboard 72/100 and 0 high risks (the snapshot rides this claim), `context_budget.py --status` exit 2. Upstream, read 21:57Z with `bin/upstream-news --since 2026-12-03T21:00:00Z`: 10 threads of 104 read, no event by anyone; the six open pull requests' heads, merge states and comment counts equal S474's baseline. Reproduced for the picker and not fixed: upstream issue 97 with its own script (the proof exits 1 after a lossy trim and 0 once the shard is deleted and restored, on the fork's trimmer and on upstream `main`'s) and BL-136 (under `log.follow=true`, 52 of 104 commits and 0 of 52 merges for `starter-kit/SESSION_RUNNER.md`; the setting is not set here).

### 2026-12-03 · [ad hoc] S475 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the index table's new last row, for `HANDOFFS-through-2026-12-02.md` (2 records, v1.8.1). Own commit, as the index's rule says (fork Learning #58). It follows the trim `69f3659a` (five records to three: the shard holds S471 and S470, read from their `session:` lines, and the live file keeps S474, S473 and S472; 54,536 B to 32,991 B before the fold). The shard's `.verify.sh` read OK after the trim commit. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-03 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-12-02.md` (2 record(s), 54,536 B → 32,991 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-12-02 → 2026-12-02) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-12-02.md`](docs/archive/HANDOFFS-through-2026-12-02.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-12-02.md.verify.sh`](docs/archive/HANDOFFS-through-2026-12-02.md.verify.sh)
rather than trusting a digest printed here. Live file 54,536 B → 32,991 B (−39.5%).

### 2026-12-03 · [ad hoc] S475 push record -- the fork's `origin/main` fast-forwarded from `74ecd886` to `493d0f1a` at the operator's go-ahead (15 commits), read back equal; this record stays local

Pushed at the Phase 0 picker's answer 'Yes, push (Recommended)', before any claim: the same picker's task question was answered with a question about the ranking, so no task is claimed yet. `git push origin 493d0f1a987ae4df87a39b24fc9e96dce003b613:refs/heads/main`, a fast-forward, read back with `git ls-remote` as that sha; `origin/main..main` then read 0. Checked first: none of the 15 messages carries a hash-number, a `GH-` form or an upstream issue or pull-request link. Nothing else was sent anywhere. The record is held back from `origin` because the tree also holds today's unstaged `dashboard_history.jsonl` line.

### 2026-12-03 · [BL-117] S474 close-out -- one batched walk gives the tools' own answer; BL-136 raised; the 27 gates read 27/27 on 92e8dd48

Deliverable: `docs/planning/bl117-target2-equivalence.md`. Yes: with the flags it names, one `git log` walk per form gives `bin/status` and `bin/sync` the per-file walks' histories, and the three gates where the walks cost the most take 691 s instead of 1,173 s with a scratch-clone prototype. New item BL-136 (`log.follow=true` makes `bin/sync` refuse unedited past versions; not fixed). Neither tool changed; nothing sent to `KJ5HST/methodology`; read at 21:03Z, nothing there by anyone else. Receipt completed in `HANDOFFS.md`, which now holds five: the next session trims.

### 2026-12-03 · [BL-117] S474 report -- final accuracy pass on four sentences

Which gates were timed ("where the walks cost the most", not "that call the tools"), what a commit-graph file takes off each form (about 40% of the per-file runs, at most 0.05 s of the batched ones), and two wordings.

### 2026-12-03 · [BL-117] S474 gate run -- 27/27 on a clean clone of `92e8dd4871e7` with the commit-graph step, 24 min 49 s

`quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results d706bf2d1218 · manifest d25d33533e5f`; saved as `docs/planning/bl117-target2-evidence/gate-run-output.txt`. The previous session's run without the step read 29 min 40 s. The report's estimate for a run with the batched walk becomes about 17 minutes (arithmetic, not measured).

### 2026-12-03 · [BL-117] S474 learning -- fork Learning 110: compare under the user's git settings one at a time, and watch the old answer too

Appended to `docs/FORK_LEARNINGS.md`. No row retired: none qualifies under the retirement rule (rows 52, 53 and 109 considered: no gate or test enforces their lessons, no later row states them as generally, and their artifacts still exist).

### 2026-12-03 · [BL-117] S474 -- the BL-117 body records the suite results

### 2026-12-03 · [BL-117] S474 results -- with the batched walk the three gates that call the tools pass and take 691 s instead of 1,173 s

Saved: `suite-timings-output.txt` and `timing-output.txt` (now three timing passes), in `docs/planning/bl117-target2-evidence/`. The first build of the prototype put its code in a new file and `bin/tests.sh` read 664 passed, 39 failed (`ModuleNotFoundError` in the throwaway checkouts the tests build); `prototype.py` now embeds the code in the two tools, from the same base commit, and all three pass: 101, 280 and 703. The report's sentence that a commit-graph file does not help the batched walk was too strong and is corrected (without the file `bin/status` read 0.13 to 0.18 s). Neither tool in this repository is changed.

### 2026-12-03 · [BL-117] S474 report -- target 2 holds; the `log.follow` defect becomes BL-136

`docs/planning/bl117-target2-equivalence.md` states the answer, the flags, the coverage and the limits; the S470 profile points to it; the BL-117 row and body record it. New row and body **BL-136** (`log.follow=true` makes `bin/sync` refuse unedited past versions; not fixed). To keep `BACKLOG.md` under its 54,000 B gate (now 53,980 B), the BL-91 row loses its growth figures and a sentence about a planning session long since held; the BL-91 body already carries the figures.

### 2026-12-03 · [BL-117] S474 results -- Apple's git agrees on the real history, and one run of each tool is 7 to 18 times shorter with the batched walk

Saved outputs: `history-output-git-2.54.0.txt` (git 2.54.0, all sections but the all-paths one: the same figures as 2.56.0 from section 4 on) and `timing-output.txt` (medians of 7 alternated runs against an empty project: `bin/status` 2.480 s to 0.134 s, `bin/sync --dry-run` 1.375 s to 0.108 s; with a commit-graph file 1.462 to 0.135 and 0.775 to 0.108; load 22 falling to 14). `prototype.py`'s timing now alternates the two clones.

### 2026-12-03 · [BL-117] S474 results -- the batched walk is not moved by `log.follow=true` even when given one file

`settings_controls.py` gains that case (SESSION_RUNNER.md alone: 104 full-walk commits with the setting off and on) and its saved output is regenerated.

### 2026-12-03 · [BL-117] S474 results -- the signature flag is needed too, and under `log.follow=true` the tools' full walk lists no merge commit

`docs/planning/bl117-target2-evidence/settings_controls.py` and its saved output. With `log.showSignature=true` the batched walk differs from the tools in 52 places if `--no-show-signature` is left out, 0 with it (42 of the 63 signed commits are listed from HEAD); the tools' own answer does not move. With `log.follow=true` the tools' full walk loses all 416 (commit, source) merge entries over the 24 tracked sources and gains none; the first-parent walk is unchanged.

### 2026-12-03 · [BL-117] S474 results -- the batched walk matches on a blob-less partial clone and over the twelve adopter projects; the `log.follow` effect reproduced on upstream's own tools

Saved outputs: `partial-clone-output.txt` (0 differences; the batched walk fetched 0 blobs, the tools' own walks 554), `verdicts-output.txt` (prototype against the real tools over the 12 adopter projects, read-only: `bin/status` output identical, `bin/sync --dry-run` identical for 12 of 12) and `follow-setting-output.txt` (under `log.follow=true`, `bin/sync` stops accepting 34 past versions in 7 files on this fork and 10 in 6 files on upstream `main` `d50ce290`; `-c log.follow=false` on the walk restores every source). Nothing is fixed here.

### 2026-12-03 · [BL-117] S474 results -- on 8,000 generated histories and on the real one (git 2.56.0) the batched walk gives the tools' answer; the one difference is the `log.follow` setting

Saved outputs in `docs/planning/bl117-target2-evidence/`: `fuzz-output-git-2.56.0.txt` (6,000 histories, 214,637 (commit, blob) pairs, 60,477 merges: 0 differ), `fuzz-output-git-2.54.0.txt` (2,000 more with Apple's git: 0 differ), `history-output-git-2.56.0.txt` (8 named tips, all 114 merge commits as tips, all 1,871 paths ever, commit-graph files, shallow clones, user settings: 0 differ except under `log.follow=true`, where the tools' own answer moves).

### 2026-12-03 · [BL-117] S474 evidence -- three more scripts: a blob-less partial clone, the `log.follow` side finding, and a prototype patched into a scratch clone only

`partial_clone.py` (same answers; counts the blobs each method fetches), `follow_setting.py` (under the git setting `log.follow=true` the tools' own per-file walks list fewer commits and `bin/sync` refuses an unedited past version; `-c log.follow=false` on the walk restores them) and `prototype.py` (patches the batched walk into a scratch clone, never this repository, then compares `bin/status` and `bin/sync --dry-run` over the twelve adopter projects and times them). `compare_history.py` gains one docstring sentence saying why it exits 1.

### 2026-12-03 · [BL-117] S474 evidence -- the harness for target 2: a batched walk compared with the tools' own walk functions on real and generated histories

`docs/planning/bl117-target2-evidence/`: `walks.py` (the candidate: one `--full-history` walk with one diff per merge parent and one `--first-parent` walk, both `--raw`, so the blob comes with the path; the reference imports `local_history` from `bin/status` and `local_history_blobs` from `bin/sync`), `compare_history.py` (named tips, every merge commit as a tip, every path ever touched, broken forms as controls, commit-graph files, shallow clones, user git settings) and `fuzz.py` (random repositories written with `git fast-import`). No file outside that directory and this ledger changed; the two tools are untouched.

### 2026-12-03 · [ad hoc] S474 push record -- the fork's `origin/main` fast-forwarded to `74ecd886` at the operator's tick (10 commits), read back equal; this record stays local

Pushed at the Phase 0 picker's go-ahead 'Push main to my fork', after this session's claim commit and without it: `git push origin 74ecd886:refs/heads/main`, `98133230..74ecd886`, a fast-forward, read back with `git ls-remote` as `74ecd886c65419dd2060ebf375f1b792aab98636`. One side effect, named in the question: one of the 10 commit messages mentions pull request 58, so GitHub adds a `referenced` entry to that closed upstream pull request. Nothing else was sent to `KJ5HST/methodology`.

### 2026-12-03 · [BL-117] S474 claim (in progress) -- show whether one batched `git log` walk gives `bin/status` and `bin/sync` the same per-file histories as their separate walks; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and one picker of two questions: the deliverable ('Speed-up proof (Recommended)'; the other options were a plan for the trim proofs, two flaky upstream tests and a better upstream read-back) and the go-aheads, two ticked ('Push main to my fork', 'Speed up gate runs': `git commit-graph write --reachable` in the throwaway gate-run clone). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, the newest receipt's citation (27/27 at `2755366d`, results `60308d9afb25`) matches the results file, dashboard 72/100 and 0 high risks (the snapshot rides this claim), `context_budget.py --status` exit 2. Upstream: `upstream/main` `d50ce290`; `bin/upstream-news --since 2026-12-03T08:00:00Z` read 10 threads of 104 and 0 events by anyone but the operator. `HANDOFFS.md` held four receipts, so no trim. The receipt stays `status: pending` until Phase 3D. `CHANGELOG: pending` until close-out.

### 2026-12-03 · [BL-135] S473 close-out -- `bin/upstream-news` chooses its own threads; the 27 gates read 27/27 on 2755366d

The fork's 27 gates read 27/27 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `2755366dc36b` (results `60308d9afb25`, manifest `d25d33533e5f`; 2026-12-03T08:26:00Z to 08:55:40Z, 29 min 40 s; `tests-sh-passed` 703 against its floor of 703; `upstream-news-unit-tests` 55). At 08:56Z the fixed tool listed no event by anyone but the operator, from 00:00Z and also since 2026-11-26T20:19:23Z (10 threads of 104 read). The receipt scores the predecessor (S472) 8 and this session 7: the push question said nothing would be sent upstream, which was wrong, and the first correction undercounted. No row was appended to the fork's learnings. Not done and not asked: pushing local `main` again. Nothing was sent to `KJ5HST/methodology` by this session other than the reference entries the push created, recorded in the two correction entries below.

### 2026-12-03 · [ad hoc] S473 second correction -- the push added 48 `referenced` entries on seven upstream threads, not 38 on six: ten more are on pull request 58

The count in this session's first correction read only #93 and #95 to #104. Reading the numbers the pushed commit messages name found one more: ten commits cite the fork's learning row as 'Learning #' + '58', and GitHub linked each to upstream pull request 58 (closed, the operator's own). Full count: 48 entries, 37 distinct commits, on #58 (10), #96 (14), #98 (4), #99 (9), #102 (5), #103 (4) and #104 (2); the rows are added to `docs/planning/bl135-evidence/push-reference-entries-2026-12-03.tsv`. #58 carries entries from earlier days too. So a number written for a fork document still links upstream; a commit message that is not meant to mark an upstream thread should not write '#' before it. This session's fold commit `4a7bcae1`, not yet pushed, names that row the same way and will add one more entry when pushed.

### 2026-12-03 · [BL-135] S473 backlog -- the item's row and body record the fixed blind spot; the live before-and-after output saved

`docs/planning/BACKLOG.md` (the BL-135 row gains 'FIXED S473'; part 2, the two flaky upstream tests, stays open and is the operator's), a paragraph at the end of the item's body in `BACKLOG-DETAIL.md`, and `docs/planning/bl135-evidence/upstream-news-before-after-2026-12-03.txt`: against the same live data at 08:24Z the previous code read 0 threads and counted 1 event, the fixed code read 10 of 104 and counted 52; neither listed an event by anyone else. Fork only; nothing sent to `KJ5HST/methodology`.

### 2026-12-03 · [BL-135] S473 evidence -- GitHub's filtered listings compared with full ones over eight windows; eight planted bugs in the thread selection, all caught

`docs/planning/bl135-evidence/since-filter-compare.py` and its output (read 2026-12-03T08:24Z; 104 issues and pulls, numbers without a gap): `issues?since=` omitted threads in six of eight windows (#99 even from 2026-11-01; none from 2026-10-01 or 2026-08-01); the conversation-comment listing omitted nothing in any; the inline one omitted nothing, and only the 2026-08-01 window held its two comments. `mutate-thread-selection.py` and its output: 8 planted bugs, 0 survived, tool restored exactly; the eleven of 2026-11-30 (`mutate-upstream-news.py`) were also re-run on the new code, 0 survived. Cause on GitHub's side not known. Fork only; nothing sent to `KJ5HST/methodology`.

### 2026-12-03 · [BL-135] S473 fix -- `bin/upstream-news` chooses its threads from the full listing, not from GitHub's `issues?since=`; 47 -> 55 tests, floor tightened

At 08:12Z `issues?state=all&since=2026-12-03T00:00:00Z` returned nothing although #98, #99 and #102 each showed an `updated_at` of about 03:50Z, so the tool read 0 threads, 0 timelines and 0 description edit records and printed no event by anyone else. It now lists every issue and pull request with no `since=` (104 today) and reads each open one, plus each closed one whose own `updated_at` is at or after the window start (10 today; every open one because a cross-reference does not move `updated_at`). The `read:` line gives the threads read out of those listed. The two comment listings are unchanged. Tests first: 10 of 55 failed against the previous code; 55 pass after. Gate `upstream-news-unit-tests` 47 -> 55. Fork only (canonical-only, in no manifest); nothing sent to `KJ5HST/methodology`. Not read, by design: an event on a closed thread that leaves its `updated_at` older than the window.

### 2026-12-03 · [ad hoc] S473 correction -- the push to the fork added 38 `referenced` entries on six upstream pull request threads; the push record's 'Nothing sent to `KJ5HST/methodology`' is wrong in effect

The push of `28c34968..98133230` (record `2f8d0e87`, above) changed no comment, description or branch on `KJ5HST/methodology`, but GitHub added 38 `referenced` timeline entries under the operator's name, from commit messages that name upstream threads: #96 14, #98 4, #99 9, #102 5, #103 4, #104 2, created 2026-12-03T08:18:02Z to 08:18:04Z, from 27 distinct commits, every one inside the pushed range. The rows are in `docs/planning/bl135-evidence/push-reference-entries-2026-12-03.tsv`, read from each thread's timeline. Entries of the same kind are dated on several earlier days too (on #95, #96, #98, #99 and #102, among them 2026-11-28), so earlier push records that say nothing was sent share the gap. The picker option that asked for this push also said nothing would be sent there; the session told the operator once the entries were seen, in the run of the fixed `bin/upstream-news`. Nothing was done about the entries. For later sessions: a request to push says that upstream threads named in commit messages will gain reference entries.

### 2026-12-03 · [BL-135] S473 claim (in progress) -- fix `bin/upstream-news`: it must not report from an incomplete thread list; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and one picker of three questions: the deliverable ('Fix upstream-news'), the forced `HANDOFFS.md` trim ('Yes, trim now', done as `6dde743f` and `4a7bcae1`) and two optional acts, both ticked (the push to the fork, record `2f8d0e87`; the live text of pull request #104 printed, title and body equal to the committed draft). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, the newest receipt's citation (27/27 at `97468e9d`, results `6a2d1f12f76e`) matches the results file, dashboard 72/100 and 0 high risks (the snapshot rides this claim), `context_budget.py --status` exit 2. Upstream: `upstream/main` `d50ce290`; no event by anyone but the operator since 2026-12-03T00:00Z, read from each thread's timeline and the description-edit records. The finding that makes the task: `bin/upstream-news --since 2026-12-03T00:00:00Z` read 0 threads at 08:12:41Z although #98, #99 and #102 each showed an `updated_at` of about 03:50Z.

### 2026-12-03 · [ad hoc] S473 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-30 → 2026-11-30 | HANDOFFS-through-2026-11-30.md | v1.8.1 |`, inserted under the index table's last row. Own commit, as the index's rule says (fork Learning #58). It follows the trim `6dde743f` (five records to three: the shard holds S469 and S468, read from their `session:` lines, and the live file keeps S472, S471 and S470; 62,028 B to 38,110 B before the fold). The shard's `.verify.sh` read OK before and after the trim commit. Run at the operator's picker answer 'Yes, trim now'. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-03 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-30.md` (2 record(s), 62,028 B → 38,110 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-30 → 2026-11-30) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-30.md`](docs/archive/HANDOFFS-through-2026-11-30.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-30.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-30.md.verify.sh)
rather than trusting a digest printed here. Live file 62,028 B → 38,110 B (−38.6%).

### 2026-12-03 · [ad hoc] S473 push record -- the fork's `origin/main` fast-forwarded to `98133230` at the operator's tick (88 commits, `28c34968..98133230`); read back equal

The operator's picker answer at Phase 0 included 'Push main to my fork'. Before: `origin/main` `28c3496848585d01269f85975e3d95eb5c1c040b` (live and fetched), local 88 ahead and 0 behind, `git merge-base --is-ancestor` yes; a search of the added lines for token- and private-key-shaped strings read 0 (a planted sample was found by the same pattern), and the only email-shaped strings outside GitHub's own forms were `example.invalid` fixtures. `git push origin 98133230bd308fa49173b167826ee8039d772c1e:refs/heads/main` to `rmsharp/methodology` (the fork, not `KJ5HST/methodology`); `git ls-remote` read the same sha. One tracked line was uncommitted (this Phase 0's `dashboard_history.jsonl` snapshot) and was not part of the push. This entry stays local. Nothing sent to `KJ5HST/methodology`.

### 2026-12-02 · [ad hoc] S472 close-out -- the six open upstream pull requests are checked; #99 and #102 descriptions edited and a comment posted on #98, each read back; the 27 gates read 27/27 on 97468e9d

The fork's 27 gates read 27/27 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `97468e9d80f7` (results `6a2d1f12f76e`, manifest `8d13a856c1c6`; 2026-12-03T03:51:36Z to 04:21:40Z, 30 min 4 s; `tests-sh-passed` 703 against its floor of 703). At 04:21:53Z nothing had arrived upstream from anyone else; #98 stood at 1 comment, the operator's. The receipt scores the predecessor (S471) 9 and this session 8. One correction to this ledger: the four checkpoint entries of this session headed `[BL-130] S472 checkpoint` carry the wrong tag (the check of all six pull requests is not that item's work); they stay as committed. Not done and owed: the `HANDOFFS.md` trim (five receipts; the next session's, before its claim), the push of local `main`, the commit-graph step in the gate-run clone. The three outward actions of the session are the three entries below; nothing else was sent to `KJ5HST/methodology`.

### 2026-12-02 · [ad hoc] S472 -- comment POSTED on upstream pull request #98, read back identical

One outward action, the third of three on the operator's word 'all' after the exact texts were shown at the end of a turn: <https://github.com/KJ5HST/methodology/pull/98#issuecomment-7366993934> (2026-12-03T03:50:34Z, 816 B, sha256 `f80ca1202b5e`; saved as `docs/planning/pr-attention-evidence/pr98-comment-posted.md`). It tells the maintainer the rework they asked for on issue #100 is done (head `63f8cf2`), asks the one decision (their first follow-up on #94: should `--reverify` report a file outside the ledger table and carry on, or refuse with exit 3) and states the conflict with #99. Before it: #98 open at `63f8cf28` with no comment. After it: 1 comment, head unchanged.

### 2026-12-02 · [ad hoc] S472 -- description of upstream pull request #102 EDITED, read back identical

One outward action: `gh api -X PATCH` of the body only (2026-12-03T03:50:23Z, 12,025 B, sha256 `c42a6c29ec1b`, equal to `docs/planning/pr-attention-evidence/pr102-body-proposed.md`). Two passages: #103 is named as open for issue #95, and the sentence saying finding 4 of #100 waits on a question to the maintainer now says they answered it and #104 carries the change. The live body equalled the copy the draft was derived from immediately before; title and head `c93f1feb` unchanged.

### 2026-12-02 · [ad hoc] S472 -- description of upstream pull request #99 EDITED, read back identical

One outward action: `gh api -X PATCH` of the body only (2026-12-03T03:50:12Z, 22,000 B, sha256 `44a4a1bb2a0f`, equal to `docs/planning/pr-attention-evidence/pr99-body-proposed.md`). Three passages: the other open pull requests are named (#96, #98, #102, #103, #104), #98's head is `63f8cf2` in both places, and decision 3 describes #98's two commits and the withdrawn one, adds that GitHub also shows `CHANGELOG.md` conflicting with #96, and that #102, #103 and #104 merge cleanly. The live body equalled the copy the draft was derived from immediately before; title and head `47637be2` unchanged.

### 2026-12-02 · [ad hoc] S472 -- the check of the six open upstream pull requests is written: #98, #99 and #102 need attention; drafts not sent

The check is written up in `docs/planning/pr-attention-check-2026-12-02.md`. Three pull requests need attention: #98 (the rework the maintainer asked for on issue #100 is done and no comment says so; its description holds one decision for them), #99 (its description still cites the head of #98 from before the force-push, three commits there and two other open pull requests) and #102 (one sentence says finding 4 of #100 waits on a question the maintainer has answered). #96, #103 and #104 need nothing. Upstream's own gates, run serially at `main` and all six heads in fresh clones of a mirror fetched from GitHub: 12/12 at `main`, #104, #103, #102 and #98, 13/13 at #96, 18/18 at #99, no failure, none unmeasured; every gate result and test count a description states for its head matches; #99's shell suite re-run reads 302 passed, 0 failed, 0 skipped. The comment draft for #98 gained one clause about #96. Nothing was posted or edited on `KJ5HST/methodology`.

### 2026-12-02 · [BL-130] S472 checkpoint -- the proposed descriptions of #99 and #102 (not sent)

The two proposed descriptions, derived from the live ones saved in the previous commit by `build-description-edits.py`. Not sent.

### 2026-12-02 · [BL-130] S472 checkpoint -- drafts for #98, #99 and #102 (not sent)

DRAFTS, not sent: a comment for #98 (the rework the maintainer asked for on #100 is done; one decision of theirs is open) and proposed descriptions for #99 (three passages: it still cites the head of #98 from before the 2026-11-28 force-push and three commits there) and #102 (two passages: one says finding 4 waits on a question the maintainer has answered), each beside the live text it was derived from. Each is outward and needs the operator's go-ahead.

### 2026-12-02 · [BL-130] S472 checkpoint -- threads, budget at heads and merge matrix of the open pull requests

Outputs, read only: who spoke last on each open pull request and issue (23:55Z: #96's last comment is the operator's; #95 and #100 end on the maintainer's of 2026-11-26; #104, #103, #102, #99 and #98 have no comment); upstream's own budget tool at each head (only #96, and `main` merged with it, read OVER); and the merge matrix (#98 conflicts with #99 in 3 files and 5 regions at the new head as at the old; #99 with #96 in 2 files and 3 regions under the union driver, with `CHANGELOG.md` added as GitHub sees it).

### 2026-12-02 · [BL-130] S472 checkpoint -- the scripts of the open-pull-request check; nothing sent to `KJ5HST/methodology`

Checkpoint of the S472 check: `docs/planning/pr-attention-evidence/` gets `merge-matrix.py` (conflicts between every pair of open heads as GitHub sees them, attributes off), `gates-at-heads.sh` (upstream's own gates at each head, serially, in fresh clones of a mirror fetched from GitHub) and `build-description-edits.py` (the proposed descriptions of #99 and #102 derived from the live ones by exact replacements; posts nothing). Nothing sent to `KJ5HST/methodology`.

### 2026-12-02 · [ad hoc] S472 claim (in progress) -- check the six open upstream pull requests for anything that needs attention; draft any reply owed; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a Phase 0 report and two single-question pickers: the deliverable ('Check all six PRs') and the forced `CHANGELOG.md` trim ('Yes, trim now', done first as `a75d6f03`, 203,981 B to 98,368 B, shard proof OK). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, the newest receipt's citation (27/27 at `8012e040`, results `6a2d1f12f76e`) matches the results file, dashboard 72/100 and 0 high risks (the snapshot rides this claim), the budget tool OVER as before. Upstream read live at 23:24Z: `upstream/main` `d50ce290`; #104, #103, #102, #99, #98 OPEN/CLEAN at 0 comments and 0 reviews; #96 DIRTY at 3 comments, the last the operator's.

### 2026-12-02 · [ad hoc] Ledger trim: `CHANGELOG.md` → `docs/archive/CHANGELOG-through-2026-11-28.md` (90 record(s), 203,981 B → 98,368 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **90** record(s) (2026-11-14 → 2026-11-28) out of [`CHANGELOG.md`](CHANGELOG.md) into
[`docs/archive/CHANGELOG-through-2026-11-28.md`](docs/archive/CHANGELOG-through-2026-11-28.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/CHANGELOG-through-2026-11-28.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-28.md.verify.sh)
rather than trusting a digest printed here. Live file 203,981 B → 98,368 B (−51.8%).

### 2026-12-02 · [BL-79] S471 close-out -- the reply on upstream pull request #96 is posted and read back identical; the 27 gates read 27/27 on 8012e040; next session: see whether another pull request needs attention

The fork's 27 gates read 27/27 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `8012e0401bb9` (results `6a2d1f12f76e`, manifest `8d13a856c1c6`; 2026-12-02T22:29:50Z to 23:00:00Z, 30 min 10 s; `tests-sh-passed` 703 against its floor of 703). At 23:00:17Z nothing had arrived upstream from anyone else since the post; #104, #103, #102, #99 and #98 stood at 0 comments and 0 reviews, #96 at 3 comments, the last the operator's. The receipt scores the predecessor (S470) 8 and this session 6: the orientation report did not say the maintainer's #96 comment was unanswered, and the first picker recommended a deliverable without a case. The operator's words for the next session: 'see if another PR needs attention'. Not done and owed: the `CHANGELOG.md` trim (over its trigger; needs `--force` and a Yes), the push of local `main`, the commit-graph step in the gate-run clone. The one outward act of the session is the comment; nothing was pushed. No row appended to the fork's learnings.

### 2026-12-02 · [BL-79] S471 -- the reply comment on upstream pull request #96 is POSTED on GitHub as the text shown to the operator, and read back identical

One outward action, on the operator's words 'post as written' after the full text was shown at the end of a turn: <https://github.com/KJ5HST/methodology/pull/96#issuecomment-7360751751> (2026-12-02T22:28:54Z, 795 B, sha256 `af07b82b609d`, read back byte for byte). It answers the maintainer's comment of 2026-11-26: the description now says 89 tests; the head is unchanged; and it reports that the pull request takes `starter-kit/SAFEGUARDS.md` over its token ceiling (about 6,240 against 6,100; the one added line is 544 B and `main` has about 150 B of room), offering one commit that cuts the line or leaving it to merge time. Before the post, read only: #96 open at `b4af3293` with 2 comments, the last the maintainer's, `upstream/main` `d50ce290`, 0 events by anyone but the operator since 2026-12-01. After it: 3 comments, 0 reviews, head unchanged; #104, #103, #102, #99 and #98 unchanged (CLEAN, 0 comments, 0 reviews). Recorded in `docs/planning/pr96-description-evidence/` (`pr96-reply-posted-body.md`, README) and in BL-79's index row. Nothing was pushed, and nothing else was sent to `KJ5HST/methodology`.

### 2026-12-02 · [BL-79] S471 claim (in progress) -- post one reply comment on upstream pull request #96, the text shown to the operator first; nothing sent to `KJ5HST/methodology` yet

Claimed after 'go', a prose Phase 0 report, a four-question picker the operator declined to answer, and their observation that the maintainer's #96 comment of 2026-11-26 had no response (my report had compared comment counts and not said so). Their words on the drafted reply: 'post as written ; this is the deliverable for this session. Next session will be to see if another PR needs attention.' Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); the newest receipt's citation (27/27 at `af048735`, results `41b82f486609`) matches `.quality-gates-results.json`; upstream read live: `upstream/main` `d50ce290`, 0 events by anyone but the operator since 2026-11-29, #104 #103 #102 #99 #98 OPEN/CLEAN at 0 comments and 0 reviews, #96 DIRTY at 2 comments. The trim (`252c4e4f`, S467 alone to `HANDOFFS-through-2026-11-29-4.md`, proof OK) and its fold came first by the written rule. `CHANGELOG.md` is over its 196,608 B trigger and is not trimmed: that needs `--force` and the operator has not approved it. The receipt stays `status: pending` until Phase 3D. `CHANGELOG: pending` until close-out.

### 2026-12-02 · [ad hoc] S471 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-29 → 2026-11-29 | HANDOFFS-through-2026-11-29-4.md | v1.8.1 |`, inserted under the index table's last row (the `-2026-11-29-3` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `252c4e4f` (four records to three: the shard holds S467 alone, read from its `session:` line, and the live file keeps S470, S469 and S468; 53,812 B to 42,489 B before the fold). The shard's `.verify.sh` read OK before the trim commit and after the fold. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-02 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-29-4.md` (1 record(s), 53,812 B → 42,489 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-29 → 2026-11-29) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-29-4.md`](docs/archive/HANDOFFS-through-2026-11-29-4.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-29-4.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-29-4.md.verify.sh)
rather than trusting a digest printed here. Live file 53,812 B → 42,489 B (−21.0%).

### 2026-12-02 · [BL-117] S470 close-out -- the performance profile of the fork's 27-gate run is written (two gates are 81%, git history walks 31%, a commit-graph file cut 15.6% to 22.4%); nothing changed in the tooling; nothing sent to KJ5HST/methodology

The real `quality_ratchet.py --run` on a `--no-local` clone of `af048735a445` with a commit-graph file added read 27/27 pass, 0 fail, 0 unmeasured (results `41b82f486609`, manifest `8d13a856c1c6`; 20:52:48Z to 21:19:44Z, 26 min 56 s, so 1,616 s: 298 s or 15.6% under last session's real 1,914 s, against the harness's 22.4%, a gap of 11% between harness and real run that is not explained; `tests-sh-passed` 703 against its floor of 703, `backlog-size` 53,845 of 54,000). This commit adds the receipt (self 8, predecessor 9), this entry, the report's real-run caveat in three places and `docs/planning/bl117-evidence/real-run-output.txt` (the ratchet's own table, colour removed). **`CHANGELOG.md` is now over the trimmer's trigger** (197,011 B before this entry, 196,608 B; `--check` exits 1): the next session's Phase 0 reports it and trims before its claim; `HANDOFFS.md` holds four receipts with room for no fifth, so the same session trims it first. Pushed nowhere: local `main` stays unpushed; no comment, edit, push or pull request on `KJ5HST/methodology`. No row appended to the fork's learnings, so the retirement rule is not triggered. The actions of the session, in order: trim `641bb260`, fold `445bd591`, claim `557531be`, evidence `ac94d067`, `499bc51f`, `e41f01db`, `a30e6deb`, the profile `af048735`.

### 2026-12-02 · [BL-117] S470 the profile -- `docs/planning/bl117-performance-profile.md`: where the fork's 27-gate run spends its 31 minutes, measured; nothing in the tooling changed; nothing sent to `KJ5HST/methodology`

The run is 30.8 to 31.6 minutes over three serial passes on one clean `--no-local` clone (1,845 to 1,896 s; the real run at the previous session read 1,914 s). Two gates are 81% of it: the migration tool's command-level suite (777 s, 280 tests, 99% of it subprocesses, 241 of them `bin/migrate-layout` runs of 3.1 s each) and `bash bin/tests.sh` (731 s). Underneath, `git log` history walks (19,593 of them, 568 s on git's own clock, about 31%; `bin/status` starts 48 per run and `bin/sync` 24, 40 ms each at 3,378 commits) and nine unit suites that run twice in one run (351 s, 18.8%: Test 18 of `bin/tests.sh` and again as gates) and one suite that runs `quality_ratchet.py --selftest` five times (39.6 s). **A commit-graph file in the clone cut the whole run from 1,868 s to 1,450 s (22.4%) with `bin/tests.sh` still 703 passed, the ten suites still 397, 174, 222, 103, 47, 207, 75, 18, 101 and 280 tests and every gate command exit 0** (one pass with it, eight times the 52 s spread of the passes without). Five targets are ranked with what each must preserve; none is built, and #2 (one batched walk in two distributed tools) needs an equivalence proof first. The trimmer's suite (47 s, 2.5%), which BL-117 named as a candidate, is not a target. `analysis.py` gained the slowest test and the total of `bin/sync` runs per suite after a re-read found the report citing figures the script did not print; `analysis-output.txt` was regenerated. BL-117's index row now says PROFILED and links the report (53,955 to 53,845 B of 54,000 B); the row stays open for the targets.

### 2026-12-02 · [BL-117] S470 evidence 4 of 4 -- the suite profiles, the git trace summary, the probe outputs and the analysis output; nothing sent to `KJ5HST/methodology`

`suiteprof.json` (five suites, per test and per subprocess: the migration suite is 99% subprocesses and 241 of them are `bin/migrate-layout` runs of 3.1 s each), `trace3-git-summary.json` (83,972 git processes of pass 3; 19,593 per-file history walks, 568 s on git's own clock), `probe-outputs.txt` (a walk costs 17.7 ms at 779 commits and 42.4 ms at 3,378; 31 walks 1,307 ms against one batched walk 58 ms; a commit-graph file 43.8 ms to 20.0 ms; one `bin/migrate-layout`, `bin/status` and `bin/sync` broken into their subprocesses) and `analysis-output.txt` (`python3 docs/planning/bl117-evidence/analysis.py`, exit 0). The 212 MB raw trace is not kept. Checkpoint commit 4 of 4.

### 2026-12-02 · [BL-117] S470 evidence 3 of 4 -- the four whole-run passes, each the 27 gates timed serially on a `--no-local` clone of `557531bea700`; nothing sent to `KJ5HST/methodology`

`pass1.json` 1,896.2 s (the first run in a fresh clone), `pass2.json` 1,862.5 s, `pass3-trace2.json` 1,844.7 s (git's own trace on), `pass4-commit-graph.json` 1,449.7 s (a copy of the same clone with one file added by `git commit-graph write --reachable`). Every pass reads `bin/tests.sh` 703 passed, 0 failed, 0 skipped, the ten suites at 397, 174, 222, 103, 47, 207, 75, 18, 101 and 280 tests, and every gate command exits 0. The load average read 5 to 19 and one process that is not mine (`node (vitest 1)`) held one core at 100% throughout; it was left running. Checkpoint commit 3 of 4.

### 2026-12-02 · [BL-117] S470 evidence 2 of 4 -- the analysis scripts and the manifest source list; nothing sent to `KJ5HST/methodology`

`analysis.py` prints every table the profile report cites from the saved measurements (and a figure the report states that it does not print is one to distrust); `summarize_trace.py` condenses a git trace2 event file (`GIT_TRACE2_EVENT`, 212 MB for one run, not kept) into per-signature counts and git's own seconds, marking the subcommands that start other processes as inclusive (`upload-pack` was added after the first summary double-counted its `pack-objects`); `add_counts.py` adds the `counts` block (the `bin/tests.sh` summary line and each suite's test count) to a pass file from that pass's own captured output; `manifest-sources.txt` is the 31 distributed sources `probe_walks.py` walks. Checkpoint commit 2 of 4.

### 2026-12-02 · [BL-117] S470 evidence 1 of 4 -- the four measuring scripts, `docs/planning/bl117-evidence/`; nothing sent to `KJ5HST/methodology`

`profile_gates.py` times each gate command of a project's `.quality-gates.json` the way `quality_ratchet.py` runs one (shell, project root, pipes, own process group, the ratchet's memo) without the kill at the budget, and stamps each `== Test` header of `bin/tests.sh`; `profile_suite.py` runs one unittest file unchanged and records each test's time and every subprocess it starts (a `Popen.__init__`/`wait` hook that reads the clock only); `profile_cmd.py` does the same for one command; `probe_walks.py` times one history walk against the history it walks, and one batched walk against one per source. Scratch-measured first: a smoke run of each on fast gates and suites read the expected counts. Checkpoint commit 1 of 4 (five files each, the cap) before the data files that were measured with them.

### 2026-12-02 · [BL-117] S470 claim (in progress) -- one measured performance profile of the fork's own tooling (the 27-gate run, the trimmer's suite, the migration tool's suite), each timed on a clean clone, nothing changed; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a prose Phase 0 report and one picker ('Performance baseline (Recommended)'; the other options were a draft of the maintainer issue (BL-135 part 2), runner wording for large receipts (BL-115) and backlog headroom). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); the newest receipt's citation (27/27 at `6f6f9b2e`, results `bc050ed7df03`) matches `.quality-gates-results.json`; upstream read live with `bin/upstream-news` and equal to S469's baseline: `upstream/main` `d50ce290`, 0 events by anyone but the operator since 2026-11-29, #104 #103 #102 #99 #98 OPEN/CLEAN at 0 comments and 0 reviews, #96 DIRTY at 2 comments. The trim (`641bb260`, S466 alone to `HANDOFFS-through-2026-11-29-3.md`, proof OK) and the fold (`445bd591`) came first by the written rule. The receipt stays `status: pending` until Phase 3D.

### 2026-12-02 · [ad hoc] S470 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-29 → 2026-11-29 | HANDOFFS-through-2026-11-29-3.md | v1.8.1 |`, inserted under the index table's last row (the `-2026-11-29-2` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `641bb260` (four records to three: the shard holds S466 alone, read from its `session:` line, and the live file keeps S469, S468 and S467; 53,835 B to 42,732 B before the fold). The shard's `.verify.sh` read OK before and after. Nothing was sent to `KJ5HST/methodology`.

### 2026-12-02 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-29-3.md` (1 record(s), 53,835 B → 42,732 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-29 → 2026-11-29) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-29-3.md`](docs/archive/HANDOFFS-through-2026-11-29-3.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-29-3.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-29-3.md.verify.sh)
rather than trusting a digest printed here. Live file 53,835 B → 42,732 B (−20.6%).

### 2026-11-30 · [BL-135] S469 close-out -- bin/upstream-news, the dated read-back of the upstream repository, is built, tested (47), wired (gate upstream-news-unit-tests) and run live on 2026-11-26; nothing sent to KJ5HST/methodology

BL-135 part (1) is built; part (2) (an issue about two assertions in the maintainer's `bin/tests.sh`) is not, and is his call, so the row stays open. The fork's 27 gates read 27/27 pass, 0 unmeasured on a `--no-local` clone of `6f6f9b2ed97c` (results `bc050ed7df03`, manifest `8d13a856c1c6`; 22:24:28Z to 22:56:22Z, 31 min 54 s; `tests-sh-passed` measured exactly 703, the floor derived from the one added `pass` line; `upstream-news-unit-tests` 47). A first run on `56e15336` was stopped about five minutes in, when the de-duplication defect (entry below) showed. The receipt scores the predecessor (S468) 9 and this session 8: the tool shipped past its first 45 tests with a defect that hid same-second events, found by comparing two of its own runs; and one committed ledger sentence ('found by the first run') is false and was corrected in a later entry, not amended. Pushed nowhere: local `main` stays unpushed (his answer 'No, not this session'); no comment, edit, push or pull request on `KJ5HST/methodology`. No row appended to the fork's learnings, so the retirement rule is not triggered. The actions of the session, in order: trim `c11469f6`, fold `0c8ceb66`, claim `ceba15c8`, build `d5bafbe9`, evidence `e4a3e939`, wiring `9e28d2bb`, backlog `56e15336`, fix `8c80fd6d`, evidence regenerated and gate 45 to 47 `6f6f9b2e`.

### 2026-11-30 · [BL-135] S469 evidence regenerated and the gate tightened -- `upstream-news-unit-tests` 45 -> 47; the mutation round is 11 mutants (11 killed), the live replay again reads 40 own events on 7 threads

After the fix in the entry below: `docs/planning/bl135-evidence/mutate-upstream-news.py` gains two mutants (the global de-duplication put back; the edit-history de-duplication removed), `mutate-output.txt` reads '11 mutants, 0 survived; restored exactly: True', and `replay-since-2026-11-26-output.txt` is the live run again (8 events by him, 40 of the operator's own on 7 threads; the file the previous evidence entry describes was produced by the buggy tool and read 26). `.quality-gates.json`: `upstream-news-unit-tests` 45 -> 47 (a tightening; the hook accepts it), its `why` and the note `_s469_tightening_bl135` updated to say so and why. The whole-suite run that was started on the earlier commit was stopped (a stale commit) and restarts on the final work commit.

### 2026-11-30 · [BL-135] S469 fix -- `bin/upstream-news` hid events: it de-duplicated on (time, thread, kind, actor, link), so two events of one kind in one second collapsed into one; 47 tests (two added), the live replay reads 40 own events on 7 threads again

**How it was found:** by comparing two runs of the tool against the same data. The first live run counted 40 of the operator's events on 7 threads; the replay saved as evidence, produced after the tool began linking the thread for page-less events, read 26. Until that change the link was GitHub's API URL for the event, which is unique, so the key never collided; with the thread's URL it did, and five `referenced` events written in one second on #95 became one. For the maintainer's side the same collapse would have hidden a second label, or a second force-push, in a given second: the defect this tool exists to end, inside the tool. **The unit tests did not see it** (45 green, 9 of 9 mutants killed) because no fixture held two same-kind events in one second: the tests pin what the author thought of. The two tests added (`test_two_events_of_one_kind_in_the_same_second_are_both_listed`, `test_the_operators_same_second_events_are_all_counted`) read RED on the buggy tool (2 failures of 47) and green after the fix. **The fix:** no de-duplication in `collect()`'s `add`; the one source that does duplicate (the description-edit history lists an edit twice) is de-duplicated where it is read, by (time, actor). **A correction to the build entry above:** it says a fixture slip of mine 'was found by the first run'. It was found by re-reading the test file before any run (the first run was red for the missing tool). The evidence file and its counts are regenerated in the next commit.

### 2026-11-30 · [BL-135] S469 backlog -- the BL-135 index row records part (1) BUILT (`bin/upstream-news`); the row stays open for part (2), which is the maintainer's file and the operator's call

`docs/planning/BACKLOG.md` 53,903 B to 53,955 B of 54,000 B (45 B left: a new row needs a cut first); `bin/check-backlog-anchors` and the two backlog proofs read exit 0. Only the index row changed: `BACKLOG-DETAIL.md` stays as it is (its routing block is pinned by a proof, and part (2) is still open). No item closed, so no row moved to `BACKLOG-COMPLETED.md`.

### 2026-11-30 · [BL-135] S469 wiring -- `bin/tests.sh` runs `tools/test_upstream_news.py` (one more `pass` line); `.quality-gates.json` gains the gate `upstream-news-unit-tests` (45) and `tests-sh-passed` goes 702 -> 703; 26 -> 27 gates

Both changes tighten (a gate added, a floor raised), so `quality_ratchet.py --precommit` accepts them (read: '1 gate(s) added: upstream-news-unit-tests', exit 0). The new gate's `extract` is the siblings' (`Ran (\d+) tests`) and reads 45 from the real command. The 703 is DERIVED from the one added `pass` line; the close-out's whole-suite run in a scratch clone is what measures it, and a run that reads otherwise is corrected before the receipt cites it. The note `_s469_tightening_bl135` in the gates file records the reason, as the earlier tightenings do.

### 2026-11-30 · [BL-135] S469 evidence -- `docs/planning/bl135-evidence/`: the live replay of 2026-11-26 and the mutation round for `bin/upstream-news`

`replay-since-2026-11-26-output.txt` is `python3 bin/upstream-news --since 2026-11-26` run against the live repository at 2026-11-30 (exit 0): it lists his four replies (#100 20:19:17Z, #93 20:19:18Z, #95 20:19:21Z, #96 20:19:22Z, each by KJ5HST, OWNER, with the comment's link), his close of #93 at 20:19:19Z, and the cross-references he made, and counts the operator's 40 own events on 7 threads without listing them: the day S454's count comparison read as 'equal'. `mutate-upstream-news.py` plants nine bugs one at a time into the tool, runs the 45 tests and requires each to turn them red, restoring the tool in a `finally`; `mutate-output.txt` is its run: 9 mutants, 0 survived, restored exactly (exit 0).

### 2026-11-30 · [BL-135] S469 build -- `bin/upstream-news`, the dated read-back of the upstream repository, and its 45 tests (`tools/test_upstream_news.py`); fork only, nothing sent to `KJ5HST/methodology`

BL-135 part (1). `python3 bin/upstream-news [--since DATE] [--me LOGIN] [--repo OWNER/NAME]` prints every event at or after `--since` (inclusive, as GitHub's own `since` is) by anyone other than the operator, in time order, with author, association, a one-line preview and a link, each marked `***`; the operator's own events as counts per thread; and any thread updated in the window that no dated event explains. It reads five sources, all read-only: `issues?state=all&since=`, `issues/comments?since=` (created or edited), `pulls/comments?since=`, each updated thread's `timeline`, and one GraphQL call for who edited each description and when (GitHub's own edit history, `... on Comment { userContentEdits }`). With no `--since` the window opens at the newest receipt's date minus one day (a session can span midnight; the price is a few known events). A `read:` line states what was read, so an empty list is a measured zero; a failed or malformed read exits 3 and prints no verdict (never an all-clear from a partial read). Python 3 stdlib; canonical-only (not in `bin/_manifest.py`); its one literal receipts-file name carries a `# layout: ok --` marker, so `layout-literals` still reads 0 sites. The tests were written first and read red (no tool); they replay 2026-11-26 from fixtures shaped like the REST responses (his four replies and the close of #93 must all be listed, the operator's own events must be counted and not listed, the boundary is inclusive, a description edit by him must be listed and by the operator must not, a failed read must exit 3). A mutation round of nine planted bugs killed all nine (the script and its output are in the next commit's evidence directory); one test slip of mine (a fixture event dated inside the window) was found by the first run and fixed in the fixture. The change is not wired into `bin/tests.sh` or `.quality-gates.json` yet (the next commit).

### 2026-11-30 · [BL-135] S469 claim (in progress) -- build part (1) of BL-135: the dated read-back of the upstream repository, a script that lists the comments and reviews newer than a date with author and time; nothing sent to `KJ5HST/methodology`

Claimed after 'go', a prose Phase 0 report and one picker ('BL-135 part 1: dated read-back (Recommended)'; the other options were a cold read of piece 3's text, no deliverable, and something else; the second question, whether to push local `main` to the fork, was answered 'No, not this session'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); the newest receipt's citation (26/26 at `3aa337aa`, results `b6b527e3fe0a`) matches `.quality-gates-results.json`; upstream read live and equal to S468's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #104 `f9af858f`, #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2; the saved read-back reads 0 failed. D9's trigger has not fired. BL-101 P18 was not re-measured. `HANDOFFS.md` held four receipts with 11,752 B left, so the trim ran before this claim (`c11469f6`, fold `0c8ceb66`). `CHANGELOG: pending` until close-out.

### 2026-11-30 · [ad hoc] S469 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-29 → 2026-11-29 | HANDOFFS-through-2026-11-29-2.md | v1.8.1 |`, inserted under the index table's last row (the `-2026-11-29` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `c11469f6` (four records to three: the shard holds S465 alone, read from its `session:` line, and the live file keeps S468, S467 and S466; 53,784 B to 42,012 B before the fold, 41,556 B after). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-30 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-29-2.md` (1 record(s), 53,784 B → 42,012 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-29 → 2026-11-29) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-29-2.md`](docs/archive/HANDOFFS-through-2026-11-29-2.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-29-2.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-29-2.md.verify.sh)
rather than trusting a digest printed here. Live file 53,784 B → 42,012 B (−21.9%).

### 2026-11-30 · [BL-130] S468 close-out -- piece 11 is PUSHED and OPENED as KJ5HST/methodology#104 at the operator's two go-aheads; the opening question carried the text only as a shortened picker preview (a standing rule broken), the posted body equals the draft

Receipt complete in `HANDOFFS.md` (self 6, predecessor 9; `bin/check-handoff` exits 0 with 0 records over its 12,288 B budget). The fork's 26 gates read 26/26 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `3aa337aaaceb` (results `b6b527e3fe0a`, manifest `597970e9ef98`, the same hashes as S465's to S467's runs; 2026-11-30T19:47:59Z to 20:20:13Z, 32 min 14 s; `tests-sh-passed` 702 against its floor of 702). The entries below this one record the work (`3aa337aa`), the pull request, the push, the claim (`dfc0337d`), the fold (`86a47aba`) and the trim (`b9778c01`, S464 alone to `HANDOFFS-through-2026-11-29.md`). **The rule broken:** the operator's feedback rule (S250, S434) is to end a turn with the full exact text of an outward post and ask in the next turn. At the opening question the text was only in the picker's `preview`, shortened in about ten places and said to be so in its last line, in the same turn as the question; he answered 'Yes, open it as shown (Recommended)'. The body posted is S467's text unchanged (hash `2038c23ecf5b`; live body 6,163 B read back equal), so no word he had not seen in full at S467 went out, but his approval of this question was on a condensed rendering. Recorded in the receipt, the report and the feedback memory; nothing was done to #104 about it (an edit is outward, his go-ahead). **Room:** see the receipt's next_steps (2). No row appended to the fork's learnings (the lesson is the operator's feedback rule, not a framework lesson), so the retirement rule is not triggered. Carried to the operator, nothing asked: piece 3's route after #103 merges, a cold read of its text, the push of local `main`, whether to tell the maintainer on #96 about the `SAFEGUARDS.md` overage, whether he wants #104's body read in full.

### 2026-11-30 · [BL-130] S468 plan and draft record the sent state -- the issue-100 plan (status line, §3 piece 11, D10's row) and `docs/planning/issue100-piece11-pr-draft.md` (status paragraph, last paragraph) now say piece 11 was pushed and opened as #104

Three edits to the plan and three to the draft, each replacing a sentence that said the branch was 'not pushed or opened' or that the push and the opening 'still wait' for the operator. The draft's `PR TEXT` block is untouched (its hash is `2038c23ecf5b`, the same as at `457a6ed4`). Piece 3's rows are unchanged: it waits for #103. Nothing was sent to `KJ5HST/methodology` by this commit.

### 2026-11-30 · [BL-130] S468 pull request opened -- piece 11 is [KJ5HST/methodology#104](https://github.com/KJ5HST/methodology/pull/104), from `rmsharp:issue100-piece11` (`f9af858f`) to `main` (`d50ce290`)

At the operator's explicit go-ahead ('Yes, open it as shown (Recommended)'), after the heads were read again (#103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2`, #98 `63f8cf28`, #96 `b4af3293`, all as at Phase 0). One `POST /repos/KJ5HST/methodology/pulls` with the title and body taken from the text between the `PR TEXT` markers (its hash `2038c23ecf5b` equal to `457a6ed4`'s; `fork-word-scan.sh` 0 hits in the text, the added lines and the commit message). **Read back:** state open, `mergeable_state` clean, 1 commit, 2 files, +3 −3, 0 comments; the live title (112 B) and body (6,163 B) equal the files exactly. The other five pull requests are unchanged. No comment was posted anywhere.

### 2026-11-30 · [BL-130] S468 branch pushed -- `issue100-piece11` (`f9af858f`) is on the fork `rmsharp/methodology` (public)

At the operator's explicit go-ahead ('Yes, push it (Recommended)'), asked with the commit's three changed lines shown and the fork's public visibility stated. `git push origin issue100-piece11:refs/heads/issue100-piece11` created the branch (it did not exist; `git ls-remote` read 0 before); read back: `git ls-remote`, the GitHub branches API and `git rev-parse` all read `f9af858fce4c3f7e10cdebe464fcf90296760421`. Nothing was sent to `KJ5HST/methodology` by the push.

### 2026-11-30 · [BL-130] S468 claim (in progress) -- piece 11's pull request (D10): push the fork branch `issue100-piece11`, then open its own pull request on `KJ5HST/methodology`, each step only on the operator's separate go-ahead with the text shown again; nothing sent yet

Claimed after 'go', a prose Phase 0 report and one picker ('Piece 11: push branch, open PR (Recommended)'; the other three options were: a cold read of piece 11's text first, push local `main` to the fork, and BL-135's read-back). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); the newest receipt's citation (26/26 at `457a6ed4`, results `b6b527e3fe0a`) matches `.quality-gates-results.json`; upstream read live and equal to S467's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2; the saved read-back reads 0 failed. No head moved, so the text's merge claims (the S462 heads) still hold as written. D9's trigger has not fired, so Batch B stays unstarted. BL-101 P18 was not re-measured. `HANDOFFS.md` held four receipts with 11,553 B left, so the trim ran before this claim (`b9778c01`, fold `86a47aba`). `CHANGELOG: pending` until close-out.

### 2026-11-30 · [ad hoc] S468 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-29 → 2026-11-29 | HANDOFFS-through-2026-11-29.md | v1.8.1 |`, inserted under the index table's last row (the `-6` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `b9778c01` (four records to three: the shard holds S464 alone and the live file keeps S467, S466 and S465; 53,983 B to 42,145 B before the fold). The shard's `.verify.sh` reads OK on the working tree after the fold. Nothing was sent to `KJ5HST/methodology`.

### 2026-11-30 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-29.md` (1 record(s), 53,983 B → 42,145 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-29 → 2026-11-29) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-29.md`](docs/archive/HANDOFFS-through-2026-11-29.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-29.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-29.md.verify.sh)
rather than trusting a digest printed here. Live file 53,983 B → 42,145 B (−21.9%).

**Session note (S468):** the one archived record is S464's receipt (read from the shard's `session:` line); `HANDOFFS.md` keeps S467, S466 and S465. Run by the retention policy in that file's front matter (keep three, trim above four; its room was 11,553 B, under the 12,288 B a receipt needs) as `--cut 3 --force`: the force is the policy's own, `SRF_RED` refuses every on-schedule retention trim. The shard proof reads OK on the working tree before this commit. The pointer block the tool left in `HANDOFFS.md` is folded in its own commit next (fork Learning #58). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-29 · [BL-130] S467 close-out -- D10 decided and recorded (piece 11 alone now as its own pull request from the fork branch `issue100-piece11`, piece 3 after #103 merges); nothing pushed or sent

Receipt complete in `HANDOFFS.md` (self 8, predecessor 9; `bin/check-handoff` exits 0 with 0 records over its 12,288 B budget). The fork's 26 gates read 26/26 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `457a6ed44257` (results `b6b527e3fe0a`, manifest `597970e9ef98`, the same hashes as S465's and S466's runs; 2026-11-30T00:21:20Z to 01:02:17Z, 40 min 57 s; `tests-sh-passed` 702 against its floor of 702). The entries below this one record the trim (`a4176f12`, S463 alone to `HANDOFFS-through-2026-11-28-6.md`), the fold (`52935969`), the claim (`28036a26`) and the deliverable (`457a6ed44257`). **Room:** `HANDOFFS.md` closes at four receipts (S467 to S464) with about 11.6 KB left under a 12,288 B record, so a fifth does not fit and S468 trims before its claim. No row appended to the fork's learnings, so the retirement rule is not triggered. Carried to the operator, nothing asked or sent: the push of `issue100-piece11` and the opening of its pull request (each his go-ahead, the text shown again, the five heads read first), piece 3's route and its two hash-changing choices once #103 merges, a cold read of either text, the push of local `main` to the fork (49 ahead before this commit), whether to tell the maintainer on #96 about the `SAFEGUARDS.md` budget, and BL-94's third paid run. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-29 · [BL-130] S467 -- D10 decided: piece 11 goes alone now as its own pull request from the fork branch `issue100-piece11`, piece 3 waits until #103 merges; recorded in the issue-100 plan; nothing pushed, opened or sent

After both PR texts were pasted in full (the blocks between the `PR TEXT` markers of `docs/planning/issue100-piece11-pr-draft.md` and `docs/planning/issue100-piece3-pr-draft.md`; byte-identical to `HEAD` after the edits, checked by hash), the operator took 'Piece 11 alone now; 3 waits (Recommended)' (the other two options: hold both for one #100 pull request with Batch B, or neither yet with his edits first), asked no edit to either text, and named the remote branch `issue100-piece11` ('issue100-piece11 (Recommended)', the local branch's own name). D10 is a new row in `docs/planning/issue100-fixes-plan.md` §4; the plan's status line and the two drafts' fork-only paragraphs, which said the route 'has not been asked', now point at it. **Not a go-ahead to send:** pushing the branch to the fork and opening the pull request each still need the operator's separate yes with the final text shown again; the session that does either claims it by name and reads the five open heads first. The two choices that change `2ff995d0`'s hash (the 3F conditional, the blank line) are asked when piece 3 is next in play. `check-links` exits 0. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-29 · [BL-130] S467 claim (in progress) -- pieces 3 and 11 of the issue-100 plan: show both PR drafts to the operator, take his edits, record each text's route; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Show pieces 3 and 11 (Recommended)'; the other three options were: push local `main` to the fork, a cold read of one text, and BL-94's third paid run). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); the newest receipt's citation (26/26 at `dbef443a`) matches `.quality-gates-results.json` and only docs have changed since; upstream read live and equal to S466's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2; the saved read-back reads 0 failed. D9's trigger has not fired, so Batch B stays unstarted. BL-101 P18 was not re-measured (S466 found the six legacy-layout projects each live or dirty). `HANDOFFS.md` held four receipts with 11,304 B left, so the trim ran before this claim (`a4176f12`, fold `52935969`). The deliverable is the two drafts shown in full, his edits applied, and one route recorded per text; Phase 3 close-out follows. `CHANGELOG: pending` until then.

### 2026-11-29 · [ad hoc] S467 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-28 → 2026-11-28 | HANDOFFS-through-2026-11-28-6.md | v1.8.1 |`, inserted under the index table's last row (the `-5` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `a4176f12` (four records to three: the shard holds S463 alone and the live file keeps S466, S465 and S464; 54,232 B to 42,660 B before the fold). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-29 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-28-6.md` (1 record(s), 54,232 B → 42,660 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-28 → 2026-11-28) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-28-6.md`](docs/archive/HANDOFFS-through-2026-11-28-6.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-28-6.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-28-6.md.verify.sh)
rather than trusting a digest printed here. Live file 54,232 B → 42,660 B (−21.3%).

**Session note (S467):** the one archived record is S463's receipt (read from the shard's `session:` line); `HANDOFFS.md` keeps S466, S465 and S464. Run by the retention policy in that file's front matter (keep three, trim above four; its room was 11,304 B, under the 12,288 B a receipt needs) as `--cut 3 --force`: the force is the policy's own, `SRF_RED` refuses every on-schedule retention trim. The shard proof reads OK on the working tree before this commit. The pointer block the tool left in `HANDOFFS.md` is folded in its own commit next (fork Learning #58). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-29 · [BL-130] S466 correction (2) -- the size figures in the close-out entry below and in the receipt were measured before the receipt's own last edit

The close-out entry below says `HANDOFFS.md` is 53,993 B of 65,536 B; the file read 54,105 B (11,431 B left) once the receipt's `next_steps` was corrected, so the figure was stale on arrival (a figure written into the file it measures is a fixed point). The receipt now says 'about 54 KB' and 'about 11.4 KB' and points at `bin/check-handoff` for the exact room. The decision is unchanged: a fifth receipt does not fit, S467 trims before its claim.

### 2026-11-29 · [BL-130] S466 close-out -- Batch B timing is DECIDED (D9: a trigger plus the backstop date 2026-12-20); nothing pushed or sent

Receipt complete in `HANDOFFS.md` (self 8, predecessor 9; about 11.4 KB of its 12,288 B record budget). The fork's 26 gates read 26/26 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `dbef443a5c94` (results `b6b527e3fe0a`, manifest `597970e9ef98`; 31 min 22 s, load 8 to 25; `tests-sh-passed` 702 against its floor of 702; the tree was clean after); the work commit after it, `5afda710d4d0`, differs by one plan heading line and one ledger entry; `check-links`, `check-ledger` and `check-handoff` exit 0. No row appended to the fork's learnings, so the retirement rule is not triggered. **A count I got wrong and now correct:** the Phase 0 report and the claim entry above said BL-101 P18 had no candidate among 'five' legacy-layout projects; the list had **six** (`claude_work`, `dalia_martinez_funeral`, `data_quality_assurance`, `mts-system`, `Philippians`, `wsfct`), each live or dirty at that moment; the conclusion stands. **Ledger room for the next session:** `HANDOFFS.md` holds four receipts at 53,993 B of 65,536 B, so a fifth does not fit and S467 trims before its claim (`--cut 3 --force`, S463 alone). The local, gitignored `.quality-gates-results.json` now holds this run so the next Phase 0 can confirm the citation. Nothing was pushed, posted, opened or commented; nothing was sent to `KJ5HST/methodology`; the pieces 3 and 11 branches and the commits on local `main` (43 before this close-out commit) are still not on the fork's `origin`.

### 2026-11-29 · [BL-130] S466 correction -- the plan's Batch B heading now words D9's trigger as D9 and the operator's option do

The heading I committed in `dbef443a` said the trigger was 'a maintainer comment or review lands on it'; D9's row, and the option the operator chose ('its head moves in response to review'), say the head moves after one. Found on re-reading the deliverable while the gates ran; the heading now reads 'its head moves after a maintainer comment or review'. One line in `docs/planning/issue100-fixes-plan.md`; nothing else changed. The gate run in progress was cut from `dbef443a`; this commit differs from it by that line and this entry.

### 2026-11-29 · [BL-130] S466 Batch B timing is DECIDED -- decision D9 in `docs/planning/issue100-fixes-plan.md` §4: a trigger plus a backstop date (2026-12-20); nothing sent to KJ5HST/methodology

After the facts and ONE question (three options, each with its consequence), the operator chose 'Trigger plus backstop (Recommended)'. **D9:** Batch B (pieces 8, 9, 10, then 12) starts at the first Phase 0 that reads #99 merged or closed, or a maintainer comment or review on it with its head moved in answer; the maintainer's comment is shown to the operator first and nothing is answered unasked; the piece 7 scripts are re-run at that day's heads before any piece starts; if neither has happened by **2026-12-20** (#99 will then be 51 days old), that day's Phase 0 asks whether to stack on #99's head: the date forces a question, never a build, and is no go-ahead to send. Not taken: the trigger alone (nothing makes the question recur while #99 stays silent) and building now on #99's head `47637be2` (four sessions now, the 63 measured cells re-run if he changes #99, and five of the operator's pull requests are already open with him). **A claim checked before it went in:** the row says his one mention of #99 so far is in passing on #95 (2026-11-26); a scan of all 41 of his issue comments finds exactly that one (the filter's positive control), and #99 has 0 reviews and 0 review comments. The plan changed in three places (the status line, the Batch B heading, the §4 row); the backlog row for BL-130 still reads true ('Batch B waits on #99') and was left alone (97 B of headroom). Live at this point: `upstream/main` `d50ce290`; #103, #102, #99 and #98 OPEN and CLEAN at 0 comments and 0 reviews; #96 DIRTY at 2; `bin/check-links` and `bin/check-ledger` exit 0. Nothing was pushed, posted, opened or commented.

### 2026-11-29 · [BL-130] S466 claim (in progress) -- Batch B timing: the trigger or date for stacking Batch B on #99, one decision row in the issue-100 plan; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Batch B timing (Recommended)'; the other three options were: push local `main` and the two piece branches to the fork, a cold read of the texts of pieces 3 and 11, and BL-94's third paid run). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live and equal to S465's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2; the saved read-back and both saved piece-7 measurements re-ran with no difference. No adopter could take BL-101 P18 (the five legacy-layout projects are each live or dirty). `HANDOFFS.md` held four receipts with 10,694 B left, so the trim ran before this claim (`8121216e`, fold `39719e40`). The deliverable is one decision row in the plan's §4, after one question to the operator; Phase 3 close-out follows. `CHANGELOG: pending` until then.

### 2026-11-29 · [ad hoc] S466 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-28 → 2026-11-28 | HANDOFFS-through-2026-11-28-5.md | v1.8.1 |`, inserted under the index table's last row (the `-4` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `8121216e` (four records to three: the shard holds S462 alone and the live file keeps S465, S464 and S463; 54,842 B to 43,129 B before the fold). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-29 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-28-5.md` (1 record(s), 54,842 B → 43,129 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-28 → 2026-11-28) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-28-5.md`](docs/archive/HANDOFFS-through-2026-11-28-5.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-28-5.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-28-5.md.verify.sh)
rather than trusting a digest printed here. Live file 54,842 B → 43,129 B (−21.4%).

**Session note (S466):** the one archived record is S462's receipt (read from the shard's `session:` line); `HANDOFFS.md` keeps S465, S464 and S463. Run by the retention policy in that file's front matter (keep three, trim above four; its room was 10,694 B, under the 12,288 B a receipt needs) as `--cut 3 --force`: the force is the policy's own, `SRF_RED` refuses every on-schedule retention trim. The shard proof reads OK on the working tree before this commit. The pointer block the tool left in `HANDOFFS.md` is folded in its own commit next (fork Learning #58). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-29 · [BL-130] S465 close-out -- piece 7 of the issue-100 plan, the re-measure, is DONE and recorded in the plan (ee9065fc); D1 (Y) stands; SAFEGUARDS.md goes 394 B over once #96 merges; nothing pushed or sent

Receipt complete in `HANDOFFS.md` (self 8, predecessor 9; 12,227 B of its 12,288 B record budget). The fork's 26 gates read 26/26 pass, 0 fail, 0 unmeasured on a `--no-local` clone of `ee9065fc9534` (results `b6b527e3fe0a`, manifest `597970e9ef98`; 46 min 7 s, load up to about 190); `check-links`, `check-ledger` and `check-handoff` exit 0. No row appended to the fork's learnings (both lessons are mechanical and held by `piece7-newheads.py` and `piece7-budget-at-heads.sh`; rows considered #18, #43, #55, #76, #94; nothing retired, so the retirement rule is not triggered). Carried to the operator, nothing asked or sent: the two texts' routes and edits, the two choices that change `2ff995d0`, a cold read, the push of local `main` to the fork, and two new questions: whether to tell the maintainer on #96 that merging it makes his own budget tool read `SAFEGUARDS.md` OVER, and whether to set a trigger or a date for stacking Batch B on #99's head. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-29 · [BL-130] S465 piece 7 of the issue-100 plan, the re-measure, is DONE -- recorded in `docs/planning/issue100-fixes-plan.md`; D1 (Y) stands; `SAFEGUARDS.md` goes 394 B over once #96 merges; nothing sent to KJ5HST/methodology

The plan's §Words, §0 item 4, §3 (piece 7's result; pieces 9 and 10), §4 D1, §5, §6 (the expectations row recomposed into outcomes, one new row) and §7 are recomposed from `piece7-*` evidence: at the heads `47637be2` (#99), `63f8cf28` (#98, reworked S458), `b4af3293` (#96) the plan's tables are unchanged; against seven heads **#99 hits five Batch B regions, #96 two, and #103, #102, #98 and the local pieces 11 and 3 none**, so Batch B waits for #99 and #96 only; runner headroom with #102, #99, piece 11 and piece 3 merged is 78 B (main's ceiling) and 122 B (#99's); **`SAFEGUARDS.md` is 17,509 B merged with #96 against 17,115 B (upstream's own tool reads it `OVER`), so piece 10 (b) needs a cut of about 1,280 B, not about 750 B**; piece 9's tests go mid-file in `bin/tests.sh`. The expectations were committed first (`d6c91ed7`): E1 to E5, E7, E8 held, E6 (#103 hits a Batch B region) missed. No file but the plan, its evidence folder and the ledgers changed; nothing pushed, posted, opened or commented. Phase 3F records the close-out.

### 2026-11-29 · [BL-130] S465 evidence for piece 7 (2 of 2) -- `piece7-budget-at-heads.sh`: upstream's own budget tool at every head reads `SAFEGUARDS.md` OVER once #96 merges; nothing sent to KJ5HST/methodology

`piece7-budget-at-heads.sh` (read-only; the evidence folder) exports each head with `git archive` and runs that tree's own `starter-kit/context_budget.py --status`: `upstream/main`, #99, #98, #103, #102 and the local pieces 11 and 3 read `OK`; **#96's head reads `OVER`** (`SAFEGUARDS.md` about 6,240 tokens against its 6,100-token ceiling, 17,509 B against 17,115 B) and so does the merged tree of `upstream/main` and #96 (tree `5d076045`). A fact the plan never stated; nothing upstream gates on it and adopters never size-check that file (the seed lists it as `synced`, drift-checked only). Output saved as `piece7-budget-at-heads-output.txt`.

### 2026-11-29 · [BL-130] S465 evidence for piece 7 (1 of 2) -- `plan-evidence.py` re-run at the current heads, and `piece7-newheads.py`: the nine Batch B regions against seven heads; nothing sent to KJ5HST/methodology

`piece7-plan-evidence-output.txt` is `plan-evidence.py`'s output at `PR98` `63f8cf28` and `PR96` `b4af3293` (it differs from the saved `plan-evidence-output.txt` in four lines: three ref hashes and one span in the fork's `bin/sync`; no `[overlap-*]` line). `piece7-newheads.py` (read-only; the evidence folder) reads seven heads (#99, #98, #96, #103, #102 and the local pieces 11 and 3) and prints each Batch B region against each by span arithmetic AND by a `git merge-tree` of the widest edit of the region (an unreachable commit): 63 cells, the two methods agree in every one; #99 hits five regions, #96 two, nothing else hits any. It also prints `bin/tests.sh`'s changed spans per head and the runner's and `SAFEGUARDS.md`'s size and ceiling at every ref, merged in the order #102, #99, piece 11, piece 3 (runner 53,044 B: headroom 78 B and 122 B). Output saved as `piece7-newheads-output.txt`.

### 2026-11-29 · [BL-130] S465 expectations for piece 7 written into the issue-100 plan's register BEFORE any measurement (checkpoint); nothing sent to KJ5HST/methodology

One register row in `docs/planning/issue100-fixes-plan.md` §6 ('piece 7 (expectations, written before any measurement ...)', E1 to E8), committed before `plan-evidence.py` or any merge trial was run this session, so the commit order shows the expectations came first (pieces 11 and 3 each recorded that they wrote none). The row's outcome cell says 'Nothing yet'; the measurement recomposes it.

### 2026-11-29 · [BL-130] S465 claim (in progress) -- piece 7 of the issue-100 plan, re-measure; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Piece 7: re-measure (Recommended)'; the other three options were: settle routes for the texts of pieces 3 and 11, push local `main` to the fork, and buy a cold read of a text). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today and equal to S464's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` held four receipts, so the trim ran before this claim (`e0c4a402`, fold `42636269`). The deliverable is the re-measurement recorded in the plan and its register; no file but those and the ledgers changes. Phase 3F records the rest.

### 2026-11-29 · [ad hoc] S465 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 1 | 2026-11-28 → 2026-11-28 | HANDOFFS-through-2026-11-28-4.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-28-3.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `e0c4a402` (four records to three: the shard holds S461 alone, read from its `session:` line, and the live file keeps S464, S463 and S462; 54,639 B to 43,070 B before the fold). The trim was the written retention rule, `--cut 3 --force`, run before the claim because a fifth receipt of the usual 12 KB does not fit under the 65,536 B ceiling; the shard's `.verify.sh` read OK before the trim commit. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-29 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-28-4.md` (1 record(s), 54,639 B → 43,070 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **1** record(s) (2026-11-28 → 2026-11-28) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-28-4.md`](docs/archive/HANDOFFS-through-2026-11-28-4.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-28-4.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-28-4.md.verify.sh)
rather than trusting a digest printed here. Live file 54,639 B → 43,070 B (−21.2%).

### 2026-11-29 · [BL-130] S464 close-out -- piece 3's pull request text is DRAFTED locally (652b25b1; the commit 2ff995d0 unchanged); nothing pushed or sent

Deliverable: the title and body of the pull request for piece 3 (finding 2 of #100), `docs/planning/issue100-piece3-pr-draft.md`; shown to the operator in full, not sent. Self-assessment 8/10; predecessor (S463) scored 9/10: every command and baseline ran as written and the trim prediction was exact; its list of five differences omitted a sixth (the 3F bullet's conditional) and it did not say the bullet sits after a blank line. Evidence: the fork's 26 gates 26/26 on `652b25b195e0` (results `b6b527e3fe0a`, manifest `597970e9ef98`; 43 min 26 s under a load of 18 to 80); the saved merge-trial and scratch-project scripts re-run equal to their saved output; upstream's 12 gates cited from S463's saved output for the same commit, not re-run. `HANDOFFS.md` holds four receipts of about 12 KB each, 54,639 B of its 65,536 B ceiling, so a fifth of the usual size does not fit: **S465 trims before its claim** (the header's fallback, 'goes back to above three'). No row appended to the fork's learnings (considered #76, which already states the invalid-control lesson this session repeated once; a Monitor's `pgrep` liveness arm reported 'died' twice while the run was alive, an agent habit kept in memory, not a framework learning). Nothing was pushed, posted, opened or commented; local `main` is 30 commits ahead of the fork's `origin` after this commit.

### 2026-11-29 · [BL-130] S464 piece 3's pull request text DRAFTED locally -- `docs/planning/issue100-piece3-pr-draft.md` (the commit, `2ff995d0` on `issue100-piece3`, is unchanged); nothing pushed or sent to KJ5HST/methodology

Title and body for the pull request that would carry piece 3 (finding 2 of #100: Phase 0 step 5 runs `context_budget.py --status`, 3F runs it again, the failure mode #28 Degradation row names it), in the shape of piece 11's draft: 8,046 B between the `PR TEXT` markers, with a facts table beside it. Its second paragraph says it must merge after #103, because a fresh sync reads `OVER` until #95 is fixed. It states three differences from his proposal (the step reports the five-word headline, not exit 2; the 3F bullet is conditional on having grown a measured file; `BOOTSTRAP.md` Step 10 is not in it) and discloses that one of the five cuts is inside failure mode #27's row (his `CLAUDE.md:90`). Every statement was re-derived from the commit, the live heads or a command: `piece3-merge-trials.sh` equals its saved output line for line; `piece3-scratch-projects.sh` equals its saved output except one temporary directory name; the tool reads the runner `ok` at 52,811 B on the commit and 52,839 B on `main`; the gate result is S463's saved output for the same commit, not re-run. Scan for the fork's own words (`fork-word-scan.sh`): block 0 hits, commit message 0, added lines 1 known false hit (failure mode #27's unchanged 'an upstream issue close'); the positive control exits 1 on the final text (the first control was invalid and was redone). One defect in the built commit is recorded and not fixed: the new 3F bullet sits after the blank line that closes its list. The plan's status line, piece 3 block and register record all of it. Shown to the operator, not sent; local to the fork.

### 2026-11-29 · [BL-130] S464 claim (in progress) -- draft the pull-request text for piece 3 of the issue-100 plan locally; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Draft piece 3's PR text (Recommended)'; the other two options were: piece 7, re-measure upstream, and push local `main` to the fork). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today and equal to S463's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` held five receipts, so the trim ran before this claim (`78a983e8`, fold `247094d3`). The deliverable is the text only (title and body for piece 3, `2ff995d0` on `issue100-piece3`), a local file in `docs/planning/`; it is shown to him and not sent. Phase 3F records the rest.

### 2026-11-29 · [ad hoc] S464 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-28 → 2026-11-28 | HANDOFFS-through-2026-11-28-3.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-28-2.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `78a983e8` (five records to three: the shard holds S460 and S459, read from its `session:` lines, and the live file keeps S463, S462 and S461; 62,651 B to 42,809 B before the fold). The trim was the written retention rule, `--cut 3 --force`; the shard's `.verify.sh` read OK before the trim commit. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-29 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-28-3.md` (2 record(s), 62,651 B → 42,809 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-28 → 2026-11-28) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-28-3.md`](docs/archive/HANDOFFS-through-2026-11-28-3.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-28-3.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-28-3.md.verify.sh)
rather than trusting a digest printed here. Live file 62,651 B → 42,809 B (−31.7%).

### 2026-11-28 · [BL-130] S463 close-out -- piece 3 of the issue-100 plan is BUILT locally (2ff995d0 on issue100-piece3, runner -28 B); nothing pushed or sent

The session's one deliverable (the picker's 'Build piece 3 locally (Recommended)') is done and recorded in the entries below: one commit on `upstream/main` `d50ce290`, on the local branch `issue100-piece3`, `starter-kit/SESSION_RUNNER.md` only (Phase 0 step 5 runs `python3 context_budget.py --status` and reports its headline; a 3F bullet; the failure mode #28 Degradation row names the tool), 52,839 B to 52,811 B, 0 conflict regions added against the five open heads or piece 11, upstream's 12 gates 12/12, the step run in seven scratch projects. The fork's 26 gates read 26/26 on `beeb9fd8` (results `b6b527e3fe0a`, the same hash as S462's run; 29 min 52 s). Receipt complete (self 8, predecessor's 9). `HANDOFFS.md` now holds five receipts, so S464 trims before its claim. **No row appended to the fork's learnings:** the lesson (a grep of a sentence's words finds copies, not citations of the place it sits in) is an instance of distributed Learning #7, whose 3F bullet is what caught it; considered fork #29, #68 and #83, none retired. **Not sent, not asked:** its pull request text and its route (it reads `OVER` on a fresh sync until #103 merges); nothing pushed, posted, opened or commented; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S463 piece 3 of the issue-100 plan is BUILT locally -- `2ff995d0` on `issue100-piece3` (runner -28 B, 12/12 upstream gates); plan updated; nothing pushed or sent

The deliverable of the S463 picker ('Build piece 3 locally (Recommended)'; D8's trigger, the maintainer's reply on #95, fired 2026-11-26). One commit on `upstream/main` `d50ce290`, built in a scratch clone and brought back as the local branch `issue100-piece3`: `starter-kit/SESSION_RUNNER.md` only (9 added, 7 removed). Phase 0 step 5 runs `python3 context_budget.py --status` and reports its headline (`OK`, `UNMEASURED`, `WARN`, `INSTRUMENT-FAILED`, `OVER`; no config: exit 3, report it and go on, `../methodology/bin/sync .` installs the seed); 3F gains one bullet (run it again after growing a measured file; a file now `OVER` goes in the 3G report); the failure mode #28 Degradation row names the tool beside `wc -l`. Paid for by five cuts (four clauses the runner states again, one anecdote sentence): 52,839 B to 52,811 B, **-28 B**, the tool reads the runner `ok`. Upstream's 12 gates on the commit (a `--no-local` clone, serial, hooks set, 4 min 6 s): 12/12 pass, results `b49e29a9e5ea`, the same hash as the run on piece 11's commit. **Found at 3F's cross-reference check:** the first form cut a sentence from failure mode #17 that `SESSION_RUNNER.md:151` and `RECOMMENDED_SKILLS.md:37` both cite as its home; the cut moved to `:151`'s list and one anecdote sentence paid the difference (the first form was -26 B). Word scan (`fork-word-scan.sh`): one hit, the maintainer's own word `upstream` inside failure mode #27's unchanged text, identical on `upstream/main`; none in the commit message; the control exits 1. `docs/planning/issue100-fixes-plan.md` updated: status line, piece 3 block (the built paragraph, the five ways it differs from the plan), D8 row (asked again, answered), §6 register row, §7 evidence paragraph; `piece3-gates-output.txt` saved. Not done on purpose: its pull request text, and whether and how it is sent (it reads `OVER` on a fresh sync until #103 merges). Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S463 evidence for piece 3 -- merge trials (0 regions added against the five open heads) and seven scratch projects, as saved scripts; nothing sent to KJ5HST/methodology

`piece3-merge-trials.sh`: piece 3 (`2ff995d0`, one commit on `upstream/main` `d50ce290`) against #103, #102, #99, #98 and #96 and against piece 11 by `git merge-tree` with the attributes off (GitHub's view): **0 conflict regions added** anywhere (#96's one `CHANGELOG.md` region is its own baseline). The runner alone, merged in the order #102, #99, piece 11, piece 3, is 53,044 B: headroom 78 B under main's ceiling (53,122 B) and 122 B under #99's (53,166 B; #99 sets the runner's bytes per token to 2.813), against 50 B and 94 B without the piece. `piece3-scratch-projects.sh`: the new step's command run in seven scratch projects (stock files from `upstream/main`: exit 2 `OVER`; stock files from #103's head: exit 1 `UNMEASURED`; the template `CLAUDE.md` unedited: exit 1 `WARN`; a hand-written purpose: exit 0 `OK`; an unmeetable structure check: exit 2 `INSTRUMENT-FAILED`; no `../methodology`: exit 1 `UNMEASURED`; no config: exit 3), so every headline word the step names was produced. Both scripts and their saved output are in `docs/planning/issue100-plan-evidence/`. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S463 claim (in progress) -- build piece 3 of the issue-100 plan locally, stacked on #103; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Build piece 3 locally (Recommended)'; the other three options were: send piece 11 as its own pull request, fix Phase 0's upstream read-back, buy a cold read of piece 11's text). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today and equal to S462's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known; the later events on #95 are the fork's own cross-references from #103), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` held four receipts, so no trim (S464 trims before its claim). The deliverable is piece 3 of `docs/planning/issue100-fixes-plan.md` (finding F2: a session runs the budget tool): the runner's Phase 0 step 5 and 3F wording, one local commit on a local branch, net bytes zero, merge-trialed against the five open heads; its wait (decision D8) ended when the maintainer replied on #95 on 2026-11-26. Phase 3F records the rest.

### 2026-10-24 · [ad hoc] S44 close-out — merged branch feat/sync-manifest-at-ref deleted

- **Action (non-commit):** closes the S44 claim entry. `git branch -d` (the safe form, which refuses an unmerged
  branch) and `git push origin --delete`; after `fetch --prune` no ref remains, and the GitHub API returns 404 for the
  branch. Its commits stay reachable from `main` through `e107356`.

### 2026-10-24 · [ad hoc] Delete the merged branch `feat/sync-manifest-at-ref` (in progress)

- **Action:** session S44 claimed on `main`, on the operator's "delete it". The branch is PR #91's (D8), merged at
  `e107356`; local and origin both point at `9ac2d4b`, 0 commits ahead of `main`.

### 2026-10-24 · [ad hoc] S43 close-out — PR #94 comment posted

- **Action:** S43's receipt completed in `HANDOFFS.md`. Next: wait for rmsharp's `SESSION_NOTES.md` PR and any reply
  on issue #97.

### 2026-10-24 · [ad hoc] PR #94: comment to rmsharp after the merge — calls (a)–(d) answered

- **Action (non-commit):** S43, with the operator's OK on the full text:
  [comment](https://github.com/KJ5HST/methodology/pull/94#issuecomment-6390853199), read back from the API
  (identical). It reports the merge (`d32c6c0`), answers rmsharp's four calls (keep refusing a foreign `PREFIX`; the
  front-matter warning goes in the second PR; `1670c5d` kept; open the second PR now), lists three wording
  follow-ups, and points to issue #97.

### 2026-10-24 · [ad hoc] PR #94: comment to rmsharp after the merge (in progress)

- **Action:** session S43 claimed on `main`. Post the operator-approved comment on merged PR #94: answers to
  rmsharp's calls (a)–(d), three small follow-ups, and a pointer to issue #97.

### 2026-10-24 · [ad hoc] S42 close-out — PRs #92 and #94 merged, issue #97 opened

- **Action:** closes the S42 claim entry (*Merge PRs #92 and #94; open an issue for a trim proof false OK (in
  progress)*). Three actions, entries below. `main` pushed; GitHub reads both PRs MERGED (2026-10-24T23:06:54Z).
  Issue #93 stays open: its `SESSION_NOTES.md` shards are the follow-up PR's. A comment to rmsharp on #94 is drafted
  for the operator, not posted.

### 2026-10-24 · [ad hoc] Opened issue #97 — the trim proof reads OK after a lossy trim if the shard is deleted and restored

- **Action (non-commit):** S42, on the operator's "open the new issue":
  [issue #97](https://github.com/KJ5HST/methodology/issues/97), read back from the API. The proof's walk
  (`git log --diff-filter=A -1`) takes the newest commit that added the shard, so after a delete and a restore it
  judges the restore commit and prints OK. Present since 1.5.0. A self-contained repro is in the issue; taking the
  oldest add instead gives exit 1 on it (measured).

### 2026-10-24 · [ad hoc] Merge of PR #94 — trimmer 1.8.2 (refs issue #93)

- **Action:** S42. `d32c6c0` merges rmsharp's `fix/trim-verify-false-red-issue93` (range `f34769f..1670c5d`, 14
  commits, each with its own entry carried by the merge) locally, `--no-ff`, `CHANGELOG.md` by union; every line
  the branch added to the ledger survives. Not in it: the `SESSION_NOTES.md` ledger entry, which follows in its own
  PR. Gates on the merged tree, in a clean clone: `quality_ratchet: 12/12 pass · 0 fail · 0 unmeasured · results
  b49e29a9e5ea · manifest 06181a10ec42`.

### 2026-10-24 · [ad hoc] Merge of PR #92 — v4.2 release documentation

- **Action:** S42. `2e9cad5` merges rmsharp's `docs/release-v4.2` (range `f34769f..8a232bb`, 2 commits; their
  entries — the release documentation and *Recorded: v4.2 tagged and released by rmsharp* — carried by the merge)
  locally, `--no-ff`, `CHANGELOG.md` by union. The `v4.2` tag stays at `f34769f`.

### 2026-10-24 · [ad hoc] Merge PRs #92 and #94; open an issue for a trim proof false OK (in progress)

- **Action:** session S42 claimed on `main`, on the operator's "do the merges. open the new issue". Both heads were
  verified first: #92 at `8a232bb` (rmsharp's three fixes) and #94 at `1670c5d` (all nine review points fixed,
  `SESSION_NOTES.md` split out). Merge locally, `--no-ff`, #92 first; gates on the merged tree.

### 2026-10-19 · [issue #93] A failed history walk is "the proof did not finish", not a pass; found while testing, not in the review (`TRIM_VERSION` 1.8.2)

- **Action:** not one of the maintainer's nine points; found while writing the tests for the first. The proof finds the trim
  commit with `git log --diff-filter=A -1 -- <shard>` and discarded both its stderr and its failure. An EMPTY answer means the
  shard is not in history yet (an uncommitted trim, proved against HEAD); a walk that FAILS, such as a treeless partial clone
  whose remote is gone or a damaged object store, read the same way, so a committed trim was proved against a working tree
  that equals HEAD and the proof printed `OK: L1, L2/front-matter, L3 hold` having compared nothing. Measured
  (`docs/planning/pr94-response-evidence/finding_history_walk_failure.py`): with the parent's root tree deleted from the object
  store, the proof exits 0 with OK under 1.5.0, 1.8.1 and the tree before this commit. The shell head now ends
  `|| { ... exit 3; }`: a failed walk is exit 3 with its reason. `tools/test_methodology_trim.py`:
  `TestAFailedHistoryWalkIsNotAnUncommittedTrim`, 3 tests (a committed trim proved against its commit; an uncommitted one still
  proved against HEAD; the failed walk at exit 3 with neither OK nor "not yet committed"); 227 tests (2 skipped), up from 224;
  the `trimmer-unit-tests` gate 224 → 227, a tightening. 2 mutants (the failure ignored, the failure at exit 1) killed. This
  commit is separable: drop it and the nine points stand. A patch release.

### 2026-10-19 · [issue #93] The timing rule is the one the proof enforces, no stronger (`TRIM_VERSION` 1.8.2)

- **Action:** the first half of the maintainer's fourth point. 1.6.0 to 1.8.1 said "trim while record 0 is complete -- before
  the claim, or after the finalize is committed -- never in the same commit", and `FRONTIER_PENDING_STUB` advised finalizing
  first or trimming before the claim. Measured (`verify_points.py` point 4a): a trim committed on its own while record 0 is a
  pending stub gets a passing proof, exit 0, because record 0 is untouched in that commit; the warning advised against a safe
  order. The rule is now what the proof enforces: **give the trim a commit of its own, never in the same commit that edits
  record 0.** One wording, pinned in the same words in `TRIM_TIMING_RULE`, the proof's two notes, both write-time warnings and
  `FRAMEWORK_APPARATUS.md`, which now also says what is fine (a trim committed on its own while record 0 is a stub).
  `FRONTIER_PENDING_STUB` says a trim is safe while it stays a stub provided it goes in a commit of its own, and no longer
  advises "either finalize first or trim before the claim". Wording only: no verdict, no exit status and no finding code
  changes. The second half of that point, an `ACTIVE TASK` edit in the trim commit failing L2 after the trimmer printed `L2_OK`,
  concerns `SESSION_NOTES.md`'s mutable front matter and goes with that file's own change. `tools/test_methodology_trim.py`:
  `TestTheTimingRuleIsTheOneTheProofEnforces`, 3 tests (the passing trim-alone proof; the warning's words; the constant and
  template carry no retired phrase), and the older pinned-wording tests updated to the new phrase; 224 tests (2 skipped), up
  from 221; the `trimmer-unit-tests` gate 221 → 224, a tightening. 4 mutants (the old constant, the old warning advice, the old
  stub note, the old generic note) all killed. A patch release. Historic entries above that quote the old wording are left as
  written: a committed entry is never edited.

### 2026-10-19 · [issue #93] Every kind of other failure is pinned against the stub label (tests only; `TRIM_VERSION` unchanged)

- **Action:** the maintainer's ninth point. The stub label needs "nothing else failed": `other_fails` is every failure that is
  not L1 or L3, which is the L2 family in four kinds (a front-matter line lost, a front-matter line leaked into the shard, the
  footer altered, the footer migrated into the shard). One test pinned the first. Measured on the 1.8.1 tree: narrowing
  `other_fails` to `L2 FRONT MATTER lost` survived the whole suite (mutants M1 here), and so did "all L2", which is equivalent
  (every failure string starts with `L1`, `L2` or `L3`, so it selects the same set). No code changes.
  `tools/test_methodology_trim.py`: `TestTheStubLabelNeedsEveryKindOfOtherFailureToBeAbsent`, 5 tests: for HANDOFFS.md a stub
  finalize alone (control, exit 4) and with a front-matter line leaked into the shard (exit 1, no label); for a ledger with a
  footer (the CHANGELOG fixture with a stub marker declared on the frozen proof, because the shipped CHANGELOG.md declares
  none) the control, the footer altered and the footer migrated into the shard (exit 1, no label). 221 tests (2 skipped), up
  from 216; the `trimmer-unit-tests` gate 216 → 221, a tightening. 8 mutants of `other_fails` (narrowed to each single kind,
  to each pair or triple, and emptied) all killed; the equivalent one survives, as it must.

### 2026-10-19 · [issue #93] The frontier note and the record-0 diff are printed only when no other record moved (`TRIM_VERSION` 1.8.2)

- **Action:** the maintainer's eighth point. The generic note ("the only missing record is the frontier one ... the shape a
  bundled finalize leaves") and the record-0 diff speak about record 0 alone, but were printed whenever record 0 was edited,
  even when other records were reordered as well: the proof ended at exit 1 with L1 and L3 FAIL lines and a reassuring note,
  and said nothing of the reorder (reproduced, `verify_points.py` point 8). The stub label already required `rebuilt == br[1:]`
  (every record but record 0 byte-identical and in order); that condition is now one name, `others_intact`, and gates the
  generic note and the diff too. When it fails, a note says the other record(s) were reordered, edited or dropped as well, that
  this is not the bundled-finalize shape, and that no diff is shown because it would hide the rest. No verdict and no exit
  status changes. `tools/test_methodology_trim.py`: `TestTheFrontierNoteAndDiffAreForTheFrontierAlone`, 3 tests (control:
  record 0 edited alone keeps note and diff; a reorder beside the edit; a stub finalize beside a reorder, still unlabelled and
  with no diff); 216 tests (2 skipped), up from 213; the `trimmer-unit-tests` gate 213 → 216, a tightening. 4 mutants (the
  note back, the diff back, `others_intact` always true, the wrong slice) all killed. A patch release.

### 2026-10-19 · [issue #93] `--reverify` refuses a carriage return or a NUL in a lifted `RECORD_START` (`TRIM_VERSION` 1.8.2)

- **Action:** the maintainer's seventh point. The lift shape for `RECORD_START` excluded only a newline, so a carriage return
  went into the raw string literal that Python reads from the heredoc: the tokenizer reads a CR as a newline, the proof is a
  `SyntaxError`, and bash reports the interpreter's exit 1, the FAIL code (reproduced, `verify_points.py` point 7: `--reverify`
  exit 1 with `SyntaxError: unterminated string literal`). Testing it, a NUL did worse: bash cannot be handed one, and
  `--reverify` itself died with `ValueError: embedded null byte`. The shape is now `[^"\r\n\x00]*`, so both are
  `REVERIFY_NOT_LIFTABLE` at exit 3, by name. `REGEN_PATTERNS` and `STUB_PATTERN` go through `repr()`, which escapes both, and
  the other lifted values have fixed shapes. `tools/test_methodology_trim.py`: `TestReverifyRefusesARecordStartItCannotSplice`,
  3 tests (control; CR; NUL); 213 tests (2 skipped), up from 210; the `trimmer-unit-tests` gate 210 → 213, a tightening. 3
  mutants (the old shape, CR allowed, NUL allowed) all killed. A patch release.

### 2026-10-19 · [issue #93] `--reverify` refuses a frozen proof whose link prefix it cannot honour (`TRIM_VERSION` 1.8.2)

- **Action:** the maintainer's sixth point. `--reverify` lifts the grammar lines of a frozen proof and fills today's template
  with them, but not `PREFIX`, which is a constant of the template (`"../../"`: the writer always puts a shard two directories
  below the root). A proof written for another depth passes as written and, re-derived under `"../../"`, cannot invert a link
  and reads exit 1: a verdict about neither. Reproduced (`docs/planning/pr94-response-evidence/verify_points.py`, point 6): a
  shard one directory down, `PREFIX = "../"`, frozen proof exit 0, `--reverify` exit 1. `lift_grammar` now reads the line and
  refuses (`REVERIFY_NOT_LIFTABLE`, exit 3) when it is missing, appears twice, is not `PREFIX = "..."`, or is not
  `REBASE_PREFIX`, naming both values. All 179 frozen proofs of the contributor's fork carry `"../../"` and still lift.
  `tools/test_methodology_trim.py`: `TestReverifyRefusesAPrefixItCannotHonour`, 4 tests (control: the untouched proof; another
  depth; no line; another form, and two lines); 210 tests (2 skipped), up from 206; the `trimmer-unit-tests` gate 206 → 210, a
  tightening. 3 mutants (any value accepted, a missing line not refused, the form check dropped) all killed. A patch release.

### 2026-10-19 · [issue #93] `HANDOFFS.md`'s stub marker is scoped to the receipt's own fence (`TRIM_VERSION` 1.8.2)

- **Action:** the maintainer's fifth point. The marker was `^status: pending\s*$` searched over the whole record, so a COMPLETE
  receipt with that line anywhere in its record (commentary after the fence, a second fenced block) was read as a stub, and a
  trim commit that also lost data from it was labelled "a recognised stub finalize" at exit 4 instead of failing plainly at
  exit 1. Reproduced (`docs/planning/pr94-response-evidence/verify_points.py`, point 5): a complete record 0 with a stray line,
  its `what_was_done` cut from 34,000 B to 1 B in the trim commit, read exit 4 with "record 0 was a pending stub". The marker
  is now `\A(`{3,}|~{3,})handoff[^\n]*\n(?:(?!\1)[^\n]*\n)*?status: pending[ \t\r]*$` (multiline): the line must be inside
  the fence that opens the record, whose own opening run of backticks or tildes closes it; a lazy line-by-line scan, linear in
  the record (guarded by a test on 400,000 lines). The write-time `FRONTIER_PENDING_STUB` warning keys on the same marker, so
  it is quiet for such a receipt too. What it does not change: a proof frozen by 1.6.0 to 1.8.1 carries the old marker in its
  `STUB_PATTERN` line, and `--reverify` lifts what the proof carries. `tools/test_methodology_trim.py`:
  `TestTheHandoffsStubMarkerIsScopedToItsFence`, 7 tests, and `test_the_proofs_grammar_carries_the_ledgers_stub_pattern` now
  uses real receipts and gains the bare-line case; 206 tests (2 skipped), up from 199; the `trimmer-unit-tests` gate 199 → 206,
  a tightening. 6 mutants (the old marker, the fence-closing guard, the trailing-space and CR tolerance, the four-backtick
  fence, the start anchor, the line-start requirement) all killed. A patch release.

### 2026-10-19 · [issue #93] The generated proof's Python runs isolated, so a module planted in the checked tree does not run (`TRIM_VERSION` 1.8.2)

- **Action:** the maintainer's second requested change. The proof reads the tree it checks, and `python3 -` puts the working
  directory first on its import path, so a `difflib.py` or `subprocess.py` at the repository root ran inside the proof and the
  verdict was still exit 0; `--reverify` runs a proof on a tree someone else handed you. Measured with a planted module that
  writes a marker file and then loads the real one (`docs/planning/pr94-response-evidence/point2_planted_module.py`): under
  1.5.0 a planted `subprocess.py` ran in the frozen proof (so the exposure is older than this pull request: the 1.5.0 template
  imports `subprocess`, not `difflib`); under 1.8.1 both ran, in the frozen proof and in `--reverify`; now neither does. In
  `VERIFY_TEMPLATE` the interpreter line is `python3 -I -` (isolated: no working directory on the path, no `PYTHON*`
  environment); the proof uses the standard library only, and `LIVE`, `SHARD` and `TRIM_SHA` reach it through the process
  environment, which `-I` does not touch. Frozen proofs keep their bytes (and so `python3 -`); `--reverify` renders today's
  template, so it is safe on any shard. `tools/test_methodology_trim.py`: `TestAPlantedModuleDoesNotRunInTheProof`, 3 tests
  (the fixture proved first, by putting the old interpreter line back and watching both planted modules run at exit 0; a proof
  written now; `--reverify` of a proof frozen with the old line); 199 tests (2 skipped), up from 196; the
  `trimmer-unit-tests` gate 196 → 199, a tightening. 3 mutants (plain `python3 -`, `-E`, `-s`) all killed. A patch release.

### 2026-10-19 · [issue #93] Exit 3 is for a ref or object the clone cannot read; a path missing from a readable commit is a FAIL again (`TRIM_VERSION` 1.8.2)

- **Action:** the maintainer's first requested change on the pull request. A trim commit that also `git rm`s the live ledger
  made the generated proof end `verify: cannot read <commit>:HANDOFFS.md -- the proof did not finish; this is not a
  verdict (exit 3)`, where 1.5.0 exited 1: a total loss read as "no verdict". Reproduced on the 1.8.1 tree and on 1.5.0
  (`docs/planning/pr94-response-evidence/point1_removed_ledger.py`). In `VERIFY_TEMPLATE`, `show(ref, path)` now asks three
  questions in order: can the commit be read (`git rev-parse --verify <ref>^{commit}`), can its tree be read and does the
  path appear in it (`git ls-tree`), can the blob be read (`git show`). The first and third failing, or the tree unreadable,
  are `unfinished()` (exit 3, unchanged); the path absent from a readable tree is the new `absent()` (a `FAIL:` line, exit
  1). `readf()` makes the same cut in the working-tree mode: a file that does not exist is `absent()`; a file that is there
  and cannot be read (a directory in its place) stays `unfinished()`. `FRAMEWORK_APPARATUS.md`'s exit-3 sentence is
  qualified the same way. `tools/test_methodology_trim.py`: `TestAPathMissingFromAReadableCommitIsAFail`, 8 tests (the
  fixture proved first; the deleted live ledger at exit 1 for the frozen proof and for `--reverify`; the live ledger and
  the shard missing from the working tree at exit 1; the parent commit, a tree and a blob this clone cannot read at exit
  3), and the existing shard-file test now splits missing (exit 1) from present-and-unreadable (exit 3); 196 tests (2
  skipped), up from 188; the `trimmer-unit-tests` gate 188 → 196, a tightening. 8 mutants (`absent()` at exit 3, without
  its FAIL line, the two missing-path sites back to the abort, `readf` treating every `OSError` as missing, the
  tree-lookup check dropped, an unreadable blob or ref made a FAIL) all killed by the intended test. A patch release.

### 2026-10-18 · [ad hoc] S41 close-out — PR #94 review comment posted

- **Action:** S41's receipt completed in `HANDOFFS.md`. Next: wait for rmsharp's fixes, then merge #92 and #94
  locally.

### 2026-10-18 · [ad hoc] PR #94: review comment to rmsharp — request changes

- **Action (non-commit):** S41, with the operator's OK on the full text:
  [comment](https://github.com/KJ5HST/methodology/pull/94#issuecomment-6258571753), read back from the API
  (identical). It asks for two fixes before merge (exit 3 masks a total loss; `--reverify` imports modules from the
  checked tree, fix `python3 -I`) and for the `SESSION_NOTES.md` table entry to be split into its own PR, plus
  items 4–9.

### 2026-10-18 · [ad hoc] PR #94: review comment to rmsharp (in progress)

- **Action:** session S41 claimed on `main`. Post the operator-approved review of PR #94 (head `1082d3b`): request
  changes. Two fixes before merge (exit 3 masks a total loss; `--reverify` imports modules from the checked tree), and
  a request to split the `SESSION_NOTES.md` table entry into its own PR.

### 2026-10-18 · [ad hoc] S40 close-out — PR #92 review comment posted

- **Action:** S40's receipt completed in `HANDOFFS.md`; next step is to wait for rmsharp's fixes, then merge locally
  with one entry and one receipt for the merge.

### 2026-10-18 · [ad hoc] PR #92: review comment to rmsharp — three text fixes before merge; leave the `v4.2` tag

- **Action (non-commit):** S40, with the operator's OK on the full text:
  [comment](https://github.com/KJ5HST/methodology/pull/92#issuecomment-6257621669), read back from the API (body
  identical to the approved text). It asks for three fixes before merge: the release notes describe two branch-only
  defects (`9b69070`) as shipped; the release needs its own ledger entry; and the adopter line should say D8 lives in
  non-distributed `bin/`. It also answers the PR's question: leave `v4.2` (lightweight) at `f34769f`.

### 2026-10-18 · [ad hoc] PR #92: review comment to rmsharp (in progress)

- **Action:** session S40 claimed on `main`. Post the operator-approved review of PR #92 (head `fa2bb5d`): three text
  fixes before merge (release notes describe two branch-only defects as shipped; the release has no ledger entry of
  its own; the adopter line omits that D8 lives in non-distributed `bin/`), and the answer on the tag: leave `v4.2`
  at `f34769f`.

### 2026-10-17 · [issue #93] An abort before the proof's checks exits 3, "the proof did not finish", not 1, the FAIL code (`TRIM_VERSION` 1.8.1)

- **Action:** closes a gap that a 54-shard `--reverify` sweep of the adopter repository exposed in [issue #93](https://github.com/KJ5HST/methodology/issues/93):
  the generated proof's `show()` ended in `sys.exit("verify: cannot read ...")`, which prints the text and exits 1, the FAIL
  code, so a proof that could not read an artifact from git -- and so had compared nothing -- read as a trim that lost
  something. Seen once in the 54-shard `--reverify` sweep of the adopter repository (`rmsharp/nprcgenekeepr`): a blob fetch
  from the partial clone's promisor remote failed, `docs/archive/SESSION_NOTES-through-2026-09-26-2.md` read exit 1, and the
  re-run read 0. In `VERIFY_TEMPLATE` every abort before the checks -- a `git show` that fails, a live or shard file that
  cannot be read -- now goes through one `unfinished(why)`: the reason to stderr and exit 3, the code the proof's shell head
  already uses when it cannot reach the repository root and the code `--reverify`'s legend gives "the proof did not finish".
  Frozen proofs keep their bytes (exit 1 where they always did); `--reverify` renders today's template, so it reads 3 there.
  Reproduced on that adopter's clone with the promisor remote pointed at a dead path: the frozen proof and `--reverify` under
  1.8.0 both exit 1 with `verify: cannot read 7a55e19^:SESSION_NOTES.md`; under 1.8.1 `--reverify` exits 3 with the same
  reason and no `FAIL:` line. `FRAMEWORK_APPARATUS.md`'s `--reverify` sentence gains the case. `tools/test_methodology_trim.py`:
  `TestAnAbortBeforeTheChecksIsNotAVerdict`, 4 tests on a depth-1 clone of a trimmed repository (the trim commit's parent
  absent: the field case, not a mock): the fixture proved first (the same proof holds where the parent is readable), the
  frozen proof at exit 3 with its reason and neither `FAIL:` nor `OK:`, `--reverify` at exit 3, and a shard file that cannot
  be read as the same abort; 188 tests (2 skipped), up from 184; the `trimmer-unit-tests` gate 184 → 188, a tightening; 6
  mutants (exit 1 restored in `show()`, `unfinished()` at 1 and at 0, `readf()` unguarded, the reason unprinted, its words
  dropped) all killed by the intended test. Measured on that adopter's 54 proofs with the remote alive: every shard reads the
  same code under 1.8.1 as under 1.8.0. A patch release: no verdict on a readable tree changes.

### 2026-10-16 · [issue #93] the proof prints the record-0 diff (`TRIM_VERSION` 1.8.0)

- **Action:** the generated proof, and so `--reverify`, now prints a unified diff of record 0 against the record that
  replaced it whenever the frontier was edited in the trim commit, for the recognised stub finalize (exit 4) and the
  generic edit (exit 1) alike and for nothing else: output, not a verdict, so no exit status changes (issue #93's first
  suggestion). A reader judges in seconds what the proof cannot. `FRAMEWORK_APPARATUS.md`'s timing-rule paragraph names
  the diff. `tools/test_methodology_trim.py`: `TestTheProofPrintsTheRecord0Diff`, 3 tests (the stub finalize at exit 4
  with its diff, the generic frontier edit at exit 1 with its diff, and no diff when a record other than the frontier is
  edited); 184 tests (2 skipped), up from 181; the `trimmer-unit-tests` gate 181 → 184, a tightening. A minor release:
  new proof output, no verdict changes.

### 2026-10-05 · [issue #93] `methodology_trim.py --reverify <shard>` re-derives a frozen proof under today's template, read-only (`TRIM_VERSION` 1.7.0)

- **Action:** answers the third of the three causes in [issue #93](https://github.com/KJ5HST/methodology/issues/93): a
  generated `.verify.sh` is a frozen artifact, so a fix to the template never reaches a proof already written, and an
  adopter holds red proofs of lossless trims with no way to ask what today's template says. `starter-kit/methodology_trim.py`
  gains `--reverify <shard>` (the shard or its `.verify.sh`): it lifts `LIVE`, `SHARD` and the record grammar out of the
  frozen proof, fills the CURRENT `VERIFY_TEMPLATE` through the new `render_verify` (`build_verify` is now a spec-to-values
  wrapper over it, so there is one filler), runs it, and prints the verdict under a banner saying it is a claim about
  today's logic and not about the artifact that was shipped. It writes nothing and leaves the frozen proof alone. The exit
  status is the proof's own (0 holds, 1 a FAIL, 4 a recognised stub finalize) or 3 for a shard it will not re-derive; a
  signal death reads as 3, never as a pass. **The lift is strict**, because the text is spliced into an unquoted shell
  assignment and into Python the proof executes: each of the six required lines (`LIVE`, `SHARD`, `RECORD_KIND`,
  `RECORD_START`, `FENCE_INFO`, `FOOTER_MODE`) must match, whole, the form the template writes; `REGEN_PATTERNS` and
  `STUB_PATTERN` are parsed as literals and never evaluated; paths may not be absolute or contain `..`; anything else is
  refused by name (`REVERIFY_NOT_LIFTABLE`, `REVERIFY_NO_PROOF`, `REVERIFY_SHARD_MISMATCH`, `REVERIFY_CANNOT_RUN`). A proof
  that predates a line gets today's value and the banner says so (`REVERIFY_SUBSTITUTED`): no regenerated fields before
  1.1.2, the stub marker from the ledger table by the live file's basename before 1.6.0. `--reverify` refuses to be
  combined with any flag that writes or selects a ledger. `FRAMEWORK_APPARATUS.md` names the flag in the timing-rule
  paragraph. `tools/test_methodology_trim.py`: `TestReverify`, 27 tests, including four payload tests (a shell payload
  in `LIVE`, a Python payload in `RECORD_START`, an expression in `REGEN_PATTERNS` or `STUB_PATTERN`, a shard file name carrying
  a shell payload), each with a control showing the payload is live when spliced naively, a writes-nothing snapshot, and a
  round trip pinning that what the tool writes is unchanged; 181 tests (2 skipped), up from 154; the `trimmer-unit-tests` gate 154 → 181, a
  tightening. A minor release: a new flag. What it cannot do: it produces a second verdict and changes no frozen proof, so a
  red proof stays a red artifact.

### 2026-10-05 · [issue #93] A bundled stub finalize is named in the proof (exit 4), warned about before the write, and the timing rule is stated once (`TRIM_VERSION` 1.6.0)

- **Action:** fixes the first of the three causes in [issue #93](https://github.com/KJ5HST/methodology/issues/93): a
  close-out commit that also trims always read red, because the session's own newest record goes from a `status: pending`
  claim stub to the full record in the same commit, so its pre-trim bytes exist nowhere afterwards. Three parts, one commit.
  **The proof** (`starter-kit/methodology_trim.py`): `LedgerSpec` gains an optional `stub_marker`; `HANDOFFS.md` declares
  `^status: pending\s*$` (a line, `re.M`) and `CHANGELOG.md` declares none, deliberately — its lifecycle is "a committed
  entry is never edited", so a claim's `(in progress)` entry stays as written when close-out adds its own and is a final
  record, not a stub. The marker travels in the generated proof as `STUB_PATTERN` beside `REGEN_PATTERNS`. A frontier edit
  whose pre-trim record 0 matches it, whose replacement no longer does, with no other failure and every other record
  byte-identical and in order, prints one labelled `FAIL:` (the stub's size, the count of other records) instead of the
  generic L1/L3 pair, a `NOTE:` stating the timing rule, and exits 4; every near-miss keeps exit 1 and the existing BL-27
  note. It is still a FAIL, because BL-27's reason stands: a real loss can have this exact shape. A minor release: a new exit
  status and a new `LedgerSpec` field. **The writer:** `check_stub_frontier` adds two advisory findings (no exit code, the
  write proceeds): `FRONTIER_PENDING_STUB` when record 0 of the live ledger still matches the marker, and
  `FRONTIER_FINALIZE_UNCOMMITTED` when HEAD's record 0 was a stub and the working tree no longer holds it. Both state the
  consequence and the two ways out from one constant, `TRIM_TIMING_RULE`: trim while record 0 is complete, before the claim or
  after the finalize is committed, never in the commit that finalizes it. **The prose:** `FRAMEWORK_APPARATUS.md` (The
  Action Ledger, after the paragraph saying a trim earns its own commit) states the same rule, and the note a bundled
  frontier edit prints no longer calls bundling "this repo's own established practice", which contradicted that prose.
  `tools/test_methodology_trim.py`: `TestVerifyShNamesAStubFinalize` (8), `TestWriteTimeGuardForAStubFinalize` (12) and
  `TestTheTimingRuleIsStatedTheSameEverywhere` (5, one anchor phrase pinned in the constant, the prose, both notes, and the
  retired claim pinned gone); 154 tests (2 skipped), up from 129; the `trimmer-unit-tests` gate 129 → 154, a tightening. A
  proof already written is frozen and does not change.

### 2026-10-05 · [issue #93] The generated `.verify.sh`'s L2 `leaked` clause tests whole lines, not substrings (`TRIM_VERSION` 1.5.1)

- **Action:** fixes the second of the three causes in [issue #93](https://github.com/KJ5HST/methodology/issues/93).
  `starter-kit/methodology_trim.py`: `leaked` in `VERIFY_TEMPLATE` tested `ln in sfront or ln in "".join(sr)`, a substring
  test, so an archived record that merely quoted a front-matter line mid-line read as that line having travelled into the
  shard — a false red on a lossless trim. It now tests membership in the sets of whole lines of the shard's front matter and
  of its records, the `> 24` length filter kept. A patch release (1.5.0 → 1.5.1): no new finding code and no exit-status
  change. `tools/test_methodology_trim.py`: `TestVerifyShLeakedTestsWholeLines`, 5 tests, the clause's first coverage (no
  test named `leaked` existed): the two that quote a line mid-line fail on 1.5.0 and pass now, and the three controls (a
  whole line in the shard's front matter, a whole line in an archived record, a line under the length filter) pass on both.
  129 tests (2 skipped), up from 124; the `trimmer-unit-tests` gate 124 → 129, a tightening. A proof already written is
  frozen and does not change.

### 2026-10-03 · [ad hoc] v4.2 release documentation — `CLAUDE.md` §Versioning and README What's New

- **Action:** `CLAUDE.md` *Current version* v4.1 → v4.2 and the v4.2 §Versioning entry; `README.md` What's New in
  v4.2 (PR #91 / D8, which v4.1 named as not yet released). Tag and GitHub Release `v4.2` were created at `f34769f`
  (261 passed / 0 failed; ratchet 12/12). The release itself: [`CLAUDE.md` §Versioning](CLAUDE.md#versioning) v4.2
  (pointer, not re-narrated).

### 2026-10-03 · [ad hoc] Recorded: v4.2 tagged and released by rmsharp

- **Action (non-commit):** rmsharp tagged `v4.2` at `f34769f` (a lightweight tag; v3.8–v4.1 are annotated) and
  published its [GitHub Release v4.2](https://github.com/KJ5HST/methodology/releases/tag/v4.2) (created
  2026-10-03T01:37:10Z, published 02:55:21Z), with the README and §Versioning entries deferred to the release
  documentation entry above. Gate run at the tagged commit: 261 passed / 0 failed; ratchet 12/12. The tag stays at
  `f34769f` when those notes merge: a moved tag does not reach clones that already hold it. The release:
  [`CLAUDE.md` §Versioning](CLAUDE.md#versioning) v4.2.

