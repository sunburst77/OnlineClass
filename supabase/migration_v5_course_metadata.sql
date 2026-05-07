-- ============================================================
-- 마이그레이션 v5: courses 상세 메타데이터 확장
-- ============================================================

alter table public.courses
  add column if not exists short_desc text,
  add column if not exists track text,
  add column if not exists duration_label text,
  add column if not exists level text,
  add column if not exists instructor_name text,
  add column if not exists instructor_avatar_char text,
  add column if not exists thumbnail_url text,
  add column if not exists badge_label text,
  add column if not exists live_count integer not null default 0,
  add column if not exists rating numeric(2,1),
  add column if not exists price_krw integer,
  add column if not exists start_at timestamptz,
  add column if not exists end_at timestamptz,
  add column if not exists is_open boolean not null default true,
  add column if not exists sort_order integer not null default 0,
  add column if not exists created_at timestamptz not null default now(),
  add column if not exists updated_at timestamptz not null default now();

create index if not exists courses_app_slug_sort_order_idx
  on public.courses (app_slug, sort_order);

update public.courses set
  track = coalesce(track, 'Frontend'),
  duration_label = coalesce(duration_label, '8주 과정'),
  level = coalesce(level, '중급'),
  instructor_name = coalesce(instructor_name, '강민호'),
  instructor_avatar_char = coalesce(instructor_avatar_char, '강'),
  thumbnail_url = coalesce(thumbnail_url, 'Slice 1.png'),
  badge_label = coalesce(badge_label, 'HOT'),
  live_count = coalesce(live_count, 342),
  rating = coalesce(rating, 4.9),
  price_krw = coalesce(price_krw, 129000),
  start_at = coalesce(start_at, '2026-05-20 19:30:00+09'::timestamptz),
  end_at = coalesce(end_at, '2026-07-08 21:30:00+09'::timestamptz),
  short_desc = coalesce(short_desc, 'SSR, ISR부터 최적화 전략까지 실무 프로젝트로 배우는 풀스택 과정'),
  sort_order = coalesce(sort_order, 1)
where id = 'react-nextjs';

update public.courses set
  track = coalesce(track, 'Data'),
  duration_label = coalesce(duration_label, '10주 과정'),
  level = coalesce(level, '입문-중급'),
  instructor_name = coalesce(instructor_name, '정유진'),
  instructor_avatar_char = coalesce(instructor_avatar_char, '정'),
  thumbnail_url = coalesce(thumbnail_url, 'Slice 2.png'),
  badge_label = coalesce(badge_label, 'NEW'),
  live_count = coalesce(live_count, 187),
  rating = coalesce(rating, 4.8),
  price_krw = coalesce(price_krw, 119000),
  start_at = coalesce(start_at, '2026-05-22 20:00:00+09'::timestamptz),
  end_at = coalesce(end_at, '2026-07-24 22:00:00+09'::timestamptz),
  short_desc = coalesce(short_desc, 'Pandas, Matplotlib부터 실무 대시보드 제작까지 한 번에 정복'),
  sort_order = coalesce(sort_order, 2)
where id = 'python-data';

update public.courses set
  track = coalesce(track, 'Design'),
  duration_label = coalesce(duration_label, '6주 과정'),
  level = coalesce(level, '중급'),
  instructor_name = coalesce(instructor_name, '윤서아'),
  instructor_avatar_char = coalesce(instructor_avatar_char, '윤'),
  thumbnail_url = coalesce(thumbnail_url, 'Slice 3.png'),
  badge_label = coalesce(badge_label, 'BEST'),
  live_count = coalesce(live_count, 256),
  rating = coalesce(rating, 4.9),
  price_krw = coalesce(price_krw, 109000),
  start_at = coalesce(start_at, '2026-05-25 19:00:00+09'::timestamptz),
  end_at = coalesce(end_at, '2026-06-29 21:00:00+09'::timestamptz),
  short_desc = coalesce(short_desc, 'Figma 기반 디자인 토큰, 컴포넌트 설계부터 핸드오프까지'),
  sort_order = coalesce(sort_order, 3)
where id = 'ux-ui-design';

update public.courses set
  track = coalesce(track, 'Backend'),
  duration_label = coalesce(duration_label, '7주 과정'),
  level = coalesce(level, '중급'),
  instructor_name = coalesce(instructor_name, '한지훈'),
  instructor_avatar_char = coalesce(instructor_avatar_char, '한'),
  thumbnail_url = coalesce(thumbnail_url, 'Slice 4.png'),
  badge_label = coalesce(badge_label, 'RISING'),
  live_count = coalesce(live_count, 213),
  rating = coalesce(rating, 4.7),
  price_krw = coalesce(price_krw, 119000),
  start_at = coalesce(start_at, '2026-05-27 20:00:00+09'::timestamptz),
  end_at = coalesce(end_at, '2026-07-15 22:00:00+09'::timestamptz),
  short_desc = coalesce(short_desc, '인증, 모니터링, 배포까지 실전 백엔드 운영 노하우를 배우는 과정'),
  sort_order = coalesce(sort_order, 4)
where id = 'nodejs-api';

update public.courses set
  track = coalesce(track, 'AI'),
  duration_label = coalesce(duration_label, '5주 과정'),
  level = coalesce(level, '입문'),
  instructor_name = coalesce(instructor_name, '오지은'),
  instructor_avatar_char = coalesce(instructor_avatar_char, '오'),
  thumbnail_url = coalesce(thumbnail_url, 'Slice 5.png'),
  badge_label = coalesce(badge_label, 'TREND'),
  live_count = coalesce(live_count, 168),
  rating = coalesce(rating, 4.8),
  price_krw = coalesce(price_krw, 99000),
  start_at = coalesce(start_at, '2026-05-30 20:00:00+09'::timestamptz),
  end_at = coalesce(end_at, '2026-07-04 22:00:00+09'::timestamptz),
  short_desc = coalesce(short_desc, '프롬프트 설계부터 업무 자동화 워크플로우 구축까지 빠르게 학습'),
  sort_order = coalesce(sort_order, 5)
where id = 'ai-automation';

update public.courses set
  track = coalesce(track, 'Marketing'),
  duration_label = coalesce(duration_label, '4주 과정'),
  level = coalesce(level, '입문'),
  instructor_name = coalesce(instructor_name, '서주원'),
  instructor_avatar_char = coalesce(instructor_avatar_char, '서'),
  thumbnail_url = coalesce(thumbnail_url, 'Slice 6.png'),
  badge_label = coalesce(badge_label, 'LIVE'),
  live_count = coalesce(live_count, 294),
  rating = coalesce(rating, 4.8),
  price_krw = coalesce(price_krw, 89000),
  start_at = coalesce(start_at, '2026-06-01 19:30:00+09'::timestamptz),
  end_at = coalesce(end_at, '2026-06-22 21:30:00+09'::timestamptz),
  short_desc = coalesce(short_desc, '광고 성과 분석과 예산 최적화 전략을 실습 중심으로 학습'),
  sort_order = coalesce(sort_order, 6)
where id = 'performance-marketing';

