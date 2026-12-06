import os, re, sys
ACTION = re.compile(r'buttonStyle\(\.(universal\w*|glassPill\w*)\)|\b(UniversalButtonPair|AlbumActionRow|DestructiveButton)\(')
SECTION = re.compile(r'(?<![A-Za-z])Section\s*(\((?:[^()]|\([^()]*\))*\))?\s*\{')
root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'AppleMusicReplica')

def strip(l):
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', l.split('//')[0])

def block_end(lines, i, col):
    depth, started = 0, False
    for j in range(i, len(lines)):
        for ch in (lines[j][col:] if j == i else lines[j]):
            if ch == '{': depth += 1; started = True
            elif ch == '}':
                depth -= 1
                if started and depth == 0: return j
    return len(lines) - 1

hits = []
for dp, _, fs in os.walk(root):
    if 'MCUI' in dp or 'Chroma' in dp: continue
    for f in fs:
        if not f.endswith('.swift'): continue
        path = os.path.join(dp, f)
        lines = [strip(l) for l in open(path).read().split('\n')]
        for i, l in enumerate(lines):
            m = SECTION.search(l)
            if not m: continue
            for k in range(i, block_end(lines, i, m.end() - 1) + 1):
                if ACTION.search(lines[k]):
                    hits.append(f"{os.path.relpath(path, root)}:{k + 1}: {lines[k].strip()[:80]}")
if hits:
    print("Action buttons never sit inside a list box; put them in a ListActionSection above or below the box:")
    print("\n".join(sorted(set(hits)))); sys.exit(1)
