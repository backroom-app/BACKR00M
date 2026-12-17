#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0

check() {
  local e=$1 r=$2 a=$3 bad=0
  grep -qF 'guard ModuleHosts.allows(url, hosts: namespace.hosts) else {' $e || { print -r -- "a module fetch is not checked against its servers"; bad=1 }
  grep -qF 'URLSession(configuration: ModuleEngine.moduleFetchConfiguration, delegate: redirects, delegateQueue: nil)' $e || { print -r -- "module redirects are not checked"; bad=1 }
  grep -qF 'ModuleHosts.allowsRedirect(from: from, to: to, hosts: hosts.current) else { return nil }' $e || { print -r -- "the redirect check does not stop an unlisted redirect"; bad=1 }
  grep -qF 'let listed = ModuleHosts.listed(result.property("hosts")?.toArray())' $e || { print -r -- "a module's server list is not read"; bad=1 }
  grep -qF 'if let problem = ModuleHosts.loadProblem(listed) {' $e || { print -r -- "a module without a server list still loads"; bad=1 }
  grep -qF 'module.runtime.hosts = ModuleHostConsent.reachable(' $e || { print -r -- "a module reaches servers the user did not allow"; bad=1 }
  grep -qF 'NetworkLedger.refused(name)' $e || { print -r -- "refused module requests are not in Network Activity"; bad=1 }
  grep -qF 'NetworkLedger.module(name)' $e || { print -r -- "module requests are not in Network Activity"; bad=1 }
  [[ $(grep -c 'URLSession\.shared\|URLSession(configuration' $e) == 1 ]] || { print -r -- "the module engine has another session"; bad=1 }
  grep -qF 'let asks = ModuleHostConsent.asks(declared: module.info.hosts, allowed: allowedHosts(module.url),' $r || { print -r -- "installing a module does not ask about new servers"; bad=1 }
  grep -qF 'if ModuleHostConsent.reviews(asks: asks, codeChanged: codeChanged, verified: module.review.verified),' $r || { print -r -- "a module installs without the ask its new servers or new code need"; bad=1 }
  grep -qF 'FileDefaults.shared.set(info.hosts, forKey: ModuleHostConsent.key(for: url.absoluteString))' $r || { print -r -- "installing does not record the servers allowed"; bad=1 }
  grep -qF 'review: .of(sourceURL: url.absoluteString, hosts: info.hosts, previous: previous))' $r || { print -r -- "the review does not show the module's servers"; bad=1 }
  grep -qF '.flatMap { ModuleHosts.allows($0, hosts: hosts) ? $0 : nil }' $r || { print -r -- "tracker addresses are not checked against the module's servers"; bad=1 }
  grep -qF '.moduleServersAsk()' $a || { print -r -- "the server ask is shown nowhere"; bad=1 }
  return $bad
}

set -- Backroom/Backend/Modules/ModuleEngine.swift Backroom/Backend/Modules/ModuleRegistry.swift Backroom/App/BackroomApp.swift
engine=$1 registry=$2 app=$3
out=$(check $engine $registry $app) || { print -r -- "FAIL the module server lock is not wired:"; print -r -- "$out"; fail=1 }

cp $engine $tmpdir/engine.swift
sed -i.bak 's/guard ModuleHosts.allows(url, hosts: namespace.hosts) else {/if false {/' $tmpdir/engine.swift && rm -f $tmpdir/engine.swift.bak
check $tmpdir/engine.swift $registry $app >/dev/null && { print -r -- "FAIL an unchecked module fetch passed"; fail=1 }
cp $engine $tmpdir/engine.swift
sed -i.bak 's/, delegate: redirects, delegateQueue: nil//' $tmpdir/engine.swift && rm -f $tmpdir/engine.swift.bak
check $tmpdir/engine.swift $registry $app >/dev/null && { print -r -- "FAIL a module session without the redirect check passed"; fail=1 }
cp $registry $tmpdir/registry.swift
sed -i.bak 's/\.flatMap { ModuleHosts.allows(\$0, hosts: hosts) ? \$0 : nil }//' $tmpdir/registry.swift && rm -f $tmpdir/registry.swift.bak
check $engine $tmpdir/registry.swift $app >/dev/null && { print -r -- "FAIL unchecked tracker addresses passed"; fail=1 }
cp $registry $tmpdir/registry.swift
sed -i.bak 's/if ModuleHostConsent.reviews(asks: asks, codeChanged: codeChanged, verified: module.review.verified),/if false,/' $tmpdir/registry.swift && rm -f $tmpdir/registry.swift.bak
check $engine $tmpdir/registry.swift $app >/dev/null && { print -r -- "FAIL an install that skips the server ask passed"; fail=1 }
exit $fail
