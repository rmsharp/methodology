#!/usr/bin/env python3
"""piece7-newheads.py -- piece 7 (re-measure) of docs/planning/issue100-fixes-plan.md: the Batch B regions and the
byte headroom against EVERY head that can change them, including the four that plan-evidence.py does not read.

READ-ONLY in effect: it reads git objects, runs `git merge-file -p` on temporary copies and builds throwaway commits
(b-trial) in the object database, which are unreachable and which `git gc` removes; it touches no branch, no index
of the repository and no working tree. Standard library only. Fork only; not distributed. Written at S465. Run
from the repository root:

    python3 -I docs/planning/issue100-plan-evidence/piece7-newheads.py

It reuses plan-evidence.py's own region patterns and span arithmetic (`SITES`, `find_region`, `hunks_on_main_side`,
`touches`: the same one-line margin, so a hunk beside a region counts), so a row here is comparable with that
script's `[overlap-*]` lines. plan-evidence.py reads three heads (#99, #98, #96); this reads seven:

  PR99  origin/feat/methodology-directory                (pull request #99)
  PR98  origin/feat/trim-session-notes-ledger-issue93    (pull request #98, reworked at S458)
  PR96  origin/feat/close-out-report-tool                (pull request #96)
  P103  origin/fix/seed-context-budget-issue95           (pull request #103: the fix for upstream issue #95)
  P102  origin/issue100-batch-a                          (pull request #102: Batch A)
  PC11  issue100-piece11                                 (built at S461, local only)
  PC3   issue100-piece3                                  (built at S463, local only)

Sections: [heads] the refs and what each changes among Batch B's files; [b-overlap-*] each Batch B region against
each head, by span arithmetic; [b-trial-*] the same, asked of `git merge-tree` with the widest edit a piece could
make in the region; [b-tests-sh] the spans each head changes in bin/tests.sh (piece 9 adds fixture tests there; §1 of the
plan names no region for them); [b-size-*] the runner's and SAFEGUARDS.md's size and byte ceiling at every ref;
[b-merged-*] the same two files three-way merged onto upstream/main in the order the plan composes them, with the
headroom left.
Exit 0 always: it prints tables for a human to read; it is not a gate.
"""
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("plan_evidence", HERE / "plan-evidence.py")
pe = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(pe)

MAIN = pe.REFS["MAIN"]
HEADS = {  # label -> ref, in the order the table prints them
    "PR99": "origin/feat/methodology-directory",
    "PR98": "origin/feat/trim-session-notes-ledger-issue93",
    "PR96": "origin/feat/close-out-report-tool",
    "P103": "origin/fix/seed-context-budget-issue95",
    "P102": "origin/issue100-batch-a",
    "PC11": "issue100-piece11",
    "PC3": "issue100-piece3",
}
# Batch B's regions, by the id plan-evidence.py gives them, and the piece each belongs to.
BATCH_B = [
    ("f3-template-comment", "piece 8"),
    ("f3-bootstrap-step5", "piece 8"),
    ("f3-bootstrap-table", "piece 8"),
    ("f3-seed-name", "piece 8"),
    ("f3-runner-3c", "piece 8"),
    ("f6-status-seed", "piece 9"),
    ("f6-sync-ignore", "piece 9"),
    ("f2-bootstrap-step10", "piece 10 (a)"),
    ("f5-safeguards-hook", "piece 10 (b)"),
]
RUNNER = "starter-kit/SESSION_RUNNER.md"
SAFEGUARDS = "starter-kit/SAFEGUARDS.md"


def short(ref):
    rc, out = pe.git("rev-parse", "--short=8", ref)
    return out.strip() if rc == 0 else "ABSENT"


def spans_text(spans):
    return ",".join(f"{a}-{b}" for a, b in spans)


def ceiling(ref, path):
    """(ceiling bytes, tokens, bytes per token) the ref's .context-budget.json gives `path`, or None."""
    raw = pe.blob_bytes(ref, ".context-budget.json")
    if raw is None:
        return None
    cfg = json.loads(raw)
    for f in cfg.get("files", []):
        if f.get("path") == path and "max_tokens" in f:
            bpt = f.get("bytes_per_token", cfg.get("bytes_per_token"))
            return round(f["max_tokens"] * bpt), f["max_tokens"], bpt
    return None


def merge_in_order(path, refs):
    """Three-way merge `path` onto MAIN's copy, one ref after another (git merge-file -p, temporary files).
    Returns [(label, conflicts, size)] and the final text's size; a conflict keeps the markers in the text."""
    base = pe.blob_bytes(MAIN, path)
    cur = base
    steps = []
    with tempfile.TemporaryDirectory(prefix="piece7-merge-") as tmp:
        tdir = Path(tmp)
        (tdir / "base").write_bytes(base)
        for label, ref in refs:
            other = pe.blob_bytes(ref, path)
            if other is None:
                steps.append((label, None, len(cur)))
                continue
            (tdir / "cur").write_bytes(cur)
            (tdir / "other").write_bytes(other)
            r = subprocess.run(["git", "merge-file", "-p", str(tdir / "cur"), str(tdir / "base"), str(tdir / "other")],
                               capture_output=True)
            cur = r.stdout
            steps.append((label, r.returncode, len(cur)))
    return steps, len(cur)


EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"


def widest_edit_commit(path, region):
    """An unreachable commit on MAIN whose copy of `path` has EVERY line of `region` changed: the widest edit a
    piece could make there. Built with plumbing and a temporary index, so no working tree or branch is touched."""
    mode = pe.git("ls-tree", MAIN, "--", path)[1].split()[0]
    lines = pe.blob_bytes(MAIN, path).decode("utf-8").split("\n")
    for i in range(region[0] - 1, region[1]):
        lines[i] += " [p7]"
    env = dict(os.environ, GIT_AUTHOR_NAME="piece7 trial", GIT_AUTHOR_EMAIL="trial@example.invalid",
               GIT_COMMITTER_NAME="piece7 trial", GIT_COMMITTER_EMAIL="trial@example.invalid")
    sha = subprocess.run(["git", "hash-object", "-w", "--stdin"], input="\n".join(lines).encode("utf-8"),
                         capture_output=True, env=env).stdout.decode().strip()
    with tempfile.TemporaryDirectory(prefix="piece7-index-") as tmp:
        env["GIT_INDEX_FILE"] = str(Path(tmp) / "index")
        subprocess.run(["git", "read-tree", MAIN], env=env, check=True)
        subprocess.run(["git", "update-index", "--add", "--cacheinfo", f"{mode},{sha},{path}"], env=env, check=True)
        tree = subprocess.run(["git", "write-tree"], capture_output=True, env=env, check=True).stdout.decode().strip()
    return subprocess.run(["git", "commit-tree", tree, "-p", MAIN, "-m", "piece 7 trial"], capture_output=True,
                          env=env, check=True).stdout.decode().strip()


def conflict_regions(ours, theirs, path):
    """Conflict regions `path` has in git merge-tree's merge of the two commits (attributes off: GitHub's view)."""
    r = subprocess.run(["git", f"--attr-source={EMPTY_TREE}", "merge-tree", "--write-tree", "--name-only", ours, theirs],
                       capture_output=True, text=True)
    if r.returncode not in (0, 1):
        return "ERR"
    out = r.stdout.splitlines()
    if r.returncode == 0 or path not in out[1:]:
        return 0
    return pe.git("show", f"{out[0]}:{path}")[1].count("<<<<<<<")


def main():
    print("# heads: the refs this script reads, and which Batch B files each changes (git diff --name-only upstream/main...ref)")
    print(f"[head-MAIN] {MAIN} = {short(MAIN)}")
    batch_b_files = sorted({s[1] for s in pe.SITES if s[0] in dict(BATCH_B)})
    for label, ref in HEADS.items():
        rc, out = pe.git("diff", "--name-only", f"{MAIN}...{ref}")
        changed = set(out.split())
        hit = [f for f in batch_b_files if f in changed]
        print(f"[head-{label}] {ref} = {short(ref)}; {len(changed)} files; Batch B files it changes: {', '.join(hit) or 'none'}")

    print("\n# b-overlap: does each head change lines in or beside each Batch B region on upstream/main (margin of one line, as plan-evidence.py)")
    sites = {s[0]: s for s in pe.SITES}
    for sid, piece in BATCH_B:
        _, path, start, end, nlines = sites[sid]
        region = pe.find_region(pe.blob(MAIN, path), start, end, nlines)
        cells = []
        for label, ref in HEADS.items():
            t = pe.touches(region, pe.hunks_on_main_side(ref, path)) if region else []
            cells.append(f"{label} " + (f"YES {spans_text(t)}" if t else "no"))
        span = f"{region[0]}-{region[1]}" if region else "ABSENT"
        print(f"[b-overlap-{sid}] ({piece}) {path} region MAIN {span}: " + "; ".join(cells))

    print("\n# b-trial: the same question asked of git itself. For each region, a throwaway commit on upstream/main that changes"
          "\n# EVERY line of it, merged with each head by `git merge-tree` (attributes off); the cell is the conflict regions"
          "\n# the file has. The b-overlap cell and this one should agree: YES gives 1 or more, no gives 0.")
    for sid, piece in BATCH_B:
        _, path, start, end, nlines = sites[sid]
        region = pe.find_region(pe.blob(MAIN, path), start, end, nlines)
        commit = widest_edit_commit(path, region)
        cells = [f"{label} {conflict_regions(commit, ref, path)}" for label, ref in HEADS.items()]
        print(f"[b-trial-{sid}] ({piece}) {path} lines {region[0]}-{region[1]} all changed: " + "; ".join(cells))

    print("\n# b-tests-sh: the spans each head changes in bin/tests.sh on upstream/main's side (piece 9's fixture tests go in this file)")
    n_main = len(pe.blob(MAIN, "bin/tests.sh") or [])
    print(f"[b-tests-sh-MAIN] {n_main} lines")
    for label, ref in HEADS.items():
        spans = pe.hunks_on_main_side(ref, "bin/tests.sh")
        print(f"[b-tests-sh-{label}] " + (spans_text(spans) if spans else "no change"))

    print("\n# b-size: the runner and SAFEGUARDS.md at every ref, against the ceiling THAT ref's .context-budget.json gives it")
    for label, ref in [("MAIN", MAIN)] + list(HEADS.items()):
        parts = []
        for path in (RUNNER, SAFEGUARDS):
            data = pe.blob_bytes(ref, path)
            size = None if data is None else len(data)
            c = ceiling(ref, path)
            if size is None or c is None:
                parts.append(f"{path.split('/')[-1]}: {size} B, no ceiling at this ref")
            else:
                parts.append(f"{path.split('/')[-1]}: {size} B of {c[0]} B ({c[1]} tok @ {c[2]}), headroom {c[0] - size} B")
        print(f"[b-size-{label}] " + "; ".join(parts))

    print("\n# b-merged: the two files three-way merged onto upstream/main in the order the plan composes them")
    order = [("#102", HEADS["P102"]), ("#99", HEADS["PR99"]), ("piece 11", HEADS["PC11"]), ("piece 3", HEADS["PC3"])]
    for path, name in ((RUNNER, "runner"), (SAFEGUARDS, "safeguards")):
        steps, final = merge_in_order(path, order)
        trail = "; ".join(f"+{lab} conflicts={rc} size {sz}" for lab, rc, sz in steps)
        print(f"[b-merged-{name}] from {len(pe.blob_bytes(MAIN, path))} B: {trail}")
        for ceil_ref in (MAIN, HEADS["PR99"]):
            c = ceiling(ceil_ref, path)
            if c:
                print(f"[b-merged-{name}-headroom] final {final} B; ceiling at {short(ceil_ref)} {c[0]} B: headroom {c[0] - final} B")
    # SAFEGUARDS.md is also changed by #96: merge it last, after the others, to see the pair
    steps, final = merge_in_order(SAFEGUARDS, order + [("#96", HEADS["PR96"])])
    trail = "; ".join(f"+{lab} conflicts={rc} size {sz}" for lab, rc, sz in steps)
    print(f"[b-merged-safeguards-with-96] {trail}")
    for ceil_ref in (MAIN, HEADS["PR99"]):
        c = ceiling(ceil_ref, SAFEGUARDS)
        if c:
            print(f"[b-merged-safeguards-with-96-headroom] final {final} B; ceiling at {short(ceil_ref)} {c[0]} B: headroom {c[0] - final} B")
    return 0


if __name__ == "__main__":
    sys.exit(main())
