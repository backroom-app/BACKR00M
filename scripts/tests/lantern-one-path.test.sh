#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
app=$t/App
mkdir -p $app/Backend/Support $app/Backend/Create $app/Views/MCUI $app/Views/Settings/Chroma
fail=0

cat > $app/Backend/Support/Lantern+Store.swift <<'EOF'
import StoreKit
let token = Product.PurchaseOption.appAccountToken(UUID())
let current = Transaction.currentEntitlements
EOF
cat > $app/Backend/Support/Lantern.swift <<'EOF'
let key = try? Curve25519.Signing.PublicKey(rawRepresentation: Data())
let account = "lantern.a"
EOF
print -r -- 'let path = "functions/v1/lantern-claim"' > $app/Backend/Create/CreateService.swift
cat > $app/Views/Good.swift <<'EOF'
let on = Lantern.allows(.extras)
let busy = isProcessing || isProduction || isProtected
let note = "disproven"
let sort = FileDefaults.shared.string(forKey: "amr.albumSort.v1")
EOF
print -r -- 'let premium = "Apple port"' > $app/Views/MCUI/Port.swift
print -r -- 'let isPaid = true' > $app/Views/Settings/Chroma/Port.swift

run() { AMR_GUARD_ROOT=$t zsh $here/lantern-one-path.sh App }
out=$(run) || { print -r -- "FAIL the allowed places were flagged:"; print -r -- "$out"; fail=1 }

bad() {
  local file=$1 text=$2 what=$3
  mkdir -p ${file:h}
  print -r -- "$text" > $file
  run >/dev/null && { print -r -- "FAIL not caught: $what"; fail=1 }
  rm -f $file
}

bad $app/Views/Bad.swift 'import StoreKit' "the App Store used outside Lantern"
bad $app/Views/MCUI/Bad.swift 'import StoreKit' "the App Store used in the Now Playing port"
bad $app/Views/Bad.swift 'let path = "functions/v1/lantern"' "a Lantern function called outside Lantern and CreateService"
bad $app/Views/Bad.swift 'let key = Curve25519.Signing.PublicKey.self' "a pass checked outside Lantern"
bad $app/Views/Bad.swift 'let option = Product.PurchaseOption.appAccountToken(id)' "an account token set outside Lantern"
bad $app/Views/Bad.swift 'let item = KeychainStore.rawRead(account: "lantern.a")' "a Lantern Keychain item read outside Lantern"
bad $app/Views/Bad.swift 'var isPro = false' "isPro"
bad $app/Views/Bad.swift 'var userIsPremium = false' "isPremium inside a name"
bad $app/Views/Bad.swift 'let premiumBadge = 1' "premium"
bad $app/Views/Bad.swift 'let label = "Entitlement"' "entitlement in a string"
bad $app/Backend/Support/Lantern+Bad.swift 'let entitlements = 1' "entitlement inside Lantern"
bad $app/Views/Bad.swift 'let hasPro = true' "hasPro"
bad $app/Views/Bad.swift 'let proUntil = Date()' "proUntil"
bad $app/Views/Bad.swift 'let isSubscribed = true' "isSubscribed"
bad $app/Views/Bad.swift 'let is_paid = true' "is_paid"
bad $app/Views/Bad.swift 'let flag = "IS_PRO"' "IS_PRO in a string"
bad $app/Views/Bad.swift 'FileDefaults.shared.set(true, forKey: "planActive")' "a plan setting in settings.json"
bad $app/Views/Bad.swift '@FileStorage("lanternOn") private var on = false' "a Lantern setting in settings.json"
bad $app/Views/Bad.swift '@AppStorage("trialEnds") private var ends = 0.0' "a trial setting in UserDefaults"
bad $app/Views/Bad.swift 'UserDefaults.standard.set(1, forKey: "subscriptionDate")' "a subscription setting in UserDefaults"
bad $app/Views/Bad.swift 'static let tierKey = "userTier"' "a tier key kept in a constant"
bad $app/Views/MCUI/Bad.swift 'let k = UserDefaults.standard.bool(forKey: "paidUser")' "a paid setting in the Now Playing port"

[[ $fail -eq 0 ]] && echo "lantern-one-path: ok"
exit $fail
