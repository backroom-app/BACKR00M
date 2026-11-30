#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/App/Views/Shared"
guard() { AMR_GUARD_ROOT=$tmpdir "$here/../one-song-length.sh" App >/dev/null }
print -r -- 'String(format: "%d:%02d", total / 60, total % 60)' > "$tmpdir/App/Views/Shared/SongLength.swift"
print -r -- 'Text(SongLength.clock(seconds))' > "$tmpdir/App/Views/A.swift"
guard || { print "FAIL: shared song length flagged"; exit 1 }
print -r -- 'Text(String(format: "%d:%02d", Int(duration) / 60, Int(duration) % 60))' > "$tmpdir/App/Views/A.swift"
guard && { print "FAIL: own song length not caught"; exit 1 }
"$here/../one-song-length.sh" || { print "FAIL: the app still writes song lengths its own way"; exit 1 }
print "one-song-length: ok"
