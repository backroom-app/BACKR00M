#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
if ! out=$(zsh scripts/module-secrets-wiring.sh 2>&1); then
  print -r -- "FAIL the real engine fails module-secrets-wiring:"; print -r -- "$out"; fail=1
fi
plant() {
  local why=$1 from=$2 to=$3
  local target=$probe_root/Backroom/Backend/Modules/ModuleEngine.swift
  cp "$target" "$probe_root/kept.plant"
  if python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$target" "$from" "$to"; then
    AMR_GUARD_ROOT=$probe_root zsh scripts/module-secrets-wiring.sh >/dev/null 2>&1 && { print -r -- "FAIL module-secrets-wiring passed $why"; fail=1 }
  else
    print -r -- "FAIL plant text gone ($why)"; fail=1
  fi
  mv "$probe_root/kept.plant" "$target"
}

plant "keys filled after the address is read" 'guard let filled = namespace.secrets.fill(asked) else {' 'guard let filled = Optional(asked) else {'
plant "a refused key still sent" 'callbackBox.value.call(withArguments: [ModuleSecrets.refusal as NSString, NSNull()])' 'callbackBox.value.call(withArguments: [NSNull()])'
plant "echoed keys shown to the module" 'found.hiding(secrets.hide)' 'found'
plant "a key following a redirect elsewhere" 'carriesSecret: carriesSecret' 'carriesSecret: false'
plant "redirects not held to the key's server" ', from.host?.lowercased() != to.host?.lowercased() { return nil }' ' { }'
plant "any key hashed" 'guard let data = namespace?.secrets.signing(Data(base64Encoded: b64) ?? Data()) else { return "" }' 'let data = Data(base64Encoded: b64) ?? Data()'
plant "the plain key handed to the module" 'value = runtime.secrets.placeholder(for: value,' '_ = runtime.secrets.placeholder(for: value,'
plant "a key sent to a server the module doesn't list" 'if let problem = ModuleSecrets.sendsToProblem(label: setting.label, declared: setting.sendsTo, hosts: hosts, serverKeys: serverKeys) {' 'if let problem = Optional<String>.none {'
exit $fail
