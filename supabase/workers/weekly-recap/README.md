# weekly-recap Worker (superseded, do not deploy)

The weekly job now runs inside Supabase: migration `supabase/migrations/20261215190100_weekly_job_in_database.sql` schedules `weekly-recap` with pg_cron (Sundays 20:00 UTC, the same time as `wrangler.toml`) to run `public.run_weekly_job()`, which calls `run_weekly_recap` and then POSTs the purge-removed Edge Function (which deletes audio taken down at least 30 days ago) with a bearer the database made and keeps in its vault. No Cloudflare Worker and no hand-set secret are needed.

This folder is kept for its history and its tests. Recap pushes (send-push) are not called by the database job yet; see TODO.md, "Weekly job in the database".
