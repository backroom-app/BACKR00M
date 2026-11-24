# Backend lock-down

## Sub-features
- Anonymous key reads nothing from any table.
- Every edge function that needs a user refuses with 401 when not signed in.
- sign-play refuses a made-up share token (403) and a missing track id (400).

## How to get to it (user POV)
Nobody sees this; it is what stops a stranger reading albums or uploading.

## Driving it with curl
Run `.claude/skills/verify/backend-probe.sh`. It prints PASS or FAIL per rule and RESULT. Evidence file: evidence/backend-<time>.txt.

## Gotchas
- A new table must be added to the loop in backend-probe.sh.
- The publishable key is read from CreateService.swift; it is public, not a secret.
