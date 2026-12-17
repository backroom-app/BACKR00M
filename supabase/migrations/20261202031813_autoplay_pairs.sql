create table social_private.autoplay_salt (
  only_row boolean primary key default true check (only_row),
  salt     text not null
);
insert into social_private.autoplay_salt (salt) values (encode(extensions.gen_random_bytes(32), 'hex'));
revoke all on social_private.autoplay_salt from public, anon, authenticated;

create table social_private.autoplay_pair_days (
  pair_from   text not null check (char_length(pair_from) between 3 and 200),
  pair_to     text not null check (char_length(pair_to) between 3 and 200),
  contributor text not null,
  day         date not null default current_date,
  primary key (pair_from, pair_to, contributor, day)
);
create index autoplay_pair_days_from on social_private.autoplay_pair_days (pair_from);
create index autoplay_pair_days_contributor_day on social_private.autoplay_pair_days (contributor, day);
revoke all on social_private.autoplay_pair_days from public, anon, authenticated;

create function social_private.autoplay_contributor() returns text
language sql stable security definer set search_path = '' as $f$
  select encode(extensions.hmac(auth.uid()::text, s.salt, 'sha256'), 'hex') from social_private.autoplay_salt s
$f$;
revoke execute on function social_private.autoplay_contributor() from public, anon, authenticated;

create function public.autoplay_share_pairs(pairs jsonb) returns int
language plpgsql security definer set search_path = '' as $f$
declare
  me text;
  room int;
  kept int := 0;
  entry jsonb;
  a text;
  b text;
  added int;
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  if jsonb_typeof(pairs) <> 'array' then raise exception 'pairs must be a list'; end if;
  me := social_private.autoplay_contributor();
  select 500 - count(*) into room from social_private.autoplay_pair_days
    where contributor = me and day = current_date;
  for entry in select value from jsonb_array_elements(pairs) loop
    exit when room <= 0;
    continue when jsonb_typeof(entry) <> 'object';
    a := lower(trim(entry ->> 'from'));
    b := lower(trim(entry ->> 'to'));
    continue when a is null or b is null or a = b
      or char_length(a) not between 3 and 200 or char_length(b) not between 3 and 200;
    insert into social_private.autoplay_pair_days (pair_from, pair_to, contributor)
      values (a, b, me) on conflict do nothing;
    get diagnostics added = row_count;
    kept := kept + added;
    room := room - added;
  end loop;
  return kept;
end $f$;
revoke execute on function public.autoplay_share_pairs(jsonb) from public, anon;
grant execute on function public.autoplay_share_pairs(jsonb) to authenticated;

create function public.autoplay_played_after(song text)
returns table (song_key text, people int)
language sql stable security definer set search_path = '' as $f$
  select d.pair_to, count(distinct d.contributor)::int
  from social_private.autoplay_pair_days d
  where auth.uid() is not null and d.pair_from = lower(trim(song))
  group by d.pair_to
  having count(distinct d.contributor) >= 5
  order by 2 desc, 1
  limit 50
$f$;
revoke execute on function public.autoplay_played_after(text) from public, anon;
grant execute on function public.autoplay_played_after(text) to authenticated;
