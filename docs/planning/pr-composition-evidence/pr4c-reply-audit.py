#!/usr/bin/env python3
"""Mechanical audit of the reply to the maintainer on pull request 99 (the text between the markers in
docs/planning/pr99-maintainer-comment-2026-12-12.md, or a file holding only that text).

Usage: python3 -I pr4c-reply-audit.py <reply.md> <description.md> <repository> <head-sha>

Checks: every commit link resolves in the repository and its link text is the first 7 characters of the full hash it
points to; every backticked path exists at the head; the vocabulary the upstream reader cannot resolve is absent; every
figure of two or more digits in the reply also appears in the description (so the two cannot disagree); every quoted
heading it points to exists in the description. A pass means nothing checkable contradicts the reply; it does not mean
the reply is clear."""
import re
import subprocess
import sys

reply_p, desc_p, repo, head = sys.argv[1:5]
reply = open(reply_p, encoding="utf-8").read()
desc = open(desc_p, encoding="utf-8").read()
bad = 0


def say(ok, what, detail=""):
    global bad
    bad += 0 if ok else 1
    print("%s %s%s" % ("ok  " if ok else "FAIL", what, (": " + detail) if detail else ""))


def git(*a):
    return subprocess.run(["git", "-C", repo] + list(a), capture_output=True, text=True)


links = re.findall(r"\[`([0-9a-f]{7})`\]\(https://github\.com/KJ5HST/methodology/commit/([0-9a-f]{40})\)", reply)
badl = [(t, f) for t, f in links if f[:7] != t or git("cat-file", "-e", f + "^{commit}").returncode]
say(links and not badl, "%d commit links: text is the first 7 of the full hash and the commit exists" % len(links), str(badl))

bare = set(re.findall(r"`([0-9a-f]{7,40})`", reply)) - {t for t, _ in links}
nb = [h for h in bare if git("cat-file", "-e", h + "^{commit}").returncode]
say(not nb, "%d other backticked hashes resolve" % len(bare), ", ".join(nb))

paths = sorted(set(re.findall(r"`((?:[\w.-]+/)+[\w.-]+\.(?:py|sh|md|json)|bin/[\w-]+)`", reply)))
missing = [p for p in paths if not p.startswith("methodology/") and git("cat-file", "-e", "%s:%s" % (head, p)).returncode]  # methodology/... is a path inside a migrated project
say(not missing, "%d backticked paths exist at the head" % len(paths), ", ".join(missing))

banned = [r"\bS\d{3}\b", r"\bBL-\d+", r"Learning #", r"\boperator\b", r"the maintainer", r"\bsession\b", r"\bcandidate\b", r"\bdraft\b",
          r"\bFM #", r"failure mode", r"\bthe fork\b", r"Phase [0-9][A-G]?\b", r"\bscratch\b", r"\bheld\b", r"cold read"]
hits = [m.group(0) for pat in banned for m in re.finditer(pat, reply)]
say(not hits, "no vocabulary the upstream reader cannot resolve", ", ".join(hits))

body = re.sub(r"\]\(https?://[^)]*\)", "]", reply)
body = re.sub(r"`[0-9a-f]{7,40}`", "", body)
nums = sorted(set(re.findall(r"(?<![\w.`/-])\d[\d,.]*\d(?![\w/-])", body)))
dtext = re.sub(r"\s+", " ", desc)
missing = [n for n in nums if not re.search(r"(?<![\w.,])%s(?![\w]|,\d|\.\d)" % re.escape(n), dtext)]
say(not missing, "%d figures of the reply, each also in the description" % len(nums), ", ".join(missing))

heads = re.findall(r'headed "([^"]+)"|under "([^"]+)"|"(What I ask of you)"', reply)
names = {a or b or c for a, b, c in heads}
nm = [h for h in names if h not in desc]
say(not nm, "quoted headings exist in the description", ", ".join(nm))

print("INFO reply is %d B" % len(reply.encode()))
print("RESULT: %s" % ("clean" if not bad else "%d check(s) failed" % bad))
sys.exit(1 if bad else 0)
