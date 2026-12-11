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
HEIGHTS = re.compile(r'\b(sheetHeights|fittedSheetHeights|socialSheet)\s*\(')
POPOVER = re.compile(r'\.popover\s*\(')
ARROW = re.compile(r'\b(arrowPopoverStyle|presentationCompactAdaptation)\s*\(')
BLACK = re.compile(r'\.(background|presentationBackground)\(\s*(Color\.black|\.black)\b')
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


def sized(body, depth=2, seen=None, pattern=HEIGHTS):
    seen = set() if seen is None else seen
    if pattern.search(body):
        return True
    return depth > 0 and any(sized(types[name], depth - 1, seen, pattern) for name in presented(body, seen))


def black(body):
    if BLACK.search(body):
        return True
    seen = set()
    return any(BLACK.search(types[name]) for name in presented(body, seen))


hits = []
for rel, text in sorted(sources.items()):
    if os.path.basename(rel) == SHARED:
        continue
    for m in SHEET.finditer(text):
        line = text.count('\n', 0, m.start()) + 1
        body = call_text(text, m.start() + len(m.group(0)) - 1)
        shown = text.split('\n')[line - 1].strip()
        if not sized(body):
            hits.append((f"{rel}: {shown}", f"{rel}:{line}: {shown}  (no .sheetHeights / .fittedSheetHeights: say how tall the sheet opens)"))
        if black(body):
            hits.append((f"{rel}: black {shown}", f"{rel}:{line}: {shown}  (a black sheet background: sheets keep the system glass)"))
    for m in POPOVER.finditer(text):
        line = text.count('\n', 0, m.start()) + 1
        body = call_text(text, m.start() + len(m.group(0)) - 1)
        shown = text.split('\n')[line - 1].strip()
        if not sized(body, pattern=ARROW) and not sized(body):
            hits.append((f"{rel}: {shown}", f"{rel}:{line}: {shown}  (a popover with no arrow style opens as a sheet on iPhone: say how tall with .sheetHeights / .fittedSheetHeights)"))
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
    print("Sheets say how tall they open (.sheetHeights, or .fittedSheetHeights to pick half or full from what they show), keep the system background, and never open as a full-screen cover:")
    print("\n".join(new))
    sys.exit(1)
