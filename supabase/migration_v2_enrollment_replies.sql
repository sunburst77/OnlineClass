-- ============================================================
-- 마이그레이션 v2: 수강신청 + 답글 기능
-- Supabase 대시보드 → SQL Editor 에서 실행하세요.
-- ============================================================

-- ---------------------------------------------------------------------------
-- 1. comments 테이블에 parent_id 추가 (답글 기능)
-- ---------------------------------------------------------------------------
alter table public.comments
  add column if not exists parent_id uuid references public.comments (id) on delete cascade;

create index if not exists comments_parent_id_idx on public.comments (parent_id);

-- ---------------------------------------------------------------------------
-- 2. enrollments 테이블 (수강신청)
-- ---------------------------------------------------------------------------
create table if not exists public.enrollments (
  id           uuid        primary key default gen_random_uuid(),
  user_id      uuid        not null references auth.users on delete cascade,
  course_id    text        not null,
  course_name  text,
  app_slug     text        not null references public.app_registry (slug),
  enrolled_at  timestamptz not null default now(),
  unique (user_id, course_id, app_slug)
);

create index if not exists enrollments_user_id_idx  on public.enrollments (user_id);
create index if not exists enrollments_app_slug_idx on public.enrollments (app_slug);

-- RLS
alter table public.enrollments enable row level security;

drop policy if exists "수강 목록 본인 조회" on public.enrollments;
create policy "수강 목록 본인 조회"
  on public.enrollments for select
  using (auth.uid() = user_id);

drop policy if exists "수강 신청" on public.enrollments;
create policy "수강 신청"
  on public.enrollments for insert
  with check (
    auth.uid() = user_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
  );

drop policy if exists "수강 취소" on public.enrollments;
create policy "수강 취소"
  on public.enrollments for delete
  using (auth.uid() = user_id);
