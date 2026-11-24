# Account deletion

## Sub-features
- delete-account removes every file under the user's storage prefix, then the login; database rows go with it.

## How to get to it (user POV)
Create tab, Delete account, confirm.

## Driving it with curl (signed-in throwaway user only)
POST delete-account with the user's token: expect {deleted:true}. Then check with the Supabase tool that auth.users, tracks and drops have no rows for that user and that listing the storage prefix is empty. Signing in again must fail.

## Gotchas
- Never run against a real account. Needs the owner's throwaway user (auto-confirmed).
