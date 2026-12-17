create table if not exists public.crash_reports (
  id bigint generated always as identity primary key,
  received_on date not null default (now() at time zone 'utc')::date,
  kind text not null check (kind in ('crash', 'hang')),
  app_version text not null check (app_version ~ '^[0-9A-Za-z.\-]{1,24}$'),
  app_build text not null check (app_build ~ '^[0-9A-Za-z.\-]{1,24}$'),
  os_version text not null check (os_version ~ '^[0-9A-Za-z.() \-]{1,48}$'),
  device text not null check (device ~ '^[A-Za-z]{1,16}[0-9]{0,3}$'),
  arch text check (arch ~ '^[0-9A-Za-z_]{1,16}$'),
  exception_type integer,
  exception_code bigint,
  signal integer,
  exception_name text check (exception_name ~ '^[0-9A-Za-z_.]{1,64}$'),
  termination text check (length(termination) <= 300),
  hang_ms integer check (hang_ms between 0 and 3600000),
  frames jsonb not null check (jsonb_typeof(frames) = 'array' and jsonb_array_length(frames) <= 64)
);
alter table public.crash_reports enable row level security;
revoke all on table public.crash_reports from public, anon, authenticated;
grant select, delete on table public.crash_reports to service_role;
create index if not exists crash_reports_received_on on public.crash_reports (received_on);

create table if not exists public.crash_report_intake (
  hour timestamptz primary key,
  taken integer not null default 0
);
alter table public.crash_report_intake enable row level security;
revoke all on table public.crash_report_intake from public, anon, authenticated;

create or replace function public.redact_text(t text) returns text
language plpgsql immutable set search_path = '' as $$
declare
  r text[];
  out text := t;
begin
  if t is null then
    return null;
  end if;
  foreach r slice 1 in array array[
    ['eyJ[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]*', '<token>', 'g'],
    ['bearer\s+\S+', 'Bearer <token>', 'gi'],
    ['[A-Za-z][A-Za-z0-9+.-]*://\S*', '<url>', 'g'],
    ['(token|key|secret|password|passwd|auth|session|code|sig|signature)=[^&\s]+', '\1=<secret>', 'gi'],
    ['[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}', '<email>', 'g'],
    ['\S+@\S+', '<email>', 'g'],
    ['@[A-Za-z0-9_.]{2,}', '<handle>', 'g'],
    ['[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}', '<uuid>', 'g'],
    ['(~|\.{1,2})?/[A-Za-z][^\s/]*/[^\n]*', '<path>', 'g'],
    ['(?<![0-9.])[0-9]{1,3}(\.[0-9]{1,3}){3}(?![0-9.])', '<ip>', 'g'],
    ['(?<![A-Za-z0-9_:])([0-9A-Fa-f]{1,4})?(:[0-9A-Fa-f]{1,4})*::([0-9A-Fa-f]{1,4}(:[0-9A-Fa-f]{1,4})*)?(?![A-Za-z0-9_:])', '<ip>', 'g'],
    ['(?<![A-Za-z0-9_:])([0-9A-Fa-f]{1,4}:){7}[0-9A-Fa-f]{1,4}(?![A-Za-z0-9_:])', '<ip>', 'g'],
    ['(?<![0-9])(\+?[0-9]{1,3}[ .-])?\(?[0-9]{3}\)?[ .-]?[0-9]{3}[ .-][0-9]{4}(?![0-9])', '<phone>', 'g'],
    ['\+[0-9]{8,15}(?![0-9])', '<phone>', 'g'],
    ['"[^"]*"|''[^'']*''|“[^”]*”|‘[^’]*’', '<text>', 'g'],
    ['0x[0-9A-Fa-f]{9,}(?![0-9A-Za-z])', '<address>', 'g'],
    ['[A-Za-z0-9_+/=-]{33,}', '<token>', 'g'],
    ['(?=[A-Za-z0-9_+/=-]*[0-9])(?=[A-Za-z0-9_+/=-]*[A-Za-z])[A-Za-z0-9_+/=-]{16,}', '<token>', 'g'],
    ['(?<![0-9A-Za-z])[0-9]{6,}(?![0-9A-Za-z])', '<n>', 'g']
  ] loop
    out := regexp_replace(out, r[1], r[2], r[3]);
  end loop;
  return out;
end $$;
revoke execute on function public.redact_text(text) from public, anon, authenticated;

create or replace function public.crash_text_ok(t text) returns boolean
language sql immutable set search_path = '' as $$
  select t is null or (
    length(t) <= 300
    and t !~ '[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}'
    and t !~ '[^ ]@[^ ]+\.[A-Za-z]'
    and t !~* '[a-z][a-z0-9+.\-]*://'
    and t !~ '(^|[^0-9.])[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}($|[^0-9.])'
    and t !~ '/(var|private|Users|Library|mobile|Containers|Application)/'
    and t !~ '[A-Za-z0-9_\-]{33,}'
  )
$$;
revoke execute on function public.crash_text_ok(text) from public, anon, authenticated;

create or replace function public.crash_reports_redact() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.termination := nullif(left(btrim(regexp_replace(public.redact_text(new.termination), '\s+', ' ', 'g')), 300), '');
  if not public.crash_text_ok(new.termination) then
    new.termination := null;
  end if;
  if new.exception_name !~ '^[0-9A-Za-z_.]{1,64}$' then
    new.exception_name := null;
  end if;
  return new;
end $$;
revoke execute on function public.crash_reports_redact() from public, anon, authenticated;
drop trigger if exists crash_reports_redact on public.crash_reports;
create trigger crash_reports_redact before insert or update on public.crash_reports
  for each row execute function public.crash_reports_redact();

create or replace function public.submit_crash_report(p jsonb) returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  f jsonb;
  hour_now timestamptz := date_trunc('hour', now());
  taken_now integer;
begin
  if p is null or jsonb_typeof(p) <> 'object' or octet_length(p::text) > 16384 then
    raise exception 'crash report: too big or not an object' using errcode = '22023';
  end if;
  if exists (select 1 from jsonb_object_keys(p) k
              where k not in ('kind', 'appVersion', 'appBuild', 'osVersion', 'device', 'arch', 'exceptionType',
                              'exceptionCode', 'signal', 'exceptionName', 'termination', 'hangMs', 'frames')) then
    raise exception 'crash report: unknown field' using errcode = '22023';
  end if;
  if jsonb_typeof(p->'frames') is distinct from 'array' or jsonb_array_length(p->'frames') > 64 then
    raise exception 'crash report: frames must be a list of at most 64' using errcode = '22023';
  end if;
  for f in select * from jsonb_array_elements(p->'frames') loop
    if jsonb_typeof(f) <> 'object'
       or exists (select 1 from jsonb_object_keys(f) k where k not in ('image', 'offset'))
       or coalesce(f->>'image', '') !~ '^[0-9A-Za-z_.+\-]{1,64}$'
       or (f ? 'offset' and (jsonb_typeof(f->'offset') <> 'number' or (f->>'offset')::numeric < 0
                             or (f->>'offset')::numeric > 4294967295 or (f->>'offset')::numeric <> trunc((f->>'offset')::numeric))) then
      raise exception 'crash report: bad frame' using errcode = '22023';
    end if;
  end loop;

  insert into public.crash_report_intake as i (hour, taken) values (hour_now, 1)
    on conflict (hour) do update set taken = i.taken + 1
    returning taken into taken_now;
  delete from public.crash_report_intake where hour < hour_now - interval '1 day';
  if taken_now > 500 then
    return false;
  end if;

  insert into public.crash_reports (kind, app_version, app_build, os_version, device, arch, exception_type,
                                    exception_code, signal, exception_name, termination, hang_ms, frames)
  values (p->>'kind', p->>'appVersion', p->>'appBuild', p->>'osVersion', p->>'device', p->>'arch',
          (p->>'exceptionType')::integer, (p->>'exceptionCode')::bigint, (p->>'signal')::integer,
          p->>'exceptionName', p->>'termination', (p->>'hangMs')::integer, p->'frames');
  return true;
exception
  when check_violation or not_null_violation or invalid_text_representation or numeric_value_out_of_range then
    raise exception 'crash report: a field is out of shape' using errcode = '22023';
end $$;
revoke execute on function public.submit_crash_report(jsonb) from public;
grant execute on function public.submit_crash_report(jsonb) to anon, authenticated;

create or replace function public.expire_crash_reports() returns integer
language plpgsql security definer set search_path = '' as $$
declare
  gone integer;
begin
  delete from public.crash_reports where received_on < (now() at time zone 'utc')::date - 90;
  get diagnostics gone = row_count;
  delete from public.crash_report_intake where hour < now() - interval '1 day';
  return gone;
end $$;
revoke execute on function public.expire_crash_reports() from public, anon, authenticated, service_role;

do $$ begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    perform cron.schedule('crash-reports-expire', '17 3 * * *', 'select public.expire_crash_reports()');
  end if;
end $$;
