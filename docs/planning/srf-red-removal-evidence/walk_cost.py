"""Time three forms of the per-shard add walk over every shard of a ledger in a repo (the dropped newest-add walk fix).
Usage: python3 walk_cost.py <repo> <stem>  (stem: HANDOFFS or CHANGELOG)"""
import subprocess, sys, time
from pathlib import Path

repo, stem = Path(sys.argv[1]), sys.argv[2]
shards = sorted((repo / "docs" / "archive").glob(stem + "-*.md"))
forms = {
    "newest (-1), today": ["log", "--diff-filter=A", "-1", "--format=%H"],
    "all adds": ["-c", "log.follow=false", "log", "--diff-filter=A", "--format=%H"],
    "all adds, topo": ["-c", "log.follow=false", "log", "--topo-order", "--diff-filter=A", "--format=%H"],
}
multi = 0
for name, args in forms.items():
    t = time.time()
    n_multi = 0
    for s in shards:
        rel = s.relative_to(repo).as_posix()
        a = args[:]
        if a[0] == "-c":
            cmd = ["git", "-C", str(repo)] + a + ["--", rel]
        else:
            cmd = ["git", "-C", str(repo)] + a + ["--", rel]
        out = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True).stdout.split()
        if len(out) > 1:
            n_multi += 1
    print("%-20s %3d shards  %6.2f s  shards with >1 add: %d" % (name, len(shards), time.time() - t, n_multi))
