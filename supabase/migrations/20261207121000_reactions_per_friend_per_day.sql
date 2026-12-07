create index messages_sender_recipient_time on public.messages (sender, recipient, created_at) where reaction is not null;

create or replace function public.limit_messages_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  if auth.uid() is not null and new.sender is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('messages:' || new.sender::text, 0));
  if (select count(*) from public.messages
      where sender = new.sender and created_at > now() - interval '24 hours') >= 2000 then
    raise exception 'too many messages in the last day' using errcode = 'check_violation';
  end if;
  if new.reaction is not null and (select count(*) from public.messages
      where sender = new.sender and recipient = new.recipient and reaction is not null
        and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too many reactions to one person in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;
