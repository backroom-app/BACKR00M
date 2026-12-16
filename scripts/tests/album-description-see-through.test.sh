#!/bin/zsh
cd "${0:A:h}/../.."
block=$(sed -n '/^struct AlbumDescription/,/^}/p' Backroom/Views/Album/AlbumDetailPieces.swift)
[[ -n $block ]] || { print "AlbumDescription is gone"; exit 1 }
print -r -- "$block" | sed -n '/private func copy(/,/^    }/p' | grep -q "seeThrough(" && { print "the album description takes the album color inside its fade mask and button, which flattens it: it is not see-through"; exit 1 }
print -r -- "$block" | sed -n '/var body: some View {/,/^    }/p' | grep -q "\.seeThrough(Palette.rowDots)" || { print "the album description is not see-through: the whole block needs .seeThrough(color) outside its mask and button"; exit 1 }
exit 0
