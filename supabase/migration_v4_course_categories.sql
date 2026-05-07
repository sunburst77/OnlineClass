-- ============================================================
-- 마이그레이션 v4: 강의 상세/게시글 카테고리 연동
-- ============================================================

-- 1) 강의 카탈로그
create table if not exists public.courses (
  id text primary key,
  app_slug text not null references public.app_registry (slug),
  name text not null,
  unique (app_slug, name)
);

insert into public.courses (id, app_slug, name) values
  ('react-nextjs', 'online-class-landing', 'React & Next.js 프로덕션 레벨 웹앱'),
  ('python-data', 'online-class-landing', 'Python 데이터 분석 & 시각화'),
  ('ux-ui-design', 'online-class-landing', 'UX/UI 디자인 시스템 워크숍'),
  ('nodejs-api', 'online-class-landing', 'Node.js API 설계와 운영 자동화'),
  ('ai-automation', 'online-class-landing', '생성형 AI 실무 자동화'),
  ('performance-marketing', 'online-class-landing', '퍼포먼스 마케팅 데이터 캠프')
on conflict (id) do update set name = excluded.name;

alter table public.courses enable row level security;
drop policy if exists "강의 조회 허용" on public.courses;
create policy "강의 조회 허용"
  on public.courses for select
  using (true);

-- 2) posts 에 강의 카테고리 컬럼 추가
alter table public.posts
  add column if not exists course_id text references public.courses (id);

create index if not exists posts_course_id_idx on public.posts (course_id);

-- 3) 기존 데이터 보정 (없으면 기본 강의 카테고리)
update public.posts
set course_id = coalesce(course_id, 'react-nextjs')
where course_id is null;

