import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
args = [a for a in sys.argv[1:] if not a.startswith('--')]
root = args[0] if args else os.path.join(here, '..', 'Backroom')
baseline_path = os.path.join(here, 'sheet-heights.baseline')
SKIP_DIRS = ('MCUI', 'Chroma')
SHARED = 'SheetHeights.swift'
SHEET = re.compile(r'\.sheet\s*\(|\bHostedSheet\.present\s*\(')
COVER = re.compile(r'\.fullScreenCover\s*\(')
HEIGHTS = re.compile(r'\b(fittedSheetHeights|panelSheetHeights|socialSheet)\s*\(')
HAND = re.compile(r'\.sheetHeights\s*\(')
POPOVER = re.compile(r'\.popover\s*\(')
ARROW = re.compile(r'\b(arrowPopoverStyle|presentationCompactAdaptation)\s*\(')
BLACK = re.compile(r'\.(background|presentationBackground|containerBackground)\s*[({]\s*(Color\.black\b|\.black\b|Color\(\s*(UIColor)?\.?(secondary|tertiary)?[sS]ystem(Grouped)?Background\s*\)|Palette\.controlBackground\b)')
TYPE = re.compile(r'\b([A-Z][A-Za-z0-9_]*)\s*[({]')


def clean(line):
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', line).split('//')[0]


def block_end(text, start):
    depth = 0
    started = False
    i = start
    while i < len(text):
        ch = text[i]
        if ch in '({[':
            depth += 1
            started = True
        elif ch in ')}]':
            depth -= 1
            if started and depth == 0:
                return i
        i += 1
    return len(text) - 1


def call_text(text, start):
    end = block_end(text, start)
    k = end + 1
    while True:
        rest = text[k:]
        m = re.match(r'\s*(\{|[a-zA-Z_]+:\s*\{)', rest)
        if not m:
            break
        brace = k + m.end() - 1
        end = block_end(text, brace)
        k = end + 1
    return text[start:end + 1]


sources = {}
for dp, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for f in sorted(files):
        if f.endswith('.swift'):
            path = os.path.join(dp, f)
            sources[os.path.relpath(path, root)] = '\n'.join(clean(x) for x in open(path).read().split('\n'))

types = {}
for rel, text in sources.items():
    for m in re.finditer(r'\b(struct|class|enum)\s+([A-Z][A-Za-z0-9_]*)\b[^{]*\{', text):
        end = block_end(text, m.end() - 1)
        types.setdefault(m.group(2), '')
        types[m.group(2)] += text[m.start():end + 1]


def presented(body, seen):
    found = []
    for m in TYPE.finditer(body):
        name = m.group(1)
        if name in types and name not in seen:
            seen.add(name)
            found.append(name)
    return found


def own(body):
    parts = []
    k = 0
    for m in SHEET.finditer(body):
        if m.start() < k:
            continue
        parts.append(body[k:m.start()])
        k = m.start() + len(call_text(body, m.start() + len(m.group(0)) - 1)) + len(m.group(0)) - 1
    parts.append(body[k:])
    return ''.join(parts)


def sized(body, depth=2, seen=None, pattern=HEIGHTS):
    seen = set() if seen is None else seen
    mine = own(body)
    if pattern.search(mine):
        return True
    return depth > 0 and any(sized(types[name], depth - 1, seen, pattern) for name in presented(mine, seen))


def black(body, depth=2, seen=None):
    seen = set() if seen is None else seen
    mine = own(body)
    if BLACK.search(mine):
        return True
    return depth > 0 and any(black(types[name], depth - 1, seen) for name in presented(mine, seen))


hits = []
for rel, text in sorted(sources.items()):
    if os.path.basename(rel) == SHARED:
        continue
    for m in SHEET.finditer(text):
        line = text.count('\n', 0, m.start()) + 1
        body = call_text(text, m.start() + len(m.group(0)) - 1)
        shown = text.split('\n')[line - 1].strip()
        if not sized(body):
            hits.append((f"{rel}: {shown}", f"{rel}:{line}: {shown}  (no .fittedSheetHeights: the sheet must open at its content's height)"))
        if black(body):
            hits.append((f"{rel}: black {shown}", f"{rel}:{line}: {shown}  (a black or dark sheet background: sheets keep the system glass)"))
    for m in POPOVER.finditer(text):
        line = text.count('\n', 0, m.start()) + 1
        body = call_text(text, m.start() + len(m.group(0)) - 1)
        shown = text.split('\n')[line - 1].strip()
        if not sized(body, pattern=ARROW) and not sized(body):
            hits.append((f"{rel}: {shown}", f"{rel}:{line}: {shown}  (a popover with no arrow style opens as a sheet on iPhone: size it with .fittedSheetHeights)"))
    for m in HAND.finditer(text):
        line = text.count('\n', 0, m.start()) + 1
        shown = text.split('\n')[line - 1].strip()
        hits.append((f"{rel}: hand {shown}", f"{rel}:{line}: {shown}  (hand-picked sheet heights ignore what the sheet shows: use .fittedSheetHeights(), which opens at the content's height and grows to full only when it doesn't fit)"))
    for m in COVER.finditer(text):
        line = text.count('\n', 0, m.start()) + 1
        shown = text.split('\n')[line - 1].strip()
        hits.append((f"{rel}: cover {shown}", f"{rel}:{line}: {shown}  (full-screen cover: only for really big screens like Now Playing and video; sheets open half or fitted)"))

if '--write-baseline' in sys.argv:
    open(baseline_path, 'w').write(''.join(sorted({k + '\n' for k, _ in hits})))
    sys.exit(0)
known = set()
if not args and os.path.exists(baseline_path):
    known = {l.rstrip('\n') for l in open(baseline_path) if l.strip()}
new = [shown for key, shown in hits if key not in known]
if new:
    print("Sheets open at their content's height and grow to full only when it doesn't fit (.fittedSheetHeights), keep the system glass background, and never open as a full-screen cover:")
    print("\n".join(new))
    sys.exit(1)
