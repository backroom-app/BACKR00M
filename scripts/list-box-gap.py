#!/usr/bin/env python3
import os, pathlib, re, sys
root = pathlib.Path(os.environ.get("AMR_GUARD_ROOT") or pathlib.Path(__file__).resolve().parent.parent) / "Backroom"
exempt = {"AlbumActionRow.swift", "AlbumDetailView.swift", "AlbumDetailView+SongList.swift", "AlbumDetailView+Sections.swift"}
bad = []
for path in root.rglob("*.swift"):
    if "MCUI" in path.parts or path.name in exempt:
        continue
    text = path.read_text()
    for m in re.finditer(r"listSectionSpacing\(|boxAboveAction\(", text):
        bad.append(f"{path.relative_to(root.parent)}:{text.count(chr(10), 0, m.start()) + 1} sets its own box gap")
    grouped = len(re.findall(r"(?<!enum )(?<!struct )\b(Form|List)(\([^)]*\))? \{", text))
    if grouped > text.count(".listStyle(.plain)") + text.count(".listBoxGap()"):
        bad.append(f"{path.relative_to(root.parent)}: grouped list without .listBoxGap()")
if bad:
    print("Every grouped list uses one gap between boxes: .listBoxGap() (AlbumActionRow.swift):")
    print("\n".join(bad))
    sys.exit(1)
