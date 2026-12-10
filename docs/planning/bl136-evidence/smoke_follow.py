#!/usr/bin/env python3
"""BL-136 smoke on real history: past versions bin/sync stops accepting under log.follow=true, and what
bin/status and bin/sync --dry-run say about an unedited past SESSION_RUNNER.md that only a merge holds.

Usage: smoke_follow.py TOOLS_CHECKOUT SCRATCH_DIR      (TOOLS_CHECKOUT's own bin/ is run, on its own history)"""
import os, subprocess, sys
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path

root, scratch = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
scratch.mkdir(parents=True, exist_ok=True)
config = scratch / "gitconfig"
os.environ.update({"GIT_CONFIG_GLOBAL": str(config), "GIT_CONFIG_NOSYSTEM": "1"})
setting = lambda v: config.write_text(f"[log]\n\tfollow = {v}\n")
sys.path.insert(0, str(root / "bin"))
loader = SourceFileLoader("smoke_sync", str(root / "bin" / "sync"))
sync = module_from_spec(spec_from_loader(loader.name, loader)); loader.exec_module(sync)
rows = {src: dest for src, dest, disp in sync.DISTRIBUTION if disp == sync.TRACKED}
setting("false"); clean = {s: sync.local_history_blobs(root, s) for s in rows}
setting("true");  follow = {s: sync.local_history_blobs(root, s) for s in rows}
lost = sum(len(clean[s] - follow[s]) for s in rows); gained = sum(len(follow[s] - clean[s]) for s in rows)
print(f"{len(rows)} tracked sources, {sum(map(len, clean.values()))} versions with the setting off; "
      f"lost with it on: {lost} in {sum(1 for s in rows if clean[s] - follow[s])} files; gained: {gained}")
source = "starter-kit/SESSION_RUNNER.md"
blob = "1bdd92ed5694"   # the unedited past version the S474 measurement used
project = scratch / "old-copy"; project.mkdir(parents=True, exist_ok=True)
(project / rows[source]).write_bytes(subprocess.run(["git", "-C", str(root), "cat-file", "blob", blob],
                                                    capture_output=True, check=True).stdout)
for value in ("false", "true"):
    setting(value)
    for name, extra in (("status", []), ("sync", ["--dry-run"])):
        p = subprocess.run([sys.executable, "-B", str(root / "bin" / name), str(project), "--source=local", *extra],
                           capture_output=True, text=True)
        if name == "status":
            row = next(l for l in p.stdout.splitlines() if f" {rows[source]} " in l); said = " ".join(row.split()[3:])
        else:
            said = "refused as a local modification" if "local modifications" in p.stdout else "would update it"
        print(f"  log.follow={value:<5}  bin/{name:<6} exit {p.returncode}: {said}")
