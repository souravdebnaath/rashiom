create table if not exists public.short_video_likes (
  id bigserial primary key,
  video_id bigint not null,
  device_id text not null,
  created_at timestamptz not null default now(),
  unique (video_id, device_id)
);

create index if not exists short_video_likes_video_idx
  on public.short_video_likes (video_id);

alter table public.short_video_likes enable row level security;

drop policy if exists "short video likes are readable" on public.short_video_likes;
create policy "short video likes are readable"
  on public.short_video_likes
  for select
  to anon, authenticated
  using (true);

drop policy if exists "short video comments can be inserted" on public.short_video_comments;
create policy "short video comments can be inserted"
  on public.short_video_comments
  for insert
  to anon, authenticated
  with check (true);
