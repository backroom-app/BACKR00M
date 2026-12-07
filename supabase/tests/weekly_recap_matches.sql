do $$
declare
  wk_end   timestamptz := date_trunc('hour', now());
  wk_from  timestamptz := wk_end - interval '7 days';
  wk_start date := (wk_from at time zone 'utc')::date;
  cnt      bigint;
  made     int;
  missing  text;
  passed   text[] := '{}';
begin
  create temp table seed_users on commit drop as
    select u, md5('weekly-recap-matches-' || u)::uuid as id from generate_series(1, 80) u;
  insert into auth.users (id, email, aud, role)
    select id, id || '@rules.invalid', 'authenticated', 'authenticated' from seed_users;
  update public.profiles p set school = case s.u % 5 when 0 then 'North High' when 1 then 'South High'
                                                     when 2 then 'North High' when 3 then 'East High' end
    from seed_users s where p.id = s.id;
  insert into public.social_settings (user_id, school_rankings)
    select id, u % 7 <> 3 from seed_users where u % 4 = 0;

  insert into public.plays (user_id, title, artist, seconds, local_hour, played_at)
  select s.id,
         case when s.u % 10 = 4 and g % 3 = 0 then 'Loop'
              else 'Song ' || ((g * g + s.u) % (3 + s.u % 9)) end,
         case when s.u % 10 = 2 then 'Solo Artist'
              when s.u % 10 = 3 then 'Artist ' || g
              when s.u % 10 = 4 and g % 3 = 0 then 'Loop Artist'
              when s.u % 10 = 4 then 'Artist ' || g
              else 'Artist ' || ((g + s.u) % (1 + s.u % 6)) end,
         case when s.u % 13 = 0 then 200 else 60 + (g * 37 + s.u * 11) % 240 end,
         case when s.u % 10 = 0 then 1 + g % 3
              when s.u % 10 = 1 then 5 + g % 4
              when s.u % 11 = 5 then null
              else (g * 5 + s.u) % 24 end,
         case when g = 1 then wk_from
              when g = 2 then wk_end
              when g = 3 then wk_from - interval '1 second'
              when g = 4 then wk_end - interval '20 days'
              else wk_end - make_interval(secs => (g * 3607 + s.u * 61) % (7 * 86400 - 120) + 60) end
    from seed_users s cross join lateral generate_series(1, 4 + (s.u * 7) % 41) g;

  insert into public.school_tracks (school, week_start, rank, title, artist, plays, last_rank, listeners)
  select sc, wk_start - 7, r, 'Song ' || (r % 9), 'Artist ' || (r % 6), 50 - r, null, '{}'
    from unnest(array['North High', 'South High']) sc cross join generate_series(1, 20) r
   where r % 9 <> r % 6 or r < 6;

  create temp table want_recaps on commit drop as
  with p as (
    select user_id, title, artist, seconds, local_hour from public.plays
     where played_at >= wk_from and played_at < wk_end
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
  )
  select t.user_id, wk_start as week_start, t.n as plays, t.secs as seconds,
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
    join tracks k1 on k1.user_id = t.user_id and k1.r = 1;

  create temp table want_weeks on commit drop as
  select school, wk_start as week_start, count(*)::int as students from public.profiles where school is not null group by school;

  create temp table want_tracks on commit drop as
  with members as (
    select pr.id as user_id, pr.school from public.profiles pr
      left join public.social_settings s on s.user_id = pr.id
     where pr.school is not null and coalesce(s.school_rankings, true)
  ),
  sp as (
    select m.school, p.user_id, p.title, p.artist from public.plays p join members m on m.user_id = p.user_id
     where p.played_at >= wk_from and p.played_at < wk_end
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
  select r.school, wk_start as week_start, r.r::smallint as rank, r.title, r.artist, r.n as plays,
         (select l.rank from public.school_tracks l
           where l.school = r.school and l.week_start = wk_start - 7 and l.title = r.title and l.artist = r.artist) as last_rank,
         r.listeners
    from ranked r where r.r <= 50;

  create temp table want_listeners on commit drop as
  with members as (
    select pr.id as user_id, pr.school from public.profiles pr
      left join public.social_settings s on s.user_id = pr.id
     where pr.school is not null and coalesce(s.school_rankings, true)
  ),
  sp as (
    select m.school, p.user_id, p.title, p.artist, p.seconds from public.plays p join members m on m.user_id = p.user_id
     where p.played_at >= wk_from and p.played_at < wk_end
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
  select u.school, wk_start as week_start, u.artist, a.r::smallint as artist_rank, u.user_id, u.r::smallint as rank,
         u.n as plays, u.secs as seconds,
         (select jsonb_agg(jsonb_build_object('title', s.title, 'plays', s.n) order by s.r) from songs s
           where s.school = u.school and s.artist = u.artist and s.user_id = u.user_id and s.r <= 3) as songs
    from per_user u join top_artists a on a.school = u.school and a.artist = u.artist
   where a.r <= 10 and u.r <= 50;

  select string_agg(k, ', ') into missing
    from unnest(array['night_owl', 'early_bird', 'superfan', 'on_repeat', 'explorer', 'steady']) k
   where not exists (select 1 from want_recaps w where w.sign->>'key' = k);
  if missing is not null then raise exception 'FAIL: the seed no longer reaches every sign (missing %)', missing; end if;
  select count(*) into cnt from want_tracks where last_rank is not null;
  if cnt = 0 then raise exception 'FAIL: the seed no longer reaches a school chart row with last week''s rank'; end if;
  select count(*) into cnt from want_recaps;
  if cnt < 40 then raise exception 'FAIL: the seed makes only % recaps', cnt; end if;
  passed := array_append(passed, 'the seed reaches every sign, ties, plays on both week edges, opted-out members and last week''s ranks'::text);

  execute 'set local role service_role';
  made := public.run_weekly_recap(wk_end);
  execute 'reset role';
  select count(*) into cnt from want_recaps;
  if made <> cnt then raise exception 'FAIL: % recaps made, expected %', made, cnt; end if;

  select count(*) into cnt from (
    (select user_id, week_start, plays, seconds, sign, top_tracks, top_artists from public.recaps
     except all select * from want_recaps)
    union all
    (select * from want_recaps
     except all select user_id, week_start, plays, seconds, sign, top_tracks, top_artists from public.recaps)) d;
  if cnt <> 0 then raise exception 'FAIL: % recap row(s) differ from the expected rows', cnt; end if;
  select count(*) into cnt from public.recaps r
   where not exists (select 1 from public.notifications o where o.recap_id = r.id and o.user_id = r.user_id and o.kind = 'recap');
  if cnt <> 0 then raise exception 'FAIL: % recap(s) have no Inbox notification', cnt; end if;
  passed := array_append(passed, 'every recap row (plays, seconds, sign, top tracks, top artists) matches the expected rows, each with its notification'::text);

  select count(*) into cnt from (
    (select school, week_start, students from public.school_weeks except all select * from want_weeks)
    union all
    (select * from want_weeks except all select school, week_start, students from public.school_weeks)) d;
  if cnt <> 0 then raise exception 'FAIL: % school size row(s) differ', cnt; end if;
  select count(*) into cnt from (
    (select school, week_start, rank, title, artist, plays, last_rank, listeners from public.school_tracks
      where week_start = wk_start except all select * from want_tracks)
    union all
    (select * from want_tracks except all
     select school, week_start, rank, title, artist, plays, last_rank, listeners from public.school_tracks where week_start = wk_start)) d;
  if cnt <> 0 then raise exception 'FAIL: % school chart row(s) differ', cnt; end if;
  select count(*) into cnt from (
    (select school, week_start, artist, artist_rank, user_id, rank, plays, seconds, songs from public.school_listeners
     except all select * from want_listeners)
    union all
    (select * from want_listeners except all
     select school, week_start, artist, artist_rank, user_id, rank, plays, seconds, songs from public.school_listeners)) d;
  if cnt <> 0 then raise exception 'FAIL: % artist listener row(s) differ', cnt; end if;
  passed := array_append(passed, 'school sizes, the school chart (with last week''s rank) and the artist listeners match the expected rows'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
