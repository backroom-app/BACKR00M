#!/bin/zsh
cd "${0:A:h}/../.."
view=$(awk '/^struct SocialFindFriends/ { on = 1 } on { print } on && /^}/ { exit }' Backroom/Views/Social/SocialProfile.swift)
fail=0
[[ $view == *'.searchable(text: $query'* ]] || { print -r -- "FAIL Find Friends has no system search bar (.searchable): it should be the regular iOS one"; fail=1 }
[[ $view == *GlassSearchField* ]] && { print -r -- "FAIL Find Friends still draws its own GlassSearchField"; fail=1 }
exit $fail
