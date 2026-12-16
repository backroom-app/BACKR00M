#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fail=0
check() {
  local root=$1 f=0
  local reg=$root/Backroom/Backend/Modules/ModuleRegistry.swift back=$root/Backroom/Backend/Artwork/OtherCovers.swift
  local album=$root/Backroom/Views/Album/LocalAlbumView.swift sheet=$root/Backroom/Views/Album/OtherCoversSheet.swift
  grep -q 'let found = CoverChoice.list(rows, hosts: engine.handBackHosts(module.moduleID))' $reg || { print -r -- "covers must be held to the servers of the module that named them (CoverChoice.list with its hosts)"; f=1 }
  grep -q 'for module in catalogModules(with: "covers")' $reg || { print -r -- "covers come from the user's cover modules in their order"; f=1 }
  grep -q 'return await ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes)' $back || { print -r -- "a picked cover downloads through ArtworkDownload within the still-cover limit"; f=1 }
  grep -q 'saveCover(into: currentAlbum) { await OtherCovers.download(choice.url) }' $album || { print -r -- "a picked cover is saved like a chosen photo (size and decode checks, Undo)"; f=1 }
  grep -q 'onOtherCovers: ModuleRegistry.shared.findsCovers ?' $album || { print -r -- "Other Covers shows only when a cover module is installed"; f=1 }
  grep -q 'ArtworkView(url: choice.thumb' $sheet || { print -r -- "the sheet draws covers through ArtworkView"; f=1 }
  grep -qE 'URLSession|Data\(contentsOf' $back $sheet && { print -r -- "cover art fetches its own way"; f=1 }
  return $f
}
check . || { print -r -- "FAIL the real tree fails the other-covers check"; fail=1 }
plant() {
  local why=$1 file=$2 from=$3 to=$4
  rm -rf $tmpdir/tree && mkdir -p $tmpdir/tree && rsync -a --include='*/' --include='*.swift' --exclude='*' Backroom/ $tmpdir/tree/Backroom/
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert a in s, a; open(p,"w").write(s.replace(a,b,1))' "$tmpdir/tree/$file" "$from" "$to" || { print -r -- "FAIL plant text gone ($why)"; fail=1; return }
  check $tmpdir/tree >/dev/null && { print -r -- "FAIL the check passed $why"; fail=1 }
}
plant "covers from any server" Backroom/Backend/Modules/ModuleRegistry.swift 'hosts: engine.handBackHosts(module.moduleID))' 'hosts: ["*"])'
plant "a cover downloaded with no limit" Backroom/Backend/Artwork/OtherCovers.swift 'limit: ArtworkLimits.stillBytes)' 'limit: .max)'
plant "a cover fetched by its own session" Backroom/Backend/Artwork/OtherCovers.swift 'return await ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes)' 'return try? await URLSession.shared.data(for: request).0'
plant "a picked cover saved around the checks" Backroom/Views/Album/LocalAlbumView.swift 'saveCover(into: currentAlbum) { await OtherCovers.download(choice.url) }' 'Task { _ = await OtherCovers.download(choice.url) }'
plant "Other Covers with no module" Backroom/Views/Album/LocalAlbumView.swift 'onOtherCovers: ModuleRegistry.shared.findsCovers ?' 'onOtherCovers: true ?'
exit $fail
