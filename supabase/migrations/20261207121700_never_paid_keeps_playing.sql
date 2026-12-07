create or replace function public.track_playable(p_track uuid) returns boolean
language plpgsql security definer set search_path = '' stable as $$
declare
  t record;
  e record;
  had_row boolean;
  v_tier text;
  v_lapse timestamptz;
begin
  select tr.id, tr.owner, tr.created_at, tr.uploaded, tr.removed_at into t from public.tracks tr where tr.id = p_track;
  if not found or not t.uploaded or t.removed_at is not null then
    return false;
  end if;
  select s.tier into v_tier from public.lantern_state(t.owner) s;
  if v_tier <> 'free' then
    return true;
  end if;
  select en.plan, en.pro_until, en.source, en.revoked_at, en.lapsed_at into e from public.entitlements en where en.user_id = t.owner;
  had_row := found;
  if (not had_row
      or (e.plan = 'free' and e.source is null and e.pro_until is null and e.revoked_at is null and e.lapsed_at is null))
     and not exists (select 1 from public.apple_transactions a where a.user_id = t.owner) then
    return true;
  end if;
  if had_row and e.revoked_at is null then
    v_lapse := least(e.lapsed_at, case when e.plan = 'pro' then e.pro_until end);
    if v_lapse > now() - interval '30 days' then
      return true;
    end if;
  end if;
  return (select coalesce(sum(x.bytes), 0) from public.tracks x
           where x.owner = t.owner and x.uploaded and x.removed_at is null
             and (x.created_at, x.id) <= (t.created_at, t.id)) <= 1073741824;
end $$;

revoke execute on function public.track_playable(uuid) from public, anon, authenticated;
grant execute on function public.track_playable(uuid) to service_role;
