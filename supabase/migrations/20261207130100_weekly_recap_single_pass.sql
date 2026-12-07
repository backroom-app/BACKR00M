create or replace function public.run_weekly_recap(week_end timestamptz default now()) returns integer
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
  top_t as (
    select user_id,
           jsonb_agg(jsonb_build_object('title', title, 'artist', artist, 'plays', n) order by r) as top_tracks,
           max(title) filter (where r = 1) as t1_title, max(n) filter (where r = 1) as t1_n
      from tracks where r <= 3 group by user_id
  ),
  top_a as (
    select user_id,
           jsonb_agg(jsonb_build_object('artist', artist, 'plays', n, 'tracks', track_count) order by r) as top_artists,
           max(artist) filter (where r = 1) as a1_artist, max(secs) filter (where r = 1) as a1_secs
      from artists where r <= 5 group by user_id
  ),
  built as (
    select t.user_id, t.n, t.secs,
           case
             when t.night >= 0.4 * t.secs then jsonb_build_object('key', 'night_owl', 'emoji', '🦉', 'title', 'Night Owl',
               'detail', round(100.0 * t.night / t.secs) || '% of your listening was after 11 PM')
             when t.morning >= 0.4 * t.secs then jsonb_build_object('key', 'early_bird', 'emoji', '🐦', 'title', 'Early Bird',
               'detail', round(100.0 * t.morning / t.secs) || '% of your listening was before 9 AM')
             when a.a1_secs >= 0.5 * t.secs then jsonb_build_object('key', 'superfan', 'emoji', '⭐', 'title', 'Superfan',
               'detail', round(100.0 * a.a1_secs / t.secs) || '% of your listening was ' || a.a1_artist)
             when k.t1_n >= greatest(5, 0.25 * t.n) then jsonb_build_object('key', 'on_repeat', 'emoji', '🔁', 'title', 'On Repeat',
               'detail', 'You played ' || k.t1_title || ' ' || k.t1_n || ' times')
             when t.artist_count >= 20 then jsonb_build_object('key', 'explorer', 'emoji', '🧭', 'title', 'Explorer',
               'detail', t.artist_count || ' different artists this week')
             else jsonb_build_object('key', 'steady', 'emoji', '🎧', 'title', 'Steady Listener',
               'detail', t.n || ' plays this week')
           end as sign,
           k.top_tracks, a.top_artists
      from totals t
      join top_a a on a.user_id = t.user_id
      join top_t k on k.user_id = t.user_id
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
  ),
  top_songs as (
    select school, artist, user_id, jsonb_agg(jsonb_build_object('title', title, 'plays', n) order by r) as songs
      from songs where r <= 3 group by school, artist, user_id
  )
  insert into public.school_listeners (school, week_start, artist, artist_rank, user_id, rank, plays, seconds, songs)
  select u.school, w_start, u.artist, a.r, u.user_id, u.r, u.n, u.secs, s.songs
    from per_user u
    join top_artists a on a.school = u.school and a.artist = u.artist
    left join top_songs s on s.school = u.school and s.artist = u.artist and s.user_id = u.user_id
   where a.r <= 10 and u.r <= 50;

  delete from public.school_weeks     where week_start < w_start - 7;
  delete from public.school_tracks    where week_start < w_start - 7;
  delete from public.school_listeners where week_start < w_start - 7;
  delete from public.plays where played_at < week_end - interval '8 days';

  return made;
end $$;
