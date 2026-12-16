#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fail=0
check() {
  local root=$1 f=0
  local reg=$root/Backroom/Backend/Modules/ModuleRegistry.swift svc=$root/Backroom/Backend/LastFM/ScrobbleService.swift
  local lanes=$root/Backroom/Backend/LastFM/ModuleScrobbles.swift engine=$root/Backroom/Backend/Modules/ModuleEngine.swift
  grep -q 'if !handing.isEmpty, !ModuleHandoff.allowed(sourceURL: module.sourceURL.absoluteString,' $reg || { print -r -- "keys Backroom holds go only to modules ModuleHandoff allows (pinned, made by Backroom)"; f=1 }
  grep -q 'credentials\[credential.name\] = runtime.secrets.placeholder(for: credential.value, hosts: credential.hosts, signs: credential.signs)' $engine || { print -r -- "handed keys must reach the module as stand-ins"; f=1 }
  grep -q 'return try await client.scrobble(items)' $svc || { print -r -- "Last.fm scrobbles fall back to Backroom's own client when the module has no answer"; f=1 }
  grep -q 'try await client.updateNowPlaying(item)' $svc || { print -r -- "Now Playing on Last.fm falls back to Backroom's own client"; f=1 }
  grep -q 'let answer = await ModuleRegistry.shared.scrobble(target: "lastfm", items, handing: handing)' $svc || { print -r -- "Last.fm scrobbles try the scrobble module first"; f=1 }
  grep -q 'filter { $0.ready && !Self.builtIn.contains($0.id) }' $lanes || { print -r -- "module queues must leave Last.fm and Backroom to their own queue"; f=1 }
  grep -A1 'case .retry, .signedOut, nil:' $lanes | grep -qx '                return' || { print -r -- "a module queue must keep plays it could not send"; f=1 }
  return $f
}
check . || { print -r -- "FAIL the real tree fails the module scrobble check"; fail=1 }
plant() {
  local why=$1 file=$2 from=$3 to=$4
  rm -rf $tmpdir/tree && mkdir -p $tmpdir/tree && rsync -a --include='*/' --include='*.swift' --exclude='*' Backroom/ $tmpdir/tree/Backroom/
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$tmpdir/tree/$file" "$from" "$to" || { print -r -- "FAIL plant text gone ($why)"; fail=1; return }
  check $tmpdir/tree >/dev/null && { print -r -- "FAIL the check passed $why"; fail=1 }
}
plant "Backroom's keys handed to any module" Backroom/Backend/Modules/ModuleRegistry.swift 'if !handing.isEmpty, !ModuleHandoff.allowed(' 'if false, !ModuleHandoff.allowed('
plant "handed keys given as plain values" Backroom/Backend/Modules/ModuleEngine.swift 'credentials[credential.name] = runtime.secrets.placeholder(for: credential.value, hosts: credential.hosts, signs: credential.signs)' 'credentials[credential.name] = credential.value'
plant "no fallback when the module fails" Backroom/Backend/LastFM/ScrobbleService.swift 'return try await client.scrobble(items)' 'throw LastFMClient.LastFMError.notConfigured'
plant "Last.fm queued twice" Backroom/Backend/LastFM/ModuleScrobbles.swift 'filter { $0.ready && !Self.builtIn.contains($0.id) }' 'filter { $0.ready }'
plant "unsent plays dropped" Backroom/Backend/LastFM/ModuleScrobbles.swift 'case .retry, .signedOut, nil:
                return' 'case .retry, .signedOut, nil:
                queues[target] = []'
exit $fail
