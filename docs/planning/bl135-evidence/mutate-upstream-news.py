#!/usr/bin/env python3
"""Mutation round for bin/upstream-news (BL-135 part 1, S469; 11 mutants after the S469 dedupe fix): plant one bug at a time, run
tools/test_upstream_news.py, and require every mutant to turn the suite red. Run from the repository root:

    python3 docs/planning/bl135-evidence/mutate-upstream-news.py

It rewrites bin/upstream-news for each mutant and restores the original in a `finally`, so a crash or an
interrupt still leaves the tool as it was (it also checks the restore at the end). One writer: do not run
it while anything else reads the tool. Exit 0 only when every mutant is killed and the restore is exact."""
import subprocess
import sys

P = "bin/upstream-news"
MUTANTS = [
    ("exclusive boundary", 'if not time or time < since:', 'if not time or time <= since:'),
    ("the operator's events leak into the others list", '"mine": actor in me})', '"mine": False})'),
    ("subscribed and mentioned are not skipped",
     'SKIPPED = {"commented", "line-commented", "subscribed", "unsubscribed", "mentioned"}',
     'SKIPPED = {"commented", "line-commented"}'),
    ("a failed read exits 0", '        return 3\n    out.write(text_out)', '        return 0\n    out.write(text_out)'),
    ("the creation revision counts as an edit",
     'if created and t and abs(_secs(t) - _secs(created)) <= NEAR_SECONDS:\n                continue',
     'if False:\n                continue'),
    ("an unexplained update is never reported", 'if not explained:', 'if False:'),
    ("the default window is not one day wider", ' - datetime.timedelta(days=1)', ' - datetime.timedelta(days=0)'),
    ("an edited comment is ignored", 'elif updated >= since:', 'elif False:'),
    ("two events of one kind in one second collapse into one",
     '        actor = actor or "(unknown)"\n        events.append(',
     '        actor = actor or "(unknown)"\n'
     '        if any(e["time"] == time and e["number"] == n and e["event"] == event and e["actor"] == actor\n'
     '               for e in events):\n            return\n        events.append('),
    ("a duplicated edit record counts twice",
     'if (t, r.get("actor")) in done:\n                continue', 'if False:\n                continue'),
    ("events are not in time order",
     'key=lambda e: (e["time"], e["number"], e["event"]))\n    mine = {}',
     'key=lambda e: (e["number"], e["event"]))\n    mine = {}'),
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
