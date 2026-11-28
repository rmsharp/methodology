import pathlib, re, subprocess, sys
tip, main, root = sys.argv[1], sys.argv[2], pathlib.Path(sys.argv[3])
def run(trim, cwd, rel):
    p = subprocess.run([sys.executable, "-I", trim, "--file", rel, "--cut", "3", "--today", "2026-11-28"],
                       cwd=str(cwd), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    codes = re.findall(r"^\s*\[([A-Z0-9_]+)\]", p.stdout, re.M)
    return p.returncode, codes
same = diff = 0
for d in sorted(root.iterdir()):
    for rel in ("CHANGELOG.md", "HANDOFFS.md", "methodology/CHANGELOG.md", "methodology/HANDOFFS.md"):
        if not (d / rel).is_file(): continue
        a, ca = run(tip, d, rel); b, cb = run(main, d, rel)
        extra = [c for c in ca if c not in cb]; gone = [c for c in cb if c not in ca]
        same += a == b; diff += a != b
        stop = [c for c in ca if c not in ("TRIGGER_READ","TRIGGER_BYTES","SRF","L1_OK","L2_OK","L3_OK","CUT_STRADDLES_DAY","FRONTMATTER_FIELD_ABSENT")][:2]
        print("%-26s %-26s tip rc=%d main rc=%d %s | stops/ends at %s | codes only in tip: %s, only in main: %s" % (d.name, rel, a, b, "same" if a == b else "DIFFERENT", stop, extra, gone))
print("same exit code: %d, different: %d" % (same, diff))
