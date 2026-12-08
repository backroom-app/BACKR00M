#!/usr/bin/env python3
import pathlib
import re
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "AppleMusicReplica")
SKIP = ("Views/MCUI/", "Views/MCUIHost/", "Views/NowPlaying/", "Views/Settings/Chroma/", "Vitrine/", "Views/Shared/HandIcons.swift")
CALLS = {"Label", "Button", "Menu", "ContentUnavailableView", "Tab"}
IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_.]*$")


def caller(text, at):
    j = at
    while j > 0 and text[j - 1] in " \t":
        j -= 1
    m = IDENT.search(text[:j])
    return m.group(0).split(".")[-1] if m else ""


def icon_spots(text):
    spots = []
    stack = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if text.startswith("//", i):
            i = text.find("\n", i)
            i = n if i < 0 else i
            continue
        if text.startswith("/*", i):
            i = text.find("*/", i)
            i = n if i < 0 else i + 2
            continue
        if c == '"':
            triple = text.startswith('"""', i)
            i += 3 if triple else 1
            while i < n:
                if text[i] == "\\" and i + 1 < n and text[i + 1] == "(":
                    depth = 1
                    i += 2
                    while i < n and depth:
                        depth += {"(": 1, ")": -1}.get(text[i], 0)
                        i += 1
                    continue
                if text[i] == "\\":
                    i += 2
                    continue
                if triple and text.startswith('"""', i):
                    i += 3
                    break
                if not triple and text[i] == '"':
                    i += 1
                    break
                i += 1
            continue
        if c == "(":
            stack.append(caller(text, i))
        elif c in "[{":
            stack.append("")
        elif c in ")]}":
            if stack:
                stack.pop()
        elif text.startswith("systemImage:", i) and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] == "_")):
            if stack and stack[-1] in CALLS:
                spots.append(i)
        i += 1
    return spots


def rewrite(text):
    for at in reversed(icon_spots(text)):
        text = text[:at] + "icon:" + text[at + len("systemImage:"):]
    text = text.replace("UIImage(systemName:", "UIImage.icon(systemName:")
    text = re.sub(r"(?<![A-Za-z0-9_.])Image\(systemName:", "Image(icon:", text)
    return text


changed = 0
for path in sorted(ROOT.rglob("*.swift")):
    rel = path.relative_to(ROOT).as_posix()
    if any(rel.startswith(s) or rel == s for s in SKIP):
        continue
    old = path.read_text()
    new = rewrite(old)
    if new != old:
        path.write_text(new)
        changed += 1
print("files changed:", changed)
