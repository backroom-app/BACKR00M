alter table public.notifications drop constraint notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check check (kind in ('reaction', 'recap', 'past_recap'));

alter table public.notifications
  add column client_id text check (client_id is null or char_length(client_id) between 1 and 200),
  add column ready_at timestamptz,
  add column payload jsonb check (payload is null or (jsonb_typeof(payload) = 'object' and pg_column_size(payload) <= 4000)),
  alter column user_id set default auth.uid(),
  add constraint notifications_client_unique unique (user_id, client_id),
  add constraint notifications_client_shape check (client_id is null or (kind = 'past_recap' and ready_at is not null and payload is not null));

grant insert (client_id, kind, ready_at, payload) on public.notifications to authenticated;

create policy notifications_own_insert on public.notifications for insert to authenticated
  with check (user_id = (select auth.uid()) and kind = 'past_recap' and client_id is not null and message_id is null);
