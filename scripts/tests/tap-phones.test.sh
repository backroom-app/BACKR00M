#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
no() { print -r -- "FAIL $1"; fail=1 }
svc=$(cat Backroom/Views/Social/TapShareService.swift)
sheet=$(cat Backroom/Views/Social/TapShareSheet.swift)
print -r -- "$svc" | grep -q 'session.accept(me: CreateService.shared.socialUserID' || no "what Tap Phones sends comes from TapShare.Session (Core), which sends no profile until both sides accept (owner, Dec 16)"
print -r -- "$svc" | grep -q 'send(session.received(message' || no "answers to the other phone come from TapShare.Session too"
print -r -- "$svc" | grep -qE 'mc\.send\(|\.send\(data' || no "messages go over MultipeerConnectivity"
[[ $(print -r -- "$svc" | grep -c 'try? mc.send(') == 1 ]] || no "one place sends to the other phone (TapShareService.send), so nothing skips the Core session"
print -r -- "$svc" | grep -q 'MCPeerID(displayName: tag)' || no "the phone is named by a random tag, never the device name"
print -r -- "$svc" | grep -q 'encryptionPreference: .required' || no "the link to the other phone is encrypted"
print -r -- "$svc" | grep -q 'supportsPreciseDistanceMeasurement' || no "UWB phones measure distance with Nearby Interaction"
print -r -- "$svc" | grep -q 'TapBluetooth(' || no "phones without UWB fall back to Bluetooth signal strength"
print -r -- "$sheet" | grep -q '.onAppear { if account.socialUserID != nil { tap.start() } }' || no "permissions are asked only when Tap Phones opens, never at launch"
print -r -- "$sheet" | grep -q '.onDisappear { tap.stop() }' || no "closing Tap Phones stops looking"
grep -rq 'TapShareService()' Backroom '--include=*.swift' '--exclude=TapShareSheet.swift' && no "only the Tap Phones sheet starts the service"
grep -q 'TapPhonesPill()' Backroom/Views/Social/SocialProfileCode.swift || no "your profile code sheet offers Tap Phones"
grep -q 'TapPhonesButton()' Backroom/Views/Social/SocialProfile.swift || no "Find Friends on Social offers Tap Phones"
for key in NSNearbyInteractionUsageDescription NSLocalNetworkUsageDescription NSBluetoothAlwaysUsageDescription NSBonjourServices; do
  grep -q "<key>$key</key>" Info.plist || no "Info.plist says why it asks: $key"
done
grep -q '_backroom-tap._tcp' Info.plist || no "the Bonjour service matches TapShare.serviceType"
grep -q 'static let serviceType = "backroom-tap"' Backroom/Core/Social/TapShare.swift || no "TapShare.serviceType is backroom-tap"
exit $fail
