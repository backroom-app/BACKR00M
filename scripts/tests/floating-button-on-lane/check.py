import os
import re
import sys

root = sys.argv[1]
skip = re.compile(r"/(MCUI|MCUIHost|Chroma|NowPlaying|Onboarding)(/|$)")
shared = ("BarAccessory.swift", "UniversalButton.swift", "SheetHeights.swift")
PLACE = re.compile(r"\.overlay\(\s*alignment:\s*\.bottom\w*|\.safeAreaInset\(\s*edge:\s*\.bottom|ZStack\(\s*alignment:\s*\.bottom\w*|\.safeAreaBar\(\s*edge:\s*\.bottom")
BUTTON = re.compile(r"\bButton\b|\bShareLink\b|\bMenu\b|DestructiveButton|buttonStyle")
found = False


def block_end(text, start):
    depth = 0
    started = False
    i = start
    while i < len(text):
        ch = text[i]
        if ch in "({[":
            depth += 1
            started = True
        elif ch in ")}]":
            depth -= 1
            if started and depth == 0:
                return i
        i += 1
    return len(text) - 1


def call_text(text, start):
    end = block_end(text, start)
    k = end + 1
    while True:
        m = re.match(r"\s*(\{|[a-zA-Z_]+:\s*\{)", text[k:])
        if not m:
            break
        end = block_end(text, k + m.end() - 1)
        k = end + 1
    return text[start:end + 1]


for top, dirs, names in os.walk(root):
    if skip.search(top.replace(os.sep, "/")):
        continue
    for name in names:
        if not name.endswith(".swift") or name in shared:
            continue
        path = os.path.join(top, name)
        with open(path) as f:
            text = f.read()
        for m in PLACE.finditer(text):
            body = call_text(text, text.index("(", m.start()))
            full = body
            for ident in set(re.findall(r"\b([a-z][A-Za-z0-9_]*)\b", body)):
                d = re.search(r"(var|func)\s+" + ident + r"\b[^{=]*\{", text)
                if d:
                    full += text[d.start():block_end(text, d.end() - 1) + 1]
            if BUTTON.search(full):
                found = True
                line = text.count("\n", 0, m.start()) + 1
                print(f"FAIL {os.path.relpath(path, root)}:{line}: a button floats at the bottom through its own {m.group(0).strip('.(')}, so it can sit on or behind the music bar or the tab bar: float it with .floatingUniversalButton / .floatingRowOverContent (or .barAccessory), which keeps it one gap above the bar on every page")

sys.exit(1 if found else 0)
