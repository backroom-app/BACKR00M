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
    if (w == "" || (c != ")" && c != "," && after !~ /^as[ \t]/)) return ""
    return w
  }
  function loose(seg) {
    gsub(/try\?|as\?|\?\./, "", seg)
    return (seg ~ /\|\||==|!=|[?{};]/ || seg ~ /(^|[^A-Za-z0-9_])case([^A-Za-z0-9_]|$)/)
  }
  function negated(seg) {
    return (seg ~ /![ \t(]*$/ || index(seg, "!AddressCheck.isFile(") > 0 || index(seg, "!(") > 0)
  }
  function word(s, w,   i, b, a) {
    while ((i = index(s, w)) > 0) {
      b = substr(s, i - 1, 1)
      a = substr(s, i + length(w), 1)
      if ((i == 1 || b !~ /[A-Za-z0-9_.]/) && a !~ /[A-Za-z0-9_]/) return 1
      s = substr(s, i + length(w))
    }
    return 0
  }
  function rebinds(seg, v,   names) {
    while (match(seg, /(^|[^A-Za-z0-9_])(let|var)[ \t]/)) {
      seg = substr(seg, RSTART + RLENGTH)
      names = seg
      sub(/=.*$/, "", names)
      if (word(names, v)) return 1
    }
    return 0
  }
  function hashes(k,   s) {
    s = ""
    while (k-- > 0) s = s "#"
    return s
  }
  function code(s,   out, i, n, c, d, j, h) {
    out = ""; n = length(s); d = 0; i = 1
    while (i <= n) {
      c = substr(s, i, 1)
      if (blk > 0) {
        if (c == "/" && substr(s, i + 1, 1) == "*") { blk++; i += 2 }
        else if (c == "*" && substr(s, i + 1, 1) == "/") { blk--; i += 2; out = out " " }
        else i++
        continue
      }
      if ((d == 0 && ml) || (d > 0 && kind[d] == "s")) {
        h = (d == 0) ? mlh : hash[d]
        if (c == "\\" && substr(s, i + 1, h) == hashes(h)) {
          j = i + 1 + h
          out = out substr(s, i, j - i + 1)
          if (substr(s, j, 1) == "(") { d++; kind[d] = "p"; depth[d] = 1 }
          i = j + 1
          continue
        }
        if (d == 0 && substr(s, i, 3 + h) == "\"\"\"" hashes(h)) { ml = 0; out = out substr(s, i, 3 + h); i += 3 + h; continue }
        if (d > 0 && substr(s, i, 1 + h) == "\"" hashes(h)) { out = out substr(s, i, 1 + h); i += 1 + h; d--; continue }
        out = out c; i++
        continue
      }
      if (c == "/" && substr(s, i + 1, 1) == "/") break
      if (c == "/" && substr(s, i + 1, 1) == "*") { blk = 1; i += 2; out = out " "; continue }
      if (c == "#" || c == "\"") {
        j = i
        while (substr(s, j, 1) == "#") j++
        if (substr(s, j, 1) == "\"") {
          h = j - i
          if (d == 0 && substr(s, j, 3) == "\"\"\"") { ml = 1; mlh = h; out = out substr(s, i, h + 3); i = j + 3; continue }
          d++; kind[d] = "s"; hash[d] = h
          out = out substr(s, i, h + 1); i = j + 1
          continue
        }
      }
      if (d > 0 && c == "(") depth[d]++
      if (d > 0 && c == ")") { depth[d]--; if (depth[d] == 0) d-- }
      out = out c; i++
    }
    return out
  }
  function checked(head, v, prev,   call, t, p, i, e) {
    call = "AddressCheck.isFile(" v ", inside:"
    t = head; sub(/^[ \t]+/, "", t)
    i = index(t, call)
    if (i > 0) {
      if (t !~ /^(if|guard)[ \t]/) return 0
      return !(negated(substr(t, 1, i - 1)) || loose(substr(t, 1, i - 1)) || loose(substr(t, i)) || rebinds(substr(t, i), v))
    }
    p = prev; sub(/^[ \t]+/, "", p); sub(/[ \t]+$/, "", p)
    i = index(p, call)
    if (i == 0 || negated(p)) return 0
    if (p ~ /^guard[ \t]/) {
      e = index(p, " else {")
      if (e < i || p !~ /\}$/) return 0
      return !(loose(substr(p, 7, i - 7)) || loose(substr(p, i, e - i)) || rebinds(t, v))
    }
    if (p ~ /,$/ && t ~ /^(let|var)[ \t]/) return !(loose(p) || loose(t) || rebinds(substr(p, i), v) || rebinds(t, v))
    return 0
  }
  function unguarded(head, rest, prev,   v, t) {
    t = $0
    sub(/^[ \t]+/, "", t); sub(/[ \t]+$/, "", t)
    if (store && t == "try? Data(contentsOf: diskURL(for: url))" && prev ~ /static func diskData\(for url: URL\) -> Data\? \{[ \t]*$/) return 0
    v = arg(rest)
    return (v == "" || !checked(head, v, prev))
  }
  {
    file = $0
    whole = (file ~ /\/Backend\/Artwork\// || file ~ /\/Backend\/Store\/ImageStore\.swift$/)
    shared = (file ~ /\/Backend\/Artwork\/ArtworkDownload\.swift$/)
    store = (file ~ /\/Backend\/Store\/ImageStore\.swift$/)
    before = ""; logo = 0; n = 0; open = 0; blk = 0; ml = 0; mlh = 0
    while ((getline line < file) > 0) {
      n++
      $0 = line
      src = code(line)
      if (!whole) {
        t = line; sub(/[ \t]+$/, "", t)
        if (!logo && line ~ /^([^\/"]*[^A-Za-z0-9_\/"])?(enum|extension)[ \t]+ArtistLogo([^A-Za-z0-9_]|$)/) {
          logo = 1; ind = line; sub(/[^ \t].*$/, "", ind)
          one = (t ~ /\{/ && t ~ /\}$/)
        } else if (logo && t == ind "}") {
          logo = 0; before = line; open = 0; continue
        }
        if (!logo) { before = line; open = 0; continue }
      }
      if (!shared) {
        t = src; r = line
        gsub(/(^|[^A-Za-z0-9_.])ArtworkDownload\.(data|outcome)\(/, " ", t)
        gsub(/(^|[^A-Za-z0-9_.])ArtworkDownload\.(data|outcome)\(/, " ", r)
        same = (t ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*(for|from|with)[ \t]*:/ || r ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*(for|from|with)[ \t]*:/)
        task = (t ~ /(data|download|upload|stream|webSocket)Task[ \t]*\(/ || r ~ /(data|download|upload|stream|webSocket)Task[ \t]*\(/)
        ends = (t ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*$/)
        if (line ~ /URLSession/ || same || task || ends || (open && line ~ /^[ \t]*(for|from|with)[ \t]*:/))
          print "fetch " file ":" n ": " line
        if (ends || r ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*$/) open = 1
        else if (t !~ /^[ \t]*$/) open = 0
      }
      rest = line; head = ""
      while (match(rest, /contentsOf[ \t]*:/)) {
        head = head substr(rest, 1, RSTART - 1)
        cut = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        opener = head
        if (opener ~ /^[ \t]*$/) opener = before
        if (opener !~ /(write|append|insert|appending)\([ \t]*$/ && unguarded(head, rest, before))
          print "read " file ":" n ": " line
        head = head cut
      }
      rest = line; head = ""
      while (match(rest, /CGImageSourceCreateWithURL[ \t]*\(/)) {
        head = head substr(rest, 1, RSTART - 1)
        cut = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        t = rest; sub(/^[ \t]+/, "", t)
        if (index(t, "URL(fileURLWithPath:") != 1 && unguarded(head, rest, before))
          print "image " file ":" n ": " line
        head = head cut
      }
      if (logo && one) logo = 0
      before = line
    }
    close(file)
  }
')
fetches=$(echo "$found" | sed -n 's/^fetch //p')
if [ -n "$fetches" ]; then
  echo "Artwork, cover and artist logo downloads go through ArtworkDownload (2xx only, stops at the byte limit); no other line in Backend/Artwork, ImageStore or ArtistLogo code may name URLSession or call a session, even with the label on the next line (iTunes lookups go through ITunesProvider.results):"
  echo "$fetches"
  fail=1
fi
reads=$(echo "$found" | sed -n 's/^read //p')
if [ -n "$reads" ]; then
  echo "Backend/Artwork, ImageStore and ArtistLogo code read a file (contentsOf:) only after AddressCheck.isFile(<the same variable>, inside: ...) in the same if/guard condition list, or on the line after a one-line guard with that check; never negated, with no ||, ==, !=, case, ?, { or ; around it and no let or var giving the variable a new value before the read (ImageStore's own disk-cache read in diskData is the one exception):"
  echo "$reads"
  fail=1
fi
images=$(echo "$found" | sed -n 's/^image //p')
if [ -n "$images" ]; then
  echo "Backend/Artwork, ImageStore and ArtistLogo code open an image source (CGImageSourceCreateWithURL) only from URL(fileURLWithPath:) or after the same AddressCheck.isFile check as a file read:"
  echo "$images"
  fail=1
fi
decodes=$(grep -nE 'CGImageSourceCreateImageAtIndex\(|UIImage\(contentsOfFile:|UIImage\(data:|CIImage\(contentsOf:|CIImage\(data:' "$root"/Backend/Artwork/Lyric*.swift)
if [ -n "$decodes" ]; then
  echo "Lock-screen lyric covers decode only through ImageStore.decodeLockScreen / decodeLockScreenFile (never at full size):"
  echo "$decodes"
  fail=1
fi
exit $fail
