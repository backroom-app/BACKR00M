#!/bin/zsh
root=${AMR_GUARD_ROOT:-${0:A:h}/..}
engine=$root/Backroom/Backend/Modules/ModuleEngine.swift
fail=0
need() { grep -qF -- "$1" $engine || { print -r -- "module-secrets: $2"; fail=1 } }
fetch=$(awk '/let nativeFetch: @convention\(block\)/ { on = 1 } on { print } on && /context.setObject\(nativeFetch/ { exit }' $engine)
[[ -n $fetch ]] || { print -r -- "module-secrets: nativeFetch not found"; exit 1 }
first=$(print -r -- "$fetch" | grep -nF 'namespace.secrets.fill(asked)' | head -1 | cut -d: -f1)
url=$(print -r -- "$fetch" | grep -nF 'guard let url = Self.webURL(urlString)' | head -1 | cut -d: -f1)
[[ -n $first && -n $url && $first -lt $url ]] || { print -r -- "module-secrets: nativeFetch must fill a module's keys (ModuleSecrets.fill) before it reads the address"; fail=1 }
print -r -- "$fetch" | grep -qF 'callbackBox.value.call(withArguments: [ModuleSecrets.refusal' || { print -r -- "module-secrets: a key put in a request to another server must be refused"; fail=1 }
print -r -- "$fetch" | grep -qF 'found.hiding(secrets.hide)' || { print -r -- "module-secrets: replies must hide keys a server echoes (ModuleSecrets.hide)"; fail=1 }
print -r -- "$fetch" | grep -qF 'carriesSecret: carriesSecret' || { print -r -- "module-secrets: a request carrying a key must not follow a redirect to another server"; fail=1 }
need 'if keepsHost.current.contains(task.taskIdentifier), from.host?.lowercased() != to.host?.lowercased() { return nil }' "redirects of requests that carry a key must stay on that server"
need 'guard let data = namespace?.secrets.signing(Data(base64Encoded: b64) ?? Data()) else { return "" }' "hashing may use only keys marked for signing (ModuleSecrets.signing)"
need 'let key = secrets.signing(Data(base64Encoded: keyB64) ?? Data()) else { return "" }' "HMAC keys may use only keys marked for signing"
need 'value = runtime.secrets.placeholder(for: value, hosts: ModuleSecrets.sendsTo(setting.sendsTo, hosts: runtime.hosts, servers: servers),' "secret settings must reach the module as a stand-in (ModuleSecrets.placeholder), never the value"
need 'if let problem = ModuleSecrets.sendsToProblem(label: setting.label, declared: setting.sendsTo, hosts: hosts, serverKeys: serverKeys) {' "a secret setting that names a server the module doesn't list must stop it loading"
hits=$(grep -nE 'settings\[setting\.key\] = \["value": value' $engine)
[[ -z $hits ]] || { print -r -- "module-secrets: a setting's value goes to the module without the secret check"; fail=1 }
exit $fail
