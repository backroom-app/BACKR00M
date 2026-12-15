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
for await intent in PurchaseIntent.intents { _ = intent }
let when = transaction.purchaseDate
let first = transaction.originalPurchaseDate
let info: Product.SubscriptionInfo? = product.subscription
let group = transaction.subscriptionGroupID
let period: Product.SubscriptionPeriod? = info?.subscriptionPeriod
let sheet = view.manageSubscriptionsSheet(isPresented: shown)
EOF
cat > $app/Backend/Support/Lantern.swift <<'EOF'
let key = try? Curve25519.Signing.PublicKey(rawRepresentation: Data())
let account = "lantern.a"
EOF
print -r -- 'let path = "functions/v1/lantern-claim"' > $app/Backend/Create/CreateService.swift
cat > $app/Views/Good.swift <<'EOF'
func check() {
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
}
struct Extras {
    static var canExport: Bool { Lantern.allows(.extras) }
    var on: Bool { Lantern.allows(.extras) }
    var asked: Bool {
        Lantern.allows(.extras)
    }
    func save(url: URL, data: Data) throws {
        let on = Lantern.allows(.extras)
        if on { try data.write(to: url) }
        FileDefaults.shared.set(other, forKey: "amr.other.v1")
    }
}
let earbuds = "AirPods Pro"
let codec = "ProRes 422"
let screen = "ProMotion"
let note = """
plain words, a project and its progress
"""
struct Asks {
    let action = Action { Lantern.allows(.extras) }
    let button = Action(title: "Go") { Lantern.allows(.extras) }
    let ask: () -> Bool = { Lantern.allows(.extras) }
    var on = false { didSet { if on && !Lantern.allows(.extras) { on = false } } }
    var off = true {
        willSet {
            if newValue && !Lantern.allows(.extras) { show(newValue) }
        }
    }
    func check(on: Bool = Lantern.allows(.extras)) -> Bool {
        if on == Lantern.allows(.extras) { return true }
        show(Lantern.allows(.extras))
        let later: Bool
            = Lantern.allows(.extras)
        return later && Lantern.allows(.extras)
    }
    mutating func store() {
        action = {
            Lantern.allows(.extras)
        }
        on = false
        let copy = Lantern.allows(.extras)
        show(copy)
    }
}
struct Wheel<T> where T == Int {
    var on: Bool { Lantern.allows(.extras) }
    func spin() -> Bool { Lantern.allows(.extras) }
}
func later() {
    // a """ in a comment
    if Lantern.allows(.extras) { show() }
}
final class Feed {
    private var subscriptions = Set<AnyCancellable>()
    func start() {
        feed.sink { _ in }.store(in: &subscriptions)
        subscription = manager.$jobs.sink { _ in }
        let value = object.objectForKeyedSubscript("x")
    }
}
func blocks() {
    if Lantern.allows(.extras) { var shown = false; shown = true; show(shown) }
    if Lantern.allows(.extras) {
        let open = true
        show(open)
        if open == true { show() }
    }
    if Lantern.allows(.extras) {
        Task { var done = false; done = true; show(done) }
    }
    if on { shown = true }
    if Lantern.allows(.extras) { show() }
    shown = true
    let (on, x) = (Lantern.allows(.extras), 1)
    show(on, x)
    /* import StoreKit is not used here */
    let w = 1
}
func gated() {
    guard Lantern.allows(.extras) else { return }
    let open = true
    show(open)
}
EOF
print -r -- 'let premium = "Apple port"' > $app/Views/MCUI/Port.swift
print -r -- 'let isPaid = true' > $app/Views/Settings/Chroma/Port.swift

run() { AMR_GUARD_ROOT=$t zsh $here/lantern-one-path.sh App }
out=$(run) || { print -r -- "FAIL the allowed places were flagged:"; print -r -- "$out"; fail=1 }

k_import='(any import of StoreKit'
k_calls='call the Lantern server functions'
k_names='name the Lantern server functions'
k_passes='Passes are checked only'
k_token='account token is set only'
k_items='Keychain items are named only'
k_fresh='asked fresh every time'
k_stored='never the value of a stored property'
k_assigned='never assigned to an existing name'
k_words='never names the paid plan (isPro'
k_pieces='not even as part of a name'
k_setting='Plan state is never a setting'

bad() {
  local file=$1 text=$2 what=$3 check=$4
  mkdir -p ${file:h}
  print -r -- "$text" > $file
  run | awk -v check="$check" -v hit="${file#$t/}:" '
    index($0, hit) == 1 { if (under) found = 1; next }
    { under = index($0, check) > 0 }
    END { exit !found }' || { print -r -- "FAIL not caught by its own check ($check): $what"; fail=1 }
  rm -f $file
}

bad $app/Views/Bad.swift 'import StoreKit' "the App Store used outside Lantern" $k_import
bad $app/Views/MCUI/Bad.swift 'import StoreKit' "the App Store used in the Now Playing port" $k_import
bad $app/Views/Bad.swift 'let path = "functions/v1/lantern"' "a Lantern function called outside Lantern and CreateService" $k_calls
bad $app/Views/Bad.swift 'let key = Curve25519.Signing.PublicKey.self' "a pass checked outside Lantern" $k_passes
bad $app/Views/Bad.swift 'let option = Product.PurchaseOption.appAccountToken(id)' "an account token set outside Lantern" $k_token
bad $app/Views/Bad.swift 'let item = KeychainStore.rawRead(account: "lantern.a")' "a Lantern Keychain item read outside Lantern" $k_items
bad $app/Views/Bad.swift 'var isPro = false' "isPro" $k_words
bad $app/Views/Bad.swift 'var userIsPremium = false' "isPremium inside a name" $k_words
bad $app/Views/Bad.swift 'let premiumBadge = 1' "premium" $k_words
bad $app/Views/Bad.swift 'let label = "Entitlement"' "entitlement in a string" $k_words
bad $app/Backend/Support/Lantern+Bad.swift 'let entitlements = 1' "entitlement inside Lantern" $k_words
bad $app/Views/Bad.swift 'let hasPro = true' "hasPro" $k_words
bad $app/Views/Bad.swift 'let proUntil = Date()' "proUntil" $k_words
bad $app/Views/Bad.swift 'let isSubscribed = true' "isSubscribed" $k_words
bad $app/Views/Bad.swift 'let is_paid = true' "is_paid" $k_words
bad $app/Views/Bad.swift 'let flag = "IS_PRO"' "IS_PRO in a string" $k_words
bad $app/Views/Bad.swift 'FileDefaults.shared.set(true, forKey: "planActive")' "a plan setting in settings.json" $k_setting
bad $app/Views/Bad.swift '@FileStorage("lanternOn") private var on = false' "a Lantern setting in settings.json" $k_setting
bad $app/Views/Bad.swift '@AppStorage("trialEnds") private var ends = 0.0' "a trial setting in UserDefaults" $k_setting
bad $app/Views/Bad.swift 'UserDefaults.standard.set(1, forKey: "subscriptionDate")' "a subscription setting in UserDefaults" $k_setting
bad $app/Views/Bad.swift 'static let tierKey = "userTier"' "a tier key kept in a constant" $k_setting
bad $app/Views/MCUI/Bad.swift 'let k = UserDefaults.standard.bool(forKey: "paidUser")' "a paid setting in the Now Playing port" $k_setting

bad $app/Views/Bad.swift 'FileDefaults.shared.set(Lantern.allows(.extras), forKey: "amr.extras.v1")' "an allowed answer saved in settings.json" $k_fresh
bad $app/Views/Bad.swift 'UserDefaults.standard.set(Lantern.allows(.extras), forKey: "x")' "an allowed answer saved in UserDefaults" $k_fresh
bad $app/Views/Bad.swift 'enum Cache { static var on = Lantern.allows(.extras) }' "an allowed answer kept in a static" $k_fresh
bad $app/Views/Bad.swift 'static let on: Bool = Lantern.allows(.extras)' "an allowed answer kept in a static let" $k_fresh
bad $app/Views/Bad.swift '@State private var on = Lantern.allows(.extras)' "an allowed answer kept in view state" $k_fresh
bad $app/Views/Bad.swift '@Published var on = Lantern.allows(.extras)' "an allowed answer kept in a published value" $k_fresh
bad $app/Views/Bad.swift 'lazy var on = Lantern.allows(.extras)' "an allowed answer kept in a lazy var" $k_fresh
bad $app/Views/Bad.swift 'KeychainStore.rawSave(String(Lantern.allows(.extras)), account: "x")' "an allowed answer saved in the Keychain" $k_fresh
bad $app/Views/Bad.swift 'try Data([Lantern.allows(.extras) ? 1 : 0]).write(to: url)' "an allowed answer written to a file" $k_fresh
bad $app/Views/Bad.swift 'let userIsPro = true' "isPro at the end of a name" $k_pieces
bad $app/Views/Bad.swift 'let userisPro = true' "Pro after lowercase letters" $k_pieces
bad $app/Views/Bad.swift 'var proUser = 1' "pro at the start of a name" $k_pieces
bad $app/Views/Bad.swift 'let proExpiry = 0' "proExpiry" $k_pieces
bad $app/Views/Bad.swift 'let name = "Backroom Pro"' "Pro in a string" $k_pieces
bad $app/Views/Bad.swift 'var trialEnds = 0' "trial" $k_pieces
bad $app/Views/Bad.swift 'let trials = 2' "trials" $k_pieces
bad $app/Views/Bad.swift 'let tier = 1' "tier" $k_pieces
bad $app/Views/Bad.swift 'let user_tiers = 1' "tiers after an underscore" $k_pieces
bad $app/Views/Bad.swift 'var purchased = false' "purchased" $k_pieces
bad $app/Views/Bad.swift 'let hasPurchase = false' "purchase inside a name" $k_pieces
bad $app/Views/Bad.swift 'let purchases = [1]' "purchases" $k_pieces
bad $app/Views/Bad.swift 'let paidUntil = Date()' "paidUntil" $k_pieces
bad $app/Views/Bad.swift 'let subscriberSince = Date()' "subscriber" $k_pieces
bad $app/Views/Bad.swift 'let subscribers = 1' "subscribers" $k_pieces
bad $app/Views/Bad.swift 'let wasSubscribed = true' "subscribed inside a name" $k_pieces
bad $app/Views/Bad.swift 'let PREMIUM_PLAN = 1' "PREMIUM in capitals" $k_words
bad $app/Views/Bad.swift 'let item = product.purchase(options: [])' "a purchase made outside Lantern" $k_pieces
bad $app/Views/Bad.swift 'let outcome: Product.PurchaseResult? = nil' "a purchase result outside Lantern" $k_pieces
bad $app/Backend/Support/Lantern+Bad.swift 'let paid = true' "paid inside Lantern" $k_pieces
bad $app/Views/Bad.swift 'import class StoreKit.SKPaymentQueue' "import class StoreKit" $k_import
bad $app/Views/Bad.swift 'import struct StoreKit.Product' "import struct StoreKit" $k_import
bad $app/Views/Bad.swift 'import enum StoreKit.VerificationResult' "import enum StoreKit" $k_import
bad $app/Views/Bad.swift 'import  StoreKit' "import StoreKit with two spaces" $k_import
bad $app/Views/Bad.swift '@preconcurrency import StoreKit' "@preconcurrency import StoreKit" $k_import
bad $app/Views/Bad.swift '@_exported import StoreKit' "@_exported import StoreKit" $k_import
bad $app/Views/Bad.swift '  import StoreKit.SKProduct' "an indented import of part of StoreKit" $k_import
bad $app/Views/Bad.swift 'import StoreKitTest' "StoreKitTest" $k_import
bad $app/Views/Bad.swift 'let path = "functions/v1/" + "lantern-claim"' "a Lantern function name built from pieces" $k_names
bad $app/Views/Bad.swift 'let fn = "LANTERN-claim"' "a Lantern function name in capitals" $k_names
bad $app/Views/Bad.swift 'let path = "functions/v1/" + "lantern"' "the pass function name built from pieces" $k_names
bad $app/Views/Bad.swift 'let path = "a" + "b\"lantern"' "a Lantern name after an escaped quote" $k_names
bad $app/Views/Bad.swift 'internal import StoreKit' "internal import StoreKit" $k_import
bad $app/Views/Bad.swift 'public import StoreKit' "public import StoreKit" $k_import
bad $app/Views/Bad.swift 'package import StoreKit' "package import StoreKit" $k_import
bad $app/Views/Bad.swift 'private import StoreKit' "private import StoreKit" $k_import
bad $app/Views/Bad.swift 'fileprivate import StoreKit' "fileprivate import StoreKit" $k_import
bad $app/Views/Bad.swift '@preconcurrency internal import StoreKit' "@preconcurrency internal import StoreKit" $k_import
bad $app/Views/Bad.swift '@_spi(Private) import StoreKit' "@_spi(Private) import StoreKit" $k_import
bad $app/Views/Bad.swift '@_spi(Private) public import struct StoreKit.Product' "@_spi(Private) public import struct StoreKit" $k_import
bad $app/Views/Bad.swift 'import Foundation; import StoreKit' "import StoreKit after another import on one line" $k_import
bad $app/Views/Bad.swift 'import Foundation;import StoreKit' "import StoreKit right after a semicolon" $k_import
bad $app/Views/Bad.swift $'let path = """\nlantern-claim\n"""' "a Lantern function name inside a multi-line string" $k_names
bad $app/Views/Bad.swift $'let body = #"""\ncall lantern now\n"""#' "a Lantern name inside a raw multi-line string" $k_names
bad $app/Views/Bad.swift $'let text = """\n  first line\n  then LANTERN-claim"""' "a Lantern name on the closing line of a multi-line string" $k_names
bad $app/Views/Bad.swift $'enum Cache {\n    static var on: Bool =\n        Lantern.allows(.extras)\n}' "an allowed answer kept in a static, on the next line" $k_stored
bad $app/Views/Bad.swift $'final class Model {\n    var on = Lantern.allows(.extras)\n}' "an allowed answer kept in a stored property" $k_stored
bad $app/Views/Bad.swift $'@Observable final class Model {\n    var on: Bool =\n        Lantern.allows(.extras)\n}' "an allowed answer kept in an observable model, on the next line" $k_stored
bad $app/Views/Bad.swift $'struct Screen: View {\n    @StateObject private var model = Model(on: Lantern.allows(.extras))\n    var body: some View { Text("") }\n}' "an allowed answer passed into kept view state" $k_stored
bad $app/Views/Bad.swift $'extension Model {\n    static let on = Lantern.allows(.extras)\n}' "an allowed answer kept in a static let of an extension" $k_stored
bad $app/Views/Bad.swift 'let on = Lantern.allows(.extras)' "an allowed answer kept in a global" $k_stored
bad $app/Views/Bad.swift $'func save() {\n    let on = Lantern.allows(.extras)\n    FileDefaults.shared.set(on, forKey: "amr.extras.v1")\n}' "an allowed answer saved in settings.json one line later" $k_stored
bad $app/Views/Bad.swift $'func save(defaults: UserDefaults) {\n    let on = Lantern.allows(.extras)\n    let other = 1\n    defaults.set(on, forKey: "x")\n}' "an allowed answer saved with .set( two lines later" $k_stored
bad $app/Views/Bad.swift 'let name = "AirPods Pro Plan Pro"' "Pro next to an allowed product name" $k_pieces
bad $app/Views/Bad.swift 'let purchaseDate = Date()' "purchaseDate outside Lantern" $k_pieces
bad $app/Backend/Support/Lantern+Bad.swift 'let purchaseCount = 1' "purchase inside Lantern beyond the StoreKit names" $k_pieces

bad $app/Views/Bad.swift $'final class M: ObservableObject {\n    @Published var on = false\n    func load() { on = Lantern.allows(.extras) }\n}' "an allowed answer assigned to a published property in a method" $k_assigned
bad $app/Views/Bad.swift $'final class M {\n    var on = false\n    init() { self.on = Lantern.allows(.extras) }\n}' "an allowed answer assigned to self.on in an init" $k_assigned
bad $app/Views/Bad.swift $'struct V: View {\n    @State private var on = false\n    init() { _on = State(initialValue: Lantern.allows(.extras)) }\n    var body: some View { Text("") }\n}' "an allowed answer put into view state storage (_on = State(initialValue:))" $k_assigned
bad $app/Views/Bad.swift $'func load(model: Model) {\n    model.state.on = Lantern.allows(.extras)\n}' "an allowed answer assigned to x.y" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    let on = Lantern.allows(.extras)\n    Saved.flag = on\n}' "a local holding the answer copied into a static" $k_assigned
bad $app/Views/Bad.swift $'final class M {\n    var on = false\n    func load() { let on = Lantern.allows(.extras); self.on = on }\n}' "a local holding the answer copied into a property on the same line" $k_assigned
bad $app/Views/Bad.swift $'struct V: View {\n    @State private var on = false\n    var body: some View { Text("").onAppear { on = Lantern.allows(.extras) } }\n}' "an allowed answer assigned to view state in onAppear" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    var on = false\n    on = Lantern.allows(.extras)\n}' "an allowed answer assigned to an existing local" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    self.on =\n        Lantern.allows(.extras)\n}' "an allowed answer assigned on the next line" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    self.on = Lantern\n        .allows(.extras)\n}' "an allowed answer assigned, split after Lantern" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    on = on || Lantern.allows(.extras)\n}' "an allowed answer folded into an existing name" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    // a """ in a comment\n    self.on = Lantern.allows(.extras)\n}' "an allowed answer assigned after a comment holding three quotes" $k_assigned
bad $app/Views/Bad.swift $'final class M {\n    var on: Bool\n        = Lantern.allows(.extras)\n}' "an allowed answer kept in a stored property, = on the next line" $k_stored
bad $app/Views/Bad.swift $'enum Saved {\n    static let on = Lantern\n        .allows(.extras)\n}' "an allowed answer kept in a static let, split after Lantern" $k_stored
bad $app/Views/Bad.swift $'struct S<T> where T == Int {\n    let on = Lantern.allows(.extras)\n}' "an allowed answer kept in a stored property of a generic type with a where clause" $k_stored
bad $app/Views/Bad.swift 'let on = [1].map { _ in Lantern.allows(.extras) }.first' "an allowed answer kept in a global by a closure run once" $k_stored
bad $app/Views/Bad.swift $'final class M {\n    let on = Task { Lantern.allows(.extras) }\n}' "an allowed answer kept by a Task that runs once" $k_stored
bad $app/Views/Bad.swift $'func show() {\n    // a """ in a comment\n    let path = "lantern-claim"\n}' "a Lantern name in a string after a comment holding three quotes" $k_names

k_modifiers='view modifiers'
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) { on = true }\n}' "an allowed answer kept by setting true inside if Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) {\n        model.on = false\n    }\n}' "an allowed answer kept by setting false on the next line" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) { on.toggle() }\n}' "an allowed answer kept by toggle() inside if Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) {\n        set(&on)\n    }\n}' "an allowed answer kept through an inout argument inside if Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if !Lantern.allows(.extras) { self.locked = true }\n}' "an allowed answer kept inside if !Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if ready && Lantern.allows(.extras) {\n        show()\n        Saved.on = true\n    }\n}' "an allowed answer kept two lines into a block with a longer condition" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    switch Lantern.allows(.extras) {\n    case true: on = true\n    default: break\n    }\n}' "an allowed answer kept inside switch Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) {\n        Task { @MainActor in self.on = true }\n    }\n}' "an allowed answer kept inside a Task closure in an if Lantern.allows block" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) {\n        DispatchQueue.main.async {\n            unlocked = true\n        }\n    }\n}' "an allowed answer kept inside a closure on the next lines of an if Lantern.allows block" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    if Lantern.allows(.extras) {\n        withAnimation { on.toggle() }\n    }\n}' "an allowed answer kept by toggle() inside withAnimation in an if Lantern.allows block" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    guard Lantern.allows(.extras) else { return }\n    unlocked = true\n}' "an allowed answer kept on the line after guard Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    guard ready, Lantern.allows(.extras) else {\n        return\n    }\n    show()\n    self.on = true\n}' "an allowed answer kept two lines after a guard Lantern.allows whose else spans lines" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    guard Lantern.allows(.extras) else { return }\n    Task { model.on.toggle() }\n}' "an allowed answer kept by toggle() in a closure after guard Lantern.allows" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    seen.append(Lantern.allows(.extras))\n}' "an allowed answer appended to a list" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    flags.insert(Lantern.allows(.extras), at: 0)\n}' "an allowed answer inserted into a list" $k_assigned
bad $app/Views/Bad.swift $'func load() {\n    let (on, x) = (Lantern.allows(.extras), 1)\n    Saved.flag = on\n}' "a tuple local holding the answer copied into a static" $k_assigned
bad $app/Views/Bad.swift 'let (on, x) = (Lantern.allows(.extras), 1)' "an allowed answer kept in a tuple global" $k_stored
bad $app/Views/Bad.swift $'final class M {\n    let (on, count) = (Lantern.allows(.extras), 0)\n}' "an allowed answer kept in a tuple stored property" $k_stored
bad $app/Views/Bad.swift '/* x */ import StoreKit' "import StoreKit after a block comment" $k_import
bad $app/Views/Bad.swift $'/* a\n   b */ import StoreKit' "import StoreKit after a block comment over two lines" $k_import
bad $app/Views/Bad.swift 'import /* x */ StoreKit' "a block comment between import and StoreKit" $k_import
bad $app/Views/Bad.swift $'import\n    StoreKit' "import and StoreKit on two lines" $k_import
bad $app/Views/Bad.swift $'import struct\n    StoreKit.Product' "import struct and StoreKit on two lines" $k_import
bad $app/Views/Bad.swift $'@preconcurrency import\n// a comment\nStoreKit' "import and StoreKit with a comment line between" $k_import
bad $app/Views/Bad.swift 'let subscriptionEnds = Date()' "subscription inside a longer name" $k_pieces
bad $app/Views/Bad.swift 'var hasSubscription = false' "Subscription at the end of a name" $k_pieces
bad $app/Views/Bad.swift 'struct Subscription {}' "a type named Subscription" $k_pieces
bad $app/Backend/Support/Lantern+Bad.swift 'let subscriptionEnds = 1' "subscription in a name inside Lantern beyond StoreKit's names" $k_pieces
bad $app/Views/Bad.swift 'let sheet = Text("").manageSubscriptionsSheet(isPresented: $shown)' "the App Store's manage sheet outside Lantern" $k_modifiers
bad $app/Views/Bad.swift 'let sheet = view.refundRequestSheet(for: id, isPresented: $shown)' "the App Store's refund sheet outside Lantern" $k_modifiers
bad $app/Views/Bad.swift $'let view = Text("")\n    .offerCodeRedemption(isPresented: $shown)' "the App Store's offer code sheet on the next line" $k_modifiers

[[ $fail -eq 0 ]] && echo "lantern-one-path: ok"
exit $fail
