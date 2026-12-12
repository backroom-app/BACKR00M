import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
args = [a for a in sys.argv[1:] if not a.startswith('--')]
root = args[0] if args else os.path.join(here, '..', 'Backroom')
baseline_path = os.path.join(here, 'top-bar-icons.baseline')
assets = os.path.join(root, 'Assets.xcassets', 'HandDrawnB')
SKIP_DIRS = ('MCUI', 'Chroma')
SHARED = 'ToolbarChrome.swift'
APPLE_ONLY = {'qrcode'}

START = re.compile(r'\.toolbar\s*(\{|\((?!\s*\.(hidden|visible|automatic)\b))|\bToolbarItem(Group)?\s*\(|some ToolbarContent\s*\{')
NESTED = re.compile(r'\.(popover|sheet|fullScreenCover|alert|confirmationDialog)\s*\(')
MENU = re.compile(r'\bTopBarMenu\s*\(')
STRUCT = re.compile(r'\bstruct\s+(\w+)\b[^{]*:[^{]*\b(View|ToolbarContent)\b[^{]*\{')
NAMED = re.compile(r'\b([A-Z]\w*)\s*\(')
SYMBOL = re.compile(r'\bTopBar(Button|Menu)\s*\(\s*systemName:\s*([^,]+),')

CLOSE = 'no close X in a top bar: sheets close by swiping down'
BLANK = 'a hand-drawn image put straight into a top bar draws blank: use TopBarButton / TopBarMenu'
CHECK = 'a confirm checkmark in a top bar is the shared TopBarCheckmark'
BAR_RULES = [
    (re.compile(r'role:\s*\.close\b|"xmark"'), CLOSE),
    (re.compile(r'Image\(\s*icon:|\b(Label|Button|Menu)\s*\([^)]*\bicon:'), BLANK),
]
EVERYWHERE = [
    (re.compile(r'TopBarButton\(\s*systemName:[^,]*"checkmark"(?!.*\blook:)'), CHECK),
    (re.compile(r'TopBarButton\(\s*systemName:[^,]*"xmark"(?!.*\blook:)'), CLOSE),
    (re.compile(r'Button\(\s*role:\s*\.confirm\b'), CHECK),
]


def clean(line):
    return re.sub(r'"(?:[^"\\]|\\.)*"', lambda m: m.group(0) if m.group(0) in ('"xmark"', '"checkmark"') else '""', line).split('//')[0]


def block(lines, i, col):
    depth = 0
    started = False
    j = i
    while j < len(lines):
        text = lines[j][col:] if j == i else lines[j]
        for ch in text:
            if ch in '({':
                depth += 1
                started = True
            elif ch in ')}':
                depth -= 1
        if started and depth <= 0:
            return j
        j += 1
    return len(lines) - 1


def marks(lines, pattern):
    on = [False] * len(lines)
    for i, line in enumerate(lines):
        for m in pattern.finditer(line):
            end = block(lines, i, m.start())
            for n in range(i, end + 1):
                on[n] = True
    return on


def load(path):
    raw = open(path).read().split('\n')
    lines = [clean(x) for x in raw]
    return {'raw': raw, 'lines': lines, 'bar': marks(lines, START),
            'nested': marks(lines, NESTED), 'menu': marks(lines, MENU), 'hosted': [False] * len(lines)}


def structs(files):
    found = {}
    for path, f in files.items():
        for i, line in enumerate(f['lines']):
            for m in STRUCT.finditer(line):
                found.setdefault(m.group(1), []).append((path, i, block(f['lines'], i, m.start())))
    return found


def host(files):
    found = structs(files)
    queue = []
    for path, f in files.items():
        for i, line in enumerate(f['lines']):
            if f['bar'][i] and not f['nested'][i] and not f['menu'][i]:
                queue += NAMED.findall(line)
    seen = set()
    while queue:
        name = queue.pop()
        if name in seen or name not in found:
            continue
        seen.add(name)
        for path, start, end in found[name]:
            f = files[path]
            for n in range(start, end + 1):
                if f['nested'][n] or f['menu'][n]:
                    continue
                f['hosted'][n] = True
                queue += NAMED.findall(f['lines'][n])


def scan(f):
    raw, lines, bar, nested, menu = f['raw'], f['lines'], f['bar'], f['nested'], f['menu']
    out = []
    for i, line in enumerate(lines):
        rules = list(EVERYWHERE)
        if (bar[i] or f['hosted'][i]) and not nested[i]:
            rules += [(r, why) for r, why in BAR_RULES if not (menu[i] and why == BLANK)]
        for rule, why in rules:
            if rule.search(line):
                out.append((i + 1, raw[i].strip(), why))
                break
    for i, line in enumerate(lines):
        for m in SYMBOL.finditer(raw[i]):
            for name in re.findall(r'"([^"]+)"', m.group(2)):
                if name in APPLE_ONLY:
                    continue
                if os.path.isdir(assets) and not os.path.isdir(os.path.join(assets, name + '.symbolset')):
                    out.append((i + 1, raw[i].strip(), f'"{name}" has no hand-drawn copy: add it, or add it to APPLE_ONLY once checked as an Apple symbol'))
    return out


files = {}
for dp, dirs, names in os.walk(root):
    dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
    for name in sorted(names):
        if name.endswith('.swift') and name != SHARED:
            path = os.path.join(dp, name)
            files[path] = load(path)
host(files)
hits = []
for path, f in files.items():
    rel = os.path.relpath(path, root)
    for n, line, why in scan(f):
        hits.append((f"{rel}: {line}", f"{rel}:{n}: {line}  ({why})"))
known = set()
if not args and os.path.exists(baseline_path):
    known = {l.rstrip('\n') for l in open(baseline_path) if l.strip()}
if '--write-baseline' in sys.argv:
    open(baseline_path, 'w').write(''.join(sorted({k + '\n' for k, _ in hits})))
    sys.exit(0)
new = [shown for key, shown in hits if key not in known]
if new:
    print("Top-bar buttons always show an icon: TopBarButton / TopBarMenu draw it (hand-drawn, else Apple's symbol), there is no close X (swipe down closes a sheet), and a confirm checkmark is the shared TopBarCheckmark:")
    print("\n".join(new))
    sys.exit(1)
