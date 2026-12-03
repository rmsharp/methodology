#!/usr/bin/env python3
"""BL-117 target 2: what the two tools would answer, and cost, with the batched walk inside them. The patch
goes into a scratch clone only; this repository's bin/status and bin/sync are not changed.

Usage: python3 prototype.py build SCRATCH_DIR          clone twice: SCRATCH_DIR/orig and SCRATCH_DIR/proto (patched)
       python3 prototype.py verdicts SCRATCH_DIR       both over the twelve adopter projects, read-only
       python3 prototype.py timing SCRATCH_DIR         wall time of one bin/status and one bin/sync --dry-run,
                                                       without and then with a commit-graph file in both clones

The prototype is the smallest patch that answers the question, not a proposed change: it keeps each tool's
function and signature and fills them from one cached walk.
"""
import inspect
import os
import re
import statistics
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

import walks as W

ADOPTERS = ["model_project_constructor", "feedback-loop-comparison", "nprcgenekeepr", "mts-system",
            "vscode_quarto_ext", "Philippians", "airqino", "chat_verification", "church_growth",
            "dalia_martinez_funeral", "claude_work", "wsfct"]
TRACKED_NOW = "[s for s, _d, disp in DISTRIBUTION if disp == TRACKED]"
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def module_text():
    head = ('"""BL-117 prototype (scratch clone only): the histories of all tracked sources from one walk each."""\n'
            "import subprocess\n\n"
            f"COMMON = {W.COMMON!r}\nFULL = {W.FULL!r}\nMAINLINE = {W.MAINLINE!r}\n\n\n")
    tail = '''

_CACHE = {}


def _cached(root, mode, sources):
    key = (str(root), mode, tuple(sources))
    if key not in _CACHE:
        try:
            _CACHE[key] = walk(root, mode, sources)
        except (FileNotFoundError, subprocess.CalledProcessError):
            _CACHE[key] = {s: [] for s in sources}
    return _CACHE[key]


def status(root, src, sources):
    return {"mainline": _cached(root, MAINLINE, sources)[src], "full": _cached(root, FULL, sources)[src]}


def sync(root, src, sources):
    return {blob for _commit, blob in _cached(root, FULL, sources)[src]}
'''
    return head + inspect.getsource(W.parse) + "\n\n" + inspect.getsource(W.walk) + tail


def replace_body(path, signature, next_def, body):
    """Replace what follows a function's docstring, up to the next top-level def, with `body`."""
    text = path.read_text()
    start = text.index(signature)
    end = text.index(next_def, start)
    function = text[start:end]
    doc_end = function.index('"""', function.index('"""') + 3) + 3
    text = text[:start] + function[:doc_end] + "\n" + body + "\n\n\n" + text[end:]
    marker = "from _manifest_reader import ManifestError, read_manifest, read_new_layout  # noqa: E402"
    assert text.count(marker) == 1, f"{path}: import line not found once"
    # Inside the tool, not in a new file: tests copy bin/status and bin/sync, with the helpers they know of, into
    # throwaway checkouts, and the first build of this prototype failed 39 of tests.sh's assertions that way.
    embedded = ("import types as _types  # noqa: E402\n"
                '_batched_walk = _types.ModuleType("_batched_walk")\n'
                f'exec(compile({module_text()!r}, "_batched_walk", "exec"), _batched_walk.__dict__)')
    path.write_text(text.replace(marker, marker + "\n" + embedded))


def build(scratch):
    """Clone orig and proto at one commit (an existing orig is kept, and proto is set to its commit), patch proto."""
    scratch.mkdir(parents=True, exist_ok=True)
    for name in ("orig", "proto"):
        if name == "proto" or not (scratch / name).exists():
            subprocess.run(["git", "clone", "--quiet", "--no-local", str(W.REPO), str(scratch / name)], check=True)
    proto = scratch / "proto"
    base = subprocess.run(["git", "-C", str(scratch / "orig"), "rev-parse", "HEAD"], capture_output=True,
                          text=True, check=True).stdout.strip()
    subprocess.run(["git", "-C", str(proto), "reset", "--quiet", "--hard", base], check=True)
    replace_body(proto / "bin" / "status", "def local_history(", "def versions_behind(",
                 f"    return _batched_walk.status(methodology_root, src, {TRACKED_NOW})")
    replace_body(proto / "bin" / "sync", "def local_history_blobs(", "def source_url(",
                 f"    return _batched_walk.sync(methodology_root, src, {TRACKED_NOW})")
    for args in (["add", "bin/status", "bin/sync"],
                 ["-c", "core.hooksPath=/dev/null", "commit", "--quiet", "-m", "scratch: batched walk prototype"]):
        subprocess.run(["git", "-C", str(proto), *args], check=True)
    subprocess.run(["git", "-C", str(scratch / "orig"), "config", "core.hooksPath", ".githooks"], check=True)
    subprocess.run(["git", "-C", str(proto), "config", "core.hooksPath", ".githooks"], check=True)
    print(subprocess.run(["git", "-C", str(proto), "show", "--stat", "--format=%h %s"], capture_output=True,
                         text=True).stdout)


def run(clone, tool, *args):
    t = time.monotonic()
    p = subprocess.run([sys.executable, "-B", str(clone / "bin" / tool), *args], capture_output=True, text=True)
    seconds = time.monotonic() - t
    out = ANSI.sub("", p.stdout + p.stderr).replace(str(clone), "<clone>")
    out = re.sub(r"(?m)^(  version: ).*$", r"\1<version>", out)      # proto holds one more commit
    return p.returncode, out, seconds


def verdicts(scratch):
    orig, proto = scratch / "orig", scratch / "proto"
    projects = [Path.home() / "Development" / n for n in ADOPTERS]
    present = [p for p in projects if p.is_dir()]
    print(f"adopter projects present: {len(present)} of {len(ADOPTERS)}")
    a, b = (run(c, "status", *map(str, present), "--source=local") for c in (orig, proto))
    states = Counter()
    for row in a[1].splitlines():
        m = re.search(r"\s(tracked|seed)\s+(.*\S)\s*$", row)
        if m:
            states[f"{m.group(1)}: {re.sub(r'^[0-9]+ versions? behind', 'N versions behind', m.group(2))}"] += 1
    behind = sorted({int(n) for n in re.findall(r"(\d+) versions? behind", a[1])})
    print(f"bin/status over all of them: exit {a[0]} and {b[0]}; output identical: {a[1] == b[1]} "
          f"({len(a[1].splitlines())} lines)")
    for key, n in sorted(states.items()):
        print(f"    {key:<40} {n:>4}")
    print(f"    distinct 'versions behind' counts printed: {len(behind)} (from {min(behind, default=0)} "
          f"to {max(behind, default=0)})")
    same = blocked = 0
    codes = Counter()
    for project in present:
        a, b = (run(c, "sync", str(project), "--dry-run", "--source=local") for c in (orig, proto))
        same += (a[0], a[1]) == (b[0], b[1])
        codes[a[0]] += 1
        blocked += "ERROR" in a[1]
    print(f"bin/sync --dry-run, one project at a time: identical output and exit code for {same} of "
          f"{len(present)}; exit codes {dict(codes)}; runs that refuse a locally modified file: {blocked}")


def timing(scratch, runs=7):
    orig, proto = scratch / "orig", scratch / "proto"
    empty = scratch / "empty-project"
    empty.mkdir(exist_ok=True)
    print(f"load average at start: {os.getloadavg()[0]:.1f}; median of {runs} runs, seconds (min to max)")
    for graph in (False, True):
        for clone in (orig, proto):
            path = clone / ".git/objects/info/commit-graph"
            path.unlink(missing_ok=True)
            if graph:
                subprocess.run(["git", "-C", str(clone), "commit-graph", "write", "--reachable"], check=True,
                               capture_output=True)
        print(f"  {'with' if graph else 'without'} a commit-graph file:")
        for tool, args in (("status", [str(empty), "--source=local"]),
                           ("sync", [str(empty), "--dry-run", "--source=local"])):
            results = {orig: [], proto: []}
            for _ in range(runs):                       # alternated, so a swing in load falls on both
                for clone in (orig, proto):
                    results[clone].append(run(clone, tool, *args))
            medians = []
            for clone in (orig, proto):
                assert len({(r[0], r[1]) for r in results[clone]}) == 1
                seconds = [r[2] for r in results[clone]]
                medians.append(statistics.median(seconds))
                print(f"    bin/{tool:<7}{clone.name:<6} {medians[-1]:6.3f}  ({min(seconds):.3f} to "
                      f"{max(seconds):.3f})  exit {results[clone][0][0]}")
            print(f"    bin/{tool:<7}saved  {medians[0] - medians[1]:6.3f} s a run")
    print(f"load average at end: {os.getloadavg()[0]:.1f}")


if __name__ == "__main__":
    {"build": build, "verdicts": verdicts, "timing": timing}[sys.argv[1]](Path(sys.argv[2]).resolve())
