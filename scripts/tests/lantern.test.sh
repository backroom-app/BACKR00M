#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
core=$app/Backend/Support/Lantern.swift
test=$PWD/scripts/tests/lantern/main.swift
shared=$PWD/scripts/tests/lantern/server-token.json
fail=0

python3 - "$shared" <<'EOF' || fail=1
import base64, json, sys
try:
    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
    from cryptography.hazmat.primitives import serialization
except ImportError:
    print("lantern: python cryptography missing, the server pass was not checked in Python")
    sys.exit(0)
def unpadded(text):
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))
shared = json.load(open(sys.argv[1]))
body, signature = shared["token"].split(".")
payload = unpadded(body)
raw = base64.b64decode(shared["public_key"])
seed = Ed25519PrivateKey.from_private_bytes(bytes.fromhex(shared["test_seed_hex"]))
fail = 0
def expect(ok, what):
    global fail
    if not ok:
        print("FAIL " + what)
        fail = 1
expect(seed.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw) == raw,
       "the server's test seed makes its public key (Python)")
expect(payload == shared["payload_json"].encode(), "the server's test pass carries its payload bytes (Python)")
try:
    Ed25519PublicKey.from_public_bytes(raw).verify(unpadded(signature), payload)
except Exception:
    expect(False, "the server's test pass signature checks out (Python)")
fields = json.loads(payload)
expect(list(fields) == ["v", "sub", "dev", "f", "iat", "exp"], "the pass fields are v, sub, dev, f, iat, exp in that order")
expect(fields["v"] == 1 and fields["sub"] == shared["user"] and fields["dev"] == shared["device"]
       and fields["f"] == shared["features"] and fields["iat"] == shared["iat"] and fields["exp"] == shared["exp"],
       "the pass fields match the shared file")
expect(fields["exp"] - fields["iat"] <= 7 * 86400, "the server's test pass lasts at most 7 days")
expect("=" not in shared["token"] and "+" not in shared["token"] and "/" not in shared["token"],
       "the pass is base64url with no padding")
sys.exit(fail)
EOF

out=$tmpdir/lantern-test
print -r -- 'import CryptoKit' > $tmpdir/probe.swift
if swiftc -typecheck $tmpdir/probe.swift >/dev/null 2>&1; then
  if swiftc -swift-version 6 -o "$out" "$core" "$test" >$tmpdir/build.log 2>&1; then
    "$out" "$shared" || fail=1
  else
    echo "FAIL the Lantern pass test does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
  fi
else
  pkg=$tmpdir/pkg
  mkdir -p $pkg/Sources/LanternCheck
  cp "$core" "$test" $pkg/Sources/LanternCheck/
  cat > $pkg/Package.swift <<'EOF'
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "LanternCheck",
    dependencies: [.package(url: "https://github.com/apple/swift-crypto.git", exact: "3.10.0")],
    targets: [.executableTarget(name: "LanternCheck", dependencies: [.product(name: "Crypto", package: "swift-crypto")])]
)
EOF
  if ! swift package --package-path $pkg --scratch-path $tmpdir/build resolve >$tmpdir/resolve.log 2>&1; then
    echo "lantern: skipped, no CryptoKit (swift-crypto could not be fetched)"
  elif swift build --package-path $pkg --scratch-path $tmpdir/build >$tmpdir/build.log 2>&1; then
    $tmpdir/build/debug/LanternCheck "$shared" || fail=1
  else
    echo "FAIL the Lantern pass test does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
  fi
fi
exit $fail
