#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
block=$(sed -n '/\.onChange(of: libraryPage, initial: true)/,/^            }/p' $app/Views/Library/LibraryView.swift)
[[ -n $block ]] || { print "FAIL the Library page change handler is gone"; exit 1 }
print -r -- "$block" | grep -q 'SocialInboxState.shared.close()' && { print "FAIL Inbox closes on every Library page change and every time the page shows again, so a swipe does not return to Inbox (owner #10, #11)"; exit 1 }
print "inbox-stays-open ok"
