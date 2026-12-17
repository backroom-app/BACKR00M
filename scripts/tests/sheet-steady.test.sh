#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail() { print -r -- "FAIL $1"; exit 1 }
toast=$app/Views/Shared/Toast.swift
rule=$app/Core/Shared/ToastTop.swift
heights=$app/Views/Shared/SheetHeights.swift
fit=$app/Core/Shared/SheetFit.swift
content=$app/App/ContentView.swift
cover=$app/Views/Shared/BarCover.swift

grep -q 'sheetOnTop: Bool' $rule || fail "ToastTop.y does not know a sheet is on top, so a toast over a sheet drops to the sheet's own top bar (owner, Dec 16: toasts fall down to the new toolbar)"
awk '/static func y\(/,/^    }/' $rule | grep -q 'if sheetOnTop { return safeTop }' || fail "over a sheet that is not full screen the toast does not stay at the top of the screen"
grep -q 'sheetOnTop: ' $toast || fail "ToastPlacement does not tell ToastTop whether a sheet is on top"
grep -q 'modalPresentationStyle' $toast || fail "ToastPlacement cannot tell a sheet from a full-screen cover (modalPresentationStyle not read)"

grep -q 'static func opening(remembered:' $fit || fail "SheetFit has no rule for opening a sheet at the height it settled on last time"
grep -q 'SheetFit.opening(remembered:' $heights || fail "fitted sheets do not open at their remembered height, so they jump from half while they measure (owner, Dec 16)"
grep -q '#fileID' $heights || fail "a fitted sheet's remembered height is not kept per place it is opened from"

get=$(awk '/isBarPresented: Binding\(/,/set:/' $content)
[[ -n $get ]] || fail "ContentView has no isBarPresented binding"
print -r -- "$get" | grep -qE 'BarCover|barsCovered' && fail "the music bar is taken down while a sheet is up, so Now Playing drops and comes back when the sheet closes (owner, Dec 16)"
grep -q 'setTabBarHidden' $cover && fail "BarCover hides the tab bar under a sheet, which moves the music bar docked to it"
grep -q 'popupBar' $cover || fail "BarCover does not fade the music bar under a sheet"
grep -q 'sizeThatFits' <(awk '/enum FittedSheet/,/^}/' $heights) || fail "FittedSheet presents before it knows its content's height, so its first frame is not its final height"
grep -q 'mutating func refit' $fit && awk '/struct Fitter/,/^    }$/' $fit | grep -q 'shownBefore' || fail "SheetFit.Fitter does not stop a sheet that keeps switching between two heights (owner, Dec 16: no jitter or loop between sizes)"
grep -q 'sheetHeights' $heights || fail "fitted sheets do not keep their settled heights across launches, so every first open after a launch jumps"
grep -q 'FileDefaults.shared' $heights || fail "remembered sheet heights are not saved through FileDefaults"

stack=$app/Core/Shared/BottomStack.swift
accessory=$app/Views/Shared/BarAccessory.swift
awk '/static func settled\(/,/^    }/' $stack | grep -q 'guard let live else { return false }' || fail "an accessory stops waiting while the bar's place is still unknown after Now Playing closes, falls back to its default spot and overlaps the music bar (owner, Dec 16)"
grep -q 'MiniBarFrame.shared.refresh()' $accessory || fail "an accessory does not ask for the bar's place again once Now Playing or a sheet closes, so it keeps its old height (owner, Dec 16)"
grep -q 'func refresh()' $app/Views/Onboarding/Tips.swift || fail "MiniBarFrame has no refresh()"
print "sheet-steady: ok"
