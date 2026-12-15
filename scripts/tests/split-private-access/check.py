import os
import re
import sys

KEYWORDS = {"self", "Self", "super", "init", "subscript", "deinit", "case", "default"}
MODS = r"(?:(?:public|internal|open|private|fileprivate|static|class|final|override|lazy|weak|unowned|mutating|nonmutating|nonisolated|dynamic|required|convenience|indirect)(?:\([a-z]+\))?\s+)"
ATTR = r"(?:@[\w.]+(?:\((?:[^()]|\([^()]*\))*\))?\s+)"
DECL = re.compile(r"(?:^|[;{}]|\n)\s*((?:" + ATTR + "|" + MODS + r")+)(var|let|func|struct|class|enum|actor|protocol|typealias|extension)\s+(`?\w+`?)")
SET_ONLY = re.compile(r"\b(?:private|fileprivate)\(set\)")
READ_PRIVATE = re.compile(r"(?<![\w(])(?:private|fileprivate)(?!\s*\()")
IDENT = re.compile(r"[A-Za-z_]\w*")


def blank(src):
    out = []
    i, n = 0, len(src)
    stack = []
    while i < n:
        c = src[i]
        if stack and stack[-1][0] == "str":
            kind, hashes, multi = stack[-1][1], stack[-1][2], stack[-1][3]
            close = ('"""' if multi else '"') + "#" * hashes
            if src.startswith(close, i):
                out.append(close)
                i += len(close)
                stack.pop()
                continue
            esc = "\\" + "#" * hashes
            if src.startswith(esc + "(", i):
                out.append(" " * len(esc) + "(")
                i += len(esc) + 1
                stack.append(("code", 0))
                continue
            if hashes == 0 and c == "\\" and i + 1 < n:
                out.append("  " if src[i + 1] != "\n" else " \n")
                i += 2
                continue
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if src.startswith("//", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
            continue
        if src.startswith("/*", i):
            depth, j = 1, i + 2
            while j < n and depth:
                if src.startswith("/*", j):
                    depth, j = depth + 1, j + 2
                elif src.startswith("*/", j):
                    depth, j = depth - 1, j + 2
                else:
                    j += 1
            out.append(re.sub(r"[^\n]", " ", src[i:j]))
            i = j
            continue
        m = re.match(r'(#*)("""|")', src[i:i + 12]) if c in '"#' else None
        if m:
            hashes = len(m.group(1))
            multi = m.group(2) == '"""'
            out.append(m.group(0))
            i += len(m.group(0))
            stack.append(("str", "s", hashes, multi))
            continue
        if stack and stack[-1][0] == "code":
            if c == "(":
                stack[-1] = ("code", stack[-1][1] + 1)
            elif c == ")":
                if stack[-1][1] == 0:
                    stack.pop()
                    out.append(")")
                    i += 1
                    continue
                stack[-1] = ("code", stack[-1][1] - 1)
        out.append(c)
        i += 1
    return "".join(out)


def private_decls(text):
    found = []
    private_ext = []
    for m in re.finditer(r"\b(?:private|fileprivate)\s+extension\b[^{]*\{", text):
        start = m.end()
        depth, j = 1, start
        while j < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[j], 0)
            j += 1
        private_ext.append((start, j))
        body = text[start:j - 1]
        depth = 0
        for k, ch in enumerate(body):
            if ch in "{}":
                depth += 1 if ch == "{" else -1
            elif depth == 0 and (k == 0 or not (body[k - 1].isalnum() or body[k - 1] == "_")):
                d = re.match(r"(?:var|let|func|struct|class|enum|typealias)\s+(`?\w+`?)", body[k:])
                if d and d.group(1).strip("`") not in KEYWORDS:
                    found.append((d.group(1).strip("`"), "read", start + k + d.start(1)))
    for m in DECL.finditer(text):
        mods, kind, name = m.group(1), m.group(2), m.group(3).strip("`")
        if kind == "extension" or name in KEYWORDS:
            continue
        pos = m.start(3)
        in_ext = any(a <= pos < b for a, b in private_ext)
        if READ_PRIVATE.search(mods) or in_ext:
            found.append((name, "read", pos))
        elif SET_ONLY.search(mods) and kind == "var":
            found.append((name, "write", pos))
    return found


def bindings(text, name):
    q = re.escape(name)
    pats = [
        r"\b(?:let|var)\s+" + q + r"\b",
        r"\b(?:let|var)\s*\([^)]*\b" + q + r"\b[^)]*\)",
        r"\bfor\s+(?:case\s+)?(?:let\s+|var\s+)?\(?[^{]*?\b" + q + r"\b[^{]*?\bin\b",
        r"\{\s*\(?\s*(?:\w+\s*(?::[^,)]*)?,\s*)*" + q + r"\s*(?::[^,)]*)?(?:,\s*\w+\s*(?::[^,)]*)?)*\)?\s*(?:->\s*[^{]*?)?\bin\b",
        r"\bcase\s+(?:let\s+)?\.?\w*\s*\([^)]*\b" + q + r"\b[^)]*\)",
    ]
    for p in pats:
        if re.search(p, text):
            return True
    for m in re.finditer(r"\b(?:func\s+[\w`]+|init[?!]?|subscript)\s*(?:<[^>]*>)?\s*\(", text):
        depth, j = 1, m.end()
        while j < len(text) and depth:
            depth += {"(": 1, ")": -1}.get(text[j], 0)
            j += 1
        params = text[m.end():j - 1]
        if re.search(r"(?:^|,)\s*(?:\w+\s+)?" + q + r"\s*:", params):
            return True
    return False


def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def type_blocks(text, type_name):
    spans = []
    for m in re.finditer(r"\b(?:extension|struct|class|enum|actor)\s+" + re.escape(type_name) + r"\b[^{;]*\{", text):
        depth, j = 1, m.end()
        while j < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[j], 0)
            j += 1
        spans.append((m.end(), j))
    return spans


def uses(text, name, type_name, kind):
    if name not in text:
        return []
    spans = type_blocks(text, type_name)
    q = re.escape(name)
    hits = []
    bound = None
    for m in re.finditer(r"(?<![\w#@])[$_]?(?:" + q + r")\b", text):
        tok = m.group(0)
        if tok not in (name, "$" + name, "_" + name):
            continue
        a, b = m.start(), m.end()
        before = text[:a].rstrip(" \t")
        after = text[b:]
        qualified = False
        if before.endswith("."):
            recv = re.search(r"([\w]+)\s*\.$", before)
            if not recv or recv.group(1) not in ("self", "Self", type_name):
                continue
            if before.endswith("\\.") or re.search(r"\\[\w.]*\.$", before):
                continue
            qualified = True
        inside = any(x <= a < y for x, y in spans)
        if not inside and not (qualified and recv.group(1) == type_name):
            continue
        if re.match(r":(?!:)", after) and not qualified:
            continue
        prev_word = re.search(r"(\w+)\s*$", before)
        if prev_word and prev_word.group(1) in ("func", "var", "let", "struct", "class", "enum", "case", "typealias", "actor", "protocol"):
            continue
        if not qualified:
            if bound is None:
                bound = bindings(text, name)
            if bound:
                continue
        if kind == "write":
            if not re.match(r"\s*(?:[-+*/%&|^]|<<|>>)?=(?!=)|\.toggle\(\)|\.(?:append|insert|remove\w*|removeAll|sort|reverse)\(", after) and not before.endswith("&"):
                continue
        hits.append(line_of(text, a))
    return hits


def families(root):
    groups = {}
    for d, _, files in os.walk(root):
        for f in files:
            if not f.endswith(".swift"):
                continue
            base = f[:-6].split("+")[0]
            groups.setdefault((d, base), []).append(os.path.join(d, f))
    return {k: sorted(v) for k, v in groups.items() if len(v) > 1 and any("+" in os.path.basename(p) for p in v)}


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "Backroom"
    errors = []
    names = set()
    for (d, type_name), paths in sorted(families(root).items()):
        texts = {}
        for p in paths:
            with open(p, encoding="utf-8", errors="replace") as fh:
                texts[p] = blank(fh.read())
        decls = {p: private_decls(t) for p, t in texts.items()}
        own = {p: {n for n, _, _ in ds} for p, ds in decls.items()}
        seen = set()
        for p, ds in decls.items():
            for name, kind, pos in ds:
                if (p, name) in seen:
                    continue
                seen.add((p, name))
                for other, t in texts.items():
                    if other == p or name in own[other]:
                        continue
                    hits = uses(t, name, type_name, kind)
                    if hits:
                        what = "private(set) var written" if kind == "write" else "private"
                        rel = os.path.relpath(p, os.path.dirname(root.rstrip("/")) or ".")
                        orel = os.path.relpath(other, os.path.dirname(root.rstrip("/")) or ".")
                        names.add((rel, name))
                        errors.append(f"{rel}:{line_of(texts[p], pos)}: {name} is {what} but used in {os.path.basename(orel)}:{hits[0]}")
    for e in errors:
        print(e)
    if errors:
        print(f"{len(names)} declaration(s) used across split files: drop private/fileprivate there (or move the use into the same file)")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
