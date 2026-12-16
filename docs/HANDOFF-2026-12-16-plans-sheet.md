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
- The manager merged claude/r6-attest-pro into build-dec14 (2b7b293aa). It adds `Lantern.Plan.shared` (Backend/Support/LanternPlan.swift: `state: PlanState` with level, until, sandbox and source; `active`; `refresh()`), and its `Lantern.buy` now claims and then refreshes Plan. Steps:
  1. Merge build-dec14 into r6-pro. Expect a conflict in `Lantern+Store.swift`: both sides changed `buy`; keep `buying` (the outcome) and its Plan refresh.
  2. Have UnlockSheet, the Settings Plans row and `UnlockSheet.show` read `Plan.shared` where they now call `Lantern.allows(.extras)`.
  3. Keep the "Your plan is active. Backroom unlocks as soon as it reaches its server." state.
  4. Keep the pass as the only unlock until the owner answers.
  5. Run lantern-one-path.sh, lantern.test.sh and unlock-sheet.test.sh.
- After the merge: fix any IPA compile errors in UnlockSheet.swift and Lantern+Shop.swift.
- Then check on the phone with the StoreKit file:
  - the sheet after a sign-up
  - Settings › Plans
  - Clean Song in a Release build
  - buy, cancel, Ask to Buy (pending), and restore
