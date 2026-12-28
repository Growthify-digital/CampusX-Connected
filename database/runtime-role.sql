-- One-time provisioning as the database administrator. The Vercel server
-- receives its own credential separately. No migrations or role grants at runtime.
create role campusx_web nologin noinherit nocreatedb nocreaterole connection limit 10;
grant usage on schema campusx to campusx_web;
grant select, insert on
  campusx.applications, campusx.colleges, campusx.users, campusx.subjects,
  campusx.marks, campusx.notices, campusx.assignments, campusx.submissions,
  campusx.attendance, campusx.sms, campusx.limits, campusx.sessions, campusx.challenges
to campusx_web;
grant update(status,reviewed_at,password_hash) on campusx.applications to campusx_web;
grant update(next_roll) on campusx.colleges to campusx_web;
grant update(status,password_hash,google_sub) on campusx.users to campusx_web;
grant update(status,teacher_id) on campusx.attendance to campusx_web;
grant update(status,attempt_id,attempts,provider_sid,updated_at) on campusx.sms to campusx_web;
grant update(hits,expires_at) on campusx.limits to campusx_web;
grant update(token_hash,verification_sid,destination_hash,google_sub,setup,attempts,expires_at)
  on campusx.challenges to campusx_web;
grant delete on campusx.challenges,campusx.sessions,campusx.limits to campusx_web;

-- The API checks a caller's role, college, and student link before serving data.
-- These policies permit the server role alone. No browser role inherits them.
do $policies$
declare
  tab text;
begin
  foreach tab in array array['applications','colleges','users','subjects','marks','notices',
    'assignments','submissions','attendance','sms','limits','sessions','challenges'] loop
    execute format('create policy runtime_read on campusx.%I for select to campusx_web using (true)',tab);
    if tab <> 'users' then
      execute format('create policy runtime_insert on campusx.%I for insert to campusx_web with check (true)',tab);
    end if;
  end loop;
  foreach tab in array array['applications','colleges','users','attendance','sms','limits','challenges'] loop
    execute format('create policy runtime_update on campusx.%I for update to campusx_web using (true) with check (true)',tab);
  end loop;
  foreach tab in array array['limits','sessions','challenges'] loop
    execute format('create policy runtime_expire on campusx.%I for delete to campusx_web using (true)',tab);
  end loop;
end
$policies$;
create policy runtime_insert on campusx.users for insert to campusx_web with check (role <> 'SUPER_ADMIN');
