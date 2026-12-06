import os, re, sys
root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'AppleMusicReplica')

def strip(l):
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', l).split('//')[0]

hits = []
for dp, _, fs in os.walk(root):
    if 'MCUI' in dp or 'Chroma' in dp: continue
    for f in fs:
        if not f.endswith('.swift'): continue
        path = os.path.join(dp, f)
        lines = [strip(l) for l in open(path).read().split('\n')]
        for i, l in enumerate(lines):
            m = re.search(r'\bSection\s*(\([^)]*\))?\s*\{', l)
            if not m: continue
            depth, tops, j = 0, [], i
            started = False
            while j < len(lines):
                text = lines[j][m.end() - 1:] if j == i else lines[j]
                if depth == 1 and j != i and text.strip() and not text.strip().startswith('.') and not text.strip().startswith('}'):
                    tops.append(text.strip())
                closed = False
                for ch in text:
                    if ch == '{': depth += 1; started = True
                    elif ch == '}':
                        depth -= 1
                        if started and depth == 0: closed = True; break
                if closed: break
                j += 1
            if len(tops) == 1 and re.match(r'Button\b', tops[0]):
                hits.append(f"{os.path.relpath(path, root)}:{i + 1}: {tops[0][:70]}")
if hits:
    print("A section holding only one button draws a box around a lone button; use ListActionSection:")
    print("\n".join(hits)); sys.exit(1)
