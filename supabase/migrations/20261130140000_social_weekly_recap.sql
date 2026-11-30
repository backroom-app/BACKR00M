-- Social piece 4: the Sunday weekly recap (sign, top 3 tracks, top 5 artists) and school rankings,
-- built from the week's plays and written only by the server. People who turned off school rankings
-- are left out of them. Plays older than the week the recap needs are deleted on each run.

alter table public.profiles
  add column school text check (school is null or length(school) between 1 and 120);

alter table public.plays
  add column local_hour smallint check (local_hour between 0 and 23);

create table public.recaps (
  id           bigint generated always as identity primary key,
  user_id      uuid not null references auth.users on delete cascade,
  week_start   date not null,
  plays        integer not null,
  seconds      bigint not null,
  sign         jsonb not null,
  top_tracks   jsonb not null,
  top_artists  jsonb not null,
  created_at   timestamptz not null default now(),
  unique (user_id, week_start)
);

create table public.school_weeks (
  school      text not null,
  week_start  date not null,
  students    integer not null,
  primary key (school, week_start)
);

create table public.school_tracks (
  school      text not null,
  week_start  date not null,
  rank        smallint not null check (rank between 1 and 50),
  title       text not null,
  artist      text not null,
  plays       integer not null,
  last_rank   smallint,
  listeners   uuid[] not null,
  primary key (school, week_start, rank)
);

create table public.school_listeners (
  school       text not null,
  week_start   date not null,
  artist       text not null,
  artist_rank  smallint not null,
  user_id      uuid not null references auth.users on delete cascade,
  rank         smallint not null,
  plays        integer not null,
  seconds      bigint not null,
  songs        jsonb not null,
  primary key (school, week_start, artist, user_id)
);

alter table public.notifications add column recap_id bigint references public.recaps on delete cascade;
alter table public.notifications drop constraint notifications_check;
alter table public.notifications add constraint notifications_points_at_one
  check ((kind = 'reaction') = (message_id is not null) and (kind = 'recap') = (recap_id is not null));

alter table public.recaps           enable row level security;
alter table public.school_weeks     enable row level security;
alter table public.school_tracks    enable row level security;
alter table public.school_listeners enable row level security;
revoke all on public.recaps, public.school_weeks, public.school_tracks, public.school_listeners from anon, authenticated;
grant select on public.recaps, public.school_weeks, public.school_tracks, public.school_listeners to authenticated;

create function social_private.my_school() returns text
language sql security definer set search_path = '' stable as $$
  select school from public.profiles where id = auth.uid()
$$;
revoke execute on function social_private.my_school() from public, anon;
grant execute on function social_private.my_school() to authenticated;

create policy recaps_own on public.recaps for select to authenticated using (user_id = auth.uid());
create policy school_weeks_read on public.school_weeks for select to authenticated
  using (school = social_private.my_school());
create policy school_tracks_read on public.school_tracks for select to authenticated
  using (school = social_private.my_school());
create policy school_listeners_read on public.school_listeners for select to authenticated
  using (school = social_private.my_school() and not social_private.is_blocked(user_id, auth.uid()));

create function public.leave_school_rankings(u uuid) returns void
language sql security definer set search_path = '' as $$
  delete from public.school_listeners where user_id = u;
  update public.school_tracks set listeners = array_remove(listeners, u) where u = any(listeners);
$$;

create function public.rankings_opt_out() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if not new.school_rankings then
    perform public.leave_school_rankings(new.user_id);
  end if;
  return new;
end $$;
create trigger social_settings_rankings_opt_out after insert or update of school_rankings on public.social_settings
  for each row execute function public.rankings_opt_out();

create function public.school_changed() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.school is distinct from old.school then
    perform public.leave_school_rankings(new.id);
  end if;
  return new;
end $$;
create trigger profiles_school_changed after update of school on public.profiles
  for each row execute function public.school_changed();

create function public.run_weekly_recap(week_end timestamptz default now()) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  w_from  timestamptz := week_end - interval '7 days';
  w_start date := (w_from at time zone 'utc')::date;
  made    integer;
begin
  with p as (
    select user_id, title, artist, seconds, local_hour from public.plays
     where played_at >= w_from and played_at < week_end
  ),
  totals as (
    select user_id, count(*)::int as n, sum(seconds)::bigint as secs,
           count(distinct artist)::int as artist_count,
           sum(seconds) filter (where local_hour in (23, 0, 1, 2, 3, 4)) as night,
           sum(seconds) filter (where local_hour between 5 and 8) as morning
      from p group by user_id having count(*) >= 5
  ),
  tracks as (
    select user_id, title, artist, count(*)::int as n,
           row_number() over (partition by user_id order by count(*) desc, sum(seconds) desc, title, artist) as r
      from p group by user_id, title, artist
  ),
  artists as (
    select user_id, artist, count(*)::int as n, count(distinct title)::int as track_count, sum(seconds)::bigint as secs,
           row_number() over (partition by user_id order by count(*) desc, sum(seconds) desc, artist) as r
      from p group by user_id, artist
  ),
  built as (
    select t.user_id, t.n, t.secs,
           case
             when t.night >= 0.4 * t.secs then jsonb_build_object('key', 'night_owl', 'emoji', '🦉', 'title', 'Night Owl',
               'detail', round(100.0 * t.night / t.secs) || '% of your listening was after 11 PM')
             when t.morning >= 0.4 * t.secs then jsonb_build_object('key', 'early_bird', 'emoji', '🐦', 'title', 'Early Bird',
               'detail', round(100.0 * t.morning / t.secs) || '% of your listening was before 9 AM')
             when a1.secs >= 0.5 * t.secs then jsonb_build_object('key', 'superfan', 'emoji', '⭐', 'title', 'Superfan',
               'detail', round(100.0 * a1.secs / t.secs) || '% of your listening was ' || a1.artist)
             when k1.n >= greatest(5, 0.25 * t.n) then jsonb_build_object('key', 'on_repeat', 'emoji', '🔁', 'title', 'On Repeat',
               'detail', 'You played ' || k1.title || ' ' || k1.n || ' times')
             when t.artist_count >= 20 then jsonb_build_object('key', 'explorer', 'emoji', '🧭', 'title', 'Explorer',
               'detail', t.artist_count || ' different artists this week')
             else jsonb_build_object('key', 'steady', 'emoji', '🎧', 'title', 'Steady Listener',
               'detail', t.n || ' plays this week')
           end as sign,
           (select jsonb_agg(jsonb_build_object('title', k.title, 'artist', k.artist, 'plays', k.n) order by k.r)
              from tracks k where k.user_id = t.user_id and k.r <= 3) as top_tracks,
           (select jsonb_agg(jsonb_build_object('artist', a.artist, 'plays', a.n, 'tracks', a.track_count) order by a.r)
              from artists a where a.user_id = t.user_id and a.r <= 5) as top_artists
      from totals t
      join artists a1 on a1.user_id = t.user_id and a1.r = 1
      join tracks k1 on k1.user_id = t.user_id and k1.r = 1
  ),
  saved as (
    insert into public.recaps (user_id, week_start, plays, seconds, sign, top_tracks, top_artists)
    select user_id, w_start, n, secs, sign, top_tracks, top_artists from built
    on conflict (user_id, week_start) do nothing
    returning id, user_id
  ),
  told as (
    insert into public.notifications (user_id, kind, recap_id)
    select user_id, 'recap', id from saved
    returning 1
  )
  select count(*) into made from told;

  delete from public.school_weeks     where week_start = w_start;
  delete from public.school_tracks    where week_start = w_start;
  delete from public.school_listeners where week_start = w_start;

  insert into public.school_weeks (school, week_start, students)
  select school, w_start, count(*) from public.profiles where school is not null group by school;

  with members as (
    select pr.id as user_id, pr.school from public.profiles pr
      left join public.social_settings s on s.user_id = pr.id
     where pr.school is not null and coalesce(s.school_rankings, true)
  ),
  sp as (
    select m.school, p.user_id, p.title, p.artist from public.plays p join members m on m.user_id = p.user_id
     where p.played_at >= w_from and p.played_at < week_end
  ),
  per_user as (
    select school, title, artist, user_id, count(*) as n from sp group by school, title, artist, user_id
  ),
  ranked as (
    select school, title, artist, sum(n)::int as n,
           (array_agg(user_id order by n desc, user_id))[1:20] as listeners,
           row_number() over (partition by school order by sum(n) desc, title, artist) as r
      from per_user group by school, title, artist
  )
  insert into public.school_tracks (school, week_start, rank, title, artist, plays, last_rank, listeners)
  select r.school, w_start, r.r, r.title, r.artist, r.n,
         (select l.rank from public.school_tracks l
           where l.school = r.school and l.week_start = w_start - 7 and l.title = r.title and l.artist = r.artist),
         r.listeners
    from ranked r where r.r <= 50;

  with members as (
    select pr.id as user_id, pr.school from public.profiles pr
      left join public.social_settings s on s.user_id = pr.id
     where pr.school is not null and coalesce(s.school_rankings, true)
  ),
  sp as (
    select m.school, p.user_id, p.title, p.artist, p.seconds from public.plays p join members m on m.user_id = p.user_id
     where p.played_at >= w_from and p.played_at < week_end
  ),
  top_artists as (
    select school, artist, row_number() over (partition by school order by count(*) desc, artist) as r
      from sp group by school, artist
  ),
  per_user as (
    select school, artist, user_id, count(*)::int as n, sum(seconds)::bigint as secs,
           row_number() over (partition by school, artist order by count(*) desc, sum(seconds) desc, user_id) as r
      from sp group by school, artist, user_id
  ),
  songs as (
    select school, artist, user_id, title, count(*)::int as n,
           row_number() over (partition by school, artist, user_id order by count(*) desc, title) as r
      from sp group by school, artist, user_id, title
  )
  insert into public.school_listeners (school, week_start, artist, artist_rank, user_id, rank, plays, seconds, songs)
  select u.school, w_start, u.artist, a.r, u.user_id, u.r, u.n, u.secs,
         (select jsonb_agg(jsonb_build_object('title', s.title, 'plays', s.n) order by s.r) from songs s
           where s.school = u.school and s.artist = u.artist and s.user_id = u.user_id and s.r <= 3)
    from per_user u join top_artists a on a.school = u.school and a.artist = u.artist
   where a.r <= 10 and u.r <= 50;

  delete from public.school_weeks     where week_start < w_start - 7;
  delete from public.school_tracks    where week_start < w_start - 7;
  delete from public.school_listeners where week_start < w_start - 7;
  delete from public.plays where played_at < week_end - interval '8 days';

  return made;
end $$;

revoke execute on function public.run_weekly_recap(timestamptz), public.leave_school_rankings(uuid),
  public.rankings_opt_out(), public.school_changed() from public, anon, authenticated;
grant execute on function public.run_weekly_recap(timestamptz) to service_role;
