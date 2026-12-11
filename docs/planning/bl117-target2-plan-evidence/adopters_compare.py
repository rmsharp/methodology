#!/usr/bin/env python3
"""Do two checkouts of the tools give the same answer over the 12 adopter projects, and how many `git log` walks does each start?

Usage: python3 adopters_compare.py ORIG_CLONE LAZY_CLONE SCRATCH_DIR
Reads the adopter list from ../bl117-target2-evidence/prototype.py (S474). Read-only on the projects: `bin/status` writes nothing and
`bin/sync` runs with --dry-run. A `git` shim first on PATH records each invocation's arguments, then runs the real git; the `log`
invocations are the history walks. Output is compared after the clone's path is replaced and the ANSI colour codes are removed.
"""
import ast
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ORIG, LAZY, SCR = (Path(a).resolve() for a in sys.argv[1:4])
SRC = Path(__file__).resolve().parents[1] / "bl117-target2-evidence" / "prototype.py"
ADOPTERS = next(ast.literal_eval(n.value) for n in ast.parse(SRC.read_text()).body
                if isinstance(n, ast.Assign) and getattr(n.targets[0], "id", "") == "ADOPTERS")
ANSI = re.compile(r"\x1b\[[0-9;]*m")
REAL_GIT = shutil.which("git")
SCR.mkdir(parents=True, exist_ok=True)
(SCR / "shim").mkdir(exist_ok=True)
shim = SCR / "shim" / "git"
shim.write_text(f'#!/bin/bash\nprintf "%s\\n" "$*" >> "$GITLOG"\nexec {REAL_GIT} "$@"\n')
shim.chmod(0o755)


def run(clone, label, tool, *args):
    log = SCR / f"{label}-{tool}.gitlog"
    log.write_text("")
    env = dict(os.environ, PATH=f"{SCR / 'shim'}:{os.environ['PATH']}", GITLOG=str(log))
    p = subprocess.run([sys.executable, "-B", str(clone / "bin" / tool), *args], capture_output=True, text=True, env=env)
    out = ANSI.sub("", p.stdout + p.stderr).replace(str(clone), "<clone>")
    out = re.sub(r"(?m)^(  version: ).*$", r"\1<version>", out)      # the two clones differ by one commit
    walks = sum(1 for line in log.read_text().splitlines() if re.search(r"(^| )log( |$)", line))
    return p.returncode, out, walks


projects = [p for p in (Path.home() / "Development" / n for n in ADOPTERS) if p.is_dir()]
print(f"adopter projects present: {len(projects)} of {len(ADOPTERS)}")
a, b = (run(c, l, "status", *map(str, projects), "--source=local") for c, l in ((ORIG, "orig"), (LAZY, "lazy")))
print(f"bin/status over all of them: exit {a[0]} and {b[0]}; output identical: {a[1] == b[1]} ({len(a[1].splitlines())} lines); "
      f"git log walks started: original {a[2]}, lazy {b[2]}")
same = 0
walks = [0, 0]
codes = {}
for project in projects:
    a, b = (run(c, l, "sync", str(project), "--dry-run", "--source=local") for c, l in ((ORIG, "orig"), (LAZY, "lazy")))
    same += (a[0], a[1]) == (b[0], b[1])
    codes[a[0]] = codes.get(a[0], 0) + 1
    walks[0] += a[2]
    walks[1] += b[2]
print(f"bin/sync --dry-run, one project at a time: identical output and exit code for {same} of {len(projects)}; "
      f"exit codes {codes}; git log walks started over the {len(projects)} runs: original {walks[0]}, lazy {walks[1]}")
