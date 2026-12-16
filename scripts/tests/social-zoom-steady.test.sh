#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
host=$(awk '/^struct SocialPageHost: View/,/^}/' Backroom/Views/Social/SocialView.swift)
steady=$(awk '/func steadyBottom\(/,/^    }/' Backroom/Views/Shared/PushedPage.swift)
if ! print -r -- "$host" | grep -q '.steadyBottom(Design.Social.pageBottomRoom)' \
  || ! print -r -- "$steady" | grep -q 'contentMargins(.bottom, room, for: .scrollContent)' \
  || ! print -r -- "$steady" | grep -q 'ignoresSafeArea(.container, edges: .bottom)'; then
  print -r -- "FAIL Social pages (profiles opened with the zoom) lay out like the album page: a fixed bottom room under the bottom edge, never the bottom inset the music bar changes as it settles after the push, so the zoom lands once (owner, Dec 16: the profile expands, then adjusts to full screen)"
  fail=1
fi
grep -q 'static let pageBottomRoom: CGFloat = 160' Backroom/Core/Shared/Design.swift && grep -q 'static let listBottomRoom: CGFloat = 160' Backroom/Core/Shared/Design.swift \
  || { print -r -- "FAIL Social's page bottom room is the album list's (Design.Social.pageBottomRoom)"; fail=1 }
exit $fail
