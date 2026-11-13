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
- `{{EU_REP}}`: an EU (and UK) representative service, required for a non-EU app under GDPR art. 27 and
  DSA art. 13 (paid services, roughly a few hundred a year).
- `{{STATE}}`: the US state whose law and courts govern (for example "California").
- `{{EFFECTIVE_DATE}}`.

## Stance (owner, Nov 13 2026)

Bare legal minimum, no voluntary promises (no response times, notice periods, appeals, strike counts
or "we tell you why"). What stays because it is required: the Apple EULA section, an objectionable-content
rule plus in-app Report (App Store 1.2), the DMCA agent / notice / counter-notice / repeat-infringer
policy (safe harbour), under-13 handling (COPPA), and an accurate privacy policy (FTC, CalOPPA incl. the
Do Not Track line), plus the minimal EU/UK pieces for global distribution: GDPR bases/rights/transfers,
mandatory consumer-law carve-outs, DSA statement of reasons + contest by email, and an EU representative. The privacy policy must stay true: update it if the app starts collecting anything new.

## Later (owner, Nov 13 2026)

- Report in the app (no Block). Register the DMCA agent with the US Copyright Office (~$6).
- Reporting from outside the app (web listeners of a share link) once a web player exists.
- Ban evasion via new emails is accepted as-is.
