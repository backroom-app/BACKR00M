# Handoff: App Attest and the server-checked plan (Dec 16, claude/r6-attest-pro)

## Done (pushed, fdb7c53; nothing applied or deployed live)
- Server: `app-attest` function (one-time challenges, key registration against Apple's pinned App Attestation Root CA); one gate `guarded` (supabase/functions/_shared/attest-gate.ts) in front of sign-upload, finish-upload, sign-play (signed-in plays only), lantern, lantern-claim; `APP_ATTEST_MODE` off / log / enforce; simulator bypass `APP_ATTEST_DEV_TOKEN` + Debug-only `AMR_ATTEST_DEV`.
- Migrations 20261216140000_app_attest, 20261216140100_server_plan (`lantern_status()` level none/dated/lasting, `has_pro(user)` server only; shared clean maps need the plan).
- App: `AppAttest` (Backend/Support) signs `CreateService.attestedFunctions` inside `CreateService.call`; `Lantern.Plan.shared` (LanternPlan.swift) is the plan front door for the paywall chat (memory only, StoreKit fills in). Core rules `AppAttestRequest`, `PlanState` with tests and 7 mutation rows.
- Tests: Deno (Apple's real sample attestations), supabase/tests/app_attest.sql, server_plan.sql, scripts/tests/app-attest-gated.test.sh. Live steps: supabase/README.md steps 5, 7, 8; TODO.md section "App Attest and server-checked Pro".

## Confirmed by owner
- Nothing yet. Asked the manager: OK to apply both migrations and deploy app-attest in off mode.

## Next
- After owner OK: apply migrations, deploy app-attest and the five gated functions (mode unset); log mode once a signing build is on phones; enforce after a clean week.
- IPA job must compile AppAttest.swift and LanternPlan.swift (Swift 6; DeviceCheck calls are in nonisolated helpers).
- Pre-existing base failures to hand to their owners: mutations.tsv rows 788-789 (DownloadHandoff.swift gone) and 807 (PlainReason text gone); CreateView.swift fails selection-one-path, create-see-through-text, tests-leave-app-tree-alone.
