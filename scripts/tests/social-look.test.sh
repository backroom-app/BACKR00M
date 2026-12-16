#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/social-look
fail=0
out=$(SOCIAL_LOOK_BASELINE=$dir/empty.baseline scripts/social-look.sh $dir/good 2>&1) || { print -r -- "good fixtures were flagged:"; print -r -- "$out"; fail=1 }
out=$(SOCIAL_LOOK_BASELINE=$dir/empty.baseline scripts/social-look.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "bad fixtures passed the guard"; fail=1; fi
for f in Dots.swift FriendWords.swift FullSheet.swift BlackPage.swift BlackUnderKeyboard.swift BlackBlock.swift; do
  print -r -- "$out" | grep -q "$f" || { print -r -- "guard missed $f"; fail=1 }
done
out=$(SOCIAL_LOOK_BASELINE=$dir/listed.baseline scripts/social-look.sh $dir/listed 2>&1) || { print -r -- "a baselined line was flagged:"; print -r -- "$out"; fail=1 }
out=$(scripts/social-look.sh 2>&1) || { print -r -- "$out"; fail=1 }

need() {
  grep -qE -- "$2" "$1" || { print -r -- "FAIL $3"; fail=1 }
}

if grep -rqiE 'profile ?song|socialProfileSong' Backroom --include='*.swift'; then
  print -r -- "FAIL Profile Song is gone from the app (owner, Dec 11): the favorite four are the songs on a profile"
  fail=1
fi
need Backroom/Views/Social/SocialProfile.swift 'GridTile\(title: song\.title' "the favorite four are Library tiles (art corners like Library, names fade)"
need Backroom/Views/Social/SocialProfile.swift 'Button \{ SocialPlay\.play\(song\) \}' "tapping a favorite plays it"
if grep -rqE 'playAndOpen|LibraryJump' Backroom/Views/Social; then print -r -- "FAIL tapping a profile favorite only plays it: no album opens"; fail=1; fi
need Backroom/Views/Social/SocialProfile.swift '\.songMenu \{ await SocialPlay\.item\(for: song\) \}' "holding a favorite shows the song menu like Search results"
[[ $(grep -c 'SocialProfileHeader(' Backroom/Views/Social/SocialProfile.swift) -ge 2 ]] || { print -r -- "FAIL your profile and other people's share one header: picture left, name, school and info right"; fail=1 }
need Backroom/Views/Social/SocialProfile.swift 'PickListPopover\(' "mutual friends open a picker like a song's artists"
need Backroom/Views/Album/AlbumArtistsPopover.swift 'PickListPopover\(' "the song's artists list and the mutual friends picker are one piece"
if grep -rnE 'SocialProfileSheet|socialSheet|SocialSheetCloser' Backroom --include='*.swift'; then
  print -r -- "FAIL profiles, Messages and the school page are pushed full pages, never sheets (owner, Dec 11 round 2)"; fail=1
fi
if grep -rnE 'NavigationLink|PageLink' Backroom/Views/Social | grep -v 'SocialSettings.swift'; then
  print -r -- "FAIL Social pages open through the push (SocialPage / SocialPageHost), so each page can push the next as a full page"; fail=1
fi
need Backroom/Views/Social/SocialView.swift 'highPriorityGesture\(TapGesture\(\)\.onEnded \{ push\(\.person\(' "tapping a picture or name pushes that profile"
need Backroom/Views/Social/SocialView.swift 'albumPageDestination\(item: \$next\) \{ SocialPageHost\(page: \$0\) \}' "every Social page can push the next one (a navigation push, or the album navigator's push when the page was opened by the album zoom)"
need Backroom/Views/Library/LibraryView.swift 'SocialRouteDestination\(\)' "Social pages and profile links push on the Library's own stack"
need Backroom/Views/Social/SocialProfileCode.swift 'SocialRoute\.shared\.open\(\.link\(' "a profile link pushes the profile as a page"
for f in Backroom/Views/Social/SocialView.swift Backroom/Views/Social/SocialInbox.swift Backroom/Views/Social/SocialProfile.swift; do
  need $f 'pushesSocialPagesFromSheet\(\)' "a profile opened from a sheet closes the sheet and pushes the page"
done
need Backroom/Views/Social/SocialProfile.swift 'Design\.Album\.dividerNumberFontSize' "school ranks use the album song list's number size"
need Backroom/Views/Social/SocialProfile.swift 'LibrarySectionHeader\(title: "Top Songs"\)' "Top Songs has Library's section header spacing"
need Backroom/Views/Social/SocialProfile.swift 'LibrarySectionHeader\(title: "Top Artists"\)' "Top Artists has a See All"
need Backroom/Views/Social/SocialProfile.swift 'Design\.Social\.facesCountGap' "listener faces sit close to their count"
if grep -rn 'navigationSubtitle' Backroom/Views/Social; then
  print -r -- "FAIL the school pages' title drops after the slide when the bar grows for a subtitle line: title and subtitle sit in one SocialPageTitle"; fail=1
fi
[[ $(grep -c '\.socialPageTitle(' Backroom/Views/Social/SocialProfile.swift) -ge 3 ]] || { print -r -- "FAIL the school, Top 50 and Top Artists pages show their title and subtitle through SocialPageTitle"; fail=1 }
need Backroom/Views/Social/SocialProfile.swift 'ToolbarItem\(placement: \.principal\) \{ SocialPageTitle\(' "the title and subtitle are one principal item, there from the first frame of the slide"
if grep 'SocialSample\.schoolSize\|SocialSample\.week' Backroom/Views/Social/SocialProfile.swift | grep -qv 'socialPageTitle\|subtitle:'; then
  print -r -- "FAIL the school's size and week show only under the page title"; fail=1
fi
if grep -nE 'Color\.black|\.background' Backroom/Views/Social/SocialChatPage.swift | grep -v 'in: SocialMessageRow\.bubble)'; then
  print -r -- "FAIL Messages has no background of its own: the pushed page's own background runs under the message bar and the keyboard"; fail=1
fi
need Backroom/Views/Social/SocialChatPage.swift 'contentShape\(\.contextMenuPreview' "holding a message lifts the bubble in its own shape"
need Backroom/Views/Social/SocialChatPage.swift 'PictureCard\(look: \.replied' "a replied song's art follows its card's curve"
need Backroom/Views/Social/SongShareSheet.swift 'PictureCard\(look: \.sentSong' "a sent song's art follows its card's curve"
feed=$(awk '/^struct SocialFeed/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Social/SocialView.swift)
notes=$(print -r -- "$feed" | awk '/private var notes:/ {on=1} on {print} on && /^    }/ {exit}')
[[ $notes == *'return []'* || $notes == *': []'* ]] && { print -r -- "The listening row in Social never disappears while signed in (owner, Dec 12): with no friend playing, it shows the samples like the rest of Social"; fail=1 }
exit $fail
