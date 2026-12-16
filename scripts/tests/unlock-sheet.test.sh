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
plan=$app/Backend/Support/LanternPlan.swift
held=$(awk '/    private static func held\(\) async -> \[PlanState.Held\] \{/,/^        }$/' $plan)
print -r -- "$held" | grep -qF 'for await result in Transaction.currentEntitlements' || { print -r -- "FAIL what the App Store holds is not read from its current entitlements"; fail=1 }
grep -qF 'readHeld' $shopFile && { print -r -- "FAIL LanternShop reads the App Store's holdings itself instead of Lantern.Plan"; fail=1 }
grep -qF 'await Lantern.Plan.shared.refresh()' $shopFile || { print -r -- "FAIL the plans sheet does not ask Lantern.Plan again after buying or restoring"; fail=1 }
body=$(awk '/    var body: some View \{/,/^    }$/' $sheet)
print -r -- "$body" | grep -A2 -F 'if Lantern.allows(.extras) {' | grep -qF '} else if plan.active {' \
  || { print -r -- "FAIL a plan held without the pass does not show the waiting-for-server row"; fail=1 }
print -r -- "$body" | grep -qF 'Backroom unlocks as soon as it reaches its server.' || { print -r -- "FAIL the waiting-for-server row is gone"; fail=1 }
show=$(awk '/    static func show\(_ moment: UnlockMoment\) \{/,/^    }$/' $sheet)
print -r -- "$show" | grep -qF 'let unlocked = Lantern.allows(.extras) || Lantern.Plan.shared.active' \
  || { print -r -- "FAIL the plans sheet asks a pass holder or a plan holder to pay"; fail=1 }
print -r -- "$show" | grep -qF 'guard LanternAsk.shows(moment, unlocked: unlocked, askedAfterSignUp: asked) else { return }' \
  || { print -r -- "FAIL the plans sheet opens without LanternAsk.shows deciding"; fail=1 }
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
grep -qF 'detail: Lantern.allows(.extras) ? "Unlocked" : plan.active ? "Active" : "Free"' $settings || { print -r -- "FAIL the Plans row does not say a held plan is active"; fail=1 }
grep -qF 'UnlockSheet.show(.settings)' $settings || { print -r -- "FAIL Settings has no Plans row"; fail=1 }
grep -qF '"Plans": [' $settings || { print -r -- "FAIL Settings search does not find Plans"; fail=1 }
access=$(awk '/^enum CleanAccess \{/,/^}$/' $clean)
print -r -- "$access" | grep -qF 'LanternAsk.allows(debug: false) { Lantern.allows(.extras) }' || { print -r -- "FAIL cleaning songs is not gated by the signed pass in Release"; fail=1 }
grep -qF 'UnlockSheet.show(.feature(.cleanSongs))' $cleanSheet || { print -r -- "FAIL Clean Song while locked does not show the plans"; fail=1 }
prices=$(grep -nE '"[^"]*([€£¥]|[^(]\$)[0-9]|[0-9]\.99' $sheet)
[[ -z $prices ]] || { print -r -- "FAIL the plans sheet writes a price instead of the App Store's:"; print -r -- "$prices"; fail=1 }
grep -qF 'Button("Restore") { restore() }' $sheet || { print -r -- "FAIL the plans sheet has no Restore"; fail=1 }
exit $fail
