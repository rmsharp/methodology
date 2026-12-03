#!/usr/bin/env python3
"""BL-135 (S473): compare GitHub's `since=` listings of KJ5HST/methodology with full listings filtered here.
Read-only (GET through `gh`); writes nothing. Run: python3 docs/planning/bl135-evidence/since-filter-compare.py"""
import json, subprocess, sys, datetime
REPO="repos/KJ5HST/methodology"
def get(ep):
    r=subprocess.run(["gh","api",ep,"--paginate","--slurp"],capture_output=True,text=True,timeout=180)
    r.check_returncode()
    return [x for page in json.loads(r.stdout) for x in page]
print("read at", datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))
full_i = get(REPO+"/issues?state=all&per_page=100")
full_c = get(REPO+"/issues/comments?per_page=100")
full_r = get(REPO+"/pulls/comments?per_page=100")
print("full listing: %d issues and pulls (%d open), %d comments, %d review comments" % (len(full_i), sum(t["state"]=="open" for t in full_i), len(full_c), len(full_r)))
nums=sorted(t["number"] for t in full_i); gaps=sorted(set(range(1,max(nums)+1))-set(nums))
print("numbers 1..%d, missing from the full listing: %s" % (max(nums), gaps))
for since in ["2026-12-03T00:00:00Z","2026-12-02T00:00:00Z","2026-11-30T00:00:00Z","2026-11-28T00:00:00Z","2026-11-26T00:00:00Z","2026-11-01T00:00:00Z","2026-10-01T00:00:00Z","2026-08-01T00:00:00Z"]:
    for label, ep, full, key in (("issues  ", "/issues?state=all&since=%s&per_page=100", full_i, "number"),
                                 ("comments", "/issues/comments?since=%s&per_page=100", full_c, "id"),
                                 ("inline  ", "/pulls/comments?since=%s&per_page=100", full_r, "id")):
        got={x[key] for x in get(REPO+ep%since)}
        want={x[key] for x in full if x["updated_at"]>=since}
        miss=sorted(want-got); extra=sorted(got-want)
        print("%s since %s: filtered %3d, full-then-filtered %3d, omitted by filter %s%s" % (label, since[:10], len(got), len(want), miss if miss else "none", "  extra "+str(extra) if extra else ""))
