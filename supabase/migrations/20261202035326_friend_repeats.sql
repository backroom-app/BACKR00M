alter table public.social_settings add column share_repeats boolean not null default false;

create function public.friends_on_repeat()
returns table (friend uuid, friend_name text, title text, artist text, plays int)
language sql stable security definer set search_path = '' as $f$
  select p.user_id, coalesce(pr.display_name, 'A friend'), p.title, p.artist, count(*)::int
  from public.plays p
  join public.social_settings s on s.user_id = p.user_id and s.share_repeats
  left join public.profiles pr on pr.id = p.user_id
  where auth.uid() is not null
    and p.user_id <> auth.uid()
    and p.played_at > now() - interval '7 days'
    and social_private.are_friends(p.user_id, auth.uid())
    and not social_private.is_ghost(p.user_id)
  group by p.user_id, pr.display_name, p.title, p.artist
  having count(*) >= 3
  order by 5 desc, 3
  limit 40
$f$;
revoke execute on function public.friends_on_repeat() from public, anon;
grant execute on function public.friends_on_repeat() to authenticated;

create function social_private.drop_old_plays() returns trigger
language plpgsql security definer set search_path = '' as $f$
begin
  delete from public.plays where user_id = new.user_id and played_at < now() - interval '8 days';
  return new;
end $f$;
revoke execute on function social_private.drop_old_plays() from public, anon, authenticated;

create trigger plays_drop_old after insert on public.plays
  for each row execute function social_private.drop_old_plays();
