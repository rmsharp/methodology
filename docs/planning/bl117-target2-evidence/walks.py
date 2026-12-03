"""BL-117 target 2: a batched form of the history walks `bin/status` and `bin/sync` run, and the comparison
against the tools' own functions. Shared by the other scripts here; changes nothing in any repository it reads.

The reference is not a re-implementation: `local_history` is imported from this checkout's bin/status and
`local_history_blobs` from its bin/sync, and both are pointed at the repository under test (they read its HEAD).

The candidate replaces, for N sources, 2N `git log` walks and about N `git cat-file` calls (bin/status) with
two walks. `git log --raw` names the blob a commit holds at each path it lists, so no second lookup is needed.
Each flag below is needed; BROKEN holds the forms that leave one out.
"""
import os
import subprocess
import sys
import tempfile
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path

sys.dont_write_bytecode = True   # loading the tools must leave no __pycache__ in bin/
REPO = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "bin"))
from _manifest import DISTRIBUTION, TRACKED  # noqa: E402
from _manifest_reader import read_manifest  # noqa: E402


def _tool(name):
    loader = SourceFileLoader("bl117_" + name, str(REPO / "bin" / name))
    module = module_from_spec(spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    return module


STATUS, SYNC = _tool("status"), _tool("sync")

# --raw: each listed path with the blob the commit holds there.  --no-renames: one path per line.  (The
# old side of a rename holds no blob at that commit, and the tools drop such a commit too, so leaving rename
# detection on changes no result as long as the parser reads both paths.)  --root: a root commit has no diff
# under log.showRoot=false.  -z and %x01: no path is ever quoted, and a commit line cannot be taken for a path.
COMMON = ("--root", "--no-renames", "--no-show-signature", "--raw", "--no-abbrev", "-z", "--format=%x01%H")
# A --full-history walk lists a merge that differs from ANY parent in the path, but shows no names for a merge
# unless asked: `separate` gives one diff per parent, and their union is the per-file rule.
FULL = ("--full-history", "--diff-merges=separate")
MAINLINE = ("--first-parent", "--diff-merges=first-parent")


def parse(output, sources):
    """{source: [(commit, blob)]}, newest first, one pair per commit that holds a blob at that exact path."""
    wanted = set(sources)
    found = {s: [] for s in sources}
    tokens = iter(output.split("\0"))
    commit = None
    for token in tokens:
        token = token.lstrip("\n")
        if token.startswith("\x01"):
            commit = token[1:]
        elif token.startswith(":"):
            _old_mode, mode, _old, blob, status = token[1:].split(" ")
            path = next(tokens)
            if status[0] in "RC":        # reached only if --no-renames is left out: the line then names two paths
                path = next(tokens)
            # a blob: a file or a symlink. 000000 is a deletion, 160000 a submodule, both dropped by the tool too
            if path in wanted and (mode.startswith("100") or mode == "120000"):
                if not found[path] or found[path][-1][0] != commit:   # one commit, several per-parent diffs
                    found[path].append((commit, blob))
    return found


def walk(repo, mode, sources, common=COMMON):
    out = subprocess.run(["git", "-C", str(repo), "log", *mode, *common, "--", *sources],
                         capture_output=True, text=True, check=True).stdout
    return parse(out, sources)


def batched(repo, sources, full=FULL, mainline=MAINLINE, common=COMMON):
    """{source: {"mainline": [...], "full": [...]}}, the shape bin/status's local_history returns per source."""
    f = walk(repo, full, sources, common)
    m = walk(repo, mainline, sources, common)
    return {s: {"mainline": m[s], "full": f[s]} for s in sources}


# Forms that are expected to be WRONG: the positive controls. A comparison that passes one of them proves nothing.
BROKEN = {
    "full walk, no merge diffs": {"full": ("--full-history",)},
    "full walk, merges against first parent only": {"full": ("--full-history", "--diff-merges=first-parent")},
    "mainline, merge diffs off": {"mainline": ("--first-parent", "--diff-merges=off")},
    "full walk in topological order": {"full": FULL + ("--topo-order",)},
}


def reference(repo, sources):
    """The tools' own answer: ({source: {"mainline", "full"}}, {source: set of blobs bin/sync accepts})."""
    return ({s: STATUS.local_history(Path(repo), s) for s in sources},
            {s: SYNC.local_history_blobs(Path(repo), s) for s in sources})


def differences(ref, cand):
    """The (source, what) pairs where the candidate's answer is not the tools'. Lists are compared whole and in order."""
    histories, accepted = ref
    out = []
    for source, walks in histories.items():
        for name in ("mainline", "full"):
            if cand[source][name] != walks[name]:
                out.append((source, name))
        if {blob for _c, blob in cand[source]["full"]} != accepted[source]:
            out.append((source, "sync blob set"))
    return out


def sources_at(repo, rev):
    """Every distributed source named by the manifest at rev (empty if rev has no manifest)."""
    shown = subprocess.run(["git", "-C", str(repo), "show", f"{rev}:bin/_manifest.py"], capture_output=True)
    if shown.returncode:
        return []
    with tempfile.TemporaryDirectory() as d:
        path = Path(d) / "_manifest.py"
        path.write_bytes(shown.stdout)
        rows, _markers = read_manifest(path, ("tracked", "seed"))
    return [src for src, _dest, _disp in rows]


def hermetic():
    """Git reads no user or system configuration from here on (a test sets what it means to test)."""
    os.environ["GIT_CONFIG_GLOBAL"] = os.devnull
    os.environ["GIT_CONFIG_NOSYSTEM"] = "1"


HERE_SOURCES = [src for src, _dest, _disp in DISTRIBUTION]
TRACKED_SOURCES = [src for src, _dest, disp in DISTRIBUTION if disp == TRACKED]
