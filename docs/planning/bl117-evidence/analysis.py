#!/usr/bin/env python3
"""BL-117: print every table docs/planning/bl117-performance-profile.md cites, from the measurements beside this file.

Usage: python3 analysis.py     (from anywhere)
Reads: pass1.json pass2.json pass3-trace2.json [pass4-commit-graph.json] suiteprof.json trace3-git-summary.json.
Stdlib only. Run it again to re-derive any figure in the report; a figure the report states and this does not print
is a figure to distrust. The `counts` block in each pass file was added after the run from that pass's own captured
output (add_counts.py); everything else is what the harness (profile_gates.py, profile_suite.py) wrote."""
import json, os, statistics

HERE = os.path.dirname(os.path.abspath(__file__))


def load(name):
    return json.load(open(os.path.join(HERE, name)))


names = ["pass1.json", "pass2.json", "pass3-trace2.json"]
labels = ["pass1 (first run, fresh clone)", "pass2 (second run)", "pass3 (second run, git trace on)"]
passes = [load(n) for n in names]
rows = [{r["gate"]: r for r in p["rows"]} for p in passes]
totals = [sum(r["wall_s"] for r in p["rows"]) for p in passes]
mt = statistics.mean(totals)

print("== 1. THE RUN: serial wall of the 27 gates (25 distinct commands), one clean clone, three passes")
for lab, t, p in zip(labels, totals, passes):
    e = p["env"]
    print(f"   {lab:<34}{t:8.1f} s = {t/60:5.2f} min   load {e['load_at_start'][0]:.1f} -> {e['load_at_end'][0]:.1f}   head {e['head']}")
print(f"   spread of the three: {max(totals)-min(totals):.1f} s = {100*(max(totals)-min(totals))/mt:.1f}% of their mean {mt:.1f} s")
print(f"   the real quality_ratchet.py --run at the previous session (receipt, 31 min 54 s): 1914 s, {100*(1914-mt)/mt:.1f}% above the mean of these three")
e = passes[0]["env"]
print(f"   machine: {e['cpu']}, {e['cores']} cores, macOS {e['os']}, Python {e['python']}")

print("\n== 2. PER GATE (seconds; share of the run by the three-pass mean; share of the gate's own timeout)")
print(f"   {'gate':<34}{'p1':>8}{'p2':>8}{'p3':>8}{'mean':>8}{'% run':>7}{'% budget':>9}")
small = []
for g in sorted(rows[0], key=lambda g: -rows[0][g]["wall_s"]):
    r = rows[0][g]
    if not r.get("ran"):
        continue
    v = [rw[g]["wall_s"] for rw in rows]
    m = statistics.mean(v)
    if m < 1:
        small.append(m)
        continue
    print(f"   {g:<34}{v[0]:8.1f}{v[1]:8.1f}{v[2]:8.1f}{m:8.1f}{100*m/mt:6.1f}%{100*m/r['budget_s']:8.1f}%")
two = statistics.mean(rows[i]["migrate-layout-unit-tests"]["wall_s"] + rows[i]["tests-sh-passed"]["wall_s"] for i in range(3))
print(f"   the other {len(small)} gates that ran: {sum(small):.1f} s together; {sum(1 for r in rows[0].values() if not r.get('ran'))} gates share a command already run")
print(f"   the two largest gates together: {two:.0f} s = {100*two/mt:.1f}% of the run")


def sections(p):
    t = [r for r in p["rows"] if r["gate"] == "tests-sh-passed"][0]
    m, w = t["sections"], t["wall_s"]
    return {h: (m[i + 1][0] if i + 1 < len(m) else w) - e for i, (e, h) in enumerate(m)}, w


secs = [sections(p) for p in passes]
print("\n== 3. bin/tests.sh BY SECTION (time between one '== Test' header and the next; 64 sections)")
print(f"   {'section':<84}{'p1':>7}{'p2':>7}{'p3':>7}")
for h, v in sorted(secs[0][0].items(), key=lambda kv: -kv[1])[:9]:
    print(f"   {h[:82]:<84}{v:7.1f}{secs[1][0].get(h, 0):7.1f}{secs[2][0].get(h, 0):7.1f}")
print(f"   tests.sh wall: {secs[0][1]:.1f} / {secs[1][1]:.1f} / {secs[2][1]:.1f} s")

print("\n== 4. THE SAME NINE SUITES RUN TWICE (inside tests.sh's Test 18, and each as its own gate)")
suite_gates = ["dashboard-unit-tests", "trimmer-unit-tests", "context-budget-unit-tests", "ratchet-unit-tests",
               "close-out-report-unit-tests", "upstream-news-unit-tests", "layout-unit-tests",
               "checker-layout-unit-tests", "sync-layout-unit-tests"]
t18 = "== Test 18: dashboard scoring unit tests (BL-5 doc-only reshape) =="
for i, lab in enumerate(labels):
    print(f"   {lab:<34} as gates {sum(rows[i][g]['wall_s'] for g in suite_gates):7.1f} s   Test 18 inside tests.sh {secs[i][0][t18]:7.1f} s")
dup = statistics.mean(sum(rows[i][g]["wall_s"] for g in suite_gates) for i in range(3))
print(f"   Test 18 also runs two fast migration-tool classes (about 2 s, per the comment at bin/tests.sh:333)")
print(f"   about {dup:.0f} s of a {mt:.0f} s run ({100*dup/mt:.1f}%) is the second run of nine suites that already ran in the same run")

print("\n== 5. INSIDE THE SUITES (a Popen/wait hook reads the clock only; one run each, serial)")
sp = load("suiteprof.json")
for name in ("migrate_layout", "sync_layouts", "quality_ratchet", "methodology_dashboard", "methodology_trim"):
    d = sp[name]
    tests = d["tests"]
    tt = sum(t["wall"] for t in tests.values())
    nc = sum(t["calls"] for t in tests.values())
    cs = sum(t["call_s"] for t in tests.values())
    w = sorted(t["wall"] for t in tests.values())
    print(f"\n   {name}: {len(tests)} tests, {tt:.1f} s; {nc} direct subprocesses = {cs:.1f} s ({100*cs/tt:.0f}% of the suite); "
          f"per-test median {statistics.median(w):.2f} s, max {w[-1]:.1f} s; {sum(1 for x in w if x < 0.5)} tests under 0.5 s")
    for s, v in sorted(d["signatures"].items(), key=lambda kv: -kv[1]["total_s"])[:4]:
        print(f"      {v['total_s']:7.1f} s  n={v['n']:5d}  mean {v['mean_s']:7.3f}  max {v['max_s']:5.2f}  {s}")
    slow = max(tests.items(), key=lambda kv: kv[1]["wall"])
    print(f"      slowest test: {slow[1]['wall']:.1f} s  {slow[0].split('.')[-1]}")
    syncs = [v for s, v in d["signatures"].items() if s.startswith("python sync")]
    if syncs:
        print(f"      all bin/sync runs: {sum(v['n'] for v in syncs)} runs, {sum(v['total_s'] for v in syncs):.1f} s")
    cl = sorted(d["classes"].items(), key=lambda kv: -kv[1]["wall"])[:3]
    print("      classes: " + "; ".join(f"{k.split('.')[-1]} {v['wall']:.0f} s ({v['tests']} tests)" for k, v in cl))

print("\n== 6. EVERY git PROCESS OF PASS 3 (git's own trace, all nesting levels)")
g = load("trace3-git-summary.json")
sig = g["signatures"]
walks = [v for s, v in sig.items() if s.startswith("git log ") and ("--full-history" in s or "--first-parent" in s)]
wn, ws = sum(v["n"] for v in walks), sum(v["total_s"] for v in walks)
t3 = totals[2]
print(f"   {g['git_processes']} git processes; {g['leaf_seconds']:.0f} s in the subcommands that start no other process")
print(f"   the two per-file history walks (git log --full-history, git log --first-parent): {wn} processes, {ws:.0f} s on git's own clock"
      f" = {100*ws/t3:.1f}% of pass 3's {t3:.0f} s wall")
for s in ("git log --format --full-history", "git log --first-parent --format"):
    v = sig[s]
    print(f"      {s:<34} n={v['n']:6d}  {v['total_s']:7.1f} s  mean {1000*v['mean_s']:.1f} ms  max {1000*v['max_s']:.0f} ms")
print(f"   as the Python caller sees a walk (about 40 ms, probe-outputs.txt: bin/status 48 walks in 1.87 s, bin/sync 24 in 1.00 s): "
      f"{wn} x 40 ms = {wn*0.040:.0f} s = {100*wn*0.040/t3:.0f}% of the wall (an estimate)")
print(f"   per run of bin/status: 24 sources x 2 walks; of bin/sync: 24 x 1 walk (probe-outputs.txt). so --first-parent walks / 24 = "
      f"{sig['git log --first-parent --format']['n']/24:.0f} bin/status runs, and (full-history walks - first-parent walks) / 24 = "
      f"{(sig['git log --format --full-history']['n']-sig['git log --first-parent --format']['n'])/24:.0f} bin/sync runs in one gate run (derived)")
print("   other git by subcommand (inclusive = contains the processes it started):")
for c, v in list(g["by_subcommand"].items())[:7]:
    print(f"      git {c:<13} n={v['n']:6d}  {v['total_s']:7.1f} s{'  (inclusive)' if v['inclusive'] else ''}")

p4 = os.path.join(HERE, "pass4-commit-graph.json")
if os.path.exists(p4):
    d4 = load("pass4-commit-graph.json")
    r4 = {r["gate"]: r for r in d4["rows"]}
    t4 = sum(r["wall_s"] for r in d4["rows"])
    print("\n== 7. THE ONE ENVIRONMENT CHANGE: the same commit, a clone with a commit-graph file (git commit-graph write --reachable)")
    print(f"   pass4 (commit-graph)               {t4:8.1f} s = {t4/60:5.2f} min   vs the three passes without it: mean {mt:.1f} s;"
          f" saved {mt-t4:.0f} s = {100*(mt-t4)/mt:.1f}%   (the without-passes spread is {max(totals)-min(totals):.0f} s)")
    print(f"   {'gate':<34}{'mean 1-3':>9}{'pass4':>9}{'saved':>8}{'saved %':>9}")
    for g_ in sorted(rows[0], key=lambda x: -rows[0][x]["wall_s"]):
        if not rows[0][g_].get("ran"):
            continue
        m = statistics.mean(rw[g_]["wall_s"] for rw in rows)
        if m < 5:
            continue
        a = r4[g_]["wall_s"]
        print(f"   {g_:<34}{m:9.1f}{a:9.1f}{m-a:8.1f}{100*(m-a)/m:8.1f}%")
    c4, c1 = d4["counts"], passes[0]["counts"]
    same = c4["tests_sh_summary"] == c1["tests_sh_summary"] and c4["unittest_n"] == c1["unittest_n"]
    rc_ok = all(r.get("rc") == 0 for r in d4["rows"] if r.get("ran"))
    print(f"   verdicts and counts: tests.sh summary {c4['tests_sh_summary']} vs {c1['tests_sh_summary']}; the ten suite counts equal: "
          f"{c4['unittest_n'] == c1['unittest_n']}; every gate command exited 0: {rc_ok}  ->  unchanged: {same and rc_ok}")
