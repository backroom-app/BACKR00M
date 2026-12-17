#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/library-jump-one-path.sh ZZLibraryJumpProbe.swift 'func probe(t: MediaItem) async { _ = await TrackDestination.album(for: t) }'
[[ $code -ne 0 ]] || { print "library-jump guard missed a Go to Album outside LibraryJump"; exit 1 }
probe_run scripts/library-jump-one-path.sh ZZLibraryJumpProbe.swift 'func probe2(k: String) -> Bool { MediaLibrary.shared.albums.contains { $0.id == "album.\(key)" } }'
[[ $code -ne 0 ]] || { print "library-jump guard missed a hand-made album lookup"; exit 1 }
probe_run scripts/library-jump-one-path.sh ZZLibraryJumpProbe.swift 'func probe3(t: MediaItem) { Task { LibraryJump.shared.open(await TrackDestination.lookUpAlbum(for: t)) } }'
[[ $code -ne 0 ]] || { print "FAIL: library-jump guard missed a Go to Album that waits for the lookup before opening"; exit 1 }
scripts/library-jump-one-path.sh || exit 1
jump=$probe_root/Backroom/Views/Library/LibraryJump.swift
grep -vF 'MCUISession.shared.setOpen(false)' $jump > $jump.cut && mv $jump.cut $jump
AMR_GUARD_ROOT=$probe_root scripts/library-jump-one-path.sh >/dev/null
[[ $? -ne 0 ]] || { print "library-jump guard missed a jump that leaves the MCUI Now Playing open"; exit 1 }
print "library-jump: ok"
