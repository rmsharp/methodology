#!/usr/bin/env python3
"""A PROTOTYPE of the lazy design, patched into ONE scratch clone (argv[1]); never into the repository it lives in.

bin/status and bin/sync walk a file's history for every tracked file of every run, though both read it only when
the project's copy exists and differs from the canonical one (file_status; classify_target). The prototype starts a
file's walk at its first read. Nothing else changes: same walks, same flags, same functions, same output.
Every replacement must match exactly once or nothing is written.
"""
import sys
from pathlib import Path

STATUS = [
    ('def local_history(methodology_root: Path, src: str) -> dict:\n',
     'class LazyHistory:\n'
     '    """The two walks of one source file, started when file_status first reads one."""\n'
     '    def __init__(self, methodology_root: Path, src: str):\n'
     '        self._root, self._src, self._walks = methodology_root, src, None\n'
     '\n'
     '    def get(self, walk: str, default=None):\n'
     '        if self._walks is None:\n'
     '            self._walks = local_history(self._root, self._src)\n'
     '        return self._walks.get(walk, default)\n'
     '\n'
     '\n'
     'def local_history(methodology_root: Path, src: str) -> dict:\n'),
    ('        history[src] = local_history(methodology_root, src)\n',
     '        history[src] = LazyHistory(methodology_root, src)\n'),
]
SYNC = [
    ('def local_history_blobs(methodology_root: Path, src: str) -> set:\n',
     'class LazyHistoryBlobs:\n'
     '    """The blob set of one source file, walked when classify_target first asks whether a blob is in it."""\n'
     '    def __init__(self, methodology_root: Path, src: str):\n'
     '        self._root, self._src, self._blobs = methodology_root, src, None\n'
     '\n'
     '    def __contains__(self, blob: str) -> bool:\n'
     '        if self._blobs is None:\n'
     '            self._blobs = local_history_blobs(self._root, self._src)\n'
     '        return blob in self._blobs\n'
     '\n'
     '\n'
     'def local_history_blobs(methodology_root: Path, src: str) -> set:\n'),
    ('classify_target(target, content, local_history_blobs(methodology_root, src))',
     'classify_target(target, content, LazyHistoryBlobs(methodology_root, src))'),
]

def main():
    root = Path(sys.argv[1]).resolve()
    here = Path(__file__).resolve().parents[3]
    if root == here or here in root.parents:
        sys.exit("refusing: that is the repository this script lives in")
    out = {}
    for rel, edits in (("bin/status", STATUS), ("bin/sync", SYNC)):
        text = (root / rel).read_text()
        for old, new in edits:
            if text.count(old) != 1:
                sys.exit(f"{rel}: anchor matched {text.count(old)} times, not once: {old[:60]!r}")
            text = text.replace(old, new)
        out[rel] = text
    for rel, text in out.items():
        (root / rel).write_text(text)
    print("patched", ", ".join(out))

main()
