# Legal

Drafts of the documents the App Store build needs for accounts and user uploads (see
`docs/APP-STORE-PLAN.md`, blocker 3). They are drafts, not legal advice. Have a lawyer review them
before launch.

| File | What it is | Why it's needed |
|---|---|---|
| [TERMS.md](TERMS.md) | Terms of Use (the EULA users accept) | 1.2: terms saying objectionable content and abusive users aren't tolerated. Also covers Create, share links and repos. |
| [PRIVACY.md](PRIVACY.md) | Privacy Policy | 5.1.1(i): linked in App Store Connect and inside the app. Must match the App Privacy answers. |
| [COPYRIGHT.md](COPYRIGHT.md) | Copyright and DMCA policy | 1.2 and 5.2: a takedown contact. Needed for DMCA safe harbour when hosting uploads. |
| [COMMUNITY-GUIDELINES.md](COMMUNITY-GUIDELINES.md) | What may be uploaded and shared | 1.2: what counts as objectionable, and what happens. |

## Placeholders

Search for `{{` and replace every one:

- `{{OPERATOR}}`: you or your company, the legal party users contract with.
- `{{ADDRESS}}`: a postal address for the DMCA agent. A PO box or registered-agent address works.
- `{{CONTACT_EMAIL}}`, `{{DMCA_EMAIL}}`: dedicated addresses, not a personal inbox.
- `{{DMCA_PHONE}}`: a telephone number for the DMCA agent. The DMCA requires one.
- `{{JURISDICTION}}`: governing law and courts (for example "the State of California, USA").
- `{{EFFECTIVE_DATE}}`.

## Promises the documents make that the app and backend must keep

| Promise | Where | State |
|---|---|---|
| Sign in with Apple, or a code sent by email | TERMS 2, PRIVACY 2 | Email code exists; the Sign in with Apple button does nothing yet |
| Account deletion in Settings removes profile, uploads and share links, and revokes Sign in with Apple | TERMS 2, PRIVACY 6 | Deletion exists; what it removes is not yet verified |
| Deleted data gone from active systems in 30 days, backups in 90; hosting logs normally 90 days or less | PRIVACY 5 | Check Supabase backup retention and log retention for the plan you use |
| Library, play history, playlists and settings stay on the device | PRIVACY 1 | Verify: the app must not sync them |
| Uploads stored privately and reached only through short-lived signed links; HTTPS; database access limited by per-user rules | PRIVACY 8 | Verify in the backend (R2 signed links, Supabase row-level security) |
| Uploads private by default; share links revocable, with an expiry and a download toggle | TERMS 3 | Not built (Create tab) |
| Report and Block on every shared track, drop, comment and profile; reports acted on, aiming for 24 hours | TERMS 5, GUIDELINES | Not built |
| Takedowns removed promptly (normally 24 hours); uploader told and sent a copy; counter-notices forwarded; material restored 10 to 14 business days later unless a court action is filed | COPYRIGHT 2, 3 | Not built; needs a takedown log |
| Strike counting: 2 strikes suspend uploading and sharing for 30 days, 3 close the account, strikes expire after 12 months | COPYRIGHT 4 | Not built; a column on `profiles` or a `strikes` table |
| Ability to block a repo | TERMS 6, COPYRIGHT 6 | Not built |
| Moderation decisions explained to the user; appeals answered by email | GUIDELINES | Not built (notices); appeals handled by email |
| Child sexual content removed, account closed, reported to NCMEC and law enforcement as the law requires | GUIDELINES | Process; NCMEC CyberTipline account |
| Terms acceptance recorded (version and date) | PRIVACY 2 | Not built |
| No analytics, ad SDKs or cross-app tracking; no AI training | PRIVACY 2, 9; TERMS 3 | True today; update these policies before adding any |
| Access, correction, export, restriction, objection and US state rights requests answered within 30 days | PRIVACY 6 | Process by email; exports made by hand |
| Takedown and report records kept up to 3 years | PRIVACY 5 | Not built; needs a retention job |
| Child's data deleted when a parent or anyone else reports it | PRIVACY 7 | Process only |
| Users told of likely breaches without undue delay, and regulators where the law requires | PRIVACY 8 | Process only; write an incident plan |
| Material changes to the terms or this policy, and stopping the Service, announced in the app | TERMS 8, PRIVACY 10 | Not built (in-app notice) |

## Outside the documents

1. **Register a DMCA designated agent** with the US Copyright Office (copyright.gov/dmca-directory, $6,
   renew every 3 years; check the current fee). Without registration there is no safe harbour.
2. **Host the pages** at stable public URLs; put the Privacy Policy URL and a Support URL in App Store
   Connect.
3. **In the app:** Settings → Legal links to all four pages; require "Agree" to the Terms and Guidelines
   before the first sign-in or upload.
4. **Operate it:** aim to act on reports and takedowns within 24 hours. Keep a log of
   takedowns and counter-notices. Send NCMEC reports through their CyberTipline if you ever find child
   sexual abuse material.
5. **Check the age rating** in App Store Connect against the minimum age of 13 in TERMS 1 and PRIVACY 7.
   User content may raise the rating.
6. **Processors:** accept the data processing agreements from Supabase and Cloudflare. If sign-in or
   notification emails go through another mail provider, add it to PRIVACY 3.
7. **Check what uninstalling removes.** A sign-in token kept in the Keychain can outlive an uninstall.
   Make PRIVACY 1 and 9 match what actually happens.
8. **Filtering.** Apple's guideline 1.2 also asks for a method of keeping objectionable material from
   being posted. These drafts describe reports and review only. Decide how filtering works and say so in
   the Community Guidelines.
9. **Non-EU operators with EU or UK users** may need a local representative (GDPR Article 27, UK GDPR).
    Ask the lawyer.
10. **Keep TERMS 12 as drafted.** It holds Apple's minimum terms; check it against Apple's current
    standard EULA before launch.

## Later (owner, Nov 13 2026)

- Promises not built yet: terms acceptance record (version + date), Sign in with Apple revocation on
  delete, handles/profile pictures, share-link expiry and download toggle, Report (no Block).
- Reporting from outside the app (web listeners of a share link) once a web player exists.
- Ban evasion via new emails is accepted as-is.
