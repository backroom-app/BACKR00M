import os, re, sys
UNI = re.compile(r'buttonStyle\(\.universal|SolidGlassButtonStyle|UniversalButtonPair\(')
root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'AppleMusicReplica')

def block_end(lines, i, col):
    depth, started = 0, False
    for j in range(i, len(lines)):
        text = lines[j][col:] if j == i else lines[j]
        for ch in text:
            if ch == '{': depth += 1; started = True
            elif ch == '}':
                depth -= 1
                if started and depth == 0: return j
    return len(lines) - 1

hits = []
for dp, _, fs in os.walk(root):
    for f in fs:
        if not f.endswith('.swift') or f in ('ArrowPopover.swift', 'FocusAlbumSheet.swift'): continue
        path = os.path.join(dp, f)
        lines = open(path).read().split('\n')
        scopes = []
        for i, l in enumerate(lines):
            m = re.search(r'\.popover\(', l)
            if m:
                scopes.append((i, block_end(lines, i, m.start())))
        covered = lambda k: any(a <= k <= b for a, b in scopes)
        for i, l in enumerate(lines):
            m = re.match(r'\s*(private |fileprivate )?struct \w+', l)
            if m:
                end = block_end(lines, i, 0)
                body = range(i, end + 1)
                named = re.search(r'struct \w*(Sheet|Popover)\w*\s*(<[^>]*>)?\s*:\s*View', l)
                if named or any('arrowPopoverStyle(' in lines[k] and not covered(k) for k in body):
                    scopes.append((i, end))
        for a, b in scopes:
            for k in range(a, b + 1):
                if UNI.search(lines[k]):
                    hits.append(f"{os.path.relpath(path, root)}:{k+1}: {lines[k].strip()}")
if hits:
    print("Popovers and sheets (see-through backgrounds) never get accent buttons; use .glassPill or PopoverStepButtonStyle:")
    print("\n".join(sorted(set(hits)))); sys.exit(1)
