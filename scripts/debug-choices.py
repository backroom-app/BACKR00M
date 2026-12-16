import os, re, sys

DOC = "docs/DEBUG-CHOICES.md"
CONTROL = re.compile(r'\b(Picker|Toggle)\(')
EXEMPT = ("Backroom/Views/MCUI/", "Backroom/Views/Settings/Chroma/")


def debug_lines(text):
    depth, inside, out = 0, [], []
    for line in text.splitlines():
        s = line.strip()
        if s.startswith("#if"):
            inside.append(s == "#if DEBUG" or s.startswith("#if DEBUG ") or s.startswith("#if DEBUG&&"))
        elif s.startswith("#else") or s.startswith("#elseif"):
            if inside:
                inside[-1] = False
        elif s.startswith("#endif"):
            if inside:
                inside.pop()
        elif any(inside):
            out.append(line)
    return out


def pickers(root):
    found = []
    base = os.path.join(root, "Backroom")
    for d, _, names in os.walk(base):
        for n in sorted(names):
            if not n.endswith(".swift"):
                continue
            path = os.path.join(d, n)
            rel = os.path.relpath(path, root)
            if rel.startswith(EXEMPT):
                continue
            text = open(path, encoding="utf-8", errors="replace").read()
            in_debug = rel.startswith("Backroom/Debug/")
            lines = text.splitlines() if in_debug else debug_lines(text)
            if any(CONTROL.search(l) for l in lines) or "LaunchSwitch(" in text:
                found.append(rel)
    return found


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    doc_path = os.path.join(root, DOC)
    doc = open(doc_path, encoding="utf-8").read() if os.path.exists(doc_path) else ""
    missing = [f for f in pickers(root) if os.path.basename(f) not in doc]
    if missing:
        print(f"Debug-only pickers and launch switches wait on the owner's pick, and each is listed in {DOC} "
              "with what to delete once the owner picks. Add these files there:")
        print("\n".join("  " + m for m in missing))
        return 1
    print(f"ok: every Debug picker and launch switch is listed in {DOC}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
