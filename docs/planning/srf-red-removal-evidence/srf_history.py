"""SRF at every trim of a ledger: the figure each trim faced, against the most recent and the
largest-drop boundary, and how often it read 1.00 or more.

    python3 -I srf_history.py <repo> <CHANGELOG.md|HANDOFFS.md> [first-date YYYY-MM-DD]

Each row is one archive event (a commit that added a shard AND shrank the ledger), oldest first.
SRF = (now - post) / (pre - post). The column "faced" is the SRF the NEXT trim faced, computed
from that trim's own pre-trim size, against the boundary named; the last row's "now" is today's
size, not a trim. Read-only. Uses the trimmer's own `archive_events`, so the events are the ones
the tool counts (and, until the newest-add walk is fixed, share its blind spot: a shard deleted
and restored drops out).
"""
import importlib.util, subprocess, sys
from pathlib import Path

repo, name = Path(sys.argv[1]).resolve(), sys.argv[2]
since = sys.argv[3] if len(sys.argv) > 3 else None
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("mt", repo / "starter-kit" / "methodology_trim.py")
mt = importlib.util.module_from_spec(spec); spec.loader.exec_module(mt)
events = mt.archive_events(repo, mt.LEDGERS[name])


def date(sha):
    return subprocess.run(["git", "-C", str(repo), "show", "-s", "--format=%cs", sha],
                          capture_output=True, text=True).stdout.strip()


now = (repo / name).stat().st_size
rows = []
for i, (sha, pre, post, _rel) in enumerate(events):
    nxt = events[i + 1][1] if i + 1 < len(events) else now
    largest = max(events[:i + 1], key=lambda e: e[1] - e[2])
    rows.append((date(sha), sha[:7], pre, post, pre - post,
                 (nxt - post) / (pre - post), (nxt - largest[2]) / (largest[1] - largest[2]),
                 i + 1 == len(events)))
print("%s: %d archive events; the file is %s B now" % (name, len(events), "{:,}".format(now)))
print("%-10s %-8s %9s %9s %9s  %12s %12s" % ("date", "sha", "pre", "post", "relief",
                                             "faced(recent)", "faced(largest)"))
for d, sha, pre, post, relief, fr, fl, last in rows:
    print("%-10s %-8s %9s %9s %9s  %12.3f %12.3f%s" % (
        d, sha, "{:,}".format(pre), "{:,}".format(post), "{:,}".format(relief), fr, fl,
        "   <- today's size, not a trim" if last else ""))
trims = [r for r in rows[:-1] if since is None or r[0] >= since]
# a row's "faced" figure belongs to the trim AFTER it; the final row's belongs to no trim yet
print()
print("trims counted: %d%s (the figure of each row is what the trim after it faced)" % (
    len(trims), "" if since is None else ", from the rows dated %s on" % since))
print("faced SRF >= 1.00 against the most recent trim:   %d of %d" % (sum(r[5] >= 1.0 for r in trims), len(trims)))
print("faced SRF >= 1.00 against the largest-drop trim:  %d of %d" % (sum(r[6] >= 1.0 for r in trims), len(trims)))
