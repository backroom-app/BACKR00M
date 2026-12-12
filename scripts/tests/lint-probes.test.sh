#!/bin/zsh
here=${0:A:h}/..
command -v swiftlint >/dev/null 2>&1 || exec $here/skip-step.sh "lint-probes: no swiftlint, skipped"
t=$(mktemp -d); trap 'rm -rf $t' EXIT
cp $here/../.swiftlint.yml $t/
fail=0
n=0
plant() {
  local place=$1 body=$2
  n=$((n + 1))
  mkdir -p $t/${place:h}
  print -r -- "$body" > $t/$place
  out=$(cd $t && swiftlint lint --quiet --strict --no-cache $place 2>&1)
  code=$?
  rm -f $t/$place
}
stopped() {
  plant $1 $2
  [[ $code -ne 0 ]] && return
  print -r -- "FAIL: lint let this through in $1: $2"; fail=1
}
allowed() {
  plant $1 $2
  [[ $code -eq 0 ]] && return
  print -r -- "FAIL: lint stopped an allowed use in $1: $2"; print -r -- "$out" | head -3; fail=1
}
app=Backroom
ordinary=$app/Views/Library/ZZProbe.swift
for form in \
  'let zz = Foundation.NSLock()' \
  'typealias ZZ = Foundation.NSLock' \
  'let zz: Foundation.NSCache<NSString, NSString>? = nil' \
  'let zz: [Foundation.NSLock] = []' \
  'func zz(_ lock: Foundation.NSLock) {}' \
  'final class ZZ: Foundation.OperationQueue, @unchecked Sendable {}' \
  'extension Foundation.OperationQueue { func zz() {} }' \
  'let zz = Foundation .NSLock()' \
  $'let zz = Foundation\n    .NSLock()' \
  'let zz = `Foundation`.NSLock()' \
  'let zz = Dispatch.DispatchQueue(label: "z")' \
  'let zz = os.OSAllocatedUnfairLock()' \
  'typealias ZZ = CryptoKit.SymmetricKey' \
  'func zz(_ key: CryptoKit.SymmetricKey) {}' \
  'let zz = Security.SecItemDelete' \
  'let zz = ProcessInfo.processInfo.environment["AMR_NP_HOST"]'; do
  stopped $ordinary "$form"
done
for place in Backroom/Views/Settings/Chroma/ZZProbe.swift Backroom/Views/MCUI/ZZProbe.swift; do
  stopped $place 'let zz = Foundation.NSCache<NSString, NSString>()'
  stopped $place 'typealias ZZ = CryptoKit.SymmetricKey'
done
stopped Backroom/Backend/Store/ZZOther.swift 'typealias ZZ = CryptoKit.SymmetricKey'
stopped Backroom/Backend/Support/Work.swift 'let zz = Foundation.NSCache<NSString, NSString>()'
stopped Backroom/Backend/Support/Work.swift 'func zz() { Foundation.NSLog("x") }'
stopped Backroom/Core/Shared/DebugLog.swift 'let zz = Foundation.NSLock()'
stopped Backroom/Backend/Store/ZZOther.swift 'func zz() { Foundation.NSLog("x") }'
allowed Backroom/Core/Shared/DebugLog.swift 'func zz(_ list: CVaListPointer) { Foundation.NSLogv("x", list) }'
allowed Backroom/Backend/Support/Work.swift 'typealias ZZ = Foundation.OperationQueue'
allowed Backroom/Backend/Store/ZZOther.swift 'let zz = Foundation.NSCache<NSString, NSString>()'
allowed Backroom/Backend/Store/ZZOther.swift 'let zz = Foundation.NSLock()'
allowed Backroom/Backend/Store/CredentialsFile.swift 'typealias ZZ = CryptoKit.SymmetricKey'
allowed Backroom/Backend/Support/KeychainStore.swift 'let zz = Security.SecItemDelete'
allowed Backroom/Core/Shared/Hashing.swift 'typealias ZZ = CryptoKit.SymmetricKey'
allowed Backroom/Views/NowPlaying/NowPlayingHost.swift 'let zz = "AMR_NP_HOST"'
[[ $fail -eq 0 ]] && print "lint-probes: $n probes ok"
exit $fail
