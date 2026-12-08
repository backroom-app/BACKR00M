#!/bin/zsh
cd "${0:A:h}/../.."
grep -q 'UIHostingController(rootView: AddToPlaylistSheet' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift && { print "Add to Playlist from the MCUI player is a bare hosting controller (opens full screen); present it through Backd00rSheetHost so AddToPlaylistSheet's .sheetHeights([.medium, .large]) applies"; exit 1 }
grep -q 'struct Backd00rSheetHost' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift || { print "Backd00rSheetHost missing"; exit 1 }
grep -q 'Backd00rSheetHost(' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift || { print "Backd00rSheetHost unused"; exit 1 }
grep -q '\.sheet(isPresented' AppleMusicReplica/Views/MCUIHost/BackroomAccessories.swift || { print "Backd00rSheetHost must present a SwiftUI .sheet"; exit 1 }
grep -q '\.sheetHeights(\[\.medium, \.large\])' AppleMusicReplica/Views/Library/PlaylistsView.swift || { print "AddToPlaylistSheet lost its sheetHeights"; exit 1 }
print "mcui-add-to-playlist-sheet: ok"
