"""Blocker 5, end to end: does close_out_report.py's --hook still block an unreported close-out after a REAL
bin/migrate-layout --apply? Read-only on the repository: the project is a temporary copy of the migrate suite's base
project (built by the real bin/sync from this checkout's starter-kit/).

Usage:  python3 hook_after_migrate.py <methodology checkout>
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(sys.argv[1]).resolve()
sys.path.insert(0, str(REPO / "tools"))
sys.dont_write_bytecode = True
import test_close_out_report as C  # noqa: E402  (LEDGER, the receipt template its hook tests use)
import test_migrate_layout as M  # noqa: E402  (base_project, run_migrate, commit_all)


def hook(tool, project, event, msg=None):
    p = {"session_id": "sess-1", "transcript_path": "/x", "cwd": str(project), "hook_event_name": event}
    if event == "SessionStart":
        p["source"] = "startup"
    else:
        p.update({"prompt_id": "p", "permission_mode": "default", "stop_hook_active": False,
                  "background_tasks": [], "session_crons": [], "last_assistant_message": msg})
    r = subprocess.run([sys.executable, "-B", str(tool), "--hook"], cwd=str(project), input=json.dumps(p),
                       capture_output=True, text=True)
    return r.returncode, r.stdout.strip()


with tempfile.TemporaryDirectory(prefix="hook-after-migrate-") as td:
    project = Path(td) / "adopter"
    shutil.copytree(M.base_project(), project, symlinks=True)
    (project / "HANDOFFS.md").write_text(C.LEDGER.format(status="pending"), encoding="utf-8")
    M.commit_all(project, "a pending receipt")
    r = M.run_migrate(project, "--apply")
    print("python", "%d.%d.%d" % sys.version_info[:3])
    print("migrate-layout --apply: exit", r.returncode, r.report["status"])
    tool = project / "methodology" / "close_out_report.py"
    if len(sys.argv) > 2:  # the positive control: another copy of the tool in the moved place
        shutil.copyfile(sys.argv[2], str(tool))
        M.commit_all(project, "another copy of the tool")
        print("tool replaced by", sys.argv[2])
    ledger = project / "methodology" / "HANDOFFS.md"
    print("moved tool exists:", tool.is_file(), "| moved ledger exists:", ledger.is_file(),
          "| root ledger exists:", (project / "HANDOFFS.md").exists())
    print("SessionStart:", hook(tool, project, "SessionStart"))
    ledger.write_text(C.LEDGER.format(status="complete"), encoding="utf-8")
    M.commit_all(project, "close-out")
    code, out = hook(tool, project, "Stop", "Done.")
    blocked = bool(out) and json.loads(out).get("decision") == "block"
    names_moved = ("methodology/HANDOFFS.md" in out)
    print("Stop with 'Done.': exit", code, "| blocked:", blocked, "| names methodology/HANDOFFS.md:", names_moved)
    print("VERDICT:", "OK, the hook blocks after a real move and names the moved ledger" if blocked and names_moved
          else "DEFECT, the hook is silent or names the wrong ledger after a real move")
