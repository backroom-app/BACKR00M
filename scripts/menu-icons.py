import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
args = [a for a in sys.argv[1:] if not a.startswith('--')]
root = args[0] if args else os.path.join(here, '..', 'Backroom')
baseline_path = os.path.join(here, 'menu-icons.baseline')
SKIP_DIRS = ('MCUI', 'MusicNP', 'Chroma')
SHARED = ('ToolbarChrome.swift', 'HandIcons.swift')

CONTEXT = re.compile(r'\.contextMenu\b')
MENU = re.compile(r'\bMenu\s*(?=[({])')
TOP_MENU = re.compile(r'\bTopBarMenu\s*\(')
BAR = re.compile(r'\.toolbar\s*[({]|\bToolbarItem(Group)?\s*\(|some ToolbarContent\s*\{')
BUTTON = re.compile(r'\bButton\s*(?=[({])')
TOGGLE = re.compile(r'\bToggle\s*(?=\()')
UIACTION = re.compile(r'\bUIAction\s*\(')
TEXT = re.compile(r'(?<![.\w])Text\s*\(')
WRAPS = re.compile(r'\b(Button|Toggle|Label|Picker|Slider|Stepper|ShareLink|Section|Menu)\s*(?=[({])')
ICON_ARG = re.compile(r'\b(icon|menuIcon|systemImage|image):')
ICONISH = re.compile(r'\bLabel\s*[({]|\bImage\s*\(|\b[A-Z]\w*Label\s*\(')
NAMED = re.compile(r'\bImage\(\s*icon:|\bicon:(?!\s*\{)|\bUIImage\.icon\(')
REF = re.compile(r'(?:(?<![\w.])|(?<=self\.))([A-Za-z_][A-Za-z0-9_]*)\b')
TYPE_REF = re.compile(r'\b([A-Z][A-Za-z0-9_]*)\s*\(')

NO_ICON = 'a menu item with no icon: give it one (Label with icon, or Button(_, icon:))'
TEXT_LINE = 'a plain text line in a menu has no icon: make it a Label with an icon (menuIcon: in a top-bar menu)'
BLANK = 'a hand-drawn icon in a top-bar menu draws blank: use menuIcon: or Image(menuIcon:) (drawn ahead, like the top-bar buttons)'


def clean(text):
    out = re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', text)
    return re.sub(r'//[^\n]*', '', out)


def block_end(text, start):
    depth = 0
    i = start
    while i < len(text):
        ch = text[i]
        if ch in '({[':
            depth += 1
        elif ch in ')}]':
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return len(text) - 1


def skip_space(text, i):
    while i < len(text) and text[i] in ' \t\n':
        i += 1
    return i


def call_parts(text, i):
    i = skip_space(text, i)
    args = None
    if i < len(text) and text[i] == '(':
        end = block_end(text, i)
        args = (i + 1, end)
        i = end + 1
    closures = []
    while True:
        j = skip_space(text, i)
        m = re.match(r'([a-zA-Z_]+):\s*\{', text[j:])
        if j < len(text) and text[j] == '{':
            end = block_end(text, j)
            closures.append((None, j + 1, end))
            i = end + 1
        elif m and (closures or args is not None):
            brace = j + m.end() - 1
            end = block_end(text, brace)
            closures.append((m.group(1), brace + 1, end))
            i = end + 1
        else:
            break
    return args, closures, i


sources = {}
for dp, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for f in sorted(files):
        if f.endswith('.swift'):
            path = os.path.join(dp, f)
            sources[os.path.relpath(path, root)] = clean(open(path).read())

types = {}
for rel, text in sources.items():
    for m in re.finditer(r'\bstruct\s+([A-Z][A-Za-z0-9_]*)\b[^{]*\{', text):
        end = block_end(text, m.end() - 1)
        body = re.search(r'\bvar\s+body\s*:\s*some\s+View\s*\{', text[m.start():end])
        if body:
            start = m.start() + body.end() - 1
            types.setdefault(m.group(1), (rel, start + 1, block_end(text, start)))


def helpers(rel):
    text = sources[rel]
    found = {}
    pattern = r'\b(?:func\s+([a-zA-Z_][A-Za-z0-9_]*)[^{]*?->\s*some\s+View\s*|var\s+([a-zA-Z_][A-Za-z0-9_]*)\s*:\s*some\s+View\s*)\{'
    for m in re.finditer(pattern, text):
        name = m.group(1) or m.group(2)
        start = m.end() - 1
        found.setdefault(name, (rel, start + 1, block_end(text, start)))
    return found


helper_cache = {}


def expand(spans, depth=2):
    out = list(spans)
    seen = {(r, s) for r, s, _ in spans}
    frontier = list(spans)
    for _ in range(depth):
        nxt = []
        for rel, s, e in frontier:
            text = sources[rel][s:e]
            if rel not in helper_cache:
                helper_cache[rel] = helpers(rel)
            local = helper_cache[rel]
            for m in REF.finditer(text):
                name = m.group(1)
                span = local.get(name)
                if span is None and name in types and TYPE_REF.match(text, m.start()):
                    span = types[name]
                if span and (span[0], span[1]) not in seen:
                    seen.add((span[0], span[1]))
                    out.append(span)
                    nxt.append(span)
        frontier = nxt
    return out


def label_has_icon(text, args, closures):
    pieces = []
    if args:
        pieces.append(text[args[0]:args[1]])
    if args and ICON_ARG.search(text[args[0]:args[1]]):
        return True
    named = [c for c in closures if c[0] == 'label']
    if named:
        pieces = [text[named[0][1]:named[0][2]]]
    elif args and re.search(r'\baction:', text[args[0]:args[1]]) and closures:
        pieces.append(text[closures[0][1]:closures[0][2]])
    elif args is None and closures:
        pieces = []
    for piece in pieces:
        if ICONISH.search(piece):
            return True
        for m in TYPE_REF.finditer(piece):
            if m.group(1) in types:
                rel, s, e = types[m.group(1)]
                if ICONISH.search(sources[rel][s:e]):
                    return True
    return False


def line_of(rel, offset):
    return sources[rel].count('\n', 0, offset) + 1


raw_lines = {}


def shown(rel, line):
    if rel not in raw_lines:
        raw_lines[rel] = open(os.path.join(root, rel)).read().split('\n')
    return raw_lines[rel][line - 1].strip()


def menu_content(text, m):
    args, closures, _ = call_parts(text, m.end())
    if args and re.search(r'\bcontent:', text[args[0]:args[1]]):
        return None
    for name, s, e in closures:
        if name in (None, 'content'):
            return (s, e)
    return None


def context_content(text, m):
    args, closures, _ = call_parts(text, m.end())
    if args:
        inner = text[args[0]:args[1]]
        mm = re.search(r'menuItems:\s*\{', inner)
        if mm:
            brace = args[0] + mm.end() - 1
            return (brace + 1, block_end(text, brace))
    for name, s, e in closures:
        if name in (None, 'menuItems'):
            return (s, e)
    return None


def bar_spans(rel):
    text = sources[rel]
    spans = []
    for m in BAR.finditer(text):
        k = m.end() - 1
        while k < len(text) and text[k] not in '({':
            k += 1
        end = block_end(text, k)
        args, closures, last = call_parts(text, k) if text[k] == '(' else (None, [], end + 1)
        spans.append((m.start(), max(end, last)))
    return spans


hits = {}


def hit(rel, offset, why):
    line = line_of(rel, offset)
    text = shown(rel, line)
    hits[(rel, line, why)] = (f"{rel}: {text}", f"{rel}:{line}: {text}  ({why})")


menus = []
top_menus = []
for rel, text in sources.items():
    if os.path.basename(rel) in SHARED:
        continue
    bars = bar_spans(rel)
    for m in CONTEXT.finditer(text):
        span = context_content(text, m)
        if span:
            menus.append((rel, span[0], span[1]))
    for m in MENU.finditer(text):
        span = menu_content(text, m)
        if span:
            menus.append((rel, span[0], span[1]))
            if any(s <= m.start() <= e for s, e in bars):
                top_menus.append((rel, span[0], span[1]))
    for m in TOP_MENU.finditer(text):
        args, closures, _ = call_parts(text, m.end() - 1)
        for name, s, e in closures:
            if name is None:
                menus.append((rel, s, e))
                top_menus.append((rel, s, e))
                break

wrapped_cache = {}


def wrapped(rel):
    if rel in wrapped_cache:
        return wrapped_cache[rel]
    text = sources[rel]
    spans = []
    for m in WRAPS.finditer(text):
        args, closures, _ = call_parts(text, m.end())
        kind = m.group(1)
        if args and kind != 'Section':
            spans.append((args[0], args[1]))
        for name, cs, ce in closures:
            if kind == 'Menu' and name != 'label':
                continue
            if kind == 'Section' and name not in ('header', 'footer'):
                continue
            spans.append((cs, ce))
        if kind == 'Section' and args:
            inner = text[args[0]:args[1]]
            if not re.search(r'\bcontent:', inner):
                spans.append((args[0], args[1]))
    wrapped_cache[rel] = spans
    return spans


checked = set()
for rel, s, e in expand(menus):
    if os.path.basename(rel) in SHARED:
        continue
    text = sources[rel]
    for m in BUTTON.finditer(text, s, e):
        if (rel, m.start()) in checked:
            continue
        checked.add((rel, m.start()))
        args, closures, _ = call_parts(text, m.end())
        if args and re.search(r'\brole:\s*\.(close|confirm)\b', text[args[0]:args[1]]) and not closures:
            continue
        if not label_has_icon(text, args, closures):
            hit(rel, m.start(), NO_ICON)
    for m in MENU.finditer(text, s, e):
        if (rel, m.start()) in checked:
            continue
        checked.add((rel, m.start()))
        args, closures, _ = call_parts(text, m.end())
        if not label_has_icon(text, args, [c for c in closures if c[0] == 'label']):
            hit(rel, m.start(), NO_ICON)
    for m in TEXT.finditer(text, s, e):
        if (rel, m.start()) in checked:
            continue
        checked.add((rel, m.start()))
        if not any(ws <= m.start() < we for ws, we in wrapped(rel)):
            hit(rel, m.start(), TEXT_LINE)
    for m in TOGGLE.finditer(text, s, e):
        if (rel, m.start()) in checked:
            continue
        checked.add((rel, m.start()))
        args, closures, _ = call_parts(text, m.end())
        if not label_has_icon(text, args, closures + [('label', c[1], c[2]) for c in closures if c[0] is None]):
            hit(rel, m.start(), NO_ICON)

for rel, s, e in expand(top_menus):
    if os.path.basename(rel) in SHARED:
        continue
    text = sources[rel]
    for m in NAMED.finditer(text, s, e):
        hit(rel, m.start(), BLANK)

for rel, text in sources.items():
    if os.path.basename(rel) in SHARED:
        continue
    for m in UIACTION.finditer(text):
        args, _, _ = call_parts(text, m.end() - 1)
        inner = text[args[0]:args[1]] if args else ''
        if not re.search(r'\bimage:\s*(?!nil\b)', inner):
            hit(rel, m.start(), NO_ICON)

found = sorted(hits.values())
if '--write-baseline' in sys.argv:
    open(baseline_path, 'w').write(''.join(sorted({k + '\n' for k, _ in found})))
    sys.exit(0)
known = set()
if not args and os.path.exists(baseline_path):
    known = {l.rstrip('\n') for l in open(baseline_path) if l.strip()}
new = [line for key, line in found if key not in known]
if new:
    print("Every menu item has an icon, and top-bar menus use menuIcon: (a hand-drawn icon put straight into a top-bar menu draws blank):")
    print("\n".join(new))
    sys.exit(1)
