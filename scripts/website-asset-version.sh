#!/bin/sh
cd "${1:-$(dirname "$0")/../website}" || exit 1
exec python3 -I - "$2" <<'PY'
import glob, hashlib, re, sys
stamp = sys.argv[1] == '--stamp'
assets = ['styles.css', 'site.js', 'img/icons.svg']
want = {a: hashlib.sha256(open(a, 'rb').read()).hexdigest()[:8] for a in assets}
pattern = re.compile(r'((?:href|src)=")(/?)(' + '|'.join(map(re.escape, assets)) + r')(\?v=[0-9a-f]*)?(?=[#"])')
stale = []
for page in sorted(glob.glob('*.html')):
    text = open(page).read()
    new = pattern.sub(lambda m: m[1] + m[2] + m[3] + '?v=' + want[m[3]], text)
    if new != text:
        stale.append(page)
        if stamp:
            open(page, 'w').write(new)
if stale and not stamp:
    print('FAIL: saved browser copies would break these pages: ' + ' '.join(stale))
    print('Run: scripts/website-asset-version.sh website --stamp')
    sys.exit(1)
print('OK: website files carry their current version')
PY
