# Legal

Drafts of the documents the App Store build needs for accounts and user uploads (see
`docs/APP-STORE-PLAN.md`, blocker 3). They are original text, written using public-domain policy
templates and comparable services' terms as references, so they need no attribution. They are not legal
advice; have a lawyer review them before launch.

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
- `{{JURISDICTION}}`: governing law and courts (for example "the State of California, USA").
- `{{EFFECTIVE_DATE}}`.

## Promises the documents make that the app and backend must keep

| Promise | Where | State |
|---|---|---|
| Sign in with Apple, or a code sent by email | TERMS 2, PRIVACY 2 | Email code exists; the Sign in with Apple button does nothing yet |
| Account deletion in Settings removes profile, uploads and share links, and revokes Sign in with Apple | TERMS 2, PRIVACY 6 | Deletion exists; what it removes is not yet verified |
| Deleted data gone from active systems in 30 days, backups in 90 | PRIVACY 5 | Check Supabase backup retention for the plan you use |
| Report and Block on every shared track, drop, comment and profile; reports acted on within 24 hours | TERMS 5, GUIDELINES | Not built |
| Terms acceptance recorded (version and date) | PRIVACY 2 | Not built |
| Share links revocable, with an expiry and a download toggle | TERMS 3 | Not built (Create tab) |
| No analytics or ad SDKs; no AI training | PRIVACY 2 | True today; update this policy before adding any |
| Strike counting for repeat infringers | COPYRIGHT 4 | Not built; a column on `profiles` or a `strikes` table |
| Ability to block a repo | TERMS 6, COPYRIGHT 6 | Not built |

## Outside the documents

1. **Register a DMCA designated agent** with the US Copyright Office (copyright.gov/dmca-directory, $6,
   renew every 3 years). Without registration there is no safe harbour.
2. **Host the pages** at stable public URLs; put the Privacy Policy URL and a Support URL in App Store
   Connect.
3. **In the app:** Settings → Legal links to all four pages; require "Agree" to the Terms and Guidelines
   before the first sign-in or upload.
4. **Operate it:** answer reports within 24 hours, keep a log of takedowns and counter-notices, and send
   NCMEC reports through their CyberTipline if you ever find child sexual abuse material.
