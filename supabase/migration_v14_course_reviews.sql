-- migration_v14: 수강평 테이블 추가
-- Supabase SQL Editor에서 실행하세요.

-- ---------------------------------------------------------------------------
-- 1. course_reviews 테이블 생성
-- ---------------------------------------------------------------------------
create table if not exists public.course_reviews (
  id          uuid        primary key default gen_random_uuid(),
  course_id   text        not null references public.courses (id) on delete cascade,
  app_slug    text        not null references public.app_registry (slug),
  user_id     uuid        not null references auth.users on delete cascade,
  rating      integer     not null check (rating between 1 and 5),
  comment     text        not null,
  created_at  timestamptz not null default now(),
  -- 같은 강좌에 수강평 중복 작성 방지
  unique (course_id, user_id)
);

create index if not exists reviews_course_id_idx on public.course_reviews (course_id, created_at desc);
create index if not exists reviews_user_id_idx   on public.course_reviews (user_id);

-- ---------------------------------------------------------------------------
-- 2. RLS 설정
-- ---------------------------------------------------------------------------
alter table public.course_reviews enable row level security;

-- 누구나 읽기 가능
drop policy if exists "수강평 조회 허용" on public.course_reviews;
create policy "수강평 조회 허용"
  on public.course_reviews for select
  using (true);

-- 수강 중인 사람만 작성 가능
drop policy if exists "수강평 작성 (수강자)" on public.course_reviews;
create policy "수강평 작성 (수강자)"
  on public.course_reviews for insert
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.enrollments e
      where e.user_id   = auth.uid()
        and e.course_id = course_id
        and e.app_slug  = app_slug
    )
  );

-- 본인 수강평만 수정
drop policy if exists "수강평 수정 본인" on public.course_reviews;
create policy "수강평 수정 본인"
  on public.course_reviews for update
  using  (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 본인 수강평만 삭제
drop policy if exists "수강평 삭제 본인" on public.course_reviews;
create policy "수강평 삭제 본인"
  on public.course_reviews for delete
  using (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- 3. 샘플 데이터 (프론트엔드 확인용 — 실제 운영 시 삭제 가능)
--    실제 user_id 가 없으면 외래키 위반으로 INSERT 불가하므로
--    아래는 참고용 주석 형태로 남겨둡니다.
-- ---------------------------------------------------------------------------
-- insert into public.course_reviews (course_id, app_slug, user_id, rating, comment) values
--   ('react-nextjs', 'online-class-landing', '<실제 user_id>', 5, '실무에 바로 적용할 수 있어서 너무 좋았습니다!'),
--   ('react-nextjs', 'online-class-landing', '<다른 user_id>', 4, '커리큘럼 구성이 탄탄하고 강사님 설명이 명확해요.');

-- ---------------------------------------------------------------------------
-- 4. 확인용 조회
-- ---------------------------------------------------------------------------
select id, course_id, rating, left(comment, 40) as comment_preview, created_at
from public.course_reviews
order by created_at desc
limit 20;
