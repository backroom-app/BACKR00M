import json
import os
import re
import sys
from collections import Counter, defaultdict

SOURCE = "Backroom"
OUT = "docs/map"
API_DOC = "docs/API.md"
SPLIT_ROOTS = ("Backend", "Core", "Views")
EXCLUDED = (
    ("Views/MCUI", "the literal port of Apple's Now Playing code"),
    ("Views/Settings/Chroma", "the literal port of Chroma's settings code"),
)
COMMON = {
    "init", "body", "id", "description", "hash", "encode", "decode", "makeUIView", "updateUIView",
    "makeCoordinator", "shared", "makeUIViewController", "updateUIViewController", "hashValue",
    "debugDescription", "deinit", "subscript",
}
MAX_TYPES = 25
FUNCS = defaultdict(set)
REWRITE = "python3 scripts/code-map.py --write"
KEYWORDS = {
    "func", "var", "let", "init", "subscript", "static", "class", "struct", "enum", "actor", "protocol",
    "extension", "case", "where", "some", "any", "typealias", "associatedtype",
}
MODS = r"(?:(?:public|private|fileprivate|internal|open|package|final|indirect|nonisolated|static|class|override|mutating|nonmutating|lazy|weak|unowned|dynamic|required|convenience|optional|unsafe|distributed|isolated|consuming|borrowing)(?:\((?:set|unsafe)\))?[ \t]+)*"
ATTRS = r"(?:@[\w.]+(?:\([^()\n]*(?:\([^()\n]*\)[^()\n]*)*\))?[ \t]+)*"
HEADER = re.compile(r"[ \t]*" + ATTRS + MODS + r"(struct|class|enum|actor|protocol|extension)[ \t]+([A-Za-z_][\w.]*)")
MEMBER = re.compile(r"[ \t]*" + ATTRS + "(" + MODS + r")(func|var|let|init|subscript)\b")
CASE = re.compile(r"[ \t]*(?:indirect[ \t]+)?case[ \t]+")
WORD = re.compile(r"[A-Za-z_]\w*")
QUALIFIED = re.compile(r"\b([A-Z]\w*)[ \t]*\.[ \t]*([A-Z]\w*)")
ACCESS = re.compile(r"\b([A-Z]\w*)[ \t]*\.[ \t]*([a-z_]\w*)")
GENERICS = re.compile(r"\b(?:struct|class|enum|actor|protocol|func|init|typealias)[ \t]*[A-Za-z_]*[ \t]*<([^<>(){}]*)>")
PRIVATE = re.compile(r"\b(?:private|fileprivate)\b(?!\()")


def scan(raw):
    n = len(raw)
    nocomment = list(raw)
    blanked = list(raw)
    stack = [("code", 0)]
    i = 0
    while i < n:
        mode = stack[-1]
        c = raw[i]
        if mode[0] == "code":
            if raw.startswith("//", i):
                j = raw.find("\n", i)
                j = n if j < 0 else j
                for k in range(i, j):
                    nocomment[k] = " "
                    blanked[k] = " "
                i = j
                continue
            if raw.startswith("/*", i):
                depth, j = 0, i
                while j < n:
                    if raw.startswith("/*", j):
                        depth += 1
                        j += 2
                    elif raw.startswith("*/", j):
                        depth -= 1
                        j += 2
                        if depth == 0:
                            break
                    else:
                        j += 1
                for k in range(i, min(j, n)):
                    if raw[k] != "\n":
                        nocomment[k] = " "
                        blanked[k] = " "
                i = j
                continue
            m = re.match(r'(#*)("""|")', raw[i:i + 8]) if c in '#"' else None
            if m:
                stack.append(("raw" if m.group(1) else "str", m.group(2), m.group(1)))
                i += len(m.group(0))
                continue
            if c == "(":
                stack[-1] = ("code", mode[1] + 1)
            elif c == ")" and len(stack) > 1:
                if mode[1] == 0:
                    stack.pop()
                    i += 1
                    continue
                stack[-1] = ("code", mode[1] - 1)
            i += 1
            continue
        _, quote, hashes = mode
        if raw.startswith(quote + hashes, i):
            stack.pop()
            i += len(quote) + len(hashes)
            continue
        if raw.startswith("\\" + hashes + "(", i):
            for k in range(i, i + len(hashes) + 2):
                blanked[k] = " "
            stack.append(("code", 0))
            i += len(hashes) + 2
            continue
        if raw.startswith("\\" + hashes, i) and i + len(hashes) + 1 < n:
            for k in range(i, i + len(hashes) + 2):
                if raw[k] != "\n":
                    blanked[k] = " "
            i += len(hashes) + 2
            continue
        if c == "\n" and quote == '"':
            stack.pop()
            i += 1
            continue
        if c != "\n":
            blanked[i] = " "
        i += 1
    return "".join(nocomment), "".join(blanked)


def category_of(rel):
    parts = rel.split("/")
    if parts[0] in SPLIT_ROOTS:
        return parts[0] if len(parts) == 2 else f"{parts[0]}-{parts[1]}"
    return parts[0] if len(parts) > 1 else "App"


def excluded(rel):
    return any(rel == e or rel.startswith(e + "/") for e, _ in EXCLUDED)


def list_files(base):
    out = []
    for dirpath, dirs, files in os.walk(base):
        dirs.sort()
        for name in sorted(files):
            if name.endswith(".swift"):
                rel = os.path.relpath(os.path.join(dirpath, name), base).replace(os.sep, "/")
                if not excluded(rel):
                    out.append(rel)
    return sorted(out)


def signature_end(text, start, is_func):
    depth = 0
    i, n = start, len(text)
    while i < n:
        c = text[i]
        if c in "([":
            depth += 1
        elif c in ")]":
            depth -= 1
        elif depth <= 0:
            if c in "{;\n" or (c == "}" and depth <= 0):
                return i
            if not is_func and c == "=" and not text.startswith("==", i):
                return i
        i += 1
    return n


def clean_signature(text):
    text = re.sub(r"@[\w.]+(?:\([^()]*(?:\([^()]*\)[^()]*)*\))?\s*", "", text)
    return re.sub(r"\s+", " ", text).strip()


def member_name(kind, sig):
    if kind in ("init", "subscript"):
        return kind
    m = re.search(r"\bfunc\s+([^\s(<]+)", sig) if kind == "func" else re.search(r"\b(?:var|let)\s+\(?\s*`?([A-Za-z_]\w*)", sig)
    return m.group(1) if m else ""


def parse_file(rel, raw):
    nocomment, text = scan(raw)
    line_starts = [0]
    for m in re.finditer("\n", raw):
        line_starts.append(m.end())

    def line_of(pos):
        lo, hi = 0, len(line_starts) - 1
        while lo < hi:
            mid = (lo + hi + 1) // 2
            if line_starts[mid] <= pos:
                lo = mid
            else:
                hi = mid - 1
        return lo + 1

    decls = []
    members = []
    cases = []
    stack = []
    pending = None
    for m in re.finditer(r"[{};\n]|\A", text):
        pos = m.end()
        tok = m.group(0)
        if tok == "{":
            stack.append(pending or ("block",))
            pending = None
        elif tok == "}":
            if stack:
                stack.pop()
        top = stack[-1] if stack else ("file",)
        h = HEADER.match(text, pos)
        if h and h.group(2) not in KEYWORDS and top[0] in ("file", "type"):
            kind, name = h.group(1), h.group(2)
            prefix = text[pos:h.start(1)]
            private = bool(PRIVATE.search(prefix))
            if top[0] == "file":
                qual = name
            else:
                qual = f"{top[1]}.{name}" if top[1] else None
            if kind != "extension" and top[0] == "type" and top[1] is None:
                qual = None
            if private and kind != "extension":
                qual = None
            if qual:
                decls.append({"type": qual, "kind": kind, "file": rel, "line": line_of(h.start(1)), "privateExtension": private and kind == "extension"})
            pending = ("type", qual, kind, private and kind == "extension")
            continue
        if top[0] != "type" or not top[1] or top[3]:
            continue
        mm = MEMBER.match(text, pos)
        if mm:
            if PRIVATE.search(mm.group(1)):
                continue
            kind = mm.group(2)
            start = mm.start(1)
            end = signature_end(text, mm.end(2), kind in ("func", "init", "subscript"))
            sig = clean_signature(nocomment[start:end])
            members.append({"type": top[1], "kind": kind, "name": member_name(kind, sig), "sig": sig,
                            "file": rel, "line": line_of(mm.start(2)), "override": "override" in mm.group(1).split()})
            continue
        if top[2] == "enum":
            cm = CASE.match(text, pos)
            if cm:
                end = signature_end(text, cm.end(), True)
                depth, part, names = 0, "", []
                for ch in text[cm.end():end] + ",":
                    if ch in "([":
                        depth += 1
                    elif ch in ")]":
                        depth -= 1
                    if ch == "," and depth == 0:
                        w = WORD.match(part.strip())
                        if w:
                            names.append(w.group(0))
                        part = ""
                    else:
                        part += ch
                cases.extend((top[1], c) for c in names)
    words = Counter(WORD.findall(text))
    words.update(a + "." + b for a, b in QUALIFIED.findall(text))
    words.update(a + "." + b for a, b in ACCESS.findall(text))
    return decls, members, cases, words


def collect(root):
    base = os.path.join(root, SOURCE)
    files = list_files(base)
    types = {}
    file_words = {}
    file_types = defaultdict(set)
    for rel in files:
        raw = open(os.path.join(base, rel), encoding="utf-8").read()
        decls, members, cases, words = parse_file(rel, raw)
        for group in GENERICS.findall(raw):
            for part in group.split(","):
                if (g := re.match(r"\s*([A-Za-z_]\w*)", part)):
                    words.pop(g.group(1), None)
        file_words[rel] = words
        for d in decls:
            t = types.setdefault(d["type"], {"name": d["type"], "kind": None, "decls": [], "members": [], "cases": []})
            t["decls"].append({"kind": d["kind"], "file": rel, "line": d["line"]})
            if d["kind"] != "extension" and t["kind"] is None:
                t["kind"] = d["kind"]
            file_types[rel].add(d["type"])
        for mb in members:
            types[mb["type"]]["members"].append(mb)
        for owner, c in cases:
            if c not in types[owner]["cases"]:
                types[owner]["cases"].append(c)
    for name, t in types.items():
        home = [d for d in t["decls"] if d["kind"] != "extension"]
        t["app"] = bool(home)
        t["category"] = category_of(home[0]["file"]) if home else None
        t["files"] = sorted({d["file"] for d in t["decls"]})
        t["simple"] = name.split(".")[-1]
    by_simple = defaultdict(list)
    for name, t in types.items():
        if t["app"]:
            by_simple[t["simple"]].append(name)
    for name, t in types.items():
        t["traced"] = t["app"] and len(by_simple[t["simple"]]) == 1
    traced = {t["simple"]: name for name, t in types.items() if t["traced"]}
    for name, t in types.items():
        own = set(t["files"])
        t["usedBy"] = {}
        if t["traced"]:
            for rel, words in file_words.items():
                if rel not in own and words.get(t["simple"]):
                    t["usedBy"][rel] = words[t["simple"]]
        names = set()
        for rel in own:
            for w in file_words[rel]:
                if w in traced and traced[w] != name and not traced[w].startswith(name + ".") and not name.startswith(traced[w] + "."):
                    names.add(traced[w])
        t["uses"] = sorted(names) if t["app"] else []
    return files, types, file_words


JOB_LINE = re.compile(r"^- (.+?): `([^`]+)` (?:—|--) folders: ((?:`[^`]+`(?:, )?)+) (?:—|--) (.+)$")


def strip_source(path):
    return path[len(SOURCE) + 1:] if path.startswith(SOURCE + "/") else path


def read_jobs(root):
    path = os.path.join(root, API_DOC)
    jobs, parked, heading = [], [], ""
    if not os.path.exists(path):
        return jobs, parked
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        if line.startswith("## "):
            heading = line[3:].strip()
            continue
        m = JOB_LINE.match(line)
        if m:
            folders = [strip_source(f) for f in re.findall(r"`([^`]+)`", m.group(3))]
            jobs.append({"name": m.group(1).strip(), "door": m.group(2).strip(), "file": strip_source(m.group(2).strip()),
                         "folders": folders, "says": m.group(4).strip()})
        elif heading.lower() == "parked" and line.strip():
            parked.append(line.strip())
        elif heading.lower() == "not counted" and (n := re.match(r"^- (.+?): ((?:`[^`]+`(?:, )?)+) (?:—|--) (.+)$", line)):
            for job in jobs:
                if job["name"] == n.group(1).strip():
                    job.setdefault("shared", []).append({"names": re.findall(r"`([^`]+)`", n.group(2)), "why": n.group(3).strip()})
        elif heading.lower() == "not seen by the map" and (n := re.match(r"^- (.+?): (.+)$", line)):
            for job in jobs:
                if job["name"] == n.group(1).strip():
                    job.setdefault("notes", []).append(n.group(2).strip())
    return jobs, parked


def in_folders(rel, folders):
    return any(rel == f or rel.startswith(f.rstrip("/") + "/") for f in folders)


def owner_of(rel, jobs):
    best, size = None, -1
    for job in jobs:
        for f in job["folders"]:
            if in_folders(rel, [f]) and len(f) > size:
                best, size = job["name"], len(f)
    return best


def door_handed(t, handed, by_funcs):
    home = next((d["file"] for d in t["decls"] if d["kind"] != "extension"), "")
    if home.startswith("Core/"):
        return t["kind"] in ("struct", "enum") and (t["name"] in by_funcs or t["simple"] in by_funcs)
    return t["name"] in handed or t["simple"] in handed


def job_view(jobs, files, types, file_words):
    present = set(files)
    for job in jobs:
        shared = [n for s in job.get("shared", []) for n in s["names"]]
        whole = {n for n in shared if n in types}
        through = {n for n in shared if n not in whole}
        job["built"] = job["file"] in present
        door_types = sorted(n for n, t in types.items() if any(d["file"] == job["file"] and d["kind"] != "extension" for d in t["decls"]))
        job["doorTypes"] = door_types
        users = set()
        for n in door_types:
            if types[n]["traced"]:
                simple = types[n]["simple"]
                users |= {f for f, w in file_words.items() if w.get(simple) and f != job["file"]}
        members = []
        for n, t in sorted(types.items()):
            for mb in t["members"]:
                if mb["file"] == job["file"]:
                    callers = sorted(f for f in users if mb["name"] and file_words[f].get(mb["name"]))
                    members.append({"type": n, "sig": mb["sig"], "line": mb["line"], "callers": callers})
        members.sort(key=lambda m: (m["line"], m["sig"]))
        job["members"] = members
        job["users"] = sorted(users)
        handed = set(re.findall(r"[A-Za-z_][A-Za-z0-9_.]*", " ".join(m["sig"] for m in members)))
        by_funcs = set(re.findall(r"[A-Za-z_][A-Za-z0-9_.]*", " ".join(
            mb["sig"] for t in types.values() for mb in t["members"]
            if mb["file"] == job["file"] and mb["kind"] in ("func", "init", "subscript"))))
        inside = sorted(n for n, t in types.items()
                        if t["traced"] and n not in door_types and not door_handed(t, handed, by_funcs)
                        and not any(n == w or n.startswith(w + ".") for w in whole)
                        and any(d["kind"] != "extension" and owner_of(d["file"], jobs) == job["name"] for d in t["decls"]))
        loose = defaultdict(list)
        for n in inside:
            simple = types[n]["simple"]
            for f, w in file_words.items():
                own = w.get(simple, 0) - sum(c for k, c in w.items() if "." in k and k.split(".")[0] == simple and (k in handed or k in through))
                if own > 0 and not in_folders(f, job["folders"]):
                    loose[f].append(n)
        job["inside"] = inside
        job["loose"] = {f: sorted(ns) for f, ns in sorted(loose.items())}
        job["count"] = sum(len(v) for v in loose.values())
        job["screens"] = sum(len(v) for f, v in loose.items() if f.startswith("Views/"))
    return jobs


def loose_line(jobs):
    total = sum(j["count"] for j in jobs)
    return "Loose ends: " + " · ".join(f"{j['name']} {j['count']}" for j in jobs) + f" (total {total})"


def jobs_markdown(jobs, parked):
    out = ["# Jobs and loose ends", "",
           f"The jobs listed in `{API_DOC}`: each one's front door (its non-private functions and properties and the files that "
           f"call them) and its loose ends. Written from the code by `{REWRITE}`.", "",
           loose_line(jobs), "",
           "A loose end is a file outside a job's folders that names a type declared in those folders, other than the types "
           "of the front door file and the types its functions take or hand back. Each file and type pair counts once.  "
           "A Core type (one declared under `Core/`) counts as door only when it is a value type (struct or enum) that a function of the front door file takes as a parameter or hands back (in its return type, also inside an Optional, Array or tuple); any other Core type of the job's folders named outside them is a loose end. "
           "A file listed in two jobs' folders belongs to the longer entry (a file beats the folder it sits in). "
           f"A line ``- <Job>: `Type`, `Type.member` — <why>`` under `## Not counted` in `{API_DOC}` takes those names out of "
           "that job's count: a `Type` with its nested types, and a `Type.member` wherever the type is named only as `Type.member`.", ""]
    if not jobs:
        out += [f"No job is listed in `{API_DOC}` yet.", ""]
    for job in jobs:
        out += [f"## {job['name']}", "",
                f"Front door `{job['door']}`; folders " + ", ".join(f"`{SOURCE}/{f}`" for f in job["folders"]) + f": {job['says']}.", "",
                f"Loose ends: {job['count']} ({job['screens']} of them in screen files, {len(job['loose'])} files).", "",
                "### Front door", ""]
        if not job["built"]:
            out += ["Not built: the file is not there yet.", ""]
        else:
            out += ["Types: " + (", ".join(job["doorTypes"]) or "none"), "",
                    f"Used by {len(job['users'])} files: " + (", ".join(f"`{f}`" for f in job["users"]) or "none"), ""]
            for mb in job["members"]:
                who = ", ".join(f"`{f}`" for f in mb["callers"]) or "no caller found"
                out.append(f"- {mb['type']}: `{mb['sig']}` (line {mb['line']}); called from {who}")
            out.append("")
        out += ["### Loose ends", ""]
        if not job["loose"]:
            out += ["None.", ""]
        for f, ns in job["loose"].items():
            out.append(f"- `{f}` ({len(ns)}): " + ", ".join(ns))
        out.append("")
        for sh in job.get("shared", []):
            out.append(f"Not counted (from `{API_DOC}`): " + ", ".join(f"`{n}`" for n in sh["names"]) + f": {sh['why']}")
        if job.get("shared"):
            out.append("")
        if job.get("notes"):
            out += [f"Not seen by the map (written by hand in `{API_DOC}`):", ""] + [f"- {n}" for n in job["notes"]] + [""]
    if parked:
        out += ["## Parked", "", "Not counted:", ""] + [f"- {p}" for p in parked]
    return "\n".join(out).rstrip("\n") + "\n"


def duplicates(types):
    places = defaultdict(lambda: defaultdict(list))
    for name, t in types.items():
        for mb in t["members"]:
            n = mb["name"]
            if not n or mb["override"] or n in COMMON or not re.match(r"^[A-Za-z_]\w*$", n):
                continue
            places[n][name].append(f"{mb['file']}:{mb['line']}")
            if mb["kind"] == "func":
                FUNCS[n].add(name)
    out = {}
    for n, by_type in places.items():
        if 2 <= len(by_type) <= MAX_TYPES:
            out[n] = {tn: sorted(set(ps), key=sort_place) for tn, ps in sorted(by_type.items())}
    return out


def sort_place(p):
    f, _, line = p.rpartition(":")
    return (f, int(line))


def categories_of(files):
    cats = defaultdict(list)
    for rel in files:
        cats[category_of(rel)].append(rel)
    return {c: sorted(fs) for c, fs in sorted(cats.items())}


def folder_of(cat):
    if cat == "App":
        return f"{SOURCE}/App"
    return f"{SOURCE}/" + cat.replace("-", "/", 1)


def edges_between(types):
    w = defaultdict(int)
    for name, t in types.items():
        if not t["traced"]:
            continue
        for rel in t["usedBy"]:
            a = category_of(rel)
            if a != t["category"]:
                w[(a, t["category"])] += 1
    return dict(sorted(w.items()))


def top_types(cat, types, k=6):
    mine = [t for t in types.values() if t["category"] == cat and "." not in t["name"]]
    mine.sort(key=lambda t: (-len(t["usedBy"]), t["name"]))
    return [t["name"] for t in mine[:k]]


def file_line(d):
    return f"`{d['file']}:{d['line']}`"


def category_markdown(cat, files, types, dups, edges, cats):
    mine = sorted((t for t in types.values() if t["category"] == cat), key=lambda t: t["name"])
    nmem = sum(len(t["members"]) for t in mine)
    uses = sorted(((b, w) for (a, b), w in edges.items() if a == cat), key=lambda x: (-x[1], x[0]))
    used = sorted(((a, w) for (a, b), w in edges.items() if b == cat), key=lambda x: (-x[1], x[0]))
    out = [f"# {cat}", "",
           f"Folder `{folder_of(cat)}`: {len(files)} files, {len(mine)} types, {nmem} members (not private). "
           f"Written from the code by `{REWRITE}`; the check fails when it is out of date. Paths are under `{SOURCE}/`.", ""]
    if uses:
        out += ["Uses types from: " + ", ".join(f"{b} ({w})" for b, w in uses) + ".", ""]
    if used:
        out += ["Its types are used from: " + ", ".join(f"{a} ({w})" for a, w in used) + ".", ""]
    out += ["## Files", ""]
    by_file = defaultdict(list)
    for t in types.values():
        for d in t["decls"]:
            by_file[d["file"]].append(t["name"] + (" (extension)" if d["kind"] == "extension" else ""))
    for rel in files:
        names = sorted(set(by_file.get(rel, [])))
        out.append(f"- `{rel}`: " + (", ".join(names) if names else "no types"))
    out += ["", "## Types", ""]
    for t in mine:
        out += type_block(t)
    foreign = []
    for t in sorted(types.values(), key=lambda t: t["name"]):
        if t["category"] == cat:
            continue
        here = [d for d in t["decls"] if category_of(d["file"]) == cat]
        if here:
            foreign.append((t, here))
    if foreign:
        out += ["## Extensions here of types from elsewhere", ""]
        for t, here in foreign:
            where = f"from {t['category']}" if t["category"] else "a system type"
            out += [f"### {t['name']} ({where})", "", "Extended in: " + ", ".join(file_line(d) for d in here), ""]
            files_here = {d["file"] for d in here}
            for mb in sorted(t["members"], key=lambda m: (m["file"], m["line"])):
                if mb["file"] in files_here:
                    out.append(f"- `{mb['sig']}` ({mb['file']}:{mb['line']})")
            out.append("")
    names_here = sorted(n for n, by_type in dups.items()
                        if any(category_of(sort_place(p)[0]) == cat for ps in by_type.values() for p in ps))
    if names_here:
        out += ["## Same name in several places", "",
                "Names declared here that other types declare too. Check whether one of them already does what you need.", ""]
        for n in names_here:
            out += dup_block(n, dups[n])
    return "\n".join(out).rstrip("\n") + "\n"


def type_block(t):
    home = [d for d in t["decls"] if d["kind"] != "extension"]
    ext = [d for d in t["decls"] if d["kind"] == "extension"]
    out = [f"### {t['name']} ({t['kind']})", "", "Declared: " + ", ".join(file_line(d) for d in home)]
    if ext:
        out[-1] += "; extended: " + ", ".join(file_line(d) for d in ext)
    out.append("")
    if not t["traced"]:
        out += ["Used by: not traced (another type has the same name).", ""]
    elif t["usedBy"]:
        out += [f"Used by {len(t['usedBy'])} files: " + ", ".join(f"`{f}` {c}" for f, c in sorted(t["usedBy"].items())), ""]
    else:
        out += ["Used by: no other file.", ""]
    if t["uses"]:
        out += ["Uses: " + ", ".join(t["uses"]), ""]
    if t["cases"]:
        out += ["Cases: " + ", ".join(t["cases"]), ""]
    for mb in sorted(t["members"], key=lambda m: (m["file"], m["line"])):
        out.append(f"- `{mb['sig']}` ({mb['file']}:{mb['line']})")
    if t["members"]:
        out.append("")
    return out


def dup_block(n, by_type):
    out = [f"### {n} ({len(by_type)} types)", ""]
    for tn, ps in by_type.items():
        out.append(f"- {tn}: " + ", ".join(f"`{p}`" for p in ps))
    out.append("")
    return out


def ranked_dups(dups, funcs=None):
    items = []
    for n, by_type in dups.items():
        fn = FUNCS.get(n, set())
        if funcs is None:
            items.append((n, by_type))
        elif funcs and len(fn) >= 2:
            items.append((n, {tn: ps for tn, ps in by_type.items() if tn in fn}))
        elif not funcs and len(fn) < 2:
            items.append((n, by_type))
    return sorted(items, key=lambda kv: (-len(kv[1]), kv[0]))


def index_markdown(cats, types, dups, edges, jobs=(), parked=()):
    built = sum(1 for j in jobs if j["built"])
    out = [loose_line(jobs), "", "# Code map", "",
           f"Loose ends per job, from the jobs in `{API_DOC}` ({len(jobs)} jobs, {built} front doors built"
           + (f"; parked, not counted: {'; '.join(parked)}" if parked else "") + "). Each job's front door and loose ends are on [Jobs.md](Jobs.md).", "",
           "Every cache in the app (what it holds, its size, how long it lives and what happens on a miss) and every "
           "`CacheMisses` rule: [CACHES.md](CACHES.md).", "",
           f"Every type and every non-private function and property in `{SOURCE}/`, by folder, with who uses what. "
           f"Written from the code by `{REWRITE}`; `python3 scripts/code-map.py --check` fails when it is out of date. "
           "Read the folder's page before writing something new: what you need may already exist under another name. "
           "`network.html` draws the folders and the lines between them; `map.json` holds the same data.", "",
           "## What is mapped", "",
           f"- Every `.swift` file under `{SOURCE}/`. Each folder directly under `Backend`, `Core` and `Views` is its own page "
           "(`Backend-Artwork` is `Backroom/Backend/Artwork`); `App`, `Debug` and `Vitrine` are one page each; files sitting "
           "directly in `Backend`, `Core` or `Views` go on that root's page.",
           ]
    for e, why in EXCLUDED:
        out.append(f"- Left out: `{SOURCE}/{e}` ({why}).")
    out += [f"- Left out: files that are not Swift (the Objective-C files in `{SOURCE}/Vitrine`, assets, resources).",
            "- Members: `func`, `var`, `let`, `init` and `subscript` declared directly in a type or an extension, not `private` "
            "or `fileprivate` (`private(set)` counts); private types, private extensions and types inside functions are left out. "
            "Enum cases are listed on one line. Signatures are the declaration as written, attributes dropped, cut at `{` "
            "(and at `=` for properties). Read by patterns, not a compiler: a declaration packed after another on one line "
            "can be missed.",
            "- Used by: the files, other than the type's own, that name the type as a whole word, with the count. A type "
            "whose name is shared by another type (nested types like `Coordinator`) is not traced. Uses: the traced types "
            "its own files name.",
            "- Same name in several places: a function or property name declared by two or more different types. Not listed: "
            "`override`s, operators, the names " + ", ".join(f"`{c}`" for c in sorted(COMMON)) +
            f", and any name declared by more than {MAX_TYPES} types.",
            f"- Jobs: the lines of `{API_DOC}` written as ``- <Name>: `<front door>` — folders: `<f1>`, `<f2>` — <one plain line>``; "
            "a front door that is not there is shown as not built. The front door's functions and properties are the members "
            "declared in its file; a member's callers are the files that name one of the file's types and the member's name. "
            "A job's loose ends: each file outside its folders (screens included) that names a traced type declared in its "
            "folders, other than the front door file's types and the types its functions take or hand back; each file and type pair counts once. "
            "A Core type (one declared under `Core/`) counts as door only when it is a value type (struct or enum) that a function of the front door file takes as a parameter or hands back (in its return type, also inside an Optional, Array or tuple); any other Core type of the job's folders named outside them is a loose end. "
            "A file listed in two jobs' folders belongs to the longer entry (a file beats the folder it sits in). "
            "A line ``- <Job>: `Type`, `Type.member` — <why>`` under `## Not counted` names shared rules and door helpers: "
            "a `Type` (with its nested types) is not counted for that job, and a file that names a type only as a listed `Type.member` is not a loose end for it. The lines under `## Parked` "
            "are shown as a note and counted nowhere.", "",
            "## Folders", "", "| Page | Folder | Files | Types | Members | Main types |", "|---|---|---|---|---|---|"]
    for cat, files in cats.items():
        mine = [t for t in types.values() if t["category"] == cat]
        out.append(f"| [{cat}]({cat}.md) | `{folder_of(cat)}` | {len(files)} | {len(mine)} | "
                   f"{sum(len(t['members']) for t in mine)} | {', '.join(top_types(cat, types)) or '-'} |")
    total_members = sum(len(t["members"]) for t in types.values())
    out += ["", f"{sum(len(f) for f in cats.values())} files, {sum(1 for t in types.values() if t['app'])} types, "
            f"{total_members} members, {len(dups)} names declared in several places.", "",
            "## Same name in several places, most first", "",
            "The number is how many types declare the name. Each folder's page lists every place in full.", ""]
    for title, funcs in (("Functions: two or more types declare a function of that name (only those types are listed)", True),
                         ("Properties and the rest", False)):
        out += [f"### {title}", ""]
        for n, by_type in ranked_dups(dups, funcs):
            out.append(f"- `{n}` ({len(by_type)}): " + ", ".join(
                f"{tn} (`{ps[0]}`{' +' + str(len(ps) - 1) if len(ps) > 1 else ''})" for tn, ps in by_type.items()))
        out.append("")
    return "\n".join(out).rstrip("\n") + "\n"


def as_json(cats, types, dups, edges, jobs=(), parked=()):
    tj = {}
    for name, t in sorted(types.items()):
        tj[name] = {
            "kind": t["kind"] or "extension", "category": t["category"], "declared": t["decls"],
            "members": [{k: mb[k] for k in ("kind", "name", "sig", "file", "line")} for mb in sorted(t["members"], key=lambda m: (m["file"], m["line"]))],
            "cases": t["cases"], "traced": t["traced"], "usedBy": dict(sorted(t["usedBy"].items())), "uses": t["uses"],
        }
    def one(v):
        return json.dumps(v, sort_keys=True, separators=(",", ":"))

    def block(key, items, last=False):
        rows = [f" {one(k)}:{one(v)}" for k, v in items]
        return [f'"{key}":{{'] + [r + ("," if i < len(rows) - 1 else "") for i, r in enumerate(rows)] + ["}" + ("" if last else ",")]

    lines = ["{", f'"source":{one(SOURCE)},']
    lines += block("categories", [(c, {"folder": folder_of(c), "files": fs}) for c, fs in cats.items()])
    lines += block("duplicates", [(n, {"functionTypes": len(FUNCS.get(n, ())), "places": dups[n]}) for n in sorted(dups)])
    lines += [f'"edges":{one([{"from": a, "to": b, "weight": w} for (a, b), w in edges.items()])},']
    lines += [f'"jobOrder":{one([j["name"] for j in jobs])},', f'"parked":{one(list(parked))},']
    lines += block("jobs", [(j["name"], {k: j[k] for k in ("door", "folders", "says", "built", "doorTypes", "users", "members", "inside", "loose", "count", "screens")}) for j in jobs])
    lines += block("types", sorted(tj.items()), last=True)
    return "\n".join(lines + ["}"]) + "\n"


def html_data(cats, types, dups, edges, jobs=(), parked=()):
    out = {"cats": [], "edges": [[a, b, w] for (a, b), w in edges.items()], "parked": list(parked),
           "jobs": [{"name": j["name"], "door": j["door"], "says": j["says"], "built": j["built"], "count": j["count"],
                     "folders": j["folders"], "loose": [[f, ns] for f, ns in j["loose"].items()]} for j in jobs]}
    for cat, files in cats.items():
        mine = sorted((t for t in types.values() if t["category"] == cat), key=lambda t: (-len(t["usedBy"]), t["name"]))
        names = sorted(n for n, by_type in dups.items()
                       if any(category_of(sort_place(p)[0]) == cat for ps in by_type.values() for p in ps))
        out["cats"].append({
            "name": cat, "folder": folder_of(cat), "files": len(files),
            "members": sum(len(t["members"]) for t in mine),
            "types": [[t["name"], t["kind"], len(t["members"]), len(t["usedBy"]) if t["traced"] else -1] for t in mine],
            "dups": [[n, [[tn, ps[0]] for tn, ps in dups[n].items()]] for n in names],
        })
    return json.dumps(out, separators=(",", ":"), sort_keys=True)


PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Code map</title>
<style>
:root{--bg:#f6f6f3;--card:#ffffff;--ink:#1d1d1f;--soft:#6b6b70;--line:#b9b9c0;--hot:#2f6fdf;--warn:#c2410c;--band:#ececE7}
@media (prefers-color-scheme: dark){:root{--bg:#121214;--card:#1f1f23;--ink:#f2f2f4;--soft:#a1a1aa;--line:#55555d;--hot:#7aa7ff;--warn:#fb923c;--band:#19191c}}
*{box-sizing:border-box}
html,body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.45 -apple-system,system-ui,sans-serif}
header{padding:16px 16px 4px}
h1{font-size:24px;margin:0 0 6px}
p{margin:0 0 10px;color:var(--soft)}
#map{position:relative;padding:0 16px 16px}
svg{position:absolute;left:0;top:0;pointer-events:none;overflow:visible;z-index:0}
#loose{margin:4px 16px 16px;padding:16px;border-radius:18px;background:var(--warn);color:#fff}
#loose b{display:block;font-size:40px;line-height:1.1}
#loose p{color:#fff;font-size:15px;margin:6px 0 12px}
#jobs{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:10px}
#jobs button{min-height:64px;border:0;border-radius:14px;background:rgba(255,255,255,.18);color:#fff;font:inherit;font-weight:600;text-align:left;padding:10px;cursor:pointer}
#jobs button b{font-size:28px;display:block}
section{position:relative;border:2px solid var(--band);border-radius:18px;padding:12px;margin:0 0 14px}
section h2{font-size:15px;margin:0 0 10px;color:var(--soft);font-weight:600}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(104px,1fr));gap:10px}
button.box{position:relative;z-index:1;min-height:64px;border:2px solid transparent;border-radius:14px;background:var(--card);color:var(--ink);font:inherit;font-size:14px;font-weight:600;padding:8px;text-align:left;cursor:pointer;word-break:break-word}
button.box small{display:block;font-weight:400;color:var(--soft);font-size:12px}
button.box.on{border-color:var(--hot)}
button.box.near{border-color:var(--line)}
button.box.dim{opacity:.35}
.badge{position:absolute;top:-8px;right:-6px;min-width:26px;height:26px;border-radius:13px;background:var(--warn);color:#fff;font-size:13px;line-height:26px;text-align:center;padding:0 6px}
#panel{position:fixed;left:0;right:0;bottom:0;max-height:62vh;overflow:auto;background:var(--card);border-top:1px solid var(--line);border-radius:18px 18px 0 0;padding:16px;box-shadow:0 -8px 30px rgba(0,0,0,.2);display:none}
#panel.open{display:block}
#panel h3{margin:0 0 4px;font-size:20px}
#panel h4{margin:16px 0 6px;font-size:15px}
#panel ul{margin:0;padding-left:18px}
#panel li{margin:4px 0;word-break:break-word}
#close{float:right;min-width:48px;min-height:44px;border:0;border-radius:12px;background:var(--band);color:var(--ink);font:inherit}
.link{background:none;border:0;color:var(--hot);font:inherit;padding:6px 0;min-height:36px;text-decoration:underline;cursor:pointer}
code{font-size:13px}
#space{height:0}
</style>
</head>
<body>
<header>
<h1>Code map</h1>
</header>
<div id="loose"><b></b><p></p><div id="jobs"></div></div>
<header>
<p>Each box is one folder of the app. Lines join folders whose code uses each other; thicker means more. The orange number is how many names in that folder are also used by other parts of the app for something with the same name: places where the same thing may have been written twice.</p>
<p>Tap a box to see what is in it.</p>
</header>
<div id="map"><svg id="lines"></svg></div>
<div id="space"></div>
<div id="panel"></div>
<script>
const DATA = __DATA__;
const GROUPS = [["Views","Screens"],["Backend","Work behind the screens"],["Core","Shared rules (no screen code)"],["Other","App start, Debug tools and Vitrine"]];
const map = document.getElementById("map"), svg = document.getElementById("lines"), panel = document.getElementById("panel");
const boxes = {};
let picked = null;
const groupOf = c => { const r = c.name.split("-")[0]; return ["Views","Backend","Core"].includes(r) ? r : "Other"; };
const total = DATA.jobs.reduce((n, j) => n + j.count, 0);
document.querySelector("#loose b").textContent = "Loose ends: " + total;
document.querySelector("#loose p").textContent = "Places outside a job's folders that reach past its front door. The goal is zero for every job. Tap a job to see them." + (DATA.parked.length ? " Parked, not counted: " + DATA.parked.join(" ") : "");
for (const j of DATA.jobs) {
  const b = document.createElement("button");
  const n = document.createElement("b"); n.textContent = j.count; b.appendChild(n);
  b.appendChild(document.createTextNode(j.name));
  b.onclick = () => showJob(j);
  document.getElementById("jobs").appendChild(b);
}
for (const [g, title] of GROUPS) {
  const cs = DATA.cats.filter(c => groupOf(c) === g);
  if (!cs.length) continue;
  const s = document.createElement("section");
  const h = document.createElement("h2"); h.textContent = title; s.appendChild(h);
  const grid = document.createElement("div"); grid.className = "grid"; s.appendChild(grid);
  for (const c of cs) {
    const b = document.createElement("button"); b.className = "box";
    const label = c.name.includes("-") ? c.name.split("-").slice(1).join("-") : c.name;
    b.innerHTML = "";
    b.appendChild(document.createTextNode(label));
    const sm = document.createElement("small"); sm.textContent = c.files + " files, " + c.types.length + " types"; b.appendChild(sm);
    if (c.dups.length) { const d = document.createElement("span"); d.className = "badge"; d.textContent = c.dups.length; b.appendChild(d); }
    b.onclick = () => pick(picked === c.name ? null : c.name);
    grid.appendChild(b); boxes[c.name] = b;
  }
  map.appendChild(s);
}
const maxW = Math.max(1, ...DATA.edges.map(e => e[2]));
function centre(n) { const r = boxes[n].getBoundingClientRect(), m = map.getBoundingClientRect(); return [r.left - m.left + r.width / 2, r.top - m.top + r.height / 2]; }
function draw() {
  const m = map.getBoundingClientRect();
  svg.setAttribute("width", m.width); svg.setAttribute("height", m.height);
  svg.innerHTML = "";
  const shown = picked ? DATA.edges.filter(e => e[0] === picked || e[1] === picked) : DATA.edges.slice().sort((a, b) => b[2] - a[2]).slice(0, 40);
  const style = getComputedStyle(document.documentElement);
  for (const [a, b, w] of shown) {
    if (!boxes[a] || !boxes[b]) continue;
    const [x1, y1] = centre(a), [x2, y2] = centre(b);
    const p = document.createElementNS("http://www.w3.org/2000/svg", "path");
    const bend = (x1 + x2) / 2 + (y2 - y1) * 0.25;
    p.setAttribute("d", `M${x1},${y1} Q${bend},${(y1 + y2) / 2} ${x2},${y2}`);
    p.setAttribute("fill", "none");
    p.setAttribute("stroke", picked ? style.getPropertyValue("--hot") : style.getPropertyValue("--line"));
    p.setAttribute("stroke-width", (1 + 7 * Math.sqrt(w / maxW)).toFixed(2));
    p.setAttribute("stroke-opacity", picked ? "0.75" : "0.35");
    p.setAttribute("stroke-linecap", "round");
    svg.appendChild(p);
  }
}
function li(parent, text) { const l = document.createElement("li"); l.textContent = text; parent.appendChild(l); return l; }
function pick(name) {
  picked = name;
  const near = new Set();
  if (name) for (const [a, b] of DATA.edges) { if (a === name) near.add(b); if (b === name) near.add(a); }
  for (const [n, b] of Object.entries(boxes)) {
    b.classList.toggle("on", n === name); b.classList.toggle("near", near.has(n)); b.classList.toggle("dim", !!name && n !== name && !near.has(n));
  }
  draw();
  if (!name) { panel.classList.remove("open"); document.getElementById("space").style.height = "0"; return; }
  const c = DATA.cats.find(x => x.name === name);
  panel.innerHTML = "";
  const close = document.createElement("button"); close.id = "close"; close.textContent = "Close"; close.onclick = () => pick(null); panel.appendChild(close);
  const h = document.createElement("h3"); h.textContent = c.name; panel.appendChild(h);
  const p = document.createElement("p"); p.textContent = `Folder ${c.folder}: ${c.files} files, ${c.types.length} types, ${c.members} functions and properties.`; panel.appendChild(p);
  const uses = DATA.edges.filter(e => e[0] === name).sort((a, b) => b[2] - a[2]);
  const used = DATA.edges.filter(e => e[1] === name).sort((a, b) => b[2] - a[2]);
  for (const [title, list, idx] of [["It uses code from", uses, 1], ["Its code is used by", used, 0]]) {
    if (!list.length) continue;
    const t = document.createElement("h4"); t.textContent = title; panel.appendChild(t);
    const ul = document.createElement("ul"); panel.appendChild(ul);
    for (const e of list) { const l = document.createElement("li"); const a = document.createElement("button"); a.className = "link"; a.textContent = `${e[idx]} (${e[2]})`; a.onclick = () => pick(e[idx]); l.appendChild(a); ul.appendChild(l); }
  }
  if (c.dups.length) {
    const t = document.createElement("h4"); t.textContent = `Same name in several places (${c.dups.length})`; panel.appendChild(t);
    const ul = document.createElement("ul"); panel.appendChild(ul);
    for (const [n, places] of c.dups) li(ul, `${n}: ` + places.map(([tn, p]) => `${tn} (${p})`).join(", "));
  }
  const t = document.createElement("h4"); t.textContent = "Types, most used first"; panel.appendChild(t);
  const ul = document.createElement("ul"); panel.appendChild(ul);
  for (const [n, kind, mem, by] of c.types) li(ul, `${n} (${kind}): ${mem} members, ` + (by < 0 ? "use not traced" : `used by ${by} files`));
  panel.classList.add("open"); panel.scrollTop = 0;
  document.getElementById("space").style.height = panel.offsetHeight + "px";
}
function showJob(j) {
  pick(null);
  panel.innerHTML = "";
  const close = document.createElement("button"); close.id = "close"; close.textContent = "Close"; close.onclick = () => pick(null); panel.appendChild(close);
  const h = document.createElement("h3"); h.textContent = `${j.name}: ${j.count} loose ends`; panel.appendChild(h);
  const p = document.createElement("p"); p.textContent = `${j.says}. Front door: ${j.door}` + (j.built ? "." : " (not built yet).") + ` Its folders: ${j.folders.join(", ")}. Each line below is a file outside those folders and the job's inner types it names; each drops off when the file goes through the front door instead.`; panel.appendChild(p);
  const u = document.createElement("ul"); panel.appendChild(u);
  if (!j.loose.length) li(u, "None.");
  for (const [f, ns] of j.loose) li(u, `${f} (${ns.length}): ${ns.join(", ")}`);
  panel.classList.add("open"); panel.scrollTop = 0;
  document.getElementById("space").style.height = panel.offsetHeight + "px";
}
window.addEventListener("resize", draw);
draw();
</script>
</body>
</html>
"""


CACHE_DOOR = "Backend/Store/Cache.swift"
MISSES_FILE = "Core/Shared/StoreLookup.swift"
BUILD = re.compile(r"(?<![\w.])(Store|Shelf)(<[^=(){}]*>)?\(")
MISSES_BUILD = re.compile(r"(?<![\w.])(?:CacheMisses(?:\.flat)?\(|CacheMisses\.untilForgotten\b|\.flat\(|\.untilForgotten\b)")


def balanced(text, start):
    depth, i, quote = 0, start, False
    while i < len(text):
        c = text[i]
        if quote:
            if c == "\\":
                i += 1
            elif c == '"':
                quote = False
        elif c == '"':
            quote = True
        elif c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return len(text) - 1


def split_args(inner):
    parts, depth, cur, quote = [], 0, "", False
    for i, c in enumerate(inner):
        if quote:
            cur += c
            if c == '"' and inner[i - 1] != "\\":
                quote = False
            continue
        if c == '"':
            quote = True
        elif c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        if c == "," and depth == 0:
            parts.append(cur.strip())
            cur = ""
        else:
            cur += c
    if cur.strip():
        parts.append(cur.strip())
    out, n = {}, 0
    for p in parts:
        m = re.match(r"^([A-Za-z_]\w*)\s*:\s*(.*)$", p, re.S)
        if m and not p.startswith("{"):
            out[m.group(1)] = " ".join(m.group(2).split())
        else:
            out[n] = " ".join(p.split())
            n += 1
    return out


def constants(texts):
    found = defaultdict(list)
    for rel in sorted(texts):
        for m in re.finditer(r"\b(?:let|var)\s+(\w+)\s*(?::\s*[\w.]+\s*)?=\s*([0-9_][0-9_ .*+\-/()]*)\s*$", texts[rel], re.M):
            found[m.group(1)].append((rel, m.group(2).strip()))
    return found


def resolve(expr, rel, consts, texts):
    def one(m):
        owner, name = m.group(1), m.group(2)
        places = consts.get(name, [])
        if not places:
            return m.group(0)
        if owner:
            owned = [p for p in places if re.search(r"\b(?:struct|enum|class|actor|extension)\s+" + re.escape(owner[:-1]) + r"\b", texts[p[0]])]
            places = owned or places
        same = [p for p in places if p[0] == rel]
        return "(" + (same or places)[0][1] + ")"
    for _ in range(3):
        expr = re.sub(r"\b((?:[A-Z]\w*\.)?)([a-z]\w*)\b(?!\s*[(:])", one, expr)
    return expr


def number(expr):
    e = expr.replace("_", "").strip()
    if e in (".infinity", "TimeInterval.infinity", "Double.infinity"):
        return float("inf")
    if not re.fullmatch(r"[0-9 .*+\-/()]+", e):
        return None
    try:
        return eval(e, {"__builtins__": {}}, {})
    except Exception:
        return None


def plural(n, word):
    n = int(n) if float(n).is_integer() else n
    return f"{n} {word}" + ("" if n == 1 else "s")


def span(seconds):
    if seconds == float("inf"):
        return "forever"
    for size, word in ((365 * 86400, "year"), (86400, "day"), (3600, "hour"), (60, "minute")):
        if seconds >= size and seconds % size == 0:
            return plural(seconds // size, word)
    return plural(seconds, "second")


def bytes_text(n):
    if n % (1024 * 1024) == 0:
        return f"{n // (1024 * 1024)} MB"
    if n % 1_000_000 == 0:
        return f"{n // 1_000_000} MB"
    return f"{n} bytes"


def value_text(expr, rel, consts, texts, kind="count"):
    r = resolve(expr, rel, consts, texts)
    n = number(r)
    if n is None:
        return f"`{expr}`"
    if kind == "time":
        return span(n)
    if kind == "bytes":
        return bytes_text(int(n))
    return str(int(n)) if float(n).is_integer() else str(n)


def closure_text(expr, rel, consts, texts):
    m = re.match(r"^\{\s*([\w ,]+?)\s+in\s+(.*)\}$", expr, re.S)
    if not m:
        return " ".join(expr[1:-1].split()) if expr.startswith("{") and expr.endswith("}") else expr
    params = [p.strip() for p in m.group(1).split(",")]
    body = " ".join(m.group(2).split())
    age = params[1] if len(params) > 1 else None
    if age and age != "_":
        def when(c):
            return f"{age} {c.group(1)} {value_text(c.group(2), rel, consts, texts, 'time').strip('`')}"
        body = re.sub(r"\b" + re.escape(age) + r"\s*(<=?|>=?)\s*(\(?[\w.]+(?:\s*[*+]\s*[\w.]+)*\)?)", when, body)
    return body


def default_of(texts, rel, pattern):
    m = re.search(pattern, texts.get(rel, ""))
    return m.group(1).strip() if m else None


def missed_by(var, rel, texts, kind):
    text = texts[rel]
    calls = set(re.findall(r"\b" + re.escape(var) + r"\s*\.\s*(\w+)\s*[({]", text))
    if kind == "Shelf":
        if "value" in calls and re.search(r"\b" + re.escape(var) + r"\s*\.\s*value\([^()]*orMake:", text):
            return "made again on the spot (`value(_:orMake:)`)"
        if calls & {"put", "update"}:
            return "worked out again by the caller and put back"
    else:
        if "value" in calls:
            return "loaded again by its `load:` (one load per key; a stale copy shows meanwhile)"
        if "restoring" in calls:
            return "read from Caches; when not saved, worked out again and put back"
        if calls & {"put", "update"}:
            return "worked out again by the caller and put back"
    handed = re.search(r"\b([A-Z]\w*(?:\.\w+)?)\s*\((?:[^()]|\([^()]*\))*?(?<![\w.])" + re.escape(var) + r"\s*[,)]", text)
    if handed:
        return f"handed to `{handed.group(1)}`, which decides"
    return "fetched again"


def miss_rule(expr, rel, consts, texts):
    first = default_of(texts, MISSES_FILE, r"static let firstWait: TimeInterval = ([^\n]+)")
    longest = default_of(texts, MISSES_FILE, r"static let longestWait: TimeInterval = ([^\n]+)")
    e = " ".join(expr.split())
    if e.endswith("untilForgotten"):
        return "never tried again until forgotten (`found`, `forgetAll`)"
    m = re.match(r"^(?:CacheMisses)?\.flat\((.*)\)$", e) or re.match(r"^CacheMisses\.flat\((.*)\)$", e)
    if m:
        a = split_args(m.group(1))
        args = {"firstWait": a.get(0), "longestWait": a.get(0), "growth": ".flat", "freeMisses": a.get("after"),
                "startsOverAfterWait": a.get("startsOver"), "limit": a.get("limit")}
    else:
        m = re.match(r"^CacheMisses\((.*)\)$", e)
        if not m:
            return f"`{e}`"
        args = split_args(m.group(1))
        args.setdefault("firstWait", first)
        args.setdefault("longestWait", longest)
    wait = value_text(args["firstWait"], rel, consts, texts, "time") if args.get("firstWait") else "the default wait"
    if wait == "forever":
        out = ["never tried again until forgotten (`found`, `forgetAll`)"]
    elif args.get("growth") == ".flat" or args.get("firstWait") == args.get("longestWait"):
        out = [f"waits {wait} after a miss"]
    else:
        top = value_text(args["longestWait"], rel, consts, texts, "time") if args.get("longestWait") else "the default"
        out = [f"waits {wait} after a miss, doubling up to {top}"]
    if args.get("freeMisses") and args["freeMisses"] != "0":
        free = value_text(args['freeMisses'], rel, consts, texts)
        out.append("the first miss waits nothing" if free == "1" else f"the first {free} misses wait nothing")
    if args.get("startsOverAfterWait") == "true":
        out.append("the count starts again once a wait is served")
    if args.get("limit") and args["limit"] != "nil":
        out.append(f"forgets every miss when {value_text(args['limit'], rel, consts, texts)} keys are held")
    return "; ".join(out)


def cell(s):
    return s.replace("|", "\\|")


def caches_view(root, files):
    base = os.path.join(root, SOURCE)
    texts = {rel: scan(open(os.path.join(base, rel), encoding="utf-8").read())[0] for rel in files}
    consts = constants(texts)
    discard = default_of(texts, CACHE_DOOR, r"var discardAfter: TimeInterval = ([^\n]+)")
    stores, misses = [], []
    for rel in files:
        if rel == CACHE_DOOR:
            continue
        text = texts[rel]
        for m in BUILD.finditer(text):
            kind, generic = m.group(1), m.group(2)
            close = balanced(text, m.end() - 1)
            args = split_args(text[m.end():close])
            before = text[text.rfind("\n", 0, m.start()) + 1:m.start()]
            v = re.search(r"\b(\w+)\s*(?::[^=]*)?=\s*$", before) or re.search(r"\b(\w+)\s*:\s*$", before)
            var = v.group(1) if v else "?"
            if not generic:
                g = re.search(r"\b" + re.escape(var) + r"\s*:\s*" + kind + r"(<[^=(){}\n]*>)", text)
                generic = g.group(1) if g else ""
            kv = split_args(generic[1:-1]) if generic else {}
            holds = f"{kv.get(0, '?')} → {kv.get(1, '?')}" if generic else "?"
            line = text.count("\n", 0, m.start()) + 1
            if kind == "Shelf":
                name = args.get(0, "?").strip('"')
                size = value_text(args.get("limit", "?"), rel, consts, texts) + " in memory"
                if "costLimit" in args:
                    size += f", cost up to {value_text(args['costLimit'], rel, consts, texts)}"
                size += {"": ", least recent dropped first", ".oldestAdded": ", oldest added dropped first",
                         ".everything": ", all dropped when full"}.get(args.get("eviction", ""), f", `{args.get('eviction')}`")
                life = "memory only, until the app quits or it is dropped"
            else:
                policy = args.get(0, "")
                p = re.match(r"^StorePolicy\((.*)\)$", policy, re.S)
                fields = split_args(p.group(1)) if p else {}
                if not p and (f := re.match(r"^([\w.]*?)(\w+)\((.*)\)$", policy)):
                    for prel in files:
                        d = re.search(r"func " + re.escape(f.group(2)) + r"\(([^)]*)\)\s*->\s*StorePolicy[^{]*\{\s*StorePolicy\(", texts[prel])
                        if d:
                            inner_close = balanced(texts[prel], d.end() - 1)
                            fields = split_args(texts[prel][d.end():inner_close])
                            for pm in re.finditer(r"(\w+)\s*:\s*[\w.?]+\s*=\s*([^,]+)", d.group(1)):
                                fields = {k: re.sub(r"\b" + pm.group(1) + r"\b", "(" + pm.group(2).strip() + ")", x) if isinstance(x, str) else x
                                          for k, x in fields.items()}
                            break
                name = fields.get("name", "?").strip('"')
                size = value_text(fields.get("memoryLimit", "?"), rel, consts, texts) + " in memory"
                fresh = fields.get("isFresh", "")
                fresh_text = "never goes stale" if re.fullmatch(r"\{\s*_\s*,\s*_\s*in\s+true\s*\}", fresh) else \
                    f"fresh while `{closure_text(fresh, rel, consts, texts)}`" if fresh else "freshness not read"
                if fields.get("persistence") == ".memory":
                    life = f"memory only; {fresh_text}"
                else:
                    age = fields.get("discardAfter") or discard
                    gone = value_text(age, rel, consts, texts, "time") if age else "the default age"
                    life = f"saved in Caches/{name}" + (", kept until its version changes" if gone == "forever"
                                                        else f", deleted after {gone}") + f"; {fresh_text}"
                    if "shouldSave" in fields:
                        life += f"; saved only when `{closure_text(fields['shouldSave'], rel, consts, texts)}`"
            miss = missed_by(var, rel, texts, kind)
            stores.append({"name": name, "kind": kind, "var": var, "file": rel, "line": line, "holds": holds,
                           "size": size, "life": life, "miss": miss})
        if rel == MISSES_FILE:
            continue
        for m in re.finditer(r"\b(?:let|var)\s+(\w+)\s*(?::\s*CacheMisses\s*)?=\s*", text):
            rest = text[m.end():]
            b = MISSES_BUILD.match(rest)
            if not b:
                continue
            end = balanced(rest, b.end() - 1) + 1 if rest[b.end() - 1] == "(" else b.end()
            misses.append({"name": m.group(1), "file": rel, "line": text.count("\n", 0, m.start()) + 1,
                           "rule": miss_rule(rest[:end], rel, consts, texts)})
        for m in re.finditer(r"\bfunc\s+(\w+)\(\)\s*->\s*CacheMisses\s*\{\s*", text):
            rest = text[m.end():]
            b = MISSES_BUILD.match(rest)
            if not b:
                continue
            end = balanced(rest, b.end() - 1) + 1 if rest[b.end() - 1] == "(" else b.end()
            misses.append({"name": m.group(1) + "()", "file": rel, "line": text.count("\n", 0, m.start()) + 1,
                           "rule": miss_rule(rest[:end], rel, consts, texts)})
        img = re.search(r"\bImageStore\(costLimit:\s*([^)\n]+)\)", text)
        if img:
            disk = re.search(r"\bdiskLimit\s*=\s*([0-9_ *]+)", text)
            folder = re.search(r'appendingPathComponent\("(\w+)"', text)
            stores.append({"name": "ImageStore", "kind": "ImageStore", "var": "shared", "file": rel,
                           "line": text.count("\n", 0, img.start()) + 1, "holds": "ImageKey → ImagePayload",
                           "size": "cost up to " + value_text(img.group(1), rel, consts, texts, "bytes") + " in memory",
                           "life": "memory; covers kept on disk also saved in Caches/" + (folder.group(1) if folder else "?")
                                   + (", oldest deleted past " + value_text(disk.group(1), rel, consts, texts, "bytes") if disk else ""),
                           "miss": "read from disk, else downloaded again through `ArtworkDownload`" if "ArtworkDownload" in text else "fetched again"})
    stores.sort(key=lambda s: (s["name"].lower(), s["file"], s["line"]))
    misses.sort(key=lambda s: (s["file"], s["line"]))
    return stores, misses


def caches_markdown(stores, misses):
    out = ["# Caches", "",
           f"Every cache in `{SOURCE}/`: each `Store` and `Shelf` built (`{SOURCE}/{CACHE_DOOR}`), the picture cache "
           f"(`ImageStore`), and each `CacheMisses` rule (`{SOURCE}/{MISSES_FILE}`) that says when a miss is tried again. "
           f"Written from the code by `{REWRITE}`; `python3 scripts/code-map.py --check` fails when it is out of date. "
           "Read from the declarations by patterns, not a compiler: sizes and ages are worked out from the numbers and "
           "constants they name, a freshness or save rule is shown as written, and what happens on a miss is read from "
           "the calls on the cache in its own file.", "",
           f"{len(stores)} caches, {len(misses)} miss rules.", "",
           "## Caches", "",
           "| Name | File | Holds (key → value) | Size | How long it lives | On a miss |", "|---|---|---|---|---|---|"]
    for s in stores:
        out.append(f"| {cell(s['name'])} ({s['kind']} `{s['var']}`) | `{s['file']}:{s['line']}` | {cell(s['holds'])} | "
                   f"{cell(s['size'])} | {cell(s['life'])} | {cell(s['miss'])} |")
    out += ["", "## Miss rules (`CacheMisses`)", "",
            "| Name | File | When a miss is tried again |", "|---|---|---|"]
    for m in misses:
        out.append(f"| `{m['name']}` | `{m['file']}:{m['line']}` | {cell(m['rule'])} |")
    return "\n".join(out) + "\n"


def outputs(root):
    FUNCS.clear()
    files, types, file_words = collect(root)
    cats = categories_of(files)
    dups = duplicates(types)
    edges = edges_between(types)
    jobs, parked = read_jobs(root)
    jobs = job_view(jobs, files, types, file_words)
    out = {"INDEX.md": index_markdown(cats, types, dups, edges, jobs, parked),
           "Jobs.md": jobs_markdown(jobs, parked),
           "CACHES.md": caches_markdown(*caches_view(root, files)),
           "map.json": as_json(cats, types, dups, edges, jobs, parked),
           "network.html": PAGE.replace("__DATA__", html_data(cats, types, dups, edges, jobs, parked))}
    for cat, fs in cats.items():
        out[f"{cat}.md"] = category_markdown(cat, fs, types, dups, edges, cats)
    return out


def main():
    args = sys.argv[1:]
    root = os.environ.get("CODE_MAP_ROOT", ".")
    for a in args:
        if not a.startswith("--"):
            root = a
    out = outputs(root)
    folder = os.path.join(root, OUT)
    existing = set(os.listdir(folder)) if os.path.isdir(folder) else set()
    if "--write" in args:
        os.makedirs(folder, exist_ok=True)
        for name in sorted(existing - set(out)):
            if name.endswith(".md"):
                os.remove(os.path.join(folder, name))
        for name, text in out.items():
            path = os.path.join(folder, name)
            if not os.path.exists(path) or open(path, encoding="utf-8").read() != text:
                with open(path, "w", encoding="utf-8") as f:
                    f.write(text)
        return 0
    stale = sorted(n for n, text in out.items()
                   if n not in existing or open(os.path.join(folder, n), encoding="utf-8").read() != text)
    stale += sorted(n for n in existing - set(out) if n.endswith(".md"))
    if stale:
        print(f"{OUT} is out of date with the code ({', '.join(stale[:5])}{' ...' if len(stale) > 5 else ''}). Run: {REWRITE}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
