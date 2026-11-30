# Handoff: bottom-right button chat (Nov 30)

Relay chat is ab-07. Owner rule: fix real bugs in your area without asking; ask only about new features or look changes. No idea lists.

## Done (all compile, floating-circle test green)
- 3b3ba8ef: the Library tab shows the notification count (`HomeUnread`); the bottom-right star shows the favorites count.
- bb9e9cd4: the Social page top bar shows only your profile picture (`SocialMeButton`, Debug builds).
- a5254c1c: counts over 99 on the star and bell show "99+" (`FloatingCircle.countText`).
- Next commit: the Library tab badge uses the same short count.

## Waiting on the owner
- Top-bar spacing "differs by screen" (TODO): every top bar already uses system toolbar items with no hand spacing (since 7ee66538). Asked via ab-07 which screen still looks off; change nothing until the owner names one.
- Owner checks in the combined build: tab count, star count, 99+, Social top bar picture.

## Not mine
- Gate fails on `.listBoxGap()` missing in Views/Social/SocialSettings.swift and SocialProfile.swift (Social chat, 8b); reported to ab-07.

## How I committed without taking other chats' staged files
Temp index: `GIT_INDEX_FILE=<scratch>/idx git read-tree HEAD; git add -- <my files>; git commit`, then `git reset -q -- <my files>` in the real index. Retry if HEAD moved during the commit.
