#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
sheet=$app/Views/Settings/UnlockSheet.swift
shopFile=$app/Backend/Support/Lantern+Shop.swift
store=$app/Backend/Support/Lantern+Store.swift
create=$app/Views/Create/CreateView.swift
settings=$app/Views/Settings/BackendSettingsView.swift
clean=$app/Backend/Clean/CleanLibrary.swift
cleanSheet=$app/Views/NowPlaying/CleanSongSheet.swift
for id in backroom.lantern.month backroom.lantern.year backroom.lantern.keep; do
  grep -qF "\"$id\"" $store || { print -r -- "FAIL Lantern.plans does not name $id"; fail=1 }
  grep -qE "\"productID\" *: *\"$id\"" StoreKit/Backroom.storekit || { print -r -- "FAIL the StoreKit test file does not sell $id"; fail=1 }
done
grep -qF 'storeKitConfiguration: StoreKit/Backroom.storekit' project.yml || { print -r -- "FAIL the Backroom scheme does not run with the StoreKit test file"; fail=1 }
held=$(awk '/    private func readHeld\(\) async \{/,/^    }$/' $shopFile)
print -r -- "$held" | grep -qF 'for await result in Transaction.currentEntitlements' || { print -r -- "FAIL what the App Store holds is not read from its current entitlements"; fail=1 }
print -r -- "$held" | grep -qF 'holdsLive = LanternHolds.live(held, now: Date())' || { print -r -- "FAIL a held plan is judged without LanternHolds.live"; fail=1 }
show=$(awk '/    static func show\(_ moment: UnlockMoment\) \{/,/^    }$/' $sheet)
print -r -- "$show" | grep -qF 'guard LanternAsk.shows(moment, unlocked: Lantern.allows(.extras), askedAfterSignUp: asked) else { return }' \
  || { print -r -- "FAIL the plans sheet opens without LanternAsk.shows deciding from the signed pass"; fail=1 }
print -r -- "$show" | grep -qF 'if moment == .signedUp { FileDefaults.shared.set(true, forKey: UnlockSheetKey.askedAfterSignUp) }' \
  || { print -r -- "FAIL the after-sign-up sheet is not remembered, so it shows again"; fail=1 }
built=$(grep -rn 'UnlockSheet()' $app --include='*.swift' | grep -v "^$sheet:")
[[ -z $built ]] || { print -r -- "FAIL the plans sheet opens past UnlockSheet.show:"; print -r -- "$built"; fail=1 }
password=$(awk '/    private func submitPassword\(\) \{/,/^    }$/' $create)
print -r -- "$password" | grep -A3 -F 'switch try await service.signUp(email: address, password: password)' | grep -qF 'UnlockSheet.show(.signedUp)' \
  || { print -r -- "FAIL a password sign-up does not offer the plans"; fail=1 }
verify=$(awk '/    private func verify\(_ digits: String, for purpose: CodePurpose\) \{/,/^    }$/' $create)
print -r -- "$verify" | grep -qF 'askPlansAfterCode = purpose == .confirm || (purpose == .signIn && !signingIn)' || { print -r -- "FAIL an email-code or confirmed sign-up does not offer the plans"; fail=1 }
grep -qF '.sheet(item: $code, onDismiss: askPlansAfterSignUp)' $create || { print -r -- "FAIL the code sign-up offers the plans before its code sheet has gone"; fail=1 }
grep -qF 'UnlockSheet.show(.settings)' $settings || { print -r -- "FAIL Settings has no Plans row"; fail=1 }
grep -qF '"Plans": [' $settings || { print -r -- "FAIL Settings search does not find Plans"; fail=1 }
access=$(awk '/^enum CleanAccess \{/,/^}$/' $clean)
print -r -- "$access" | grep -qF 'LanternAsk.allows(debug: false) { Lantern.allows(.extras) }' || { print -r -- "FAIL cleaning songs is not gated by the signed pass in Release"; fail=1 }
grep -qF 'UnlockSheet.show(.feature(.cleanSongs))' $cleanSheet || { print -r -- "FAIL Clean Song while locked does not show the plans"; fail=1 }
prices=$(grep -nE '"[^"]*([€£¥]|[^(]\$)[0-9]|[0-9]\.99' $sheet)
[[ -z $prices ]] || { print -r -- "FAIL the plans sheet writes a price instead of the App Store's:"; print -r -- "$prices"; fail=1 }
grep -qF 'Button("Restore") { restore() }' $sheet || { print -r -- "FAIL the plans sheet has no Restore"; fail=1 }
exit $fail
