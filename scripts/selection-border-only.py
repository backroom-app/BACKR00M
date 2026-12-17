import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, '..', 'Backroom')
SKIP_DIRS = ('MCUI', 'Chroma')
BORDER = re.compile(r'\.strokeBorder\(\s*[A-Za-z_.]+\s*\?')
BADGE = re.compile(r'"checkmark\.circle(\.fill)?"')
REACH = 12

hits = []
for dp, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for f in sorted(files):
        if not f.endswith('.swift'):
            continue
        path = os.path.join(dp, f)
        lines = open(path).read().split('\n')
        for i, line in enumerate(lines):
            if not BORDER.search(line):
                continue
            for j in range(max(0, i - REACH), min(len(lines), i + REACH + 1)):
                if BADGE.search(lines[j]):
                    hits.append(f"{os.path.relpath(path, root)}:{j + 1}: {lines[j].strip()}")
if hits:
    print("A picked tile shows only its blue border: no checkmark badge on top of it:")
    print("\n".join(hits))
    sys.exit(1)
