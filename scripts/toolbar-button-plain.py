import os
import re
import sys
from collections import Counter
from pathlib import Path

STYLING = re.compile(r"\.(fontWeight|font|bold|padding|frame|buttonStyle|controlSize|foregroundStyle|foregroundColor|imageScale|labelStyle)\(")
ITEM = re.compile(r"\bToolbarItem(Group)?\s*\(")
EXEMPT = ("/Views/MCUI/", "/Views/MCUIHost/", "/Chroma/")


def blocks(text):
    for m in ITEM.finditer(text):
        start = text.find("{", m.end())
        if start < 0:
            continue
        depth = 0
        for end in range(start, len(text)):
            if text[end] == "{":
                depth += 1
            elif text[end] == "}":
                depth -= 1
                if depth == 0:
                    yield start, end
                    break


def sites(root):
    found = []
    for path in sorted(Path(root).rglob("*.swift")):
        name = str(path)
        if any(part in name for part in EXEMPT):
            continue
        text = path.read_text(errors="replace")
        lines = text.splitlines()
        seen = set()
        for start, end in blocks(text):
            for m in STYLING.finditer(text, start, end):
                number = text.count("\n", 0, m.start()) + 1
                if number in seen:
                    continue
                seen.add(number)
                found.append((name, number, lines[number - 1].strip()))
    return found


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    root = args[0] if args else "Backroom"
    baseline = Path(os.environ.get("TOOLBAR_PLAIN_BASELINE", "scripts/toolbar-button-plain.baseline"))
    found = sites(root)
    keys = [f"{name}\t{text}" for name, _, text in found]
    if "--write-baseline" in sys.argv:
        baseline.write_text("".join(k + "\n" for k in sorted(keys)))
        return 0
    allowed = Counter(line for line in baseline.read_text().splitlines() if line) if baseline.exists() else Counter()
    new = []
    for (name, number, text), key in zip(found, keys):
        if allowed[key] > 0:
            allowed[key] -= 1
        else:
            new.append(f"{name}:{number}\t{text}")
    if new:
        print("Top-bar buttons all look the same because iOS draws them: no font, weight, padding, size, style or color on anything in a ToolbarItem (icons use TopBarButton / TopBarMenu).")
        print("\n".join(new))
        return 1
    return 0


sys.exit(main())
