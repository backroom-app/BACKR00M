#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/App/Views" "$tmpdir/App/Core/Search"
guard() { AMR_GUARD_ROOT=$tmpdir "$here/../description-one-path.sh" App >/dev/null }
print -r -- 'let a = "https://en.wikipedia.org/wiki/x"' > "$tmpdir/App/Core/Search/DescriptionSource.swift"
print -r -- 'Text(bio)' > "$tmpdir/App/Views/A.swift"
guard || { print "FAIL: the one source flagged"; exit 1 }
print -r -- 'let u = "https://en.wikipedia.org/api/rest_v1/page/summary/x"' > "$tmpdir/App/Views/A.swift"
guard && { print "FAIL: own Wikipedia fetch not caught"; exit 1 }
"$here/../description-one-path.sh" || { print "FAIL: the app fetches Wikipedia text its own way"; exit 1 }
print "description-one-path: ok"
