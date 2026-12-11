#!/bin/zsh
cd "${0:A:h}/../.."
view=$(sed -n '/^struct LocalArtistCatalogView/,/^}/p' Backroom/Views/Library/LocalArtistCatalogView.swift)
[[ -n $view ]] || { print "LocalArtistCatalogView not found (moved? update this test)"; exit 1 }
fail=0
bar=$(print -r -- "$view" | sed -n '/\.toolbar {/,/^        }$/p')
print -r -- "$bar" | grep -q 'TopBarMenu(systemName: "ellipsis"' && { print "the artist See All top bar shows ••• (owner, Dec 11: it shows Edit)"; fail=1 }
print -r -- "$bar" | grep -q 'Button("Edit") { editingSections = true }' || { print "the artist See All top bar has no Edit button opening Edit Sections"; fail=1 }
chips=$(sed -n '/^struct ArtistTabBar/,/^}/p' Backroom/Views/Library/LocalArtistCatalogView.swift)
print -r -- "$view$chips" | grep -q 'Delete Group' || { print "custom groups lost their Delete Group"; fail=1 }
exit $fail
