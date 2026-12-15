# Hand-off: chrome fix round (Dec 15, branch claude/fix-chrome)

Writer: chrome, one of 7 writers in the fix round (plan: docs/owner-requests/PLAN.md on origin/claude/wizardly-allen-z1pay2). Manager session: session_017c3W6sNFaCHC3JTbrvgDv9. Push only to claude/fix-chrome. Base: origin/claude/build-dec14 at dc5c742e.

## Done (pushed; none confirmed by the owner on a phone yet)
- #34 Create's account button on the right (802e924d).
- #30 / #32 big title that fades with its top-bar buttons on scroll, never resizes: `.fadingTitleBar` (Views/Shared/FadingTitleBar.swift) on Trackers, Create (802e924d) and Queue (0517ef9a, with nowplaying's OK).
- New Drop half width, centered (802e924d).
- #19-20 own drop: Play side of the wheel first, Share in the top bar shares the drop's text, Edit opens an Edit Drop sheet (802e924d, 92e40ca7). Library changed the Upload icon to plus on claude/fix-library (7582c6de); both branches edit create-drop-wheel.test.sh in different lines.
- #13 Trackers artists and Create drops open and close with AlbumZoomGrid (92e40ca7).
- Play, pause, back, forward plain SF Symbols everywhere: HandIconSize.alwaysPlain, PlainTransportIconTests (f9273b45).
- Loading ring is real Liquid Glass; music-bar art lost its baked edge line (4000f38c).
- #28 pictures follow Chroma (read from spoti.pw, nothing copied): no glass over the image, a soft shadow plate under covers of 200 pt or more (PictureShadow), glass only as the card under boxed pictures; guard and test updated, red proof committed (74375aba, replacing 23847b03).
- For others: CreateService.rpc for backend; Design.Social sent-song sizes 36/24/200 for social (9f3f7064).
- Recap push, app side: BackroomAppDelegate, PushDevices, PushRules + PushRulesTests, remove_push_device at sign-out, AppRouter.openRecap / recapPending (5fbd2df0); Social Inbox opens the recap from it and Settings opens CreateView(inSheet: true), both edited here with social's OK.

## Open
- #31: done here with social's OK.
- Recap push: library must show the Social page when `AppRouter.shared.recapPending` turns true (asked). No token arrives until the app is signed with an aps-environment entitlement (paid account).
- CI: the Gate's only failure is ci-last-green.test.sh, which also fails on base dc5c742e. The IPA compile of the newest head was still running at hand-off; check it with `gh api "repos/backroom-app/BACKR00M/actions/runs?branch=claude/fix-chrome"` and fix any compile errors, then send the manager "DONE chrome" with per-item status.
- Phone risks: glass in the loading ring under its 3D transform; the shadow plate under big covers during the album zoom. Hand-off commits after 74375aba are local until the IPA run of 74375aba finishes (a push cancels it).

## Local setup used
Swift 6.2.4 in /opt/swift (PATH=/opt/swift/usr/bin), zsh, rsync, swiftlint 0.65.1 (LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib). The clone had to be unshallowed (`git fetch --unshallow`) for the push hook.
