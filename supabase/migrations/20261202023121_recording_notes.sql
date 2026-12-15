create table public.recording_notes (
  id          uuid primary key default gen_random_uuid(),
  author      uuid not null default auth.uid() references auth.users on delete cascade,
  work_key    text not null check (length(work_key) between 1 and 400),
  title       text not null check (length(title) between 1 and 300),
  artist      text not null check (length(artist) between 1 and 300),
  length_s    integer not null check (length_s between 600 and 86400),
  start_s     integer not null check (start_s >= 0),
  end_s       integer,
  label       text not null check (length(btrim(label)) between 1 and 80),
  created_at  timestamptz not null default now(),
  check (start_s < length_s),
  check (end_s is null or (end_s > start_s and end_s <= length_s))
);
create index recording_notes_work on public.recording_notes (work_key, start_s);
create index recording_notes_author_time on public.recording_notes (author, created_at);

alter table public.recording_notes enable row level security;
revoke all on public.recording_notes from public, anon, authenticated;
grant select, delete on public.recording_notes to authenticated;
grant insert (work_key, title, artist, length_s, start_s, end_s, label) on public.recording_notes to authenticated;

create policy recording_notes_read on public.recording_notes for select to authenticated
  using (author = auth.uid() or not social_private.is_blocked(author, auth.uid()));
create policy recording_notes_add on public.recording_notes for insert to authenticated
  with check (author = auth.uid());
create policy recording_notes_remove on public.recording_notes for delete to authenticated
  using (author = auth.uid());

create function social_private.recording_note_rules() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.recording_notes
      where author = new.author and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too many notes in the last day' using errcode = 'check_violation';
  end if;
  new.label := btrim(new.label);
  return new;
end $$;
create trigger recording_notes_rules before insert on public.recording_notes
  for each row execute function social_private.recording_note_rules();
revoke execute on function social_private.recording_note_rules() from public, anon, authenticated;

create table public.recording_note_votes (
  note_id     uuid not null references public.recording_notes on delete cascade,
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  helpful     boolean not null,
  created_at  timestamptz not null default now(),
  primary key (note_id, user_id)
);
alter table public.recording_note_votes enable row level security;
revoke all on public.recording_note_votes from public, anon, authenticated;
grant select, delete on public.recording_note_votes to authenticated;
grant insert (note_id, helpful) on public.recording_note_votes to authenticated;

create policy recording_note_votes_own on public.recording_note_votes for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid()
              and exists (select 1 from public.recording_notes n where n.id = note_id
                          and n.author <> auth.uid()
                          and not social_private.is_blocked(n.author, auth.uid())));

create function public.recording_note_scores(p_ids uuid[]) returns table (note_id uuid, score integer)
language sql security definer set search_path = '' stable as $$
  select n.id, coalesce(sum(case when v.helpful then 1 when not v.helpful then -1 end), 0)::integer
  from public.recording_notes n
  left join public.recording_note_votes v
    on v.note_id = n.id and not social_private.is_blocked(v.user_id, auth.uid())
  where n.id = any(p_ids[1:200])
    and not social_private.is_blocked(n.author, auth.uid())
  group by n.id
$$;
revoke execute on function public.recording_note_scores(uuid[]) from public, anon;
grant execute on function public.recording_note_scores(uuid[]) to authenticated;

alter table public.reports
  add column note_id uuid references public.recording_notes on delete set null,
  drop constraint reports_one_subject,
  add constraint reports_one_subject check (
    (track_id is not null and num_nonnulls(reported_user, listen_title, listen_artist, comment_id, note_id, reported_words) = 0)
    or (track_id is null and reported_words is null and comment_id is null and note_id is null
        and num_nonnulls(reported_user, listen_title, listen_artist) = 3)
    or (track_id is null and reported_words is not null and reported_user is not null
        and num_nonnulls(listen_title, listen_artist) = 0
        and num_nonnulls(comment_id, note_id) <= 1)
  );

create or replace function social_private.report_comment_details() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  found_author uuid;
  found_words text;
begin
  new.reported_words := null;
  if new.comment_id is not null and new.note_id is not null then
    raise exception 'one thing per report' using errcode = 'check_violation';
  end if;
  if new.comment_id is not null then
    select author, body into found_author, found_words from public.song_comments where id = new.comment_id;
  elsif new.note_id is not null then
    select author, label into found_author, found_words from public.recording_notes where id = new.note_id;
  else
    return new;
  end if;
  if found_author is null or social_private.is_blocked(found_author, new.reporter) then
    raise exception 'nothing to report' using errcode = 'insufficient_privilege';
  end if;
  new.reported_user := found_author;
  new.reported_words := found_words;
  return new;
end $$;

drop policy reports_insert on public.reports;
create policy reports_insert on public.reports for insert to authenticated
  with check (reporter = auth.uid()
              and (reported_user is null or comment_id is not null or note_id is not null
                   or social_private.are_friends(reporter, reported_user)));

revoke all on public.reports from anon, authenticated;
grant insert (reporter, track_id, reported_user, listen_title, listen_artist, reason, comment_id, note_id)
  on public.reports to authenticated;
