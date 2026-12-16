#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
no() { print -r -- "FAIL $1"; fail=1 }

profile=$(awk '/^struct SocialProfilePage/,/^}/' Backroom/Views/Social/SocialProfile.swift)
print -r -- "$profile" | grep -q 'SocialProfileMenu(profile: profile)' || no "a profile's ••• is the one SocialProfileMenu (owner, Dec 16)"
print -r -- "$profile" | grep -q 'SocialReportMenu(' && no "the profile builds no menu of its own; Report sits last in SocialProfileMenu"
menu=$(awk '/^struct SocialProfileMenu/,/^}/' Backroom/Views/Social/SocialBlocks.swift)
print -r -- "$menu" | grep -q 'ProfileMenu.sections(' || no "the menu's items and order come from ProfileMenu.sections (Core)"
print -r -- "$menu" | grep -q 'if index > 0 { Divider() }' || no "each section of the menu sits under a divider, so Report is last under its own"
print -r -- "$menu" | grep -q 'socialProfileCode(isPresented: \$sharing' || no "Share Profile is the share button's own sheet (.socialProfileCode)"
grep -q '\.socialProfileCode(isPresented: \$shown' Backroom/Views/Social/SocialProfileCode.swift || no "the share button opens the profile code through .socialProfileCode too"
print -r -- "$menu" | grep -q 'confirmationDialog("Remove' || no "Remove Friend asks first"
print -r -- "$menu" | grep -q 'Button("Remove Friend", role: .destructive)' || no "Remove Friend is red"
print -r -- "$menu" | grep -q 'account.endFriendship(live)' || no "Remove Friend ends the friendship on the server"
print -r -- "$menu" | grep -q 'SocialBlockStore.shared.block(' || no "Block goes through SocialBlockStore"
grep -q 'rest/v1/blocks' Backroom/Backend/Create/CreateService+Social.swift || no "a block is a row in the server's blocks table"
grep -q 'rest/v1/rpc/blocked_people' Backroom/Backend/Create/CreateService+Social.swift || no "the Unblock list reads rpc/blocked_people"
grep -q 'NavigationLink { SocialBlockedPage() }' Backroom/Views/Social/SocialSettings.swift || no "Settings › Social lists blocked people to unblock"
grep -q 'store.unblock(person)' Backroom/Views/Social/SocialBlocks.swift || no "the Blocked page unblocks"

grep -q '!reports.hides(person) && !blocks.hides(person)' Backroom/Views/Social/SocialView.swift || no "Social hides blocked people like reported ones"
grep -q 'reports.hides(\$0.person)' Backroom/Views/Social/SocialView.swift && no "Social filters people through one shown(_:) check"
for word in Mute "Hide Listening"; do
  grep -q "\"$word" Backroom/Views/Social/SocialBlocks.swift && no "$word was rejected (owner, Dec 16)"
done
exit $fail
