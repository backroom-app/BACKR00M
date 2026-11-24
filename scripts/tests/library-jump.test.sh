#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZLibraryJumpProbe.swift
print -r -- 'func probe(t: MediaItem) async { _ = await TrackDestination.album(for: t) }' > "$f"
scripts/library-jump-one-path.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "library-jump guard missed a Go to Album outside LibraryJump"; exit 1 }
print -r -- 'func probe2(k: String) -> Bool { MediaLibrary.shared.albums.contains { $0.id == "album.\\(key)" } }' > "$f"
scripts/library-jump-one-path.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "library-jump guard missed a hand-made album lookup"; exit 1 }
scripts/library-jump-one-path.sh || exit 1
print "library-jump: ok"
