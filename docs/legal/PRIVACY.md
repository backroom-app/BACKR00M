# Backroom Privacy Policy

Effective {{EFFECTIVE_DATE}}

Backroom ("we") runs Backroom. Contact: support@joinbackroom.app.

This policy says what the app and our online services do with your data. Some features are not in every build yet. They are marked "when available" and apply only once they are turned on.

## What we collect

- **Account:** your email address and password (our auth provider keeps the password as a hash). Email sign-in can use a one-time code sent to your email.
- **Your uploads:** audio files you upload in Create, with the title (the file name without its extension), length, file size and file type. The audio is stored in Cloudflare R2. Uploads don't send us artist or tag details.
- **Reports:** a report you make about a track, with the reason you give (up to 1,000 characters).
- **Notification token:** your device's push notification token, linked to your account, so we can send you notifications. It is removed when you sign out.
- **Past recaps:** when you are signed in, your saved weekly recaps are copied to your account.
- **Purchases (when available):** a purchase made in the App Store. Apple sends us the transaction, which we check with Apple and keep with its product, purchase and expiry dates and Apple's transaction IDs. Apple sends us notices about your subscription. Apple receives your account ID with each purchase.
- **Device checks (when available):** Apple's App Attest sends a signed check that your copy of the app is genuine. We keep a key ID and public key for your device. Pro is limited to five devices, using a hash of your device and a random install ID.
- **Crash reports:** cleaned reports of crashes and freezes, not linked to you (see below).
- **Technical data** our hosting providers log, such as IP address and requests.

Your library, play history, playlists, favorites, settings, lyrics and module settings stay on your device, and we don't receive them. Secrets you enter for modules or Last.fm are stored encrypted on your device.

**Name Sessions by Place** is on unless you turn it off. The first time you listen, the app asks to use your location while it is open. It names each listening session after the nearest town, and the town where it ended if that is different. The app finds the name in a list of towns kept on your device (Place names from GeoNames (geonames.org), licensed CC BY 4.0.). If you allow it ("Send your location to Apple for more accurate place names?", or Look Up Place Names with Apple in Settings), the place where a session started is sent to Apple, which returns a more exact town name. Your exact location is only sent to Apple if you allow it. That name is kept on your device for nearby sessions. We never receive your location, and the app doesn't store your exact location. Each session's town name is saved in the app's files (the History folder), which you can see in the Files app and which is included in your device backups.

**Keep a Listening Map** is on unless you turn it off. While music plays with the app open, the app keeps a rough path of where you listened, rounded to about 100 meters, for the map in Stats. It stops when the music stops. Places that can't be real, such as a jump no travel could make, are left out. The path is saved only in the app's files (the History folder), is never sent to us, and is included in your device backups. The map asks for location permission when you open it. Map pictures of the area on screen load from Apple, and the app asks you once before the first load.

**Speed limits** for the map come from OpenStreetMap data. The app downloads them from our road packs (roads.joinbackroom.app) and from OpenStreetMap's public server (overpass-api.de) for squares around where you listened. Downloads happen on Wi-Fi, or for the area on screen when you tap Download Speed Limits Here. Only the square's coordinates are sent, never your path or your speed.

**Crash reports** are on unless you turn them off (Settings › General › Privacy › Share Crash Reports). When the app crashes or freezes, iOS gives it a report the next time it opens, and the app sends a cleaned copy to us (Supabase) so we can fix the problem. The copy keeps only: the app version and build, the iOS version, the device family (for example "iPhone17", not the exact model), the processor type, the kind of crash (exception type, code, signal and name), the reason iOS gives, how long a freeze lasted, and up to 64 stack frames: the position in Backroom's own code, and only the name of any Apple library in the stack. Before it leaves your device, the app removes everything else: your account, email, username and any ID, file and folder paths, song, artist, album and playlist names, web addresses, IP addresses, long codes or tokens, and any quoted or free text, which are replaced with placeholders such as <path>; names of songs, artists, albums and playlists in your library are removed too. Our server removes the same kinds of data again when a report arrives. Reports are sent without signing in and without any device or install ID, so they are not linked to your account or to you, and we can't tell which reports came from the same device. Reports that can't be sent wait on your device for up to 30 days (at most 20). We keep reports for 90 days, then delete them. Turning the switch off stops sending and deletes reports waiting on your device.

**Network Activity** lists, on your device, the servers the app contacted (by domain), how many requests it made and how much it downloaded. The last 200 requests are kept on your device and are not sent anywhere. You can see it in Settings.

## Modules and third-party code

Modules are JavaScript code you install from an address. The app runs them on your device. A module can contact only the servers it lists, and when you install one you approve those servers. Modules from addresses other than Backroom's are marked Unverified. The four built-in modules (YouTube Music, a web catalog, lyrics and trackers) are installed for new installs and checked against a fixed fingerprint before they run. Module settings and any keys are stored encrypted on your device.

## Imports and other services

- **Importing playlists:** to import from Spotify, YouTube Music, Tidal, Deezer or SoundCloud, you sign in on that service's own page inside the app (for Spotify, the sign-in page is provided by exportify.app). The sign-in is not kept. The app uses the access the page gives, on your device, to read your playlists and liked songs. Imports from export files are read only on your device.
- **Apple Music:** an import from your Music library reads it on your device, with your permission.
- **Last.fm (optional):** if you enter your own Last.fm API key and sign in, the app sends each finished play to Last.fm: artist, track, album and time. A play that doesn't send is kept on your device until it does.
- **Lyric meanings:** the links open genius.com in your browser. A Genius access token you add to the Lyrics module is stored encrypted on your device.
- **Artist pictures and descriptions:** these come from Wikidata, Wikimedia Commons and English Wikipedia (en.wikipedia.org).
- **Catalog and search:** Apple's catalog and iTunes search, and the modules you install, supply song, album and artwork information.

## Social features (when available)

Friends, profiles, messages, sharing what you play, school and weekly rankings are not in every build. When they are turned on:

- your display name, username, profile photo and profile song are visible to other users;
- messages you send are stored on our servers until you delete your account;
- sharing what you play is off by default. When on, your friends see the song you are playing, and each counted play is sent with its title, artist, length, time and hour (the local hour from your device's clock);
- you can block people and report them. Reports go to our team.

## Why

To run the Service, keep it secure, handle reports and copyright notices, and meet legal obligations. We don't sell personal data and don't use it for advertising or tracking.

## Who else processes it

- **Supabase** (accounts, upload details, reports, notifications, recaps and crash reports) and **Cloudflare** (audio files).
- **Apple:** App Store distribution, push notifications, App Attest, purchases and subscription notices (when available), and the place name lookup, only if you allow it.
- **Map and speed-limit sources** described above: Apple map pictures, roads.joinbackroom.app and overpass-api.de.
- **Third-party services** that your imports, Last.fm, modules and the artist and lyric features contact, as described above.

We may disclose data when the law requires it or to protect our rights, or to a successor if the Service is transferred.

Features you use, and modules you add, may connect your device directly to third-party services (for example music catalogs or lyrics sites). Those services see your IP address and requests and are governed by their own policies, not this one.

## How long

- **Account and uploads:** as long as your account exists. Deleting your account deletes your uploaded audio, your profile photo and your account record, and reports that name you are removed.
- **Removed files:** deleted from storage 30 days after they are removed (when available).
- **Pro device records (when available):** kept for 60 days after we last see the device.
- **Crash reports:** deleted 90 days after we receive them. We keep only the day a report arrived, not the time.
- **On your device:** until you delete the item or the app. Some caches can be cleared by iOS when storage runs low.
- **Apple:** Apple keeps its own records under its policies.

## Your choices

You can delete your account from the Account menu on the Create tab. That removes your uploads and your account. Inside the app you can turn off Share Crash Reports, Name Sessions by Place, Keep a Listening Map, Look Up Place Names with Apple, Last.fm and, when available, sharing features. You can remove modules in Settings. You can change location and other permissions in your device's settings. For anything else about your data, email support@joinbackroom.app. The app doesn't respond to browser "Do Not Track" signals.

## EU, EEA and UK users

We process your data because it is needed to provide the Service (contract), for our legitimate interests in running and securing it, and to meet legal obligations. You can ask to access, correct, delete, export or restrict your data, or object to processing, by emailing support@joinbackroom.app, and you can complain to your data protection authority. Your data is processed in the United States; our providers protect transfers with standard contractual clauses.

## Children

The Service is not for children under 13. If we learn we hold a child's data, we delete it.

## Changes

We may update this policy; the effective date shows the current version.
