#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
section=$(awk '/^struct ListActionSection/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumActionRow.swift)
[[ $section == *'.background(RowUnclip())'* ]] || { print "Buttons in ListActionSection fill their list cell, which cuts off the glass swell on press (owner, Dec 12): the row lets it show (.background(RowUnclip()))"; fail=1 }
unclip=$(awk '/^struct RowUnclip/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumActionRow.swift)
[[ $unclip == *'release.release(up:'* && $unclip == *'clipsToBounds = false'* && $unclip == *UICollectionViewCell* ]] || { print "RowUnclip turns off clipping only where ClipRelease says, from its view up to the list cell"; fail=1 }
[[ $unclip == *'release.restore()'* && $unclip == *'dismantleUIView'* && $unclip == *'putBack()'* ]] || { print "RowUnclip puts the clipping back when the row leaves (review P4: a reused cell kept square corners)"; fail=1 }
exit $fail
