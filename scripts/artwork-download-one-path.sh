#!/bin/sh
root="${1:-$(dirname "$0")/../Backroom}"
fail=0
for file in Backend/Artwork/ArtworkDownload.swift Backend/Artwork/ImageStore.swift \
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
guarded=$(for dir in "$root/Backend/Artwork" "$root/Core/Artwork"; do [ -d "$dir" ] && find "$dir" -name '*.swift'; done
  grep -rlE --include='*.swift' "$named" "$root" | grep -vE '/(Backend|Core)/Artwork/')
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
    return (seg ~ /\|\||==|!=|~=|[?{};]/ || seg ~ /(^|[^A-Za-z0-9_])case([^A-Za-z0-9_]|$)/)
  }
  function trim(s) {
    sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s)
    return s
  }
  function last(s, w,   i, k) {
    k = 0
    while ((i = index(substr(s, k + 1), w)) > 0) k += i
    return k
  }
  function level(s, upto,   i, c, d) {
    d = 0
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (c == "(" || c == "[") d++
      else if (c == ")" || c == "]") { d--; if (upto && d == 0) return i }
    }
    return upto ? 0 : d
  }
  function alone(pre) {
    pre = trim(pre)
    if (pre == "") return 1
    if (index(pre, "\"") || index(pre, "/") || index(pre, "\\") || index(pre, "#")) return 0
    return (pre ~ /,$/ && level(pre, 0) == 0 && !loose(pre))
  }
  function folder(args, v) {
    args = trim(args)
    if (index(args, v) != 1) return 0
    return (substr(args, length(v) + 1) ~ /^[ \t]*,[ \t]*inside[ \t]*:[ \t]*[A-Za-z_][A-Za-z0-9_.]*(\(\))?$/)
  }
  function opened(s) {
    s = trim(s)
    return (s ~ /,$/ || s ~ /^(if|guard)$/)
  }
  function cond(s, v, after,   k, c, pre) {
    k = last(s, "AddressCheck.isFile(")
    if (k == 0) return 0
    c = level(substr(s, k + 19), 1)
    if (c == 0) return 0
    c += k + 18
    if (!folder(substr(s, k + 20, c - k - 20), v)) return 0
    pre = substr(s, 1, k - 1)
    if (pre ~ /^(if|guard)([ \t]|$)/) sub(/^(if|guard)[ \t]*/, "", pre)
    else if (!after) return 0
    return alone(pre) ? c : 0
  }
  function bound(s, bind) {
    s = trim(s)
    if (!bind && s ~ /^(if|guard)[ \t]+(let|var)[ \t]/) sub(/^(if|guard)[ \t]+/, "", s)
    if (s ~ /^(let|var)[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*=/) sub(/^(let|var)[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*=[ \t]*/, "", s)
    else if (bind) return 0
    else if (s ~ /^return([ \t]|$)/) sub(/^return[ \t]*/, "", s)
    sub(/^try[?!]?([ \t]+|$)/, "", s)
    sub(/^await([ \t]+|$)/, "", s)
    return s == ""
  }
  function hashes(k,   s) {
    s = ""
    while (k-- > 0) s = s "#"
    return s
  }
  function rxend(s, i, h) {
    while (i <= length(s)) {
      if (substr(s, i, 1) == "\\") { i += 2; continue }
      if (substr(s, i, 1 + h) == "/" hashes(h)) return i + 1 + h
      i++
    }
    return 0
  }
  function lead(s,   k) {
    while (1) {
      sub(/^[ \t]+/, "", s)
      if (substr(s, 1, 2) != "/*") return s
      k = index(substr(s, 3), "*/")
      if (k == 0) return s
      s = substr(s, k + 4)
    }
  }
  function bare(before, after,   t) {
    if (after == "" || after ~ /[ \t=]/) return 0
    t = before; sub(/[ \t]+$/, "", t)
    return (t == "" || t ~ /[(,=:\[{!&|?;]$/ || t ~ /(^|[^A-Za-z0-9_])(return|case|in)$/)
  }
  function code(s,   out, i, n, c, d, j, h) {
    out = ""; n = length(s); d = 0; i = 1
    if (rx) {
      i = rxend(s, 1, rxh)
      if (i == 0) return ""
      rx = 0; out = " "
    }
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
      if (c == "/" && bare(out, substr(s, i + 1, 1)) && (h = rxend(s, i + 1, 0)) > 0) { out = out " "; i = h; continue }
      if (c == "#" || c == "\"") {
        j = i
        while (substr(s, j, 1) == "#") j++
        if (j > i && substr(s, j, 1) == "/") {
          h = j - i
          if (substr(s, j + 1) ~ /^[ \t]*$/) { rx = 1; rxh = h; out = out " "; break }
          if ((h = rxend(s, j + 1, h)) > 0) { out = out " "; i = h; continue }
        }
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
  function checked(head, v, kind,   t, p, c, e, body) {
    t = trim(head)
    if (kind == "read") {
      if (t !~ /[A-Za-z_][A-Za-z0-9_.]*[ \t]*\($/) return 0
      sub(/[A-Za-z_][A-Za-z0-9_.]*[ \t]*\($/, "", t)
      t = trim(t)
    }
    if (index(t, "AddressCheck.isFile(") > 0) {
      c = cond(t, v, opened(beforeSrc))
      return (c > 0 && substr(t, c + 1) ~ /^[ \t]*,/ && bound(substr(t, c + 1 + index(substr(t, c + 1), ",")), 1))
    }
    p = trim(before)
    if (p ~ /^guard[ \t]/ && p ~ /\}$/ && match(p, /[ \t]else[ \t]*\{/)) {
      body = substr(p, RSTART + RLENGTH, length(p) - RSTART - RLENGTH)
      e = trim(substr(p, 1, RSTART - 1))
      c = cond(e, v, 0)
      return (c == length(e) && body !~ /[{};]/ && bound(t, 0))
    }
    if (p ~ /,$/) {
      e = trim(substr(p, 1, length(p) - 1))
      c = cond(e, v, opened(earlierSrc))
      return (c > 0 && c == length(e) && bound(t, 1))
    }
    return 0
  }
  function unguarded(head, rest, kind,   v, t) {
    t = trim($0)
    if (store && t == "try? Data(contentsOf: diskURL(for: url))" && before ~ /static func diskData\(for url: URL\) -> Data\? \{[ \t]*$/) return 0
    v = arg(rest)
    return (v == "" || !checked(head, v, kind))
  }
  function moved() {
    earlierSrc = beforeSrc; before = line; beforeSrc = src
  }
  {
    file = $0
    whole = (file ~ /\/(Backend|Core)\/Artwork\// || file ~ /\/Backend\/Artwork\/ImageStore\.swift$/)
    shared = (file ~ /\/Backend\/Artwork\/ArtworkDownload\.swift$/)
    store = (file ~ /\/Backend\/Artwork\/ImageStore\.swift$/)
    before = ""; beforeSrc = ""; earlierSrc = ""; logo = 0; n = 0; open = 0; avopen = 0; blk = 0; ml = 0; mlh = 0; rx = 0; rxh = 0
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
          logo = 0; moved(); open = 0; continue
        }
        if (!logo) { moved(); open = 0; continue }
      }
      if (!shared) {
        t = src; r = line
        gsub(/(^|[^A-Za-z0-9_.])ArtworkDownload\.(data|outcome)\(/, " ", t)
        gsub(/(^|[^A-Za-z0-9_.])ArtworkDownload\.(data|outcome)\(/, " ", r)
        same = (t ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*(for|from|with)[ \t]*:/ || r ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*(for|from|with)[ \t]*:/)
        task = (t ~ /(data|download|upload|stream|webSocket)Task(Publisher)?[ \t]*\(/ || r ~ /(data|download|upload|stream|webSocket)Task(Publisher)?[ \t]*\(/)
        ends = (t ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*((for|from|with)[ \t]*)?$/)
        label = (src ~ /^[ \t]*((for|from|with)[ \t]*)?:/ || lead(line) ~ /^((for|from|with)[ \t]*)?:/)
        if (line ~ /URLSession/ || same || task || ends || (open && label))
          print "fetch " file ":" n ": " line
        if (ends || r ~ /\.(data|bytes|download|upload)[ \t]*\([ \t]*((for|from|with)[ \t]*)?$/) open = 1
        else if (t !~ /^[ \t]*$/) open = 0
      }
      rest = line; head = ""
      while (match(rest, /contentsOf[ \t]*:/)) {
        head = head substr(rest, 1, RSTART - 1)
        cut = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        opener = head
        if (opener ~ /^[ \t]*$/) opener = before
        if (opener !~ /(write|append|insert|appending)\([ \t]*$/ && unguarded(head, rest, "read"))
          print "read " file ":" n ": " line
        head = head cut
      }
      rest = line; head = ""
      while (match(rest, /CGImageSourceCreateWithURL[ \t]*\(/)) {
        head = head substr(rest, 1, RSTART - 1)
        cut = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        t = rest; sub(/^[ \t]+/, "", t)
        if (index(t, "URL(fileURLWithPath:") != 1 && unguarded(head, rest, "image"))
          print "image " file ":" n ": " line
        head = head cut
      }
      if (avopen) {
        t = lead(src)
        if (t !~ /^[ \t]*$/) {
          avopen = 0
          if (t ~ /^url[ \t]*:/) {
            sub(/^url[ \t]*:[ \t]*/, "", t)
            if (index(t, "URL(fileURLWithPath:") != 1) print "media " file ":" n ": " line
          }
        }
      }
      if (src ~ /AV(URLAsset|FragmentedAsset|Asset|PlayerItem|QueuePlayer|Player)(\.init)?[ \t]*\([ \t]*$/) avopen = 1
      rest = line; head = ""
      while (match(rest, /AV(URLAsset|FragmentedAsset|Asset|PlayerItem|QueuePlayer|Player)(\.init)?[ \t]*\([ \t]*url[ \t]*:/)) {
        head = head substr(rest, 1, RSTART - 1)
        cut = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        t = rest; sub(/^[ \t]+/, "", t)
        if (index(t, "URL(fileURLWithPath:") != 1 && unguarded(head, rest, "image"))
          print "media " file ":" n ": " line
        head = head cut
      }
      if (logo && one) logo = 0
      moved()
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
  echo "Backend/Artwork, ImageStore and ArtistLogo code read a file (contentsOf:) only right after AddressCheck.isFile(<the same variable>, inside: <a name>): as the next condition of the same if/guard (let <name> = try? Data(contentsOf: <variable>)), or on the line after a one-line guard ending in that check (only return, let <name> = or the read itself on that line). The check is a condition of its own (nothing before it but if, guard or whole conditions ending in a comma; nothing after it but a comma or else) and nothing sits between it and the read (ImageStore's own disk-cache read in diskData is the one exception):"
  echo "$reads"
  fail=1
fi
images=$(echo "$found" | sed -n 's/^image //p')
if [ -n "$images" ]; then
  echo "Backend/Artwork, ImageStore and ArtistLogo code open an image source (CGImageSourceCreateWithURL) only from URL(fileURLWithPath:) or after the same AddressCheck.isFile check as a file read:"
  echo "$images"
  fail=1
fi
media=$(echo "$found" | sed -n 's/^media //p')
if [ -n "$media" ]; then
  echo "Backend/Artwork, ImageStore and ArtistLogo code open audio or video with AVFoundation (AVURLAsset, AVFragmentedAsset, AVAsset, AVPlayerItem, AVPlayer, AVQueuePlayer with url:) only from URL(fileURLWithPath:) or after the same AddressCheck.isFile check as a file read, with url: on the same line as the call (a call split before url: counts only with URL(fileURLWithPath:) right after it); AVFoundation would stream a web address past the byte limits:"
  echo "$media"
  fail=1
fi
decodes=$(grep -nE 'CGImageSourceCreateImageAtIndex\(|UIImage\(contentsOfFile:|UIImage\(data:|CIImage\(contentsOf:|CIImage\(data:' "$root"/Backend/Artwork/Lyric*.swift)
if [ -n "$decodes" ]; then
  echo "Lock-screen lyric covers decode only through ImageStore.decodeLockScreen / decodeLockScreenFile (never at full size):"
  echo "$decodes"
  fail=1
fi
exit $fail
