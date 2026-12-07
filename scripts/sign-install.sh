#!/bin/bash
# Build (Xcode-managed signing, team LZ47QLAB4J) -> install to Adam's iPhone 13.
# Usage: scripts/sign-install.sh [--no-build]
#   CONFIG=Release scripts/sign-install.sh   (default Debug)
# The old manual path (Ms Ruoyu Ma MUMYA32UL3 distribution cert + Ad Hoc
# profile + codesign) died when that cert expired 2026-11-11; see git history.
set -euo pipefail
[ -n "${AMR_PHONE_LOCKED:-}" ] || AMR_PHONE_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-phone.lockfile "$0" "$@"
PROJ="$(cd "$(dirname "$0")/.." && pwd)/AppleMusicReplica.xcodeproj"
SCHEME=AppleMusicReplica
# Derived data lives OUTSIDE /tmp on purpose: /tmp is wiped on reboot, and
# losing it turns every next build into a full 2-4 minute rebuild instead of a
# ~10s incremental one.
if [ "${AMR_OPTIMIZE:-0}" = "1" ]; then
  DD=${AMR_DD:+"$AMR_DD-opt"}
  DD=${DD:-"$HOME/Library/Developer/Xcode/DerivedData/amr-build-opt"}
  SWIFT_OPT="SWIFT_OPTIMIZATION_LEVEL=-O"
else
  DD=${AMR_DD:-"$HOME/Library/Developer/Xcode/DerivedData/amr-build"}
  SWIFT_OPT=""
fi
CONFIG=${CONFIG:-Debug}
TEAM=${AMR_TEAM:-LZ47QLAB4J}
DEVICE=FF21BA15-09C3-540F-83CC-702FA21B0F90      # Adam iphone (iPhone 13)
# The bundle id is read from the built bundle below, never hardcoded (a
# hardcoded id once installed one app and launched another).

if [ "${1:-}" != "--no-build" ]; then
  # Xcode 26 ships the Metal toolchain as a MobileAsset DISK IMAGE, not inside
  # Xcode.app, and it must be mounted. If it gets detached, xcodebuild aborts
  # CompileMetalFile with "missing Metal Toolchain" (which reads like a broken
  # .metal file) and suggests a 2.4 GB re-download even though the component is
  # installed and correct. This re-attaches it. See the script's header.
  # AMR_SKIP_METAL=1 bypasses the probe. It hangs intermittently here (xcrun
  # metal blocks with 0% CPU and NO output, stalling the build before
  # xcodebuild ever starts) even though the toolchain image is verifiably
  # mounted. The probe is a reliability check, not a requirement.
  [ "${AMR_SKIP_METAL:-0}" = "1" ] || "$(dirname "$0")/ensure-metal-toolchain.sh"
  "$(dirname "$0")/check-signing.sh" || true
  # project.yml is the source of truth: regenerate before every build so a
  # Swift file on disk can never be missing from its target (the Build 24
  # "cannot find KeychainStore in scope" failure). Bump the build number in
  # project.yml, not in the generated project.pbxproj.
  if ! command -v xcodegen >/dev/null 2>&1; then
    echo "ERROR: xcodegen is not installed (brew install xcodegen)." >&2
    exit 1
  fi
  ( cd "$(dirname "$0")/.." && xcodegen generate --quiet )
  "$(dirname "$0")/refresh-stub-cache.sh" "$DD"
  /usr/bin/lockf -k -t 3600 /tmp/amr-build.lockfile xcodebuild -project "$PROJ" -scheme "$SCHEME" -configuration "$CONFIG" \
    -destination 'generic/platform=iOS' -derivedDataPath "$DD" \
    -allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" ${SWIFT_OPT:+"$SWIFT_OPT"} build
fi
APP="$DD/Build/Products/${CONFIG}-iphoneos/AppleMusicReplica.app"

# The bundle id we install is the one the build produced -- never a guess.
BUNDLE=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Info.plist")

for key in AMRCommit AMRBuiltAt; do
  value=$(/usr/libexec/PlistBuddy -c "Print :$key" "$APP/Info.plist" 2>/dev/null || true)
  if [ -z "$value" ] || [ "$value" = unknown ]; then
    echo "ERROR: the built app has no $key label. Not installing; build again without --no-build." >&2
    exit 1
  fi
done

# --- data-container guard --------------------------------------------------
# The music library (Documents/Library Database.json + the audio files) lives
# in the app's DATA container. `devicectl install` of the SAME bundle id
# replaces only the .app bundle and leaves that container intact; there is
# deliberately no uninstall/erase anywhere in this script.
#
# Refuse to install under an id that is not already on the device: a new id
# gets a NEW container, so the build would look updated while opening an empty
# second app (the stale-build accident this file already documents). This is
# also what keeps a project.yml bundle-id edit from orphaning the real library.
INSTALLED_JSON=$(mktemp)
tries=0
until xcrun devicectl device info apps --device "$DEVICE" --json-output "$INSTALLED_JSON" >/dev/null 2>&1; do
  tries=$((tries + 1))
  [ "$tries" -ge "${AMR_INSTALL_TRIES:-120}" ] && { echo "ERROR: could not list the apps on the phone for $tries tries, so the bundle id can't be checked. Not installing; build kept, rerun with --no-build" >&2; exit 1; }
  echo "Phone unreachable, trying again in 30 s (try $tries)"
  sleep 30
done
if ! /usr/bin/python3 - "$INSTALLED_JSON" "$BUNDLE" <<'PY'
import json, sys
apps = json.load(open(sys.argv[1])).get("result", {}).get("apps", [])
sys.exit(0 if sys.argv[2] in {a.get("bundleIdentifier") for a in apps} else 1)
PY
then
  echo "ERROR: bundle id '$BUNDLE' is not installed on the device." >&2
  echo "       Refusing to install: a new id gets a new data container," >&2
  echo "       so the existing music library would not be in the app that" >&2
  echo "       launches. Installed ids:" >&2
  /usr/bin/python3 - "$INSTALLED_JSON" <<'PY' >&2
import json, sys
for a in json.load(open(sys.argv[1])).get("result", {}).get("apps", []):
    print("         " + str(a.get("bundleIdentifier")))
PY
  exit 1
fi

echo "Installing bundle id: $BUNDLE"
tries=0
until xcrun devicectl device install app --device "$DEVICE" "$APP"; do
  tries=$((tries + 1))
  [ "$tries" -ge "${AMR_INSTALL_TRIES:-120}" ] && { echo "ERROR: phone unreachable for $tries tries; build kept, rerun with --no-build" >&2; exit 1; }
  echo "Phone unreachable, trying again in 30 s (try $tries)"
  sleep 30
done
# Same bundle id + install (never uninstall): the Documents container is kept.
xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE" || true
echo "Done."
