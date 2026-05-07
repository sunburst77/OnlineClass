-- ============================================================
-- 마이그레이션 v9: 커뮤니티 샘플 게시글 시드 데이터
-- Supabase SQL Editor에서 실행하세요
-- ============================================================

do $$
declare
  v_kim  uuid := 'a0000001-0000-0000-0000-000000000001';
  v_park uuid := 'a0000002-0000-0000-0000-000000000002';
  v_lee  uuid := 'a0000003-0000-0000-0000-000000000003';
  v_choi uuid := 'a0000004-0000-0000-0000-000000000004';
  v_slug text := 'online-class-landing';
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
     'seed_kim@example.com',   '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"김서연","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_park, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_park@example.com',  '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"박준형","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_lee,  '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_lee@example.com',   '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"이하늘","app_slug":"online-class-landing"}',
     false, '', '', '', ''),
    (v_choi, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
     'seed_choi@example.com',  '', now(), now(), now(),
     '{"provider":"email","providers":["email"]}',
     '{"display_name":"최민수","app_slug":"online-class-landing"}',
     false, '', '', '', '')
  on conflict (id) do nothing;

  -- ② profiles upsert (스키마에 app_slug 컬럼 없음 — posts 에만 app_slug)
  insert into public.profiles (id, display_name, course_tag)
  values
    (v_kim,  '김서연', 'React 심화반'),
    (v_park, '박준형', 'Python 데이터분석'),
    (v_lee,  '이하늘', 'UX/UI 디자인'),
    (v_choi, '최민수', 'Node.js 백엔드')
  on conflict (id) do update
    set display_name = excluded.display_name,
        course_tag   = excluded.course_tag;

  -- ③ 게시글 삽입 (중복 방지)
  insert into public.posts (author_id, course_id, app_slug, title, content, created_at)
  select v_kim, 'react-nextjs', v_slug,
    'useEffect와 async',
    'useEffect 내부에서 비동기 함수를 직접 호출하면 안 되는 이유가 정확히 무엇인가요? cleanup 함수와 관련이 있나요?',
    now() - interval '3 minutes'
  where not exists (
    select 1 from public.posts
    where author_id = v_kim and app_slug = v_slug
      and title = 'useEffect와 async'
  );

  insert into public.posts (author_id, course_id, app_slug, title, content, created_at)
  select v_park, 'python-data', v_slug,
    'groupby apply vs transform',
    'Pandas에서 groupby 후 apply와 transform의 차이가 헷갈립니다. 실무에서는 어떤 상황에 어떤 걸 사용하나요?',
    now() - interval '12 minutes'
  where not exists (
    select 1 from public.posts
    where author_id = v_park and app_slug = v_slug
      and title = 'groupby apply vs transform'
  );

  insert into public.posts (author_id, course_id, app_slug, title, content, created_at)
  select v_lee, 'ux-ui-design', v_slug,
    '디자인 시스템 토큰',
    '디자인 시스템을 처음 구축할 때 토큰 구조는 어디서부터 시작하는 게 좋을까요? 컬러부터? 타이포부터?',
    now() - interval '25 minutes'
  where not exists (
    select 1 from public.posts
    where author_id = v_lee and app_slug = v_slug
      and title = '디자인 시스템 토큰'
  );

  insert into public.posts (author_id, course_id, app_slug, title, content, created_at)
  select v_choi, 'nodejs-api', v_slug,
    'Express 에러 핸들링',
    'Express에서 미들웨어 에러 핸들링할 때 next(err)로 넘기는 패턴이 있는데, 프로덕션에서도 이 방식으로 충분한가요?',
    now() - interval '31 minutes'
  where not exists (
    select 1 from public.posts
    where author_id = v_choi and app_slug = v_slug
      and title = 'Express 에러 핸들링'
  );

end $$;
