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
IDENT=3BA3A9D0E92E56F982BA374B2DB9F459B07F8DCA   # iPhone Distribution: Ms Ruoyu Ma (MUMYA32UL3)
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
  xcodebuild -project "$PROJ" -scheme "$SCHEME" -configuration "$CONFIG" \
    -destination 'generic/platform=iOS' -derivedDataPath "$DD" build \
    CODE_SIGNING_ALLOWED=NO "$@"
fi
APP="$DD/Build/Products/${CONFIG}-iphoneos/AppleMusicReplica.app"

# The bundle id we install is the one the build produced -- never a guess.
BUNDLE=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Info.plist")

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
if ! find_profile_for "$BUNDLE"; then
  echo "ERROR: no provisioning profile matches bundle id '$BUNDLE'." >&2
  echo "       searched: $PROFILE_DIRS" >&2
  echo "       profiles on this machine:" >&2
  for dir in $PROFILE_DIRS; do
    [ -d "$dir" ] || continue
    for f in "$dir"/*.mobileprovision; do
      [ -f "$f" ] || continue
      printf '         %-46s -> %s\n' "$(basename "$f")" "$(profile_app_id "$f")" >&2
    done
  done
  echo "       A profile names ONE App ID, so this id needs its own profile." >&2
  exit 1
fi
echo "Using profile: $(basename "$PROFILE")  [$(profile_app_id "$PROFILE")]"
# Decode the profile to a real file: PlistBuddy cannot read /dev/stdin reliably
# (it reports "Error Reading File" and, under `set -e`, silently aborts the whole
# install -- which is how a broken check once stopped the app being updated at
# all). Nothing here is allowed to abort the install.
security cms -D -i "$PROFILE" > "$PROFILE_PLIST" 2>/dev/null || true
PROFILE_ID=$(/usr/libexec/PlistBuddy -c "Print :Entitlements:application-identifier" \
  "$PROFILE_PLIST" 2>/dev/null || true)
echo "Installing bundle id: $BUNDLE"

WORK=$(mktemp -d)
cp -R "$APP" "$WORK/"
cp "$PROFILE" "$WORK/AppleMusicReplica.app/embedded.mobileprovision"

# entitlements must carry application-identifier for manual signing
cp "$PROFILE_PLIST" "$WORK/profile.plist"
TEAM=$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.developer.team-identifier" "$WORK/profile.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Print :TeamIdentifier:0" "$WORK/profile.plist" 2>/dev/null \
  || true)
cat > "$WORK/ent.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
	<key>application-identifier</key><string>${TEAM}.${BUNDLE}</string>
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
xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE" || true
echo "Done."

# cert import (one-time, if the identity is missing from the keychain):
#   security import "/Users/ab/Downloads/00008110-001604603645A01E.p12" -k ~/Library/Keychains/login.keychain-db
#   (password "1"; if security chokes on the AES-256 p12, extract via:
#    openssl pkcs12 -in <p12> -passin pass:1 -nokeys -out cert.pem
#    openssl pkcs12 -in <p12> -passin pass:1 -nocerts -noenc -out key.pem
#    security import cert.pem; security import key.pem -T /usr/bin/codesign)
