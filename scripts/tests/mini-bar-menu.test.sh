#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
custom=$(awk '/\.popupBarCustomizer \{/ { inside = 1 } inside { print } inside && /^        \}$/ { exit }' Backroom/App/ContentView.swift)
if ! print -r -- "$custom" | grep -q 'MiniBarMenu.install(on: bar)'; then
  print -r -- "FAIL: holding the music bar opens the ••• menu: ContentView's popupBarCustomizer installs MiniBarMenu on the bar"
  fail=1
fi
if ! grep -q 'MiniBarMenu(player: player)' Backroom/Views/MCUIHost/BackroomController.swift; then
  print -r -- "FAIL: Apple's mini player (BackroomController) holds the same MiniBarMenu"
  fail=1
fi
menu=$(awk '/final class MiniBarMenu/ { inside = 1 } inside { print } inside && /^}$/ { exit }' Backroom/Views/NowPlaying/PlaybackMenuContent.swift)
if ! print -r -- "$menu" | grep -q 'DotMenuButton.Coordinator('; then
  print -r -- "FAIL: MiniBarMenu (Views/NowPlaying/PlaybackMenuContent.swift) builds its rows with DotMenuButton.Coordinator, like the ••• button"
  fail=1
fi
if grep -rn 'class BackroomMiniPlayerMenu' Backroom --include='*.swift' | grep -q .; then
  print -r -- "FAIL: one music bar menu: BackroomMiniPlayerMenu is replaced by MiniBarMenu"
  fail=1
fi
[[ $fail -eq 0 ]] && print "mini-bar-menu: ok"
exit $fail
