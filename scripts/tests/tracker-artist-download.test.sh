#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
f=$app/Views/Trackers/ArtistCatalogView.swift
fail=0
grep -q 'TopBarMenu(systemName: "ellipsis"' $f && { print "the tracker artist page still has a ••• menu (owner, Dec 11: it becomes a download button)"; fail=1 }
grep -q 'TopBarButton(systemName: "arrow.down", label: "Download"' $f || { print "the tracker artist page has no top-bar download button"; fail=1 }
sed -n '/private func downloadArtist/,/^    }/p' $f | grep -q 'AlbumDownloads.download(' || { print "the top-bar download doesn't go through the downloads door (AlbumDownloads.download)"; fail=1 }
grep -q '\.refreshable' $f || { print "Refresh left with the ••• menu and has no new home (pull down to refresh)"; fail=1 }
exit $fail
