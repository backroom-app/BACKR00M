#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
core=$(cat $app/Core/Shared/HandIconSize.swift 2>/dev/null)
[[ $core == *'static let plainFrom: CGFloat = min(Design.NowPlaying.transportSkipFont, Design.NowPlaying.transportPlayFont, Design.NowPlaying.transportPauseFont)'* && $core == *'size < plainFrom'* ]] \
  || { print -r -- "FAIL icons drawn at or above Now Playing's smallest transport size are plain SF Symbols, decided in one place (HandIconSize.drawsHand, Core) (owner, Dec 14: no scribbly icons big)"; fail=1 }
hand=$(cat $app/Views/Shared/HandIcons.swift)
[[ $hand == *'guard HandIconSize.drawsHand(at: size) else { return nil }'* ]] || { print -r -- "FAIL HandIcons.asset(_:drawnAt:) gives no hand-drawn asset at or above the threshold"; fail=1 }
[[ $hand == *'if let size, !HandIconSize.drawsHand(at: size) { return nil }'* && $hand == *'HandIcons.drawn(name, UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight), color: color, drawnAt: pointSize)'* ]] \
  || { print -r -- "FAIL the drawn (UIImage) path follows the same threshold"; fail=1 }
grep -q 'func bigIconsArePlain' Tests/BackroomCoreTests/HandIconSizeTests.swift 2>/dev/null || { print -r -- "FAIL HandIconSize has no test"; fail=1 }
exit $fail
