create function public.song_json_ok(s jsonb) returns boolean
language sql immutable set search_path = '' as $$
  select jsonb_typeof(s) = 'object'
     and jsonb_typeof(s -> 'title') = 'string'
     and jsonb_typeof(s -> 'artist') = 'string'
     and length(s ->> 'title') between 1 and 300
     and length(s ->> 'artist') between 1 and 300
     and length(s::text) <= 1000
$$;

create function public.song_list_json_ok(a jsonb) returns boolean
language sql immutable set search_path = '' as $$
  select jsonb_typeof(a) = 'array'
     and jsonb_array_length(a) <= 4
     and not exists (select 1 from jsonb_array_elements(a) e where not public.song_json_ok(e))
$$;

alter table public.profiles
  add constraint profiles_profile_song_shape check (profile_song is null or public.song_json_ok(profile_song)) not valid,
  add constraint profiles_favorites_shape check (favorites is null or public.song_list_json_ok(favorites)) not valid,
  add constraint profiles_avatar_key_length check (avatar_key is null or length(avatar_key) <= 300) not valid;

alter table public.tracks
  add constraint tracks_artist_text_length check (artist_text is null or length(artist_text) <= 300) not valid,
  add constraint tracks_duration_range check (duration_s is null or (duration_s >= 0 and duration_s <= 86400)) not valid;
