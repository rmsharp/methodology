#!/usr/bin/env python3
"""Read the walk log written by instrument.py and print, per suite marker, walks made against walks needed.

A line 'SUITE <name>' (written by run_suites.sh) starts a section. Within a section a RUN is one process
(tool, run token). made(run) = source files whose walk that run started; needed(run) = distinct source files
whose history that run READ. Walks a lazy tool would start = needed; walks avoidable = made - needed.
bin/status starts two walks per source file (mainline, full), bin/sync one."""
import sys
from collections import defaultdict

WALKS_PER_SRC = {"status": 2, "sync": 1}
sections, cur = {}, None
for line in open(sys.argv[1]):
    line = line.rstrip("\n")
    if line.startswith("SUITE "):
        cur = line.split(" ", 1)[1]
        sections[cur] = defaultdict(lambda: defaultdict(lambda: {"made": set(), "needed": set()}))
        continue
    if cur is None:
        continue
    tool, kind, run, src = line.split("\t")
    sections[cur][tool][run][kind].add(src)

def show(name, tools):
    print(f"== {name}")
    tot_made = tot_need = 0
    for tool in ("status", "sync"):
        runs = tools.get(tool, {})
        made = sum(len(r["made"]) for r in runs.values())
        need = sum(len(r["needed"]) for r in runs.values())
        zero = sum(1 for r in runs.values() if r["made"] and not r["needed"])
        bad = sum(1 for r in runs.values() if r["needed"] - r["made"])
        w = WALKS_PER_SRC[tool]
        print(f"  bin/{tool:6} runs {len(runs):4}   walks made {made*w:6}   walks needed {need*w:6}   "
              f"avoidable {(made-need)*w:6} ({(100*(made-need)/made if made else 0):.1f}%)   "
              f"runs needing none {zero}   runs whose needed set is not inside made {bad}")
        tot_made += made * w
        tot_need += need * w
    print(f"  both    walks made {tot_made}   needed {tot_need}   avoidable {tot_made - tot_need}"
          f" ({(100*(tot_made-tot_need)/tot_made if tot_made else 0):.1f}%)")

for name, tools in sections.items():
    show(name, tools)
