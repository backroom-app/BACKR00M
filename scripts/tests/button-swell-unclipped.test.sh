#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
section=$(awk '/^struct ListActionSection/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumActionRow.swift)
[[ $section == *'.background(RowUnclip())'* ]] || { print "Buttons in ListActionSection fill their list cell, which cuts off the glass swell on press (owner, Dec 12): the row lets it show (.background(RowUnclip()))"; fail=1 }
unclip=$(grep -rh -A30 '^struct RowUnclip' Backroom/Views 2>/dev/null)
[[ $unclip == *'clipsToBounds = false'* && $unclip == *UICollectionViewCell* ]] || { print "RowUnclip turns off clipping from its view up to the list cell"; fail=1 }
exit $fail
