# App Store answers: privacy label, age rating, review notes, owner items

Date: Nov 23, 2026. Status: draft, read from code. Nothing has been entered in App Store Connect.
Every answer marked **UNSURE** says why. Check those against the live build before submitting.

Sources read: `docs/APP-STORE-PLAN.md`, `docs/legal/*.md`, `project.yml`, `Info.plist`,
`AppleMusicReplica.entitlements`, `AppleMusicReplica/PrivacyInfo.xcprivacy`, `Backend/Create/CreateService.swift`,
`Views/CreateView.swift`, `Views/ReportSheet.swift`, `Backend/LastFM/*`, `Backend/Search/Spotify*`,
`Backend/Modules/ModuleRegistry.swift`, `supabase/migrations/*`, `supabase/functions/*`.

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
| Contact info: Name, Phone, Physical address, Other | No | - | - | No name, phone or address field in `CreateView`. The `profiles.handle` column exists in `20261109120000_create_tab.sql`, but I found no client code that sets it. **UNSURE:** confirm no handle UI exists. |
| Health & fitness | No | - | - | None found. |
| Financial info | No | - | - | No StoreKit or purchase code (grep: no hits). **UNSURE:** no purchase flow in the store build yet. |
| Location (precise or coarse) | No | - | - | No `CLLocationManager` (grep: no hits). WeatherKit appears only in a scratch sample, not in code. |
| Sensitive info | No | - | - | None found. |
| Contacts | No | - | - | No `CNContactStore` (grep: no hits). |
| User content: Emails or text messages | No | - | - | Not read or sent. |
| User content: Photos or videos | No | - | - | No photo picker or camera code. `profiles.avatar_key` exists in the schema with no client code found. **UNSURE:** change if avatar upload is added. |
| User content: **Audio data** | **Yes** | Yes | No | `CreateService.upload(fileAt:to:)` sends the user's own file (mp3, m4a, aac, wav, flac, aiff) by presigned PUT to Cloudflare R2 through `sign-upload`. Playback uses `sign-play`. Files are deleted by `delete-account`. |
| User content: Gameplay content | No | - | - | None. |
| User content: Customer support | No | - | - | No support form. Report text is covered by "Other user content" below. |
| User content: **Other user content** | **Yes** | Yes | No | Drop titles and track titles and artist text (`rest/v1/drops`, `rest/v1/tracks`). Report reason text (`CreateService.report`, `rest/v1/reports`, up to 1000 chars). Declared in `PrivacyInfo.xcprivacy`. |
| Browsing history | No | - | - | None. |
| Search history | **UNSURE** | - | - | Search queries go from the phone straight to Apple's iTunes and music endpoints, Spotify (`api.spotify.com`, using the user's own client ID and secret), Genius, and module hosts. None of these pass through a developer server. Apple may count this as collected when the app's own code sends it to a third party. **Recommended:** No, unless Apple's guidance says otherwise. Recheck before submit. |
| Identifiers: **User ID** | **Yes** | Yes | No | Supabase `auth.uid()` (the `profiles.id` row and every table's `owner` column). Declared in `PrivacyInfo.xcprivacy`. |
| Identifiers: Device ID | No | - | - | No `identifierForVendor` or advertising ID (grep: no hits). |
| Purchases | No | - | - | None. |
| Usage data: Product interaction | **UNSURE** | Yes if declared | No | When the user connects Last.fm, `ScrobbleService` and `LastFMClient` send artist, track and timestamp to `ws.audioscrobbler.com` (`track.scrobble`). That is the user's own third-party account. Apple may count this as collected, since Last.fm receives it. **Recommended:** declare it, as Usage data (Product interaction), linked, not tracking, App Functionality. **UNSURE:** I did not confirm whether scrobbling is on by default or only after the user enters a Last.fm key. |
| Usage data: Advertising data | No | - | - | None. |
| Usage data: Other usage data | No | - | - | Play history and playlists stay in the app's own files (`PlayHistoryStore`, `AppDataRegistry`). I found no upload code for them. |
| Diagnostics: Crash data | No | - | - | No crash SDK (Crashlytics, Sentry, Bugsnag, MetricKit: grep found none). The only crash writer is `amrInstallCrashHandler` in `BackroomApp.swift`. It writes to the temp folder and does nothing unless `-AMR-crash` is passed. It is marked "TEMP, removed at sign-off" and must be removed or confirmed DEBUG-only before release (`APP-STORE-PLAN.md` section 2). **UNSURE:** I did not confirm `LaunchHooks.enabled` is false in Release. |
| Diagnostics: Performance data | No | - | - | None. |
| Diagnostics: Other diagnostic data | **UNSURE** | - | - | Supabase's hosting logs IP addresses and requests (the privacy policy says so). I cannot tell from the code whether the developer reads those logs. **Recommended:** No. If Apple reads hosting logs as collected, declare Other Data: IP address, not linked, not tracking. |
| Other data | No | - | - | Login tokens, the Last.fm session key, the Spotify secret and module API keys live in Keychain on the device (`KeychainStore`). The developer never receives them. |

Notes on the label:

- `PrivacyInfo.xcprivacy` declares Email, Other User Content and User ID, and says no tracking. It does **not** declare Audio Data, which the label above says is collected. Add `NSPrivacyCollectedDataTypeAudioData` (linked, not tracking, App Functionality) so the manifest matches the label. This is a code file, so it is for the lead to change.
- Debug builds can save the sign-in password to Keychain (`CreateService.remember`, `#if DEBUG`). Release does not. Nothing to declare.

## 2. Age rating questionnaire

Answers follow what the app does today. The questionnaire wording and the final rating come from App Store Connect, so check each answer against its current wording.

| Question | Answer | Why |
|---|---|---|
| Cartoon or fantasy violence | None | No violence in app content. |
| Realistic violence | None | Same. |
| Prolonged graphic or sadistic violence | None | Same. |
| Profanity or crude humor | **Infrequent or mild (UNSURE)** | Lyrics come from Genius and lrclib, and uploads are user files, so explicit words are likely. Apple's `explicit` flag on catalog tracks is shown in the app. If you cannot rule out frequent profanity, answer Frequent or intense. |
| Mature or suggestive themes | **None (UNSURE)** | Lyrics and uploaded tracks may contain these themes. Answer Infrequent or mild if you have heard the uploads in question. |
| Horror or fear themes | None | None. |
| Medical or treatment information | None | None. |
| Alcohol, tobacco or drug use or references | **Infrequent or mild (UNSURE)** | Music lyrics and uploads may refer to them. |
| Sexual content or nudity | None | No such content in the app. Catalog artwork could contain it, so **UNSURE** if you want to be strict. |
| Gambling or simulated gambling | None | None. |
| Contests | None | None. |
| Unrestricted web access | **No (UNSURE)** | No general browser. Genius and legal links open in Safari (`openURL`). The store build's module catalog is empty (`#if DEBUG` in `ModuleRegistry`), but Release users can add a module URL of their own (`installModule(from:)`), and that code can fetch any URL. Apple may count this as unrestricted web access. Answer Yes if you ship user-added modules. |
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

- **Sign-in:** Open the **Create** tab. Tap **Sign in with Email**, enter the demo email and password below. Use the password form, not the email code: the code needs an inbox that reviewers do not have. **UNSURE:** confirm the Create tab's position in the tab bar, since I did not read the tab code.
- **Demo account:** `[DEMO EMAIL]` / `[DEMO PASSWORD]`. The owner must create this account on the production Supabase project (see section 4). It needs email confirmation turned off, or the account confirmed beforehand. **UNSURE:** confirm the Supabase Auth setting.
- **Upload:** In Create, make a drop, then import an mp3, m4a, wav or flac file from Files. The file uploads to private storage and plays through the normal player.
- **Account deletion (5.1.1(v)):** In Create, open the account menu and tap **Delete Account…**, then confirm. This deletes the uploads and the account. **UNSURE:** confirm the account menu location.
- **No third-party sign-in:** The only login is email and password, plus the email code. The Sign in with Apple button is in the code but disabled (`AppleSignInFlag.enabled = false`). Because no other third-party login is offered, guideline 4.8 does not apply.
- **No third-party content or modules in the store build:** The built-in module catalog (TorBox, YouTube Music Direct, Audius, Web Catalog) is `#if DEBUG` only, so the Release build pre-lists nothing. Vitrine is excluded from Release. **Caveat for the owner:** Release users can still paste a module URL (section 4, item 5). Either remove that path or state it in the notes.
- **Reporting:** A track can be reported from its menu in Create (`ReportSheet`, which posts to `reports`). **Block is not built**, and the owner has chosen Report only (section 4, item 6).
- **Permissions:** Apple Music library access (`NSAppleMusicUsageDescription`) is asked for only when the user opens library features. No microphone, camera, photos, location or contacts.
- **Encryption:** `ITSAppUsesNonExemptEncryption = NO` (HTTPS only).

## 4. Owner and paid-account items

1. **Apple Developer Program** (paid annual membership). Needed to submit. Release uses bundle ID `backroom.backroom.backroom` under team `LZ47QLAB4J`. **UNSURE:** confirm the team is paid and active.
2. **Privacy policy URL (required field in App Store Connect).** You decided the pages live only inside the app. App Store Connect still requires a public URL for the privacy policy, and a support URL. The in-app copy satisfies 5.1.1(i) only for the in-app link, not for the App Store Connect field.
   - **Cheapest compliant option:** publish the three legal pages as static pages on Cloudflare Pages (free plan, on the Cloudflare account you already use for R2). That gives a `*.pages.dev` address with no domain purchase.
   - Before publishing: fill `{{EFFECTIVE_DATE}}` in `docs/legal/PRIVACY.md` (and the other files), and fix the sentence that says "or your Sign in with Apple identifier", since Sign in with Apple is disabled.
   - Choice for you: (a) free `pages.dev` URL, or (b) buy a domain (about $10 to $15 a year) for a nicer URL. The free option is the default in this draft.
3. **Demo account** on the production Supabase project, with its password entered in App Review Information.
4. **Age rating:** you click through the questionnaire in App Store Connect. The answers above are a draft.
5. **Module path for Release (owner decision):** either remove the "add a module URL" path from Release, or accept the 4.7 review risk and say so in the notes (see `APP-STORE-PLAN.md` section 1, "Positioning").
6. **Block for user-generated content (owner decision):** guideline 1.2 expects a way to block abusive users. You chose Report only. Expect a rejection risk once other users' uploads are visible (the listener side is not built yet).
7. **DMCA agent (owner decision):** no agent is registered, so hosting uploads has no DMCA safe harbor. Registering a designated agent with the US Copyright Office costs a small fee (about $6, renewed every 3 years). Needs your decision.
8. **Organization enrollment** (LLC and free D-U-N-S number), so the store shows the company name. Plan item, not yet done.
9. **Lawyer review** of `docs/legal/*.md` before launch (README says so). Cost depends on the lawyer.
10. **Supabase production plan:** the free tier is fine to start. Confirm the production project, not a test one, holds the demo account.

## Open UNSURE list (short)

- Search history: whether direct calls to Apple and Spotify count as collected.
- Last.fm usage data: whether scrobbling is on by default.
- Hosting IP logs: whether the developer reads them.
- Crash handler: confirm `LaunchHooks.enabled` is false in Release.
- Handle and avatar fields: confirm no client UI sets them.
- Profanity, mature themes and drug references: depends on the uploads.
- Unrestricted web access: depends on whether Release keeps the module URL path.
- Create tab and account menu locations, and whether Supabase email confirmation is on.
