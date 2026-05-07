-- migration_v15: 수강평 더미 데이터 시드
-- Supabase SQL Editor에서 실행하세요.
-- (migration_v14_course_reviews.sql 이 먼저 실행되어 있어야 합니다)

do $$
declare
  v_kim   uuid := 'a0000001-0000-0000-0000-000000000001';
  v_park  uuid := 'a0000002-0000-0000-0000-000000000002';
  v_lee   uuid := 'a0000003-0000-0000-0000-000000000003';
  v_choi  uuid := 'a0000004-0000-0000-0000-000000000004';
  v_yoon  uuid := 'a0000005-0000-0000-0000-000000000005';
  v_jang  uuid := 'a0000006-0000-0000-0000-000000000006';
  v_slug  text := 'online-class-landing';
begin

  -- ① auth.users 에 더미 계정 삽입 (이미 있으면 skip)
  insert into auth.users (
    id, instance_id, aud, role, email,
    encrypted_password, email_confirmed_at,
    created_at, updated_at,
    raw_app_meta_data, raw_user_meta_data,
    is_super_admin, confirmation_token, recovery_token,
    email_change_token_new, email_change
  )
  values
    (v_kim,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_kim@example.com',  '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"김서연","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_park, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_park@example.com', '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"박준형","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_lee,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_lee@example.com',  '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"이하늘","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_choi, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_choi@example.com', '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"최민수","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_yoon, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_yoon@example.com', '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"윤지수","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_jang, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_jang@example.com', '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"장현우","app_slug":"online-class-landing"}',
     false, '', '', '', '')
  on conflict (id) do nothing;

  -- ② profiles upsert
  insert into public.profiles (id, display_name, course_tag)
  values
    (v_kim,  '김서연', 'React 심화반'),
    (v_park, '박준형', 'Python 데이터분석'),
    (v_lee,  '이하늘', 'UX/UI 디자인'),
    (v_choi, '최민수', 'Node.js 백엔드'),
    (v_yoon, '윤지수', 'AI 자동화'),
    (v_jang, '장현우', '퍼포먼스 마케팅')
  on conflict (id) do update
    set display_name = excluded.display_name,
        course_tag   = excluded.course_tag;

  -- ③ enrollments 삽입 (수강평 RLS가 enrollment 확인하므로 필수)
  insert into public.enrollments (user_id, course_id, course_name, app_slug)
  values
    (v_kim,  'react-nextjs',          'React & Next.js 프로덕션 레벨 웹앱',   v_slug),
    (v_kim,  'ai-automation',         '생성형 AI 실무 자동화',                 v_slug),
    (v_park, 'python-data',           'Python 데이터 분석 & 시각화',           v_slug),
    (v_park, 'react-nextjs',          'React & Next.js 프로덕션 레벨 웹앱',   v_slug),
    (v_lee,  'ux-ui-design',          'UX/UI 디자인 시스템 워크숍',            v_slug),
    (v_lee,  'python-data',           'Python 데이터 분석 & 시각화',           v_slug),
    (v_choi, 'nodejs-api',            'Node.js API 설계와 운영 자동화',        v_slug),
    (v_choi, 'react-nextjs',          'React & Next.js 프로덕션 레벨 웹앱',   v_slug),
    (v_yoon, 'ai-automation',         '생성형 AI 실무 자동화',                 v_slug),
    (v_yoon, 'ux-ui-design',          'UX/UI 디자인 시스템 워크숍',            v_slug),
    (v_jang, 'performance-marketing', '퍼포먼스 마케팅 데이터 캠프',           v_slug),
    (v_jang, 'nodejs-api',            'Node.js API 설계와 운영 자동화',        v_slug)
  on conflict (user_id, course_id, app_slug) do nothing;

  -- ④ 수강평 삽입 (course_id × user_id 중복 방지)

  -- react-nextjs
  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'react-nextjs', v_slug, v_kim, 5,
    '실무에서 바로 써먹을 수 있는 내용만 담겨 있어서 정말 좋았습니다. SSR/ISR 개념이 이렇게 명확하게 잡힌 건 처음이에요. 강사님 설명 방식이 군더더기 없고 딱 핵심만 짚어줘서 집중하기 좋았습니다.',
    now() - interval '5 days'
  where not exists (select 1 from public.course_reviews where course_id = 'react-nextjs' and user_id = v_kim);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'react-nextjs', v_slug, v_park, 5,
    'Next.js App Router 구조를 회사 프로젝트에 적용했는데 팀원들 반응이 너무 좋았어요. 배포까지 실습하는 과정이 특히 도움됐습니다. 다음 강좌도 꼭 수강하고 싶습니다.',
    now() - interval '12 days'
  where not exists (select 1 from public.course_reviews where course_id = 'react-nextjs' and user_id = v_park);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'react-nextjs', v_slug, v_choi, 4,
    '전반적으로 만족스러운 강의입니다. 다만 TypeScript 심화 내용이 조금 더 있었으면 하는 아쉬움이 있어요. 그래도 기초부터 배포까지 한 번에 정리되는 느낌이라 강추합니다.',
    now() - interval '3 days'
  where not exists (select 1 from public.course_reviews where course_id = 'react-nextjs' and user_id = v_choi);

  -- python-data
  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'python-data', v_slug, v_park, 5,
    '비전공자인데 처음부터 끝까지 따라가기 어렵지 않았습니다. Pandas groupby부터 시각화까지 실습 중심으로 진행되니 지루할 틈이 없었어요. 데이터 분석 입문에 최고의 강의입니다!',
    now() - interval '8 days'
  where not exists (select 1 from public.course_reviews where course_id = 'python-data' and user_id = v_park);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'python-data', v_slug, v_lee, 4,
    '강의 구성이 체계적이고 예제 데이터셋이 실무와 비슷해서 좋았습니다. 시각화 파트가 조금 더 깊이 다뤄졌으면 하는 바람이 있지만, 전체적으로 매우 만족스럽습니다.',
    now() - interval '15 days'
  where not exists (select 1 from public.course_reviews where course_id = 'python-data' and user_id = v_lee);

  -- ux-ui-design
  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'ux-ui-design', v_slug, v_lee, 5,
    'Figma를 단순히 쓰는 도구가 아니라 시스템으로 다루는 방법을 처음 배웠습니다. 토큰 설계부터 핸드오프 문서 작성까지 실무 프로세스 그대로 배울 수 있어 실질적인 도움이 됐어요.',
    now() - interval '2 days'
  where not exists (select 1 from public.course_reviews where course_id = 'ux-ui-design' and user_id = v_lee);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'ux-ui-design', v_slug, v_yoon, 5,
    '디자이너와 개발자 사이의 소통 문제를 이 강의를 통해 많이 해결할 수 있었습니다. 특히 컴포넌트 네이밍 컨벤션과 variant 설계 부분이 인상적이었어요. 강사님 실무 경험이 느껴지는 강의입니다.',
    now() - interval '20 days'
  where not exists (select 1 from public.course_reviews where course_id = 'ux-ui-design' and user_id = v_yoon);

  -- nodejs-api
  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'nodejs-api', v_slug, v_choi, 5,
    '인증 구현부터 모니터링, CI/CD까지 백엔드 운영의 전체 그림을 배울 수 있었습니다. 이전에는 개발하면서 항상 불안했는데, 이 강의 이후로 자신감이 생겼어요. 진심으로 추천합니다.',
    now() - interval '7 days'
  where not exists (select 1 from public.course_reviews where course_id = 'nodejs-api' and user_id = v_choi);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'nodejs-api', v_slug, v_jang, 4,
    'Express 미들웨어 설계와 에러 핸들링 전략이 특히 좋았습니다. 실무 코드 스타일을 그대로 가르쳐줘서 사이드 프로젝트에 바로 적용했어요. 다음 강의도 기대됩니다.',
    now() - interval '4 days'
  where not exists (select 1 from public.course_reviews where course_id = 'nodejs-api' and user_id = v_jang);

  -- ai-automation
  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'ai-automation', v_slug, v_kim, 5,
    'AI 툴을 업무에 어떻게 녹여야 할지 막막했는데, 이 강의 하나로 정리됐습니다. 단순 ChatGPT 사용법이 아니라 실제 워크플로우를 자동화하는 방법을 알려줘서 정말 유용했어요.',
    now() - interval '6 days'
  where not exists (select 1 from public.course_reviews where course_id = 'ai-automation' and user_id = v_kim);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'ai-automation', v_slug, v_yoon, 5,
    '5주라는 짧은 기간 안에 이렇게 많은 내용을 배울 수 있을 거라 기대 안 했는데 놀랐습니다. 강의 밀도가 높고 실습 중심이라 학습 효율이 매우 좋았어요. 주변에 적극적으로 추천하고 있습니다.',
    now() - interval '1 day'
  where not exists (select 1 from public.course_reviews where course_id = 'ai-automation' and user_id = v_yoon);

  -- performance-marketing
  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'performance-marketing', v_slug, v_jang, 5,
    '광고 데이터를 보는 눈이 완전히 달라졌습니다. ROAS, CPA 같은 지표를 이론이 아니라 실제 캠페인 데이터로 분석하는 방식이 너무 좋았어요. 마케터라면 필수로 들어야 할 강의입니다.',
    now() - interval '9 days'
  where not exists (select 1 from public.course_reviews where course_id = 'performance-marketing' and user_id = v_jang);

  insert into public.course_reviews (course_id, app_slug, user_id, rating, comment, created_at)
  select 'performance-marketing', v_slug, v_park, 4,
    '퍼마 강의 중에 가장 실용적이었습니다. 특히 예산 배분 최적화 전략 부분은 실무에 바로 쓸 수 있었어요. 강의 자료도 잘 정리되어 있어서 복습하기 편했습니다.',
    now() - interval '18 days'
  where not exists (select 1 from public.course_reviews where course_id = 'performance-marketing' and user_id = v_park);

end $$;

-- 결과 확인
select
  cr.course_id,
  p.display_name,
  cr.rating,
  left(cr.comment, 40) as comment_preview,
  cr.created_at::date as date
from public.course_reviews cr
join public.profiles p on p.id = cr.user_id
where cr.app_slug = 'online-class-landing'
order by cr.course_id, cr.created_at desc;
