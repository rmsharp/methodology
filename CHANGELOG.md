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

---

## 2026-09

## 2026-11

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

### 2026-11-28 · [BL-130] S462 close-out -- piece 11's pull request text is DRAFTED locally (f9af858f, 0 regions added against the five open heads); nothing pushed or sent

Deliverable: the title and body of a pull request for piece 11 (finding 4 of upstream issue #100, built at S461 as `f9af858f`), `docs/planning/issue100-piece11-pr-draft.md`, with each statement's source beside it; scanned (exit 0, control exit 1); shown to him inline and not sent. Also measured and saved: a `CHANGELOG.md` entry would add a region against #103 only. Before the claim, `HANDOFFS.md` was trimmed by the written rule (`60d080cb`, S458 and S457 to `HANDOFFS-through-2026-11-28-2.md`; fold `15c6f61d`). Close-out: the fork's 26 gates read 26/26 on `5592443017c4` (a `--no-local` clone, serial, hooks set, 27 min 21 s, load 31.5 at the start, clean tree after; results `b6b527e3fe0a`, manifest `597970e9ef98`); the receipt is complete (self 8, predecessor 9) and the file holds four receipts (S462 to S459), so S463 does not trim and S464 trims before its claim; no row appended to the fork's learnings (considered #18, #54, #81, #94 and #97; nothing retired, so the retirement rule is not triggered). Owed to him, each his go-ahead with the text shown first: the text's edits and the route for piece 11, whether to buy a cold read (cost stated), the D8 re-ask, the push of local `main` to the fork. Nothing was pushed, posted, opened or commented; nothing was sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S462 piece 11's pull request text is DRAFTED locally (`docs/planning/issue100-piece11-pr-draft.md`); shown to the operator, not sent

Title and body for a pull request carrying `f9af858f` (finding 4 of upstream issue #100), in the maintainer's own terms: what it is for, the three edits with their line numbers and byte counts, the eleven lines that already agree, two things left alone on purpose (`BOOTSTRAP.md:382`; no ledger entry), adopter impact, checks, what is not shown, and one reading for him to confirm (3A's evaluation belongs to the session that wrote it). Every statement's source is in the table beside the text. `fork-word-scan.sh` exits 0 on the text, the commit's added lines and its message, and exits 1 on the same text with fork words added. The plan's status line and piece 11 block record the draft. Not sent, not pushed, no pull request opened, nothing posted: how it reaches him is the operator's decision, the text shown first.

### 2026-11-28 · [BL-130] S462 evidence for piece 11's pull request text -- a `CHANGELOG.md` entry would add a conflict region against #103; upstream's 12 gates re-run on `f9af858f`; nothing sent

Three files in `docs/planning/issue100-plan-evidence/`. `piece11-changelog-entry-trial.sh` (and its output) builds one temporary commit on `f9af858f` (no ref) with a `## 2026-11` section and one entry above `## 2026-10`, and merges it with each open head by `git merge-tree --write-tree` with attributes off: #103 exit 1 and 1 region (0 without the entry), #102, #99 and #98 exit 0 and 0, #96 exit 1 and 1 (1 without it too). It is why the text says piece 11 carries no ledger entry. `piece11-gates-rerun-output.txt` is upstream's `quality_ratchet.py --run` on a `--no-local` clone of `f9af858fce4c` (hooks set, serial, tree clean after, 2026-11-29T03:01:04Z to 03:07:53Z, load average 45 at the start): 12/12 pass, 0 fail, 0 unmeasured, results `b49e29a9e5ea`, manifest `06181a10ec42`, equal to S461's run of the same commit. `piece11-evidence.sh` re-run this session printed the same output as the saved file (7 s, not the 30 s the S461 receipt said). Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S462 claim (in progress) -- draft the pull-request text for piece 11 of the issue-100 plan locally; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Draft piece 11 text (Recommended)'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today and equal to S461's baseline: `upstream/main` `d50ce290`, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` held five receipts, so the trim ran before this claim (`60d080cb`, fold `15c6f61d`). The deliverable is the text only (title and body for piece 11, `f9af858f`), a local file in `docs/planning/`; it is shown to him and not sent. Phase 3F records the rest.

### 2026-11-28 · [ad hoc] S462 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-28 → 2026-11-28 | HANDOFFS-through-2026-11-28-2.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-28.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `60d080cb` (five records to three: the shard holds S458 and S457, read from its `session:` lines, and the live file keeps S461, S460 and S459; 61,210 B to 38,910 B before the fold). The trim was the written retention rule, `--cut 3 --force`; the shard's `.verify.sh` read OK. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-28-2.md` (2 record(s), 61,210 B → 38,910 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-28 → 2026-11-28) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-28-2.md`](docs/archive/HANDOFFS-through-2026-11-28-2.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-28-2.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-28-2.md.verify.sh)
rather than trusting a digest printed here. Live file 61,210 B → 38,910 B (−36.4%).

### 2026-11-28 · [BL-130] S461 close-out -- piece 11 of the issue-100 plan is BUILT locally (f9af858f on upstream/main, 0 regions added against the five open heads); nothing pushed or sent

Deliverable: piece 11 (finding 4 of #100, his answer (a) of 2026-11-26): runner step 3D replaces the previous session's section and the seed's last line agrees; two files, runner 52,839 B to 52,822 B; local branch `issue100-piece11`, not pushed. Self-assessment 8/10; predecessor (S460) scored 8/10: its baseline, ledger counts and piece-11 trigger were exact, and it said nothing of how piece 11 is built or where. Evidence: upstream's 12 gates 12/12 on `f9af858f`; the fork's 26 gates 26/26 on `e82c3ce8` (results `b6b527e3fe0a`, manifest `597970e9ef98`; 32 min 17 s under a load of up to 153). `HANDOFFS.md` now holds five receipts: S462 trims before its claim. No row appended to the fork's learnings (considered #94, #97, #54, #18, #81; the lesson is held by the merge trial and recorded in the plan's §6). Nothing was pushed, posted, opened or commented; local `main` is 15 commits ahead of the fork's `origin` after this commit.

### 2026-11-28 · [BL-130] S461 -- the plan and BL-130's row record piece 11 (53,965 B to 53,903 B of 54,000 B)

`docs/planning/issue100-fixes-plan.md`: piece 11's block recomposed from 'blocked on the maintainer's answer' to his answer and the build (a 'Built S461' paragraph in the style of pieces 1 to 6), the status line, §5 and §7 updated, and a §6 register row for the one finding (the first form's third file added a region against #103). `docs/planning/BACKLOG.md`: BL-130's index row says piece 11 is built (S461), that #98's rework was posted at S458 (the row still said its push and text waited for his go-ahead), and drops one clause that said piece 11 still waited for his reply; 62 B shorter. Nothing sent.

### 2026-11-28 · [BL-130] S461 -- piece 11 of the issue-100 plan is BUILT locally (commit `f9af858f` on `upstream/main` `d50ce290`, local branch `issue100-piece11`); its evidence is saved; nothing sent

His answer on #100 (2026-11-26, '(a), transient') was the trigger. The commit changes two files, 3 lines added and 3 removed: runner step 3D now says to replace the previous session's section with yours, keeping the ACTIVE TASK block (paid for by one cut, a sentence that restated 3A's rubric: runner 52,839 B to 52,822 B, headroom 283 B to 300 B), and the seed's last line no longer says history accumulates. Built in a scratch clone and brought back as a local branch; the branch was not pushed. A first form also reworded the budget seed's ACTIVE TASK note; the merge trial showed one added region against #103, the note stays true, so the edit was dropped. Measured on `f9af858f`: 0 regions added against #99, #98, #96, #102 and #103; `fork-word-scan.sh` clean (its control hits); upstream's 12 gates 12/12 in a clean clone (results `b49e29a9e5ea`, manifest `06181a10ec42`); the seed pair reads the same two findings before and after. Evidence: `docs/planning/issue100-plan-evidence/piece11-evidence.sh`, `piece11-evidence-output.txt`, `piece11-gates-output.txt`. Nothing was pushed, posted or opened.

### 2026-11-28 · [BL-130] S461 claim (in progress) -- build piece 11 of the issue-100 plan locally; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Build piece 11 locally (Recommended)'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today: `upstream/main` `d50ce290` unchanged, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` held four receipts: no trim (S462 trims). The deliverable is piece 11 of `docs/planning/issue100-fixes-plan.md` (finding 4 of upstream issue #100: the session-notes 'replace, not accumulate' wording), built on a local branch off `upstream/main`, measured, not sent anywhere. Phase 3F records the rest.

### 2026-11-28 · [BL-79] S460 close-out -- PR #96's corrected description is POSTED at his Yes and read back exact; nothing else sent

Deliverable: the corrected body of upstream pull request #96 (the maintainer's 2026-11-26 ask, 68 tests to 89, and the six other stale statements S459 found), posted by `gh api -X PATCH` at his Yes to the exact text shown inline, read back on the parsed JSON (5,839 B equal to the text sent; title and head `b4af3293` unchanged; `pr96-description-posted-v2-body.md` holds the live body). Close-out: the fork's 26 gates read 26/26 on `205d51e2f82f` (a `--no-local` clone, serial, hooks set, 30 min 22 s, load 8.46 at the start, clean tree after; results `d9ec7ccf50af`, manifest `597970e9ef98`); the `HANDOFFS.md` receipt is complete (self 8, predecessor 9) and the file holds four receipts (S460 to S457), so S461 does not trim and S462 trims before its claim; no row was appended to the fork's learnings (considered #81 and #18; nothing retired, so the retirement rule is not engaged). Owed to him, each his go-ahead with the text shown first: piece 11 of the #100 plan and the D8 re-ask; the push of local `main` to the fork (11 ahead). The one outward act was the PATCH of #96's body; nothing was pushed, and nothing else was sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-79] S460 -- BL-79's index row no longer says the description edit is owed

One sentence of `docs/planning/BACKLOG.md`'s BL-79 row changed: 'so a body edit is owed (his go-ahead)' became 'the description said 68 tests and the suite runs 89' plus 'S460: the corrected description is POSTED at his Yes (seven stale statements, not the count only), read back exact'. The row's older figures (68 tests at S254 and S349) are history and stay. `BACKLOG.md` 53,884 B to 53,965 B of its 54,000 B ceiling (35 B of headroom left: the next row needs a cut first); `bin/check-backlog-anchors` exits 0. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-79] S460 -- PR #96's description is POSTED on GitHub at his Yes: `gh api -X PATCH` of the body, read back exact (5,839 B); the title and the head `b4af3293` unchanged

One outward action, at his Yes to the exact text shown inline in the session (the picker 'Post #96' offered Yes and No). Pre-flight, read only, immediately before the write: #96 OPEN, DIRTY, head `b4af3293`, `updated_at` still his comment's (2026-11-26T20:19:23Z), the live body equal to S459's saved copy `pr96-description-posted-body.md` apart from one trailing newline (`gh api --jq .body` appends it), so nobody had edited it. `gh api -X PATCH repos/KJ5HST/methodology/pulls/96 -F body=@<the text>` (not `gh pr edit`) answered `updated_at` 2026-11-29T00:04:56Z (UTC). Read back on the parsed JSON: the body equals the text sent byte for byte, the title equals `pr96-description-posted-title.txt`, the head is `b4af3293`, #96 is still DIRTY at 2 comments and 0 reviews, '89 tests' is in the body and '68' and '258' are not; #103, #102, #99 and #98 are unchanged (CLEAN, 0 comments, 0 reviews), and the only comment since 2026-11-26T20:19:22Z is still his. `pr96-description-posted-v2-body.md` holds the live body; the README and the draft say POSTED. The text kept two phrases of the first body unchanged ('the operator reads', 'I held back'; the word scan hits the old body at the same two places). Not sent: anything else to `KJ5HST/methodology`.

### 2026-11-28 · [BL-79] S460 claim (in progress) -- post the corrected description of PR #96, the text shown to him first; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Post #96's corrected description (Recommended)'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today: `upstream/main` `d50ce290` unchanged, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already known), #103 `30cfc3d5`, #102 `c93f1feb`, #99 `47637be2` and #98 `63f8cf28` CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` held five receipts, so before this claim it was trimmed by the written rule (trim `7a153eda`, fold `09b397fc`, own commits). The deliverable is the posting of text S459 drafted: re-read the live body of #96 first, show him the exact text, post only on his Yes, read back. Phase 3F records the rest.

### 2026-11-28 · [ad hoc] S460 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-27 → 2026-11-28 | HANDOFFS-through-2026-11-28.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-27.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `7a153eda` (five records to three: the shard holds S456 and S455, read from its `session:` lines, and the live file keeps S459, S458 and S457; 58,500 B to 39,830 B before the fold, 39,382 B after). The trim was the written retention rule, `--cut 3 --force`; the shard's `.verify.sh` read OK. `bin/check-handoff` exits 0 after the fold. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-28.md` (2 record(s), 58,500 B → 39,830 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-27 → 2026-11-28) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-28.md`](docs/archive/HANDOFFS-through-2026-11-28.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-28.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-28.md.verify.sh)
rather than trusting a digest printed here. Live file 58,500 B → 39,830 B (−31.9%).

### 2026-11-28 · [BL-79] S459 close-out -- the corrected description for PR #96 is DRAFTED and shown to him; seven stale statements, not only the 68 tests; nothing posted, pushed or sent

Deliverable: the text only, `docs/planning/pr96-description-evidence/` (draft, posted copies, README, script, verbatim output); the body was read whole against the head `b4af3293` and re-measured on clean clones, so his one-number ask (68 to 89) became seven corrections and three additions, plus two items kept out of the text and put to him (#99 adds three conflict regions with #96; the real harness was not re-run on 1.1.1). The fork's 26 gates read 26/26 on `e18ad32fe65b` (results `12f73fb70f8a`, manifest `597970e9ef98`, 28 min 47 s, load 27 at the start). `HANDOFFS.md` holds five receipts after this close-out: the next session trims before its claim. Handoff evaluation of S458's: 9/10; self 8/10. No row appended to the fork's learnings: the lesson is an instance of fork Learnings #81 and #18 (rows considered; nothing retired, so the retirement rule is not triggered). Editing #96's description is a separate go-ahead, text shown first; nothing was sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-79] S459 evidence -- the script and the verbatim output behind every figure of the #96 description

`measure-pr96-figures.sh` reads each figure from git objects and three serial `--no-local` clones of the head `b4af3293`; `figures-output.txt` is its output: the close-out suite 89 tests OK with 18 mutant tests and 38 receipts, `bin/tests.sh` 262 passed and 0 failed, the dashboard tests 229 OK and 5 failures once a manifest row for the tool is added, `quality_ratchet.py --run` 13/13 pass, 0 unmeasured (quoted from its own clean-clone run, 7 min 52 s), and the merge trials: GitHub's view conflicts only in `CHANGELOG.md` for `main` and for #98, #102 and #103, and adds three regions in `.quality-gates.json` and `bin/tests.sh` for #99; a real merge with upstream's union driver exits 0. Local only; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-79] S459 -- the corrected description for PR #96 is DRAFTED (seven stale statements, not only the 68 tests); local only, not posted

His #96 comment of 2026-11-26 asked for one fix (68 tests, the suite at the head runs 89). The whole body was read against the head `b4af3293` and each figure re-measured on clean `--no-local` clones: the tool is 298 lines (posted: 258), the test file 850 lines and 89 tests (625 and 68), the gate floor 89 (68), the hook mutants 18 (15), the ledger entries 3 (2); the sentence 'the shipped tool differs from the file run on the harness in three docstring lines only' holds for the first two commits only (the third changes the receipt reader, the first-session case and the hook's no-receipt case); the merge-tree line named two old heads and is replaced by a merge into `main` `d50ce290`. Unchanged and re-measured: `bin/tests.sh` 262 passed, ratchet 13/13, 38 receipts, +544 B, +9 lines, five dashboard checks. Draft, posted text and README in `docs/planning/pr96-description-evidence/`; editing #96 is a separate go-ahead, text shown first. Nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-79] S459 claim (in progress) -- draft the corrected description for PR #96 (68 tests to 89), shown to him first; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('#96 description fix (Recommended)'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today: `upstream/main` `d50ce290` unchanged, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already shown), #103, #102, #99 and #98 CLEAN at 0 comments and 0 reviews, #96 `b4af3293` DIRTY at 2, the saved read-back script 0 failed. `HANDOFFS.md` holds four receipts before this claim, so no trim. The deliverable is the TEXT only: the edit of #96 is a separate go-ahead, text shown first. Phase 3F records the rest.

### 2026-11-28 · [ad hoc] S458 push record -- the fork's `origin/main` fast-forwarded to `28c34968` at his 'push' (26 commits, `a4ed8fa5..28c34968`); read back equal

His answer to the close-out report's last question ('push those to your fork or leave them'). Before: `origin/main` `a4ed8fa5` (live and fetched), local 26 ahead and 0 behind, a clean tree, `git merge-base --is-ancestor` yes. `git push origin main` to `rmsharp/methodology` (the fork, not `KJ5HST/methodology`); `git ls-remote` read `28c3496848585d01269f85975e3d95eb5c1c040b`, equal to local `main`. The 26 commits run from S453's push record (`6c7595dc`) through this session's post-close-out entry (`28c34968`): the sessions S454 to S458, among them this session's trim `feafeda8` and fold `8fa18d53`, the claim, the drafted text and its evidence, the receipt and the posting record. This entry is the one commit local `main` is ahead by afterwards, kept local as before. Nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S458 post-close-out -- PR #98 is REWORKED ON GITHUB at his 'post as it stands': the fork's branch force-pushed to `63f8cf28` and the new title and body posted; both read back equal

Two outward actions, at his Yes to the exact text shown inline in the close-out report, in the order the body needs (it names the new hashes). Pre-flight, read only: origin and the PR head at `65990cda`, #98 OPEN/CLEAN at 0 comments and 0 reviews, no comment since his 2026-11-26 reply on #96, `upstream/main` `d50ce290`. (1) `git push --force-with-lease=feat/trim-session-notes-ledger-issue93:65990cda origin feat/trim-session-notes-ledger-issue93` to the fork (`rmsharp/methodology`), a forced update `65990cda...63f8cf28`; `git ls-remote` read `63f8cf28`, and the PR's head read it on the first poll. (2) `gh api -X PATCH repos/KJ5HST/methodology/pulls/98` with the title (104 B) and the body (6,957 B as the API counts it): the read-back title and body are byte-identical to `rework-evidence/second-pr-rework-title.txt` and `second-pr-rework-body.md` after `rstrip`. After: #98 OPEN, CLEAN, MERGEABLE, 2 commits (`5b90339d`, `63f8cf28`), 0 comments, 0 reviews; the saved read-back script reads 0 failed. The posted-text files `second-pr-evidence/second-pr-title.txt` and `second-pr-body.md` now record the SUPERSEDED text. The body mentions #100, which adds a 'mentioned in' line on his issue (not checked). Not done: the push of local `main` to the fork (his Yes/No, unanswered). The receipt's statements that nothing was posted were corrected in place; the close-out entry below stays as written.

### 2026-11-28 · [BL-130] S458 close-out -- the new title and body for PR #98 are DRAFTED and shown to him (251 tests, trimmer 1.9.0); nothing posted, pushed or sent

Deliverable: the recomposed title and body for the two-commit rework, `rework-evidence/second-pr-rework-title.txt` and `second-pr-rework-body.md`, with the figures re-measured on the tip behind it (entries below). Close-out: the fork's 26 gates read 26/26 on `306b6eb37094` (a `--no-local` clone, serial, hooks set, 29 min 7 s, clean tree after; results `12f73fb70f8a`, manifest `597970e9ef98`); the `HANDOFFS.md` receipt is complete (self 8, predecessor 9) and the file holds four receipts (S458 to S455); no row was appended to the fork's learnings, so the retirement rule is not engaged. The lesson of the session, text posted under his account carries no first person, went to the memory note for outward text. Owed to him, each his go-ahead with the text shown first: the lease push of `63f8cf28` to #98's branch, then the title and body by `gh api -X PATCH`, each read back. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S458 -- the evidence behind the drafted text for PR #98: every figure the new body keeps was re-measured on the tip `63f8cf28`

`rework-evidence/draft-figures-output.txt` (verbatim, one section per measurement), `adopter_guard_two_ledgers.py` and `compare_with_main.py`, and a README section with the old-against-new table. Measured today in a `--no-local` clone of the branch: the trimmer suite 251 tests OK (2 skipped); the four follow-up mutants 4 of 4 killed; a proof's exit in a depth-1 clone by the trimmer that wrote it, 1.8.0 exits 1 and 1.8.1, 1.8.3 and 1.9.0 exit 3; the 24 ledger files (CHANGELOG.md and HANDOFFS.md of 12 projects) with the new warning on none of the 24 clean trees, on all 12 files that reach the check after a first-line edit, on none of the live trees, and the same exit code and finding codes as `main`'s trimmer on all 24. Carried from the previous session, not re-run: the 12 gates (12/12, results `f8ff173e21f4`) and the 12-mutant round (11 killed). `fork-word-scan.sh` on the text: no hit in the PR text (its first run hit six lines of first person, which were reworded); the one hit in the added lines is `BL-27`, upstream's own code. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S458 -- the new title and body for PR #98 are DRAFTED (two commits, 251 tests, trimmer 1.9.0); local only, not posted

`docs/planning/second-pr-evidence/rework-evidence/second-pr-rework-title.txt` (105 B) and `second-pr-rework-body.md` (about 7 KB, from 14.9 KB) recompose the text for the two-commit rework: the withdrawn commit's table entry, its three questions, 'Underneath', the 54-proof row and the adopter paragraph are gone; the follow-ups and the front-matter warning stay, with new versions (1.8.3, 1.9.0) and counts (227 to 232 to 251). One decision is put to the maintainer (follow-up 1: say so, or refuse with exit 3). The text avoids first person: it posts under his account, and 'I measured' would claim measurements he did not make. The posted text (`second-pr-title.txt`, `second-pr-body.md`) is untouched. NOT posted: the lease push and the `gh api -X PATCH` are his separate go-ahead, the text shown first. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [BL-130] S458 claim (in progress) -- draft PR #98's new title and body for the two-commit rework, shown to him first; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Draft #98 text (Recommended)'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, dashboard 72/100 and 0 high risks (the snapshot rides this claim); upstream read live today: `upstream/main` `d50ce290` unchanged, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already shown), #103, #102, #99 and #98 CLEAN at 0 comments and 0 reviews, #96 DIRTY at 2, the saved read-back script 0 failed. Before this claim `HANDOFFS.md` was trimmed by the written rule (trim `feafeda8`, fold `8fa18d53`, own commits). The deliverable is the TEXT only: the lease push and the edit of #98 are separate go-aheads, text shown first. Phase 3F records the rest.

### 2026-11-28 · [ad hoc] S458 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-15 → 2026-11-27 | HANDOFFS-through-2026-11-27.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-15.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `feafeda8` (five records to three: the shard holds S454 and S453, read from its `session:` lines, and the live file keeps S457, S456 and S455; 55,362 B to 36,960 B before the fold, 36,512 B after). The trim was the written retention rule, `--cut 3 --force`; the shard's `.verify.sh` read OK. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-27.md` (2 record(s), 55,362 B → 36,960 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-15 → 2026-11-27) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-27.md`](docs/archive/HANDOFFS-through-2026-11-27.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-27.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-27.md.verify.sh)
rather than trusting a digest printed here. Live file 55,362 B → 36,960 B (−33.2%).

### 2026-11-28 · [BL-130] S457 close-out -- #98 is reworked locally as he asked (tip `63f8cf28`, 251 tests, upstream's 12 gates 12/12, the fork's 26/26); nothing pushed or sent to KJ5HST/methodology

The `HANDOFFS.md` receipt for S457 is complete (self 8, predecessor 8; the predecessor's handoff scored 8: its commands and ledger state ran as written, but it said nothing of what a drop-and-rebase costs: renumbered versions and floors, the union driver re-adding entries, a fork code in the pushed head). The fork's 26 gates read 26/26 on `8d4b757435ca` (30 min 33 s, load 82 at the start). No row appended to the fork's learnings: considered #54, #90 and #18. The S457 entries carry two tags, `[BL-98]` on the claim (chosen before checking the id) and `[BL-130]` on the rest, the row that tracks his request. His, open, each with the text shown first: the force-push of the rework and a new title and body for #98; #96's description; piece 11 and the D8 re-ask; the push of local `main`.

### 2026-11-28 · [BL-130] S457 -- #98 is reworked LOCALLY as he asked on #100 (a): its first commit withdrawn, the other two rebased on `upstream/main` `d50ce290`; local tip `63f8cf28`, upstream's 12 gates 12/12; nothing pushed, nothing sent to KJ5HST/methodology

Branch `feat/trim-session-notes-ledger-issue93` moved from `65990cda` to `63f8cf28` (the old tip kept as `feat/trim-session-notes-ledger-issue93-before-s457`); `origin` and PR #98 still hold `65990cda`. Two commits: the wording fix is trimmer 1.8.3 (232 tests) and the front-matter warning is 1.9.0 (251 tests, the floor 251); versions, counts, messages and entries were renumbered by hand and the counts measured. One of the warning's 19 tests needed `SESSION_NOTES.md` as a ledger and is left out; 12 mutants, 11 killed, as before. Found on the way: the `merge=union` driver put the withdrawn commit's entries back in `CHANGELOG.md` on each pick (rebuilt); and the pushed head carries a fork-internal code, the stale header 'the fork's BL-118' that commit 1 added to the test file, which the rework removes (the scan's one remaining hit, `BL-27`, is upstream's own). Against the other open pull requests the tip adds no conflict region (#99: the same 5 as the old tip; #102 and #103 clean). Evidence: `docs/planning/second-pr-evidence/rework-evidence/`. Owed, his go-ahead each with the text shown first: the force-push, and a new title and body (the old ones describe the withdrawn commit).

### 2026-11-28 · [BL-98] S457 claim (in progress) -- rework #98 locally as he asked on 2026-11-26: drop its first commit, rebase the other two on `upstream/main`, retest; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose Phase 0 report and one picker ('Rework #98 locally (Recommended)'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, tree clean but for the dashboard snapshot (rides this claim); upstream read live today: `upstream/main` `d50ce290` unchanged, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already shown), #103, #102, #99, #98 CLEAN at 0 comments and 0 reviews, #103's body covers his three #95 requests. The deliverable is the LOCAL half only: the force-push to #98's branch and any comment on #98 are separate go-aheads, text shown first. Phase 3F records the rest.

### 2026-11-28 · [BL-114] S456 close-out -- the #95 pull request is OPEN as KJ5HST/methodology#103 (tip `30cfc3d5`, CLEAN); both ledgers trimmed; fork gates 26/26

The `HANDOFFS.md` receipt for S456 is complete (self 8, predecessor 9; the predecessor's handoff scored 9 for a dated-comments command and a read-back script that ran as written, an exact ledger state and a draft whose markers extracted first time, minus the unstated fact that the CHANGELOG trim needs his Yes and one wrong evidence file name). The fork's 26 gates on a scratch clone of the last work commit `1ba0cd005f2a`: quality_ratchet 26/26 pass, 0 fail, 0 unmeasured, results `9d1da63fbe69`, manifest `597970e9ef98`, 31 min 48 s. No row appended to the fork's learnings: the one slip (two receipts named from memory in the first trim message, amended before anything was pushed) is stated at least as generally by failure mode #11 and fork Learnings #18 and #30. The only outward acts of the session are the branch push to the fork and #103 on `KJ5HST/methodology`; nothing was pushed to the fork's `main`, and local `main` stays ahead of `origin/main`.

### 2026-11-28 · [BL-114] S456 opened KJ5HST/methodology#103 -- the #95 fix, 3 commits on `main` `d50ce290`, tip `30cfc3d5`, CLEAN, at his Yes to the exact text

After one picker ('Yes, push and open') that followed the full title and body shown inline. Re-checked first, in fresh trees: the tip's budget unit suite 161 passed; the same test file against `main`'s own tool, seeds and config 10 red of 161 (9 failures, 1 error), `main`'s own suite 148; the day-zero route exits 2 on `main` (`over=2`, `instrument,line_bytes,protected`) and 1 on the tip (`over=0`, `placeholder`); the fork-word scan 0 hits in the text, the added lines and the three commit messages; `--selftest` passes. NOT re-run: the 12-gate suite and `bin/tests.sh` on the tip (the commit S455 ran them on, 12/12 and 263 passed at a quiet load). `gh pr create -R KJ5HST/methodology --base main --head rmsharp:fix/seed-context-budget-issue95`, title and body from `docs/planning/issue95-pr-draft.md`, then read back from the API: title equal, body equal (5,459 B, same sha-256 prefix), 3 commits, 7 files, +227 -9, `mergeable` true and `clean`, not a draft, 0 comments, 0 reviews, no CI checks. `upstream/main` still `d50ce290`; #102, #99, #98 CLEAN, #96 DIRTY, all as before. The draft's status block and one wrong evidence name (`piece-merge-trials.sh` is `merge-trials.sh`) are corrected, and the BL-114 index row says OPENED (backlog 53,782 of 54,000 B; `BACKLOG-DETAIL.md.verify.sh` OK).

### 2026-11-28 · [BL-114] S456 pushed `fix/seed-context-budget-issue95` (tip `30cfc3d5`) to the fork's `origin`

`git push origin fix/seed-context-budget-issue95` at his Yes to the exact PR text: a new branch on `rmsharp/methodology`, which the pull request needs as its head. Read back before the pull request was opened: `git ls-remote` read `30cfc3d562d0` on `origin`, equal to the local branch. Sent nothing to `KJ5HST/methodology` by itself.

### 2026-11-28 · [BL-114] S456 claim (in progress) -- show the #95 pull request's text for his go-ahead and, on his Yes to that text, open it on KJ5HST/methodology

Claimed after 'go', a prose report and one picker ('Open the #95 PR'). Phase 0: 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, tree clean but for the dashboard snapshot (rides this claim); upstream read live today: `upstream/main` `d50ce290` unchanged, the only comment since 2026-11-26 20:19:22Z is KJ5HST's on #96 (already shown), #102, #99, #98 CLEAN at 0 comments. Before the claim, both ledgers were trimmed: `HANDOFFS.md` (`0f135100` and its fold `db969a97`, by the retention policy) and `CHANGELOG.md` (`67576665`, `--force` at his Yes). Nothing sent to `KJ5HST/methodology`. Phase 3F records the rest.

### 2026-11-28 · [ad hoc] Ledger trim: `CHANGELOG.md` → `docs/archive/CHANGELOG-through-2026-11-14.md` (64 record(s), 197,841 B → 98,788 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **64** record(s) (2026-11-11 → 2026-11-14) out of [`CHANGELOG.md`](CHANGELOG.md) into
[`docs/archive/CHANGELOG-through-2026-11-14.md`](docs/archive/CHANGELOG-through-2026-11-14.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/CHANGELOG-through-2026-11-14.md.verify.sh`](docs/archive/CHANGELOG-through-2026-11-14.md.verify.sh)
rather than trusting a digest printed here. Live file 197,841 B → 98,788 B (−50.1%).

### 2026-11-28 · [ad hoc] S456 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-15 → 2026-11-15 | HANDOFFS-through-2026-11-15.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-14-3.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `0f135100` (five records to three: the shard holds S452 and S451, and the live file keeps S455, S454 and S453; 58,819 B to 35,107 B before the fold). The trim commit's first message named the wrong two receipts; it was amended (local, unpushed) before this entry, so `0f135100` is the final hash. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-28 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-15.md` (2 record(s), 58,819 B → 35,107 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-15 → 2026-11-15) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-15.md`](docs/archive/HANDOFFS-through-2026-11-15.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-15.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-15.md.verify.sh)
rather than trusting a digest printed here. Live file 58,819 B → 35,107 B (−40.3%).

### 2026-11-28 · [BL-114] S455 close-out -- the #95 pull request is built locally (tip `30cfc3d5`, gates 12/12), text and evidence filed; nothing sent to KJ5HST/methodology

Branch `fix/seed-context-budget-issue95`: three commits on `upstream/main` `d50ce290`, to his three changes of 2026-11-26; the version bump and two floor raises are left out (they added 3 conflict regions against #99 and 1 against #96). The fork's 26 gates read 26/26 on `966c6752583d`. Phase 0 found his four replies of 2026-11-26 that S454 had recorded as unchanged; shown, none answered. Receipt complete (self 7, predecessor 5); no row appended to the fork's learnings. His, open: opening the #95 pull request, the #98 rework, #96's description, the push of local `main`.

### 2026-11-28 · [BL-135] S455 backlog -- BL-135 raised; riders on BL-114, BL-130 and BL-79

BL-135: the Phase 0 read-back that compared counts with a stored baseline and missed four maintainer replies, and two `bin/status` tests that flake under load. The riders record his replies of 2026-11-26.

### 2026-11-28 · [BL-114] S455 work -- the #95 pull request's text and its evidence are filed in `docs/planning/`

`issue95-pr-draft.md` and `issue95-pr-evidence/` (two scripts and `outputs.txt`). The branch is in the repository, not in a file: `fix/seed-context-budget-issue95` (tip `30cfc3d5`), with `-as-built` and `-before-docstring` beside it. Nothing pushed or sent to KJ5HST/methodology.

### 2026-11-27 · [BL-114] S455 claim (in progress) -- build the #95 pull request locally to the maintainer's three changes; nothing sent to KJ5HST/methodology

Claimed after 'go', a prose report and one picker ('Build the #95 pull request'). Phase 0: 0 undocumented commits, 0 merges, checkers exit 0, tree clean but for the dashboard snapshot (rides this claim). Found: on 2026-11-26 20:19 UTC KJ5HST answered #100 (a, transient), closed #93, said 'Yes, please open it' on #95 with three changes, and replied on #96 (description says 68 tests, suite runs 89); S454's receipt recorded these counts as unchanged. Read, shown, answered nothing. Phase 3F records the rest.

### 2026-11-27 · [ad hoc] S454 correction, second -- the receipt's push item and ledger size no longer state exact figures

`next_steps` named the commits ahead of `origin/main` as four; the first correction made it five, and any further commit moves it again. Item (3) now names the commits and tells the reader to run `git rev-list --count origin/main..main`; the ledger size reads as approximate. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-27 · [ad hoc] S454 correction -- the receipt's dashboard gotcha is rewritten, and the ledger size it cites updated

Gotcha (5) of S454's receipt told the next session to restore `dashboard_history.jsonl` after a Phase 0 dashboard run. `git log` on that file shows the claim commits of S448 to S453 each commit the snapshot, so the advice contradicted the practice; it now says so. S454 wrote no claim, so its snapshot was discarded and the history has no S454 point. The receipt's `next_steps` size for this ledger now reads the size after this entry. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-27 · [ad hoc] S454 close-out -- the table of 19 repositories is given; `HANDOFFS.md` trimmed to three receipts and folded; the fork's 26 gates read 26/26; nothing sent to KJ5HST/methodology

His task: a table of every repository in `~/Development` with its name, type (code or documentation) and number of sessions. Given in chat, nothing written to a repository file. A session count is the highest `session:` number in the repository's own `HANDOFFS.md` (receipts are fewer, because trims archive the older ones), checked against Claude Code transcript counts where those exist. The two commits are the owed trim `44248748` and its fold `d69c72f8`. Gates on `d69c72f8` in a scratch clone: `quality_ratchet: 26/26 pass · 0 fail · 0 unmeasured · results c3f115027027 · manifest 597970e9ef98`, 27 min 32 s. No claim commit was written (the claim waited on the trim's Yes/No); the receipt says so. No row appended to the fork's learnings. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-27 · [ad hoc] S454 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-14 → 2026-11-14 | HANDOFFS-through-2026-11-14-3.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-14-2.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `44248748` (five records to three: the shard holds S450 and S449, and the live file keeps S453, S452 and S451; 62,884 B to 40,520 B before the fold, 40,064 B after). Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-27 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-14-3.md` (2 record(s), 62,884 B → 40,520 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-14 → 2026-11-14) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-14-3.md`](docs/archive/HANDOFFS-through-2026-11-14-3.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-14-3.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-14-3.md.verify.sh)
rather than trusting a digest printed here. Live file 62,884 B → 40,520 B (−35.6%).

### 2026-11-15 · [ad hoc] S453 push -- local `main` pushed to the fork's `origin` at the operator's Yes, 4 commits, fast-forward `69f50573..a4ed8fa5`, read back by full sha; this record kept local; nothing sent to KJ5HST/methodology

The four commits: S452's push record `58018b53`, S453's claim `bf3977fa`, the merge-trial work `7e245917` and the close-out `a4ed8fa5`. `git push origin main` (the fork, `rmsharp/methodology`), no force; before it `origin/main` was `69f50573` and an ancestor of `main`; after it `git ls-remote origin refs/heads/main` and local `main` both read `a4ed8fa5553b366be2c26ba3df47d632f6d4957d`. This entry rides the next push. `upstream` was not pushed to.

### 2026-11-15 · [BL-92] S453 close-out -- the P4 merge trial is DONE on the fork and the plan says so: 1.6.0 lands and #99's gates read 18/18, 1.7.0 reads 16/18 for one traced dependency; nothing sent to KJ5HST/methodology

Receipt complete (self 8, predecessor 8). The fork's 26 gates on a clean scratch clone of the work commit `7e245917`: 26/26, results `c3f115027027`, manifest `597970e9ef98`, 51 min 14 s. No row appended to `docs/FORK_LEARNINGS.md` (considered fork Learnings #18 and #55; nothing retired). `HANDOFFS.md` now holds five receipts and 2,652 B of room, so S454 trims at his Yes/No before its claim. Local to the fork; nothing sent to KJ5HST/methodology.

### 2026-11-15 · [BL-92] S453 P4 merge trial -- the ratchet's 1.5.1, 1.6.0 and 1.7.0 changes laid on #99's 1.5.0 source in scratch clones: 1.6.0 lands and #99's gates read 18/18; 1.7.0 reads 16/18 for one traced dependency; nothing sent to KJ5HST/methodology

Record `docs/planning/ratchet-kept-output-evidence/p4-merge-trial.md`, script `p4-trial.sh`, verbatim outputs `p4-trial-state.txt`; the plan's section 6, P4 says it. Three-way merges of the three shipped files (base `0df0bae8^`, ours #99 `47637be2`, theirs `b32fda08`): one conflict, one comment line, the same by `git merge-file` and `git apply --3way` and byte-identical once resolved, with a positive and a negative control. Unit file: #99 untouched 120 OK; 1.7.0 207 with 1 error; 1.6.0 190 OK. #99's own 18 gates by `--run`: 1.7.0 16/18 (the suite's one failed assertion), 1.6.0 18/18. The error is 1.7.0's test of the `bin/check-handoff` lint, whose naming rule (`5cb11a6c`) neither `upstream/main` nor any open PR head has; with it merged on blobs the test passes. Five comment lines carry fork codes. No tool or test changed; the decisions (route, what travels) are his.

### 2026-11-15 · [BL-92] S453 claim (in progress) -- P4 of `docs/planning/ratchet-kept-output-plan.md`: a read-only merge trial of the ratchet's 1.5.1, 1.6.0 and 1.7.0 changes on #99's 1.5.0 source and on `upstream/main`; nothing sent to KJ5HST/methodology

Claimed at the operator's S453 Phase 0. He opened with 'go' and no task; after a prose report one picker was answered 'P4 merge trial (Recommended)'. Phase 0 found: `main` `58018b53` (S452's push record, kept local), one ahead of the fork's `origin/main`, clean apart from the one line the dashboard appends to `dashboard_history.jsonl` (72/100, 0 high-or-worse risks; it rides this claim); 0 undocumented commits and 0 merges since the `CHANGELOG.md` frontier (equal to `HEAD`); S452's receipt `complete` and its gate citation (26/26, results `45bb9454357f`, manifest `597970e9ef98`) equal to `quality_ratchet.py --status`; `check-handoff` and `check-ledger` exit 0; upstream read-only and equal to S452's baseline (`upstream/main` `d50ce290`; #102 `c93f1feb`, #99 `47637be2`, #98 `65990cda` open and clean at 0 comments and 0 reviews; #96 `b4af3293` conflicting with one comment, mine); the #99 read-back 0 failed; no trim owed (`HANDOFFS.md` 4 receipts, this claim makes 5, so S454 trims at his Yes/No before its claim). The deliverable is the trial's record, with no tool change and no outward act.

### 2026-11-15 · [ad hoc] S452 push -- local `main` pushed to the fork's `origin` at the operator's Yes, 13 commits, fast-forward `4a754574..69f50573`, read back by full sha; nothing sent to KJ5HST/methodology

Asked at the close-out, after the receipt (the receipt does not hold the answer). The thirteen commits: S451's push record `1f91e3f7`, the trim `e024d65d`, the fold `47c2087b`, the claim `f0414428`, tests RED `e33ebeba`, code `1e84df48`, the mutation round `dcc5129b`, the floor `b32fda08`, the smoke `f5365486`, the gate-run evidence `113aa4d5`, the record `1b40ea99`, the close-out `71655815` and the figures commit `69f50573`. `git fetch origin` then read `origin/main` as `69f505732e730527ead12c038ec3866c182c0ba9`, equal to local `main`, and `git ls-remote origin refs/heads/main` agreed. The fork is `rmsharp/methodology`; `upstream` (`KJ5HST/methodology`) was not touched and its `main` is still `d50ce290`. This record is the one commit kept local, so `origin/main..main` reads 1 after it.

### 2026-11-15 · [ad hoc] S452 receipt figures -- the close-out receipt's `HANDOFFS.md` size was 20 B off and its push count is one short; nothing sent to KJ5HST/methodology

The S452 close-out commit `71655815` committed a receipt that said `HANDOFFS.md` was 53,077 B with 12,459 B left; the file measured 53,097 B with 12,439 B left (an edit to the receipt after that figure was written added 20 B). Its push count, 12, is 13 with this commit. An attempt to correct the committed entry in place was refused by the ledger hook, rightly (a committed entry is never edited); this entry, and the receipt's three figures, are the correction. At this commit: `HANDOFFS.md` 53,111 B of 65,536 B (12,425 B left), `CHANGELOG.md` 185,739 B of 196,608 B (10,869 B left). Nothing else changed.

### 2026-11-15 · [BL-103] S452 close-out -- option (c) is DONE on the fork: `quality_ratchet.py` 1.7.0 names the unmeasured gates; the 26 gates read 26/26 on `b32fda08`; `HANDOFFS.md` was trimmed to 3 receipts first at his Yes; nothing sent to KJ5HST/methodology

The receipt is in `HANDOFFS.md` (S452, complete, self 8, predecessor 9). The session's other commits: the trim `e024d65d` and its fold `47c2087b`, the claim `f0414428`, tests RED `e33ebeba`, code `1e84df48`, the mutation round `dcc5129b`, the floor `b32fda08` (`ratchet-unit-tests` 190 to 207), the smoke `f5365486`, the gate-run evidence `113aa4d5` and the record `1b40ea99`. This commit adds `docs/planning/bl103-evidence/repair4-name-census.py` (the derivation of the count '67 names, 0 outside the lint's shape', fork Learning #81) and one sentence in the record that cites it. No row appended to `docs/FORK_LEARNINGS.md`, so D3's retirement duty does not fire (rows considered: #16, #81, #94, #50). The gates, from the scratch clone: 26/26, results `45bb9454357f`, manifest `597970e9ef98`; the gitignored `.quality-gates-results.json` here is a copy of that run's. Nothing was sent to `KJ5HST/methodology`; `origin/main..main` reads 12 with this commit (pushing is his Yes/No).

### 2026-11-15 · [BL-103] S452 backlog -- option (c) moves from BL-103's open calls to its done list; BL-103 stays open for the dashboard mirror and the 3600 s question; nothing sent to KJ5HST/methodology

`docs/planning/BACKLOG.md`: BL-103's index row now reads 'Repairs 1, 2 and 3 and option (c) DONE (S305, S307, S452; fork only)', says 1.7.0 prints the clause after the citation line on `--run` and `--status`, and drops 'whether `--run` prints the names' from the open calls (52,205 B to 52,268 B of 54,000; `backlog-size` reads it). `docs/planning/BACKLOG-DETAIL.md`: an 'S452' paragraph after S307's (what was built, what holds it, what was not built and why, what stays open). `docs/planning/ratchet-kept-output-plan.md`: the D3 bullet says it was decided separate at S450 and built at S452 as 1.7.0. Re-run before this commit: the completed-rows proof, the detail proof, `check-backlog-anchors`, `check-links`, `check-layout-literals`, `check-ledger`, `check-learnings` and `check-handoff --all --allow-pending`, all exit 0. No tool or test changed.

### 2026-11-15 · [BL-103] S452 evidence -- option (c): the 26 gates read 26/26 in a scratch clone of `b32fda08` (tool 1.7.0, floor 207 through the gate's own extract), and the record of the build; nothing sent to KJ5HST/methodology

`docs/planning/bl103-evidence/repair4-gate-run-26of26.txt`: the 26 gates through the tool's own `--run` in a clean scratch clone of `b32fda08` named `methodology`, 19:08:17Z to 19:56:03Z (47 min 46 s), exit 0, stderr empty, no kept directory: 26/26 pass, 0 fail, 0 unmeasured, results `45bb9454357f`, manifest `597970e9ef98`; `tests-sh-passed` 702, `ratchet-unit-tests` 207. `docs/planning/bl103-evidence/bl103-repair4-record.md`: what was found, what was built (with line numbers), how it is held (the 15 red-first tests, the 29-mutant round, the lint read two ways, the unit file, the 26 gates), what was measured, what is not verified, his calls, and the session's three mistakes. **A correction the record carries:** the plan shown at the Phase 4 picker said a gate name the lint cannot read 'fails closed'; measured on the lint, two or more such names in a clause are refused and a lone one is accepted (it reads the first word), so the record says that and the clause is printed as declared. No tool or test changed in this commit; the backlog edits follow as the next commit.

### 2026-11-15 · [BL-103] S452 smoke -- option (c): the real tool's printed pair read by the real `bin/check-handoff` (accepted with the clause, refused without it); nothing sent to KJ5HST/methodology

`docs/planning/bl103-evidence/repair4-smoke.sh` (output `repair4-smoke-output.txt`, exit 0, `SMOKE OK`): in a scratch directory it runs `quality_ratchet.py --run` on a throwaway project (one gate passes, one times out under `timeout_seconds` 1, one has no command; the tool exits 1), cuts the two printed lines out of the output (`quality_ratchet: 1/3 pass · 0 fail · 2 unmeasured · results 1f029460a376 · manifest 0d91a133a709` and `unmeasured: slow-suite, declared-only`), copies the newest complete receipt of this repository's `HANDOFFS.md` twice with its `runtime_smoke` replaced, and runs the lint binary on each. With the citation, the clause and a ` — by hand:` tail: `check-handoff: OK`, exit 0. With the citation alone: exit 1, `the cited gate run reads 2 unmeasured gate(s) and the receipt names 0`. This is the runtime check the unit test's function-level round trip does not give: two processes, the tool's real output, the lint's real command line. Surface: this Mac; the lint is canonical-only, so an adopter has no copy of it and there the clause is a convenience, not a gate. The 26-gate run in a scratch clone of `b32fda08` is still running.

### 2026-11-15 · [BL-103] S452 floor -- `ratchet-unit-tests` 190 -> 207, measured (a tightening; the hook accepted it); nothing sent to KJ5HST/methodology

`.quality-gates.json`: the gate `ratchet-unit-tests` (`python3 tools/test_quality_ratchet.py`, extract `Ran (\d+) tests`) rises from 190 to 207, with a `_s452_tightening_bl103c` note beside S450's. Measured by running the unit file with `quality_ratchet.py` at 1.7.0: 207 tests OK in 95 s at load about 70 (`docs/planning/bl103-evidence/repair4-green-1.7.0-unit-file-207.txt`). The 17 added tests are the clause's: 15 read red on 1.6.0 first and 2 came from the mutation round. `tests-sh-passed` (702) is untouched: no row of `bin/tests.sh` changed. Not yet done: the 26-gate run in a scratch clone (which also re-measures this floor through the gate's own extract), the record.

### 2026-11-15 · [BL-103] S452 mutation round -- option (c): 29 mutants of the 1.7.0 clause code, 27 real and 2 controls; round 1 killed 25 and two survived (M15, M21), each a behaviour no test named; 2 tests added; round 2 killed both; the unit file reads 207 OK; nothing sent to KJ5HST/methodology

`docs/planning/bl103-evidence/mutate-repair4.py` rewrites one place of a scratch copy of `starter-kit/quality_ratchet.py` per mutant and runs `TestTheUnmeasuredGatesAreNamed` plus the version pin against it (`-f`; the scratch tree holds a copy of `bin/check-handoff` for the round-trip test). **Controls:** M00 (nothing changed) SURVIVED and M01 (the clause always empty) was KILLED, in both rounds' form. **Round 1** (`mutate-repair4-round1-output.txt`): 25 of 27 real mutants killed (order, sorting, separator, the pass and fail gates named, a 30-column cut, the colon, the capital, the empty clause, the label printed with no clause, the clause before the citation or after a blank line, the label text, a coloured clause, `--status` or `--run` silent, `--json` carrying it, the version, `--help`, the docstring, the selftest check, notes for names, backticks, reversed order). **Two survived:** M15 (no blank line after the clause: nothing pinned the tail of the output) and M21 (the results file carrying the clause: nothing pinned the keys of the file a run writes). **Round 2** (`mutate-repair4-round2-output.txt`): two tests added, `test_a_run_with_nothing_unmeasured_ends_as_1_6_0_did_and_one_with_it_ends_on_the_clause` and `test_the_results_file_keeps_exactly_the_keys_it_always_had`; M15 and M21 killed, M00 survived again. The whole unit file: 207 tests OK in 95 s at load 70. Not yet done: the `ratchet-unit-tests` floor (190 to 207), the 26-gate run in a scratch clone, the record.

### 2026-11-15 · [BL-103] S452 code -- option (c): `quality_ratchet.py` 1.7.0 names the unmeasured gates (`and name them:  unmeasured: <gate>, <gate>`, after the citation line, on `--run` and `--status`); the unit file reads 205 OK; nothing sent to KJ5HST/methodology

`starter-kit/quality_ratchet.py`: `VERSION` 1.7.0; a new `unmeasured_clause(snap)` (the unmeasured gates in the snapshot's order, each name whole, `""` when none); `render()` prints the clause as one line right after `cite in the receipt:` only when a gate is unmeasured, plain text after its label (the blank line after the citation is unchanged, so a run with nothing unmeasured prints exactly what 1.6.0 printed); the module docstring gains a 'WHAT IT NAMES' section and `--help` two lines; `--selftest` gains one check (33 checks, was 32). `--json`, the summary line, the results hash and the results file's keys are untouched. Verified: the 15 new tests green (28 with the invariants class), the whole unit file 205 tests OK in 127 s at load 122 (`docs/planning/bl103-evidence/repair4-green-1.7.0-unit-file.txt`), `tools/test_layout_resolver.py` 75 OK, `bin/check-layout-literals` exit 0, and the tool run on a throwaway project with a timed-out gate and an uncommanded one (`repair4-demo-output.txt`, exit 1). Not yet done: the mutation round, the `ratchet-unit-tests` floor (190 to 205), the 26-gate run in a scratch clone, the record.

### 2026-11-15 · [BL-103] S452 tests first -- option (c): 15 new tests and the 1.7.0 version pin, read RED on the unchanged 1.6.0 tool (11 new tests fail, the pin fails, 4 absence tests pass vacuously); nothing sent to KJ5HST/methodology

Approved at the S452 Phase 4 picker ('Approve as written': the clause prints on `--run` and `--status`, never in `--json`). `tools/test_quality_ratchet.py` gains `TestTheUnmeasuredGatesAreNamed` (15 tests: names in manifest order, only the unmeasured ones, a 60-character name whole, the line right after the citation with the citation unchanged, none when every gate passes or one only fails, the count of names equal to the summary's, `--status` from the stored results, `--json` stays one JSON document, no escape code inside the clause, the real `bin/check-handoff` accepting the pasted pair and refusing the bare citation, a command-line run naming a timed-out gate and an uncommanded one, `--help` and the docstring, and the `--selftest` check) and the version pin moves to 1.7.0. Baseline before any edit: `python3 tools/test_quality_ratchet.py` read 190 tests OK in 102 s on 1.6.0. Red run (`docs/planning/bl103-evidence/repair4-red-on-1.6.0.txt`): 17 run, 10 failures and 6 errors, every error 'no clause line' (the lint loader itself worked). The 4 tests that pass on 1.6.0 assert an absence (a clean run, a fail-only run, a clean `--status`, `--json`); the mutation round is what must show them able to fail. The tool is unchanged by this commit.

### 2026-11-15 · [BL-103] S452 claim (in progress) -- option (c): `quality_ratchet.py --run` names the unmeasured gates, as ratchet 1.7.0 (plan for his approval first, then red-first tests and a mutation round); nothing sent to KJ5HST/methodology

Claimed at the operator's S452 Phase 0. He opened with 'go' and no task; after a prose report one picker was answered 'Yes: dry run, then trim to 3 (Recommended)' and 'BL-103 (c): --run names unmeasured gates (Recommended)'. Phase 0 found: `main` `1f91e3f7` (S451's push record, kept local), clean apart from the one line the dashboard appends to `dashboard_history.jsonl` (72/100, medium, 0 high-or-worse risks; it rides this claim commit), one ahead of the fork's `origin/main`; 0 undocumented commits and 0 merges since the `CHANGELOG.md` frontier (equal to `HEAD`) and the `HANDOFFS.md` frontier `4a754574` (the one commit after it is the push record, already in this ledger); S451's receipt `complete`, its gate citation (26/26 pass, results `ff00a8d74ae0`, manifest `8f6e2002ec67`) equal to `quality_ratchet.py --status`; `check-handoff` and `check-ledger` exit 0; upstream read-only and equal to S451's baseline: `upstream/main` `d50ce290`, #102 `c93f1feb`, #99 `47637be2`, #98 `65990cda` open and clean at 0 comments and 0 reviews, #96 `b4af3293` open and conflicting with one comment (mine), #101 and #97 at 0 comments, #95, #93 and #100 at 1 each; the #99 read-back 0 failed. `HANDOFFS.md` held 5 receipts (65,269 B of 65,536 B, 267 B of room, so no claim could be written): trimmed first at his Yes, trim `e024d65d` and fold `47c2087b` (now 3 receipts, 40,885 B); `CHANGELOG.md` 170,777 B before this claim against its 196,608 B trigger (`--check`: does not fire). P18 not offered: the same eight live sessions as S451 (`claude_work`, `gaius`, `model_project_constructor`, `mts-system`, `nprcgenekeepr`, `pedkindraw`, `vscode_quarto_ext`, `wsfct`) and several projects with uncommitted lines; the candidates were not re-derived. Machine load 55 at the report (1-minute average). The deliverable is BL-103's option (c); local to the fork.

### 2026-11-15 · [ad hoc] S452 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-14 → 2026-11-14 | HANDOFFS-through-2026-11-14-2.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-14.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `e024d65d` (five records to three: the shard holds S448 and S447, and the live file keeps S451, S450 and S449; 65,269 B to 41,341 B before the fold, 40,885 B after). The shard's proof script printed `OK: L1, L2/front-matter, L3` with source `e024d65`. Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-15 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-14-2.md` (2 record(s), 65,269 B → 41,341 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-14 → 2026-11-14) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-14-2.md`](docs/archive/HANDOFFS-through-2026-11-14-2.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-14-2.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-14-2.md.verify.sh)
rather than trusting a digest printed here. Live file 65,269 B → 41,341 B (−36.7%).

### 2026-11-15 · [ad hoc] S451 push -- local `main` pushed to the fork's `origin` at the operator's Yes, 7 commits, fast-forward `c1b6f5d6..4a754574`, read back by full sha; nothing sent to KJ5HST/methodology

Asked at the close-out, after the receipt (the receipt does not hold the answer); his answer was 'Yes: push to the fork (Recommended)'. The seven commits: S450's push record `a11a5d33`, the claim `0423d524`, the three evidence commits `4682f55b`, `38a27ab1` and `bd380a6a`, the record `bcfb51b8` and the close-out `4a754574`. Read back: `git push origin main` printed `c1b6f5d6..4a754574  main -> main`; `git ls-remote origin refs/heads/main` read `4a7545745c28c067efb2752377052a817bc316f4`, equal to local `main`, and `origin/main` was 0 behind and 0 ahead after a fetch. `origin` is `https://github.com/rmsharp/methodology.git`, the fork; `upstream` (`KJ5HST/methodology`) was not touched. This record is kept local, so `main` is one commit ahead of `origin/main` again, as after S450's.

### 2026-11-15 · [BL-92] S451 close-out -- BL-92 is CLOSED: P3 shown on the real suite (a red run keeps the suite's whole output, a later green run leaves it untouched); 26/26 on a11a5d33; nothing sent to KJ5HST/methodology

The S451 receipt in `HANDOFFS.md` is `complete` (self 8, predecessor 9: S450's baselines, heads, counts, live-session list, P18 finding and `quality_ratchet.py` line numbers were exact, its results citation matched `--status`, and its warning about the load-sensitive tests held; what it lacked was that P3's two runs take about 89 minutes, not 70, and need a Monitor re-armed). **The fork's gates, run twice on a scratch clone of `a11a5d33` named `methodology` (a clean tree after the second run, `core.hooksPath` set, launched detached with done-files):** run 1 with one deliberate failure injected, 25/26 pass · 1 fail · 0 unmeasured, results `97a35c6012e5`, 42 min 34 s; run 2 with it removed, **quality_ratchet: 26/26 pass · 0 fail · 0 unmeasured · results ff00a8d74ae0 · manifest 8f6e2002ec67**, 15:27:24Z to 16:14:22Z (46 min 58 s), `tests-sh-passed` 702 against its floor, `ratchet-unit-tests` 190. No tool or test changed in this session, so the later commits (documents, evidence, backlog) left those figures standing. The working tree's gitignored `.quality-gates-results.json` is now a copy of run 2's. `HANDOFFS.md` holds five receipts at 65,259 B of 65,536 B: S452 trims at his Yes/No before its claim. `CHANGELOG.md` read 168,000 B before this entry (trigger 196,608 B, not fired). No row appended to `docs/FORK_LEARNINGS.md`, so D3's retirement duty does not fire; rows considered: #81, #108, #16, #70; none retires. The close-out picker (push `main` to the fork) comes after this entry. Nothing sent to `KJ5HST/methodology`.

### 2026-11-15 · [BL-92] S451 record -- BL-92 is CLOSED: P3 shown on the real suite (the red run's whole suite output kept, a later green run leaves it untouched); the plan says so; nothing sent to KJ5HST/methodology

His pick at the S451 task picker: 'P3: prove the keeper on the real suite (Recommended)'. Closing an item is four edits and the plan. **`BACKLOG.md`:** BL-92's row out (53,130 B to 52,205 B, so 1,795 B of headroom under 54,000) and `**BL-92**` into the closed-ids list between BL-89 and BL-93. **`BACKLOG-COMPLETED.md`:** the closing row, with the S451 result, what was not shown, and that 1.6.0 reaches no adopter and nothing upstream without his go-ahead (plan P4). **`BACKLOG-DETAIL.md`:** a 'Closed, S451' paragraph at the end of BL-92's section (the routing block is not touched). **`ratchet-kept-output-plan.md`:** the status line, an 'Update, S451' paragraph in section 1 with the four things its text did not say (26 gates, so the 23 later gates were 24 and read 25 pass 1 fail; the kept file sits in the first gate's folder, `tests-sh-passed/`, while `kept` names `tests-sh-failed`; the dirty `bin/tests.sh` moved no other assertion; the directory's `.gitignore` of `*` hides a copy placed inside a git tree) and P3's 'DONE' line. The completed-rows proof (C1 to C6), the detail proof (C1 to C5), `check-backlog-anchors` (87 links, 108 anchors) and `check-links` (80 links) all read OK. Local to the fork.

### 2026-11-15 · [BL-92] S451 evidence 3 of 3 -- P3: the kept file itself, byte for byte (the red run's whole suite output, with the injected failure on its tenth line); nothing sent to KJ5HST/methodology

`p3-kept-tests-sh-passed-20261115T144432Z-a11a5d33.txt`, 59,778 B, sha256 `27322b4f207aaf5847bc91eb3c9eb0078d2dc28ac37451b03949502d88a004b6`, copied from the `cp -R` copy of the directory (plan item 4: `diff -r` against the clone's directory read identical, and the copy's hash equals run 1's). It is the file `quality_ratchet.py` 1.6.0 wrote when the injected run read `tests-sh-failed` red: the header (`gates: tests-sh-passed, tests-sh-failed`, `command: bash bin/tests.sh`, `exit: 1   budget: 3600 s`, `commit: a11a5d33   started: 2026-11-15T14:44:32Z`, `stdout: 59523 bytes, kept 59523`, `stderr: 0 bytes, kept 0`), then the suite's output with `  FAIL: kept-output proof: deliberate failure` on line 10 and `== Summary: 702 passed, 1 failed, 0 skipped ==` at the end. It is stored as a plain file because the kept directory carries a `.gitignore` of `*`: the directory copied into a git working tree would be invisible to git. Local to the fork.

### 2026-11-15 · [BL-92] S451 evidence 2 of 3 -- P3: the two runs, their transcripts, and the two controls that show the checker can fail; nothing sent to KJ5HST/methodology

Four files beside the driver. **`p3-state.txt`** is the record of the runs. **Run 1** (the injected failure): 2026-11-15T14:44:32Z to 15:27:06Z, 42 min 34 s at a load average of 8.71 at the start; exit 2; `25/26 pass · 1 fail · 0 unmeasured · results 97a35c6012e5 · manifest 8f6e2002ec67`; `tests-sh-passed` 702 (its floor), `tests-sh-failed` 1; `kept` names `tests-sh-failed` and the file is `.quality-gates-output/tests-sh-passed/20261115T144432Z-a11a5d33.txt` (the first gate over the shared command names the folder), 59,778 B, its stdout 59,523 B kept whole, +0.24% on the plan's 59,382; `git status --porcelain` read only ` M bin/tests.sh`. **Run 2** (the injection removed, the directory present): 15:27:24Z to 16:14:22Z, 46 min 58 s at a load of 15.29 at the start (another session's R and vitest runs took the machine to about 167 for a few minutes; it did not disturb the run); exit 0; `26/26 pass`, results `ff00a8d74ae0`, which is the hash S450 cited for a clean run of `91873750216f`, so the directory's presence changed no gate's value; no `kept` key; the run-1 file byte-identical (sha256 `27322b4f207a…`, and the same size and modification time in nanoseconds); the porcelain empty. **`p3-run1-stdout.txt`, `p3-run2-stdout.txt`** are each run's printed output, colour codes removed, the scratch path shortened to `<work>`. **`p3-controls.txt`** is the checker read against states that must fail it, so its `ok` is not vacuous: before any run, the injected-run check read 31 of 31 `FAIL` and the second-run check 16 `FAIL` with 3 vacuous `ok` (an empty porcelain and two absent lines); and the second-run check read on run 1's end state read 9 `FAIL` and 11 `ok`. The 9 `FAIL`s: no done-file and no stderr file for a run 2 that had not happened, the exit code, the 26/26 summary (it read 25 pass, 1 fail), the suite's two values (702 and 1), the `kept` key present, the `--run` 'on disk' line (no output yet), `--status` still printing a 'kept:' line, and the dirty tree. The 11 `ok`s are what the two states share (the 26 gates, the tool version, run 1's saved results, the kept file there, byte-identical, its size and time unchanged, the directory's contents, its `.gitignore`, `--status`'s 'on disk' line, the 24 other gates) and one absent line that holds vacuously (no 'kept:' line in a run-2 output that does not exist yet). Local to the fork.

### 2026-11-15 · [BL-92] S451 evidence 1 of 3 -- P3: the driver, the expectations, and what the two checks read (all hold); nothing sent to KJ5HST/methodology

Four files in `docs/planning/ratchet-kept-output-evidence/`. `p3-prove.sh` builds the state (`setup`: a clone named `methodology` of `a11a5d33`, hooks path set, 26 gates, no kept directory and no results file yet; `inject`: one `fail "kept-output proof: deliberate failure"` line after Test 1's header, line 29 asserted first; `launch`: detached `quality_ratchet.py --run` with a done-file; `restore`: `git checkout -- bin/tests.sh`). `p3-check.py` holds the plan's section 6 P3 expectations as 31 lines for the injected run and 20 for the second, each printed `ok` or `FAIL`, and exits non-zero on any miss; the plan's counts are for 25 gates and the manifest holds 26 since S449, so the checks read 25 pass and 1 fail, then 26. `p3-check-run1.txt` (31 of 31 ok) and `p3-check-run2.txt` (20 of 20 ok) are its output after each run; the controls, the run transcripts and the state file are in the next entry, the kept file in the one after. Surface: a scratch clone on this Mac; the checks read the clone, the run's three files and `git status`, and write only `run1.*` hand-off files into the work directory. Not run: Linux or Windows. Local to the fork.

### 2026-11-15 · [BL-92] S451 claim (in progress) -- P3: show the 1.6.0 keeper on the real suite in a scratch clone (inject one deliberate failure, run the 26 gates, then remove it and run again); closes BL-92; nothing in this repository's tools changes; nothing sent to KJ5HST/methodology

Claimed at the operator's S451 Phase 0. He opened with 'go' and no task; after a prose report one picker was answered 'P3: prove the keeper on the real suite (Recommended)'. Phase 0 found: `main` `a11a5d33` (S450's push record, kept local), clean apart from the one line the dashboard appends to `dashboard_history.jsonl` (72/100, medium, 0 high-or-worse risks; it rides this claim commit), one ahead of the fork's `origin/main`; 0 undocumented commits and 0 merges since the `CHANGELOG.md` frontier (equal to `HEAD`) and the `HANDOFFS.md` frontier `c1b6f5d6` (the one commit after it is the push record, already in this ledger); S450's receipt `complete`, its gate citation (26/26 pass, results `ff00a8d74ae0`, manifest `8f6e2002ec67`) equal to `quality_ratchet.py --status`; `check-handoff` and `check-ledger` exit 0; `HANDOFFS.md` holds 4 receipts (53,335 B of 65,536 B: no trim by count, S452 trims) and `CHANGELOG.md` 159,556 B against its 196,608 B trigger (`--check`: does not fire); upstream read-only and equal to S450's baseline: `upstream/main` `d50ce290`, #102 `c93f1feb`, #99 `47637be2`, #98 `65990cda` open and clean at 0 comments and 0 reviews, #96 `b4af3293` open and conflicting with one comment (mine), #101 and #97 at 0 comments, #95, #93 and #100 at 1 each; the #99 read-back 0 failed. P18 not offered: no adopter free (live sessions in `claude_work`, `gaius`, `model_project_constructor`, `mts-system`, `nprcgenekeepr`, `pedkindraw`, `vscode_quarto_ext`, `wsfct`; `dalia_martinez_funeral` 6, `data_quality_assurance` 3, `Philippians` 4 dirty lines). Machine load 12 at the report. The deliverable is the plan's section 6, P3, in the form it states; local to the fork.

### 2026-11-14 · [ad hoc] S450 push -- local `main` pushed to the fork's `origin` at the operator's Yes, 10 commits, fast-forward `7390a48b..c1b6f5d6`, read back by full sha; nothing sent to KJ5HST/methodology

Asked at the close-out, after the receipt (the receipt does not hold the answer). The ten commits: S449's push record, the `HANDOFFS.md` trim `519d714b` and its fold `3ac553c5`, the claim `a34cd3c4`, the tests-first commit `2f84a756`, the tool `52fdb97a`, the mutation round `f1ea7034`, the floor and seed `f1020217`, the backlog commit `91873750` and the close-out `c1b6f5d6`. `git push origin main` printed `7390a48b..c1b6f5d6`, then `git fetch origin` read `origin/main` as `c1b6f5d645b05afb5aa0bb088921328b87b0a767`, equal to local `main`. The fork is `rmsharp/methodology`; `upstream` (`KJ5HST/methodology`) was not touched and its `main` is still `d50ce290`. This record is the one commit kept local, so `origin/main..main` reads 1 after it.

### 2026-11-14 · [BL-92] S450 close-out -- P2 is DONE: quality_ratchet.py 1.6.0 keeps a failing gate's output (fork main only); 26/26 on 91873750; the owed HANDOFFS.md trim and fold came first; nothing sent to KJ5HST/methodology

P2 of `docs/planning/ratchet-kept-output-plan.md` is complete: `starter-kit/quality_ratchet.py` 1.5.1 to 1.6.0, built tests first (55 tests, 45 read red on 1.5.1 and 10 hold on both), a mutation round (49 mutants, 14 survived round one and each got a test, all killed in round two, with two controls), the `ratchet-unit-tests` floor 123 to 190 (measured), the seed's note, and BL-92's row and the plan's status. **The whole suite and all 26 gates on a scratch clone of `91873750216f`, by the tool's own `--run`: 26/26 pass, results `ff00a8d74ae0`, manifest `8f6e2002ec67`, 36 min 13 s (2026-11-15 03:35:34Z to 04:11:47Z), `tests-sh-passed` 702, `ratchet-unit-tests` 190; the clone's tree stayed clean and nothing was kept, because every gate passed.** That run is not the plan's P3: P3 injects one failing line into the suite of a scratch clone and shows the output kept; it has not been started, and BL-92 stays open until it is. **What changed for a reader:** a gate that reads `fail`, or `unmeasured` although its command ran to the end, now leaves its output under `.quality-gates-output/` beside the results file (newest 5 files per gate; 256 KiB per stream; ignored by git by its own `.gitignore`), and `--run` and `--status` say where. **Found and not acted on:** four older BL-107 tests (a child still running 5 s after the tool stopped) are load-sensitive: a clean clone of `a34cd3c4` passed one of three runs at load average 415; they passed in the two full runs at 265 and 38 to 265. A backlog row for them waits for headroom (`BACKLOG.md` 53,130 B of 54,000 B). **Ledgers:** `HANDOFFS.md` closes at FOUR receipts, 53,335 B of 65,536 B (the S450 receipt 11,348 B, under its 12,288 B budget), so S451 does not trim and S452 does; `CHANGELOG.md` is under its 196,608 B trigger. No row appended to `docs/FORK_LEARNINGS.md`, so D3's retirement duty does not fire (rows considered in the receipt: #107, #16, #108, #63). Nothing was sent to `KJ5HST/methodology`.

### 2026-11-14 · [BL-92] S450 backlog -- BL-92's row says P2 is built and P3 is next; the plan's status says D1 to D5 are decided and P2 built; nothing sent to KJ5HST/methodology

`docs/planning/BACKLOG.md` BL-92's INDEX row (the DETAIL section and its proof are untouched): 'shape (c) PLANNED (S445), not built' became 'shape (c) P2 BUILT 2026-11-14 (S450), 1.6.0 on fork `main` only; P3 (the proof on the real suite, its own session) is next and closes this row'; 53,029 B to 53,130 B (870 B of headroom). `docs/planning/ratchet-kept-output-plan.md`: its status line and one 'Update, S450' paragraph in section 1 (D1 to D5 decided as recommended; what was built; the three small departures from the plan's text; the one case section 5 did not name). The row is not closed: BL-92 closes at P3. The two backlog proofs, `check-backlog-anchors` and `check-links` exit 0.

### 2026-11-14 · [BL-92] S450 work 3 of 3 -- P2 layer 2: the `ratchet-unit-tests` floor 123 to 190 and the seed's note on where a failing gate's output is kept; nothing sent to KJ5HST/methodology

The seed `starter-kit/quality-gates.json` `_results_file` note now says that a gate that did not pass keeps its command's output under `.quality-gates-output/` beside the results file (the newest 5 runs per gate; a run in which every gate passes keeps nothing and deletes nothing), that the directory is local and ignores itself, that it is not to be committed, and that it is copied out of a scratch clone before the clone is deleted. Written test first: `test_the_seed_says_where_a_failing_gates_output_is_kept_and_not_to_commit_it` read red on the old note and green on the new one. The fork's manifest: `ratchet-unit-tests` 123 to 190 (`_s450_tightening_bl92c`), MEASURED by running the file (`Ran 190 tests`, OK, 111 s at load average 265: 123 old, 55 written first, 11 from the mutation round, 1 for the seed); the manifest still holds 26 gates. Tightening needs no approval. The four older load-sensitive tests read green in that run; the note says they flaked in other runs of this session. Not yet run: `bin/tests.sh` and the 26 gates on a scratch clone of the last work commit, and the close-out.

### 2026-11-14 · [BL-92] S450 work 2 of 3 -- P2 mutation round: 49 mutants of the keeper code, 14 survived round one, each now has a test and all 14 are killed; the tool is not changed; nothing sent to KJ5HST/methodology

`docs/planning/ratchet-kept-output-evidence/mutate-p2.py` rewrites one place of a scratch copy of `starter-kit/quality_ratchet.py` per mutant and runs the six new test classes against it (`-f`). Two controls first, so a zero means something: M00 (nothing changed) must survive and M01 (`run_gates` never calls the keeper) must be killed; both behaved in both rounds. **Round one: 49 mutants, 35 killed, 14 survived** (`p2-mutation-round.txt`): a stream of exactly the cap cut, a made-safe name not lowercased, a leading hyphen, a long plain-looking name, a stored path that names any directory or does not start with the directory or is not a kept file's name or is a link, a gate folder that is a link counted, the on-disk line naming the oldest across folders, a directory that is a link scanned, the start time taken at the write and not before the first gate, same-second files sorted by name, a failure to build the keeper silent. None was equivalent: each is a behaviour the plan states and no test named. **Each survivor got a test: 11 new tests (the six classes now 63, the file 189), and two existing ones widened. Round two: all 14 killed.** One finding on the way: seven runs inside one second make pruning free the plain name and the next run take it back, so it sorts oldest; runs take minutes, so it is not a real case, and the test that read it red was replaced by one that plants four files of one second and then runs twice. The floor, the seed note, `bin/tests.sh` and the gates on a scratch clone are the next layer.

### 2026-11-14 · [BL-92] S450 work 1 of 2 -- P2 layer 1: `starter-kit/quality_ratchet.py` 1.5.1 to 1.6.0, a gate that did not pass keeps its output; the 55 tests of layer 0 now read green; fork `main` only; nothing sent to KJ5HST/methodology

What the tool does now (the plan's sections 3.1 to 3.7, in the forms 3.2 and 3.3). `run_gates(root, cfg, timeout, keep=None)` calls `keep(result, raw)` right after each gate is measured, with the run's memoised `(rc, out, err, timed_out, budget)` or `None` for a gate with no command; the return value does not depend on it. `do_run` builds a `Keeper` before the first gate (so the start time and the short commit are the run's) and passes it. For a gate that read `fail`, or `unmeasured` although its command ran to the end, the keeper writes `<results directory>/.quality-gates-output/<gate folder>/<UTC start>-<short commit>.txt` in the plan's form (`quality-ratchet kept output`, the gates over the command, the command on one line, `exit`/`budget`, `commit`/`started`, the byte counts of each stream, then the two streams); gates over one command share one file; a timeout, a passing gate and a gate with no command keep nothing, and a run in which every gate passes writes and deletes nothing. A `.gitignore` of `*` is written into the directory on every write; the folder is made with `os.mkdir`, never `os.makedirs`, and is never written through a link; a name already taken gets `-2`, `-3` (exclusive creation); the newest 5 files per gate folder stay, never the file just written, never a link, never a name of another form. A stream over 256 KiB (`KEEP_HEAD` 64 KiB, `KEEP_TAIL` 192 KiB) is cut in the middle with a line saying how many bytes went and never leaves half a character. The results file gains a top-level `kept` (gate to relative path, forward slashes) only when something was kept, added after `results` is hashed: the citation `results <hash>` is unchanged (a test holds the literal the unmodified 1.5.1 produced, `418ad3de2bbd`). `--run` and `--status` print, after the table, `kept output on disk: N file(s) in M gate folder(s) under <absolute path>; newest <file> (<folder>)`, read from the directory itself (so a later green run's results file does not hide the red run's file), and `kept: <gate>  <absolute path>` for each stored gate whose file still exists; a stored path is used only in the form this tool writes. Under `--json` stdout stays one document. A failure to keep is ONE warning on stderr per run (`could not keep the output of gate X: <why>`), caught as `Exception`, and changes no status, results file or exit code. The docstring, `--help` and `--selftest` (two new checks: a failing gate keeps its output; a later passing run leaves it; 32 checks) say it. **Three refinements of the plan's text, stated:** a plain folder name must also begin with a letter, digit or underscore and be at most 64 long (a 300-character name would otherwise exceed a filesystem's name limit), the readable part of a made-safe name is cut to 48, and a leading hyphen is made safe like a leading dot; the on-disk line's parenthesis names the gate folder, which equals the gate's name unless it was made safe. **Read:** the six new classes 52 of 52 OK; `TestToolInvariants` 12 of 12 OK; `--selftest` OK; the whole file 177 of 178 OK, the one failure being `test_ctrl_c_stops_the_child_and_still_raises_keyboard_interrupt`, one of the four load-sensitive older tests of layer 0's entry (load average 294); `bin/check-layout-literals` 0 sites. Not yet run: the floor and the seed note (layer 2), the mutation round, `bin/tests.sh`, the gates on a scratch clone.

### 2026-11-14 · [BL-92] S450 evidence -- P2 layer 0: the 55 new tests of `tools/test_quality_ratchet.py` are written first and read on the UNMODIFIED 1.5.1 tool: 45 red for the right reason, 10 hold on both; the tool is not changed here; nothing sent to KJ5HST/methodology

The plan's section 3 (what is kept, when, where, in what form) and section 5 (its failure modes) became six new test classes and three new methods of `TestToolInvariants`: 55 tests in all, the suite 123 to 178. Each builds its own throwaway tree; none runs a gate against this repository. They say what the tool must do, through the public paths (`do_run`, `run_gates(..., keep=)`, the command line, the results file, the files on disk) and the plan's own constants (`KEEP_HEAD`, `KEEP_TAIL`, `KEEP_FILES`). **Read on 1.5.1, `docs/planning/ratchet-kept-output-evidence/p2-red-on-1.5.1.txt`:** 45 read RED, each because the behaviour is absent (no directory, no `kept` key, no `keep` keyword, no constants, no warning, version 1.5.1); 10 hold on both versions, as the plan expects: a passing run keeps nothing, a timeout keeps nothing, a gate with no command keeps nothing, the exit codes, the results hash (a literal, `418ad3de2bbd`, produced by the unmodified 1.5.1 tool over a four-outcome manifest), a missing results folder failing as it does today, `run_gates` without `keep`, a stored `kept` that means nothing. **One finding outside the deliverable, raised and not acted on:** four older tests (`TestARealTerminalStopsTheCommand` one, `TestASignalToTheToolStopsTheCommand` three: BL-107's 'the gate command's child is still running 5 s after the tool stopped') failed in a full run at load average 293; a control on a clean clone of `a34cd3c4` (nothing of this session's in the tree), three runs in a row at load 415, passed once and failed twice. They are a flake that follows the machine's load, not a defect of the new tests. The tool, the floor and the seed are the next layers.

### 2026-11-14 · [BL-92] S450 claim (in progress) -- P2: build `starter-kit/quality_ratchet.py` 1.6.0 so a gate that did not pass keeps its output (the plan `docs/planning/ratchet-kept-output-plan.md`, D1 to D5 decided as recommended); tests first and red on 1.5.1; fork `main` only; nothing sent to KJ5HST/methodology

Claimed at the operator's S450 Phase 0. He opened with 'go' and no task; after a prose report one picker was answered 'Yes: dry run, then trim to 3 (Recommended)' and 'P2: build ratchet 1.6.0 with D1-D5 as recommended (Recommended)'. Phase 0 found: `main` `f32afbe1` (S449's push record), clean apart from the one line the dashboard appends to `dashboard_history.jsonl` (72/100, medium, 0 high-or-worse risks; it rides this claim commit), one ahead of the fork's `origin/main` (local, the push record); 0 undocumented commits and 0 merges since the `CHANGELOG.md` frontier (equal to `HEAD`) and the `HANDOFFS.md` frontier `7390a48b` (the one commit after it is the push record, already in this ledger); S449's receipt `complete`, its gate citation (26/26 pass, results `bb9af77b8b25`, manifest `36ba45b56322`) equal to `.quality-gates-results.json`; `check-handoff` and `check-ledger` exit 0; upstream read-only and equal to S449's baseline: `upstream/main` `d50ce290`, #102 `c93f1feb`, #99 `47637be2`, #98 `65990cda` open and clean at 0 comments and 0 reviews, #96 `b4af3293` open and conflicting with one comment (mine), #101 and #97 at 0 comments, #95, #93 and #100 at 1 each; the #99 read-back 0 failed. **The owed trim came first, at his Yes:** `HANDOFFS.md` five receipts to three (S446 and S445 to `docs/archive/HANDOFFS-through-2026-11-14.md`, 63,943 B to 42,434 B, `--cut 3 --force`, trim `519d714b`, the shard's proof OK) and the fold `3ac553c5` as its own commit (41,986 B). `CHANGELOG.md` is under its 196,608 B trigger. **BL-101 P18 was not offered:** no legacy adopter is free (`dalia_martinez_funeral` 6, `data_quality_assurance` 3 and `Philippians` 4 dirty lines; `claude_work`, `mts-system` and `wsfct` have live sessions). **The deliverable:** the plan's P2 and nothing else: the new tests are written first and read red on 1.5.1 for the right reasons (the literal-hash test passes on both), then the tool, then the `ratchet-unit-tests` floor and the seed note, then a mutation round. P3 (the proof on the real suite) and P4 (any route outward) are not started. Layers of at most five files each (`SAFEGUARDS.md`).

### 2026-11-14 · [ad hoc] S450 fold -- the trim's pointer block leaves `HANDOFFS.md` and one row joins `docs/HANDOFFS_ARCHIVE_INDEX.md`

The block (3 lines and the blank after it) became the row `| 2 | 2026-11-13 → 2026-11-14 | HANDOFFS-through-2026-11-14.md | v1.8.1 |`, inserted under the index table's last row (the `HANDOFFS-through-2026-11-13-2.md` row). Own commit, as the index's rule says (fork Learning #58). It follows the trim `519d714b` (five records to three: the shard holds S446 and S445, and the live file keeps S449, S448 and S447; 63,943 B to 42,434 B before the fold). Local to the fork; nothing sent to `KJ5HST/methodology`.

### 2026-11-14 · [ad hoc] Ledger trim: `HANDOFFS.md` → `docs/archive/HANDOFFS-through-2026-11-14.md` (2 record(s), 63,943 B → 42,434 B)

**Written by:** `methodology_trim.py` v1.8.1 — a tool action, not a session's judgment.
Moved the oldest **2** record(s) (2026-11-13 → 2026-11-14) out of [`HANDOFFS.md`](HANDOFFS.md) into
[`docs/archive/HANDOFFS-through-2026-11-14.md`](docs/archive/HANDOFFS-through-2026-11-14.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/HANDOFFS-through-2026-11-14.md.verify.sh`](docs/archive/HANDOFFS-through-2026-11-14.md.verify.sh)
rather than trusting a digest printed here. Live file 63,943 B → 42,434 B (−33.6%).

### 2026-11-14 · [ad hoc] S449 push -- local `main` pushed to the fork's `origin` at the operator's Yes, 7 commits, fast-forward `1cb65e8e..7390a48b`, read back by full sha; nothing sent to KJ5HST/methodology

Asked at the close-out, after the receipt (the receipt does not hold the answer). The seven commits: S448's push record `babfbf90`, the claim `5aeccbde`, the two evidence commits `2d10cfda` and `6a09eb44`, the work commit `991e0fb4`, the backlog commit `a5914086` and the close-out `7390a48b`. `git fetch origin` then read `origin/main` as `7390a48b83cbf8d2a10adf6e6ded129fe3cdbe27`, equal to local `main`. The fork is `rmsharp/methodology`; `upstream` (`KJ5HST/methodology`) was not touched and its `main` is still `d50ce290`. This record is the one commit kept local, so `origin/main..main` reads 1 after it.

### 2026-11-14 · [BL-134] S449 close-out -- BL-134 is CLOSED: option (c) for all 14 pipelines plus the gate `seed-handoffs-size` (max 16,384 B, 26 gates); 26/26 on `a59140868484`; nothing sent to KJ5HST/methodology

The S449 receipt in `HANDOFFS.md` is `complete` (self 8, predecessor 8: S448's baseline was exact on every head, count and ledger figure I compared, and its gotcha (4) named this deliverable; its `tr` sentence disagreed with its own 16,385 B row). **The deliverable:** one gate, `seed-handoffs-size`, in `.quality-gates.json` (max 16,384 B on `starter-kit/HANDOFFS.md`, the seed `bin/tests.sh:5533` feeds to `tr`; 13,723 B, 2,661 B under), red first (`2d10cfda`, then `991e0fb4`); `tr-edge-sweep.sh` (`6a09eb44`) shows `tr` writes 16,384 B blocks; BL-134 closed in the backlog (`a5914086`). `bin/tests.sh` is unchanged. **Gates:** the whole suite and all 26 gates on a scratch clone of `a5914086` through `observe-run.py`, detached: 26/26 pass, results `bb9af77b8b25`, manifest `36ba45b56322`, `tests-sh-passed` 702 against its floor of 702, `backlog-size` 53,029 of 54,000, `seed-handoffs-size` 13,723 of 16,384; 37 min 35 s (2026-11-14 23:56:39Z to 2026-11-15 00:34:14Z), load 193 at the 30 min check; `quality_ratchet.py --status` in the working tree reads the same citation. **Mistakes, kept:** my first positive control sat at 18,000 B and a split hid in 2 of 10 runs on a third run after 10 of 10 on two, and I had written 'shows every time by about 17,900 B' into the gate's `why` (caught before the gate was committed; the control moved to 32,768 B and three texts were corrected); the tightening note described the green results before they were run; the first dashboard call named a script not at the root. **Ledgers:** `HANDOFFS.md` holds five receipts, 63,943 B of 65,536 B (1,593 B left), so S450 trims at his Yes/No before its claim; `CHANGELOG.md` is under its trigger. The close-out picker (push `main` to the fork, 7 commits ahead of `origin/main`) is asked after this entry and its answer is recorded separately. Local to the fork; nothing is sent to `KJ5HST/methodology`.

### 2026-11-14 · [BL-134] S449 backlog -- BL-134 is CLOSED: option (c) for all fourteen pipelines plus the gate `seed-handoffs-size`; its detail records the decision and corrects one reading of S448's table; nothing sent to KJ5HST/methodology

`docs/planning/BACKLOG.md`: BL-134's row leaves the index and its id joins the closed-ids list (the file's own rule: a closed item stays findable; `BACKLOG-COMPLETED.md.verify.sh`'s C6 read FAIL until it did, exit 1, then 0), 53,589 B to 53,029 B (971 B under its 54,000 B ceiling). `BACKLOG-COMPLETED.md` gains the closing row (his pick, what was measured at S448, the gate, red `2d10cfda` then green `991e0fb4`, the sweep `6a09eb44`, what is not shown). `BACKLOG-DETAIL.md`: the 'Decision owed' paragraph becomes 'Decided, S449', and the sentence that said `tr` 'would write twice from 16,385 B' now says what the table shows: the 16,385 B row reads one piece 10 of 10, a split just over the edge can hide from a reader, and the sweep's rows at 17,000 and 18,000 B vary from run to run, so the large sizes are the ones relied on. `ratchet-kept-output-plan.md` gains an S449 update: the manifest holds 26 gates, so its present-tense counts of 25 (three places) read 26; the dated S430 row is history and stays; D1 to D5 are still his. The three backlog proofs, `bin/check-backlog-anchors`, `bin/check-links`, `bin/check-ledger` and `bin/check-learnings` exit 0. Local to the fork; nothing is sent to `KJ5HST/methodology`.

### 2026-11-14 · [BL-134] S449 evidence 2 of 2 -- `tr-edge-sweep.sh` and its recorded run: `tr` writes 16,384 B blocks, which is where the gate's ceiling comes from; the split just over the edge can hide from a reader; nothing sent to KJ5HST/methodology

The script pads the real seed with single-spaced words to ten sizes (13,723 to 32,768 B) and runs `tr -s '\n ' '  ' < seed` ten times each into a reader that is already waiting. `results-tr-edge-sweep.txt`: the real seed reads `[13633]x10` (the stream is 90 B shorter than the seed); a seed of 16,384 B reads `[16294]x10`; from 18,000 B up a split reads `[16384, rest]` every time in the recorded run (`[16384,1526]` at 18,000, `[16384,16294]` at 32,768). **What it settles, and what it does not:** S448's table read a 16,385 B stream as ONE piece 10 of 10, and its detail says `tr` 'would write twice from 16,385 B'. Both stand, read together: `tr` writes 16,384 B blocks (the large sizes), and a split just over the edge can hide when the second write lands before the reader's read. The rows at 17,000 and 18,000 B vary from run to run (17,000 B split 1 of 10 here and 4 of 10 in my first run; 18,000 B split 10 of 10 twice and 8 of 10 once), so they prove nothing either way and are not used. BL-134's detail is corrected to say so in the backlog commit. One machine (arm64 macOS, bash 5.2.37); Linux not measured. Local to the fork; nothing is sent to `KJ5HST/methodology`.

### 2026-11-14 · [BL-134] S449 work -- the gate `seed-handoffs-size` (max 16,384 B, `wc -c < starter-kit/HANDOFFS.md`) is declared, 25 to 26 gates, and the proof reads GREEN; `bin/tests.sh` is not changed; nothing sent to KJ5HST/methodology

At the operator's S449 picker ('BL-134: leave the 13, cap the one near its limit'): thirteen of BL-134's 14 pipelines are left as they are (option c: S448 measured none failing), and the fourteenth, `tr -s ... < "$STARTER/HANDOFFS.md" | grep -qF` at `bin/tests.sh:5533`, gets a ceiling on its input. The gate is one entry in `.quality-gates.json` with the same digits-only extract as the plan-size and backlog-size gates (a renamed or deleted file reads unmeasured, never pass) and a note, `_s449_tightening_bl134`. **The number is `tr`'s write size, not the size at the time:** the seed is 13,723 B (its `tr -s` stream 13,633 B), so 2,661 B of headroom; `tr -s` never lengthens its input, so a seed at or under 16,384 B gives a stream at or under it; the seed has been about flat since 2026-10-01 (13,328 B, then 13,775 B on 10-12, then 13,723 B). A raise is a loosening (plan-mode approval, its own commit). **Proof, `results-ceiling-gate.txt`, exit 0:** the ratchet's own `measure_gate` reads pass at the real seed (13,723) and at exactly 16,384, fail at 16,385 and at 20,000, and unmeasured when the file is absent; `tr -s` over a seed at the ceiling reaches a waiting reader in one read (`[16294]` 10 of 10) and over 32,768 B in two (`[16384,16294]` 10 of 10). The red it answers is `results-ceiling-gate-red.txt` (the previous commit). **Also run:** `quality_ratchet.py --precommit` on the staged manifest ('1 gate(s) added: seed-handoffs-size', exit 0); `config_defects` returns `[]`; `python3 tools/test_quality_ratchet.py` read `Ran 123 tests ... OK` (the floor is 123). **Corrected in the commit:** my first positive control sat at 18,000 B, and on its third run a split hid in 2 of 10 (`[16384,1526]x8 [17910]x2`) after two runs of 10 of 10; I had already written 'shows every time by about 17,900 B' into the gate's `why`. The control moved to 32,768 B (a 16 KiB pipe is full after the first write, so the second cannot land before the reader's read; 10 of 10 on every run so far and in S448's table) and the `why`, the note and the harness header say what was measured. The whole suite and all 26 gates are run on a scratch clone before the close-out cites them. Local to the fork; nothing is sent to `KJ5HST/methodology`.

### 2026-11-14 · [BL-134] S449 evidence 1 of 2 -- the proof harness for a ceiling gate on `starter-kit/HANDOFFS.md`, and its RED: no gate in the manifest reads the seed; nothing sent to KJ5HST/methodology

`docs/planning/bl134-evidence/ceiling-gate-proof.py` (Python 3 standard library; about 20 s) reads the gate `seed-handoffs-size` from `.quality-gates.json`, runs the ratchet's own `measure_gate` (imported from `starter-kit/quality_ratchet.py`, not re-implemented) against scratch trees whose `starter-kit/HANDOFFS.md` is the real seed, the seed grown to exactly 16,384 B, one byte over, 20,000 B and absent, and then runs the `tr -s` pipeline of `bin/tests.sh:5533` into a reader that is already waiting, at the ceiling and at 18,000 B (the positive control: the instrument must see a split there). `results-ceiling-gate-red.txt` is its run on this commit's tree, before the gate is declared: exit 1, 'no gate named seed-handoffs-size is declared; gates whose command reads starter-kit/HANDOFFS.md: none'. That is the red: nothing caps the seed that line feeds to `tr`. The gate and the green run follow in the next commit. Local to the fork; nothing is sent to `KJ5HST/methodology`.

### 2026-11-14 · [BL-134] S449 claim (in progress) -- BL-134: leave the 13 pipelines as they are (option c) and put a size ceiling on the one seed file near its limit (`starter-kit/HANDOFFS.md`, read at `bin/tests.sh:5533`); one new gate, written red first; `bin/tests.sh` is not changed; nothing sent to KJ5HST/methodology

Claimed at the operator's S449 Phase 0. He opened with 'go' and no task; after a prose report one picker was answered 'BL-134: leave the 13, cap the one near its limit (Recommended)'. Phase 0 found: `main` `babfbf90` (S448's push record), clean apart from the one line the dashboard appends to `dashboard_history.jsonl` (72/100, medium, 0 high-or-worse risks; it rides this claim commit), one ahead of the fork's `origin/main` (local, the push record); 0 undocumented commits and 0 merges since the `CHANGELOG.md` frontier (equal to `HEAD`) and the `HANDOFFS.md` frontier `1cb65e8e` (the one commit after it is the push record, already in this ledger); S448's receipt `complete`, its gate citation (25/25 pass, results `34c78d22285d`, manifest `36d7ab25ab98`) equal to `quality_ratchet.py --status`; `check-handoff` and `check-ledger` exit 0; upstream read-only and equal to S448's baseline: `upstream/main` `d50ce290`, #102 `c93f1feb`, #99 `47637be2`, #98 `65990cda` open and clean at 0 comments and 0 reviews, #96 `b4af3293` open and conflicting with one comment (mine), #101 and #97 at 0 comments, #95, #93 and #100 at 1 each (mine); the #99 read-back 0 failed. **Ledgers:** `HANDOFFS.md` holds four receipts (52,472 B of 65,536 B), so S449 does not trim (its claim makes five) and S450 trims at his Yes/No before its claim; `CHANGELOG.md` is 131,229 B of its 196,608 B trigger. **BL-101 P18 was not offered:** no legacy adopter is free (`dalia_martinez_funeral` 6, `data_quality_assurance` 3 and `Philippians` 4 dirty lines; `claude_work`, `mts-system` and `wsfct` have live sessions). **The deliverable:** one new gate in `.quality-gates.json` that holds the seed's size under 16,384 B (the single-write ceiling S448 measured for `tr` on this Mac), proven to flip red on a scratch copy before it is declared, and BL-134 closed with the choice recorded as (c). Local to the fork; nothing is sent to `KJ5HST/methodology`.

### 2026-11-14 · [ad hoc] S448 push -- local `main` pushed to the fork's `origin` at the operator's Yes, 9 commits, fast-forward `3807f0e6..1cb65e8e`, read back by full sha; nothing sent to KJ5HST/methodology

Asked at the close-out, after the receipt (the receipt does not hold the answer). The nine commits: S447's push record, the `HANDOFFS.md` trim `1e3f737b` and its fold `df7ba5a1`, the claim `629f5054`, the harness and evidence commits `5280a704`, `57e17d07` and `6b82555b`, the backlog commit `6ed8e9f1` and the close-out `1cb65e8e`. `git fetch origin` then read `origin/main` as `1cb65e8ef2920b3c201644c004a278b45e60bb2c`, equal to local `main`. The fork is `rmsharp/methodology`; `upstream` (`KJ5HST/methodology`) was not touched and its `main` is still `d50ce290`. This record is the one commit kept local, so `origin/main..main` reads 1 after it.

### 2026-11-14 · [BL-134] S448 close-out -- BL-134 (a) is DONE: none of the 14 pipelines fails (each writes once, up to 16,384 B; 0 of 57,856 in a storm that fails the exposed form 2.5 to 3.4%); the HANDOFFS.md trim ran first; the gates read 25/25; nothing sent to KJ5HST/methodology

The S448 receipt in `HANDOFFS.md` is `complete` (self 8, predecessor 8: S447's baseline was exact on every sha, head, count and trim figure I compared and its list of the 14 lines held; its '(a) reuses pipeline-loop.sh' held for the method, not the script, which takes only an N). **The deliverable** is `docs/planning/bl134-evidence/` (the harness `bl134-measure.sh`, `piece-reader.py`, `storm.sh`, `thresholds.sh`, three drivers and six result files) with BL-134's row and detail: each of the 14 streams reaches a waiting reader in one read, the producers' single-write ceiling is 16,384 B on this Mac (bash `echo` splits from 2,048 B), a waiting reader that quits after one byte killed 0 of 300 at each site beside a positive control that killed 2 to 8%, and in a fork storm the 14 read 0 not-clean in 57,856 real pipelines while BL-133's exposed form failed 2.5 to 3.4% in the same window. Only `:5533` is near its ceiling (13,633 B of 16,384 B; nothing caps `starter-kit/HANDOFFS.md`). `bin/tests.sh` and every shipped file are unchanged; the choice between converting the 14 and leaving them is the operator's. **Order:** Phase 0, the `HANDOFFS.md` trim and its fold at his Yes, the claim, the harness, four evidence and backlog commits, this close-out. **The gate citation:** `quality_ratchet: 25/25 pass · 0 fail · 0 unmeasured · results 34c78d22285d · manifest 36d7ab25ab98`, run 2026-11-14 21:42:27Z to 22:09:27Z (27 min 0 s) on a scratch clone of `6ed8e9f1ca6f`, detached through `observe-run.py`; `tests-sh-passed` 702, `backlog-size` 53,589 B; the results file was copied into this working tree (gitignored). **Mistakes, all in the receipt:** a Phase 0 report that called BL-131's `pedkindraw` step blocked (S444 had done it) and named the wrong two receipts in the trim picker, both corrected to him; a first amplifier that was blind (positive control 0 of 600), caught by the control and kept, labelled, as `results-amp-first-pass-BLIND.txt`. Local to the fork; nothing sent to `KJ5HST/methodology`.

