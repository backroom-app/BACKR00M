# Plans sheet (the Pro paywall), Dec 16

Branch `claude/r6-pro` (from claude/build-dec14 3b3a4b7). The manager session merges it. Written on Linux, not compiled for iOS.

## Done
- `UnlockSheet` (Views/Settings/UnlockSheet.swift), from the "Backroom Pro paywall mockup" (https://claude.ai/artifact/1yQPDiPGCg4SyREZkk6Lzx, boards 1, 2 and 5). It has:
  - the group name, the Monthly / Yearly switch (save N%, worked out from the App Store prices)
  - plan rows (renewing plan and Lifetime), the button and its fine print
  - Compare Features (`UnlockCompareView`), Restore, Terms and Privacy
- When it shows (`UnlockSheet.show`, rules in `LanternAsk`):
  - once after a sign-up (CreateView, password, or email code once its sheet has closed)
  - always from Settings › Plans
  - from Clean Song while locked
- StoreKit stays in Lantern files:
  - `Lantern+Shop.swift` (`LanternShop`) loads the products, reads `Transaction.currentEntitlements`, restores and opens Manage.
  - `Lantern.buying` gives the purchase outcome; `Lantern.buy` keeps its Bool answer for the device test.
  - Product ids are in `Lantern.plans` (Lantern+Store.swift).
- Core: `Backroom/Core/Support/LanternOffer.swift`. Tests: `LanternOfferTests` (red proof), 9 mutation rows. Wiring check: `scripts/tests/unlock-sheet.test.sh`.
- StoreKit test file: `StoreKit/Backroom.storekit` (test prices only), set as the Backroom scheme's `storeKitConfiguration` in project.yml.
- No new migration or function was needed (lantern-claim and apple-notifications already exist). Nothing was applied or deployed.
- Portable gate: 443 steps, 4 failed. The same 4 fail at 3b3a4b7: list-box-gap (ExportifyImportView), tests-leave-app-tree-alone ×2 (account-autofill.test.sh), listener-facing-error (OfflineCopyHint, SourceBlock).

## Why it looks different from the mockup
- `scripts/lantern-one-path.sh` forbids any "pro / purchase / trial / subscription / entitlement / isPro" in app Swift names or strings (Core too), allows StoreKit only in `Lantern*.swift` and allows no cached plan state.
  - So the plan names come from App Store Connect, and the buttons read "Restore", "Plans" and "Manage Plan".
- Sheets get no accent buttons, so the CTA is the glass pill and the selection ring is white.
- IBM Plex Mono is only for the watermark, so the title uses the system font.
- Student, Local Pro and Guest Passes are left out: no products for them, and nothing is built.

## Confirmed by owner
Nothing yet.

## Open (owner)
- Should a plan the App Store holds unlock on the phone without the server pass? Recommended: no.
- The price question: $19.99 a year with a free week.
- App Store Connect products and the server go-live steps: TODO.md, "Plans sheet".

## Next
- Done Dec 16: build-dec14 merged (6fe4b10; Lantern+Store merged clean, CreateView kept the plans offer on build-dec14's CodePurpose sheet); UnlockSheet, `UnlockSheet.show` and the Plans row read `Lantern.Plan.shared` (8bd00c5; LanternHolds and holdsLive removed). The pass is still the only unlock.
- Portable gate after the merge: tdd-check passes; failing, all inherited from build-dec14: file-size (CreateService 1024 lines), mutations-rows ×2 (ModuleHosts row 695 matches twice), tests-leave-app-tree-alone ×2.
- After the IPA build: fix any compile errors in UnlockSheet.swift, Lantern+Shop.swift and CreateView.swift.
- Then check on the phone with the StoreKit file:
  - the sheet after a sign-up (password, email code, confirm email)
  - Settings › Plans (Unlocked / Active / Free)
  - Clean Song in a Release build
  - buy, cancel, Ask to Buy (pending), and restore
