-- ============================================================
-- 마이그레이션 v7: 빈 데이터 자동 채움(backfill)
-- 목적:
-- 1) courses 의 null/빈 문자열 필드를 안전하게 기본값으로 채움
-- 2) course_curriculum 의 누락 설명 보강
-- 3) profiles 의 기본 소개값 보강
-- ============================================================

-- ---------------------------------------------------------------------------
-- 1) courses: 공통 fallback (id별 상세 시드 이전에 동작해도 안전)
-- ---------------------------------------------------------------------------
update public.courses
set
  short_desc = coalesce(nullif(trim(short_desc), ''), name || ' 강의입니다. 실무 중심 커리큘럼으로 구성되어 있습니다.'),
  long_desc = coalesce(
    nullif(trim(long_desc), ''),
    short_desc,
    name || ' 강의입니다. 실습 중심 학습으로 빠른 성장을 지원합니다.'
  ),
  track = coalesce(nullif(trim(track), ''), 'General'),
  duration_label = coalesce(nullif(trim(duration_label), ''), '상시 수강'),
  level = coalesce(nullif(trim(level), ''), '입문'),
  instructor_name = coalesce(nullif(trim(instructor_name), ''), '온라인클래스 전임 강사진'),
  instructor_avatar_char = coalesce(nullif(trim(instructor_avatar_char), ''), left(coalesce(nullif(trim(instructor_name), ''), '강사'), 1)),
  thumbnail_url = coalesce(nullif(trim(thumbnail_url), ''), 'Slice 1.png'),
  badge_label = coalesce(nullif(trim(badge_label), ''), 'OPEN'),
  live_count = coalesce(live_count, 0),
  rating = coalesce(rating, 4.7),
  price_krw = coalesce(price_krw, 99000),
  start_at = coalesce(start_at, now() + interval '7 days'),
  end_at = coalesce(end_at, coalesce(start_at, now() + interval '7 days') + interval '56 days'),
  is_open = coalesce(is_open, true),
  sort_order = coalesce(sort_order, 999),
  objectives = case
    when objectives is null or array_length(objectives, 1) is null
    then array[
      '핵심 개념을 이해하고 실무에 적용할 수 있습니다.',
      '프로젝트 중심 학습으로 결과물을 완성할 수 있습니다.',
      '현업에서 자주 쓰는 패턴을 익힐 수 있습니다.'
    ]::text[]
    else objectives
  end,
  prerequisites = case
    when prerequisites is null or array_length(prerequisites, 1) is null
    then array[
      '기본 컴퓨터 활용 능력',
      '학습 의지와 꾸준한 실습'
    ]::text[]
    else prerequisites
  end,
  instructor_bio = coalesce(
    nullif(trim(instructor_bio), ''),
    coalesce(nullif(trim(instructor_name), ''), '강사') || ' 강사는 실무 중심 강의 경험을 바탕으로 수강생의 성장을 돕고 있습니다.'
  ),
  instructor_image_url = coalesce(nullif(trim(instructor_image_url), ''), thumbnail_url)
where app_slug = 'online-class-landing';

-- ---------------------------------------------------------------------------
-- 2) courses: 기간 역전 방지 (end_at < start_at 인 경우 보정)
-- ---------------------------------------------------------------------------
update public.courses
set end_at = start_at + interval '56 days'
where end_at is not null and start_at is not null and end_at < start_at;

-- ---------------------------------------------------------------------------
-- 3) course_curriculum: 설명 누락 보강
-- ---------------------------------------------------------------------------
update public.course_curriculum
set description = week_number::text || '주차 학습 내용: ' || title
where description is null or trim(description) = '';

-- ---------------------------------------------------------------------------
-- 4) profiles: 빈 소개 데이터 보강
-- ---------------------------------------------------------------------------
update public.profiles
set
  display_name = coalesce(nullif(trim(display_name), ''), '수강생'),
  bio = coalesce(nullif(trim(bio), ''), '온라인클래스에서 실무 중심으로 성장 중입니다.'),
  job = coalesce(nullif(trim(job), ''), '직무 입력 전'),
  phone = coalesce(nullif(trim(phone), ''), '연락처 미입력')
where
  display_name is null or trim(display_name) = ''
  or bio is null or trim(bio) = ''
  or job is null or trim(job) = ''
  or phone is null or trim(phone) = '';
