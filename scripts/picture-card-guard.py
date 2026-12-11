import re
import subprocess
import sys

root = sys.argv[1] if len(sys.argv) > 1 else "."
files = subprocess.run(["git", "-C", root, "ls-files", "Backroom/*.swift"], capture_output=True, text=True).stdout.split()
exempt = ("/" + "MC" + "UI/", "Chroma", "Debug/")
problems = []


def matching(text, start, opener, closer):
    depth = 0
    at = start
    while at < len(text):
        if text[at] == opener:
            depth += 1
        elif text[at] == closer:
            depth -= 1
            if depth == 0:
                return at
        at += 1
    return len(text) - 1


def line_of(text, at):
    return text.count("\n", 0, at) + 1


def art_calls(text, start, end):
    for match in re.finditer(r'(ArtworkView|SocialCover)\(', text[start:end]):
        open_at = start + match.end() - 1
        close_at = matching(text, open_at, "(", ")")
        yield start + match.start(), text[open_at:close_at + 1]


for name in files:
    if any(part in name for part in exempt):
        continue
    text = open(f"{root}/{name}").read()
    if not name.endswith("Shared/Picture.swift"):
        for match in re.finditer(r'\.(inBox|inCard)\(', text):
            problems.append(f"{name}:{line_of(text, match.start())}\tart in a box uses PictureFit.card, not .{match.group(1)}")
    for match in re.finditer(r'\bPictureCard\(|\bPictureColumnCard\b', text):
        at = match.end()
        if text[at - 1] == "(":
            at = matching(text, at - 1, "(", ")") + 1
        brace = text.find("{", at)
        if brace < 0 or text[at:brace].strip():
            continue
        end = matching(text, brace, "{", "}")
        for call_at, call in art_calls(text, brace, end):
            if "fit: .card" not in call:
                problems.append(f"{name}:{line_of(text, call_at)}\tart in a picture card uses fit: .card")

rows = {
    "Backroom/Views/Settings/SettingRow.swift": r'static var artFit: PictureFit \{ \.card \}',
    "Backroom/Views/History/HistoryPieces.swift": r'size: VersionRow\.side, fit: \.card\)',
    "Backroom/Views/History/PlaylistHistoryView.swift": r'Picture\.corner\(Self\.side, \.card\)',
}
for name, needed in rows.items():
    if not re.search(needed, open(f"{root}/{name}").read()):
        problems.append(f"{name}\tart in a list-box row uses PictureFit.card")

if problems:
    print("Pictures in boxes follow one rule (Picture.card, PictureFit.card): the box's corner is the picture's corner plus the padding.")
    print("\n".join(problems))
    sys.exit(1)
