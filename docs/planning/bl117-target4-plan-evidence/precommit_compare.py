#!/usr/bin/env python3
"""What `quality_ratchet.py --precommit` would say about the prototype's manifest change: its own `compare()` on the
manifest before and after. Usage: precommit_compare.py <prototype clone root> (the prototype is its HEAD, the unpatched tree HEAD~1)."""
import importlib.util, json, subprocess, sys
root = sys.argv[1]
spec = importlib.util.spec_from_file_location("qr", f"{root}/starter-kit/quality_ratchet.py")
qr = importlib.util.module_from_spec(spec); sys.modules["qr"] = qr; spec.loader.exec_module(qr)
old = json.loads(subprocess.check_output(["git", "-C", root, "show", "HEAD~1:.quality-gates.json"]))
new = json.load(open(f"{root}/.quality-gates.json"))
refusals, warnings = qr.compare(old, new)
print(f"refusals: {len(refusals)}; warnings: {len(warnings)}")
for w in warnings:
    print("  " + w.split(" — ")[0])
