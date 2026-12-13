# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repository Is

A standalone methodology framework for structured, self-correcting AI agent sessions. It is **not a software project** — it contains no code to build, test, or run. The deliverables are markdown documents.

**Repository:** `git@github.com:KJ5HST/methodology.git`
**Author:** Terrell Deppe (KJ5HST)
**License:** MIT — see `LICENSE`. Free to use, copy, modify, distribute, and sell, provided the copyright notice and permission notice are retained.

### Contributing upstream — the purpose, and the one rule

**This clone is a fork whose purpose is to update the upstream repository** `KJ5HST/methodology`
(remote `upstream`; `origin` is the fork). Work that reaches adopters only reaches them through a
merged upstream pull request, so getting work *there* is the point, not an afterthought.

What is scarce is the maintainer's review time. So: let work accumulate here until it is worth his
attention; prefer **one substantial, fully vetted pull request** over several small ones (independent
work *may* go separately, dependent work should not); do the vetting on this side first — tests
green, claims re-verified, adopter impact stated. **Every outward-facing action — pull request,
issue, comment, tag, release — needs the operator's explicit go-ahead, each time.**

This is a rule about **sequence and batching, never a suspension.** No session may record the
contribution route as closed, paused, or unavailable. One did — inferring a standing prohibition from
a single correction and writing it into a ratified plan — and it re-ranked ten sessions away from
this repository's stated purpose before anyone noticed. If you find a blocker in a document, check
who imposed it and when; an unattributed blocker is a defect, not a constraint.

### Where this fork's learnings go

**Phase 3C on this fork appends to [`docs/FORK_LEARNINGS.md`](docs/FORK_LEARNINGS.md), not to
`starter-kit/FRAMEWORK_LEARNINGS.md`.** The runner routes a canonical-repo session to the distributed
file, but here that file is upstream's; the fork's rows, #15 on, moved out at the resync (decision D1,
S176). Cite them as *fork Learning #N*; a bare *Learning #N* past #13 means the distributed file's row.

**Appending a row costs a retirement or an explicit refusal — every time.** A session whose Phase 3C
appends to that file **either retires a row or states in its handoff that none qualifies, naming the
rows it considered.** This is D3 of
[`docs/planning/fork-learnings-retirement-rule-plan.md`](docs/planning/fork-learnings-retirement-rule-plan.md) §6,
ratified 2026-09-20. It is a close-out obligation, **deliberately not keyed to the ceiling** — a rule
that fires only when a number goes red produces the five-week scramble that plan was written during.

A row retires **only** when **(a)** a gate in `.quality-gates.json`, a test in `bin/tests.sh` or a
numbered failure mode now enforces its lesson, **(b)** a later row states that lesson at least as
generally, or **(c)** the artifact, tool or defect it is about no longer exists — **cite the gate, row
or commit in the retiring commit.** Age and file size are never grounds. The mechanism (D2) is
reserved-gap retirement: the row's text moves verbatim to `docs/archive/FORK_LEARNINGS-retired.md`,
the live file gains one reserved-number line, and numbers never change.

**The 81,920 B figure is not what holds the line; this rule is.** S200 tested all 69 rows against the
criterion and retired **none** — the row-by-row basis is in
[`fork-learnings-adjudication-2026-09-20.md`](docs/planning/fork-learnings-adjudication-2026-09-20.md) §5;
read it before re-adjudicating anything. The operator ratified **option C** the same day: the ceiling
becomes a reported series and the per-row budget (`bin/check-learnings`, `ROW_BUDGET_BYTES` = 1,500)
stays.

## Document Hierarchy

Four layers, each serving a distinct purpose — plus the flight manual's read-on-demand sibling:

| Layer | File | Role |
|-------|------|------|
| Cockpit checklist | `starter-kit/SESSION_RUNNER.md` | Step-by-step operating procedure for every session |
| Flight manual | `ITERATIVE_METHODOLOGY.md` | Theory: 9 principles, 6 phases, 12 quality gates |
| Reference apparatus | `FRAMEWORK_APPARATUS.md` | The flight manual's read-on-demand sibling: the tables you fill in, the tests you run, the scales you score against, and the `CHANGELOG.md` rules. Extracted at S130 so the manual fits one read; distributed, so adopters get it too |
| Mission procedures | `workstreams/*_WORKSTREAM.md` | Domain-specific adaptations (design, architecture, development, audit, research documentation) |
| Campaign templates | `workstreams/*_CAMPAIGN.md` | Multi-session campaigns extending a workstream |

`SESSION_RUNNER.md` is the entry point — it tells agents what to read, when to stop, and how to close out. Everything cascades from that single file.

## Architecture

The framework's core loop:

```
Pre-Flight → Research → Create → Present → Implement → Verify & Close
```

Each phase is hard-gated — you cannot skip ahead. The most critical gate is between Present and Implement (no implementation without stakeholder approval).

**The compounding mechanism** is the handoff accountability loop: each session evaluates its predecessor's handoff (scored 1-10) and writes its own knowing it will be scored. This bidirectional accountability is what makes session N+1 better than session N.

### Starter Kit Files (templates for adopting projects)

| File | Purpose |
|------|---------|
| `starter-kit/SESSION_RUNNER.md` | Operational checklist — users copy this to their project root |
| `starter-kit/FRAMEWORK_LEARNINGS.md` | The framework's own accumulated learnings — the runner's read-on-demand sibling, synced read-only (adopters never edit it; they record project learnings in their `CLAUDE.md`) |
| `starter-kit/SAFEGUARDS.md` | Commit discipline, blast radius limits, mode-switching rules |
| `starter-kit/SESSION_NOTES.md` | Empty template for session continuity between sessions |
| `starter-kit/BOOTSTRAP.md` | Step-by-step setup guide for new projects |
| `starter-kit/CLAUDE_TEMPLATE.md` | Template for a project `CLAUDE.md` — SESSION PROTOCOL block and Adaptations section |
| `starter-kit/CONTEXT_TEMPLATE.md` | Project domain-glossary / `CONTEXT.md` template |
| `starter-kit/RECOMMENDED_SKILLS.md` | Index of recommended skills, cited at the relevant phase/workstream |
| `starter-kit/CHANGELOG.md` | Action ledger template — keeps BACKLOG.md lean |
| `starter-kit/HANDOFFS.md` | Durable close-out receipt template — one machine-checkable block per session |
| `starter-kit/ROADMAP.md` | Feature inventory and future plans template |
| `starter-kit/methodology_dashboard.py` | Health scanner — copy to project root for per-project dashboard |
| `starter-kit/methodology_trim.py` | Ledger trimmer — archives the oldest records of a grow-and-must-be-read ledger (`CHANGELOG.md`, `HANDOFFS.md`) into a frozen shard, and refuses to write unless the reconstruction is provably lossless. Dry-run by default; `--check` reports the trigger without writing. **Distributed since S39'** (`bin/_manifest.py`), so it lands at every adopter root beside the dashboard |
| `starter-kit/context_budget.py` | Context-budget gate (FM #28) — byte and token ceilings on the files a session must read, reported by `--status`. **Distributed**, with its seed `starter-kit/context-budget.json` → `.context-budget.json`. This repo's root config is its own, not the seed |
| `starter-kit/quality_ratchet.py` | Quality ratchet (upstream PR #82) — thresholds declared in the root `.quality-gates.json` that only tighten: `--precommit`, chained into `.githooks/pre-commit`, refuses a loosened or removed gate; `--run` measures every gate. **Distributed**, with an empty seed `starter-kit/quality-gates.json` → `.quality-gates.json` |
| `starter-kit/gitattributes` | Ledger merge-driver seed (upstream v4.1; the parallel-sessions plan) — installed once as `.gitattributes` and never overwritten: `merge=union` for `CHANGELOG.md` and the two `.jsonl` histories, deliberately **not** `HANDOFFS.md`, whose conflicts must stay visible |
| `starter-kit/close_out_report.py` | Prints and lints the Phase 3G close-out report from the newest `HANDOFFS.md` receipt and git; `--hook` is an optional Claude Code Stop / SessionStart hook. Embeds the layout resolver. **Distributed on this fork** (`bin/_manifest.py`, the fifth executable, BL-79); upstream's merged tool (PR #96) is canonical-only, copy-it, and is not in its manifest — an open fork/upstream difference, see `docs/planning/close-out-report-fix-routing.md`. |

### Tools

| File | Purpose |
|------|---------|
| `tools/methodology_dashboard.py` | Portfolio health scanner — scores projects on activity, testing, docs, CI/CD, and methodology, where the 2nd and 5th dimensions adapt to the repo class (testing → render/verification for a doc-only repo; compliance → framework integrity for a repo that publishes the framework, overridable via `.methodology-profile`); generates HTML dashboard. Place in parent directory above project repos. Python 3 stdlib only, cross-platform. Reads a project in either layout (BL-101 P5): a copy in `<project>/methodology/` finds its project and writes beside itself, and `--sync` puts each project's copy where its layout keeps it. |
| `tools/test_methodology_dashboard.py` | Functional scoring tests for the health scanner (stdlib `unittest`). **Canonical-only** — not in `bin/_manifest.py`, so adopters do not receive it. Wired into `bin/tests.sh`; it imports only the `tools/` module and byte-compares the `starter-kit/` twin. Since S38 it also *loads* `starter-kit/methodology_trim.py` for the trim-row couplings, and still generates no `starter-kit/__pycache__` — `sys.dont_write_bytecode = True` is set before the imports (`:25`), which is what keeps that true rather than the import list. |
| `tools/test_methodology_trim.py` | Behaviour tests for the ledger trimmer (stdlib `unittest`). **Canonical-only.** Wired into `bin/tests.sh` as of S39' — before that the trimmer's own tests ran in nothing, which stopped being tolerable once `bin/sync` began installing the tool at adopter roots. Sets `sys.dont_write_bytecode` for the same reason its sibling does. |
| `tools/test_context_budget.py`, `tools/test_quality_ratchet.py` | Unit suites for the context-budget gate and the quality ratchet (stdlib `unittest`). **Canonical-only**; wired into `bin/tests.sh`. |
| `bin/check-handoff`, `bin/check-ledger`, `bin/check-learnings` | Structural checkers for `HANDOFFS.md`, `CHANGELOG.md` and the Learnings table; **canonical-only**; each a declared quality gate. This fork's `check-ledger` gate and Test 50 read the live ledger, not `--all` (`.quality-gates.json`, `_fork_d3_check_ledger_scope_bl95`). |
| `tools/layout_resolver.py`, `tools/layout_fixtures.py`, `bin/check-layout-literals`, `tools/test_layout_resolver.py` | The `methodology/` directory move (BL-101, [plan](docs/planning/methodology-subdirectory-plan.md), P1): the layout resolver (a marked block every shipped tool embeds, asserted byte-identical by the suite; P2 embedded it in `starter-kit/quality_ratchet.py`, P3 in `starter-kit/methodology_trim.py` and `starter-kit/close_out_report.py`, P4 in `starter-kit/context_budget.py` and four `bin/` checkers, P5 in the dashboard and its twin, P6 in `bin/sync`, `bin/status` and `bin/check-links`, P7 in `bin/migrate-layout`; since P4 it takes no request for the tie rule: the framework anchor decides), fixture trees in both layouts (built from the manifest's `NEW_LAYOUT` table since P6), the literal scanner and the one suite for all three (gate `layout-unit-tests`). **Canonical-only.** The scanner reads **0 sites** and is the gate `layout-literals`; a literal that comes back is a red gate. |
| `tools/test_checker_layouts.py` | The canonical checkers (`check-ledger`, `check-handoff`, `check-overhead`, `model-report`) run as commands in both layouts, in a tie and in a half-migrated tree (BL-101 P4; gate `checker-layout-unit-tests`). **Canonical-only**, wired into `bin/tests.sh`. |
| `bin/_manifest.py` (`NEW_LAYOUT`), `bin/_manifest_reader.py`, `bin/sync`, `bin/status`, `bin/check-links`, `tools/test_sync_layouts.py` | The sync layer in both layouts (BL-101 P6; gate `sync-layout-unit-tests`): the manifest's second literal table (each distributed file's place under `methodology/`) and `read_new_layout`, which reads it as data for `--source=github`; `bin/sync --layout auto\|legacy\|new` keeps a project in the layout it has, gives an empty one the legacy default and refuses before any write a legacy project asked for the new layout, a migrated one asked for the legacy, and a half-migrated one (exit 2, no blank seed beside a real ledger, no second runner); `bin/status` prints a `layout:` line per project and reads files and seeds where that layout keeps them; `bin/check-links --layout legacy\|new\|both` simulates either tree (the default stays legacy; since P9 `both` is green and Test 10 holds it). **Canonical-only** (the table and its reader are read by the canonical tools; none is distributed), wired into `bin/tests.sh`. |
| `bin/migrate-layout`, `tools/test_migrate_layout.py` | The migration tool (BL-101 P7; gate `migrate-layout-unit-tests`): moves a legacy project's methodology files under `methodology/`, a dry run unless `--apply`. It refuses a dirty, half-migrated, ignore-mode or not-`current` tree and a destination that exists (all reasons together); plans from the manifest's two tables plus the generated files and the trimmer's shards, after a throwaway-clone rehearsal of the shard proofs (a shard whose proof would change its exit code stays); rewrites `CLAUDE.md`, anchored `.gitignore` entries and the configs' paths as text and adds one ledger entry; reports every hit it leaves (CI, `.claude/`, hooks tracked or not, ledger links, directories named in prose); applies as ONE commit through the project's hooks, every tracked move a rename at 90% or better, rolled back on any failure, and checks itself before and after (exit 4 when a check differs). `docs/planning/methodology-subdirectory-evidence/migrate-12-adopters.py` runs it over the 12 adopters in `--no-local` clones. **Canonical-only**, wired into `bin/tests.sh`. |
| `tools/test_close_out_report.py` | Unit suite for the close-out report tool; canonical-only; wired into `bin/tests.sh`. |

### Workstreams (domain-specific adaptations)

| File | Domain |
|------|--------|
| `workstreams/DESIGN_WORKSTREAM.md` | UI/UX, visual design, layout |
| `workstreams/ARCHITECTURE_WORKSTREAM.md` | Systems, APIs, data models |
| `workstreams/DEVELOPMENT_WORKSTREAM.md` | Feature implementation, bug fixes |
| `workstreams/AUDIT_WORKSTREAM.md` | Code audits, security reviews |
| `workstreams/RESEARCH_DOCUMENTATION_WORKSTREAM.md` | Research papers, technical reports, dissertations, regulatory analyses |
| `workstreams/TEMPLATE_WORKSTREAM.md` | Blank template for creating new workstreams |

### Campaigns (multi-session work patterns within a workstream)

| File | Purpose |
|------|---------|
| `workstreams/RESEARCH_EXHAUSTIVE_VERIFICATION_CAMPAIGN.md` | Multi-session campaign template for exhaustive primary-source verification. Extends the Research Documentation workstream when per-session Phase 6 audit cannot complete the work. Supports both creation mode (writing) and audit mode (reviewing). |
| `workstreams/INHERITED_CODEBASE_FAMILIARIZATION_CAMPAIGN.md` | Multi-session campaign template for taking over an unfamiliar codebase. Extends the Audit workstream; feeds the Development workstream via a prioritized backlog. Supports interview mode (departing owner available) and archaeology mode (owner gone). |
| `workstreams/TEMPLATE_CAMPAIGN.md` | Blank template for creating new campaigns (parallel to `TEMPLATE_WORKSTREAM.md`). |

## Key Concepts to Preserve When Editing

- **SESSION_RUNNER.md documents 29 failure modes** with specific countermeasures. These are empirically derived from 1100+ sessions — do not remove or weaken them without strong justification. FMs 1–26 must not be renumbered; new FMs append at the end (e.g., FM #24 was appended in v2.3, FM #25 in v2.6, and FM #26 in v2.7; FM #27 was appended after these, not inserted).
- **Phase 0 (Orient) must remain mandatory and blocking** — the most common failure mode is agents skipping orientation and starting work immediately.
- **"1 and done" rule** — one deliverable per session, then close out. This is structural, not advisory. Since v2.7 the one deliverable MAY be a pre-declared verified vertical slice (issues #20/#21; `SESSION_RUNNER.md` §Vertical Slice Sessions) — the allowance adds a gate and removes no step; one capability never means a second capability.
- **Ghost session detection and ledger reconciliation** (Phase 0, step 6) exist because crashed sessions that leave no trace — or commits that never reached the `CHANGELOG.md` ledger — cause the next session to work from stale state.
- **Phase 1B (Claim the Session)** exists for the same reason — writing a stub before technical work ensures even crashed sessions leave evidence.
- **Minimum handoff requirements** (Phase 3D) are non-negotiable: key files with line numbers, gotchas, specific next steps. "Pick next from backlog" is explicitly insufficient.
- **Plan Mode exit trap** — Plan Mode auto-generates "Implement the following plan" as a preamble. The SESSION_RUNNER explicitly warns this does NOT mean "start coding."

## Versioning

Changes are tracked via git commits and the README's "What's New" section. Current version: v4.2.

This section owns **released-version semantics** — one narrated entry per shipped version. The repo's **per-action operational timeline** (including non-release work: housekeeping, doc-only PRs, adopter coordination, backlog grooming) lives in the root [`CHANGELOG.md`](CHANGELOG.md) action ledger; where the two overlap — a release — `CHANGELOG.md` carries a one-line pointer here rather than re-narrating, so the two ledgers cannot diverge.

The **narrated per-version history** — one entry for every release from v1.0 to v4.2 — lives in [`docs/RELEASE_HISTORY.md`](docs/RELEASE_HISTORY.md). **Read it when you need the semantics of a specific version**: what changed, why, and what it deliberately did not change. New releases append their entry there; this section keeps only the current-version line and the boundary rule above.

That pointer is a plain Markdown link and **must never become an `@`-import**, which is expanded into context every session (`starter-kit/BOOTSTRAP.md` Step 5) and would restore exactly the recurring cost the extraction removed — this file is auto-loaded, and the history was 86% of it. This is that step's own rule applied here: the always-loaded file stays scannable, the accumulated record moves to a sibling read on demand. The `## Versioning` heading stays put, so existing `CLAUDE.md#versioning` links still resolve.
