create table if not exists public.analytics_events (
  id bigserial primary key,
  occurred_at timestamptz not null default now(),
  event_date date generated always as ((occurred_at at time zone 'Asia/Kolkata')::date) stored,
  event_name text not null,
  install_id_hash text,
  platform text,
  campaign text,
  campaign_id text,
  language text,
  country text,
  topic text,
  route text,
  ad_format text,
  ad_unit_id text,
  placement text,
  error_code text,
  active_hour smallint generated always as (extract(hour from occurred_at at time zone 'Asia/Kolkata')::smallint) stored,
  parameters jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.notification_send_stats (
  id bigserial primary key,
  occurred_at timestamptz not null default now(),
  event_date date generated always as ((occurred_at at time zone 'Asia/Kolkata')::date) stored,
  campaign text not null,
  campaign_id text not null,
  language text not null,
  topic text not null,
  sent_count integer not null default 0,
  failed_count integer not null default 0,
  title text,
  body text,
  image_url text,
  failure text,
  created_at timestamptz not null default now()
);

alter table public.analytics_events enable row level security;
alter table public.notification_send_stats enable row level security;

create index if not exists analytics_events_event_date_idx
  on public.analytics_events (event_date desc);

create index if not exists analytics_events_event_name_idx
  on public.analytics_events (event_name);

create index if not exists analytics_events_campaign_idx
  on public.analytics_events (campaign, campaign_id);

create index if not exists analytics_events_filters_idx
  on public.analytics_events (language, country, platform);

create index if not exists notification_send_stats_event_date_idx
  on public.notification_send_stats (event_date desc);

create index if not exists notification_send_stats_campaign_idx
  on public.notification_send_stats (campaign, campaign_id);
