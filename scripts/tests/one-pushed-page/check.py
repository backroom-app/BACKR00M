import os
import re
import sys

root = sys.argv[1]
home = os.path.join("Views", "Shared", "PushedPage.swift")
skip = re.compile(r"/(MCUI|MCUIHost|Chroma)/")
fail = False


def say(path, line, why):
    global fail
    fail = True
    print(f"FAIL {path}:{line}: {why}")


home_path = os.path.join(root, home)
if not os.path.isfile(home_path):
    say(home, 0, "the shared pushed-page file is missing")
else:
    with open(home_path) as f:
        shared = f.read()
    for needed, why in (
        (".toolbar(.hidden, for: .tabBar)", "pushed pages no longer hide the tab bar"),
        ("hidesBottomBarWhenPushed = true", "UIKit pushes no longer hide the tab bar"),
        ("struct PageLink", "PageLink is gone"),
        ("func pageDestination", "pageDestination is gone"),
    ):
        if needed not in shared:
            say(home, 0, f"{why} ({needed} not found), so the music bar no longer settles into the tab bar's spot")

for top, _, names in os.walk(root):
    for name in names:
        if not name.endswith(".swift"):
            continue
        path = os.path.join(top, name)
        rel = os.path.relpath(path, root)
        if rel == home or skip.search("/" + rel.replace(os.sep, "/")):
            continue
        with open(path) as f:
            lines = f.read().split("\n")
        for i, raw in enumerate(lines, 1):
            line = raw.strip()
            if line.startswith("//") or line.startswith("*"):
                continue
            text = line.split("//", 1)[0]
            if re.search(r"\bNavigationLink\b", text) and not re.search(r"\bNavigationLink\(value:", text):
                say(rel, i, "a raw NavigationLink pushes a page that keeps the tab bar: use PageLink (Views/Shared/PushedPage.swift), which hides it so the music bar settles into its spot")
            if ".navigationDestination(" in text:
                say(rel, i, "a raw .navigationDestination pushes a page that keeps the tab bar: use .pageDestination (Views/Shared/PushedPage.swift)")
            if re.search(r"\b(pushViewController|setViewControllers)\(", text):
                before = "\n".join(lines[max(0, i - 4):i - 1])
                if "PushedPage.prepare(" not in before:
                    say(rel, i, "a UIKit push without PushedPage.prepare(host) on the lines before it keeps the tab bar on the pushed page")
            if re.search(r"for:\s*\.tabBar\b", text):
                say(rel, i, "only PushedPage decides the tab bar's visibility on a page: a page cannot hide or bring back the tab bar on its own")

sys.exit(1 if fail else 0)
