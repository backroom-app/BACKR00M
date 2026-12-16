#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
social=$(awk '/^struct SocialView/ { on = 1 } on { print } on && /^}/ { exit }' Backroom/Views/Social/SocialView.swift)
[[ $social == *'onProgress:'*'PageTitleSwipe.library.crossfade('* ]] || { print -r -- "FAIL swiping between Social and Inbox does not cross-fade the titles with the finger (SwipePager onProgress -> PageTitleSwipe.library.crossfade)"; fail=1 }
title=$(awk '/^struct SlidingPageTitle/ { on = 1 } on { print } on && /^}/ { exit }' Backroom/Views/Shared/SwipePager.swift)
[[ $title == *'swipe.fadeTitle'* && $title == *'swipe.fade'* ]] || { print -r -- "FAIL the page title draws no cross-fade (swipe.fadeTitle at swipe.fade)"; fail=1 }
[[ $title == *'.transition(.opacity)'* && $title == *'fadesChanges'* ]] || { print -r -- "FAIL opening Inbox from the tab swaps the title at once: fade title changes made with an animation (fadesChanges, .transition(.opacity))"; fail=1 }
grep -q 'fadesChanges: HomePage.shown\[libraryPage\] == .social' Backroom/Views/Library/LibraryView.swift || { print -r -- "FAIL the Library title fades its changes only on Social (fadesChanges)"; fail=1 }
exit $fail
