drop trigger if exists reports_comment_details on public.reports;
drop function if exists social_private.report_comment_details();

drop policy if exists reports_insert on public.reports;
do $$
begin
  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'reports' and column_name = 'reported_words') then
    delete from public.reports where reported_words is not null or track_id is null and reported_user is not null and listen_title is null;
  end if;
end $$;
alter table public.reports
  drop constraint if exists reports_one_subject,
  drop column if exists comment_id,
  drop column if exists note_id,
  drop column if exists reported_words;
alter table public.reports
  add constraint reports_one_subject check (
    (track_id is not null and num_nonnulls(reported_user, listen_title, listen_artist) = 0)
    or (track_id is null and num_nonnulls(reported_user, listen_title, listen_artist) = 3)
  );
create policy reports_insert on public.reports for insert to authenticated
  with check (reporter = auth.uid()
              and (reported_user is null or social_private.are_friends(reporter, reported_user)));
revoke all on public.reports from anon, authenticated;
grant insert (reporter, track_id, reported_user, listen_title, listen_artist, reason)
  on public.reports to authenticated;

drop function if exists public.song_comment_ranks(text);
drop function if exists public.song_comment_scores(uuid[]);
drop function if exists public.recording_note_scores(uuid[]);
drop table if exists public.pro_pass_songs;
drop table if exists public.song_comment_reactions;
drop table if exists public.song_comments;
drop table if exists public.recording_note_votes;
drop table if exists public.recording_notes;
drop function if exists social_private.count_comment_for_pass();
drop function if exists social_private.song_comment_rules();
drop function if exists social_private.recording_note_rules();
drop function if exists social_private.count_post(uuid, text);
drop function if exists social_private.comment_words(text);
drop table if exists social_private.comment_posts;
