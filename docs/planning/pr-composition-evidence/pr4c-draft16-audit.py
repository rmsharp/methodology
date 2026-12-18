#!/usr/bin/env python3
"""Mechanical audit of the refreshed description of pull request 99 (draft 16) and its details document.

Usage: python3 -I pr4c-draft16-audit.py <description.md> <details.md> <head-clone> <upstream-clone>

Draft 16 is draft 15 with the four newest commits accounted for; the checks below are draft 15's, with the sums and file patterns
updated, plus checks 9 to 12: no stale figure survives, each new figure is in the saved output of its run, the line cited in
`bin/migrate-layout` is the line named, and every `#N` is a known issue or pull request.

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
files = sorted(set(re.findall(r"`((?:pr[0-9a-z]*|s485|s489|s490)-[A-Za-z0-9_.-]+\.(?:sh|py|txt|md|json))`", desc + det)))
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
sums = [("distribution: 2,564 + 7 + 16,791", 2564 + 7 + 16791, 19362, "19,362"), ("6,187 + 696", 6187 + 696, 6883, "6,883"), ("11 + 12", 11 + 12, 23, "23"),
        ("11 + 7", 11 + 7, 18, "18"), ("1,353 + 210", 1353 + 210, 1563, "1,563"), ("3,245 + 115", 3245 + 115, 3360, "3,360"),
        ("rebase hunks 4+4+2+1", 4 + 4 + 2 + 1, 11, "11"), ("new commits 1+1+1+2+2+2+4", 1 + 1 + 1 + 2 + 2 + 2 + 4, 13, "thirteen new"),
        ("33 + 13", 33 + 13, 46, "46 commits"), ("18 + 12", 18 + 12, 30, "30"), ("11.5 over, 35 tokens cut", 35 - 11.5, 23.5, "23.5"),
        ("tests the two new commits add: 14 + 8", 14 + 8, 304 - 282, "304"), ("migrate-layout-unit-tests 282 + 22", 282 + 22, 304, "304 tests"),
        ("header links on 7 projects: 4+0+8+2+0+8+7", 4 + 0 + 8 + 2 + 0 + 8 + 7, 29, "29 in all"), ("5 + 24 header links by kind", 5 + 24, 29, "29")]
for lab, got, want, shown in sums:
    # each total must appear in the text for the check to mean anything
    present = shown in desc or shown in det
    say(got == want and present, "sum %s = %s" % (lab, want), "" if present else "total %r not in the text" % shown)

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
other = load(OTHER, lambda f: f.endswith((".txt", ".md", ".json"))) if os.path.isdir(OTHER) else {}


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


# 9 stale figures: nothing the four newest commits made untrue survives ------------------------------------------------
stale = ["18,909", "16,338", "1,457", "139 acknowledged", "139 lines", "42 commits", "nine new", "not in the branch yet", "neither is in the branch",
         "it is not in the branch", "its 282 tests", "(282)", "(664 s for the suite)", "the 42 commits", "all 42", "over 42"]
hits = []
for pat in stale:
    for nm, tx in (("description", desc), ("details", det)):
        for m in re.finditer(re.escape(pat), tx):
            hits.append("%s:%s" % (nm, tx[max(0, m.start() - 30):m.end() + 30].replace("\n", " ")))
say(not hits, "no stale figure survives", " | ".join(hits[:6]))
print("INFO every `a90490c` in the description and what surrounds it (each must be about the budget commit, the old head, or the 42nd commit):")
for nm, tx in (("description", desc), ("details", det)):
    for m in re.finditer(r"`a90490c`", tx):
        print("     %s: ...%s..." % (nm, tx[max(0, m.start() - 55):m.end() + 55].replace("\n", " ")))

# 10 each new figure sits in the saved output of its run ------------------------------------------------------------------
def saved(name):
    for d in (OTHER, EV):
        p = os.path.join(d, name)
        if os.path.exists(p):
            return open(p, encoding="utf-8", errors="replace").read()
    return None


expect = {
    "s490-ratchet-compare-output.txt": ["commits compared: 46; refusals: 0; warnings: 2", "gates at upstream tip: 12; at candidate tip: 18"],
    "s490-claims-light-output.txt": ["81 relative link(s)", "143 acknowledged", "Ran 80 tests", "report 389 bytes", "byte-identical", "merge-tree of", "exit 0"],
    "pr4c-draft16-facts-output.txt": ["commits: 46   head: f1fa1d2", "81:RENAME_FLOOR = 90", "bin/migrate-layout: 1631 lines", "43  dda5cdf", "46  f1fa1d2",
                                      "299 insertions(+), 27 deletions(-)", "173 insertions(+), 13 deletions(-)", "tests-sh-passed", "migrate-layout-unit-tests        min 304"],
    "pr4c-draft16-distribution-output.txt": ["50 files changed, 19362 insertions(+), 1108 deletions(-)", "+16791  -576", "+2564   -528", "28  files"],
    "s489-gate-run-older-f1fa1d23.txt": ["18/18 pass", "0 unmeasured", "tests-sh-passed", "migrate-layout-unit-tests"],
    "s489-gate-run-standard-f1fa1d23.txt": ["18/18 pass", "0 unmeasured"],
    "s490-suite-run-older.txt": ["Summary: 309 passed, 0 failed, 0 skipped", "bash: GNU bash, version 3.2.57", "Python 3.9.6"],
    "s490-suite-run-newer.txt": ["Summary: 309 passed, 0 failed, 0 skipped", "bash: GNU bash, version 5."],
    "pr4c-migrate-suite-times.txt": ["Ran 282 tests", "seconds=633"],
    "pr4c-draft16-why-effective-output.txt": ["POINT 4", "POINT 5", "expect failure"],
}
for f, needles in expect.items():
    tx = saved(f)
    if tx is None:
        say(False, "saved output %s" % f, "missing")
        continue
    miss = [n for n in needles if n not in tx]
    say(not miss, "saved output %s holds its figures" % f, ", ".join(miss))

# 11 the line cited in bin/migrate-layout is the line named -----------------------------------------------------------------
cited = sorted(set(re.findall(r"`bin/migrate-layout:(\d+)`", desc + det)))
for n in cited:
    line = subprocess.run(["git", "-C", repo, "show", "f1fa1d23:bin/migrate-layout"], capture_output=True, text=True).stdout.splitlines()[int(n) - 1]
    say(line.startswith("RENAME_FLOOR"), "bin/migrate-layout:%s is %r" % (n, line[:40]))

# 12 every #N names an issue or pull request the text may mention --------------------------------------------------------------
known = {"67", "73", "75", "92", "96", "97", "98", "99", "102", "103", "104"}
nums_hash = sorted(set(re.findall(r"(?<![\w&])#(\d+)\b", desc + det)), key=int)
odd = [n for n in nums_hash if n not in known]
say(not odd, "every #N is a known issue or pull request (%s)" % ", ".join("#" + n for n in nums_hash), ", ".join("#" + n for n in odd))
say("failure mode #" not in desc + det and "Learning #" not in desc + det, "no framework number is written with a '#'")

# 13 the description names the new figures it must -------------------------------------------------------------------------------
must = ["f1fa1d2", "46 commits", "19,362 lines", "143 lines", "1,631 lines", "304 tests", "thirteen new", "(304)", "0 refusals over 46 commits", "the 46th", "`51451fa`", "`dda5cdf`", "`baf09f2`"]
miss = [m for m in must if m not in desc]
say(not miss, "the new figures are in the description", ", ".join(miss))

# 14 the repository-relative links point at files that exist --------------------------------------------------------------
links = sorted(set(re.findall(r"\]\(https://github.com/rmsharp/methodology/(?:blob|tree)/main/([^)\s]+)\)", desc + det)))
miss = [l for l in links if not os.path.exists(os.path.join(repo, l))]
say(not miss, "%d links into the fork's tree point at files that exist here" % len(links), ", ".join(miss))

print("RESULT: %s" % ("clean" if not bad else "%d check(s) failed" % bad))
sys.exit(1 if bad else 0)
