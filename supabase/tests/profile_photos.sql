do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  mine text;
  n bigint;
  rec record;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated');
  mine := a || '/abcdefgh12345678.jpg';

  select * into rec from storage.buckets where id = 'avatars';
  if rec.id is null or rec.file_size_limit is distinct from 1048576 or rec.allowed_mime_types is distinct from array['image/jpeg']
     or rec.public is not true then
    raise exception 'FAIL: avatars bucket is missing or not public, 1 MB, JPEG only: %', rec;
  end if;
  passed := array_append(passed, 'the avatars bucket is public-read, 1 MB and JPEG only'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into storage.objects (bucket_id, name, owner) values ('avatars', mine, a);
  update storage.objects set metadata = '{"size": 5}'::jsonb where bucket_id = 'avatars' and name = mine;
  update public.profiles set avatar_path = mine where id = a;
  select count(*) into n from storage.objects where bucket_id = 'avatars' and name = mine;
  if n <> 1 then execute 'reset role'; raise exception 'FAIL: owner cannot set or replace their avatar'; end if;
  select avatar_path into mine from public.profiles where id = a;
  execute 'reset role';
  if mine is distinct from a || '/abcdefgh12345678.jpg' then raise exception 'FAIL: avatar_path was not saved'; end if;
  mine := a || '/abcdefgh12345678.jpg';
  passed := array_append(passed, 'an owner uploads, replaces and points their profile at their own avatar'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into storage.objects (bucket_id, name, owner) values ('avatars', a || '/zzzzzzzz99999999.jpg', b);
    execute 'reset role';
    raise exception 'FAIL: another user wrote into A''s folder';
  exception when insufficient_privilege then execute 'reset role';
  end;
  execute 'set local role authenticated';
  update storage.objects set metadata = '{"size": 9}'::jsonb where bucket_id = 'avatars' and name = mine;
  get diagnostics n = row_count;
  if n <> 0 then execute 'reset role'; raise exception 'FAIL: another user replaced A''s avatar'; end if;
  delete from storage.objects where bucket_id = 'avatars' and name = mine;
  get diagnostics n = row_count;
  if n <> 0 then execute 'reset role'; raise exception 'FAIL: another user deleted A''s avatar'; end if;
  select count(*) into n from storage.objects where bucket_id = 'avatars' and name = mine;
  if n <> 0 then execute 'reset role'; raise exception 'FAIL: another user lists A''s avatar objects'; end if;
  update public.profiles set avatar_path = mine where id = a;
  get diagnostics n = row_count;
  execute 'reset role';
  if n <> 0 then raise exception 'FAIL: another user changed A''s avatar_path'; end if;
  passed := array_append(passed, 'another user cannot write, replace, delete or list A''s avatar, nor change A''s profile'::text);

  execute 'set local role authenticated';
  begin
    update public.profiles set avatar_path = a || '/abcdefgh12345678.jpg' where id = b;
    execute 'reset role';
    raise exception 'FAIL: B pointed their profile at A''s folder';
  exception when check_violation then execute 'reset role';
  end;
  execute 'set local role authenticated';
  begin
    update public.profiles set avatar_path = b || '/..%2f..%2fx.jpg' where id = b;
    execute 'reset role';
    raise exception 'FAIL: odd path accepted';
  exception when check_violation then execute 'reset role';
  end;
  execute 'set local role authenticated';
  begin
    update public.profiles set avatar_path = b || '/abcdefgh12345678.png' where id = b;
    execute 'reset role';
    raise exception 'FAIL: non-jpg path accepted';
  exception when check_violation then execute 'reset role';
  end;
  passed := array_append(passed, 'a profile path must be a jpg under the owner''s own uid'::text);

  execute 'set local role authenticated';
  begin
    insert into storage.objects (bucket_id, name, owner) values ('avatars', b || '/abcdefgh12345678.png', b);
    execute 'reset role';
    raise exception 'FAIL: a non-jpg object name was accepted';
  exception when insufficient_privilege then execute 'reset role';
  end;
  execute 'set local role authenticated';
  begin
    insert into storage.objects (bucket_id, name, owner) values ('avatars', b || '/sub/abcdefgh12345678.jpg', b);
    execute 'reset role';
    raise exception 'FAIL: a nested object name was accepted';
  exception when insufficient_privilege then execute 'reset role';
  end;
  execute 'set local role authenticated';
  begin
    insert into storage.objects (bucket_id, name, owner) values ('avatars', 'loose.jpg', b);
    execute 'reset role';
    raise exception 'FAIL: an object outside any uid folder was accepted';
  exception when insufficient_privilege then execute 'reset role';
  end;
  passed := array_append(passed, 'object names must be uid/<random>.jpg'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  update public.profiles set avatar_path = null where id = a;
  delete from storage.objects where bucket_id = 'avatars' and name = mine;
  get diagnostics n = row_count;
  select avatar_path into mine from public.profiles where id = a;
  execute 'reset role';
  if n <> 1 or mine is not null then raise exception 'FAIL: owner cannot remove their avatar'; end if;
  passed := array_append(passed, 'an owner removes their avatar and clears the profile'::text);

  insert into public.blocks (blocker, blocked) values (a, c);
  update public.profiles set avatar_path = a || '/abcdefgh12345678.jpg' where id = a;
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.profiles where id = a;
  execute 'reset role';
  if n <> 0 then raise exception 'FAIL: a blocked user still reads the profile and its avatar path'; end if;
  passed := array_append(passed, 'a blocked user cannot read the profile row, so never learns the avatar path'::text);

  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  begin
    select count(*) into n from public.profiles;
    raise exception 'FAIL: signed-out visitors read profiles';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors read no profile'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
