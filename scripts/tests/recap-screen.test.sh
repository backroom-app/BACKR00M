#!/bin/zsh
cd "${0:A:h}/../.."
f=Backroom/Views/Social/SocialRecapReveal.swift
fail=0
body=$(sed -e 's#//.*##' $f)
[[ $body == *'SwipePager('*'axis: .vertical'* ]] || { print -r -- "FAIL the weekly recap pages forward and back with a vertical swipe (SwipePager, axis .vertical; owner, Dec 14: TikTok-style)"; fail=1 }
[[ $body == *'onTapGesture { advance() }'* ]] && { print -r -- "FAIL the weekly recap still moves on by tapping anywhere; pages are swiped"; fail=1 }
[[ $body == *'for your top'* ]] && { print -r -- "FAIL the recap still says where to go next in words; a swipe arrow under Share shows it (owner, Dec 14)"; fail=1 }
[[ $body == *'Image(icon: "chevron.up")'* ]] || { print -r -- "FAIL no swipe arrow under the recap's Share button"; fail=1 }
[[ $body == *'Label("Share", icon: "square.and.arrow.up")'* ]] || { print -r -- "FAIL the recap's Share button has no share icon (owner, Dec 14)"; fail=1 }
exit $fail
