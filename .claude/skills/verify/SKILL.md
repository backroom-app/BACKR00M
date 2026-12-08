---
name: verify
description: Drive and prove Backroom (AppleMusicReplica), the iPhone music app plus its Supabase backend. Use to check the phone is ready, capture the live screen, launch the installed app with a debug hook, or prove upload, sharing and account-deletion rules against the live backend.
---

# Verify Backroom

Surfaces: the iPhone app (real phone only, never the simulator) and the Supabase backend at https://vijczwrpucywnpjxfoex.supabase.co (edge functions sign-upload, finish-upload, sign-play, delete-account; tables behind row-level rules).

Evidence goes in `.claude/skills/verify/evidence/` and is never deleted by cleanup.

## Launch
- Build and install is only `scripts/sign-install.sh` (lead only, never subagents). It keeps the app's data container. Skip it when the installed build is enough.
- Relaunch an installed build: `AMR_OK_TO_RELAUNCH=1 AMR_TAB=library .claude/skills/verify/launch.sh`. This closes the app on the phone, so tell the owner first. Supported hooks: AMR_TAB (home|radio|library|create), AMR_AUTOALBUM (album name), AMR_PLAYTEST, AMR_SEARCHTEST, AMR_STALLS. Others are listed in docs/DEBUG-HOOKS.md.
- Ready means the screen shows the requested tab: capture it with screen.sh and look.
- Backend needs no launch; it is live.

## Doctor
`.claude/skills/verify/doctor.sh` is read-only. It checks the phone is available, the app com.thirdparty.musicreplica is installed, pymobiledevice3 exists, and the backend answers. Run it first whenever anything looks off. It also prints how many files carry another session's uncommitted edits.

## Drive
- Backend without login: `.claude/skills/verify/backend-probe.sh` (expects 401/400/403 and that the anonymous key reads nothing from any table). Exit 0 means all passed.
- Backend with a signed-in test user: steps are in features/upload-and-quota.md and features/account-deletion.md. Passwords are never typed by the agent: the owner exports `AMR_TEST_EMAIL` and `AMR_TEST_PASSWORD` in the shell, and only a throwaway user is allowed.
- App screens: relaunch with a hook, wait about 12 seconds, run `screen.sh <name>`. Do not tap the phone; the owner may be using it.
- Verification of visual work: compare the capture to the Apple reference as in the project memory, do not judge by eye alone.

## Evidence
- Capture the action and the resulting state: for backend, the status codes plus the database or storage side effect (query with the Supabase tool); for screens, a PNG named after the feature.
- Real user path only: the app's own calls, not test-only endpoints. Never use the service key.
- Proof standard: a claim like "uploads are size-checked" needs the 409 response AND the row and object gone.

## Cleanup
- Delete only what the run created: test tracks and the test user's data via the app's own delete flow or the delete-account function.
- Never kill processes by name. The only process a run starts is the app on the phone; leave it open unless the owner asked to close it.
- Keep everything in evidence/.

## Isolation
One phone, one app instance, one live backend. There is no side-by-side copy. Never run uploads against the owner's real account.

## Helpers
- `doctor.sh` no arguments.
- `backend-probe.sh` no arguments, writes evidence/backend-<time>.txt.
- `screen.sh [name]` read-only live screen capture, 1170x2532 PNG.
- `launch.sh` needs AMR_OK_TO_RELAUNCH=1; passes the AMR_* hooks above.

Feature map: features/README.md.
