# Share-link playback rules

## Sub-features
- A share token only plays tracks of its own drop, only when the drop's visibility is "link", the link has not expired, and the track is not taken down.

## How to get to it (user POV)
Not built in the app yet; the rules live in sign-play.

## Driving it with curl (signed-in test user)
Insert a drop (private) and a share_links row; POST sign-play with the token: expect 403. Set visibility to link: expect a play_url. Set removed_at on the track: expect 404.

## Gotchas
- Share-link creation UI does not exist yet, so rows are made through REST by the test user.
