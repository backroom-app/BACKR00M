create function social_private.count_contribution_for_pass() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  cur public.entitlements%rowtype;
  had_row boolean;
  songs integer;
  v_until timestamptz;
begin
  perform pg_advisory_xact_lock(hashtextextended('lantern:' || new.user_id::text, 0));
  if exists (select 1 from public.pro_passes where user_id = new.user_id) then
    return null;
  end if;
  select count(distinct c.song_id) into songs
    from public.contribution_events ce
    join public.comments c on c.id = ce.comment_id
   where ce.user_id = new.user_id;
  if songs < 20 then
    return null;
  end if;
  insert into public.pro_passes (user_id, ends_at) values (new.user_id, now() + interval '7 days')
    on conflict do nothing;
  if not found then
    return null;
  end if;
  select * into cur from public.entitlements where user_id = new.user_id for update;
  had_row := found;
  if had_row and cur.revoked_at is null and cur.plan = 'lifetime' then
    return null;
  end if;
  v_until := least(
    case when had_row and cur.source = 'grant' and cur.revoked_at is null and cur.plan = 'pro' and cur.pro_until > now()
         then cur.pro_until else now() end + interval '7 days',
    now() + interval '10 years' - interval '1 minute');
  update public.pro_passes set ends_at = v_until where user_id = new.user_id;
  perform public.set_grant(new.user_id, 'pro', v_until,
                           case when had_row and cur.source = 'grant' then cur.storage_bytes end);
  return null;
end $$;
revoke execute on function social_private.count_contribution_for_pass() from public, anon, authenticated;

create trigger contribution_events_count_for_pass after insert on public.contribution_events
  for each row execute function social_private.count_contribution_for_pass();
