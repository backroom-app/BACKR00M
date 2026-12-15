drop policy messages_send on public.messages;
create policy messages_send on public.messages for insert to authenticated
  with check (sender = auth.uid()
              and social_private.are_friends(sender, recipient)
              and (social_private.takes_messages(recipient)
                   or (body is null
                       and reaction = any (array['🚫', '🤯', '🧠⚡', '🍔', '🔥', '😭', '🫡', '💀', '🤝'])
                       and exists (select 1 from public.listening_now l
                                    where l.user_id = messages.recipient
                                      and l.title = messages.song_title
                                      and l.artist = messages.song_artist))));
