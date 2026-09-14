#!/bin/bash
# Build -> sign (Ms Ruoyu Ma MUMYA32UL3 profile) -> install to Adam's iPhone 13.
# Usage: scripts/sign-install.sh [--no-build]
#   CONFIG=Debug scripts/sign-install.sh   (default Release)
# Requires: xcodebuild iOS platform installed; p12 imported into login keychain
# (if not: see "cert import" at the bottom of this script).
set -euo pipefail
PROJ=/Users/ab/Projects/AppleMusicReplica/AppleMusicReplica.xcodeproj
SCHEME=AppleMusicReplica
DD=/tmp/amr-device
CONFIG=${CONFIG:-Release}
PROFILE="/Users/ab/Downloads/1 - 00008110-001604603645A01E.mobileprovision"
IDENT=3BA3A9D0E92E56F982BA374B2DB9F459B07F8DCA   # iPhone Distribution: Ms Ruoyu Ma (MUMYA32UL3)
DEVICE=FF21BA15-09C3-540F-83CC-702FA21B0F90      # Adam iphone (iPhone 13)
BUNDLE=app.snow3181.lion5881

if [ "${1:-}" != "--no-build" ]; then
  xcodebuild -project "$PROJ" -scheme "$SCHEME" -configuration "$CONFIG" \
    -destination 'generic/platform=iOS' -derivedDataPath "$DD" build \
    CODE_SIGNING_ALLOWED=NO
fi
APP="$DD/Build/Products/${CONFIG}-iphoneos/AppleMusicReplica.app"

WORK=$(mktemp -d)
cp -R "$APP" "$WORK/"
cp "$PROFILE" "$WORK/AppleMusicReplica.app/embedded.mobileprovision"

# entitlements must carry application-identifier for manual signing
security cms -D -i "$WORK/AppleMusicReplica.app/embedded.mobileprovision" > "$WORK/profile.plist" 2>/dev/null
TEAM=$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.developer.team-identifier" "$WORK/profile.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c "Print :TeamIdentifier:0" "$WORK/profile.plist")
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
