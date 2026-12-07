revoke select, insert, update, delete on public.profiles from authenticated;
grant select (id, handle, display_name, avatar_key, profile_song, favorites) on public.profiles to authenticated;
grant update (handle, display_name, profile_song, favorites) on public.profiles to authenticated;

alter table public.profiles add column school_since timestamptz;

create function social_private.my_school_since() returns date
language sql security definer set search_path = '' stable as $$
  select coalesce((select school_since from public.profiles where id = auth.uid()), '-infinity'::timestamptz)::date
$$;
revoke execute on function social_private.my_school_since() from public, anon;
grant execute on function social_private.my_school_since() to authenticated;

create function public.my_school() returns text
language sql security definer set search_path = '' stable as $$
  select school from public.profiles where id = auth.uid()
$$;
revoke execute on function public.my_school() from public, anon;
grant execute on function public.my_school() to authenticated;

create function public.set_school(p_school text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  wanted text := nullif(btrim(p_school), '');
begin
  if auth.uid() is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  if wanted is not null and length(wanted) > 120 then
    raise exception 'school name too long' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.profiles where id = auth.uid()
              and school is distinct from wanted and school_since > now() - interval '30 days') then
    raise exception 'school can change once every 30 days' using errcode = 'check_violation';
  end if;
  update public.profiles set school = wanted, school_since = now()
   where id = auth.uid() and school is distinct from wanted;
end $$;
revoke execute on function public.set_school(text) from public, anon;
grant execute on function public.set_school(text) to authenticated;

drop policy school_weeks_read on public.school_weeks;
create policy school_weeks_read on public.school_weeks for select to authenticated
  using (school = social_private.my_school() and week_start >= social_private.my_school_since());
drop policy school_listeners_read on public.school_listeners;
create policy school_listeners_read on public.school_listeners for select to authenticated
  using (school = social_private.my_school() and week_start >= social_private.my_school_since()
         and not social_private.is_blocked(user_id, auth.uid()));

create or replace function public.school_chart(p_week date default null)
returns table (week_start date, rank smallint, title text, artist text, plays integer, last_rank smallint, listeners uuid[])
language sql security definer set search_path = '' stable as $$
  select t.week_start, t.rank, t.title, t.artist, t.plays, t.last_rank,
         array(select x.l from unnest(t.listeners) with ordinality as x(l, o)
                where not social_private.is_blocked(x.l, auth.uid()) order by x.o)
    from public.school_tracks t
   where t.school = social_private.my_school()
     and t.week_start >= social_private.my_school_since()
     and t.week_start = coalesce(p_week, (select max(w.week_start) from public.school_tracks w where w.school = t.school))
   order by t.rank
$$;

revoke delete on public.plays from authenticated;
revoke select, update, delete on public.reports from authenticated;

revoke all on all sequences in schema public from anon, authenticated;
alter default privileges in schema public revoke all on sequences from anon, authenticated;

alter default privileges revoke execute on functions from public;
alter default privileges in schema public revoke execute on functions from authenticated;
revoke execute on function public.song_json_ok(jsonb), public.song_list_json_ok(jsonb) from public, anon;
grant execute on function public.song_json_ok(jsonb), public.song_list_json_ok(jsonb) to authenticated, service_role;
