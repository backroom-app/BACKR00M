#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
inbox=$app/Views/Social/SocialInbox.swift
fail=0
if ! grep -q 'InboxGroups.grouped(' $inbox || ! grep -q 'ForEach(Self.grouped(day.reactions)' $inbox; then
  print -r -- "FAIL Inbox shows one row per thing reacted to (InboxGroups), never one row per reaction (owner, Dec 8: no 200 alerts)"
  fail=1
fi
if ! grep -q 'InboxGroups.names(reaction.person.firstName, others: others)' $inbox; then
  print -r -- "FAIL a grouped row names the newest person and how many others"
  fail=1
fi
exit $fail
