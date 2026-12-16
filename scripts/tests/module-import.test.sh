#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fail=0
check() {
  local root=$1 f=0
  local engine=$root/Backroom/Backend/Modules/ModuleEngine.swift run=$root/Backroom/Backend/Import/WebSessionImport/ImportModuleRead.swift
  local spotify=$root/Backroom/Backend/Import/WebSessionImport/SpotifySession.swift ytm=$root/Backroom/Backend/Import/WebSessionImport/YouTubeMusicSession.swift
  local files=$root/Backroom/Views/Settings/ImportLibraryView.swift
  grep -q 'namespace.offline = type == "IMPORT"' $engine || { print -r -- "an import module must be cut off from the network"; f=1 }
  grep -q 'guard !namespace.offline else {' $engine || { print -r -- "fetch must refuse import modules"; f=1 }
  grep -q 'guard let prefix = namespace.prefix, !namespace.isStopped, !namespace.offline else {' $engine || { print -r -- "storage must refuse import modules"; f=1 }
  grep -q 'guard ModuleHosts.allows(request.url, hosts: service.hosts) else { return nil }' $run || { print -r -- "Backroom must check each request is on the service's server before it adds the sign-in"; f=1 }
  grep -q 'guard let view, let post = request.post, view.url?.host == request.url.host,' $run || { print -r -- "page requests run only on the signed-in page's own server"; f=1 }
  grep -q 'guard let bearer, request.post == nil else { return nil }' $run || { print -r -- "token requests only read (GET)"; f=1 }
  grep -q 'if let read = await ImportModuleRead.read(service: "spotify", bearer: token, progress: progress) { return .lists(read) }' $spotify || { print -r -- "Spotify import tries the import module first"; f=1 }
  grep -q 'guard await isSignedIn(token: token) else { return .anonymous }' $spotify || { print -r -- "Spotify import keeps its sign-in check"; f=1 }
  grep -q 'if let read = await ImportModuleRead.read(service: "youtubeMusic", view: view, progress: progress) { return read }' $ytm || { print -r -- "YouTube Music import tries the import module first"; f=1 }
  grep -q 'lists += LibraryImportFile.lists(file.data, fileName: file.name)' $files || { print -r -- "export files fall back to Backroom's own reader"; f=1 }
  return $f
}
check . || { print -r -- "FAIL the real tree fails the module import check"; fail=1 }
plant() {
  local why=$1 file=$2 from=$3 to=$4
  rm -rf $tmpdir/tree && mkdir -p $tmpdir/tree && rsync -a --include='*/' --include='*.swift' --exclude='*' Backroom/ $tmpdir/tree/Backroom/
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$tmpdir/tree/$file" "$from" "$to" || { print -r -- "FAIL plant text gone ($why)"; fail=1; return }
  check $tmpdir/tree >/dev/null && { print -r -- "FAIL the check passed $why"; fail=1 }
}
plant "an import module online" Backroom/Backend/Modules/ModuleEngine.swift 'namespace.offline = type == "IMPORT"' 'namespace.offline = false'
plant "a sign-in sent anywhere" Backroom/Backend/Import/WebSessionImport/ImportModuleRead.swift 'guard ModuleHosts.allows(request.url, hosts: service.hosts) else { return nil }' 'guard true else { return nil }'
plant "a page request on another server" Backroom/Backend/Import/WebSessionImport/ImportModuleRead.swift 'view.url?.host == request.url.host,' 'true,'
plant "a token request that writes" Backroom/Backend/Import/WebSessionImport/ImportModuleRead.swift 'guard let bearer, request.post == nil else { return nil }' 'guard let bearer else { return nil }'
plant "no fallback for files" Backroom/Views/Settings/ImportLibraryView.swift 'lists += LibraryImportFile.lists(file.data, fileName: file.name)' 'lists += []'
exit $fail
