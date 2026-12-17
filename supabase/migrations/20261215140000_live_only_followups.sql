create index pro_pass_songs_comment on public.pro_pass_songs (comment_id) where comment_id is not null;
create index recording_note_votes_user on public.recording_note_votes (user_id);
create index reports_comment on public.reports (comment_id) where comment_id is not null;
create index reports_note on public.reports (note_id) where note_id is not null;
create index reports_reported_user on public.reports (reported_user) where reported_user is not null;
create index song_comment_reactions_user on public.song_comment_reactions (user_id);
alter table social_private.autoplay_salt enable row level security;
alter table social_private.autoplay_pair_days enable row level security;
