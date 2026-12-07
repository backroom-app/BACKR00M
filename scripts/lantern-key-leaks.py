import base64, os, re, subprocess, sys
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
named = re.compile(rb"(?i)priv|secret|seed|signing")
token = re.compile(rb"(?<![A-Za-z0-9+/_=-])([A-Za-z0-9+/_-]{43}=?)(?![A-Za-z0-9+/_=-])|(?<![0-9A-Za-z])([0-9a-fA-F]{64})(?![0-9A-Za-z])")
found = []

def b64(text):
    text = text.rstrip(b"=").replace(b"-", b"+").replace(b"_", b"/")
    try:
        return base64.b64decode(text + b"=" * (-len(text) % 4), validate=True)
    except ValueError:
        return None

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
    at = data.find(prefix)
    while at >= 0:
        if len(data) >= at + 48:
            hit(name, "an Ed25519 private key in binary (DER)", data[at + 16:at + 48])
        at = data.find(prefix, at + 1)
    if re.search(rb"-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY-----", data):
        hit(name, "a PEM private key")
    for m in re.finditer(rb"LANTERN_SIGNING_KEY\s*[=:]\s*[\"']?([A-Za-z0-9+/]{20,}=*)", data):
        der = b64(m.group(1))
        hit(name, "a LANTERN_SIGNING_KEY value", der[16:] if der and len(der) == 48 and der.startswith(prefix) else None)
    if re.search(rb"(?i)2b(?:[\s,:]|0x|\\x){0,6}65(?:[\s,:]|0x|\\x){0,6}70", data):
        flat = re.sub(rb"0x|\\x|[\s,:]", b"", data)
    else:
        flat = b""
    for m in re.finditer(rb"(?i)302e020100300506032b657004220420([0-9a-f]{64})", flat):
        hit(name, "an Ed25519 private key in hex", bytes.fromhex(m.group(1).decode()))
    joined = re.sub(rb"\s", b"", data) if re.search(rb"M\s*C\s*4\s*C", data) else b""
    for m in re.finditer(rb"MC4CAQAwBQYDK2VwBCIEI[A-Za-z0-9+/_-]{43}", joined):
        der = b64(m.group(0))
        hit(name, "an Ed25519 private key in base64", der[16:] if der and len(der) == 48 else None)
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
print("\n".join(found))
