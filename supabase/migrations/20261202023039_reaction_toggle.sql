delete from public.messages m
using public.messages newer
where m.reaction is not null
  and newer.reaction = m.reaction
  and newer.sender = m.sender
  and newer.recipient = m.recipient
  and newer.song_title = m.song_title
  and newer.song_artist = m.song_artist
  and newer.id > m.id;

create unique index messages_one_reaction on public.messages
  (sender, recipient, reaction, song_title, song_artist) where reaction is not null;

grant delete on public.messages to authenticated;
create policy messages_remove_reaction on public.messages for delete to authenticated
  using (sender = auth.uid() and reaction is not null);
