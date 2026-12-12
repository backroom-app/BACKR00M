import os
import re
import sys
from collections import Counter
from pathlib import Path

EXEMPT = ("/Views/MCUI/", "/Views/MCUIHost/", "/Chroma/")
IF_LET = re.compile(r"\bif\s+let\s+(\w+)\b")
WARNING = re.compile(r"\.foreground(?:Style|Color)\(\s*(?:Color)?\.(?:red|orange|yellow)\b")
BOTTOM_ROW = re.compile(r"\bfloatingNoticeRow\b")


def body(text, start):
    depth = 0
    i = start
    while i < len(text):
        c = text[i]
        if c in "([":
            depth += 1
        elif c in ")]":
            depth -= 1
        elif c == "{" and depth == 0:
            break
        i += 1
    else:
        return None
    level = 0
    for j in range(i, len(text)):
        if text[j] == "{":
            level += 1
        elif text[j] == "}":
            level -= 1
            if level == 0:
                return i, j
    return None


def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def sites(root):
    found = []
    for path in sorted(Path(root).rglob("*.swift")):
        name = str(path)
        if any(part in name for part in EXEMPT):
            continue
        text = path.read_text(errors="replace")
        lines = text.splitlines()
        seen = set()
        for m in IF_LET.finditer(text):
            span = body(text, m.end())
            if not span:
                continue
            inner = text[span[0]:span[1]]
            if not WARNING.search(inner):
                continue
            shown = re.search(r"\b(?:Text|Label)\(\s*" + re.escape(m.group(1)) + r"\s*[,)]", inner)
            if not shown:
                continue
            number = line_of(text, span[0] + shown.start())
            if number not in seen:
                seen.add(number)
                found.append((name, number, lines[number - 1].strip()))
        for m in BOTTOM_ROW.finditer(text):
            number = line_of(text, m.start())
            if number not in seen and not lines[number - 1].lstrip().startswith("func "):
                seen.add(number)
                found.append((name, number, lines[number - 1].strip()))
    return found


HOLDER = re.compile(r"(?:@Published\s+(?:private\(set\)\s+)?|static\s+)var\s+(\w+)\s*:\s*Notice\?")


def unshown(root):
    files = [p for p in sorted(Path(root).rglob("*.swift")) if not any(part in str(p) for part in EXEMPT)]
    views = "\n".join(p.read_text(errors="replace") for p in files if "/Views/" in "/" + str(p.relative_to(root)))
    found = []
    for path in files:
        text = path.read_text(errors="replace")
        for m in HOLDER.finditer(text):
            if not re.search(r"\." + re.escape(m.group(1)) + r"\b", views):
                found.append(f"{path}:{line_of(text, m.start())}\t{m.group(0)}")
    return found


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    root = args[0] if args else "Backroom"
    baseline = Path(os.environ.get("ONE_TOAST_BASELINE", "scripts/one-toast.baseline"))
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
    held = unshown(root)
    if held:
        print("A notice is held where no screen reads it (like the old WarningToast, Nov 26 to Dec 12: play failures went into "
              "it and nothing showed them). Show it with .toast($holder.name) or Toast.show, or drop the holder.")
        print("\n".join(held))
    if new:
        print("Notices are the shared glass toast (Toast.show or .toast($message), Views/Shared/Toast.swift): it slides in "
              "from the top and sits below the top bar. No warning-colored message shown inline that pushes the page down, "
              "and no notice row at the bottom.")
        print("\n".join(new))
    return 1 if new or held else 0


sys.exit(main())
