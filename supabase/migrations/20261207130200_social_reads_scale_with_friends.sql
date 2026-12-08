create function social_private.friend_ids(u uuid) returns setof uuid
language sql security definer set search_path = '' stable as $$
  select case when f.requester = u then f.addressee else f.requester end
    from public.friendships f
   where f.status = 'accepted' and (f.requester = u or f.addressee = u)
     and not social_private.is_blocked(f.requester, f.addressee)
$$;
revoke execute on function social_private.friend_ids(uuid) from public, anon;
grant execute on function social_private.friend_ids(uuid) to authenticated;

drop policy listening_friends on public.listening_now;
create policy listening_friends on public.listening_now for select to authenticated
  using (user_id in (select social_private.friend_ids((select auth.uid()))) and not social_private.is_ghost(user_id));

create function public.friends_listening()
returns table (user_id uuid, title text, artist text, started_at timestamptz,
               id uuid, handle text, display_name text, profile_song jsonb, favorites jsonb)
language sql security definer set search_path = '' stable as $$
  select l.user_id, l.title, l.artist, l.started_at, p.id, p.handle, p.display_name, p.profile_song, p.favorites
    from social_private.friend_ids(auth.uid()) f(id)
    join public.listening_now l on l.user_id = f.id
    join public.profiles p on p.id = l.user_id
   where not social_private.is_ghost(l.user_id)
   order by l.started_at desc
$$;
revoke execute on function public.friends_listening() from public, anon;
grant execute on function public.friends_listening() to authenticated;

create extension if not exists pg_trgm with schema extensions;
create index profiles_handle_trgm on public.profiles using gin (handle extensions.gin_trgm_ops);
create index profiles_display_name_trgm on public.profiles using gin (display_name extensions.gin_trgm_ops);

create function public.find_people(q text)
returns table (id uuid, handle text, display_name text, profile_song jsonb, favorites jsonb)
language sql security definer set search_path = '' stable as $$
  with typed as (
    select '%' || replace(replace(replace(btrim(q), '\', '\\'), '%', '\%'), '_', '\_') || '%' as pattern
     where length(btrim(q)) between 3 and 60
  )
  select p.id, p.handle, p.display_name, p.profile_song, p.favorites
    from public.profiles p, typed t
   where (p.handle ilike t.pattern or p.display_name ilike t.pattern)
     and p.id <> auth.uid()
     and not social_private.is_blocked(p.id, auth.uid())
   limit 25
$$;
revoke execute on function public.find_people(text) from public, anon;
grant execute on function public.find_people(text) to authenticated;
