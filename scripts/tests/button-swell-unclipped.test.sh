#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
section=$(awk '/^struct ListActionSection/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumActionRow.swift)
[[ $section == *'.background(RowUnclip())'* ]] || { print "Buttons in ListActionSection fill their list cell, which cuts off the glass swell on press (owner, Dec 12): the row lets it show (.background(RowUnclip()))"; fail=1 }
unclip=$(awk '/^struct RowUnclip/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumActionRow.swift)
[[ $unclip == *'ClipHold<UIView>(clips: \.clipsToBounds, parent: { $0.superview },'* && $unclip == *'isCell: { $0 is UICollectionViewCell || $0 is UITableViewCell })'* && $unclip == *'hold.unclip(from: superview)'* ]] || { print "RowUnclip turns off clipping only where ClipHold says, from its view up to the list cell"; fail=1 }
[[ $unclip == *'hold.putBack()'* && $unclip == *'dismantleUIView'* && $unclip == *'uiView.putBack()'* ]] || { print "RowUnclip puts the clipping back when the row leaves (review P4: a reused cell kept square corners)"; fail=1 }
[[ $unclip != *'clipsToBounds ='* && $unclip != *'ClipRelease'* ]] || { print "RowUnclip writes no clipping itself: ClipHold turns it off and back on from one key path (review c, tests-4)"; fail=1 }
moved=$(print -r -- "$unclip" | awk 'index($0, "        override func didMoveToWindow() {") == 1 { on = 1 } on { print } on && /^        }$/ { exit }')
[[ $moved == '        override func didMoveToWindow() {
            super.didMoveToWindow()
            report(hold.moved(inWindow: window != nil, from: superview))
        }' ]] || { print "RowUnclip hands every window change to ClipHold.moved, which puts the clipping back and unclips again only in a window (review M7: without it a reused cell kept square corners)"; fail=1 }
exit $fail
