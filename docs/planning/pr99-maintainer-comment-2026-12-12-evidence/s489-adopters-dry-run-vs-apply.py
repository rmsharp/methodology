#!/usr/bin/env python3
"""Does the migration tool's dry run say what its apply then does, on the 12 real adopter projects?

For pull request 99's two new commits on `bin/migrate-layout`: the dry run now rehearses the commit in a clone and names every
move an apply would roll back (the rename floor), and the move re-aims the links in a ledger's header. This script runs both
the tool BEFORE those commits (a90490cc) and the tool AFTER them (the branch head) over each adopter, each in a --no-local
CLONE of its committed HEAD (nothing in a real tree is read through its working directory, written or run):

  1. clone, set a throwaway identity, leave the adopter's own hooks off (a hook's verdict is not what is measured here);
  2. if bin/status (the branch's) reads a TRACKED file not current, run the branch's bin/sync and commit it (--force if the sync
     alone refuses, and say so), as the migration itself asks;
  3. dry run with the old tool and with the new one (--json), timed;
  4. apply with the new tool (--apply --skip-checks --json; with --checks the tool's own before-and-after checks run, and an exit 4
     there means a check differed), in the same clone;
  5. one row: whether the new dry run's warning list is exactly what the apply rolled back on, how many ledger-header links it
     named and how many header lines the applied commit changed, and what the old dry run said.

    python3 s489-adopters-dry-run-vs-apply.py --tools <a checkout of the branch head> --work <scratch dir> [--only NAME ...]

Output: <work>/rows.json and a table on stdout. Nothing it writes leaves --work.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True

DEV = Path.home() / "Development"
ADOPTERS = ["model_project_constructor", "feedback-loop-comparison", "nprcgenekeepr", "mts-system", "vscode_quarto_ext",
            "Philippians", "airqino", "chat_verification", "church_growth", "dalia_martinez_funeral", "claude_work", "wsfct"]
OLD = "a90490cc"
ANSI = re.compile(r"\x1b\[[0-9;]*m")
TRAILER = "Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>"


def sh(args, cwd=None, timeout=1800):
    try:
        r = subprocess.run(args, cwd=str(cwd) if cwd else None, capture_output=True, text=True, timeout=timeout)
        return r.returncode, ANSI.sub("", r.stdout + r.stderr)
    except subprocess.TimeoutExpired:
        return "timeout", ""
    except OSError as e:
        return "error", str(e)


def git(clone, *args):
    return sh(["git", "-C", str(clone), "-c", "commit.gpgsign=false", *args], timeout=600)


def not_current(tools, project):
    code, out = sh([sys.executable, "-B", str(tools / "bin" / "status"), str(project)])
    lines = out.splitlines()
    head = next((i for i, line in enumerate(lines) if line.startswith("Project ")), None)
    if code != 0 or head is None:
        return None
    h = lines[head]
    c1, c2, c3 = h.index("File"), h.index("Disposition"), h.index("Status")
    bad = []
    for line in lines[head + 1:]:
        if not line.strip():
            break
        if line[c2:c3].strip() == "tracked" and line[c3:].strip() != "current":
            bad.append(line[c1:c2].strip())
    return bad


def run_json(tool, project, *args, timeout=1800):
    t0 = time.time()
    code, out = sh([sys.executable, "-B", str(tool), str(project), "--json", *args], timeout=timeout)
    try:
        rep = json.loads(out)
    except ValueError:
        rep = {"status": "unparseable", "raw": out[-300:]}
    return code, rep, round(time.time() - t0, 1)


def run_one(name, tools, old_tools, work, checks=False):
    row = {"adopter": name}
    src = DEV / name
    clone = work / name
    code, out = sh(["git", "clone", "-q", "--no-local", str(src), str(clone)])
    if code != 0:
        row["note"] = "clone failed: " + out.strip()[-120:]
        return row
    git(clone, "config", "user.email", "evidence@example.com")
    git(clone, "config", "user.name", "evidence")
    bad = not_current(tools, clone)
    row["sync"] = "not needed"
    if bad is None:
        row["sync"] = "bin/status could not read it"
    elif bad:
        c1, o1 = sh([sys.executable, "-B", str(tools / "bin" / "sync"), str(clone)])
        forced = c1 != 0
        if forced:
            c1, o1 = sh([sys.executable, "-B", str(tools / "bin" / "sync"), str(clone), "--force"])
        if c1 != 0:
            row["sync"] = "FAILED: " + o1.strip()[-120:]
        else:
            git(clone, "add", "-A")
            git(clone, "commit", "-q", "--no-verify", "-m", "sync the methodology files before the layout migration\n\n" + TRAILER)
            row["sync"] = "committed%s (%d file(s) were not current)" % (" with --force" if forced else "", len(bad))
    c_old, old, t_old = run_json(old_tools / "bin" / "migrate-layout", clone)
    c_new, new, t_new = run_json(tools / "bin" / "migrate-layout", clone)
    row["old_dry"] = {"exit": c_old, "status": old.get("status"), "seconds": t_old}
    check = new.get("rename_check") or {}
    links = new.get("ledger_links") or []
    row["new_dry"] = {"exit": c_new, "status": new.get("status"), "seconds": t_new, "check_ran": check.get("ran"),
                      "weak": check.get("weak", []), "header_links": len(links), "files": sorted({c["file"] for c in links}),
                      "links": [[c["file"], c["line"], c["from"], c["to"]] for c in links]}
    row["refusals"] = [r["code"] for r in new.get("refusals", [])]
    if new.get("status") != "ok":
        row["apply"] = "not run (the plan is %s)" % new.get("status")
        return row
    head = git(clone, "rev-parse", "HEAD")[1].strip()
    c_app, app, t_app = run_json(tools / "bin" / "migrate-layout", clone, "--apply", *(() if checks else ("--skip-checks",)), "--trailer", TRAILER, timeout=3600)
    row["apply"] = {"exit": c_app, "status": app.get("status"), "seconds": t_app}
    error = ((app.get("commit") or {}).get("error")) or ""
    weak = check.get("weak", [])
    row["agree"] = None
    if check.get("ran"):
        if weak:
            row["agree"] = c_app == 3 and ", ".join(weak) in error
        else:
            row["agree"] = not error.startswith("a moved file would fall below")
    if c_app == 0:
        changed = 0
        for led in ("CHANGELOG.md", "HANDOFFS.md"):
            dest = "methodology/" + led
            code, diff = git(clone, "diff", "-M", head, "HEAD", "--", led, dest)
            changed += sum(1 for ln in diff.splitlines() if ln.startswith("-") and not ln.startswith("---"))
        row["apply"]["ledger_lines_removed"] = changed
    return row


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tools", required=True, help="a checkout of the branch head")
    ap.add_argument("--work", required=True)
    ap.add_argument("--only", nargs="*")
    ap.add_argument("--checks", action="store_true", help="apply WITH the tool's before-and-after checks (the shard proofs run twice: slow)")
    a = ap.parse_args()
    tools, work = Path(a.tools).resolve(), Path(a.work).resolve()
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    old_tools = work / "_old-tools"
    old_tools.mkdir()
    p = subprocess.run("git -C %s archive %s | tar -x -C %s" % (tools, OLD, old_tools), shell=True)
    assert p.returncode == 0, "could not export the old tool"
    rows = []
    for name in (a.only or ADOPTERS):
        t0 = time.time()
        row = run_one(name, tools, old_tools, work, a.checks)
        row["total_seconds"] = round(time.time() - t0, 1)
        rows.append(row)
        print(json.dumps(row, ensure_ascii=False), flush=True)
        shutil.rmtree(work / name, ignore_errors=True)
    (work / "rows.json").write_text(json.dumps(rows, indent=1, ensure_ascii=False), encoding="utf-8")
    print("\nadopter                      new dry run                          warns  agree  header links  apply")
    for r in rows:
        nd, ap_ = r.get("new_dry", {}), r.get("apply")
        print("%-28s %-36s %-6s %-6s %-13s %s" % (
            r["adopter"], "%s exit %s %ss" % (nd.get("status"), nd.get("exit"), nd.get("seconds")),
            len(nd.get("weak", [])) if nd else "-", r.get("agree"), nd.get("header_links", "-") if nd else "-",
            ap_ if isinstance(ap_, str) else ("%s exit %s" % (ap_["status"], ap_["exit"]) if ap_ else "-")))


if __name__ == "__main__":
    main()
