#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
f=$app/Views/Social/SocialRecapReveal.swift
fail=0
body=$(sed -e 's#//.*##' $f)
[[ $body == *'SwipePager('*'axis: .vertical'* ]] || { print -r -- "FAIL the weekly recap pages forward and back with a vertical swipe (SwipePager, axis .vertical; owner, Dec 14: TikTok-style)"; fail=1 }
[[ $body == *'onTapGesture { advance() }'* ]] && { print -r -- "FAIL the weekly recap still moves on by tapping anywhere; pages are swiped"; fail=1 }
[[ $body == *'for your top'* ]] && { print -r -- "FAIL the recap still says where to go next in words; a swipe arrow under Share shows it (owner, Dec 14)"; fail=1 }
[[ $body == *'Image(icon: "chevron.up")'* ]] || { print -r -- "FAIL no swipe arrow under the recap's Share button"; fail=1 }
[[ $body == *'Label("Share", icon: "square.and.arrow.up")'* ]] || { print -r -- "FAIL the recap's Share button has no share icon (owner, Dec 14)"; fail=1 }
[[ $body == *'"xmark"'* ]] && { print -r -- "FAIL the recap closes with an X; it has a back button (owner, Dec 14)"; fail=1 }
inbox=$(sed -e 's#//.*##' Backroom/Views/Social/SocialInbox.swift)
[[ $inbox == *'fullScreenCover(isPresented: $recapShown)'* ]] && { print -r -- "FAIL the recap opens as a full-screen cover; it is pushed and goes back like an album opened from Library"; fail=1 }
[[ $inbox == *'zoom.open(id: Self.recapAnchor, title: "Weekly Recap", page: SocialRecapReveal(recap: recap))'* && $inbox == *'albumZoomAnchor(id: Self.recapAnchor, in: zoom)'* ]] || { print -r -- "FAIL the recap is not pushed with a zoom from its card (the album page's shared zoom, AlbumZoomGrid)"; fail=1 }
[[ $body == *'.background(medal, in: RoundedRectangle'* ]] && { print -r -- "FAIL a top artist's photo has a medal border; only the number has one (owner, Dec 14)"; fail=1 }
[[ $body == *'strokeBorder(medal'* ]] || { print -r -- "FAIL a top artist's number has no medal border"; fail=1 }
runners=$(grep -A1 'if recap.artists.count > 3 {' $f | tail -1)
[[ $runners == *VStack* ]] || { print -r -- "FAIL the 4th and 5th artists sit side by side; they are stacked (VStack; owner, Dec 14)"; fail=1 }
exit $fail
