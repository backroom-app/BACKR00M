#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
no() { print -r -- "FAIL $1"; fail=1 }
grep -q 'SocialGames(profile: profile)' Backroom/Views/Social/SocialProfile.swift || no "Compare Taste sits in the profile's Games section, not in a menu (owner, Dec 16)"
grep -q 'Compare Taste' Backroom/Views/Social/SocialBlocks.swift && no "Compare Taste is not a ••• menu item"
games=$(awk '/^struct SocialGames/,/^}/' Backroom/Views/Social/SocialTaste.swift)
print -r -- "$games" | grep -q 'if friends {' || no "Games shows only between friends (compare_taste refuses anyone else)"
print -r -- "$games" | grep -q 'push(.taste(profile.person, id: profile.liveID))' || no "Compare Taste pushes its page through SocialPage"
grep -q 'case .taste(let person, let id):' Backroom/Views/Social/SocialView.swift || no "SocialPage opens the taste page"
grep -q 'rest/v1/rpc/compare_taste' Backroom/Backend/Create/CreateService+Social.swift || no "the score comes from the server's compare_taste (friends, 90 days, ghost mode respected)"
page=$(awk '/^struct SocialTastePage/,/^}/' Backroom/Views/Social/SocialTaste.swift)
print -r -- "$page" | grep -q 'match.words(friend: person.firstName)' || no "the page's words come from TasteMatch (Core)"
print -r -- "$page" | grep -q 'ErrorNotice.text(error)' || no "a failed read says why through ErrorNotice (a cancelled one says nothing)"
grep -q '^create function public.compare_taste' supabase/migrations/*_compare_taste.sql || no "the migration defines compare_taste"
exit $fail
