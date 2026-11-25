#!/usr/bin/env python3
import os, pathlib, sys
root = pathlib.Path(os.environ.get("AMR_GUARD_ROOT") or pathlib.Path(__file__).resolve().parent.parent) / "AppleMusicReplica"
bad = []
for path in root.rglob("*.swift"):
    if "MCUI" in path.parts:
        continue
    lines = path.read_text().split("\n")
    for idx, line in enumerate(lines):
        stripped = line.strip()
        if not (stripped.startswith("ListActionSection(") or stripped.startswith("ListActionSection {")):
            continue
        j = idx - 1
        while j >= 0 and (lines[j].strip() == "" or lines[j].strip().startswith("if ")):
            j -= 1
        if j >= 0 and lines[j].strip() == "}" and "boxAboveAction" not in lines[j + 1]:
            bad.append(f"{path.relative_to(root.parent)}:{idx + 1}")
if bad:
    print("A box directly above a ListActionSection takes .boxAboveAction() (half gap to the button):")
    print("\n".join(bad))
    sys.exit(1)
