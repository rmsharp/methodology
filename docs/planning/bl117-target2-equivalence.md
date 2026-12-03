# BL-117 target 2: does one batched history walk give `bin/status` and `bin/sync` the same answer?

**Measured at S474, 2026-12-03. Neither tool was changed. Fork only; nothing was sent to `KJ5HST/methodology`.**
BL-117 is the backlog row for the fork's performance work. Its target 2
([`bl117-performance-profile.md`](bl117-performance-profile.md), section 4) is: replace the one `git log` walk per
file that `bin/status` and `bin/sync` make with one walk over all the files at once. This is the measurement that
profile asked for first. The scripts and their saved outputs are in [`bl117-target2-evidence/`](bl117-target2-evidence/).

## 1. The answer

**Yes, if the batched walk carries flags that the per-file walks do not need, and it saves about 8 minutes of a gate
run** (measured on the three gates where the walks cost the most, with a prototype patched into a scratch clone). One
`git log` per walk form over all the tracked paths gave the same per-file histories as the tools' own functions: the
same commits, the same file version (blob) at each, in the same order.

```
git log <walk> --root --no-renames --no-show-signature --raw --no-abbrev -z --format=%x01%H -- <all the paths>

  <walk> for bin/status "full" and for bin/sync:   --full-history --diff-merges=separate
  <walk> for bin/status "mainline":                --first-parent --diff-merges=first-parent
```

What each flag that matters does, shown by leaving it out:

| left out or changed | what goes wrong | shown in |
|---|---|---|
| `--diff-merges=separate` on the full walk | git names no files for a merge, so every merge drops out: 38 of 93 (file, walk) results differ on this fork, 5,972 of 6,000 generated histories | `history-output-git-2.56.0.txt`, `fuzz-output-git-2.56.0.txt` |
| `separate` replaced by `first-parent` on the full walk | merges that differ only from a later parent are missed: 25 of 93; 5,739 of 6,000 | same |
| diffs for merges on the mainline walk | 29 of 93; 5,658 of 6,000 | same |
| git's default date order (here the control adds `--topo-order`) | the commit order moves, and `bin/status` counts "versions behind" from it: 17 of 93; 5,422 of 6,000 | same |
| `--root` | under the user setting `log.showRoot=false`, 33 results differ | `history-output-git-2.56.0.txt`, section 7 |
| `--no-show-signature` | under `log.showSignature=true`, 52 results differ (42 of the signed commits are on this history) | `settings-controls-output.txt` |

`--no-renames` only keeps one path per output line: leaving it out changed no result, because the tools drop a
commit that holds no file at the path.

## 2. What was compared

The reference is the tools' own code: `local_history` imported from `bin/status` and `local_history_blobs` imported
from `bin/sync`. "Same" means the two ordered lists of (commit, blob) are equal and the blob set equals
`bin/sync`'s. The walk calls in upstream `main` and in the heads of the six open pull requests are the same two
`git log` forms as here, so one answer covers them.

| what was walked | result |
|---|---|
| 8 tips (this fork's `main`, upstream `main` `d50ce290`, the heads of #96, #98, #99, #102, #103, #104), the 31 files any of their manifests distributes | 0 differences |
| each of the 114 merge commits on any ref, used as the tip | 0 differences in 61,033 (commit, blob) pairs |
| every path any commit ever touched (1,871), at this fork's `main` and upstream `main` | 0 differences in 22,263 and 2,608 pairs |
| with a commit-graph file, without and with changed-path filters | 0 differences |
| shallow clones of depth 1, 40 and 400 | 0 differences |
| nine user git settings, one at a time | 0 differences, except `log.follow=true` (section 4) |
| 6,000 generated histories, git 2.56.0 (60,477 merges, 3,976 of three parents, extra roots, deletions, moves, mode changes, symlinks, submodule entries, a file turned into a directory, tied and backwards dates) | 0 histories differ, 214,637 pairs |
| 2,000 more generated histories, Apple git 2.54.0 | 0 histories differ |
| the same real history with Apple git 2.54.0 (all of the above except the 1,871-path row) | 0 differences, except `log.follow=true`, with the same figures |
| a partial clone holding no file contents (`--filter=blob:none`) | 0 differences; the batched walk fetched 0 blobs, the tools' own walks 554 |
| a prototype of the change, committed only in a scratch clone, run over the 12 adopter projects (read-only) | `bin/status` output identical (388 lines, 137 "N versions behind" rows with 14 different counts); `bin/sync --dry-run` identical output and exit code for 12 of 12 |

## 3. What it saves

**One run of each tool**, against an empty project; each figure is the median of 7 runs alternated between a clone of
this fork and the same clone with the prototype. Three such passes, two of them on the rebuilt prototype (section 5,
point 3); the range is over the passes (`timing-output.txt`):

| | per-file walks | batched walk |
|---|---|---|
| `bin/status` | 2.44 to 2.48 s | 0.13 to 0.18 s |
| `bin/sync --dry-run` | 1.34 to 1.38 s | 0.11 to 0.15 s |
| `bin/status`, with a commit-graph file | 1.40 to 1.46 s | 0.13 to 0.14 s |
| `bin/sync --dry-run`, with a commit-graph file | 0.76 to 0.78 s | 0.10 to 0.11 s |

A commit-graph file takes about 40% off the per-file runs and at most 0.05 s off the batched ones, so the two
savings overlap and do not add up.

**The three gates where the walks cost the most**, one run per clone, a commit-graph file in both (`suite-timings-output.txt`):

| gate | per-file walks | batched walk | passes both ways |
|---|---|---|---|
| the sync layout suite | 64.6 s | 17.7 s | 101 tests |
| the migration suite | 509.6 s | 176.7 s | 280 tests |
| `bash bin/tests.sh` | 599.1 s | 496.4 s | 703 assertions, 0 failed |
| together | 1,173 s | 691 s | |

**That saves 482 s, about 8 minutes, on top of the commit-graph step.** This session's full gate run with that step,
the tools unchanged, passed 27 of 27 in 24 min 49 s (`gate-run-output.txt`). By arithmetic, not measured: with the
batched walk it would take about 17 minutes, if the other gates do not move. One pass of each suite per side, with
the load between 5 and 11, so read each time as good to about a tenth.

## 4. A defect found on the way: `log.follow=true` makes `bin/sync` refuse unedited files

`log.follow=true` is a git user setting that makes `git log` follow renames when it is given **one** path. The tools
give it one path at a time. Under the setting their full walk lists **no merge commit at all** (416 of 416
(commit, file) merge entries lost over the 24 tracked sources, none gained; the mainline walk is unchanged). A file
version that exists only as the result of a merge then counts as nobody's:

| | past versions `bin/sync` stops accepting | an unedited past `SESSION_RUNNER.md` that exists only that way |
|---|---|---|
| this fork's tools | 34, in 7 files | `bin/status`: "3 versions behind"; `bin/sync`: refused as a local modification, exit 2 |
| upstream `main` `d50ce290`, its own tools | 10, in 6 files | `bin/status`: "locally modified"; `bin/sync`: refused as a local modification, exit 2 |

With the setting off, `bin/sync` would update the same file. With `git -c log.follow=false` on it, `bin/sync`'s walk
gives the clean commit list for every source (24 of 24 here, 23 of 23 upstream). The batched walk of section 1
gave the same answer with the setting on as off, over all the files and over `SESSION_RUNNER.md` alone (104 commits
both ways; `settings-controls-output.txt`); carrying the same `-c` keeps that from resting on git's behaviour.
Reproduction: `follow_setting.py`, `follow-setting-output.txt`. **Not fixed** (backlog item BL-136). I did not look
for the setting on any adopter's machine other than this one, where it is not set.

## 5. What a change would have to do

1. Carry the flags in section 1, and `-c log.follow=false` on any walk of the files.
2. Keep only entries whose mode is a file or symlink at exactly the asked path (`parse` in `walks.py`).
3. **Put the code where the test fixtures will carry it.** `bin/tests.sh` builds throwaway checkouts by copying
   `bin/status` and `bin/sync` with a known set of helpers. The first build of the prototype put the walk in a new
   file, and 39 assertions failed with `ModuleNotFoundError`; the rebuilt one keeps it inside the two tools.
4. **Say so when the walk fails.** Both tools now swallow a failed `git` call and return an empty history for one
   file. A batched walk that fails empties every file's history at once, and every outdated file would then read as
   locally modified.
5. **Mind the git version.** `--diff-merges` is announced in git's
   [2.31.0 release notes](https://raw.githubusercontent.com/git/git/master/Documentation/RelNotes/2.31.0.adoc);
   today's per-file walks need nothing that new. Nothing older than 2.54.0 was run here, so an older git should be
   assumed to refuse the flag until someone shows otherwise.
6. Build the list of paths from the manifest actually in use: `bin/status` replaces its list with the source
   checkout's own.

## 6. Limits

- This is measured agreement on the histories listed, not a proof for every possible history. Not generated: merges
  of more than three parents, replace refs, grafts, SHA-256 repositories.
- Two gits (Homebrew 2.56.0, Apple 2.54.0), both on one macOS machine. Not run: a source checkout nested inside
  another repository.
- The prototype answers the question; it is not a design. It keeps each function's signature and has the silent
  failure of point 4.

## 7. Recommendation

The equivalence holds and the saving is large, so a change to the two tools is worth planning. Two separate things
follow from this session, and each is the operator's decision:

- **the `log.follow` defect** is small, affects users of upstream today, and can be fixed alone (one `-c` on each
  walk) or inside the batched-walk change, which rewrites the same lines;
- **the batched walk** changes two distributed tools, so it reaches anyone only through an upstream pull request,
  which needs the operator's go-ahead.
