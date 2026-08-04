create table if not exists public.short_video_comments (
  id bigserial primary key,
  video_id bigint not null,
  author_name text not null default 'RashiOm User',
  body text not null,
  created_at timestamptz not null default now()
);

create index if not exists short_video_comments_video_created_idx
  on public.short_video_comments (video_id, created_at desc);

alter table public.short_video_comments enable row level security;

drop policy if exists "short video comments are readable" on public.short_video_comments;
create policy "short video comments are readable"
  on public.short_video_comments
  for select
  to anon, authenticated
  using (true);
