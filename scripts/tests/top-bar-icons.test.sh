#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 top-bar-icons.py tests/top-bar-icons/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 top-bar-icons.py tests/top-bar-icons/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for f in Close.swift Blank.swift Check.swift Missing.swift; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
[[ $out != *'"plus" has no'* ]] || { print -r -- "a symbol with a hand-drawn copy was flagged:"; print -r -- "$out"; fail=1 }
chrome=../Backroom/Views/Shared/ToolbarChrome.swift
checkmark=$(awk '/^struct TopBarCheckmark/ {on=1} on {print} on && /^}/ {exit}' $chrome)
[[ $checkmark == *'role: .confirm'* ]] || { print -r -- "TopBarCheckmark (ToolbarChrome.swift) is the system confirm checkmark, the glass one Settings' Edit button shows"; fail=1 }
icons=../Backroom/Views/Shared/HandIcons.swift
bar=$(awk '/init\(barIcon name: String\)/ {on=1} on {print} on && /^    }/ {exit}' $icons)
[[ $bar == *'self.init(systemName: name)'* ]] || { print -r -- "Image(barIcon:) must fall back to Apple's symbol, so a top-bar button is never blank"; fail=1 }
tmpdir=$(mktemp -d)
mkdir -p $tmpdir/bad $tmpdir/good
cat > $tmpdir/bad/BarHosted.swift <<'SWIFT'
import SwiftUI

struct BarTransport: ToolbarContent {
    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .popupBar) {
            TransportButtons()
        }
    }
}

private struct TransportButtons: View {
    var body: some View {
        HStack {
            Button {} label: { Image(icon: "play.fill") }
            ForwardButton()
        }
    }
}

private struct ForwardButton: View {
    var body: some View {
        Button {} label: { Image(icon: "forward.fill") }
    }
}
SWIFT
cat > $tmpdir/good/BarHosted.swift <<'SWIFT'
import SwiftUI

struct BarTransport: ToolbarContent {
    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .popupBar) {
            TransportButtons()
        }
        ToolbarItem(placement: .topBarTrailing) {
            TopBarMenu(systemName: "ellipsis") { MoreItems() }
        }
    }
}

private struct TransportButtons: View {
    var body: some View {
        Button {} label: { Image(barIcon: "play.fill") }
    }
}

private struct MoreItems: View {
    var body: some View {
        Button("Share", icon: "square.and.arrow.up") {}
    }
}
SWIFT
out=$(python3 top-bar-icons.py $tmpdir/bad 2>&1)
[[ $out == *'Image(icon: "play.fill")'* && $out == *'Image(icon: "forward.fill")'* ]] || { print -r -- "a hand-drawn image in a view a bar hosts (the music bar's buttons, owner Dec 12; review K2) is not caught:"; print -r -- "$out"; fail=1 }
out=$(python3 top-bar-icons.py $tmpdir/good 2>&1) || { print -r -- "a bar-hosted view drawn with Image(barIcon:), or menu items under a TopBarMenu, were flagged:"; print -r -- "$out"; fail=1 }
rm -rf $tmpdir
real=$(python3 top-bar-icons.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
