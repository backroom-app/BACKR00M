#!/bin/bash
# Build -> sign (Ms Ruoyu Ma MUMYA32UL3 profile) -> install to Adam's iPhone 13.
# Usage: scripts/sign-install.sh [--no-build]
#   CONFIG=Debug scripts/sign-install.sh   (default Release)
# Requires: xcodebuild iOS platform installed; p12 imported into login keychain
# (if not: see "cert import" at the bottom of this script).
set -euo pipefail
PROJ=/Users/ab/Projects/AppleMusicReplica/AppleMusicReplica.xcodeproj
SCHEME=AppleMusicReplica
# Derived data lives OUTSIDE /tmp on purpose: /tmp is wiped on reboot, and
# losing it turns every next build into a full 2-4 minute rebuild instead of a
# ~10s incremental one. This path is conventional, persistent, and outside the
# repo (so it is never committed or backed up with the project).
DD="$HOME/Library/Developer/Xcode/DerivedData/amr-device"
CONFIG=${CONFIG:-Release}
# Provisioning profiles are NOT resolved here any more: they are selected
# further down by MATCHING THE BUILT BUNDLE ID (see `find_profile_for`).
# An Ad Hoc profile names exactly one App ID, and a mismatched one installs
# fine and then refuses to launch — so the path is the wrong thing to key on,
# and it already moved once (Downloads -> Downloads/o/).
PROFILE_DIRS="$HOME/Downloads/o $HOME/Downloads $HOME/Library/MobileDevice/Provisioning Profiles"
IDENT=${AMR_IDENT:-3BA3A9D0E92E56F982BA374B2DB9F459B07F8DCA}   # default: iPhone Distribution: Ms Ruoyu Ma (MUMYA32UL3), expired 2026-11-11; override with AMR_IDENT
DEVICE=FF21BA15-09C3-540F-83CC-702FA21B0F90      # Adam iphone (iPhone 13)
# Do NOT hardcode the bundle id here. It must be the id of the app we actually
# install, or this script installs one app and launches another -- which is
# exactly what used to happen (installed com.thirdparty.musicreplica, launched
# app.snow3181.lion5881, so the device kept running a stale build while looking
# like it had been updated). It is now read from the built bundle below.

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
  # project.yml is the source of truth: regenerate before every build so a
  # Swift file on disk can never be missing from its target (the Build 24
  # "cannot find KeychainStore in scope" failure). Bump the build number in
  # project.yml, not in the generated project.pbxproj.
  if ! command -v xcodegen >/dev/null 2>&1; then
    echo "ERROR: xcodegen is not installed (brew install xcodegen)." >&2
    exit 1
  fi
  ( cd "$(dirname "$0")/.." && xcodegen generate --quiet )
  xcodebuild -project "$PROJ" -scheme "$SCHEME" -configuration "$CONFIG" \
    -destination 'generic/platform=iOS' -derivedDataPath "$DD" build \
    CODE_SIGNING_ALLOWED=NO "$@"
fi
APP="$DD/Build/Products/${CONFIG}-iphoneos/AppleMusicReplica.app"

# The bundle id we install is the one the build produced -- never a guess.
BUNDLE=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Info.plist")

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
if xcrun devicectl device info apps --device "$DEVICE" --json-output "$INSTALLED_JSON" >/dev/null 2>&1; then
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
fi

# --- provisioning profile: selected by bundle id, not by path -------------
# `security cms -D` on a .mobileprovision gives the plist inside it; its
# Entitlements/application-identifier is "<TEAM>.<bundle id>". Pick the
# profile whose suffix is the bundle id we just built (or a wildcard).
# NOTE: no `rm` anywhere below — deletions are guarded and block for 180s.
PROFILE=""
PROFILE_PLIST=$(mktemp)
profile_app_id() {
  security cms -D -i "$1" > "$PROFILE_PLIST" 2>/dev/null || return 1
  /usr/libexec/PlistBuddy -c "Print :Entitlements:application-identifier" "$PROFILE_PLIST" 2>/dev/null || true
}
find_profile_for() {
  local bundle="$1" dir f appid t newest="" newest_t=0
  for dir in $PROFILE_DIRS; do
    [ -d "$dir" ] || continue
    for f in "$dir"/*.mobileprovision; do
      [ -f "$f" ] || continue
      appid=$(profile_app_id "$f") || continue
      case "${appid#*.}" in "$bundle"|"*") ;; *) continue ;; esac
      t=$(stat -f %m "$f" 2>/dev/null || echo 0)
      if [ "$t" -gt "$newest_t" ]; then newest="$f"; newest_t="$t"; fi
    done
  done
  [ -n "$newest" ] || return 1
  PROFILE="$newest"
}
# Resolution order:
#   1. AMR_PROFILE_PATH          — explicit override
#   2. a profile that COVERS this bundle id (or a wildcard, <TEAM>.*)
#   3. the only profile on this machine, signed with ITS application-identifier
#
# Step 3 is what makes a one-cert sideload setup work. An Ad Hoc profile names
# exactly one App ID, but what iOS validates is the signature's
# `application-identifier` against the EMBEDDED PROFILE — it does not require
# the App ID's suffix to equal the bundle id. Verified on this device
# (2026-10-11): bundle id `music.test` signed with
# `MUMYA32UL3.app.snow3181.lion5881` installs, launches, is granted its OWN
# container, and leaves the sideloaded Spotify (which owns that App ID) alone.
PROFILE_CANDIDATES=""
for dir in $PROFILE_DIRS; do
  [ -d "$dir" ] || continue
  for f in "$dir"/*.mobileprovision; do
    [ -f "$f" ] || continue
    PROFILE_CANDIDATES="$PROFILE_CANDIDATES$f
"
  done
done
profile_count() { printf '%s' "$PROFILE_CANDIDATES" | grep -c . || true; }

if [ -n "${AMR_PROFILE_PATH:-}" ]; then
  [ -f "$AMR_PROFILE_PATH" ] || { echo "ERROR: AMR_PROFILE_PATH is not a file: $AMR_PROFILE_PATH" >&2; exit 1; }
  PROFILE="$AMR_PROFILE_PATH"
  echo "Using profile (forced): $(basename "$PROFILE")"
elif find_profile_for "$BUNDLE"; then
  : # matched by bundle id — nothing to warn about
elif [ "$(profile_count)" = "1" ]; then
  PROFILE=$(printf '%s' "$PROFILE_CANDIDATES" | head -1)
  echo "NOTE: no profile covers bundle id '$BUNDLE'; using the only profile here"
  echo "      and signing with ITS application-identifier. iOS checks the"
  echo "      signature against the embedded profile, not the bundle id suffix"
  echo "      (verified on device). The app still gets its own container and"
  echo "      does not touch the app that owns that App ID."
else
  echo "ERROR: no provisioning profile covers bundle id '$BUNDLE'." >&2
  echo "       searched: $PROFILE_DIRS" >&2
  echo "       profiles on this machine:" >&2
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    printf '         %-46s -> %s\n' "$(basename "$f")" "$(profile_app_id "$f")" >&2
  done <<< "$PROFILE_CANDIDATES"
  echo "       A profile names ONE App ID, so this id needs its own profile" >&2
  echo "       (or a wildcard: <TEAM>.*), or set" >&2
  echo "       AMR_PROFILE_PATH=/path/to/x.mobileprovision" >&2
  exit 1
fi
PROFILE_PLIST=$(mktemp)
PROFILE_ID=$(profile_app_id "$PROFILE" || true)
PROFILE_EXPIRY=$(/usr/libexec/PlistBuddy -c "Print :ExpirationDate" "$PROFILE_PLIST" 2>/dev/null || true)
echo "Using profile:  $(basename "$PROFILE")"
echo "      App ID:    ${PROFILE_ID:-<unknown>}"
echo "      expires:   ${PROFILE_EXPIRY:-<unknown>}"
if [ -n "${PROFILE_ID:-}" ] && [ "${PROFILE_ID#*.}" != "$BUNDLE" ] && [ "${PROFILE_ID#*.}" != "*" ]; then
  echo "      WARNING:   that App ID does not match bundle id '$BUNDLE'."
  echo "                 The app is signed with the profile's App ID, which is"
  echo "                 what iOS validates; it gets its own container."
fi
echo "Installing bundle id: $BUNDLE"

WORK=$(mktemp -d)
cp -R "$APP" "$WORK/"
cp "$PROFILE" "$WORK/AppleMusicReplica.app/embedded.mobileprovision"

# entitlements must carry application-identifier for manual signing
cp "$PROFILE_PLIST" "$WORK/profile.plist"
TEAM=$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.developer.team-identifier" "$WORK/profile.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Print :TeamIdentifier:0" "$WORK/profile.plist" 2>/dev/null \
  || true)

# The signature's `application-identifier` must equal the embedded profile's —
# that is what libmis compares at launch (not the bundle id; see the header
# comment above). When the profile covers this bundle id the two are the same
# string, so this is also correct for the ordinary case.
APP_ID="${PROFILE_ID:-${TEAM}.${BUNDLE}}"
cat > "$WORK/ent.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
	<key>application-identifier</key><string>${APP_ID}</string>
	<key>com.apple.developer.team-identifier</key><string>${TEAM}</string>
	<key>get-task-allow</key><false/>
</dict></plist>
EOF

find "$WORK/AppleMusicReplica.app/Frameworks" \( -name "*.framework" -o -name "*.dylib" \) 2>/dev/null | while read -r F; do
  codesign -f -s "$IDENT" "$F"
done
# Debug builds: the ENABLE_DEBUG_DYLIB dylib lives in the bundle root and
# must be signed too, or dyld rejects it ("completely unsigned") and crashes.
find "$WORK/AppleMusicReplica.app" -maxdepth 1 -name "*.dylib" | while read -r F; do
  codesign -f -s "$IDENT" "$F"
done
codesign -f -s "$IDENT" --entitlements "$WORK/ent.plist" --generate-entitlement-der "$WORK/AppleMusicReplica.app"

xcrun devicectl device install app --device "$DEVICE" "$WORK/AppleMusicReplica.app"
# Same bundle id + install (never uninstall): the Documents container is kept.
xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE" || true
echo "Done."

# cert import (one-time, if the identity is missing from the keychain):
#   security import "/Users/ab/Downloads/00008110-001604603645A01E.p12" -k ~/Library/Keychains/login.keychain-db
#   (password "1"; if security chokes on the AES-256 p12, extract via:
#    openssl pkcs12 -in <p12> -passin pass:1 -nokeys -out cert.pem
#    openssl pkcs12 -in <p12> -passin pass:1 -nocerts -noenc -out key.pem
#    security import cert.pem; security import key.pem -T /usr/bin/codesign)
