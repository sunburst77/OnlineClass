-- ============================================================
-- Migration v13: community post likes
-- ============================================================

create table if not exists public.post_likes (
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index if not exists post_likes_post_id_idx
  on public.post_likes (post_id);

create index if not exists post_likes_user_id_idx
  on public.post_likes (user_id);

alter table public.post_likes enable row level security;

drop policy if exists "좋아요 조회 허용" on public.post_likes;
create policy "좋아요 조회 허용"
  on public.post_likes for select
  using (true);

drop policy if exists "좋아요 추가 본인" on public.post_likes;
create policy "좋아요 추가 본인"
  on public.post_likes for insert
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
    )
  );

drop policy if exists "좋아요 삭제 본인" on public.post_likes;
create policy "좋아요 삭제 본인"
  on public.post_likes for delete
  using (auth.uid() = user_id);

