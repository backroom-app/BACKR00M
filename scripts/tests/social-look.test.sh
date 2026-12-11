#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/social-look
s=Backroom/Views/Social
fail=0
out=$(SOCIAL_LOOK_BASELINE=$dir/empty.baseline scripts/social-look.sh $dir/good 2>&1) || { print -r -- "good fixtures were flagged:"; print -r -- "$out"; fail=1 }
out=$(SOCIAL_LOOK_BASELINE=$dir/empty.baseline scripts/social-look.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "bad fixtures passed the guard"; fail=1; fi
for f in Dots.swift FriendWords.swift FullSheet.swift BlackPage.swift; do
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
need $s/SocialProfile.swift 'GridTile\(title: song\.title' "the favorite four are Library tiles (art corners like Library, names fade)"
need $s/SocialProfile.swift 'SocialPlay\.playAndOpen\(' "tapping a favorite plays it and opens its album"
need $s/SocialSample.swift 'LibraryJump\.shared\.open\(await TrackDestination\.album\(for:' "a profile song opens its album through LibraryJump"
[[ $(grep -c 'SocialProfileHeader(' $s/SocialProfile.swift) -ge 2 ]] || { print -r -- "FAIL your profile and other people's share one header: picture left, name, school and info right"; fail=1 }
need $s/SocialProfile.swift 'PickListPopover\(' "mutual friends open a picker like a song's artists"
need Backroom/Views/Album/AlbumArtistsPopover.swift 'PickListPopover\(' "the song's artists list and the mutual friends picker are one piece"
[[ $(grep -rc '\.socialSheet()' $s | awk -F: '{ n += $2 } END { print n + 0 }') -ge 3 ]] || { print -r -- "FAIL profiles, Find Friends and profile links open as Social sheets (half height, can grow)"; fail=1 }
need $s/SocialProfile.swift 'GlassSearchField\(' "Find Friends uses Search's glass bar"
if grep -q '\.searchable(' $s/SocialProfile.swift; then print -r -- "FAIL Find Friends uses Search's glass bar, not the system search drawer"; fail=1; fi
need $s/SocialProfile.swift 'Design\.Album\.dividerNumberFontSize' "school ranks use the album song list's number size"
need $s/SocialProfile.swift 'LibrarySeeAllHeader\(title: "Top Songs"\)' "Top Songs has Library's section header spacing"
need $s/SocialProfile.swift 'LibrarySeeAllHeader\(title: "Top Artists"\)' "Top Artists has a See All"
need $s/SocialProfile.swift 'Design\.Social\.facesCountGap' "listener faces sit close to their count"
need $s/SocialProfile.swift '\.navigationSubtitle\(' "the school's size and week sit under the page title"
if grep 'SocialSample\.schoolSize\|SocialSample\.week' $s/SocialProfile.swift | grep -qv 'navigationSubtitle'; then
  print -r -- "FAIL the school's size and week show only under the page title"; fail=1
fi
inset=$(grep -n 'safeAreaInset(edge: .bottom)' $s/SocialChatPage.swift | head -1 | cut -d: -f1)
black=$(grep -n 'background { Color.black.ignoresSafeArea() }' $s/SocialChatPage.swift | head -1 | cut -d: -f1)
if [[ -z $inset || -z $black || $black -le $inset ]]; then
  print -r -- "FAIL Messages: one black background runs under the message bar and the keyboard (set after the bar, ignoring the keyboard)"; fail=1
fi
need $s/SocialChatPage.swift 'contentShape\(\.contextMenuPreview' "holding a message lifts the bubble in its own shape"
need $s/SocialChatPage.swift 'ArtworkView\.corner\([^)]*inCard:' "a replied song's art follows its card's curve"
need $s/SongShareSheet.swift 'ArtworkView\.corner\([^)]*inCard:' "a sent song's art follows its card's curve"
exit $fail
