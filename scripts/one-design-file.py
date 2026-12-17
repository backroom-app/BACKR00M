import os
import re
import sys
from collections import Counter

EXEMPT = ("Views/MCUI/", "Views/MCUIHost/", "Views/MusicNP/", "Views/Settings/Chroma/")
NUM = re.compile(r"(?<![\w.])\d+(?:\.\d+)?(?![\w.])")
CALLS = (".padding(", ".safeAreaPadding(", ".contentMargins(", ".listRowSpacing(", ".listSectionSpacing(",
         ".frame(", "EdgeInsets(", ".cornerRadius(", ".lineSpacing(")
LABELS = (r"spacing:\s*-?", r"cornerRadius:\s*", r"\.system\(size:\s*", r"ofSize:\s*")
CONSTANT = re.compile(r"\blet\s+\w+\s*:\s*CGFloat\s*=\s*-?")
FRAME_KEY = re.compile(r"\b(width|height|minWidth|maxWidth|minHeight|maxHeight|idealWidth|idealHeight)\s*:\s*-?$")
MOTION = re.compile(r"(?i)(duration|delay|damping|response|bounce|stiffness|mass|omega|velocity|speed|scale|ratio|"
                    r"opacity|alpha|dim|progress|threshold|slop|distance|zone|pull|overshoot|tail|settle|blur|"
                    r"fraction|phi|span|flick|fade|lift|arm|zPosition)")


def blank_strings(text):
    out = list(text)
    i, n = 0, len(text)
    while i < n:
        if text.startswith("//", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
        elif text[i] == '"':
            j = i + 1
            while j < n and text[j] not in '"\n':
                j += 2 if text[j] == "\\" else 1
            for k in range(i + 1, min(j, n)):
                out[k] = " "
            i = j + 1
        else:
            i += 1
    return "".join(out)


def closing(text, start):
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "(":
            depth += 1
        elif text[i] == ")":
            depth -= 1
            if depth == 0:
                return i
    return len(text)


def sites(text):
    found = set()
    for call in CALLS:
        for m in re.finditer(re.escape(call), text):
            start = m.end() - 1
            inner = text[start + 1:closing(text, start)]
            for nm in NUM.finditer(inner):
                if call == ".frame(" and not FRAME_KEY.search(re.split(r"[,(]", inner[:nm.start()])[-1]):
                    continue
                found.add((start + 1 + nm.start(), nm.group()))
    for pattern in LABELS:
        for m in re.finditer(pattern, text):
            nm = NUM.match(text, m.end())
            if nm:
                found.add((m.end(), nm.group()))
    for m in CONSTANT.finditer(text):
        nm = NUM.match(text, m.end())
        if nm and not MOTION.search(m.group()):
            found.add((m.end(), nm.group()))
    for pos, value in sorted(found):
        if float(value) == 0:
            continue
        before = text[:pos].rstrip()[-1:]
        after = text[pos + len(value):].lstrip()[:1]
        if before in ("*", "/") or after in ("*", "/"):
            continue
        yield pos


def scan(root):
    current = Counter()
    for dirpath, dirs, files in os.walk(root):
        dirs.sort()
        for name in sorted(files):
            if not name.endswith(".swift") or name == "Design.swift":
                continue
            path = os.path.join(dirpath, name)
            if any(part in path for part in EXEMPT):
                continue
            raw = open(path, encoding="utf-8").read()
            for pos in sites(blank_strings(raw)):
                start = raw.rfind("\n", 0, pos) + 1
                end = raw.find("\n", pos)
                line = raw[start:end if end >= 0 else len(raw)].strip()
                current[f"{path}\t{line}"] += 1
    return current


def main():
    args = sys.argv[1:]
    write = "--write-baseline" in args
    args = [a for a in args if a != "--write-baseline"]
    roots = args if args else ["Backroom/Views", "Backroom/Core"]
    baseline = os.environ.get("ONE_DESIGN_BASELINE", "scripts/one-design-file.baseline")
    current = Counter()
    for root in roots:
        if not os.path.isdir(root):
            print(f"{root}: no such folder, so no number was read")
            return 1
        if not any(name.endswith(".swift") for _, _, files in os.walk(root) for name in files):
            print(f"{root}: no Swift files, so no number was read")
            return 1
        current += scan(root)
    if write:
        with open(baseline, "w", encoding="utf-8") as out:
            for key in sorted(current.elements()):
                out.write(key + "\n")
        return 0
    allowed = Counter()
    if os.path.exists(baseline):
        with open(baseline, encoding="utf-8") as f:
            allowed = Counter(line.rstrip("\n") for line in f if line.strip())
    new = current - allowed
    if new:
        print("Padding, spacing, corner radius, font size and frame size numbers live in "
              "Backroom/Core/Shared/Design.swift: add the value there (under its screen) and use Design.<Screen>.<name>. "
              "See docs/DESIGN-MAP.md.")
        for key in sorted(new.elements()):
            print(key)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
