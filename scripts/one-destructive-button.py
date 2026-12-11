import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, '..', 'Backroom')
SHARED = 'UniversalButton.swift'
SKIP_DIRS = ('MCUI', 'Chroma')
BTN = re.compile(r'(?<![A-Za-z.])Button\s*[({]')
RED = re.compile(r'\.(tint|foregroundStyle|foregroundColor)\(\s*(Color)?\.red\b')
QUIET_STYLES = ('.buttonStyle(.plain)', '.buttonStyle(.borderless)', '.buttonStyle(PlainButtonStyle())')


def clean(line):
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', line).split('//')[0]


def expression_end(src, i, start):
    depth = 0
    started = False
    j = i
    while j < len(src):
        code = clean(src[j])
        for ch in (code[start:] if j == i else code):
            if ch in '({[':
                depth += 1
                started = True
            elif ch in ')}]':
                depth -= 1
        if started and depth <= 0:
            return j
        j += 1
    return len(src) - 1


def header(src, i, start):
    text = clean(src[i])[start:]
    if re.match(r'Button\s*\{', text):
        return ''
    j = i
    while text.count('(') > text.count(')') and j + 1 < len(src):
        j += 1
        text += ' ' + clean(src[j])
    depth = 0
    for k, ch in enumerate(text):
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
            if depth == 0:
                return text[:k + 1]
    return text


def modifiers(src, end):
    mods = [clean(src[end])]
    k = end + 1
    while k < len(src) and src[k].strip().startswith('.'):
        mods.append(clean(src[k]))
        k += 1
    return ' '.join(mods)


def scan(path):
    src = open(path).read().split('\n')
    hits = []
    shared = os.path.basename(path) == SHARED
    for i, line in enumerate(src):
        code = clean(line)
        if not shared and os.path.basename(path) != 'ToolbarChrome.swift' and re.search(r'\.tint\(\s*(Color)?\.red\b', code):
            hits.append((i + 1, line.strip(), 'hand-tinted red'))
        if shared:
            continue
        for m in BTN.finditer(code):
            end = expression_end(src, i, m.start())
            head = header(src, i, m.start())
            mods = modifiers(src, end)
            body = ' '.join(clean(x) for x in src[i:end + 1])
            styled = '.buttonStyle(' in mods and not any(q in mods for q in QUIET_STYLES)
            if not styled:
                continue
            if 'role: .destructive' in head:
                hits.append((i + 1, line.strip(), 'styled destructive button'))
            elif RED.search(body) or RED.search(mods):
                hits.append((i + 1, line.strip(), 'red action button'))
    return hits


def shared_problems(path):
    text = open(path).read()
    m = re.search(r'^struct DestructiveButton\b.*?^}', text, re.S | re.M)
    if not m:
        return ['DestructiveButton is missing']
    body = m.group(0)
    out = []
    if 'exclamationmark.triangle' not in body:
        out.append('DestructiveButton has no warning icon (exclamationmark.triangle)')
    style = re.search(r'^struct RedGlassButtonStyle\b.*?^}', text, re.S | re.M)
    glass = style.group(0) if style else ''
    if ('.buttonStyle(.redGlass)' not in body or '.glassProminent' in body
            or '.glassEffect(.regular.tint(Palette.destructive)' not in glass):
        out.append('DestructiveButton is not red glass (.buttonStyle(.redGlass): see-through glass tinted Palette.destructive, no solid .glassProminent fill)')
    if not re.search(r'\.(bold\(\)|weight\(\.bold\)|fontWeight\(\.bold\))', body) or '.foregroundStyle(.white)' not in body:
        out.append('DestructiveButton text is not bold white (.bold() and .foregroundStyle(.white))')
    return out


hits = []
problems = []
for dp, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for f in sorted(files):
        if not f.endswith('.swift'):
            continue
        path = os.path.join(dp, f)
        rel = os.path.relpath(path, root)
        for n, l, why in scan(path):
            hits.append(f"{rel}:{n}: {l[:100]}  ({why})")
        if f == SHARED:
            problems += [f"{rel}: {p}" for p in shared_problems(path)]
if hits or problems:
    print("Red (dangerous) buttons are DestructiveButton (UniversalButton.swift): red glass, bold white text and the warning icon, from one shared style. No styled Button with role: .destructive, no red tint or red label on an action button:")
    print("\n".join(problems + hits))
    sys.exit(1)
