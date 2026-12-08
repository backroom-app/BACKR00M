#!/bin/zsh
cd "${0:A:h}/../.."
grep -q 'UIHostingController(rootView: AddToPlaylistSheet' Backroom/Views/MCUIHost/BackroomAccessories.swift && { print "Add to Playlist from the MCUI player is a bare hosting controller (opens full screen); present it through BackroomSheetHost so AddToPlaylistSheet's .sheetHeights([.medium, .large]) applies"; exit 1 }
grep -q 'struct BackroomSheetHost' Backroom/Views/MCUIHost/BackroomAccessories.swift || { print "BackroomSheetHost missing"; exit 1 }
grep -q 'BackroomSheetHost(' Backroom/Views/MCUIHost/BackroomAccessories.swift || { print "BackroomSheetHost unused"; exit 1 }
grep -q '\.sheet(isPresented' Backroom/Views/MCUIHost/BackroomAccessories.swift || { print "BackroomSheetHost must present a SwiftUI .sheet"; exit 1 }
grep -q '\.sheetHeights(\[\.medium, \.large\])' Backroom/Views/Library/PlaylistsView.swift || { print "AddToPlaylistSheet lost its sheetHeights"; exit 1 }
print "mcui-add-to-playlist-sheet: ok"
