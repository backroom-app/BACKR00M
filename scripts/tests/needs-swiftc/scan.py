import re, sys, pathlib
CALL = re.compile(r'(^|[;&|(!]\s*|\bif\s+|\$\(\s*|\bthen\s+|\bdo\s+)(xcrun\s+)?(swiftc|swift\s+(build|test|run|package))(\s|$)')
LIBS = ("lib/library-harness.sh", "lib/swift-crypto-build.sh")
missing = []
for path in sys.argv[1:]:
    text = pathlib.Path(path).read_text(errors="replace")
    if "needs-swiftc.sh" in text or "skip-step.sh" in text:
        continue
    compiles = any(lib in text for lib in LIBS)
    for line in text.splitlines():
        s = line.strip()
        if not s or s[0] in "#\"'":
            continue
        if CALL.search(s):
            compiles = True
            break
    if compiles:
        missing.append(path)
print("\n".join(missing))
