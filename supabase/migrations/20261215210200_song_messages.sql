do $$
declare
  found text;
begin
  select conname into found from pg_constraint
   where conrelid = 'public.messages'::regclass and contype = 'c'
     and pg_get_constraintdef(oid) = 'CHECK (((body IS NOT NULL) OR (reaction IS NOT NULL)))';
  if found is null then
    raise exception 'messages: the body-or-reaction check was not found';
  end if;
  execute format('alter table public.messages drop constraint %I', found);
end $$;

alter table public.messages
  add column song_id text check (song_id ~ '^[0-9]{1,20}$'),
  add column client_key text check (length(client_key) between 1 and 100),
  add constraint messages_has_content check (body is not null or reaction is not null or song_title is not null),
  add constraint messages_song_id_has_song check (song_id is null or song_title is not null);

create unique index messages_one_per_client_key on public.messages (sender, client_key);
