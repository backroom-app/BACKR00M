#!/bin/zsh
here=${0:A:h}/..
command -v swiftlint >/dev/null 2>&1 || exec $here/skip-step.sh "lint-probes: no swiftlint, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf $tmpdir' EXIT
cp $here/../.swiftlint.yml $tmpdir/
fail=0
n=0
rules=(no_qualified_system_name no_qualified_log no_qualified_cache no_qualified_lock_or_queue no_qualified_keychain no_qualified_crypto_name np_host_fence no_deliberate_trick)
fired() {
  local out=$1 rule found=()
  for rule in $rules; do [[ $out == *"($rule)"* ]] && found+=$rule; done
  print -r -- "${(j: :)found}"
}
check() {
  local place=$1 body=$2 want=$3
  n=$((n + 1))
  mkdir -p $tmpdir/${place:h}
  print -r -- "$body" > $tmpdir/$place
  local out code
  out=$(cd $tmpdir && swiftlint lint --quiet --no-cache $place 2>&1)
  code=$?
  rm -f $tmpdir/$place
  if [[ $code -ne 0 && $code -ne 2 || $out == *'Fatal error'* ]]; then
    print -r -- "FAIL: swiftlint did not run on $place (exit $code): ${out[1,200]}"; fail=1; return
  fi
  local got=$(fired "$out")
  [[ $got == $want ]] && return
  print -r -- "FAIL: in $place, '$body' should be stopped by [${want}] and was stopped by [${got}]"; fail=1
}

typeset -A places=(
  ordinary Backroom/Views/Library/ZZProbe.swift
  chroma Backroom/Views/Settings/Chroma/ZZProbe.swift
  mcui Backroom/Views/MCUI/ZZProbe.swift
  store Backroom/Backend/Store/ZZOther.swift
  work Backroom/Backend/Support/Work.swift
  debuglog Backroom/Core/Shared/DebugLog.swift
  unavailable Backroom/Core/Shared/Unavailable.swift
  keychain Backroom/Backend/Support/KeychainStore.swift
  credentials Backroom/Backend/Store/CredentialsFile.swift
  hashing Backroom/Core/Shared/Hashing.swift
  nphost Backroom/Views/NowPlaying/NowPlayingHost.swift
)
typeset -A forms=(
  thread 'let zz = Foundation.Thread.current'
  log 'func zz() { Foundation.NSLog("x") }'
  cache 'let zz = Foundation.NSCache<NSString, NSString>()'
  lock 'let zz = Foundation.NSLock()'
  dispatch 'let zz = Dispatch.DispatchQueue(label: "z")'
  security 'let zz = Security.SecItemDelete'
  crypto 'typealias ZZ = CryptoKit.SymmetricKey'
  nphost 'let zz = ProcessInfo.processInfo.environment["AMR_NP_HOST"]'
)
typeset -A matches=(
  no_qualified_system_name 'thread log cache lock dispatch'
  no_qualified_log 'log'
  no_qualified_cache 'cache'
  no_qualified_lock_or_queue 'lock dispatch'
  no_qualified_keychain 'security'
  no_qualified_crypto_name 'crypto'
  np_host_fence 'nphost'
)
typeset -A allowedIn=(
  no_qualified_system_name 'store work debuglog unavailable credentials'
  no_qualified_log 'debuglog unavailable'
  no_qualified_cache 'store unavailable credentials'
  no_qualified_lock_or_queue 'store work unavailable credentials'
  no_qualified_keychain 'keychain unavailable'
  no_qualified_crypto_name 'keychain credentials hashing unavailable'
  np_host_fence 'nphost'
)
for place in ${(k)places}; do
  for form in ${(k)forms}; do
    want=()
    for rule in $rules; do
      (( ${${=matches[$rule]}[(Ie)$form]} )) || continue
      (( ${${=allowedIn[$rule]}[(Ie)$place]} )) && continue
      want+=$rule
    done
    check $places[$place] $forms[$form] "${(j: :)want}"
  done
done

ordinary=$places[ordinary]
for form in \
  'typealias ZZ = Foundation.NSLock' \
  'let zz: [Foundation.NSLock] = []' \
  'func zz(_ lock: Foundation.NSLock) {}' \
  'final class ZZ: Foundation.OperationQueue, @unchecked Sendable {}' \
  'extension Foundation.OperationQueue { func zz() {} }' \
  'let zz = Foundation .NSLock()' \
  $'let zz = Foundation\n    .NSLock()' \
  'let zz = `Foundation`.NSLock()' \
  'let zz = os.OSAllocatedUnfairLock()'; do
  check $ordinary "$form" 'no_qualified_system_name no_qualified_lock_or_queue'
done
check $ordinary 'let zz: Foundation.NSCache<NSString, NSString>? = nil' 'no_qualified_system_name no_qualified_cache'
check $ordinary 'func zz(_ key: CryptoKit.SymmetricKey) {}' 'no_qualified_crypto_name'
check $places[debuglog] 'func zz(_ list: CVaListPointer) { Foundation.NSLogv("x", list) }' ''
check $places[nphost] 'let zz = "AMR_NP_HOST"' ''
check $ordinary 'let zz = "Foundation.NSLock"' ''
tricks=(
  'let zz = Mirror(reflecting: 1).children'
  $'let zz = Mirror(\n    reflecting: 1)'
  'let zz = unsafeBitCast(1, to: UInt.self)'
  'let zz = Swift.unsafeBitCast(1, to: UInt.self)'
  'func zz(_ a: AnyObject) -> ZZ { unsafeDowncast(a, to: ZZ.self) }'
  'func zz() { var a = 1; withUnsafeMutablePointer(to: &a) { _ in } }'
  'func zz() { var a = [UInt8](); a.withUnsafeMutableBytes({ _ in }) }'
  'let zz = UnsafeMutableRawPointer(bitPattern: 1)'
  'let zz: UnsafeMutablePointer<Int>? = nil'
  'func zz(_ k: AnyKeyPath) { _ = k as! ReferenceWritableKeyPath<ZZ, Int> }'
  'func zz(_ k: AnyKeyPath) { _ = k as? ReferenceWritableKeyPath<ZZ, Int> }'
  'func zz(_ k: AnyKeyPath) { _ = k as! WritableKeyPath<ZZ, Int> }'
  'func zz(_ k: AnyKeyPath) { _ = k as? WritableKeyPath<ZZ, Int> }'
  'func zz() { a.$b.assign(to: &$c) }'
  'func zz() { a.$b.assign(to: \.c, on: d) }'
)
for form in $tricks; do
  check $ordinary "$form" 'no_deliberate_trick'
  check Backroom/Backend/State/ZZProbe.swift "$form" 'no_deliberate_trick'
  check Backroom/Debug/ZZProbe.swift "$form" ''
  check $places[mcui] "$form" ''
  check $places[chroma] "$form" ''
  check Tests/BackroomCoreTests/ZZProbe.swift "$form" ''
done
check $places[unavailable] 'func zz(_ r: UnsafeMutablePointer<CFTypeRef?>?) -> Int32 { 0 }' ''
check $ordinary 'let zz = "Mirror(reflecting: x) unsafeBitCast("' ''
check $ordinary 'let zz = withUnsafePointer(to: 1) { _ in 0 }' ''
check $ordinary 'let zz: WritableKeyPath<ZZ, Int> = \ZZ.a' ''
check $ordinary 'func zz() { a.assign(from: b) }' ''
[[ $fail -eq 0 ]] && print "lint-probes: $n probes ok"
exit $fail
