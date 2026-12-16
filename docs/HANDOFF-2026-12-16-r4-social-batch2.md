# Handoff: Round 4 social, batch 2 (Dec 16)

Branch claude/r4-account (manager session_017c3W6sNFaCHC3JTbrvgDv9 merges it). Last pushed: 25656ef58 plus this note. Local gate 478/478 green. Nothing compiled for iOS (Linux only; the IPA job is the first compile).

## Done (all tests red first or new-feature Test-edit; phone checks in TODO.md)
- Chat bar docks like every bar row (`floatingRowOverContent`), 921ebb146 area. `chat-bottom-gap.test.sh`.
- Profile ••• menu: Share Profile, Remove Friend, Block, divider, Report (`SocialProfileMenu` in SocialBlocks.swift, `ProfileMenu` Core). Settings › Social › Blocked. Migration 20261216150000 (`blocked_people()`, no self-block), NOT applied.
- Compare Taste: Games section on a friend's profile (`SocialTaste.swift`, `TasteMatch` Core). Migration 20261216160000 (`compare_taste`), NOT applied.
- Tap Phones: MPC + Nearby Interaction, CoreBluetooth RSSI fallback (`TapShareService`, `TapShareSheet`, `TapShare` Core). Entries: Find Friends top bar, own profile code sheet. Info.plist keys added.
- Owner bugs (a)-(f): share prompt on 2nd Social open (`SharePrompt` Core, `SharePromptMemory`); Inbox arrow is a top-bar button (`HomePage.TopButton.inbox`, slots 2 -> 3); profile zoom re-size (`.steadyBottom` in PushedPage.swift); reactions in the sheet footer (`SocialStampGrid`); bar rows rise once with the keyboard (`BottomStack.aboveKeyboard`); Settings › Social pickers gray (`.settingsMenuPicker()`).

## Waiting on the owner
- Share prompt wording (sent to the manager): "Share what you're playing?" / "Your friends will see the song you're playing at the top of Social. You can turn this off anytime in Settings › Social." / Not Now, Turn On.
- OK to apply migrations 20261216150000 and 20261216160000 (after 20261216140100), after the IPA builds.
- Tap Phones needs two iPhones (one without UWB) to test.

## Next
- Fix whatever the IPA job reports (TapShareService delegate isolation is the likeliest spot).
- If Tap Phones' Bluetooth fallback is unreliable: fall back to "both tap Show my card" plus the QR (manager's plan B).
- Not built: live chat updates, message push, unread counts.

## Local setup notes (Linux session)
Swift 6.2.4 toolchain unpacked to /opt/swift (download.swift.org, ubuntu24.04); swiftlint 0.65.1 needs `LINUX_SOURCEKIT_LIB_PATH=/opt/swift/swift-6.2.4-RELEASE-ubuntu24.04/usr/lib`; zsh, rsync and postgresql installed with apt.
