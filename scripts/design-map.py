import json
import os
import re
import sys
from collections import defaultdict

DESIGN = "Backroom/Core/Shared/Design.swift"
SCREENS = ("Backroom/Views", "Backroom/Core")
DOC = "docs/DESIGN-MAP.md"
SHARED = ("Page", "List", "Control", "Line", "Space", "Corner", "TextSize")
USE = re.compile(r"\bDesign\.([A-Z]\w*)\.([a-z]\w*)\b")
TYPE = re.compile(r"\b(?:struct|class|enum|extension|actor)\s+([A-Z]\w*)")
KINDS = (
    ("font", re.compile(r"\.system\(size:|ofSize:")),
    ("corner", re.compile(r"cornerRadius")),
    ("padding", re.compile(r"\.padding\(|\.safeAreaPadding\(|\.contentMargins\(|EdgeInsets\(")),
    ("spacing", re.compile(r"spacing:|Spacing\(")),
    ("size", re.compile(r"\.frame\(")),
)


def read_design(path):
    groups = {}
    order = []
    group = None
    for line in open(path, encoding="utf-8"):
        m = re.match(r"\s{4}enum (\w+) \{", line)
        if m:
            group = m.group(1)
            groups[group] = {}
            order.append(group)
            continue
        m = re.match(r"\s+static let (\w+): CGFloat = (-?[\d.]+)", line)
        if m and group:
            groups[group][m.group(1)] = m.group(2)
    return order, groups


def blank(text):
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


def owners(text):
    spans = []
    stack = []
    pending = None
    depth = 0
    for i, c in enumerate(text):
        if c == "{":
            if pending is not None:
                stack.append((pending, depth, i))
                pending = None
            depth += 1
        elif c == "}":
            depth -= 1
            if stack and stack[-1][1] == depth:
                name, _, start = stack.pop()
                spans.append((start, i, name))
        else:
            m = TYPE.match(text, i) if c in "secia" and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] == "_")) else None
            if m:
                pending = m.group(1)
    return spans


def owner_at(spans, pos):
    best = None
    for start, end, name in spans:
        if start <= pos <= end and (best is None or start > best[0]):
            best = (start, name)
    return best[1] if best else ""


def kind_of(line):
    for name, pattern in KINDS:
        if pattern.search(line):
            return name
    return "constant" if re.search(r"\blet\s+\w+\s*:\s*CGFloat\s*=", line) else "other"


def collect(root, folders):
    order, groups = read_design(os.path.join(root, DESIGN))
    uses = defaultdict(list)
    for folder in folders:
        collect_folder(os.path.join(root, folder), uses)
    return order, groups, uses


def collect_folder(base, uses):
    for dirpath, dirs, files in os.walk(base):
        dirs.sort()
        for name in sorted(files):
            if not name.endswith(".swift") or name == "Design.swift":
                continue
            path = os.path.join(dirpath, name)
            rel = os.path.relpath(path, base)
            raw = open(path, encoding="utf-8").read()
            text = blank(raw)
            spans = owners(text)
            for m in USE.finditer(text):
                line_no = raw.count("\n", 0, m.start()) + 1
                start = raw.rfind("\n", 0, m.start()) + 1
                end = raw.find("\n", m.start())
                line = raw[start:end if end >= 0 else len(raw)].strip()
                uses[(m.group(1), m.group(2))].append({
                    "screen": rel.split(os.sep)[0] if os.sep in rel else "App",
                    "file": rel,
                    "line": line_no,
                    "view": owner_at(spans, m.start()) or name[:-6],
                    "kind": kind_of(line),
                    "code": line,
                })


def num(v):
    f = float(v)
    return str(int(f)) if f == int(f) else v


def markdown(order, groups, uses):
    shared = [g for g in order if g in SHARED]
    screens = [g for g in order if g not in shared]
    out = ["# Design map", "",
           "Every padding, spacing, corner radius, font size and frame size in the app screens, from "
           "`Backroom/Core/Shared/Design.swift`. Written by `scripts/design-map.py --write`; the gate fails when it "
           "is out of date. The Now Playing port and Chroma keep their own numbers.", ""]
    total = sum(len(v) for v in uses.values())
    out += [f"{sum(len(groups[g]) for g in order)} values, {total} uses.", "", "## Shared values", ""]
    for g in shared:
        out += [f"### {g}", "", "| Name | Value | Uses | Screens |", "|---|---|---|---|"]
        for name, value in groups[g].items():
            us = uses.get((g, name), [])
            screens_used = sorted({u["screen"] for u in us})
            out.append(f"| `Design.{g}.{name}` | {num(value)} | {len(us)} | {', '.join(screens_used) or 'unused'} |")
        out.append("")
    out += ["## By screen and view", ""]
    by_screen = defaultdict(lambda: defaultdict(list))
    for (g, name), us in uses.items():
        for u in us:
            by_screen[u["screen"]][(u["file"], u["view"])].append((u["line"], g, name, u))
    for screen in sorted(by_screen):
        own = groups.get(screen, {})
        out += [f"### {screen}", ""]
        if own:
            out.append(f"{len(own)} values of its own (`Design.{screen}`).")
            out.append("")
        for (file, view) in sorted(by_screen[screen]):
            out.append(f"**{view}** (`{file}`)")
            out.append("")
            for line, g, name, u in sorted(by_screen[screen][(file, view)], key=lambda t: t[0]):
                out.append(f"- {u['kind']} {num(groups[g][name])}: `Design.{g}.{name}` (line {line})")
            out.append("")
    unused = [(g, n) for g in order for n in groups[g] if not uses.get((g, n))]
    if unused:
        out += ["## Unused values", ""]
        out += [f"- `Design.{g}.{n}`" for g, n in unused]
        out.append("")
    return "\n".join(out)


def as_json(order, groups, uses):
    return [{"group": g, "name": n, "value": float(v), "uses": uses.get((g, n), [])}
            for g in order for n, v in groups[g].items()]


def main():
    args = sys.argv[1:]
    root = os.environ.get("DESIGN_MAP_ROOT", ".")
    order, groups, uses = collect(root, SCREENS)
    if "--json" in args:
        print(json.dumps(as_json(order, groups, uses), indent=1))
        return 0
    text = markdown(order, groups, uses)
    doc = os.path.join(root, DOC)
    if "--write" in args:
        with open(doc, "w", encoding="utf-8") as f:
            f.write(text)
        return 0
    current = open(doc, encoding="utf-8").read() if os.path.exists(doc) else ""
    if current != text:
        print(f"{DOC} is out of date with Design.swift and the screens that use it. Run: python3 scripts/design-map.py --write")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
