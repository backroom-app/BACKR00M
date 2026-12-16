# Hand-off: crash reports and Redactor (Dec 16, branch claude/r7-crash-reports)

## Done
- Crash and hang reports from MetricKit in every build, cleaned on the phone (`CrashScrub`, Core) and sent with only the publishable key (no token, no device or install id) to `rpc/submit_crash_report` (`Backroom/Backend/Support/CrashReports.swift`). Unsent reports wait in Application Support/Crash Reports (at most 20, 30 days, 8 tries).
- `Redactor` (Backroom/Core/Shared/Redactor.swift): the one censoring service. It covers emails, handles, phone numbers, UUIDs, tokens and key shapes, URLs and query secrets, IPs, paths, quoted text, long numbers, and library and account names (`RedactionNames`, built live by `RedactionNames.current()`). Debug's Share Freeze Log shares redacted copies.
- Settings › General › Privacy › Share Crash Reports (on by default; off deletes the outbox).
- Server: migration `supabase/migrations/20261216180000_crash_reports.sql`. It adds the table (no person column, only the day received), `submit_crash_report` (anon and signed in, 16 KB, 500 an hour), `redact_text` with the same rules as Redactor, the trigger `crash_reports_redact` on every write, and 90-day deletion by the daily pg_cron job `crash-reports-expire`.
- Privacy policy (website/privacy.html, docs/legal/PRIVACY.md) and PrivacyInfo.xcprivacy (crash and performance data, not linked).
- Tests: `CrashScrubTests`, `RedactorTests`, `supabase/tests/crash_reports.sql`, `scripts/tests/crash-reports.test.sh`, the shared fixture `Tests/Fixtures/redaction-samples.json`, and 8 mutation rows. The local gate ran 502 steps with 0 failures.

## Not confirmed by the owner
- The migration is not applied live: it needs the owner's OK. It goes after 20261216170000, and there is no Edge Function to deploy.
- Nothing has been compiled for iOS (Linux session): wait for the IPA job.
- Phone checks: Share Crash Reports appears and turns off, and Network Activity lists "Crash reports" after a crash.

## Next
- Keep each release build's dSYM so the frame offsets can be symbolicated (not set up).
- The account's display name and handle are not in `RedactionNames`: nothing caches them outside CreateService. Add them once a cached profile exists, without reaching CreateService.shared from its own init.
