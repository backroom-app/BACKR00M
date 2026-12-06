# Remote dev loop — building to the phone when it is not on this network

Written after a long session where the Mac was at home and the phone was not.
Everything below was hit for real; the gotchas cost hours, so they are the point
of this file.

**Status: fallback.** With the phone on the same Wi-Fi, use the normal path
(`CONFIG=Debug ./scripts/sign-install.sh` + devicectl). This file is for when
`devicectl` cannot reach the device.

---

## 1. Why the normal path dies when the phone is remote

`devicectl` (and Xcode wireless debugging) discover devices **exclusively over
Bonjour/mDNS** (`_remotepairing._tcp`). Tailscale carries IP packets but **not
mDNS**, and `devicectl` has no `--host`/`--address` option to point at an IP
(verified: `xcrun devicectl device --help`). Symptoms:

```
xcrun devicectl list devices      -> state "unavailable"
ping <phone>.coredevice.local     -> Unknown host
dns-sd -B _remotepairing._tcp local -> zero rows
```

So over Tailscale: **build yes, install/logs no.** Two consequences that drive
the whole design:

1. installs must go over HTTPS via `itms-services` (OTA), which iOS permits;
2. traces cannot be *pulled*, so the app must **push** them.

There is also a hard iOS floor: **installing and launching both need a physical
tap.** MDM could remove that; nothing else can. Do not burn time trying.

---

## 2. The pipeline

```
Mac (tailnet: macbook-pro.tail03cfa5.ts.net)
  python3 serve.py on 127.0.0.1:8099      static files + POST /upload + request log
  tailscale serve --bg 8099               terminates TLS with a real LE cert
        │
        ├─ https://<host>/install.html    auto-fires the install prompt on load
        ├─ https://<host>/manifest.plist  itms-services manifest
        ├─ https://<host>/AppleMusicReplica-NN.ipa   SIGNED app
        ├─ https://<host>/build.txt       what is being served (shown on the page)
        ├─ https://<host>/cmd.txt         orders the phone around (polled every 3s)
        └─ https://<host>/upload?name=X   phone POSTs traces/stacks/beacons here
              │
        phone: Safari → install prompt → tap Install
               app polls /cmd.txt, runs the transition probe, pushes traces
```

`tailscale serve` needs HTTPS enabled once for the tailnet (admin console;
`tailscale serve` prints the exact URL if not). It can serve a directory
directly, but that mode returned **403** here; proxying to a local HTTP server
works reliably, and lets us set `application/x-plist` for the manifest (iOS is
picky) and accept uploads.

### Run the server (lives in the repo at `ota/`, not /tmp)

```bash
cd /Users/ab/projects/AppleMusicReplica
nohup python3 ota/serve.py >ota/serve.log 2>&1 &
tailscale serve --bg 8099
curl -sS https://macbook-pro.tail03cfa5.ts.net/build.txt    # sanity
```

`ota/serve.py` serves **its own directory** (`ROOT = dirname(abspath(__file__))`),
so the folder can be moved without editing it. Binaries and logs are gitignored
(`ota/*.ipa`, `ota/uploads/`, `ota/*.log`).

`serve.py` must `import sys` if it logs with `sys.stderr` — the first version
saved the upload and *then* raised `NameError`, so POSTs looked like they worked
while the traceback hid in the log.

### Package a build (never `rm`, see §3.3)

```bash
# 1. build, with a BUMPED version and the metal probe skipped
tmux new-session -d -s amrbuild 'cd /Users/ab/projects/AppleMusicReplica && \
  AMR_SKIP_METAL=1 RM_GUARD_NO_DIALOG=1 CONFIG=Debug \
  ./scripts/sign-install.sh CURRENT_PROJECT_VERSION=88 > /tmp/amr-build88.log 2>&1'
# (the script exits 1 at its devicectl install step when the device is remote — expected)
# Derived data is $HOME/Library/Developer/Xcode/DerivedData/amr-device (NOT /tmp,
# which is wiped on reboot and would force a full 2-4 min rebuild every time).

# 2. take the SIGNED copy — NOT the derivedData product
for p in $(find /var/folders -maxdepth 5 -name "AppleMusicReplica.app"); do
  echo "$(stat -f %m "$p") $(plutil -extract CFBundleVersion raw "$p/Info.plist") $p"
done | sort -rn | head -1

# 3. IPA + manifest (versioned filenames; zip -o to avoid the replace prompt)
mkdir -p /tmp/amr-pkg88/Payload && cp -R "<signed app>" /tmp/amr-pkg88/Payload/
cd /tmp/amr-pkg88 && zip -qry /Users/ab/projects/AppleMusicReplica/ota/AppleMusicReplica-88.ipa Payload
# manifest: bundle-version MUST equal the app's CFBundleVersion
unzip -p ota/AppleMusicReplica-88.ipa \
  Payload/AppleMusicReplica.app/Info.plist | plutil -extract CFBundleVersion raw -
```

### Drive it from the Mac

```bash
cd /Users/ab/projects/AppleMusicReplica
printf 'cycle-1\n' > ota/cmd.txt   # app polls this every 3s; each NEW
                                   # value triggers one probe run
printf 'cycle-2\n' > ota/cmd.txt   # second run
ls ota/uploads/                    # traces + boot.txt + cycledone.txt
cat ota/requests.log               # every request the phone makes
```

---

## 3. Gotchas that actually cost time

### 3.1 The IPA must come from the SIGNED work copy
`sign-install.sh` builds with `CODE_SIGNING_ALLOWED=NO`, copies the app to a
`mktemp -d` work dir, and signs **there**. Packaging the derivedData product
gives an app with **no `embedded.mobileprovision` and no signature** — iOS
accepts the manifest, shows a progress bar, and the install never completes, so
the *old* build keeps launching. Symptom: "I installed it and the app looks the
same." Verify before serving:

```bash
codesign -dv "<app>" | grep -E "Identifier|TeamIdentifier"   # must print both
ls "<app>/embedded.mobileprovision"                          # must exist
```

### 3.2 `CFBundleVersion` must INCREASE
iOS refuses an OTA install whose version does not increase over what is
installed — often silently. The project has `CURRENT_PROJECT_VERSION = 1` in
both configs, so pass a bump per build. This required adding `"$@"` to the
`xcodebuild` line in `sign-install.sh` (it did not forward arguments before).

### 3.3 `rm` is wrapped by `rmguard` — deletions hang, then are denied
`/usr/local/bin/rm` is a shell script that, when non-interactive, shows a
**blocking 180 s GUI dialog** and then denies. Effects:

- any `rm` in an agent/script hangs ~180 s (this is what "my build takes 150 s"
  and "the command timed out" actually were — including the build script hanging
  in its own `rm -rf $TMPDIR/...` cleanup at 0 % CPU);
- deletes are **denied**, so "replace the file" silently keeps the old one —
  which is why a stale `.ipa` kept reappearing.

Its header documents `RM_GUARD=off`, but the code does **not** implement it. The
real variables are `RM_GUARD_NO_DIALOG=1` (skip the dialog, still deny) and
nothing else. Its own output says: *"TELL THE USER why this deletion is needed
and ASK them to approve it."*

Working style that respects it:

- **never delete**: use versioned filenames (`AppleMusicReplica-88.ipa`) and
  `zip -o` / fresh staging dirs;
- `RM_GUARD_NO_DIALOG=1` so a denial is instant instead of a 180 s stall;
- ask the user before any real deletion.

### 3.4 `ensure-metal-toolchain.sh` can hang forever
Its first act is `xcrun -sdk iphoneos metal -c probe.metal`. It hung with 0 %
CPU and no output (twice) even though the toolchain image was verifiably
mounted, stalling the build before `xcodebuild` even started. Both guards now
live in `scripts/ensure-metal-toolchain.sh` itself: it skips on
`AMR_SKIP_METAL=1`, and it kills a hung probe after `AMR_METAL_PROBE_SECONDS`
(default 120) and exits 0 so the build carries on, without re-attaching or
starting the ~2.4 GB download. The probe is a reliability check, not a
requirement.

### 3.5 Launch arguments do not survive an OTA install
Safari installs the app; it never passes `-AMR-capture` / `-AMR-cycle`.
Anything gated on them is **dead** in every build the user actually runs. So in
Debug the app is now always armed: capture, the stall watchdog, and the trace
push.

### 3.6 Traces must be pushed, never pulled
`devicectl device copy from` is as unreachable as installs. Each flight's trace
is POSTed to `/upload` (off-main, best-effort, one POST per flight), and the
stall watchdog pushes its main-thread stack.

### 3.7 Long shell commands get killed
A running command dies when the user sends a new message. Keep commands short,
and run builds in **tmux** (a `nohup ... &` inherits the tool's stdout, so the
harness waits on the pipe and then kills the process group):

```bash
tmux new-session -d -s amrbuild '<cmd> > /tmp/amr-buildNN.log 2>&1' </dev/null >/dev/null 2>&1
grep -ac "BUILD SUCCEEDED" /tmp/amr-buildNN.log   # poll, don't block
```

### 3.8 The device can be awake and still unreachable
`ping 100.x` succeeding over a Tailscale **relay** (hundreds of ms) means the
phone is on a different network — Bonjour will not resolve it. A direct route
(same Wi-Fi) is the only thing that makes devicectl work again.

---

## 4. What was added to the app (all DEBUG-only)

| Piece | Where | Purpose |
|---|---|---|
| `amrPublish(_:name:)` | `AppleMusicReplicaApp.swift` | best-effort POST of text to the Mac |
| `amrDevBase` | same | the Mac's Tailscale base URL |
| `amrFetchRemoteFlags()` | same, called in `App.init` | boot beacon (`/upload?name=boot.txt`, proves which build runs) + pulls `/cycle.txt` |
| `AMRDevUpdater` | same | 3-finger triple tap → alert → opens the `itms-services` URL (no Safari) |
| `AMRCommandCenter` | same | polls `/cmd.txt` every 3 s, bumps `cycleRequest`, acks; `isIdleTimerDisabled = true` so the app stays foreground |
| capture always-on + push | `Views/PopupTransition.swift` | Debug no longer requires `-AMR-capture`; every flight's trace POSTed |
| remote cycle | `ContentView.swift` | `.task(id: cycleRequest)` re-runs the open/dismiss probe on command |

Server-side files live in **`ota/`** in this repo: `serve.py`, `install.html`
(auto-fires the install prompt), `manifest.plist`, `build.txt`, `cmd.txt`,
`uploads/`, `requests.log`.

### Teardown when remote work is done
Remove/disable: the `#if DEBUG` always-on capture + watchdog arming, the
`amrPublish` calls, `AMRDevUpdater`, `AMRCommandCenter`, `amrFetchRemoteFlags`,
and the `.task(id:)` probe in `ContentView`; revert `"$@"` and `AMR_SKIP_METAL`
in `sign-install.sh` if unwanted. Stop serving with `tailscale serve reset` and
kill the python server. (Prefer keeping `AMR_SKIP_METAL` — §3.4 can recur.)
