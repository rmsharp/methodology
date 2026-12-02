#!/usr/bin/env python3
"""Add a derived `counts` block to a pass's profile.json, read from the pass's own captured gate output:
the line bin/tests.sh prints ('== Summary: N passed, M failed, K skipped') and each unittest suite's test count.
Usage: add_counts.py PASS_DIR_IN_SCRATCH OUT_JSON"""
import json, re, sys
d = json.load(open(sys.argv[1] + "/profile.json"))
out = open(sys.argv[1] + "/01-bash-bin-tests-sh.out").read()
m = re.findall(r"== Summary: (\d+) passed, (\d+) failed(?:, (\d+) skipped)?", out)
d["counts"] = {"tests_sh_summary": [list(map(int, x)) for x in m],
               "unittest_n": {r["gate"]: r["unittest_n"] for r in d["rows"] if r.get("unittest_n")},
               "note": "derived after the run from the pass's own captured output (profile_gates.py writes no counts)"}
json.dump(d, open(sys.argv[2], "w"), indent=1)
