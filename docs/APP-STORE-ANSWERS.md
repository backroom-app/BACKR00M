# App Store answers: privacy label, age rating, review notes, owner items

Date: Nov 23, 2026. Status: draft, read from code. Nothing has been entered in App Store Connect.
Items still marked **UNSURE** need a check outside the code. They are listed in "Open UNSURE list".

## Live site (use these links)

- Website: https://joinbackroom.app
- Privacy policy: https://joinbackroom.app/privacy
- Terms: https://joinbackroom.app/terms
- Support: https://joinbackroom.app/support
- Support email: support@joinbackroom.app

Sources read: `docs/APP-STORE-PLAN.md`, `docs/legal/*.md`, `project.yml`, `Info.plist`,
`AppleMusicReplica.entitlements`, `AppleMusicReplica/PrivacyInfo.xcprivacy`, `Backend/Create/CreateService.swift`,
`Views/CreateView.swift`, `ContentView.swift`, `Views/ReportSheet.swift`, `Views/SearchView.swift`, `Views/ModulesView.swift`,
`Backend/LastFM/*`, `Backend/Search/Spotify*`, `Backend/Modules/ModuleRegistry.swift`, `LaunchHooks.swift`,
`supabase/migrations/*`, `supabase/functions/*`.

## Summary

- Data collected: **email, Supabase user ID, the user's own uploaded audio and their titles, report text.**
- **No tracking.** No ad, analytics or crash SDK exists in the code. No ATT prompt, no IDFA.
- Keychain holds login tokens and third-party secrets on the device only.
- Age rating: UNSURE, probably **13+** (user uploads; possible profanity in lyrics and uploads).

## 1. App Privacy ("nutrition label")

Tracking: **No** for every type. No tracking domains, no ATT, no advertising identifier (grep found none).

Purpose for every collected type: **App Functionality** only.

| Apple data type | Collected | Linked to user | Used for tracking | Code evidence |
|---|---|---|---|---|
| Contact info: Email Address | **Yes** | Yes | No | `CreateService` sends it to Supabase Auth (`auth/v1/otp`, `signup`, `token`, `recover`). It is kept in Keychain via `remember(email:)`. `PrivacyInfo.xcprivacy` declares it. |
| Contact info: Name, Phone, Physical address, Other | No | - | - | No name, phone or address field in `CreateView`. The `profiles.handle` column exists in `20261109120000_create_tab.sql`, but no screen or client code sets it (checked). |
| Health & fitness | No | - | - | None found. |
| Financial info | No | - | - | No StoreKit or purchase code anywhere in the app. |
| Location (precise or coarse) | No | - | - | No `CLLocationManager` (grep: no hits). WeatherKit appears only in a scratch sample, not in code. |
| Sensitive info | No | - | - | None found. |
| Contacts | No | - | - | No `CNContactStore` (grep: no hits). |
| User content: Emails or text messages | No | - | - | Not read or sent. |
| User content: Photos or videos | No | - | - | The only photo picker is in the tag editor (`TagEditorPopoverView`), and that view has no network code. The `avatar_key` column is no longer in the migrations, and no avatar upload exists. |
| User content: Gameplay content | No | - | - | None. |
| User content: Customer support | No | - | - | No support form. Report text is covered by "Other user content" below. |
| User content: **Audio data** | **Yes** | Yes | No | `CreateService.upload(fileAt:to:)` sends the user's own file (mp3, m4a, aac, wav, flac, aiff) by presigned PUT to Cloudflare R2 through `sign-upload`. Playback uses `sign-play`. Files are deleted by `delete-account`. Declared in `PrivacyInfo.xcprivacy`. |
| User content: **Other user content** | **Yes** | Yes | No | Drop titles and track titles and artist text (`rest/v1/drops`, `rest/v1/tracks`). Report reason text (`CreateService.report`, `rest/v1/reports`, up to 1000 chars). Declared in `PrivacyInfo.xcprivacy`. |
| Browsing history | No | - | - | None. |
| Search history | **UNSURE** | - | - | Search queries go from the phone straight to Apple's iTunes and music endpoints, Spotify (`api.spotify.com`, using the user's own client ID and secret), Genius, and module hosts. Checked: no developer server endpoint is called from search or playback code. Apple may still count direct calls to third parties as collected. **Recommended:** No, unless Apple's guidance says otherwise. Recheck before submit. |
| Identifiers: **User ID** | **Yes** | Yes | No | Supabase `auth.uid()` (the `profiles.id` row and every table's `owner` column). Declared in `PrivacyInfo.xcprivacy`. |
| Identifiers: Device ID | No | - | - | No `identifierForVendor` or advertising ID (grep: no hits). |
| Purchases | No | - | - | None. |
| Usage data: Product interaction | **Yes, if declared** | Yes | No | Last.fm scrobbling is **off by default**. It runs only after the user enters their own Last.fm API key and secret and signs in. Then artist, track and timestamp go to `ws.audioscrobbler.com`, the user's own third-party account. Tracks of 30 seconds or less, and user uploads, are never scrobbled. **Recommended:** declare it, as Usage data (Product interaction), linked, not tracking, App Functionality. |
| Usage data: Advertising data | No | - | - | None. |
| Usage data: Other usage data | No | - | - | Play history and playlists stay in the app's own files (`PlayHistoryStore`, `AppDataRegistry`). No upload code for them. |
| Diagnostics: Crash data | No | - | - | No crash SDK (Crashlytics, Sentry, Bugsnag, MetricKit: grep found none). The crash capture code in `BackroomApp.swift` runs only when the `-AMR-crash` argument is passed, and that argument is ignored in Release. Verified: `LaunchHooks.enabled` is false in Release. The temporary code is still marked "TEMP, removed at sign-off" and should be removed before release (see section 4). |
| Diagnostics: Performance data | No | - | - | None. |
| Diagnostics: Other diagnostic data | **UNSURE** | - | - | Supabase's hosting logs IP addresses and requests (the privacy policy says so). The code cannot show whether the developer reads those logs. **Recommended:** No. If Apple reads hosting logs as collected, declare Other Data: IP address, not linked, not tracking. |
| Other data | No | - | - | Login tokens, the Last.fm session key, the Spotify secret and module API keys live in Keychain on the device (`KeychainStore`). The developer never receives them. |

Notes on the label:

- `PrivacyInfo.xcprivacy` now declares Audio Data, so the manifest matches the label above.
- Debug builds can save the sign-in password to Keychain (`CreateService.remember`, `#if DEBUG`). Release does not. Nothing to declare.

## 2. Age rating questionnaire

Answers follow what the app does today. The questionnaire wording and the final rating come from App Store Connect, so check each answer against its current wording.

| Question | Answer | Why |
|---|---|---|
| Cartoon or fantasy violence | None | No violence in app content. |
| Realistic violence | None | Same. |
| Prolonged graphic or sadistic violence | None | Same. |
| Profanity or crude humor | **Infrequent or mild (UNSURE)** | Lyrics come from Genius and lrclib, and uploads are user files, so explicit words are likely. Apple's `explicit` flag on catalog tracks is shown in the app. The code cannot say how often it happens. Someone must listen to the uploads and read the lyrics. If you cannot rule out frequent profanity, answer Frequent or intense. |
| Mature or suggestive themes | **None (UNSURE)** | Lyrics and uploaded tracks may contain these themes. Same check as above. |
| Horror or fear themes | None | None. |
| Medical or treatment information | None | None. |
| Alcohol, tobacco or drug use or references | **Infrequent or mild (UNSURE)** | Music lyrics and uploads may refer to them. Same check as above. |
| Sexual content or nudity | None | No such content in the app. Catalog artwork could contain it, so answer differently if you want to be strict. |
| Gambling or simulated gambling | None | None. |
| Contests | None | None. |
| Unrestricted web access | **Yes** | The store build lists no modules. Release users can still open Search, then Manage Sources, and paste their own https module URL (no `#if DEBUG` on that path). Owner decision: users add their own modules, so the answer is Yes. Genius and legal links open in Safari. |
| User-generated content | **Yes** | Users upload audio, name drops and tracks, and can send reports. Share links are in the schema. |
| Messaging and chat | No | There is no chat. The `comments` table from the plan is not in the migrations. |
| Advertising | No | None. |
| Made for kids | No | 13+ terms in `TERMS.md`. |
| Age assurance | No | None. |
| Parental controls | No | None. |
| Health or wellness topics | No | None. |
| Loot boxes or paid random items | No | None. |

**Resulting rating:** **UNSURE, probably 13+.** The user-generated-content answer and any profanity or drug-reference answer push the rating up. Answering "None" for all of them would give 4+, but that would not be accurate for an app that hosts user uploads.

## 3. Review notes for Apple (App Review Information)

Paste this into App Store Connect after filling the placeholders.

- **Sign-in:** Open the **Create** tab (the fourth and last tab, after Home, Stats and Library). The screen opens on sign-up, so tap **Already have an account? Sign In**. Then tap **Sign in with Email**, then **Use Password Instead**. Enter the demo email and password below. Use the password form, not the email code: the code needs an inbox that reviewers do not have.
- **Demo account:** `[DEMO EMAIL]` / `[DEMO PASSWORD]`. The owner must create this account on the production Supabase project (see section 4). Its email confirmation must be off, or the account confirmed beforehand. This is a Supabase setting that the code cannot show (see Open UNSURE list).
- **Upload:** In Create, make a drop, then import an mp3, m4a, wav or flac file from Files. The file uploads to private storage and plays through the normal player.
- **Account deletion (5.1.1(v)):** In Create, tap the **Account** menu (person icon, top left), tap **Delete Account…**, then confirm with **Delete Account and Uploads**. This deletes the uploads and the account.
- **No third-party sign-in:** The only login is email and password, plus the email code. The Sign in with Apple button is in the code but disabled. Because no other third-party login is offered, guideline 4.8 does not apply.
- **Modules:** The store build ships no modules. Users can add their own by pasting an https module URL under Search, then Manage Sources. The built-in module list is debug-only, so Release lists none.
- **Reporting:** A track can be reported from its menu in Create (`ReportSheet`, which posts to `reports`). **Block is not built**; the owner chose Report only (section 4).
- **Permissions:** Apple Music library access (`NSAppleMusicUsageDescription`) is asked for only when the user opens library features. No microphone, camera, photos, location or contacts.
- **Encryption:** `ITSAppUsesNonExemptEncryption = NO` (HTTPS only).

## 4. Owner items (no Apple account needed)

1. **Demo account** on the production Supabase project, with email confirmation off, and its password entered in the review notes. The Supabase setting cannot be checked from code; check it in the Supabase dashboard.
2. **Age rating answers** for profanity, mature themes and drug references: someone listens to the uploads and reads the lyrics (section 2).
3. **Block for user-generated content (owner decision):** you chose Report only. Expect a rejection risk once other users' uploads are visible (the listener side is not built yet).
4. **Modules (decided):** the store build ships none; users add their own by URL. The review notes say so. The 4.7 review risk in `APP-STORE-PLAN.md` section 1 still applies.
5. **Hosting logs:** check in the Supabase dashboard whether anyone reads the IP logs. This decides one row in section 1.
6. **Supabase production plan:** the free tier is fine to start. Confirm the production project, not a test one, holds the demo account.
7. **Code still open (lead):** remove the temporary crash capture marked "TEMP" in `BackroomApp.swift`. Repo legal files still contain `{{EFFECTIVE_DATE}}`; check that the live pages show a real date.

## Open UNSURE list (short)

- Search history: whether direct calls to Apple, Spotify and Genius count as collected. This is Apple's rule, not something the code can answer.
- Hosting IP logs: whether the developer reads them. Check the Supabase dashboard.
- Profanity, mature themes and drug references: depends on the actual uploads and lyrics. Someone must listen.
- Supabase email confirmation off for the demo account: check the Supabase dashboard.

## Needs the Apple account (do last)

1. Confirm the Apple Developer Program membership is paid and active. Release uses bundle ID `backroom.backroom.backroom` under team `LZ47QLAB4J`. UNSURE: the code cannot show this.
2. Organization enrollment (LLC and free D-U-N-S number), so the store shows the company name. Plan item, not yet done.
3. In App Store Connect, enter the privacy policy URL `https://joinbackroom.app/privacy`, the support URL `https://joinbackroom.app/support`, and the terms link `https://joinbackroom.app/terms` if the field is used.
4. Enter the privacy label (section 1), the age rating (section 2, click through the questionnaire), and the review notes (section 3, with the demo account filled in).
5. Sign in with Apple stays disabled in code. Nothing to set up in the Apple account unless that flag is turned on later.
6. Upload the build and submit for review.
