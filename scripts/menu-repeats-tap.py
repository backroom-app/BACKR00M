import os
import re
import sys

here = os.path.dirname(os.path.abspath(__file__))
root = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, '..', 'Backroom')
SKIP_DIRS = ('MCUI', 'Chroma')
MENU = re.compile(r'\.contextMenu\s*(\(menuItems:\s*)?\{')
ITEM = re.compile(r'(?:Button|NavigationLink|PageLink)\(\s*"((?:Open|Show|Go to|View)\b[^"]*)"[^{]*\{\s*([^{}]+?)\s*\}')
NAMED = re.compile(r'Button\(\s*"((?:Open|Show|Go to|View)\b[^"]*)"[^{)]*?action:\s*([A-Za-z_][A-Za-z0-9_.]*)\s*\)')
REACH = 60


def block_end(text, start):
    depth = 0
    for k in range(start, len(text)):
        if text[k] == '{':
            depth += 1
        elif text[k] == '}':
            depth -= 1
            if depth == 0:
                return k
    return len(text)


def squash(s):
    return re.sub(r'\s+', ' ', s).strip()


hits = []
for dp, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
    for f in sorted(files):
        if not f.endswith('.swift'):
            continue
        path = os.path.join(dp, f)
        text = open(path).read()
        for m in MENU.finditer(text):
            brace = m.end() - 1
            end = block_end(text, brace)
            menu = text[brace:end]
            lines_before = text[:m.start()].split('\n')
            row = squash('\n'.join(lines_before[-REACH:]))
            found = [(i, squash(i.group(2)), squash(i.group(2))) for i in ITEM.finditer(menu)]
            found += [(i, i.group(2), None) for i in NAMED.finditer(menu)]
            for item, action, closure in found:
                if closure is not None:
                    repeats = len(action) >= 4 and action in row
                else:
                    taps = (f'perform: {action})', f'action: {action})', f'{{ {action}() }}')
                    repeats = any(t in row for t in taps)
                if repeats:
                    line = text[:brace + item.start()].count('\n') + 1
                    hits.append(f'{os.path.relpath(path, root)}:{line}: "{item.group(1)}" does what tapping the row already does ({action})')
if hits:
    print('A context menu never offers "Open / Show / Go to / View X" when tapping the same row already opens X (owner, Dec 14): drop the menu item.')
    print('\n'.join(hits))
    sys.exit(1)
