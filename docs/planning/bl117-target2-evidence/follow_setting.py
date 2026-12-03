#!/usr/bin/env python3
"""BL-117 side finding: under the git setting `log.follow=true` (git applies it only to a log of ONE path) the
tools' per-file walks list fewer commits, and bin/sync refuses an unedited past version as a local
modification. The setting is given in a global config file of its own; no user setting is read or changed.

Usage: python3 follow_setting.py SCRATCH_DIR        reads this checkout; clones upstream main into SCRATCH_DIR

Also tried: whether `git -c log.follow=false` on the walk, a repair that needs no batching, restores the answer.
"""
import os
import subprocess
import sys
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path

import walks as W

UPSTREAM_MAIN = "d50ce290"


def tool(root, name):
    """root's own bin/<name>, with root's own helper modules (its file list), not ones already imported."""
    helpers = ("_manifest", "_manifest_reader", "_seed_paths")
    held = {k: sys.modules.pop(k) for k in helpers if k in sys.modules}
    sys.path.insert(0, str(root / "bin"))
    loader = SourceFileLoader(f"follow_{root.name}_{name}", str(root / "bin" / name))
    module = module_from_spec(spec_from_loader(loader.name, loader))
    loader.exec_module(module)
    sys.path.remove(str(root / "bin"))
    for k in helpers:
        sys.modules.pop(k, None)
    sys.modules.update(held)
    return module


def setting(config, value):
    config.write_text(f"[log]\n\tfollow = {value}\n")


def accepted(sync, root, sources):
    return {s: sync.local_history_blobs(root, s) for s in sources}


def repaired(root, source):
    """bin/sync's own walk with log.follow switched off on the command line."""
    log = subprocess.run(["git", "-c", "log.follow=false", "-C", str(root), "log", "--full-history", "--format=%H",
                          "--", source], capture_output=True, text=True, check=True).stdout.split()
    return set(log)


def judge(label, root, scratch, config):
    sync = tool(root, "sync")
    rows = {src: dest for src, dest, disp in sync.DISTRIBUTION if disp == sync.TRACKED}
    setting(config, "false")
    clean = accepted(sync, root, rows)
    commits = {s: repaired(root, s) for s in rows}
    setting(config, "true")
    follow = accepted(sync, root, rows)
    lost = {s: clean[s] - follow[s] for s in rows}
    print(f"{label}: {len(rows)} tracked sources; past versions bin/sync stops accepting under log.follow=true: "
          f"{sum(map(len, lost.values()))}, in {sum(1 for v in lost.values() if v)} files "
          f"(gained: {sum(len(follow[s] - clean[s]) for s in rows)})")
    for s in rows:
        if lost[s]:
            print(f"    {s:<44} {len(clean[s]):>3} -> {len(follow[s]):>3}")
    same = sum(1 for s in rows if repaired(root, s) == commits[s])
    print(f"  with `-c log.follow=false` on the walk, under the setting: the commit list is the clean one for "
          f"{same} of {len(rows)} sources")
    source = "starter-kit/SESSION_RUNNER.md"
    blob = sorted(lost[source])[0]
    project = scratch / f"old-copy-{root.name}"
    project.mkdir(parents=True, exist_ok=True)
    (project / rows[source]).write_bytes(
        subprocess.run(["git", "-C", str(root), "cat-file", "blob", blob], capture_output=True, check=True).stdout)
    print(f"  a project holding an unedited past {source} (blob {blob[:12]}):")
    for value in ("false", "true"):
        setting(config, value)
        for name, extra in (("status", []), ("sync", ["--dry-run"])):
            p = subprocess.run([sys.executable, "-B", str(root / "bin" / name), str(project), "--source=local", *extra],
                               capture_output=True, text=True)
            if name == "status":
                row = next(line for line in p.stdout.splitlines() if f" {rows[source]} " in line)
                said = " ".join(row.split()[3:])
            else:
                said = "refused as a local modification" if "local modifications" in p.stdout else "would update it"
            print(f"    log.follow={value:<5}  bin/{name:<6} exit {p.returncode}: {said}")


def main():
    scratch = Path(sys.argv[1]).resolve()
    scratch.mkdir(parents=True, exist_ok=True)
    config = scratch / "gitconfig"
    setting(config, "false")
    os.environ.update({"GIT_CONFIG_GLOBAL": str(config), "GIT_CONFIG_NOSYSTEM": "1"})
    print(subprocess.run(["git", "--version"], capture_output=True, text=True).stdout.strip())
    judge("this fork", W.REPO, scratch, config)
    upstream = scratch / "upstream-main"
    if not upstream.exists():
        subprocess.run(["git", "clone", "--quiet", "--no-local", str(W.REPO), str(upstream)], check=True)
        subprocess.run(["git", "-C", str(upstream), "checkout", "--quiet", UPSTREAM_MAIN], check=True)
    judge(f"upstream main {UPSTREAM_MAIN} (its own tools)", upstream, scratch, config)
    setting(config, "true")
    cand = W.batched(W.REPO, W.HERE_SOURCES)
    setting(config, "false")
    print(f"the batched walk, {len(W.HERE_SOURCES)} sources: the same answer with the setting on as off: "
          f"{cand == W.batched(W.REPO, W.HERE_SOURCES)}")


if __name__ == "__main__":
    main()
