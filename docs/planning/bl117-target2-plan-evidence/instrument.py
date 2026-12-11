#!/usr/bin/env python3
"""Count, for every run of bin/status and bin/sync, the history walks MADE and the walks NEEDED.

Patches the two tools of ONE scratch clone (argv[1], argv[2] = absolute log path). It refuses to touch the
repository it is run from. Every replacement must match exactly once or nothing is written.

  made    one line per source file per run, written where the tool starts that file's history walk
  needed  one line per (run, source file) whose history is READ: the project's file exists and is not equal
          to the canonical file, the condition under which classify_target (bin/sync) and file_status
          (bin/status) reach their history lookup. A lazy tool would walk exactly these.

Each line is  tool<TAB>kind<TAB>run<TAB>source ; `run` is pid.time_ns, so a reused pid is not one run.
"""
import sys
from pathlib import Path

HELPER = '''
def _walklog(tool, kind, src, _p=%r, _run=("%%d.%%d" %% (os.getpid(), __import__("time").time_ns()))):
    with open(_p, "a") as _f:
        _f.write("%%s\\t%%s\\t%%s\\t%%s\\n" %% (tool, kind, _run, src))

'''

PATCHES = {
    "bin/status": [
        ('REPO = "KJ5HST/methodology"\n', 'REPO = "KJ5HST/methodology"\n@@HELPER@@'),
        ('    blobs = {}\n    return {\n        "mainline"', '    _walklog("status", "made", src)\n    blobs = {}\n    return {\n        "mainline"'),
        ('            if disp == TRACKED:\n                shown, state = dest, file_status(',
         '            if disp == TRACKED:\n'
         '                if (project / dest).exists() and blob_sha((project / dest).read_bytes()) != canonical[src]:\n'
         '                    _walklog("status", "needed", src)\n'
         '                shown, state = dest, file_status('),
    ],
    "bin/sync": [
        ('def local_history_blobs(methodology_root: Path, src: str) -> set:\n',
         '@@HELPER@@def local_history_blobs(methodology_root: Path, src: str) -> set:\n'),
        ('    path = src\n    try:\n        log = subprocess.run(',
         '    _walklog("sync", "made", src)\n    path = src\n    try:\n        log = subprocess.run('),
        ('            cls = classify_target(target, content, local_history_blobs(methodology_root, src))',
         '            if target.exists() and target.read_bytes() != content:\n'
         '                _walklog("sync", "needed", src)\n'
         '            cls = classify_target(target, content, local_history_blobs(methodology_root, src))'),
    ],
}

def main():
    root, log = Path(sys.argv[1]).resolve(), sys.argv[2]
    here = Path(__file__).resolve().parents[3]
    if root == here or here in root.parents:
        sys.exit("refusing: that is the repository this script lives in")
    helper = HELPER % log
    out = {}
    for rel, edits in PATCHES.items():
        text = (root / rel).read_text()
        for old, new in edits:
            if text.count(old) != 1:
                sys.exit(f"{rel}: anchor matched {text.count(old)} times, not once: {old[:60]!r}")
            text = text.replace(old, new.replace("@@HELPER@@", helper))
        out[rel] = text
    for rel, text in out.items():
        (root / rel).write_text(text)
    print("patched", ", ".join(out))

main()
