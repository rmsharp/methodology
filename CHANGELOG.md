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

---

## 2026-09

## 2026-11

## 2026-12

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

### 2026-12-13 · [ad hoc] S482 claim (in progress) -- fix the five blockers the maintainer named on pull request #99, on fork `main`; nothing pushed, posted or sent

Claimed after 'go', a Phase 0 report and the task picker's answer 'A: fix #99's five blockers (Recommended)' (the other options were: post the #99 reply, port `9c335f03` as the #97 pull request, merge `upstream/main` into fork `main`). Phase 0 (read 2026-12-13T01:13Z): 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, S481's gate citation (27/27, results `8b0504c0848f`, manifest `c4cd5b45bec1`) matches `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/gate-run-output.txt`, `CHANGELOG.md` 108,435 B of 196,608 B (`--check`: trigger does not fire), `HANDOFFS.md` 4 receipts (this claim makes five, so the trim follows as its own commit), dashboard 72/100 with 0 high risks (the snapshot rides this claim). **Upstream:** `bin/upstream-news --since 2026-12-12T23:51:49Z` reads 0 events by anyone, 3 threads of 104; #99 (`47637be2`) is the only open pull request, DIRTY, 1 comment (his), 0 reviews; open issues #97 and #100; `upstream/main` is `85b8d403`, 23 commits ahead of fork `main`; fork `origin/main` is `5f08ec5f`, 11 commits behind local. **The two questions S481 left to the operator** (post the reply; the 90% rename floor) were not answered at this task picker and stay open: the reply is not posted. **Scope:** the five blockers of `docs/planning/pr99-maintainer-comment-2026-12-12.md` §2, in that order of severity, each its own commit, a red test first for points 4 and 5; the other eight comments (§5), the rebase (§4), the reply (§6) and the two smaller points are not this session's.

### 2026-12-12 · [ad hoc] S481 close-out -- the maintainer's five blockers on #99 all reproduce; a reply is drafted and not posted; 27/27 gates on 654341e9

Deliverable: the operator's 'Look at upstream PR that is left and propose a response', answered by `docs/planning/pr99-maintainer-comment-2026-12-12.md` (committed `654341e9`). **Answer:** all five blockers in the maintainer's 2026-12-12 comment on #99 reproduce under macOS's own bash 3.2.57, Python 3.9.6 and Apple git 2.54.0, and nothing else fails there; point 4 is narrower than he wrote (only shards the current trimmer wrote change) and point 5 is a port (#99's head has no `close_out_report.py`). The reply (3,264 B, section 6) was SHOWN to the operator in full and NOT posted; whether to post it, and the 90% rename floor, are his, asked after this entry. **Gates:** quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 8b0504c0848f · manifest c4cd5b45bec1, on a `--no-local` clone of `654341e9b1fd`, saved as `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/gate-run-output.txt`. **Also in this commit:** a SUPERSEDED note on top of `docs/planning/pr-attention-check-2026-12-11.md` (S480's nudge is moot: five of the six pull requests it named merged). **3A:** S480's handoff scored 9. **3B:** self-score 8 (three silent stretches; two claims written from memory and corrected before they stood). **3C:** no fork-learnings row appended, so the retirement rule is not triggered; the session's lessons went to memory. Nothing is sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S481 review -- `docs/planning/pr99-maintainer-comment-2026-12-12.md`: the maintainer's five blockers on #99 all reproduce; a 3,264 B reply is drafted and NOT posted

The deliverable of the operator's 'Look at upstream PR that is left and propose a response'. **Answer:** the maintainer merged #96, #98, #102, #103 and #104 locally on 2026-12-12 at 21:56Z and commented on nine threads; #99 (`47637be2`) is the one open pull request, CONFLICTING, with his comment listing five reasons it cannot land. All five reproduce on macOS's own bash 3.2.57, Python 3.9.6 and Apple git 2.54.0 (section 2); with only his first fix the shell suite reads 299 passed, 3 failed and every failure is his points 2 and 3 (section 3); the trial merge into `main` `85b8d403` conflicts in 4 files and 9 hunks (section 4). Two of his claims came out narrower or different: point 4 changes only shards the current trimmer wrote, and point 5 is a port, because #99's head has no `close_out_report.py` at all. His two smaller claims also reproduce. His four answers settle the description's decisions (single directory yes; dashboard changes (a) to (e) and the optional commits stay; one ledger entry fine; rebase on `main`). The other eight comments and what each asks are section 5; none is answered, and S480's 583 B nudge is moot. **Proposed, not done:** the reply (section 6), the 90% floor and a next-session order (section 7). **Not added to `BACKLOG.md`** (119 B of room). Nothing is posted, edited, pushed or sent to `KJ5HST/methodology`; the reply, the #97 pull request and every follow-up are the operator's go-ahead each time.

### 2026-12-12 · [ad hoc] S481 evidence (outputs) -- what the scripts printed: all five blockers reproduce; the shell suite under his interpreters reads 299 passed, 3 failed; every other gate command was run

`checks-output.txt`, `repro-output.txt`, `suite-run-output.txt` and `gates-under-his-interpreters.tsv` in `docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`. The suite run (23:54:20Z to 00:02:43Z, `bin/tests.sh` with only his first fix applied, in a copy of #99's head `47637be2`) used the same commands as `run_suite_under_his_interpreters.sh` with this session's scratch paths written into them, as did the gate run; the saved files are those runs' output, not a re-run of the saved scripts, except `checks-output.txt` and `repro-output.txt`, which the saved scripts wrote. Result: `bin/tests.sh` does not parse under bash 3.2 at the head (and on fork `main`); with the heredoc moved it reads `299 passed, 3 failed`, the three being the dashboard unit tests, the layout-resolver unit tests and the sync-layer unit tests; of the other gate commands under Python 3.9.6, `dashboard-unit-tests` (1 failure of 397), `layout-unit-tests` (2 of 76), `sync-layout-unit-tests` (1 of 82) and `layout-literals` (exit 2) fail and 11 read OK, among them the 280 tests of `migrate-layout-unit-tests` (542 s). Every failure traces to the maintainer's points 1 to 3. Nothing is sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S481 evidence (scripts) -- five scripts that reproduce the maintainer's five blockers on pull request #99 and run the suite and gates under his interpreters

`docs/planning/pr99-maintainer-comment-2026-12-12-evidence/`: `checks.sh` (blockers 1, 2, 3 and 5, the trial merge into `upstream/main` `85b8d403`, the 90% rename floor; read-only on both repositories, every write in a scratch directory), `repro_reverify.py` and `repro_links.py` (blocker 4 and his front-matter-link point, on the pull request's own test project, in a temporary directory), `run_suite_under_his_interpreters.sh` and `run_gates_under_his_interpreters.py` (the shell suite with only his first fix applied, and every other gate command one at a time, under `/bin/bash` 3.2.57, `/usr/bin/python3` 3.9.6 and Apple git 2.54.0). No tool, test, gate or floor of this repository changed; the outputs follow in their own entry. Nothing is sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] S481 claim (in progress) -- read the maintainer's 2026-12-12 comment on pull request #99, check his five blockers on the real code, and propose a reply; nothing posted, nothing sent

Claimed after 'go', a Phase 0 report and the task picker's free-text answer: 'Look at upstream PR that is left and propose a response' (the picker had offered BL-117 Phase 1 first; he chose this instead, so BL-117 Phase 1 stays queued). Phase 0 as first read (2026-12-12T00:13Z): 0 undocumented commits, 0 merges, no pending receipt, `check-handoff` and `check-ledger` exit 0, S480's gate citation (27/27, results `8b0504c0848f`) matches `docs/planning/pr-attention-check-2026-12-11-evidence/gate-run-output.txt`, `HANDOFFS.md` 3 receipts (no trim), `CHANGELOG.md` 100,899 B of 196,608 B (`--check`: does not fire), dashboard 72/100, 0 high risks (the snapshot rides this claim). **Upstream moved after that read:** `bin/upstream-news --since 2026-12-11T22:41:56Z` at 2026-12-12T23:51Z counts 46 events by the maintainer, all at 21:56Z to 21:57Z on 2026-12-12: he merged #96, #98, #102, #103 and #104 locally (`upstream/main` is `85b8d403`, was `d50ce290`), closed #95 and #101, and commented on #96, #97, #98, #99, #100, #101, #102, #103 and #104. #99 (`47637be2`) is the one open pull request, now CONFLICTING, with one comment, his, listing five reasons it cannot land and asking for a rebase. Every comment was read in full and shown to the operator. **Deliverable:** one review document, `docs/planning/`, that checks each of his five claims against the code (macOS `/bin/bash` 3.2.57 and `/usr/bin/python3` 3.9.6 are on this Mac), measures the rebase onto `85b8d403`, and holds a draft reply, shown in full and NOT posted. Out of scope, not started: the fixes themselves, the merge of `upstream/main` into fork `main`, sending 9c335f03 as the pull request he asked for on #97, and every other follow-up he named. Nothing is sent to `KJ5HST/methodology`.

### 2026-12-12 · [ad hoc] Ratchet: three floors raised to what the merged tree measures

- **Action:** S46, after PRs #102, #103, #104, #98 and #96. `tests-sh-passed` 262 → 264,
  `context-budget-unit-tests` 148 → 190, `trimmer-unit-tests` 251 → 280; tightenings only. The other gates already
  sit at their measured values (dashboard 229, ratchet 45, close-out 89).

### 2026-12-12 · [ad hoc] Merge of PR #96 — `close_out_report.py`: print and lint the Phase 3G close-out report (canonical-only)

- **Action:** S46. This merge takes rmsharp's `feat/close-out-report-tool` (head `b4af329`, 9 files, 3 commits)
  locally, `--no-ff`, after the #101 removal, which keeps `starter-kit/SAFEGUARDS.md` under its ceiling with the
  new bullet in. Its base (`f34769f`) put its three entries under a second `## 2026-11` and `## 2026-10` far down
  the file; they are moved, as one block in branch order, to the end of this ledger's `## 2026-11` section. Adds the
  `close-out-report-unit-tests` gate (min 89): 12 declared gates. Reviewed in a scratch clone: no false positive on
  receipts S37–S45, writes only under `.git/`. Nits for a follow-up: the stamp counts commits ahead of upstream, so
  a push after the report asks for the same report again; R4 accepts a score anywhere in the text; the predecessor
  label comes from file position; two comments call the tool distributed.

### 2026-12-12 · [issue #93] Merge of PR #98 — trimmer 1.9.0: warn of an uncommitted front-matter edit; two messages and the exit-3 text reworded

- **Action:** S46. This merge takes rmsharp's `feat/trim-session-notes-ledger-issue93` (head `63f8cf2`, 5 files, 2
  commits, rebased on `main` with the `SESSION_NOTES.md` commit withdrawn under #100 (a)) locally, `--no-ff`. Its two
  entries keep their branch place, at the head of PR #94's issue-#93 block under `## 2026-10`; the blank line the
  union drops before them is restored. Reviewed in a scratch clone: the warning fires only where the proof would go
  red, and the three wording follow-ups from the PR #94 comment now say what is true. Found, older than this PR:
  following `LEDGER_MONTH_BOUNDARY`'s advice in the trim commit turns the proof red (`L2 FRONT MATTER lost`).

### 2026-12-12 · [issue #95] Merge of PR #103 — the seed files pass the seed `.context-budget.json`; the tool counts bytes

- **Action:** S46. This merge takes rmsharp's `fix/seed-context-budget-issue95` (head `30cfc3d`, 7 files, 3 commits)
  locally, `--no-ff`; it fixes issue #95 with the three changes asked for on the issue and the `warn` call. A fresh
  sync now exits 1 (the placeholder warning only) where it exited 2. Fixed in the merge, in the branch's own
  entries: a second `## 2026-11` heading, a copy of the 2026-11-27 heading with no body, and "(`VERSION` 1.3.2)"
  in that heading (the code stays 1.3.1). For the next release: counting bytes instead of characters moves one
  local adopter's notes row from ok to over (three lines of 283–291 B), so it needs a note and a `VERSION` bump.

### 2026-12-12 · [ad hoc] Merge of PR #104 — step 3D replaces the previous session's section of `SESSION_NOTES.md` (refs issue #100)

- **Action:** S46. This merge takes rmsharp's `issue100-piece11` (head `f9af858`, 2 files) locally, `--no-ff`; the
  branch carries no ledger entry, so this is its record. It writes the operator's answer (a) on #100 into the
  runner's Phase 3D and the seed's last line: `SESSION_NOTES.md` is transient, and `HANDOFFS.md` is the durable copy
  (a session's 3A evaluation goes with its section; `predecessor_score` keeps it). The runner gains 17 B of headroom.

### 2026-12-12 · [ad hoc] Merge of PR #102 — warn when a checkout is behind its newest release, and three smaller fixes (refs issue #100)

- **Action:** S46. This merge takes rmsharp's `issue100-batch-a` (head `c93f1fe`, 8 files) locally, `--no-ff`; the
  branch carries no ledger entry, so this is its record. It covers #100's F1 (`bin/status` and
  `context_budget.py --remote` compare the checkout with the newest release tag, bounded at 10 s, writing nothing
  and leaving the exit code alone), F5's sentence (a new task after STOP is a new session), F6's trimmer part (a
  gitignored ledger is refused with `LEDGER_NOT_IN_GIT`) and SP1 (a trim keeps the ledger's permission bits).
  Reviewed in a scratch clone: each fix fails on main and passes here. Nits for a follow-up: the "could not read
  origin" reason quotes git's last stderr line, and `check_remote` assumes a synced file sits one folder below
  the checkout root.

### 2026-12-12 · [issue #101] Remove the disclosure gate — `.githooks/commit-msg`, SAFEGUARDS §Disclosure Hook, the `commit-msg-selftest` gate

- **Change:** deletes `.githooks/commit-msg` (canonical-only), the "Disclosure Hook" section of
  `starter-kit/SAFEGUARDS.md` (distributed: adopters lose it on their next `bin/sync`; −769 B), and the
  `commit-msg-selftest` gate in `.quality-gates.json` (12 → 11 declared gates). No live mention is left stale.
- **Loosening, on the record:** removing a declared gate is a loosening. The operator approved it in plan mode in
  S46 (2026-12-12); committed with `--no-verify` because `quality_ratchet.py --precommit` refuses it
  (SAFEGUARDS.md, Blast Radius Limits). Issue #101 is the public record:
  https://github.com/KJ5HST/methodology/issues/101.
- **Why:** a `Co-Authored-By` trailer is credit, not disclosure, and the synced rule outranked adopters who forbid
  AI attribution. Disclosure, where a project wants it, is that project's own policy.

### 2026-12-12 · [ad hoc] Cleanup: land the six open PRs and settle the four open issues (in progress)

- **Action:** session S46 claimed on `main`, on the operator's "clean all this up … land it all": PRs #96, #98, #99,
  #102, #103, #104 and issues #95, #97, #100, #101. One cleanup session, nothing new created. Read-only review agents
  first, then local merges in order, one writer. Each item's comments, closes and push go to the operator as one batch.

### 2026-12-11 · [ad hoc] S480 close-out -- no open pull request needs augmenting; a 583 B nudge is drafted and not posted; both ledgers trimmed; 27/27 gates on 7aede94b

Deliverable: a review of the six open pull requests on `KJ5HST/methodology` and one short nudge for the maintainer, from the operator's free-text answer at the Phase 0 picker (BL-117 is next session's, by his choice). **Answer:** no pull request needs augmenting and no description is stale; #96, #98 and #99 each hold a question for the maintainer, #102, #103 and #104 wait for review, and he last wrote on 2026-11-26. The draft (583 B, no fork term) is `docs/planning/pr-attention-check-2026-12-11.md` section 4, shown to the operator in full and NOT posted; whether to post it (recommended on #99, with an `@`-mention) and whether to spell out the `SAFEGUARDS.md` choice in it are his, asked after this entry. Section 5 records the measured `SAFEGUARDS.md` figures he asked for (16,965 B on `main`, 16,948 B at #99, 17,509 B at #96, against about 17,115 B) and the recommendation to hold the cutting commit until the maintainer answers. Both ledgers were trimmed as owed, each in its own commit with its own proof: `HANDOFFS.md` `b2586437` (fold `3cf3b7a9`) and `CHANGELOG.md` `7aede94b`. The 27 gates on a `--no-local` clone of `7aede94b`: quality_ratchet: 27/27 pass · 0 fail · 0 unmeasured · results 8b0504c0848f · manifest c4cd5b45bec1 (the same digest as S479's: it hashes only the gates' values, and none changed), 22:50:28Z to 23:18:23Z (27 min 55 s), saved as `docs/planning/pr-attention-check-2026-12-11-evidence/gate-run-output.txt`. No fork-learnings row appended, so the retirement rule is not triggered. S479's handoff scored 9, this session's 8. Nothing was sent to `KJ5HST/methodology`; no push to the fork's `origin` yet (asked after this entry).

### 2026-12-11 · [ad hoc] Ledger trim: `CHANGELOG.md` → `docs/archive/CHANGELOG-through-2026-12-02.md` (96 record(s), 202,396 B → 99,056 B)

**Written by:** `methodology_trim.py` v1.10.0 — a tool action, not a session's judgment.
Moved the oldest **96** record(s) (2026-10-03 → 2026-12-02) out of [`CHANGELOG.md`](CHANGELOG.md) into
[`docs/archive/CHANGELOG-through-2026-12-02.md`](docs/archive/CHANGELOG-through-2026-12-02.md). Losslessness is asserted by L1 (records-zone concatenation), L2 (zone
pinning) and L3 (record partition), and is **re-derivable** — run [`docs/archive/CHANGELOG-through-2026-12-02.md.verify.sh`](docs/archive/CHANGELOG-through-2026-12-02.md.verify.sh)
rather than trusting a digest printed here. Live file 202,396 B → 99,056 B (−51.1%).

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


### 2026-11-28 · [issue #95] `bin/tests.sh` holds a day-zero pass-control: a fresh sync with the template as `CLAUDE.md` starts with nothing over budget

- **Action:** issue #95, the test it asks for. `bin/sync` into a new project (`--mode=commit --source=local`), the template copied to
  `CLAUDE.md` as BOOTSTRAP.md tells the adopter, then `context_budget.py --status --json` read for the rows over and the finding kinds:
  none over, and the placeholder warning the only finding (the exit is 1, because `LEARNINGS.md` does not exist and that row is
  unmeasured). A paired control plants a 400-byte line in the seed `SESSION_NOTES.md` and expects the same probe to report `line_bytes`.
  On 1.3.1's files the same route exits 2 with `instrument`, `line_bytes` and `protected` findings. `bin/tests.sh` passes 261 → 263.
  No gate floor is raised in this pull request (other open pull requests edit those lines); they can move to 263 and 161 at the merge.

### 2026-11-28 · [issue #95] The seed `SESSION_NOTES.md` and `CLAUDE_TEMPLATE.md` pass the seed `.context-budget.json`

- **Action:** issue #95, findings 1 to 3, with the three changes the maintainer asked for on the issue; the test that holds them is the next
  commit. The seed `SESSION_NOTES.md` wraps its 321-byte line 5 into three lines. The seed config's two structure checks on that file
  (`^## ACTIVE TASK` at most once, `^## ` at least twice) become one, `^## ACTIVE TASK` with `expect_min` 1 and `max` 1: the seed has one `##`
  heading, sessions write `###` records under it, so a file kept to the runner has one, and a restructured file that matches nothing still
  fails as an instrument. The template's Purpose placeholder sits inside a `budget:protected` fence, and its comment states the 800-byte
  floor that applies once the placeholder is replaced. Five unit tests (the three seed rows, the guard, the template's floor); unit suite
  156 → 161; all five red on 1.3.1's seeds and config.

### 2026-11-27 · [issue #95] `context_budget.py` counts the line cap and the purpose floor in bytes, and a placeholder purpose is a warning

- **Action:** issue #95, finding 4 and the alternative under finding 3; the seeds that need them are the next commit. `measure_file`
  compared `len(l)` with `max_line_bytes` and `len(body.strip())` with `protected_min_bytes`, both counts of characters, and printed "B"
  after both. Both now count `len(x.encode())`. A byte count is never smaller than a character count, so the purpose floor can only move
  from refused to passing, the line cap only from passing to refused, and neither moves on an ASCII file. A fenced block that still holds the
  text named by the new config key `protected_placeholder` is a `warn` row (finding kind `placeholder`, remedy "Write your purpose"): it keeps
  its size in the table and the floor is not applied to it. A config without the key is judged exactly as before; the seed config names
  `<project-name>`, which the template's placeholder contains. 8 tests, 4 of them red on 1.3.1 and 4 controls; unit suite 148 → 156.
  `VERSION` stays 1.3.1 and no gate floor is raised here: other open pull requests edit those lines.

### 2026-11-26 · [ad hoc] S45 close-out — replies posted on #100, #93, #95 and PR #96; #93 closed

- **Action:** S45's receipt completed in `HANDOFFS.md`. All four comments were read back from the API, identical to the
  approved text apart from a trailing newline, with no attribution lines. Next: wait for rmsharp's #95 PR, the #98
  rebase and the #96 description fix.

### 2026-11-26 · [ad hoc] PR #96: reply to rmsharp on his fix commit `b4af329`

- **Action (non-commit):** [comment](https://github.com/KJ5HST/methodology/pull/96#issuecomment-7202534268). GitHub's
  conflict is `CHANGELOG.md` only; with the union driver `b4af329` merges cleanly into `d50ce29`, so no rebase. The
  commit is not reviewed yet. Asks for the description's test count to be fixed (68 → 89).

### 2026-11-26 · [issue #95] Reply: open the fix PR, `warn`, three changes

- **Action (non-commit):** [comment](https://github.com/KJ5HST/methodology/issues/95#issuecomment-7202533701). Design
  call `warn`. Changes: rebase on `main` (Test 35's `--layout legacy` exists only in #99); under #100 (a), the guard
  becomes `^## ACTIVE TASK` with `expect_min: 1, max: 1`; the template states the 800 B purpose floor.

### 2026-11-26 · [issue #93] Closed, with #100 answered (a)

- **Action (non-commit):** [comment](https://github.com/KJ5HST/methodology/issues/93#issuecomment-7202532780), then
  closed as completed. #94 (trimmer 1.8.2) fixed all three causes for `CHANGELOG.md` and `HANDOFFS.md`; `--reverify`
  on the adopter's 54 proofs gives 46 exit 0, 1 exit 4 and 7 exit 1. The 7 are `SESSION_NOTES.md` shards, which stay
  red by design now that the file is transient.

### 2026-11-26 · [issue #100] Reply: `SESSION_NOTES.md` is transient (the operator's answer (a))

- **Action (non-commit):** [comment](https://github.com/KJ5HST/methodology/issues/100#issuecomment-7202532420). Step 3D
  will replace the previous session's section, `HANDOFFS.md` stays the durable copy, and the seed's last line is
  reworded to match. Asks rmsharp to withdraw #98's first commit and rebase the other two on `main`.

### 2026-11-26 · [ad hoc] Reply to rmsharp on #100, #95 and PR #96 (in progress)

- **Action:** session S45 claimed on `main`, on the operator's "reply to him" (all three threads). The operator's
  answer on #100 is (a): `SESSION_NOTES.md` is transient. Drafts are shown to the operator before anything is posted.

### 2026-11-07 · [ad hoc] `close_out_report.py` 1.1.1: read the shipped `HANDOFFS.md` seed the way `bin/check-handoff` does, and excuse Session 1 from a predecessor score

- **Action:** fixes two defects that any project whose `HANDOFFS.md` came from `starter-kit/HANDOFFS.md` hits, and adds 21
  tests (68 → 89). (1) The receipt scanner was one flat regex, so the four-backtick example in the seed's Format section
  counted as the newest receipt: the report command refused (`newest receipt (S<N>) is <pending | complete>`) however
  complete the real newest receipt was, and `--hook` allowed every Stop without saying so. `parse_receipts` now follows
  `bin/check-handoff`'s block rule: a fenced region opened by anything but a `handoff` fence is skipped whole, to a bare
  closer at least as long as its opener; a receipt closes at the first bare run of three or more backticks, and one never
  closed runs to the end. Windows line endings and a trailing blank on the opener now parse too, and a ledger with no
  receipt at all no longer raises in the hook. (2) The seed tells Session 1 to leave `predecessor_score` out, and the tool
  refused a newest receipt without one; Session 1 now prints `n/a, first session` and the lint accepts that line. Only an
  S1 receipt whose key is absent or blank is excused. **Tests:** the tool and the hook run on the real seed and on
  Session 1; `ParityWithCheckHandoff` fails on the first ledger where the tool and `bin/check-handoff` disagree about what
  the receipts are, because the scanner is written twice (the checker is canonical-only, the tool is copied); three new
  hook mutants each break one decision and must turn a named row red. Gate `close-out-report-unit-tests` raised 68 → 89;
  `tests-sh-passed` is unchanged, since `bin/tests.sh` counts the suite as one pass.

### 2026-10-26 · [issue #93] A third write-time warning: an uncommitted edit to a ledger's front matter (`TRIM_VERSION` 1.9.0)

- **Action:** the maintainer's answer on #94 (b) was to put the front-matter warning in the second pull request; his review had
  observed that an `ACTIVE TASK` edit in the trim commit fails L2 after the trimmer printed `L2_OK`. The cause: the proof's L2
  requires every non-blank line of the parent's front matter to survive verbatim in the trim commit (a declared regenerated
  field's own value excepted), while the writer's `assert_L2` compares the working tree before and after its own run, so an edit
  above the first record that is uncommitted at write time is invisible to the writer and lost to the proof.
  `starter-kit/methodology_trim.py` gains `check_front_matter_frontier`, called beside `check_stub_frontier`: it runs the proof's
  test at write time against HEAD's copy and, when lines are lost, adds `FRONTIER_FRONT_MATTER_UNCOMMITTED` (advisory, exit 0,
  nothing refused). The finding gives the count, quotes the first lost line, says the proof will end red ("L2 FRONT MATTER lost")
  although the writer reports `[L2_OK]`, and gives the way out: commit the front-matter edit first, then trim in a commit of its
  own. It is silent where the proof is: an edit that only adds lines, blank lines, a reorder (whole-line membership), a declared
  regenerated field's value alone (the `holds **N**` count), converted line endings, a HEAD that holds no version of the ledger
  and a HEAD the grammar cannot classify. `FRAMEWORK_APPARATUS.md`'s timing-rule paragraph names the third warning.
  `tools/test_methodology_trim.py`: `TestWriteTimeGuardForAFrontMatterEdit`, 18 tests, and one test that pins the rule's words
  between the writer and the document. The consequence the finding names is measured, not assumed: the write reports `[L2_OK]`
  and the committed trim's proof then exits 1 with `L2 FRONT MATTER lost 1 line(s)`, while the advised order exits 0. Mutation
  round on the new function: 12 mutants, 11 killed; the survivor ignores the regenerated pattern's prefix group, which is literal
  text in every declared pattern, so it cannot differ between two lines that matched the same pattern (equivalent). 251 tests (2
  skipped), up from 232; the `trimmer-unit-tests` gate 232 → 251, a tightening. A minor release: a new finding code. Not done
  here: an edit that was committed together with an earlier trim, and a trim made by hand, are not seen.

### 2026-10-26 · [issue #93] The maintainer's three follow-ups on the merged pull request: two messages and three exit-3 statements say what is true (`TRIM_VERSION` 1.8.3)

- **Action:** after merging #94 the maintainer listed three small follow-ups "for that PR or a separate one"; they go in this
  pull request. (1) `--reverify`, re-deriving a proof written before the stub label, said "the ledger table declares none for the
  live basename" for a file the table has no entry for at all; it now says "has no entry for <file>" for that case and "the ledger
  table's entry for <file> declares no stub marker" for `CHANGELOG.md`, whose entry declares none on purpose. (2) The `PREFIX`
  refusal's reason read "rebased for a different depth", which does not fit an adopter whose ledgers moved to `methodology/`
  (`LIVE=methodology/CHANGELOG.md`); it now reads "the proof was written for a different layout". (3) Three statements of what exit
  3 means were incomplete: the `unfinished` comment in `starter-kit/methodology_trim.py` ("and for nothing else"), the `--reverify`
  legend (3 only for a shard that cannot be re-derived) and `FRAMEWORK_APPARATUS.md` §The shard convention. They now name an
  unreadable working-tree file, a failed history walk and an unreachable repository root as well as an unreadable ref or object,
  and the document says that a proof written before 1.8.1 is frozen and exits 1 where git cannot read the commit or object
  (measured by running a proof written by each trimmer in a depth-1 clone: 1.8.0 exits 1, 1.8.1 and this version exit 3).
  `tools/test_methodology_trim.py`: five tests, each red against the old wording first (two for the substitution, one for the
  `PREFIX` refusal, one for the legend, one pinning the two `FRAMEWORK_APPARATUS.md` sentences); 232 tests (2 skipped), up from
  227; the `trimmer-unit-tests` gate 227 → 232, a tightening. A patch: wording only, so no exit code, finding code or verdict
  changes. The front-matter warning the maintainer asked to have in this pull request is the next commit.

### 2026-10-20 · [ad hoc] Phase 3G close-out report tool: where adopters find it (layer 2 of 2)

- **Action:** points adopters at the tool. `starter-kit/SAFEGUARDS.md` §Close-Out Completeness Hook gains one bullet
  (+544 B): the tool is canonical-only, copy it to the project root; what `--check` and `--hook` do. `starter-kit/BOOTSTRAP.md`
  Step 10 gains the Claude Code settings snippet (`.claude/settings.local.json`, untracked), checked to parse as JSON.
  `README.md`'s tree and `CLAUDE.md`'s tables list the tool and its tests. **Deliberately not done:** no
  `bin/_manifest.py` row, so `bin/sync` does not deliver it. A row fails five checks in `tools/test_methodology_dashboard.py`
  (the dashboard keeps three cross-references to the manifest), so distributing the tool is a separate, larger change;
  `SESSION_RUNNER.md` is untouched.

### 2026-10-20 · [ad hoc] Phase 3G close-out report tool: `starter-kit/close_out_report.py`, its tests and its gate (layer 1 of 2)

- **Action:** adds the tool that prints and lints the close-out report `starter-kit/SESSION_RUNNER.md` §3G asks for, so a
  session no longer hand-formats it. `python3 close_out_report.py --deliverable … --outcome … --well … --badly …
  --predecessor … --next …` renders the report from the newest `HANDOFFS.md` receipt and from git (session, date, both
  scores, HEAD, uncommitted count, the gate-run citation); `--check FILE` lints a message against seven shape rules;
  `--hook` is an optional Claude Code Stop / SessionStart hook that asks a session to print the generated report when its
  final message is not one (it only ever adds a message: every uncertainty resolves to allow, an internal error exits 0).
  Python 3 standard library only. 68 tests in `tools/test_close_out_report.py`, including a property test that renders and
  lints a report for every complete receipt this repository keeps (38 today) and, for the hook, a table of decisions
  plus mutants that each break one decision and must turn a named row red. Wired into `bin/tests.sh`; gate
  `close-out-report-unit-tests` (min 68) added and `tests-sh-passed` raised 261 → 262, measured on the tree.
  Canonical-only: adopters copy it, as with `bin/check-handoff`; the document pointers are layer 2.
