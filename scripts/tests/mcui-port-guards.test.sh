#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/App"
fail=0
probe() {
  local guard=$1 want=$2 line=$3
  print -r -- "$line" > "$tmpdir/App/Probe.swift"
  AMR_GUARD_ROOT=$tmpdir "scripts/$guard" App >/dev/null 2>&1
  local code=$?
  if [[ $want == caught && $code -eq 0 ]]; then
    print -r -- "$guard missed: $line"; fail=1
  elif [[ $want == passed && $code -ne 0 ]]; then
    print -r -- "$guard flagged: $line"; fail=1
  fi
}
probe mcui-no-raw-memory.sh caught 'let p = UnsafeRawPointer(x)'
probe mcui-address-comments.sh caught 'foo() // a note'
probe mcui-address-comments.sh caught '// a note'
probe mcui-unread-stops.sh caught 'func unread_0x10() -> Int { 0 }'
probe mcui-no-raw-memory.sh passed 'let p = model.pointer'
probe mcui-address-comments.sh passed 'foo() // 0x1cdec7198'
probe mcui-address-comments.sh passed 'print("see rdar://1")'
probe mcui-unread-stops.sh passed 'func unread_0x10() -> Int { fatalError("UNREAD 0x10") }'
for guard in mcui-address-comments.sh mcui-no-raw-memory.sh mcui-unread-stops.sh; do
  out=$("scripts/$guard" 2>&1) || { print -r -- "$guard fails on the app:"; print -r -- "$out"; fail=1 }
done
[[ $fail -eq 0 ]] && print "mcui-port-guards: ok"
exit $fail
