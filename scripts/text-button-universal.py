import re,sys,os
SYSTEM=re.compile(r'(\.toolbar\b|ToolbarItem|\.alert\(|confirmationDialog\(|\b(?:TopBar)?Menu\s*[({]|(?<![\w.])contextMenu\s*[({]|\.contextMenu|\.swipeActions|removeDownloadsDialog)')
OWN_MENU=re.compile(r'\bfunc\s+contextMenu\b')
BTN=re.compile(r"(?<![A-Za-z])Button\s*(\(\s*\"|\(\s*action:|\{)")
TEXT_LABEL=re.compile(r"(\)\s*\{|label:\s*\{)\s*Text\(")
def clean(line):
    return re.sub(r'"(?:[^"\\]|\\.)*"','""',line).split('//')[0]
def scan(path):
    src=open(path).read().split('\n')
    stack=[]  # (depth_at_open, is_system)
    depth=0; out=[]
    for i,line in enumerate(src):
        code=clean(line)
        sysline=bool(SYSTEM.search(OWN_MENU.sub('func _',code)))
        insys=any(s for _,s in stack) or sysline
        m=BTN.search(code)
        if m and not insys:
            # find end of button expression and check for buttonStyle within its trailing modifiers
            d=0; j=i; started=False; end=i
            while j<len(src):
                c=clean(src[j])
                for ch in (c[m.start():] if j==i else c):
                    if ch in '({[': d+=1; started=True
                    elif ch in ')}]': d-=1
                if started and d<=0: end=j; break
                j+=1
            closure=not m.group(1).endswith('"')
            span=' '.join([code[m.start():]]+[clean(x) for x in src[i+1:end+1]])
            text_label=not closure or bool(TEXT_LABEL.search(span))
            k=end+1; styled=not text_label
            while k<len(src) and src[k].strip().startswith('.'):
                if '.buttonStyle(' in src[k] or 'role: .destructive' in src[k]: styled=True
                k+=1
            if '.buttonStyle(' in src[end] : styled=True
            if closure and any('.foregroundStyle(' in x for x in src[i:end+1]): styled=True
            if not styled: out.append((i+1,line.strip()[:90]))
        opens=code.count('{')+code.count('(')
        closes=code.count('}')+code.count(')')
        if sysline: stack.append((depth,True))
        depth+=opens-closes
        while stack and depth<=stack[-1][0]: stack.pop()
    return out
root=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','Backroom')
allow=set()
allow_path=os.path.join(os.path.dirname(os.path.abspath(__file__)),'text-button-universal.allow')
if os.path.exists(allow_path):
    allow={l.strip() for l in open(allow_path) if l.strip()}
if not os.path.isdir(root):
    print(f"{root}: no such folder, so no button was read"); sys.exit(1)
if not any(f.endswith('.swift') for _,_,fs in os.walk(root) for f in fs):
    print(f"{root}: no Swift files, so no button was read"); sys.exit(1)
hits=[]
for dp,_,fs in os.walk(root):
    if 'MCUI' in dp or 'Chroma' in dp: continue
    for f in fs:
        if f.endswith('.swift'):
            for n,l in scan(os.path.join(dp,f)):
                if l not in allow: hits.append(f"{os.path.relpath(os.path.join(dp,f),root)}:{n}: {l}")
if hits:
    print("Text buttons outside toolbars, menus and popups use .buttonStyle(.universal) or .universalCompact (plain ones show blue):")
    print("\n".join(hits)); sys.exit(1)
