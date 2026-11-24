# Library screen

## Sub-features
- Library tab opens with the album grid.

## How to get to it (user POV)
Tap the Library tab.

## Driving it with the phone
Tell the owner, then: `AMR_OK_TO_RELAUNCH=1 AMR_TAB=library .claude/skills/verify/launch.sh`, wait about 12 seconds, `.claude/skills/verify/screen.sh library`. The PNG should show the Library title and album grid.

## Gotchas
- Relaunching closes the app on the phone.
- A capture can include the owner's open menu if they are using the phone; retake.
