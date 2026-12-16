#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
cp Backroom/PrivacyInfo.xcprivacy "$probe_root/PrivacyInfo.xcprivacy"
manifest=$probe_root/PrivacyInfo.xcprivacy
app=Backroom
fail=0
need() {
  local type=$1 why=$2 evidence=$3
  grep -rqE "$evidence" $app --include='*.swift' || return 0
  grep -q "<string>NSPrivacyCollectedDataType$type</string>" $manifest || { print -r -- "FAIL $manifest does not declare $type: $why"; fail=1 }
}
need ProductInteraction "counted plays and what you're playing go to Social" 'rest/v1/plays|listening_now|PlayShare'
need PhotosorVideos "profile photos are uploaded" 'avatar_path|avatars/'
need EmailsOrTextMessages "chats, replies and song comments are sent" 'rest/v1/messages|send_message|post_comment|SocialChat'
need Name "a display name is kept on the profile" 'display_name'
need DeviceID "a push token and the Pro device hash are sent" 'register_push_device|PushDevices'
need EmailAddress "sign-in uses an email address" 'auth/v1/otp'
plist=$(python3 - "$manifest" <<'PY'
import plistlib, sys
d = plistlib.load(open(sys.argv[1], 'rb'))
bad = [t.get('NSPrivacyCollectedDataType') for t in d.get('NSPrivacyCollectedDataTypes', [])
       if t.get('NSPrivacyCollectedDataTypeTracking') is not False or not t.get('NSPrivacyCollectedDataTypePurposes')]
print(' '.join(x or '?' for x in bad))
PY
)
[[ $? -eq 0 ]] || { print -r -- "FAIL $manifest is not a readable plist"; fail=1 }
[[ -z $plist ]] || { print -r -- "FAIL every collected type says it is not used for tracking and names its purpose: $plist"; fail=1 }
exit $fail
