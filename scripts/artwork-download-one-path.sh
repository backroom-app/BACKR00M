#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
fail=0
for file in Backend/Artwork/ArtworkDownload.swift Backend/Store/ImageStore.swift \
  Backend/Artwork/LyricVideoStore.swift Backend/Artwork/LyricVideoRenderer.swift; do
  if [ ! -f "$root/$file" ]; then
    echo "artwork-download-one-path: $file is missing; point this check at where it moved."
    fail=1
  fi
done
named='^([^/"]*[^A-Za-z0-9_/"])?(enum|extension)[[:space:]]+ArtistLogo([^A-Za-z0-9_]|$)'
if ! grep -rqE --include='*.swift' "$(echo "$named" | sed 's/(enum|extension)/enum/')" "$root"; then
  echo "artwork-download-one-path: enum ArtistLogo is not declared under $root; point this check at where it moved."
  fail=1
fi
[ $fail -eq 0 ] || exit 1
guarded=$(find "$root/Backend/Artwork" -name '*.swift'; echo "$root/Backend/Store/ImageStore.swift"
  grep -rlE --include='*.swift' "$named" "$root" | grep -v '/Backend/Artwork/' | grep -v '/Backend/Store/ImageStore\.swift$')
found=$(echo "$guarded" | awk '
  function arg(s,   i, c, w, after) {
    sub(/^[ \t]+/, "", s)
    w = ""
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (c ~ /[A-Za-z0-9_.]/) w = w c
      else break
    }
    after = substr(s, i)
    sub(/^[ \t]+/, "", after)
    c = substr(after, 1, 1)
    if (w == "" || (c != ")" && c != ",")) return ""
    return w
  }
  function unguarded(head, rest, prev,   v, ctx, t) {
    t = $0
    sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t)
    if (store && t == "try? Data(contentsOf: diskURL(for: url))" && prev ~ /static func diskData\(for url: URL\) -> Data\? \{[ \t]*$/) return 0
    v = arg(rest)
    if (v == "") return 1
    ctx = (index(head, "AddressCheck.isFile(") > 0) ? head : prev " " head
    if (index(ctx, "AddressCheck.isFile(" v ", inside:") == 0) return 1
    if (index(ctx, "!AddressCheck.isFile(") > 0 || index(ctx, "!(AddressCheck.isFile(") > 0) return 1
    if (ctx ~ /\|\||== false|!= true/) return 1
    return 0
  }
  {
    file = $0
    whole = (file ~ /\/Backend\/Artwork\// || file ~ /\/Backend\/Store\/ImageStore\.swift$/)
    shared = (file ~ /\/Backend\/Artwork\/ArtworkDownload\.swift$/)
    store = (file ~ /\/Backend\/Store\/ImageStore\.swift$/)
    before = ""; logo = 0; n = 0
    while ((getline line < file) > 0) {
      n++
      $0 = line
      if (!whole) {
        t = line; sub(/[ \t]+$/, "", t)
        if (!logo && line ~ /^([^\/"]*[^A-Za-z0-9_\/"])?(enum|extension)[ \t]+ArtistLogo([^A-Za-z0-9_]|$)/) {
          logo = 1; ind = line; sub(/[^ \t].*$/, "", ind)
          one = (t ~ /\{/ && t ~ /\}$/)
        } else if (logo && t == ind "}") {
          logo = 0; before = line; continue
        }
        if (!logo) { before = line; continue }
      }
      if (!shared) {
        t = line
        gsub(/ArtworkDownload\.(data|outcome)\(/, "", t)
        if (line ~ /URLSession/ || t ~ /\.(data|bytes|download|upload)\((for|from|with):/ || t ~ /(data|download|upload|stream|webSocket)Task\(/)
          print "fetch " file ":" n ": " line
      }
      rest = line; head = ""
      while ((i = index(rest, "contentsOf:")) > 0) {
        head = head substr(rest, 1, i - 1)
        rest = substr(rest, i + 11)
        opener = head
        if (opener ~ /^[ \t]*$/) opener = before
        if (opener !~ /(write|append|insert|appending)\([ \t]*$/ && unguarded(head, rest, before))
          print "read " file ":" n ": " line
        head = head "contentsOf:"
      }
      if (logo && one) logo = 0
      before = line
    }
    close(file)
  }
')
fetches=$(echo "$found" | sed -n 's/^fetch //p')
if [ -n "$fetches" ]; then
  echo "Artwork, cover and artist logo downloads go through ArtworkDownload (2xx only, stops at the byte limit); no other line in Backend/Artwork, ImageStore or ArtistLogo code may name URLSession or call a session (iTunes lookups go through ITunesProvider.results):"
  echo "$fetches"
  fail=1
fi
reads=$(echo "$found" | sed -n 's/^read //p')
if [ -n "$reads" ]; then
  echo "Backend/Artwork, ImageStore and ArtistLogo code read a file only right after AddressCheck.isFile(<the same variable>, inside: ...) on the same line before the read or on the line before, not negated, with no || way around it (ImageStore's own disk-cache read in diskData is the one exception):"
  echo "$reads"
  fail=1
fi
decodes=$(grep -nE 'CGImageSourceCreateImageAtIndex\(|UIImage\(contentsOfFile:|UIImage\(data:|CIImage\(contentsOf:|CIImage\(data:' "$root"/Backend/Artwork/Lyric*.swift)
if [ -n "$decodes" ]; then
  echo "Lock-screen lyric covers decode only through ImageStore.decodeLockScreen / decodeLockScreenFile (never at full size):"
  echo "$decodes"
  fail=1
fi
exit $fail
