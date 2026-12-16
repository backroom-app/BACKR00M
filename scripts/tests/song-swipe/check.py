import os, re, sys

root = sys.argv[1]
SONG_ROWS = ["Views/Album/AlbumDetailView+Row.swift", "Views/History/HistorySongSection.swift",
             "Views/Settings/ArchiveView.swift"]
NOT_SONG_ROWS = {"Views/Settings/ModulesView.swift", "Views/Settings/Equalizer/EqualizerScreen.swift",
                 "Views/Settings/Equalizer/EqualizerPresetsScreen.swift", "Views/Settings/TrackerModuleBuilderView.swift"}
EXEMPT_FOLDERS = ("MCUI", "Chroma")
CHROME = "Views/Shared/ToolbarChrome.swift"
UP_NEXT = "Views/NowPlaying/UpNextList.swift"
fails = []


def read(rel):
    path = os.path.join(root, rel)
    if not os.path.isfile(path):
        fails.append(f"{rel} is missing")
        return ""
    with open(path, encoding="utf-8") as f:
        return f.read()


chrome = read(CHROME)
match = re.search(r"\n    func songSwipeActions\(.*?\n    }\n", chrome, re.S)
if not match:
    fails.append(f"{CHROME}: no shared songSwipeActions modifier")
else:
    parts = re.split(r"swipeActions\(edge: \.(\w+)", match.group(0))
    edges = {}
    for edge, rest in zip(parts[1::2], parts[2::2]):
        edges[edge] = rest
    if sorted(edges) != ["leading", "trailing"] or len(parts) != 5:
        fails.append(f"{CHROME}: songSwipeActions must set exactly one .leading and one .trailing swipe, found {sorted(edges)}")
    else:
        if "role: .destructive" not in edges["leading"] or "delete" not in edges["leading"]:
            fails.append(f"{CHROME}: swiping a song row right (the leading edge) must delete")
        if ".destructive" in edges["trailing"] or "add" not in edges["trailing"]:
            fails.append(f"{CHROME}: swiping a song row left (the trailing edge) must add to the queue, never delete")

for rel in SONG_ROWS:
    text = read(rel)
    if text and ".songSwipeActions(" not in text:
        fails.append(f"{rel}: song rows swipe only through .songSwipeActions")
    for line in text.splitlines():
        for raw in ("deleteSwipeAction", "iconSwipeAction", "swipeActions("):
            if raw in line and "songSwipeActions" not in line:
                fails.append(f"{rel}: song rows never use {raw} directly: {line.strip()}")

views = os.path.join(root, "Views")
for folder, _, files in os.walk(views):
    if any(part in EXEMPT_FOLDERS for part in folder.split(os.sep)):
        continue
    for name in files:
        if not name.endswith(".swift"):
            continue
        rel = os.path.relpath(os.path.join(folder, name), root)
        if rel == CHROME or rel in NOT_SONG_ROWS or rel in SONG_ROWS:
            continue
        with open(os.path.join(folder, name), encoding="utf-8") as f:
            for number, line in enumerate(f, 1):
                if re.search(r"\.(deleteSwipeAction|iconSwipeAction)\b", line):
                    fails.append(f"{rel}:{number}: rows outside the known non-song lists swipe through .songSwipeActions "
                                 f"(or list the file as not a song list): {line.strip()}")

up_next = read(UP_NEXT)
if up_next:
    for needed in ("SongSwipe.deleteReveal(", "SongSwipe.deleteOpens("):
        if needed not in up_next:
            fails.append(f"{UP_NEXT}: Up Next's swipe goes through {needed}...), so it deletes on a right swipe like every song row")
    if "-deleteRevealWidth" in up_next:
        fails.append(f"{UP_NEXT}: Up Next's delete is revealed by a right swipe, never a left one (-deleteRevealWidth)")

for line in fails:
    print(f"FAIL {line}")
sys.exit(1 if fails else 0)
