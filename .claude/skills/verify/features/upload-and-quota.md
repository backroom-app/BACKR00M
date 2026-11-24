# Upload and size check

## Sub-features
- sign-upload makes a track row and a one-time upload address.
- The app sends the file, then calls finish-upload, which compares the real size to the declared size.
- Mismatch or over-quota: file and row are deleted (409 or 413).

## How to get to it (user POV)
Create tab, pick an album, add an audio file.

## Driving it with curl (signed-in test user)
1. Sign in: POST $BASE/auth/v1/token?grant_type=password with apikey header and AMR_TEST_EMAIL / AMR_TEST_PASSWORD from the environment; keep the access token in a shell variable only.
2. Create a drop through the app flow or REST insert on drops with that token.
3. POST sign-upload {drop_id,title,mime:"audio/mpeg",bytes:1000}; PUT 1000 bytes to upload_url; POST finish-upload {track_id}: expect 200, then the row shows uploaded=true.
4. Repeat but PUT 999 bytes: expect 409 "size mismatch", the row gone and the object gone (check with the Supabase tool).
5. Try a direct PATCH setting uploaded=true on a fresh track: must be refused once migration 20261124130000 is applied.

## Gotchas
- Not yet run: it needs the owner's throwaway user.
- The 20261124130000 migration must NOT be applied until the app build that calls finish-upload is on the phone.
