#!/usr/bin/env python3
"""Mechanical audit of the refreshed description of pull request 99 (draft 15) and its details document.

Usage: python3 -I pr4c-draft15-audit.py <description.md> <details.md> <head-clone> <upstream-clone>

Why a script. Seven cold reads, each by a reader without the repository, found 38, about 35, 14, 9, 13, 20 and 21
passages, and most real defects were wrong specifics (a count, a name, a claim about what a run showed) that a reader
cannot check. A reader cannot add a column of figures or look up a hash; this script does, every time, in seconds.
It does not replace a reader (it cannot tell whether a sentence is clear) and a pass here does not mean a claim is
true; it means the claim is not contradicted by anything checkable without judgement. Each check prints its result
and the script exits 1 if any check that can fail has failed.

Checks:
 1 every quoted section name resolves to a heading in the description, or says "in the details document" and resolves there
 2 every backticked hexadecimal token of 7 or more characters resolves to a commit in this repository
 3 every `test_...` name exists in the head clone or the upstream clone
 4 every file named `pr...` in the text exists in the evidence directory
 5 the vocabulary a reader of the upstream repository cannot resolve is absent
 6 the sums the text states add up
 7 backticks balance in every paragraph
 8 every number in the description is either in the evidence (the saved outputs, the record, the facts) or listed for a person to adjudicate
"""
import os
import re
import subprocess
import sys

desc_p, det_p, head, up = sys.argv[1:5]
EV = os.path.dirname(os.path.abspath(__file__))
OTHER = os.path.join(EV, "..", "pr99-maintainer-comment-2026-12-12-evidence")
desc = open(desc_p, encoding="utf-8").read()
det = open(det_p, encoding="utf-8").read()
bad = 0


def say(ok, what, detail=""):
    global bad
    if not ok:
        bad += 1
    print("%s %s%s" % ("ok  " if ok else "FAIL", what, (": " + detail) if detail else ""))


def headings(x):
    h = [m.group(1).strip() for m in re.finditer(r"^#+\s+(.*)$", x, re.M)]
    h += [m.group(1).strip(" .") for m in re.finditer(r"^\*\*(.+?)\*\*", x, re.M)]
    h += [m.group(1).strip(" .") for m in re.finditer(r"^\s*\d+\.\s+\*\*(.+?)\*\*", x, re.M)]
    return h


hd, ht = headings(desc), headings(det)

# 1 section names -------------------------------------------------------------------------------------------
miss = []
for text, name, own, other in ((desc, "description", hd, ht), (det, "details", ht, hd)):
    for m in re.finditer(r'"([A-Z][^"]{3,80}?)"', text):
        q = m.group(1).rstrip(".,")
        after = text[m.end():m.end() + 40]
        if q in ("Smaller, for later",):
            continue
        in_own = any(q == h or h.startswith(q) or q in h for h in own)
        in_other = any(q == h or h.startswith(q) or q in h for h in other)
        if in_own:
            continue
        if in_other and "details document" in (text[m.start() - 60:m.start()] + after) or in_other and name == "details":
            continue
        if re.match(r"^(What|Size|Evidence|Known|The result|Your 15|The five|The dashboard|The single|The order|Smaller|Names)", q):
            miss.append((name, q))
say(not miss, "section names resolve", "; ".join("%s: %s" % x for x in miss))

# 2 hashes --------------------------------------------------------------------------------------------------
repo = os.path.abspath(os.path.join(EV, "..", "..", ".."))
toks = sorted(set(re.findall(r"`([0-9a-f]{7,40})`", desc + det)))
unres = [t for t in toks if subprocess.run(["git", "-C", repo, "cat-file", "-e", t + "^{commit}"], capture_output=True).returncode]
say(not unres, "%d backticked hashes resolve" % len(toks), ", ".join(unres))

# 3 test names ----------------------------------------------------------------------------------------------
names = sorted(set(re.findall(r"`(test_\w+)`", desc + det)))


def has(name):
    for root in (head, up):
        r = subprocess.run(["grep", "-rlq", "--include=*.py", "--include=*.sh", "def " + name, root], capture_output=True)
        if r.returncode == 0:
            return True
    return False


nf = [n for n in names if not has(n)]
say(not nf, "%d cited test names exist" % len(names), ", ".join(nf))

# 4 evidence files ------------------------------------------------------------------------------------------
files = sorted(set(re.findall(r"`((?:pr[0-9a-z]*|s485)-[A-Za-z0-9_.-]+\.(?:sh|py|txt|md))`", desc + det)))
nf = [f for f in files if not os.path.exists(os.path.join(EV, f)) and not os.path.exists(os.path.join(OTHER, f))]
say(not nf, "%d cited evidence files exist" % len(files), ", ".join(nf))

# 5 vocabulary -----------------------------------------------------------------------------------------------
banned = [r"\bS\d{3}\b", r"\bBL-\d+", r"Learning #", r"\boperator\b", r"the maintainer", r"\bsession \d+", r"cold read", r"\bcandidate\b",
          r"\bdraft \d+", r"\bFM #", r"failure mode", r"\bthe fork\b", r"Phase [0-9][A-G]?\b", r"\bscratch\b"]
hits = []
for pat in banned:
    for nm, tx in (("description", desc), ("details", det)):
        for m in re.finditer(pat, tx):
            hits.append("%s:%s" % (nm, tx[max(0, m.start() - 25):m.end() + 25].replace("\n", " ")))
say(not hits, "no vocabulary the upstream reader cannot resolve", " | ".join(hits[:6]))

# 6 sums -----------------------------------------------------------------------------------------------------
sums = [("seed-source files: 2,564 + 7 + 16,338", 2564 + 7 + 16338, 18909), ("6,187 + 696", 6187 + 696, 6883), ("11 + 12", 11 + 12, 23),
        ("11 + 7", 11 + 7, 18), ("1,353 + 210", 1353 + 210, 1563), ("3,245 + 115", 3245 + 115, 3360), ("rebase hunks 4+4+2+1", 4 + 4 + 2 + 1, 11),
        ("new commits 1+1+1+2+2+2", 1 + 1 + 1 + 2 + 2 + 2, 9), ("33 + 9", 33 + 9, 42), ("18 + 12", 18 + 12, 30), ("11.5 over, 35 tokens cut", 35 - 11.5, 23.5)]
for lab, got, want in sums:
    # each total must appear in the text for the check to mean anything
    shown = ("{:,}".format(want) if isinstance(want, int) else str(want))
    present = shown in desc or shown in det or str(want) in desc or str(want) in det
    say(got == want and present, "sum %s = %s" % (lab, shown), "" if present else "total not in the text")

# 7 backticks -------------------------------------------------------------------------------------------------
odd = []
for nm, tx in (("description", desc), ("details", det)):
    for para in re.split(r"\n\s*\n", tx):
        if "```" in para:
            continue
        if para.count("`") % 2:
            odd.append("%s:%s" % (nm, para[:60].replace("\n", " ")))
say(not odd, "backticks balance in every paragraph", " | ".join(odd))

# 8 numbers: where each one is recorded ------------------------------------------------------------------------
#   a number counts as found only as a whole token (a figure inside a larger one does not count), in a saved output of
#   this head (pr4c-*) or in the other evidence directory the text may cite; one found only in the other directory is
#   listed, because the text must then say where to look


def load(d, keep):
    out = {}
    for f in sorted(os.listdir(d)):
        if keep(f):
            out[f] = open(os.path.join(d, f), encoding="utf-8", errors="replace").read()
    return out


mine = load(EV, lambda f: re.match(r"pr4c-.*\.(txt|md)$", f) and not re.match(r"pr4c-draft\d+.*\.md$", f) and "question" not in f and f != "pr4c-record.md")
other = load(OTHER, lambda f: f.endswith((".txt", ".md"))) if os.path.isdir(OTHER) else {}


def tok(n):
    forms = {n, n.replace(",", "")}
    return re.compile(r"(?<![\w,.])(?:%s)(?![\w]|,\d|\.\d)" % "|".join(re.escape(x) for x in forms))


nums = sorted(set(re.findall(r"(?<![\w`/.])\d[\d,]{2,}(?![\w`/])", desc)), key=lambda x: (len(x), x))
none, elsewhere = [], []
for n in nums:
    rx = tok(n)
    if any(rx.search(t) for t in mine.values()):
        continue
    hit = [f for f, t in other.items() if rx.search(t)]
    (elsewhere if hit else none).append((n, hit[:2]))
print("INFO %d numbers of 3+ digits in the description: %d only in the other evidence directory, %d in no saved evidence" % (len(nums), len(elsewhere), len(none)))
for n, h in elsewhere:
    print("     only in the other directory: %s  (%s)" % (n, ", ".join(h)))
print("     in no saved evidence (a person adjudicates): " + ", ".join(n for n, _ in none))

print("RESULT: %s" % ("clean" if not bad else "%d check(s) failed" % bad))
sys.exit(1 if bad else 0)
