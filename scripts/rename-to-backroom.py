#!/usr/bin/env python3
"""Rename the project folder, targets and paths from the old name to Backroom.

Safe to run again: after merging a branch made before the rename, run
    python3 scripts/rename-to-backroom.py
from the repo root and it moves any files that landed under the old folder
and rewrites any old paths and names the merge brought back.

Kept as they are:
  - the Mac checkout folder (/Users/ab/Projects/<old name>): other sessions
    run in it, so only its name in a path is kept; folders inside it move
  - .tdd/ red proofs (records keyed by the old test text)
  - ota/manifest.plist: it points at an IPA already on the Mac's server
  - TODO.md, this script, and any line that names this script
"""
import os
import re
import subprocess
import sys

OLD = "AppleMusic" + "Replica"
NEW = "Backroom"
SELF = "scripts/rename-to-backroom.py"
SKIP_FILES = {SELF, "TODO.md", "ota/manifest.plist"}
SKIP_DIRS = (".tdd/",)
MAC_CHECKOUT = re.compile(r"((?:/Users/ab|~)/[Pp]rojects/)" + OLD + r"(?![A-Za-z0-9])")
KEEP = "\0MAC_CHECKOUT\0"


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def move_paths():
    moved = 0
    for path in git("ls-files", "-z").split("\0"):
        if not path or OLD not in path or path.startswith(SKIP_DIRS):
            continue
        target = path.replace(OLD, NEW)
        if os.path.exists(target):
            sys.exit(f"both {path} and {target} exist: merge them by hand, then run again")
        os.makedirs(os.path.dirname(target) or ".", exist_ok=True)
        git("mv", path, target)
        moved += 1
    return moved


def rewrite_text():
    changed = 0
    for path in git("ls-files", "-z").split("\0"):
        if not path or path in SKIP_FILES or path.startswith(SKIP_DIRS) or not os.path.isfile(path):
            continue
        with open(path, "rb") as f:
            data = f.read()
        if b"\0" in data[:8192] or OLD.encode() not in data:
            continue
        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError:
            continue
        lines = text.splitlines(keepends=True)
        out = []
        for line in lines:
            if "rename-to-backroom" in line:
                out.append(line)
                continue
            line = MAC_CHECKOUT.sub(lambda m: m.group(1) + KEEP, line)
            line = line.replace(OLD, NEW).replace(KEEP, OLD)
            out.append(line)
        new = "".join(out)
        if new != text:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(new)
            changed += 1
    return changed


if __name__ == "__main__":
    os.chdir(git("rev-parse", "--show-toplevel").strip())
    moved = move_paths()
    changed = rewrite_text()
    print(f"moved {moved} files, rewrote {changed} files")
