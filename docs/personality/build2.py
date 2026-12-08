import json, shutil
from pathlib import Path

S = Path('/tmp/claude-0/s/740226803968/scratchpad')
SRC = Path('/home/user/BACKR00M/docs/ui-library/round-5.html').read_text()
H = json.loads((S / 'build/hand.json').read_text())
OUT = S / 'site'
(OUT / 'fonts').mkdir(parents=True, exist_ok=True)

css = SRC[SRC.index('<style>') + 7:SRC.index('</style>')]
js = SRC[SRC.index('<script>\n{') + len('<script>\n{'):SRC.index('const DEC = [')]

PHONE = {
    'play': 'play', 'pause': 'pause', 'fwd': 'skip-forward', 'dots': 'ellipsis', 'share': 'share', 'chev': 'chevron-right',
    'back': 'chevron-left', 'pencil': 'pencil', 'star': 'star@f', 'starO': 'star', 'search': 'search', 'clock': 'clock',
    'plus': 'plus', 'shuf': 'shuffle', 'dl': 'circle-arrow-down', 'disc': 'disc-3', 'check': 'check', 'chart': 'chart-column',
    'list': 'list', 'loc': 'radar', 'lib': 'library', 'create': 'cloud-upload', 'queue': 'list-music', 'key': 'key-round',
    'palette': 'palette', 'puzzle': 'puzzle', 'people': 'users', 'rect': 'table', 'doc': 'file-text', 'mail': 'mail',
    'info': 'info', 'addpl': 'list-plus', 'next': 'list-start', 'after': 'list-end', 'pin': 'pin', 'editp': 'pencil',
    'less': 'circle-minus', 'trash': 'trash-2', 'grid': 'layout-grid', '4unpin': 'pin-off', '4hist': 'history',
    '4note': 'music', '5imp': 'import',
}
TOP = [
    ('text.badge.plus', 17, 'Add to Playlist', 'list-plus'), ('square.and.arrow.up', 17, 'Share', 'share'),
    ('ellipsis', 11, 'More', 'ellipsis'), ('trash', 10, 'Delete', 'trash-2'), ('play.fill', 9, 'Play', 'play'),
    ('music.note', 8, 'Song', 'music'), ('chevron.right', 8, 'Open', 'chevron-right'), ('checkmark', 8, 'Done', 'check'),
    ('pencil', 7, 'Edit', 'pencil'), ('xmark', 6, 'Close', 'x'), ('plus', 6, 'Add', 'plus'), ('shuffle', 5, 'Shuffle', 'shuffle'),
    ('exclamationmark.triangle', 5, 'Warning', 'triangle-alert'),
    ('text.line.first.and.arrowtriangle.forward', 4, 'Play Next', 'list-start'), ('square.stack', 4, 'Versions', 'layers'),
    ('scissors', 4, 'Trim', 'scissors'), ('archivebox', 4, 'Archive', 'archive'), ('plus.square', 3, 'New', 'square-plus'),
    ('paperclip', 3, 'Attach file', 'paperclip'), ('music.mic', 3, 'Lyrics', 'mic-vocal'), ('forward.fill', 3, 'Skip', 'skip-forward'),
    ('arrow.clockwise', 3, 'Retry', 'rotate-cw'), ('waveform', 2, 'Audio quality', 'audio-waveform'), ('timer', 2, 'Sleep timer', 'timer'),
]
SEEN = [('Trackers tab', 'radar'), ('Stats tab', 'chart-column'), ('Library tab', 'library'), ('Create tab', 'cloud-upload'),
        ('Queue tab', 'list-music'), ('Favorites', 'star@f'), ('Search', 'search'), ('Download', 'circle-arrow-down'),
        ('Back', 'chevron-left'), ('Notifications', 'bell'), ('Pin', 'pin'), ('Pause', 'pause'), ('Play Later', 'list-end')]
SCREENS = [
    ('lib', 'Library home', "pinsPhone4(el)"), ('album', 'Album page', "albumPhone4(el, 'right')"),
    ('artist', 'Artist page', "artistPhone3(el, 'barplus')"), ('playlist', 'Playlist', "playlistPhone3(el)"),
    ('stats', 'Stats', "statsPhone3(el)"), ('search', 'Search', "searchPhone3(el)"),
    ('settings', 'Settings', "settingsPhone3(el)"), ('empty', 'Empty Library', "emptyLibraryPhone5(el)"),
]

page_css = r'''
@font-face{font-family:"IBM Plex Mono";src:url(fonts/IBMPlexMono-Regular.woff2) format("woff2");font-weight:400;font-display:swap}
@font-face{font-family:"IBM Plex Mono";src:url(fonts/IBMPlexMono-Medium.woff2) format("woff2");font-weight:500;font-display:swap}
@font-face{font-family:"IBM Plex Mono";src:url(fonts/IBMPlexMono-SemiBold.woff2) format("woff2");font-weight:600;font-display:swap}
:root{--mono:"IBM Plex Mono",ui-monospace,Menlo,monospace;--sf:-apple-system,BlinkMacSystemFont,"SF Pro Text",system-ui,sans-serif}
body{font-family:var(--sf);padding-bottom:60px}
h1,h2,h3,.ttl{font-family:var(--mono);text-transform:uppercase;font-weight:500;letter-spacing:.04em}
.ph{font-family:var(--sf)}
.ph .bdt{font-family:var(--mono)!important;text-transform:uppercase!important;font-weight:500!important;letter-spacing:.04em!important}
.z{position:relative}
.z::after{content:"";position:absolute;left:50%;top:52%;width:.15em;height:.15em;margin:-.075em 0 0 -.075em;border-radius:50%;background:currentColor}
.hd .hs{fill:none!important;stroke:currentColor!important;stroke-linecap:round;stroke-linejoin:round}
.hd .hf{fill:currentColor!important;stroke:none!important}
.sec{margin:34px 0 4px;font-size:20px}
.secp{color:var(--sub);margin:4px 0 14px;max-width:78ch;font-size:15px}
.word{font-family:var(--mono);font-weight:500;letter-spacing:.04em;font-size:clamp(48px,10vw,110px);line-height:1;margin:6px 0 12px}
.vs{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,420px),1fr));gap:8px}
.card{background:#0d0d0e;border:1px solid var(--line);border-radius:14px;padding:12px 14px}
.card small{display:block;color:var(--sub);font-size:12px;margin-bottom:6px}
.ic{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,250px),1fr));gap:8px}
.icc{display:grid;grid-template-columns:38px 38px minmax(0,1fr);gap:10px;align-items:center;background:#0d0d0e;border:1px solid var(--line);border-radius:14px;padding:10px 12px;color:#fff}
.icc svg{width:28px;height:28px;justify-self:center}
.icc b{display:block;font-size:14px}
.icc span{display:block;color:var(--sub);font-size:11.5px;overflow-wrap:anywhere;line-height:1.3}
.ich{display:grid;grid-template-columns:38px 38px minmax(0,1fr);gap:10px;color:var(--sub);font-size:11px;padding:0 12px 6px;text-align:center}
.pairs{display:grid;gap:28px}
.pair h3{font-size:16px;margin:0 0 8px}
.two{display:grid;grid-auto-flow:column;grid-auto-columns:minmax(230px,1fr);gap:10px;max-width:1100px;overflow-x:auto;scrollbar-width:none}
.two .o{padding:8px}
.two .oh{margin:0 0 6px 2px;font-size:13px}
'''

ico = lambda k, n: f'<svg viewBox="0 0 24 24" class="hd" aria-hidden="true">{H[k][n]}</svg>'
icon_cards = ''.join(f'<div class="icc">{ico("a", n)}{ico("b", n)}<div><b>{label}</b><span>{sf} · {u} uses</span></div></div>' for sf, u, label, n in TOP)
seen_cards = ''.join(f'<div class="icc">{ico("a", n)}{ico("b", n)}<div><b>{label}</b></div></div>' for label, n in SEEN)
pairs = ''.join(
    f'<section class="pair" id="s-{k}"><h3>{t}</h3><div class="two">'
    f'<div class="o"><div class="oh"><span class="tag">Today</span></div><div class="fit"><div class="ph" id="t-{k}"></div></div></div>'
    f'<div class="o"><div class="oh"><span class="tag new">A</span>Sketch icons</div><div class="fit"><div class="ph" id="a-{k}"></div></div></div>'
    f'<div class="o"><div class="oh"><span class="tag new">B</span>Marker icons</div><div class="fit"><div class="ph" id="b-{k}"></div></div></div>'
    f'</div></section>' for k, t, _ in SCREENS)
draws = ',\n'.join(f"  ['{k}', el => {call}]" for k, _, call in SCREENS)
used = {v for v in PHONE.values()}
HA = {n: H['a'][n] for n in used}
HB = {n: H['b'][n] for n in used}

html = f'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>BACKD00R Font and Icons</title>
<meta name="claude:search" content="BACKD00R music app: titles in uppercase IBM Plex Mono, Apple's font with dotted zeros for everything else, and two hand-drawn icon styles, shown on the UI Library screens next to today's look.">
<style>{css}
{page_css}</style>
</head>
<body>
<div class="wrap">
  <h1>BACKD00R: font and icons</h1>
  <p class="lede">Titles in IBM Plex Mono, everything else in Apple's font with a dot in every zero, and hand-drawn icons, on the screens from the UI Library. Nothing in the app changes from this page.</p>

  <h2 class="sec">Font</h2>
  <p class="secp">Titles only: IBM Plex Mono, upper case, regular weight, a little spacing between letters. Everything else stays Apple's font, with a dot in each zero (Apple's font has no dotted zero: in the app it would come from one tiny font of our own that holds only the dotted zero, so every other letter stays Apple's).</p>
  <div class="word">BACKD00R</div>
  <div class="vs">
    <div class="card"><small>Library</small><div class="ttl" style="font-size:28px">Library</div><div class="ttl" style="font-size:18px;margin-top:10px">Recently Added</div><div style="font-size:17px;margin-top:6px">Songs for the Long Drive Home</div><div class="zz" style="font-size:15px;color:#8d8d94">Mira Lux · 2020 · 10 songs, 40 min</div></div>
    <div class="card"><small>Stats and Settings</small><div class="ttl" style="font-size:28px">Stats</div><div class="zz" style="font-size:22px;font-weight:700;margin-top:8px">1,040 tracks · 2,100 plays</div><div class="zz" style="font-size:15px;color:#8d8d94;margin-top:4px">0.4 GB of 1 GB used</div></div>
  </div>

  <h2 class="sec">Icons</h2>
  <p class="secp">Two hand-drawn styles, both traced from one open icon set (Lucide, ISC licence) by a drawing library (rough.js, MIT), so every icon wobbles the same way and can be saved into the app as fixed shapes. A: sketch, a light double line. B: marker, one thick line. The 24 the app uses most, by how many places use them, then the ones on screen all the time.</p>
  <div class="ich"><span>A</span><span>B</span><span></span></div>
  <div class="ic">{icon_cards}</div>
  <h3 class="sec" style="font-size:16px">On every screen</h3>
  <div class="ic">{seen_cards}</div>

  <h2 class="sec">Screens</h2>
  <p class="secp">Today, then A and B: the same fonts (Plex Mono titles, dotted zeros), sketch or marker icons. On a phone, swipe a row sideways. The phones work: tap and scroll them.</p>
  <div class="pairs">{pairs}</div>
</div>
<script>
{{
{js}
const HS = {{ a: {json.dumps(HA)}, b: {json.dumps(HB)} }};
const CK = {json.dumps(PHONE)};
const tagIcons = (o, pre) => {{ for (const k in o) o[k] = o[k].replace('<svg', `<svg data-i="${{pre}}${{k}}"`) }};
tagIcons(K.I, ''); tagIcons(I4, '4'); tagIcons(I5, '5');
const swap = (root, set) => {{
  for (const s of root.querySelectorAll('svg[data-i]:not([data-c])')) {{
    s.dataset.c = '1'; const n = CK[s.dataset.i]; if (!n) continue;
    const cs = getComputedStyle(s); const col = cs.fill && cs.fill.startsWith('rgb') ? cs.fill : cs.color;
    s.style.color = col; s.classList.add('hd'); s.setAttribute('viewBox', '0 0 24 24'); s.innerHTML = HS[set][n];
  }}
}};
const zeros = root => {{
  const w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {{ acceptNode: n => n.data.includes('0') && !n.parentElement.closest('.z,.bdt,.ttl,svg,input,textarea') ? 1 : 2 }});
  const list = []; while (w.nextNode()) list.push(w.currentNode);
  for (const n of list) {{
    const f = document.createDocumentFragment();
    n.data.split(/(0)/).forEach(p => {{ if (p === '0') {{ const z = document.createElement('span'); z.className = 'z'; z.textContent = '0'; f.append(z) }} else if (p) f.append(p) }});
    n.replaceWith(f);
  }}
}};
const titles = root => {{
  for (const el of root.querySelectorAll('*')) {{
    if (el.closest('svg') || el.classList.contains('bdt')) continue;
    const txt = [...el.childNodes].filter(c => c.nodeType === 3).map(c => c.data).join('').trim();
    if (!/[A-Za-z]/.test(txt)) continue;
    const cs = getComputedStyle(el);
    if (parseFloat(cs.fontSize) >= 17 && parseInt(cs.fontWeight) >= 600) el.classList.add('bdt');
  }}
}};
const bd = (root, set) => {{
  const run = () => {{ swap(root, set); titles(root); zeros(root); cutFade(root) }};
  run(); new MutationObserver(run).observe(root, {{ childList: true, subtree: true }});
}};
window.cutFade = (root) => {{ for (const el of (root || document).querySelectorAll('.f')) el.classList.toggle('cut', el.scrollWidth > el.clientWidth + 1) }};
for (const el of document.querySelectorAll('.zz')) zeros(el);
const DRAW = [
{draws}
];
for (const [k, draw] of DRAW) {{
  try {{ draw(document.getElementById('t-' + k)) }} catch (e) {{ console.error('today', k, e) }}
  for (const set of ['a', 'b']) {{
    const el = document.getElementById(set + '-' + k);
    try {{ draw(el); bd(el, set) }} catch (e) {{ console.error(set, k, e) }}
  }}
}}
const fits = [...document.querySelectorAll('.fit')];
const fit = () => {{
  for (const f of fits) {{
    const w = f.clientWidth; if (!w) continue;
    const sc = Math.min(1, w / 340, Math.max(.4, (innerHeight - 160) / 640));
    f.style.setProperty('--s', sc); f.style.height = 640 * sc + 'px';
  }}
  cutFade();
}};
new ResizeObserver(fit).observe(document.querySelector('.wrap')); addEventListener('resize', fit); fit();
document.fonts && document.fonts.ready.then(fit);
}}
</script>
</body>
</html>
'''
(OUT / 'index.html').write_text(html)
print('ok', len(html))
