import re
import subprocess
import sys

root = sys.argv[1] if len(sys.argv) > 1 else "."
files = subprocess.run(["git", "-C", root, "ls-files", "Backroom/*.swift"], capture_output=True, text=True).stdout.split()
exempt = ("/" + "MC" + "UI/", "Chroma")
shape = re.compile(r'(UnevenRoundedRectangle\(|(?<![A-Za-z])RoundedRectangle\(|\.rect\(cornerRadius)')
found = []
for name in files:
    if any(part in name for part in exempt):
        continue
    text = open(f"{root}/{name}").read()
    for match in shape.finditer(text):
        start = match.start() + match.group(0).index('(')
        depth = 0
        end = start
        while end < len(text):
            if text[end] == '(':
                depth += 1
            elif text[end] == ')':
                depth -= 1
                if depth == 0:
                    break
            end += 1
        inner = text[start + 1:end]
        if 'style:' in inner:
            continue
        if 'Radius' not in inner and 'cornerRadius' not in match.group(0):
            continue
        found.append(f"{name}:{text.count(chr(10), 0, match.start()) + 1}")
if found:
    print("Rounded corners are continuous (squircles, like Apple's): add style: .continuous")
    print("\n".join(found))
    sys.exit(1)
