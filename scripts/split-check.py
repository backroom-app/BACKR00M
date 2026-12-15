#!/usr/bin/env python3
"""Proves a file split moved code without changing it.

Usage: scripts/split-check.py BASE OLD.swift [NEW.swift ...]

BASE is the commit before the split, OLD the file that was split. The new
files default to OLD itself (when it still exists) plus every Swift file added
since BASE (committed, staged or untracked). Before and after, each file is cut
into units: every top-level declaration, and, inside a type or extension body,
every member declaration (a whole #if ... #endif block is one unit). The check
passes only when the units before and after are the same multiset, byte for
byte, with these allowances, each printed:
  - a member or declaration that was private or fileprivate (or had a
    private(set) setter) may become internal (the word dropped, nothing else
    changed);
  - new plain `extension Name {` wrappers for a type that already existed;
  - extra import lines in new files, for modules the old file imported.
"""
import collections
import os
import re
import subprocess
import sys

TYPE_HEAD = re.compile(
    r"^(?:\s*@[A-Za-z_][\w.]*(?:\([^)]*\))?\s*)*"
    r"\s*(?:(?:public|internal|private|fileprivate|open|final|nonisolated|indirect)\s+)*"
    r"(class|struct|enum|actor|extension|protocol)\s+([A-Za-z_][\w.]*)"
)
CONTINUES_AFTER = ("=", ",", "->", "&&", "||", "(", "[", "+", "-", "*", "?", ":", " in")
CONTINUES_BEFORE = (".", "?", ":", "where", "->", "&&", "||", "+", "-", "*", "=", "else", "{", "catch", ")", "]")


def mask(text):
    """Same length as text: comments become spaces, string contents become 'x'."""
    out = list(text)
    i, n = 0, len(text)
    stack = []

    def blank(a, b, ch=" "):
        for k in range(a, b):
            if out[k] != "\n":
                out[k] = ch

    def string_end(i):
        hashes = 0
        while text[i] == "#":
            hashes += 1
            i += 1
        multi = text.startswith('"""', i)
        q = '"""' if multi else '"'
        i += len(q)
        close = q + "#" * hashes
        interp = "\\" + "#" * hashes + "("
        while i < n:
            if text.startswith(interp, i):
                i += len(interp)
                depth = 1
                while i < n and depth:
                    c = text[i]
                    if c == '"' or (c == "#" and text.startswith('"', i + 1)):
                        i = string_end(i)
                        continue
                    if c == "(":
                        depth += 1
                    elif c == ")":
                        depth -= 1
                    i += 1
                continue
            if hashes == 0 and text[i] == "\\":
                i += 2
                continue
            if text.startswith(close, i):
                return i + len(close)
            if not multi and text[i] == "\n":
                return i
            i += 1
        return n

    while i < n:
        c = text[i]
        if text.startswith("//", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            blank(i, j)
            i = j
        elif text.startswith("/*", i):
            depth, j = 1, i + 2
            while j < n and depth:
                if text.startswith("/*", j):
                    depth += 1
                    j += 2
                elif text.startswith("*/", j):
                    depth -= 1
                    j += 2
                else:
                    j += 1
            blank(i, j)
            i = j
        elif c == '"' or (c == "#" and re.match(r'#+"', text[i:i + 8])):
            j = string_end(i)
            blank(i + 1, max(i + 1, j - 1), "x")
            i = j
        else:
            i += 1
    return "".join(out)


def depth_delta(code):
    return sum(code.count(o) for o in "({[") - sum(code.count(c) for c in ")}]")


def chunks(lines, codes):
    """Cut lines (one nesting level) into declaration units: lists of line indexes."""
    units, cur, depth, ifdepth = [], [], 0, 0
    sig = [k for k in range(len(lines)) if codes[k].strip()]
    nxt = {}
    for a, b in zip(sig, sig[1:] + [None]):
        nxt[a] = b
    for k, line in enumerate(lines):
        code = codes[k].strip()
        if not cur and not line.strip():
            continue
        cur.append(k)
        if code.startswith("#if"):
            ifdepth += 1
        elif code.startswith("#endif"):
            ifdepth -= 1
        depth += depth_delta(code)
        if not code or depth > 0 or ifdepth > 0:
            continue
        if code.startswith("#"):
            if code.startswith("#endif"):
                pass
            else:
                continue
        if re.fullmatch(r"(@[A-Za-z_][\w.]*(\([^)]*\))?\s*)+", code):
            continue
        if code.endswith(CONTINUES_AFTER) and not code.endswith(("?", ":")):
            continue
        after = nxt.get(k)
        if after is not None and codes[after].strip().startswith(CONTINUES_BEFORE):
            continue
        units.append(cur)
        cur = []
    while cur and not lines[cur[-1]].strip():
        cur.pop()
    if cur:
        units.append(cur)
    return units


def clean(lines):
    return "\n".join(l.rstrip() for l in lines)


def decompose(text, name):
    """Units of one file: (kind, owner, text). kind is whole, member, shell or import."""
    lines = text.split("\n")
    codes = mask(text).split("\n")
    found = []
    for unit in chunks(lines, codes):
        body = [lines[k] for k in unit]
        code = "\n".join(codes[k] for k in unit)
        joined = clean(body)
        if re.match(r"^\s*(@testable\s+)?import\s", code.strip()) and len(unit) == 1:
            found.append(("import", "", joined.strip()))
            continue
        head = TYPE_HEAD.match(code.lstrip("\n "))
        first_code = next((i for i, k in enumerate(unit) if codes[k].strip()), 0)
        opener = None
        level = 0
        for i in range(first_code, len(unit)):
            c = codes[unit[i]]
            if "{" in c and level == 0:
                opener = i
                break
            level += depth_delta(c)
        lastline = codes[unit[-1]].strip()
        if (head and opener is not None and lastline == "}"
                and not codes[unit[first_code]].strip().startswith("#")
                and codes[unit[opener]].rstrip().endswith("{")
                and opener < len(unit) - 1):
            owner = head.group(2)
            shell = clean(body[:opener + 1]) + "\n" + clean(body[-1:])
            found.append(("shell", owner, shell))
            inner_lines = body[opener + 1:-1]
            inner_codes = [codes[k] for k in unit[opener + 1:-1]]
            for sub in chunks(inner_lines, inner_codes):
                found.append(("member", owner, clean([inner_lines[k] for k in sub])))
            continue
        found.append(("whole", "", joined))
    return found


DECL_ACCESS = re.compile(
    r"^(\s*(?:@[A-Za-z_][\w.]*(?:\([^)]*\))?\s+)*(?:nonisolated(?:\(unsafe\))?\s+|static\s+|final\s+)*)"
    r"(?:private|fileprivate)(?:\(set\))?\s+", re.M)


def widened(before, after):
    """True when after is before with private/fileprivate/private(set) dropped
    from some declarations (at a line's start, after attributes), nothing else."""
    if before == after:
        return False
    strip = lambda t: DECL_ACCESS.sub(r"\1", t)
    if strip(before) != strip(after):
        return False
    return len(DECL_ACCESS.findall(after)) < len(DECL_ACCESS.findall(before))


def git(*args):
    return subprocess.run(["git"] + list(args), capture_output=True, text=True, check=True).stdout


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    base, old = argv[1], argv[2]
    news = argv[3:]
    if not news:
        added = git("diff", "--name-only", "--diff-filter=A", base, "--", "*.swift").split()
        added += git("ls-files", "--others", "--exclude-standard", "--", "*.swift").split()
        news = ([old] if os.path.exists(old) else []) + sorted(set(added))
    before_text = git("show", "%s:%s" % (base, old))
    before = decompose(before_text, old)
    before_imports = {t for k, _, t in before if k == "import"}
    before_imports |= {t.split("\n")[-1].strip() for k, _, t in before
                       if k == "whole" and re.match(r"\s*import\s", t.split("\n")[-1])}
    owners = {o for k, o, _ in before if k == "shell"}

    after = []
    where = {}
    for f in news:
        for u in decompose(open(f).read(), f):
            after.append(u)
            where.setdefault(u, []).append(f)

    left = collections.Counter(u for u in before if u[0] != "import")
    right = collections.Counter(u for u in after if u[0] != "import")
    notes, problems = [], []

    for u in after:
        if u[0] == "import" and u[2] not in before_imports:
            problems.append("import not in the old file: %s (%s)" % (u[2], ", ".join(where[u])))

    common = left & right
    left -= common
    right -= common

    for u in list(left):
        while left[u] > 0:
            match = next((v for v in right if right[v] > 0 and v[0] == u[0] and v[1] == u[1] and widened(u[2], v[2])), None)
            if match is None:
                break
            first = u[2].strip().split("\n")
            first = next((l for l in first if l.strip() and not l.strip().startswith("//")), first[0]).strip()
            notes.append("access widened (private dropped) in %s: %s" % (", ".join(sorted(set(where[match]))), first[:140]))
            left[u] -= 1
            right[match] -= 1
            if right[match] == 0:
                del right[match]
        if left[u] == 0:
            del left[u]

    for u in list(right):
        kind, owner, text = u
        if kind == "shell" and re.fullmatch(r"extension %s \{\n\}" % re.escape(owner), text) and owner in owners:
            notes.append("new wrapper: extension %s (%s)" % (owner, ", ".join(sorted(set(where[u])))))
            del right[u]

    for (kind, owner, text), n in left.items():
        problems.append("missing after the split (%s%s, x%d):\n%s" % (kind, " of " + owner if owner else "", n, indent(text)))
    for (kind, owner, text), n in right.items():
        problems.append("new or changed after the split (%s%s, x%d, in %s):\n%s" % (kind, " of " + owner if owner else "", n, ", ".join(sorted(set(where[(kind, owner, text)]))), indent(text)))

    units = sum(1 for u in before if u[0] in ("member", "whole"))
    for n in notes:
        print(n)
    if problems:
        for p in problems:
            print("FAIL " + p)
        print("split-check: %s is NOT a pure move (%d problems)" % (old, len(problems)))
        return 1
    print("split-check: %s -> %s: %d units moved byte for byte, %d allowances above" % (
        old, " ".join(news), units, len(notes)))
    return 0


def indent(text, limit=12):
    lines = text.split("\n")
    more = len(lines) - limit
    shown = "\n".join("    | " + l for l in lines[:limit])
    return shown + ("\n    | ... %d more lines" % more if more > 0 else "")


if __name__ == "__main__":
    sys.exit(main(sys.argv))
