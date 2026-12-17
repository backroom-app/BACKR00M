import os
import re
import sys

root = sys.argv[1]
real = len(sys.argv) > 2 and sys.argv[2] == "--real"
home = os.path.join("Views", "Shared", "PushedPage.swift")
cover_home = os.path.join("Views", "Shared", "BarCover.swift")
skip = re.compile(r"/(MCUI|MCUIHost|MusicNP|Chroma)/")
fail = False


def say(path, line, why):
    global fail
    fail = True
    print(f"FAIL {path}:{line}: {why}")


def clean(line):
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', line).split("//")[0]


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


def read(rel):
    path = os.path.join(root, rel)
    if not os.path.isfile(path):
        return None
    with open(path) as f:
        return f.read()


sources = {}
for top, _, names in os.walk(root):
    for name in names:
        if name.endswith(".swift"):
            path = os.path.join(top, name)
            rel = os.path.relpath(path, root)
            if skip.search("/" + rel.replace(os.sep, "/")):
                continue
            with open(path) as f:
                sources[rel] = f.read()

types = {}
for rel, text in sources.items():
    plain = "\n".join(clean(x) for x in text.split("\n"))
    for m in re.finditer(r"\b(struct|class|enum)\s+([A-Z][A-Za-z0-9_]*)\b[^{]*\{", plain):
        end = block_end(plain, m.end() - 1)
        types[m.group(2)] = types.get(m.group(2), "") + plain[m.start():end + 1]

COVERS = re.compile(r"\b(coversBars|fittedSheetHeights|panelSheetHeights|arrowPopoverStyle)\s*\(")


def covers(body, depth=2, seen=None):
    seen = set() if seen is None else seen
    if COVERS.search(body):
        return True
    if depth == 0:
        return False
    for m in re.finditer(r"\b([A-Z][A-Za-z0-9_]*)\s*[({]", body):
        name = m.group(1)
        if name in types and name not in seen:
            seen.add(name)
            if covers(types[name], depth - 1, seen):
                return True
    return False


def block_of(text, pattern):
    m = re.search(pattern, text)
    if not m:
        return None
    brace = text.find("{", m.end() - 1)
    return text[m.start():block_end(text, brace) + 1]


shared = read(home)
if shared is None:
    say(home, 0, "the shared pushed-page file is missing")
else:
    for needed, why in (
        (".toolbar(.hidden, for: .tabBar)", "pushed pages no longer hide the tab bar"),
        ("hidesBottomBarWhenPushed = true", "UIKit pushes no longer hide the tab bar"),
        ("struct PageLink", "PageLink is gone"),
        ("func pageDestination", "pageDestination is gone"),
    ):
        if needed not in shared:
            say(home, 0, f"{why} ({needed} not found), so the music bar no longer settles into the tab bar's spot")

barcover = read(cover_home)
if barcover is None:
    say(cover_home, 0, "the shared bar cover is missing: sheets, popovers and covers have nothing that hides the music bar and tab bar")
else:
    for needed, why in (
        ("func coversBars", "the content modifier that marks a presentation as covering is gone"),
        ("func hold", "UIKit presentations have no way to hold the cover"),
        ("popupBar", "the music bar no longer fades while something covers it"),
    ):
        if needed not in barcover:
            say(cover_home, 0, f"{why} ({needed} not found)")
    if "setTabBarHidden" in barcover:
        say(cover_home, 0, "the tab bar is hidden while something covers it, which moves the music bar docked to it: fade it instead (owner, Dec 16)")

heights = read(os.path.join("Views", "Shared", "SheetHeights.swift"))
if heights is not None:
    for name, pattern in (
        ("FittedSheetHeights", r"struct FittedSheetHeights\b[^{]*\{"),
        ("panelSheetHeights", r"func panelSheetHeights\s*\([^)]*\)[^{]*\{"),
        ("FittedSheet", r"enum FittedSheet\b[^{]*\{"),
        ("HostedSheet", r"enum HostedSheet\b[^{]*\{"),
    ):
        body = block_of(heights, pattern)
        if body is not None and "coversBars()" not in body:
            say(os.path.join("Views", "Shared", "SheetHeights.swift"), 0,
                f"{name} does not mark its sheet with .coversBars(), so the music bar and tab bar show through the sheet")
popover = read(os.path.join("Views", "Shared", "ArrowPopover.swift"))
if popover is not None:
    body = block_of(popover, r"func arrowPopoverStyle\s*\([^)]*\)[^{]*\{")
    if body is not None and "coversBars()" not in body:
        say(os.path.join("Views", "Shared", "ArrowPopover.swift"), 0,
            "arrowPopoverStyle does not mark its popover with .coversBars(), so the music bar and tab bar show beside it")

if real:
    content = read(os.path.join("App", "ContentView.swift")) or ""
    m = re.search(r"isBarPresented:\s*Binding\(", content)
    if not m:
        say(os.path.join("App", "ContentView.swift"), 0, "the music bar has no isBarPresented binding")
    elif "BarCover" in call_text(content, m.end() - 1) or "barsCovered" in call_text(content, m.end() - 1):
        say(os.path.join("App", "ContentView.swift"), 0, "the music bar's isBarPresented reads BarCover, so the bar is taken down under a sheet and Now Playing drops and comes back (owner, Dec 16): fade it in BarCover instead")
    accessory = read(os.path.join("Views", "Shared", "BarAccessory.swift")) or ""
    if "BarCover" not in accessory:
        say(os.path.join("Views", "Shared", "BarAccessory.swift"), 0, "bar accessories do not read BarCover, so they float over sheets and covers")

SHOWN = re.compile(r"\.(sheet|popover|fullScreenCover)\s*\(|\bHostedSheet\.present\s*\(")
PRESENT = re.compile(r"\b(\w+)\.present\(\s*(\w+)\s*,\s*animated:")

for rel, text in sorted(sources.items()):
    lines = text.split("\n")
    plain = "\n".join(clean(x) for x in lines)
    if rel not in (home, cover_home):
        for i, raw in enumerate(lines, 1):
            line = raw.strip()
            if line.startswith("//") or line.startswith("*"):
                continue
            text_part = line.split("//", 1)[0]
            if re.search(r"\bNavigationLink\b", text_part) and not re.search(r"\bNavigationLink\(value:", text_part):
                say(rel, i, "a raw NavigationLink pushes a page that keeps the tab bar: use PageLink (Views/Shared/PushedPage.swift), which hides it so the music bar settles into its spot")
            if ".navigationDestination(" in text_part:
                say(rel, i, "a raw .navigationDestination pushes a page that keeps the tab bar: use .pageDestination (Views/Shared/PushedPage.swift)")
            if re.search(r"\b(pushViewController|setViewControllers)\(", text_part):
                before = "\n".join(lines[max(0, i - 4):i - 1])
                if "PushedPage.prepare(" not in before:
                    say(rel, i, "a UIKit push without PushedPage.prepare(host) on the lines before it keeps the tab bar on the pushed page")
            if re.search(r"for:\s*\.tabBar\b", text_part):
                say(rel, i, "only PushedPage decides the tab bar's visibility on a page: a page cannot hide or bring back the tab bar on its own")
    if rel in (cover_home, os.path.join("Views", "Shared", "SheetHeights.swift")) or rel.startswith("Debug" + os.sep) or rel.endswith("NativeNowPlaying.swift"):
        continue
    for m in SHOWN.finditer(plain):
        line = plain.count("\n", 0, m.start()) + 1
        body = call_text(plain, m.end() - 1)
        if not covers(body):
            say(rel, line, "a sheet, popover or cover whose content does not mark it as covering (.coversBars(), .fittedSheetHeights(), .panelSheetHeights() or .arrowPopoverStyle()): the music bar and tab bar would show through it")
    for m in PRESENT.finditer(plain):
        line = plain.count("\n", 0, m.start()) + 1
        if m.group(2) == "alert":
            continue
        before = "\n".join(lines[max(0, line - 12):line - 1])
        if "BarCover.hold(" in before or "coversBars()" in before or re.search(r"modalPresentationStyle\s*=\s*\.fullScreen\b", before):
            continue
        say(rel, line, "a UIKit present that neither holds BarCover (BarCover.hold, released when it closes), nor shows a root view marked .coversBars(), nor covers the whole screen: the music bar and tab bar would show through it")

sys.exit(1 if fail else 0)
