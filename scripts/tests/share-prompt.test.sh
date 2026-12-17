#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
no() { print -r -- "FAIL $1"; fail=1 }
grep -qF 'SharePromptMemory.socialOpened(HomePage.shown[libraryPage])' Backroom/Views/Library/LibraryView.swift || no "opening Social counts toward the Share What I'm Playing prompt (owner, Dec 16: ask the second time Social opens)"
grep -q 'modifier(SharePromptAlert(' Backroom/Views/Library/LibraryView.swift || no "the prompt is the system alert, over the music bar and tab bar"
mem=$(awk '/^enum SharePromptMemory/,/^}/' Backroom/Views/Social/SocialSettings.swift)
print -r -- "$mem" | grep -q 'SharePrompt.asks(' || no "whether to ask comes from SharePrompt (Core)"
print -r -- "$mem" | grep -q 'FileDefaults.shared' || no "the open count and the asked flag live in the settings file, never on the server"
print -r -- "$mem" | grep -q 'CreateService' && no "the prompt's memory never reaches the server"
print -r -- "$mem" | grep -q 'SharePrompt.opensSocial(' || no "Social coming back after a pushed page closes (a chat, a profile) is not a Social open, so the prompt never comes up mid-pop over a hidden tab bar"
grep -q 'SharePromptMemory.turnedOff()' Backroom/Views/Social/SocialSettings.swift || no "turning Share What I'm Playing off in Settings means the prompt never asks"
alert=$(awk '/^struct SharePromptAlert/,/^}/' Backroom/Views/Social/SocialSettings.swift)
print -r -- "$alert" | grep -q '"Share what you'"'"'re playing?"' || no "the prompt's title is the approved copy"
print -r -- "$alert" | grep -q 'Button("Not Now", role: .cancel)' || no "Not Now is the cancel button"
print -r -- "$alert" | grep -q 'Button("Turn On")' || no "Turn On turns sharing on"
exit $fail
