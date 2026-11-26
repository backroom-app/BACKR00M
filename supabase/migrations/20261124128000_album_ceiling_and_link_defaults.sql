create or replace function public.limit_drops_per_owner() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.drops
      where owner = new.owner and created_at > now() - interval '1 hour') >= 100 then
    raise exception 'too many albums created in the last hour' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.drops where owner = new.owner) >= 1000 then
    raise exception 'too many albums' using errcode = 'check_violation';
  end if;
  return new;
end $$;

alter table public.share_links alter column allow_download set default true;
alter table public.share_links alter column expires_at set default (now() + interval '30 days');
