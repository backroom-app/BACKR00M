import os, re, subprocess, sys, tempfile, time

ALLOWED = {"Foundation", "Combine", "Crypto", "Observation", "Dispatch"}
IMPORT = re.compile(r'^\s*(?:@\w+\s+)*import\s+(?:(?:struct|class|enum|protocol|func|var|typealias)\s+)?([A-Za-z_]+)', re.M)
ERROR = re.compile(r'^(/[^:]+\.swift):\d+:\d+: error: (.*)$', re.M)
EXEMPT = ("Backroom/Views/MCUI/", "Backroom/Views/Settings/Chroma/")


def swift_files(root, folder):
    out = []
    for d, _, names in os.walk(os.path.join(root, folder)):
        out += [os.path.join(d, n) for n in names if n.endswith(".swift")]
    return sorted(out)


def candidates(root):
    core = swift_files(root, "Backroom/Core")
    rest = []
    for f in swift_files(root, "Backroom"):
        rel = os.path.relpath(f, root)
        if rel.startswith("Backroom/Core/") or rel.startswith(EXEMPT):
            continue
        text = open(f, encoding="utf-8", errors="replace").read()
        if set(IMPORT.findall(text)) <= ALLOWED:
            rest.append(f)
    return core, rest


def run(cmd):
    p = subprocess.run(cmd, capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


def main():
    root = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
    extra = sys.argv[2:]
    work = tempfile.mkdtemp()
    combine = os.path.join(work, "combine")
    os.makedirs(combine)
    code, out = run(["swiftc", "-swift-version", "6", "-parse-as-library", "-emit-module", "-module-name", "Combine",
                     "-emit-module-path", os.path.join(combine, "Combine.swiftmodule"),
                     os.path.join(root, "scripts/tests/lib/combine-stand-in.swift")])
    if code:
        print("swift6-sil: the Combine stand-in does not build:\n" + out)
        return 1
    code, out = run(["swiftc", "-swift-version", "6", "-parse-as-library", "-emit-module", "-module-name", "Crypto",
                     "-emit-module-path", os.path.join(combine, "Crypto.swiftmodule"),
                     os.path.join(root, "scripts/swift6-sil/crypto-stand-in.swift")])
    if code:
        print("swift6-sil: the Crypto stand-in does not build:\n" + out)
        return 1
    flags = ["-swift-version", "6", "-strict-concurrency=complete", "-parse-as-library", "-module-name", "Backroom",
             "-D", "DEBUG", "-I", combine, "-wmo"]
    if extra and extra[0] == "--only":
        core, rest = [], [os.path.abspath(e) for e in extra[1:]]
    else:
        core, rest = candidates(root)
    dropped = []
    for _ in range(40):
        code, out = run(["swiftc", "-typecheck"] + flags + core + rest)
        if code == 0:
            break
        bad = {os.path.realpath(m.group(1)) for m in ERROR.finditer(out)}
        drop = [f for f in rest if os.path.realpath(f) in bad]
        if not drop or not core:
            print("swift6-sil: the files it must check do not typecheck (Backroom/Core, or the --only files):")
            print("\n".join(out.splitlines()[:40]))
            return 1
        dropped += drop
        rest = [f for f in rest if f not in drop]
    else:
        print("swift6-sil: the typecheck did not settle")
        return 1
    start = time.time()
    code, out = run(["swiftc", "-emit-sil", "-o", os.devnull] + flags + core + rest)
    took = time.time() - start
    checked = len(core) + len(rest)
    if code:
        errors = sorted({m.group(0).replace(root + "/", "") for m in ERROR.finditer(out)})
        print(f"swift6-sil: Swift 6 SIL checks (region isolation, sendability) fail in files the typecheck passes ({checked} files):")
        print("\n".join(errors[:40]) or "\n".join(out.splitlines()[-30:]))
        return 1
    print(f"swift6-sil: {checked} files pass swiftc -emit-sil -wmo -swift-version 6 -strict-concurrency=complete "
          f"({len(core)} Core, {len(rest)} more that import only {', '.join(sorted(ALLOWED))}; "
          f"{len(dropped)} such files left out because they need app code Linux cannot build; SIL pass {took:.0f}s)")
    if os.environ.get("AMR_SIL_VERBOSE"):
        print("left out:\n" + "\n".join(os.path.relpath(f, root) for f in dropped))
    return 0


if __name__ == "__main__":
    sys.exit(main())
