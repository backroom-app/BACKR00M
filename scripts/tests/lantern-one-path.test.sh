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
let result = try await product.purchase(options: [token])
let outcome: Product.PurchaseResult? = nil
EOF
cat > $app/Backend/Support/Lantern.swift <<'EOF'
let key = try? Curve25519.Signing.PublicKey(rawRepresentation: Data())
let account = "lantern.a"
EOF
print -r -- 'let path = "functions/v1/lantern-claim"' > $app/Backend/Create/CreateService.swift
cat > $app/Views/Good.swift <<'EOF'
let on = Lantern.allows(.extras)
if Lantern.allows(.extras) { show() }
guard Lantern.allows(.extras) else { return }
let busy = isProcessing || isProduction || isProtected
let note = "disproven"
let sort = FileDefaults.shared.string(forKey: "amr.albumSort.v1")
let more = progress + product.count + protocolName.count + important
private var subscription: AnyCancellable?
let home = URL(string: "https://example.com/a") // paid
let edge = frontier
let label = "Done" + Lantern.name + "Open"
let quoted = "say \"hi\" to the band"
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

bad $app/Views/Bad.swift 'FileDefaults.shared.set(Lantern.allows(.extras), forKey: "amr.extras.v1")' "an allowed answer saved in settings.json"
bad $app/Views/Bad.swift 'UserDefaults.standard.set(Lantern.allows(.extras), forKey: "x")' "an allowed answer saved in UserDefaults"
bad $app/Views/Bad.swift 'enum Cache { static var on = Lantern.allows(.extras) }' "an allowed answer kept in a static"
bad $app/Views/Bad.swift 'static let on: Bool = Lantern.allows(.extras)' "an allowed answer kept in a static let"
bad $app/Views/Bad.swift '@State private var on = Lantern.allows(.extras)' "an allowed answer kept in view state"
bad $app/Views/Bad.swift '@Published var on = Lantern.allows(.extras)' "an allowed answer kept in a published value"
bad $app/Views/Bad.swift 'lazy var on = Lantern.allows(.extras)' "an allowed answer kept in a lazy var"
bad $app/Views/Bad.swift 'KeychainStore.rawSave(String(Lantern.allows(.extras)), account: "x")' "an allowed answer saved in the Keychain"
bad $app/Views/Bad.swift 'try Data([Lantern.allows(.extras) ? 1 : 0]).write(to: url)' "an allowed answer written to a file"
bad $app/Views/Bad.swift 'let userIsPro = true' "isPro at the end of a name"
bad $app/Views/Bad.swift 'let userisPro = true' "Pro after lowercase letters"
bad $app/Views/Bad.swift 'var proUser = 1' "pro at the start of a name"
bad $app/Views/Bad.swift 'let proExpiry = 0' "proExpiry"
bad $app/Views/Bad.swift 'let name = "Backroom Pro"' "Pro in a string"
bad $app/Views/Bad.swift 'var trialEnds = 0' "trial"
bad $app/Views/Bad.swift 'let trials = 2' "trials"
bad $app/Views/Bad.swift 'let tier = 1' "tier"
bad $app/Views/Bad.swift 'let user_tiers = 1' "tiers after an underscore"
bad $app/Views/Bad.swift 'var purchased = false' "purchased"
bad $app/Views/Bad.swift 'let hasPurchase = false' "purchase inside a name"
bad $app/Views/Bad.swift 'let purchases = [1]' "purchases"
bad $app/Views/Bad.swift 'let paidUntil = Date()' "paidUntil"
bad $app/Views/Bad.swift 'let subscriberSince = Date()' "subscriber"
bad $app/Views/Bad.swift 'let subscribers = 1' "subscribers"
bad $app/Views/Bad.swift 'let wasSubscribed = true' "subscribed inside a name"
bad $app/Views/Bad.swift 'let PREMIUM_PLAN = 1' "PREMIUM in capitals"
bad $app/Views/Bad.swift 'let item = product.purchase(options: [])' "a purchase made outside Lantern"
bad $app/Views/Bad.swift 'let outcome: Product.PurchaseResult? = nil' "a purchase result outside Lantern"
bad $app/Backend/Support/Lantern+Bad.swift 'let paid = true' "paid inside Lantern"
bad $app/Views/Bad.swift 'import class StoreKit.SKPaymentQueue' "import class StoreKit"
bad $app/Views/Bad.swift 'import struct StoreKit.Product' "import struct StoreKit"
bad $app/Views/Bad.swift 'import enum StoreKit.VerificationResult' "import enum StoreKit"
bad $app/Views/Bad.swift 'import  StoreKit' "import StoreKit with two spaces"
bad $app/Views/Bad.swift '@preconcurrency import StoreKit' "@preconcurrency import StoreKit"
bad $app/Views/Bad.swift '@_exported import StoreKit' "@_exported import StoreKit"
bad $app/Views/Bad.swift '  import StoreKit.SKProduct' "an indented import of part of StoreKit"
bad $app/Views/Bad.swift 'import StoreKitTest' "StoreKitTest"
bad $app/Views/Bad.swift 'let path = "functions/v1/" + "lantern-claim"' "a Lantern function name built from pieces"
bad $app/Views/Bad.swift 'let fn = "LANTERN-claim"' "a Lantern function name in capitals"
bad $app/Views/Bad.swift 'let path = "functions/v1/" + "lantern"' "the pass function name built from pieces"
bad $app/Views/Bad.swift 'let path = "a" + "b\"lantern"' "a Lantern name after an escaped quote"

[[ $fail -eq 0 ]] && echo "lantern-one-path: ok"
exit $fail
