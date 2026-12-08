#!/bin/zsh
cd "${0:A:h}/../.."
grep -q 'UIHostingController(rootView: AddToPlaylistSheet' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift && { print "Add to Playlist from the MCUI player is a bare hosting controller (opens full screen); present it through BackroomSheetHost so AddToPlaylistSheet's .sheetHeights([.medium, .large]) applies"; exit 1 }
grep -q 'struct BackroomSheetHost' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift || { print "BackroomSheetHost missing"; exit 1 }
grep -q 'BackroomSheetHost(' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift || { print "BackroomSheetHost unused"; exit 1 }
grep -q '\.sheet(isPresented' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift || { print "BackroomSheetHost must present a SwiftUI .sheet"; exit 1 }
grep -q '\.sheetHeights(\[\.medium, \.large\])' AppleMusicReplica/Views/Library/PlaylistsView.swift || { print "AddToPlaylistSheet lost its sheetHeights"; exit 1 }
print "mcui-add-to-playlist-sheet: ok"
