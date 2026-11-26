-- Takedowns (App Review 1.2): the operator can remove a track without deleting
-- the owner's account. A removed track no longer plays for anyone, including
-- its owner, and its share links stop serving it. Users can't set or clear it
-- (it is not in their UPDATE column grant).
alter table public.tracks add column removed_at timestamptz;
alter table public.tracks add column removed_reason text;

-- Reports get a triage status so nothing is lost between "filed" and "handled".
alter table public.reports add column status text not null default 'open'
  check (status in ('open', 'removed', 'dismissed'));
create index reports_open_idx on public.reports (created_at) where status = 'open';

-- Operator helper: remove a track and close its reports in one call.
-- Run from the SQL editor (service role); not callable through the API.
create function public.takedown_track(p_track uuid, p_reason text) returns void
language sql security definer set search_path = '' as $$
  update public.tracks set removed_at = now(), removed_reason = p_reason where id = p_track;
  update public.reports set status = 'removed' where track_id = p_track and status = 'open';
$$;
revoke execute on function public.takedown_track(uuid, text) from public, anon, authenticated;
