# Upstream issue 97: evidence (S476, fork `main`)

<https://github.com/KJ5HST/methodology/issues/97>: the trim proof found the trim commit with
`git log --diff-filter=A -1 -- <shard>`, the newest commit that added the shard, so a shard deleted
and later restored was judged against the restore commit and a lossy trim printed OK. Fixed in
`starter-kit/methodology_trim.py` 1.9.1 (`9c335f03`); the tests are
`TestTheProofJudgesTheTrimNotTheNewestAdd` in `tools/test_methodology_trim.py`. Nothing here was sent
upstream.

## Files

| File | What it is |
|---|---|
| `scenarios.py` | Three history shapes, run with the unchanged tool (1.9.0): A delete and restore, B revert and re-trim, C a shard whose only add is a merge commit. Also runs the issue's first suggestion (walk to the oldest add) on A and B. Usage: `python3 scenarios.py <repo> <tool.py> <tmp-dir>` |
| `follow.py`, `follow2.py` | The proof under the git setting `log.follow=true`, same usage |
| `events.py` | The trigger's `archive_events` (same newest-add walk) before and after a delete and restore, same usage |
| `reverify_all.py` | `--reverify` over every `docs/archive/*.verify.sh`, one row per proof. Read-only. Usage: `python3 reverify_all.py <tool.py> <repo> <out.tsv>` |
| `gate-run-output.txt` | The 27 gates on a clean clone of `ac686cc3` (the fix, the floor and this folder): 27/27, 0 unmeasured, `trimmer-unit-tests` 279, `tests-sh-passed` 703 |
| `reverify-1.9.0.tsv`, `reverify-1.9.1.tsv` | That sweep at `48809aaf` with the tool before the fix (2026-12-04) and after it (2026-12-07): 275 proofs, every column equal (exit, record counts, source commit, FAIL lines); 272 exit 0, 2 exit 1, 1 exit 4, as S475 recorded |

## Output with the unchanged tool (1.9.0), 2026-12-04

`scenarios.py`, lines cut at the `|`-separated proof output:

```
A. lossy trim, as committed                         exit 1 | source : the trim commit c108282 | records: 6 before = 2 retained + 3 archived; added by the trim commit: 0 | FAIL: L1 ... | FAIL: L3 1 record(s) ... MISSING
A. lossy trim, shard deleted and restored           exit 0 | source : the trim commit 5b1fb24 | records: 2 before = 2 retained + 0 archived; added by the trim commit: 3 | OK
A. ... deleted and restored [oldest-add variant]    exit 1 | source : the trim commit c108282 | records: 6 before = 2 retained + 3 archived | FAIL: L1 | FAIL: L3
A. lossless trim, as committed                      exit 0 | 6 before = 2 retained + 4 archived | OK
A. lossless trim, shard deleted and restored        exit 0 | source : the trim commit 0f13e34 | 2 before = 2 retained + 0 archived; added: 4 | OK
B. revert + re-trim (lossy), committed              exit 1 | 6 before = 2 retained + 3 archived | FAIL: L1 | FAIL: L3
B. ... committed [oldest-add variant]               exit 0 | source : the trim commit ec8d5f4 | 6 before = 2 retained + 4 archived | OK
B. revert + re-trim (lossy), not committed          exit 0 | source : the trim commit efdf1f3 | 6 before = 2 retained + 4 archived | OK
B. ... not committed [oldest-add variant]           exit 0 | source : the trim commit efdf1f3 | OK
C. merge commit parents: 2 | add commits the walk sees: 0
C. lossy trim whose only add is a merge commit      exit 0 | source : HEAD vs the working tree (trim not yet committed) | 2 before = 2 retained + 0 archived; added: 3 | OK
```

Read: the issue reproduces (A, second line). The oldest add fixes A and breaks B (B, second line:
the reverted first trim is judged and the second trim's loss passes). Two shapes the issue does not
name also read OK on a lossy trim: an uncommitted re-trim after a revert (B, third line) and a shard
first added by a merge commit (C), which the add filter never reports.

`follow.py` and `follow2.py`: under `log.follow=true` git reads a new shard as a copy of the ledger
(`git log --name-status` shows `C066 HANDOFFS.md docs/archive/HANDOFFS-through-...`), and the walk
answers with the commit that added the ledger. A lossless trim then reads exit 3 when that commit is
the root commit, and exit 1 (`HANDOFFS.md is absent from <sha>^`) when it is not.

`events.py`: `archive events after the trim: 1`, `after delete+restore: 0`, so the trigger's SRF
figures lose that archive. The dashboard's copy of the walk (`tools/methodology_dashboard.py:1450`)
has the same `--diff-filter=A -1` shape; that was read, not run. **Not changed by this fix**: both
report a figure and decide no proof's verdict.

## After the fix

The 14 tests cover each line above that reads OK on a loss, plus: a restore commit that also writes a
ledger entry, a later uncommitted trim of other records (must not displace an earlier shard's commit),
a shard committed after its records left the ledger, a shallow clone holding only the restore (exit 3),
`log.follow=true`, and a CRLF checkout (the working tree is asked first and must not look like a
trim). 11 of the 14 failed on 1.9.0, each for the reason its name states; the 3 controls passed on
both. Full suite: 279 tests, 0 failed, 2 skipped (both pre-existing).
