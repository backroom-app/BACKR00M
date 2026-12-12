#!/bin/zsh
here=${0:A:h}/..
command -v swiftlint >/dev/null 2>&1 || exec $here/skip-step.sh "lint-probes: no swiftlint, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf $tmpdir' EXIT
cp $here/../.swiftlint.yml $tmpdir/
fail=0
n=0
rules=(no_qualified_system_name no_qualified_log no_qualified_cache no_qualified_lock_or_queue no_qualified_keychain no_qualified_crypto_name np_host_fence no_reflection_reach no_bit_cast no_writable_key_path_cast no_publisher_copy_assign no_raw_object_write no_token_from_memory)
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
  work Backroom/Backend/Work/Work.swift
  debuglog Backroom/Core/Shared/DebugLog.swift
  unavailable Backroom/Core/Shared/Unavailable.swift
  keychain Backroom/Backend/Support/KeychainStore.swift
  credentials Backroom/Backend/SavedData/CredentialsFile.swift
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
  no_reflection_reach 'let zz = Mirror(reflecting: 1).children'
  no_reflection_reach $'let zz = Mirror(\n    reflecting: 1)'
  no_reflection_reach 'let zz = Mirror.init(reflecting: 1)'
  no_reflection_reach 'func zz(_ a: Any) { _forEachField(of: ZZ.self) { _, _, _, _ in true } }'
  no_reflection_reach 'func zz(_ a: Any) { _openExistential(a, do: zy) }'
  no_bit_cast 'let zz = unsafeBitCast(1, to: UInt.self)'
  no_bit_cast 'let zz = Swift.unsafeBitCast(1, to: UInt.self)'
  no_bit_cast 'func zz(_ a: AnyObject) -> ZZ { unsafeDowncast(a, to: ZZ.self) }'
  no_writable_key_path_cast 'func zz(_ k: AnyKeyPath) { _ = k as! ReferenceWritableKeyPath<ZZ, Int> }'
  no_writable_key_path_cast 'func zz(_ k: AnyKeyPath) { _ = k as? WritableKeyPath<ZZ, Int> }'
  no_writable_key_path_cast 'func zz(_ k: AnyKeyPath) { _ = k as! (ReferenceWritableKeyPath<A, B>) }'
  no_writable_key_path_cast 'func zz(_ k: AnyKeyPath) { _ = k as? Swift.ReferenceWritableKeyPath<ZZ, Int> }'
  no_publisher_copy_assign 'func zz() { a.$b.assign(to: &c.$d) }'
  no_publisher_copy_assign 'func zz() { a.$b.assign(to: &other) }'
  no_raw_object_write 'func zz(_ a: AnyObject) { _ = Unmanaged.passUnretained(a).toOpaque() }'
  no_raw_object_write 'func zz(_ p: UnsafeMutableRawPointer) { p.storeBytes(of: 1, as: Int.self) }'
  no_raw_object_write 'func zz() { withUnsafeTemporaryAllocation(of: Int.self, capacity: 1) { _ in } }'
  no_raw_object_write 'func zz(_ a: AnyObject, _ i: Ivar) { object_setIvar(a, i, nil) }'
  no_raw_object_write 'let zz = class_getInstanceVariable(ZZ.self, "a")'
  no_token_from_memory 'struct ZZ: ~Copyable {}'
  no_token_from_memory 'let zz = MemoryLayout<LibraryWrite>.size'
  no_token_from_memory 'let zz = LibraryWrite.self'
)
for rule form in $tricks; do
  check $ordinary "$form" $rule
  check Backroom/Backend/State/ZZProbe.swift "$form" $rule
  check Backroom/Debug/ZZProbe.swift "$form" ''
  check $places[mcui] "$form" ''
done
for form in \
  'func zz() { a.$b.assign(to: &$x) }' \
  'func zz() { a.$b.assign(to: &self.$x) }' \
  'let zz = UnsafeMutablePointer<Float>.allocate(capacity: 1)' \
  'func zz() { var x = 1; withUnsafeMutablePointer(to: &x) { _ in } }' \
  'let zz = "Mirror(reflecting: x) unsafeBitCast( toOpaque ~Copyable LibraryWrite.self as! WritableKeyPath assign(to: &a)"' \
  'let zz = withUnsafePointer(to: 1) { _ in 0 }' \
  'let zz: WritableKeyPath<ZZ, Int> = \ZZ.a' \
  'func zz() { a.assign(from: b) }'; do
  check $ordinary "$form" ''
done
[[ $fail -eq 0 ]] && print "lint-probes: $n probes ok"
exit $fail
