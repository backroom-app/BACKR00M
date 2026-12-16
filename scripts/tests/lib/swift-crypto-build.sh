swift_crypto_build() {
  local out=$1 mode=$2
  shift 2
  print -r -- 'import CryptoKit' > $tmpdir/crypto-probe.swift
  if swiftc -typecheck $tmpdir/crypto-probe.swift >/dev/null 2>&1; then
    swiftc -swift-version $mode -o "$out" "$@"
    return
  fi
  local pkg=$tmpdir/crypto-pkg
  mkdir -p $pkg/Sources/Check
  local file
  for file in "$@"; do
    if [[ -e $pkg/Sources/Check/${file:t} ]]; then
      print -r -- "swift-crypto-build: two files named ${file:t}"
      return 1
    fi
    cp "$file" $pkg/Sources/Check/
  done
  cat > $pkg/Package.swift <<EOF
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "Check",
    dependencies: [.package(url: "https://github.com/apple/swift-crypto.git", exact: "3.10.0")],
    targets: [.executableTarget(name: "Check", dependencies: [.product(name: "Crypto", package: "swift-crypto")],
                                swiftSettings: [.swiftLanguageMode(.v$mode)])]
)
EOF
  swift build -c release -Xswiftc -Onone --package-path $pkg --scratch-path $tmpdir/crypto-build || return 1
  cp $tmpdir/crypto-build/release/Check "$out"
}
