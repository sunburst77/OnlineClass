-- 온라인클래스 랜딩 · Supabase 스키마
-- 대시보드 → SQL Editor 에서 한 번에 실행하세요.
-- 앱(프론트)마다 app_registry 에 slug 를 추가하고, config.js 의 APP_SLUG 와 맞춥니다.
-- 이메일 인증을 끄지 않았다면 회원가입 후 확인 메일이 필요합니다 (Authentication → Providers).

-- ---------------------------------------------------------------------------
-- 앱 식별자 (화이트리스트)
-- ---------------------------------------------------------------------------
create table if not exists public.app_registry (
  slug text primary key
);

insert into public.app_registry (slug) values ('online-class-landing')
on conflict (slug) do nothing;

-- Supabase SQL Editor 가 "RLS 켜기"를 권장할 때: FK 검증을 위해 최소한 SELECT 는 허용해야 합니다.
alter table public.app_registry enable row level security;

drop policy if exists "app_registry 누구나 읽기" on public.app_registry;
create policy "app_registry 누구나 읽기"
  on public.app_registry for select
  using (true);
-- INSERT/UPDATE/DELETE 정책 없음 → anon 으로 slug 임의 추가 불가. 새 slug 는 SQL Editor 에서만 추가.

-- ---------------------------------------------------------------------------
-- 프로필 (auth.users 1:1)
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text,
  course_tag text,
  avatar_url text,
  bio text,
  phone text,
  job text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is '사용자 공개 프로필';
comment on column public.profiles.course_tag is '예: React 심화반 — 질문 카드 메타와 동일한 용도';

-- ---------------------------------------------------------------------------
-- 강의 카탈로그
-- ---------------------------------------------------------------------------
create table if not exists public.courses (
  id text primary key,
  app_slug text not null references public.app_registry (slug),
  name text not null,
  short_desc text,
  track text,
  duration_label text,
  level text,
  instructor_name text,
  instructor_avatar_char text,
  thumbnail_url text,
  badge_label text,
  live_count integer not null default 0,
  rating numeric(2,1),
  price_krw integer,
  start_at timestamptz,
  end_at timestamptz,
  is_open boolean not null default true,
  sort_order integer not null default 0,
  long_desc text,
  objectives text[],
  prerequisites text[],
  instructor_bio text,
  instructor_image_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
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

update public.courses set
  track = 'Frontend',
  duration_label = '8주 과정',
  level = '중급',
  instructor_name = '강민호',
  instructor_avatar_char = '강',
  thumbnail_url = 'Slice 1.png',
  badge_label = 'HOT',
  live_count = 342,
  rating = 4.9,
  price_krw = 129000,
  start_at = '2026-05-20 19:30:00+09',
  end_at = '2026-07-08 21:30:00+09',
  short_desc = 'SSR, ISR부터 최적화 전략까지 실무 프로젝트로 배우는 풀스택 과정',
  sort_order = 1
where id = 'react-nextjs';

update public.courses set
  track = 'Data',
  duration_label = '10주 과정',
  level = '입문-중급',
  instructor_name = '정유진',
  instructor_avatar_char = '정',
  thumbnail_url = 'Slice 2.png',
  badge_label = 'NEW',
  live_count = 187,
  rating = 4.8,
  price_krw = 119000,
  start_at = '2026-05-22 20:00:00+09',
  end_at = '2026-07-24 22:00:00+09',
  short_desc = 'Pandas, Matplotlib부터 실무 대시보드 제작까지 한 번에 정복',
  sort_order = 2
where id = 'python-data';

update public.courses set
  track = 'Design',
  duration_label = '6주 과정',
  level = '중급',
  instructor_name = '윤서아',
  instructor_avatar_char = '윤',
  thumbnail_url = 'Slice 3.png',
  badge_label = 'BEST',
  live_count = 256,
  rating = 4.9,
  price_krw = 109000,
  start_at = '2026-05-25 19:00:00+09',
  end_at = '2026-06-29 21:00:00+09',
  short_desc = 'Figma 기반 디자인 토큰, 컴포넌트 설계부터 핸드오프까지',
  sort_order = 3
where id = 'ux-ui-design';

update public.courses set
  track = 'Backend',
  duration_label = '7주 과정',
  level = '중급',
  instructor_name = '한지훈',
  instructor_avatar_char = '한',
  thumbnail_url = 'Slice 4.png',
  badge_label = 'RISING',
  live_count = 213,
  rating = 4.7,
  price_krw = 119000,
  start_at = '2026-05-27 20:00:00+09',
  end_at = '2026-07-15 22:00:00+09',
  short_desc = '인증, 모니터링, 배포까지 실전 백엔드 운영 노하우를 배우는 과정',
  sort_order = 4
where id = 'nodejs-api';

update public.courses set
  track = 'AI',
  duration_label = '5주 과정',
  level = '입문',
  instructor_name = '오지은',
  instructor_avatar_char = '오',
  thumbnail_url = 'Slice 5.png',
  badge_label = 'TREND',
  live_count = 168,
  rating = 4.8,
  price_krw = 99000,
  start_at = '2026-05-30 20:00:00+09',
  end_at = '2026-07-04 22:00:00+09',
  short_desc = '프롬프트 설계부터 업무 자동화 워크플로우 구축까지 빠르게 학습',
  sort_order = 5
where id = 'ai-automation';

update public.courses set
  track = 'Marketing',
  duration_label = '4주 과정',
  level = '입문',
  instructor_name = '서주원',
  instructor_avatar_char = '서',
  thumbnail_url = 'Slice 6.png',
  badge_label = 'LIVE',
  live_count = 294,
  rating = 4.8,
  price_krw = 89000,
  start_at = '2026-06-01 19:30:00+09',
  end_at = '2026-06-22 21:30:00+09',
  short_desc = '광고 성과 분석과 예산 최적화 전략을 실습 중심으로 학습',
  sort_order = 6
where id = 'performance-marketing';

-- ---------------------------------------------------------------------------
-- 게시글 (강의 카테고리 + app_slug 로 앱 구분)
-- ---------------------------------------------------------------------------
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles (id) on delete cascade,
  course_id text references public.courses (id),
  post_type text not null default 'free',
  app_slug text not null references public.app_registry (slug),
  title text not null,
  content text not null,
  view_count integer not null default 0,
  answer_state text not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint posts_answer_state_chk check (answer_state in ('open', 'resolved')),
  constraint posts_post_type_chk check (post_type in ('free', 'qa'))
);

create index if not exists posts_created_at_idx on public.posts (created_at desc);
create index if not exists posts_author_id_idx on public.posts (author_id);
create index if not exists posts_app_slug_idx on public.posts (app_slug);
create index if not exists posts_course_id_idx on public.posts (course_id);
create index if not exists posts_post_type_idx on public.posts (post_type);
create index if not exists courses_app_slug_sort_order_idx on public.courses (app_slug, sort_order);

-- ---------------------------------------------------------------------------
-- 커리큘럼
-- ---------------------------------------------------------------------------
create table if not exists public.course_curriculum (
  id uuid primary key default gen_random_uuid(),
  course_id text not null references public.courses (id) on delete cascade,
  week_number integer not null,
  title text not null,
  description text,
  sort_order integer not null default 0
);

create index if not exists curriculum_course_id_idx on public.course_curriculum (course_id, sort_order);

alter table public.course_curriculum enable row level security;
drop policy if exists "커리큘럼 조회 허용" on public.course_curriculum;
create policy "커리큘럼 조회 허용"
  on public.course_curriculum for select
  using (true);

-- ---------------------------------------------------------------------------
-- 댓글 (게시글의 app_slug 와 정합 — 컬럼 중복 없이 post 를 통해 RLS)
-- ---------------------------------------------------------------------------
create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts (id) on delete cascade,
  author_id uuid not null references public.profiles (id) on delete cascade,
  parent_id uuid references public.comments (id) on delete cascade,
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists comments_post_id_idx   on public.comments (post_id);
create index if not exists comments_created_at_idx on public.comments (created_at);
create index if not exists comments_parent_id_idx  on public.comments (parent_id);

-- ---------------------------------------------------------------------------
-- 게시글 좋아요
-- ---------------------------------------------------------------------------
create table if not exists public.post_likes (
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index if not exists post_likes_post_id_idx on public.post_likes (post_id);
create index if not exists post_likes_user_id_idx on public.post_likes (user_id);

-- ---------------------------------------------------------------------------
-- 수강신청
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

-- ---------------------------------------------------------------------------
-- updated_at 자동 갱신
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists posts_set_updated_at on public.posts;
create trigger posts_set_updated_at
  before update on public.posts
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- JWT user_metadata.app_slugs / app_slug 기반 — 앱 쓰기 권한
-- ---------------------------------------------------------------------------
create or replace function public.user_can_access_app(p_slug text)
returns boolean
language sql
stable
security invoker
set search_path = public
as $$
  select
    exists (
      select 1
      from jsonb_array_elements_text(
        coalesce((auth.jwt()->'user_metadata'->'app_slugs')::jsonb, '[]'::jsonb)
      ) as t (slug)
      where t.slug = p_slug
    )
    or coalesce(auth.jwt()->'user_metadata'->>'app_slug', '') = p_slug;
$$;

-- ---------------------------------------------------------------------------
-- 회원가입 시 프로필 자동 생성 (메타데이터의 display_name 반영)
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, course_tag)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data->>'display_name',
      new.raw_user_meta_data->>'full_name',
      new.raw_user_meta_data->>'name',
      split_part(new.email, '@', 1)
    ),
    nullif(trim(new.raw_user_meta_data->>'course_tag'), '')
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.comments enable row level security;
alter table public.courses enable row level security;

-- profiles
drop policy if exists "프로필 조회 허용" on public.profiles;
create policy "프로필 조회 허용"
  on public.profiles for select
  using (true);

drop policy if exists "본인 프로필 수정" on public.profiles;
create policy "본인 프로필 수정"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "본인 프로필 삽입" on public.profiles;
create policy "본인 프로필 삽입"
  on public.profiles for insert
  with check (auth.uid() = id);

-- posts (조회는 공개 — 화면에서는 클라이언트가 app_slug 로 필터)
drop policy if exists "강의 조회 허용" on public.courses;
create policy "강의 조회 허용"
  on public.courses for select
  using (true);

drop policy if exists "게시글 조회 허용" on public.posts;
create policy "게시글 조회 허용"
  on public.posts for select
  using (true);

drop policy if exists "게시글 작성" on public.posts;
create policy "게시글 작성"
  on public.posts for insert
  with check (
    auth.uid() = author_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
  );

drop policy if exists "게시글 수정 본인" on public.posts;
create policy "게시글 수정 본인"
  on public.posts for update
  using (
    auth.uid() = author_id
  )
  with check (
    auth.uid() = author_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
  );

drop policy if exists "게시글 삭제 본인" on public.posts;
create policy "게시글 삭제 본인"
  on public.posts for delete
  using (
    auth.uid() = author_id
  );

-- comments
drop policy if exists "댓글 조회 허용" on public.comments;
create policy "댓글 조회 허용"
  on public.comments for select
  using (true);

drop policy if exists "댓글 작성" on public.comments;
create policy "댓글 작성"
  on public.comments for insert
  with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
    )
  );

drop policy if exists "댓글 수정 본인" on public.comments;
create policy "댓글 수정 본인"
  on public.comments for update
  using (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
    )
  )
  with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
    )
  );

drop policy if exists "댓글 삭제 본인" on public.comments;
create policy "댓글 삭제 본인"
  on public.comments for delete
  using (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
    )
  );

-- post_likes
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

-- enrollments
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
