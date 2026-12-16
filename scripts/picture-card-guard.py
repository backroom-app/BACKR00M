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
    owner = name.endswith(("Shared/Picture.swift", "Shared/ArtworkView.swift", "Shared/PictureCardLooks.swift"))
    if not owner:
        for match in re.finditer(r'\bPicture\.card\(', text):
            problems.append(f"{name}:{line_of(text, match.start())}\tread a picture card's padding and corners from its PictureCardLook (look.nest), not Picture.card")
    if not name.endswith("Shared/PictureCardLooks.swift"):
        for match in re.finditer(r'\bPictureCardLook\(', text):
            problems.append(f"{name}:{line_of(text, match.start())}\tevery PictureCardLook lives in Shared/PictureCardLooks.swift")
    if not name.endswith("Shared/ArtworkView.swift"):
        for match in re.finditer(r'\b(PictureCard|PictureColumnCard)\((?!look: )', text):
            problems.append(f"{name}:{line_of(text, match.start())}\t{match.group(1)} takes look: (a PictureCardLook)")
        for match in re.finditer(r'\.pictureBoxRow\((?!\.[a-z]\w*\s*,)', text):
            problems.append(f"{name}:{line_of(text, match.start())}\tpictureBoxRow takes a PictureCardLook (.name)")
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
    "Backroom/Views/History/HistoryPieces.swift": r'size: PictureCardLook\.historyRow\.side, fit: \.card\)',
    "Backroom/Views/History/PlaylistHistoryView.swift": r'Picture\.corner\(Self\.side, \.card\)',
}
for name, needed in rows.items():
    if not re.search(needed, open(f"{root}/{name}").read()):
        problems.append(f"{name}\tart in a list-box row uses PictureFit.card")

docs = subprocess.run([sys.executable, f"{root}/scripts/picture-cards.py", root, "--check"], capture_output=True, text=True)
if docs.returncode != 0:
    problems.append(docs.stdout.strip() or docs.stderr.strip())

if problems:
    print("Pictures in boxes take every value from one PictureCardLook (Backroom/Views/Shared/PictureCardLooks.swift; all of them listed in docs/PICTURE-CARDS.md) and art in them uses PictureFit.card.")
    print("\n".join(problems))
    sys.exit(1)
