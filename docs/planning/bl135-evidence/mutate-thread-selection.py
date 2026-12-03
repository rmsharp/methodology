#!/usr/bin/env python3
"""Mutation round for the thread selection of bin/upstream-news (BL-135 part 1, S473): plant one bug at a
time, run tools/test_upstream_news.py, require every mutant to turn the suite red. Run from the repository
root:

    python3 docs/planning/bl135-evidence/mutate-thread-selection.py

Rewrites bin/upstream-news for each mutant and restores it in a `finally`; one writer at a time. Exit 0 only
when every mutant is killed and the restore is exact."""
import subprocess
import sys

P = "bin/upstream-news"
RULE = 't["state"] == "open" or _utc(t["updated_at"]) >= since'
MUTANTS = [
    ("open threads dropped from the selection", RULE, '_utc(t["updated_at"]) >= since'),
    ("closed threads dropped from the selection", RULE, 't["state"] == "open"'),
    ("every thread selected", RULE, 'True'),
    ("boundary made exclusive", RULE, 't["state"] == "open" or _utc(t["updated_at"]) > since'),
    ("offset not converted to UTC", RULE, 't["state"] == "open" or t["updated_at"] >= since'),
    ("GitHub's since filter restored", '"%s/issues?state=all&per_page=100" % base',
     '"%s/issues?state=all&since=%s&per_page=100" % (base, since)'),
    ("selection skipped", 'threads = select_threads(listing, since)', 'threads = listing'),
    ("listed count reports the selected count", '"listed": len(listing)', '"listed": len(threads)'),
]

orig = open(P).read()
survivors = []
try:
    for name, a, b in MUTANTS:
        if orig.count(a) != 1:
            print("SKIPPED (the anchor text no longer occurs exactly once): %s" % name)
            survivors.append(name)
            continue
        open(P, "w").write(orig.replace(a, b))
        r = subprocess.run([sys.executable, "-B", "tools/test_upstream_news.py"], capture_output=True, text=True)
        verdict = [l for l in r.stderr.splitlines() if l.startswith(("FAILED", "OK"))]
        killed = r.returncode != 0
        print("%-52s %s" % (name, verdict[-1] if verdict else r.stderr[-60:]))
        if not killed:
            survivors.append(name)
finally:
    open(P, "w").write(orig)
restored = open(P).read() == orig
print("%d mutants, %d survived; restored exactly: %s" % (len(MUTANTS), len(survivors), restored))
sys.exit(0 if not survivors and restored else 1)
