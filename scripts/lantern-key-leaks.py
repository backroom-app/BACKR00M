import base64, codecs, hashlib, os, re, subprocess, sys
root, test_seed, *public = sys.argv[1:]
skip = {bytes(32)}
if test_seed:
    skip.add(bytes.fromhex(test_seed))
for key in public:
    try:
        skip.add(base64.b64decode(key, validate=True))
    except ValueError:
        pass
prefix = bytes.fromhex("302e020100300506032b657004220420")
prefix2 = bytes.fromhex("3051020101300506032b657004220420")
named = re.compile(rb"(?i)priv|secret|seed|signing")
token = re.compile(rb"(?<![A-Za-z0-9+/_-])([A-Za-z0-9+/_-]{86}(?:==)?|[A-Za-z0-9+/_-]{43}=?)(?![A-Za-z0-9+/_=-])"
                   rb"|(?:(?<![0-9A-Za-z])|(?<=(?<![0-9A-Za-z])0[xX]))([0-9a-fA-F]{128}|[0-9a-fA-F]{64})(?![0-9A-Za-z])")
colon = re.compile(rb"(?<![0-9A-Fa-f:])((?:[0-9a-fA-F]{2}:\s*){31}[0-9a-fA-F]{2})(?![0-9A-Fa-f:])")
number = rb"(0[xX][0-9a-fA-F]{1,2}|[0-9]{1,3})(?:_?u8)?"
item = rb"(?:0[xX][0-9a-fA-F]{1,2}|[0-9]{1,3})(?:_?u8)?"
array = re.compile(rb"[\[{(]\s*((?:" + item + rb"\s*,\s*){31}(?:(?:" + item + rb"\s*,\s*){51}|(?:" + item + rb"\s*,\s*){32}|(?:" + item + rb"\s*,\s*){16})?" + item + rb")\s*,?\s*[\]})]")
escaped = re.compile(rb"(?:\\x[0-9a-fA-F]{2})+")
quoted = re.compile(rb'"((?:[^"\\\n]|\\.)*?\\x(?:[^"\\\n]|\\.)*)"|\'((?:[^\'\\\n]|\\.)*?\\x(?:[^\'\\\n]|\\.)*)\'')
spaced = re.compile(rb"(?<![0-9A-Za-z])[0-9a-fA-F]{2}(?:\s+[0-9a-fA-F]{2}){31,}(?![0-9A-Za-z])")
sizes = (32, 48, 64, 83)
found = []

P = 2 ** 255 - 19
D = -121665 * pow(121666, P - 2, P) % P

def x_of(y):
    x2 = (y * y - 1) * pow(D * y * y + 1, P - 2, P)
    x = pow(x2, (P + 3) // 8, P)
    if (x * x - x2) % P:
        x = x * pow(2, (P - 1) // 4, P) % P
    return P - x if x & 1 else x

GY = 4 * pow(5, P - 2, P) % P
G = (x_of(GY), GY, 1, x_of(GY) * GY % P)

def add(a, b):
    e1, e2 = (a[1] - a[0]) * (b[1] - b[0]) % P, (a[1] + a[0]) * (b[1] + b[0]) % P
    c, d = 2 * a[3] * b[3] * D % P, 2 * a[2] * b[2] % P
    e, f, g, h = e2 - e1, d - c, d + c, e2 + e1
    return (e * f % P, g * h % P, f * g % P, e * h % P)

derived = {}

def public_of(seed):
    if seed not in derived:
        s = int.from_bytes(hashlib.sha512(seed).digest()[:32], "little") & ((1 << 254) - 8) | (1 << 254)
        q, r = (0, 1, 1, 0), G
        while s:
            if s & 1:
                q = add(q, r)
            r = add(r, r)
            s >>= 1
        zi = pow(q[2], P - 2, P)
        derived[seed] = (q[1] * zi % P | (q[0] * zi % P & 1) << 255).to_bytes(32, "little")
    return derived[seed]

def live_key():
    text = os.environ.get("LANTERN_KEY_SCAN_PUB", "").encode()
    if not text:
        try:
            m = re.search(rb'LANTERN_PUBLIC_KEY = "([A-Za-z0-9+/]{43}=)"',
                          open(os.path.join(root, "supabase/functions/_shared/lantern-pub.ts"), "rb").read())
        except OSError:
            return None
        text = m.group(1) if m else b""
    try:
        key = base64.b64decode(text, validate=True)
    except ValueError:
        return None
    return key if len(key) == 32 and any(key) else None

live = live_key()

def b64(text):
    text = text.rstrip(b"=").replace(b"-", b"+").replace(b"_", b"/")
    try:
        return base64.b64decode(text + b"=" * (-len(text) % 4), validate=True)
    except ValueError:
        return None

def der_seed(raw):
    if raw is not None and (len(raw) == 48 and raw.startswith(prefix) or len(raw) in (48, 83) and raw.startswith(prefix2)):
        return raw[16:48]
    return None

def seed_of(raw):
    if raw is None:
        return None
    seed = der_seed(raw)
    if seed is not None:
        return seed
    return raw[:32] if len(raw) in (32, 64) else None

def hit(name, what, seed=None):
    if seed is None or seed not in skip:
        found.append(f"{name}: {what}")

listed = subprocess.run(["git", "-C", root, "ls-files", "-z"], capture_output=True, check=True).stdout
for raw in filter(None, listed.split(b"\0")):
    name = raw.decode("utf-8", "replace")
    path = os.path.join(root.encode(), raw)
    if re.search(r"(?i)\.(der|key|p8|pem|p12|pfx)$|(^|/)secret\.env$", name):
        hit(name, "a key file is tracked")
    if os.path.islink(path) or not os.path.isfile(path):
        continue
    data = open(path, "rb").read()
    for der in (prefix, prefix2):
        at = data.find(der)
        while at >= 0:
            if len(data) >= at + 48:
                hit(name, "an Ed25519 private key in binary (DER)", data[at + 16:at + 48])
            at = data.find(der, at + 1)
    if re.search(rb"-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY-----", data):
        hit(name, "a PEM private key")
    for m in re.finditer(rb"LANTERN_SIGNING_KEY\s*[=:]\s*[\"']?([A-Za-z0-9+/]{20,}=*)", data):
        hit(name, "a LANTERN_SIGNING_KEY value", der_seed(b64(m.group(1))))
    if re.search(rb"(?i)2b(?:[\s,:]|0x|\\x){0,6}65(?:[\s,:]|0x|\\x){0,6}70", data):
        flat = re.sub(rb"(?i)0x|\\x|[\s,:]", b"", data)
    else:
        flat = b""
    for m in re.finditer(rb"(?i)30(?:2e020100|51020101)300506032b657004220420([0-9a-f]{64})", flat):
        hit(name, "an Ed25519 private key in hex", bytes.fromhex(m.group(1).decode()))
    joined = re.sub(rb"\s", b"", data) if re.search(rb"M\s*(?:C\s*4|F\s*E)\s*C", data) else b""
    for m in re.finditer(rb"M(?:C4CAQAw|FECAQEw)BQYDK2VwBCIEI[A-Za-z0-9+/_-]{43}", joined):
        hit(name, "an Ed25519 private key in base64", der_seed(b64(m.group(0))))
    if re.search(rb'"kty"\s*:\s*"OKP"', data):
        for m in re.finditer(rb'"d"\s*:\s*"([A-Za-z0-9_-]{43})=?"', data):
            hit(name, "an Ed25519 private key as a JWK", b64(m.group(1)))
    low = data.lower()
    if any(word in low for word in (b"priv", b"secret", b"seed", b"signing")):
        for m in token.finditer(data):
            before = data[max(0, m.start() - 40):m.start()].rsplit(b"\n", 1)[-1]
            text = m.group(0)
            if not named.search(before) or len(set(text)) < (10 if m.group(2) else 20):
                continue
            if m.group(1) and not (re.search(rb"[0-9]", text) and re.search(rb"[A-Z]", text) and re.search(rb"[a-z]", text)):
                continue
            seed = b64(m.group(1)) if m.group(1) else bytes.fromhex(m.group(2).decode())
            if seed is not None and len(seed) == 32:
                line = data.count(b"\n", 0, m.start()) + 1
                hit(f"{name}:{line}", "a 32-byte seed next to a key-like name", seed)
        for m in colon.finditer(data):
            if named.search(data[max(0, m.start() - 40):m.start()]):
                line = data.count(b"\n", 0, m.start()) + 1
                hit(f"{name}:{line}", "a 32-byte seed next to a key-like name", bytes.fromhex(re.sub(rb"[:\s]", b"", m.group(1)).decode()))
    if live and b"\0" not in data[:8000]:
        seeds = []
        for m in token.finditer(data):
            seeds.append((m.start(), seed_of(b64(m.group(1)) if m.group(1) else bytes.fromhex(m.group(2).decode()))))
        for m in colon.finditer(data):
            seeds.append((m.start(), bytes.fromhex(re.sub(rb"[:\s]", b"", m.group(1)).decode())))
        for m in array.finditer(data):
            values = [int(v, 16) if v[:2] in (b"0x", b"0X") else int(v) for v in re.findall(number, m.group(1))]
            if all(v < 256 for v in values):
                seeds.append((m.start(), seed_of(bytes(values))))
        if b"\\x" in data:
            for m in escaped.finditer(data):
                if len(m.group(0)) // 4 in sizes:
                    seeds.append((m.start(), seed_of(bytes.fromhex(m.group(0).replace(b"\\x", b"").decode()))))
            for m in quoted.finditer(data):
                try:
                    piece = codecs.escape_decode(m.group(1) if m.group(1) is not None else m.group(2))[0]
                except ValueError:
                    continue
                if len(piece) in sizes:
                    seeds.append((m.start(), seed_of(piece)))
        for m in spaced.finditer(data):
            piece = bytes.fromhex(re.sub(rb"\s", b"", m.group(0)).decode())
            if len(piece) in sizes:
                seeds.append((m.start(), seed_of(piece)))
        for at, seed in seeds:
            if seed is not None and len(seed) == 32 and public_of(seed) == live:
                line = data.count(b"\n", 0, at) + 1
                hit(f"{name}:{line}", "the private half of the key in lantern-pub.ts")
print("\n".join(found))
