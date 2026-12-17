#!/usr/bin/env python3
"""Compare two `.quality-gates-results.json` files gate by gate (the unpatched tree, then the prototype).
Usage: compare_results.py <base.json> <proto.json> [<base-stamp-seconds> <proto-stamp-seconds>]"""
import json, sys
a, b = (json.load(open(p)) for p in sys.argv[1:3])
ga = {g["name"]: g for g in a["gates"]}
gb = {g["name"]: g for g in b["gates"]}
print(f"base : head {a['head']} manifest {a['manifest']} results {a['results']} summary {a['summary']}")
print(f"proto: head {b['head']} manifest {b['manifest']} results {b['results']} summary {b['summary']}")
same = 0
print(f"\n{'gate':32s} {'base':>16s} {'proto':>16s}  same")
for n in ga:
    x, y = ga[n], gb.get(n)
    fa = f"{x['measured']:g} {x['status']}"
    fb = f"{y['measured']:g} {y['status']}" if y else "MISSING"
    ok = bool(y) and x["measured"] == y["measured"] and x["status"] == y["status"]
    same += ok
    print(f"{n:32s} {fa:>16s} {fb:>16s}  {'=' if ok else 'DIFFERENT'}")
print(f"\n{same} of {len(ga)} gates read the same measured value and status on both trees; "
      f"gates only in proto: {sorted(set(gb) - set(ga))}")
