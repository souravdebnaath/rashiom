create extension if not exists pg_cron with schema extensions;
create extension if not exists pg_net with schema extensions;
create extension if not exists supabase_vault with schema vault;

select cron.unschedule(jobname)
from cron.job
where jobname in (
  'rashiom_daily_push_morning',
  'rashiom_daily_push_focus',
  'rashiom_daily_push_lucky_time',
  'rashiom_daily_push_evening',
  'rashiom_daily_push_night'
);

select cron.schedule(
  'rashiom_daily_push_morning',
  '0 2 * * *',
  $$
  select net.http_post(
    url := (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'rashiom_daily_push_url'
      limit 1
    ),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-rashiom-cron-secret', (
        select decrypted_secret
        from vault.decrypted_secrets
        where name = 'rashiom_daily_push_secret'
        limit 1
      )
    ),
    body := '{"campaign":"morning"}'::jsonb
  );
  $$
);

select cron.schedule(
  'rashiom_daily_push_focus',
  '0 5 * * *',
  $$
  select net.http_post(
    url := (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'rashiom_daily_push_url'
      limit 1
    ),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-rashiom-cron-secret', (
        select decrypted_secret
        from vault.decrypted_secrets
        where name = 'rashiom_daily_push_secret'
        limit 1
      )
    ),
    body := '{"campaign":"focus"}'::jsonb
  );
  $$
);

select cron.schedule(
  'rashiom_daily_push_lucky_time',
  '30 7 * * *',
  $$
  select net.http_post(
    url := (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'rashiom_daily_push_url'
      limit 1
    ),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-rashiom-cron-secret', (
        select decrypted_secret
        from vault.decrypted_secrets
        where name = 'rashiom_daily_push_secret'
        limit 1
      )
    ),
    body := '{"campaign":"luckyTime"}'::jsonb
  );
  $$
);

select cron.schedule(
  'rashiom_daily_push_evening',
  '0 12 * * *',
  $$
  select net.http_post(
    url := (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'rashiom_daily_push_url'
      limit 1
    ),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-rashiom-cron-secret', (
        select decrypted_secret
        from vault.decrypted_secrets
        where name = 'rashiom_daily_push_secret'
        limit 1
      )
    ),
    body := '{"campaign":"evening"}'::jsonb
  );
  $$
);

select cron.schedule(
  'rashiom_daily_push_night',
  '0 15 * * *',
  $$
  select net.http_post(
    url := (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'rashiom_daily_push_url'
      limit 1
    ),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-rashiom-cron-secret', (
        select decrypted_secret
        from vault.decrypted_secrets
        where name = 'rashiom_daily_push_secret'
        limit 1
      )
    ),
    body := '{"campaign":"night"}'::jsonb
  );
  $$
);
