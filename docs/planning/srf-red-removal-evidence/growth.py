"""Front matter, entry sizes and proof-script bytes.  python3 -I growth.py <repo>"""
import re, subprocess, sys, statistics as st
from pathlib import Path
repo = Path(sys.argv[1]).resolve()
cl = (repo / "CHANGELOG.md").read_text(encoding="utf-8")
first = re.search(r"^### \d{4}-\d{2}-\d{2} ", cl, re.M).start()
front = cl[:first]
print("CHANGELOG.md front matter: %s B, %d lines, %d pointer blocks ('**Archived')" % (
    "{:,}".format(len(front.encode())), front.count("\n"), len(re.findall(r"^\*\*Archived ", front, re.M))))
heads = [m.start() for m in re.finditer(r"^### \d{4}-\d{2}-\d{2} ", cl, re.M)] + [len(cl)]
sizes = [len(cl[a:b].encode()) for a, b in zip(heads, heads[1:])]
print("CHANGELOG.md entries: %d live; mean %s B, median %s B, max %s B, sum %s B" % (
    len(sizes), "{:,}".format(int(st.mean(sizes))), "{:,}".format(int(st.median(sizes))), "{:,}".format(max(sizes)),
    "{:,}".format(sum(sizes))))
# entries per session, for the sessions whose entries are live
sess = {}
for a, b in zip(heads, heads[1:]):
    h = cl[a:cl.index("\n", a)]
    m = re.search(r"\bS(\d{3})\b", h)
    if m:
        sess.setdefault(m.group(1), []).append(len(cl[a:b].encode()))
per = [sum(v) for k, v in sess.items()]
print("bytes per session (sessions named in live headings, %d): mean %s B, median %s B; entries per session median %s" % (
    len(per), "{:,}".format(int(st.mean(per))), "{:,}".format(int(st.median(per))), st.median([len(v) for v in sess.values()])))
hf = (repo / "HANDOFFS.md").read_text(encoding="utf-8")
recs = re.findall(r"^```handoff\n.*?^```\n", hf, re.M | re.S)
print("HANDOFFS.md receipts: %s B" % ", ".join("{:,}".format(len(r.encode())) for r in recs))
ls = subprocess.run(["git", "-C", str(repo), "ls-files", "-s", "--", "docs/archive"], capture_output=True, text=True).stdout.split("\n")
def blob_bytes(pattern):
    shas = [l.split()[1] for l in ls if l and re.search(pattern, l.split("\t")[-1])]
    out = subprocess.run(["git", "-C", str(repo), "cat-file", "--batch-check=%(objectsize)"], input="\n".join(shas) + "\n",
                         capture_output=True, text=True).stdout.split()
    return len(shas), sum(map(int, out))
total = subprocess.run(["git", "-C", str(repo), "ls-files", "-s"], capture_output=True, text=True).stdout.split("\n")
tshas = [l.split()[1] for l in total if l]
tsum = sum(map(int, subprocess.run(["git", "-C", str(repo), "cat-file", "--batch-check=%(objectsize)"], input="\n".join(tshas) + "\n",
                                   capture_output=True, text=True).stdout.split()))
n, b = blob_bytes(r"\.verify\.sh$")
n2, b2 = blob_bytes(r"\.md$")
print("docs/archive: %d proof scripts %s B; %d shards %s B; tracked repo %s B (proofs %.1f%%, shards %.1f%%)" % (
    n, "{:,}".format(b), n2, "{:,}".format(b2), "{:,}".format(tsum), 100.0 * b / tsum, 100.0 * b2 / tsum))
