#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
migration=$(cat supabase/migrations/20261214120000_notifications.sql 2>/dev/null)
[[ $migration == *'alter table public.notifications'* && $migration == *'add column client_id text'* && $migration == *'add constraint notifications_client_unique unique (user_id, client_id)'* ]] \
  || { print -r -- "FAIL the existing notifications table takes the phone's recap rows, one per user and phone id (owner, Dec 14: reuse the table)"; fail=1 }
[[ $migration == *'create policy notifications_own_insert on public.notifications for insert to authenticated'* && $migration == *'with check (user_id = (select auth.uid()) and kind = '"'"'past_recap'"'"' and client_id is not null and message_id is null)'* ]] \
  || { print -r -- "FAIL a user adds only their own recap rows (row-level security on user_id = auth.uid())"; fail=1 }
[[ $migration != *'grant delete'* && $migration != *'create table public.notifications'* ]] || { print -r -- "FAIL the migration makes a second notifications table or lets users delete rows"; fail=1 }
[[ -f supabase/tests/notifications.sql ]] || { print -r -- "FAIL the notifications rules have no test in supabase/tests"; fail=1 }
exit $fail
