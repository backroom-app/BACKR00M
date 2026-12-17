#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
sheet=$app/Views/Library/PlaylistsView.swift
heights=$app/Views/Shared/SheetHeights.swift
social=$app/Views/Social/SocialView.swift
fail() { print -r -- "$1"; exit 1 }

hits=$(grep -rn 'AddToPlaylistSheet(' $app --include='*.swift' | grep -v "^$sheet:")
[[ -z $hits ]] || fail "Add to Playlist opens only through AddToPlaylist.present: a screen's own .sheet set from a menu action is cancelled by the menu closing, and a screen already showing a sheet can't show a second one, so the button does nothing:
$hits"

hits=$(grep -rn 'PendingPlaylistAdd' $app --include='*.swift')
[[ -z $hits ]] || fail "a screen keeps its own Add to Playlist sheet state again; call AddToPlaylist.present instead:
$hits"

grep -q 'enum AddToPlaylist {' $sheet || fail "AddToPlaylist (the one way to open the Add to Playlist sheet) is missing from PlaylistsView.swift"
grep -q 'HostedSheet.present(AddToPlaylistSheet(' $sheet || fail "AddToPlaylist.present must show AddToPlaylistSheet through HostedSheet"
grep -q '\.fittedSheetHeights()' $sheet || fail "AddToPlaylistSheet lost its half-height sheet (it opens at half and grows to full only when the list does not fit)"

grep -q 'enum HostedSheet {' $heights || fail "HostedSheet missing from SheetHeights.swift"
grep -A12 'enum HostedSheet {' $heights | grep -q 'TopController.shown' || fail "HostedSheet must present from the controller on top of everything (menus closing, Search, Now Playing, another sheet)"
grep -q '\.sheet(isPresented' $heights || fail "HostedSheet must show a SwiftUI .sheet, so the content's .sheetHeights applies (a bare hosting controller opens full screen)"

grep -q 'SocialSoon(title: "Add to Playlist")' $social && fail "Social's Add to Playlist opens a 'Coming in a later build' sheet instead of Add to Playlist"
grep -q 'AddToPlaylist.present' $social || fail "Social's Add to Playlist doesn't open the Add to Playlist sheet"

print "add-to-playlist-one-path: ok"
