-- ============================================================
-- 마이그레이션 v10: 게시글 카드용 메타 (조회수·답변 상태) + 시드 정리
-- 인덱스/구 버전과 동일한 푸터(답변완료·댓글 수·조회) 표시용
-- ============================================================

alter table public.posts add column if not exists view_count integer not null default 0;
alter table public.posts add column if not exists answer_state text not null default 'open';

alter table public.posts drop constraint if exists posts_answer_state_chk;
alter table public.posts add constraint posts_answer_state_chk
  check (answer_state in ('open', 'resolved'));

-- 시드 프로필 태그 (이전 화면과 동일한 표기)
update public.profiles set course_tag = 'React 심화반'
  where id = 'a0000001-0000-0000-0000-000000000001';
update public.profiles set course_tag = 'Python 데이터분석'
  where id = 'a0000002-0000-0000-0000-000000000002';
update public.profiles set course_tag = 'UX/UI 디자인'
  where id = 'a0000003-0000-0000-0000-000000000003';
update public.profiles set course_tag = 'Node.js 백엔드'
  where id = 'a0000004-0000-0000-0000-000000000004';

-- 본문·제목·메타 (이전 카드 한 줄 질문 + 상세는 짧은 보조 문장)
update public.posts set
  title = 'useEffect와 async',
  content = 'useEffect 내부에서 비동기 함수를 직접 호출하면 안 되는 이유가 정확히 무엇인가요? cleanup 함수와 관련이 있나요?',
  view_count = 125,
  answer_state = 'resolved'
where app_slug = 'online-class-landing'
  and author_id = 'a0000001-0000-0000-0000-000000000001';

update public.posts set
  title = 'groupby apply vs transform',
  content = 'Pandas에서 groupby 후 apply와 transform의 차이가 헷갈립니다. 실무에서는 어떤 상황에 어떤 걸 사용하나요?',
  view_count = 88,
  answer_state = 'open'
where app_slug = 'online-class-landing'
  and author_id = 'a0000002-0000-0000-0000-000000000002';

update public.posts set
  title = '디자인 시스템 토큰',
  content = '디자인 시스템을 처음 구축할 때 토큰 구조는 어디서부터 시작하는 게 좋을까요? 컬러부터? 타이포부터?',
  view_count = 140,
  answer_state = 'resolved'
where app_slug = 'online-class-landing'
  and author_id = 'a0000003-0000-0000-0000-000000000003';

update public.posts set
  title = 'Express 에러 핸들링',
  content = 'Express에서 미들웨어 에러 핸들링할 때 next(err)로 넘기는 패턴이 있는데, 프로덕션에서도 이 방식으로 충분한가요?',
  view_count = 63,
  answer_state = 'open'
where app_slug = 'online-class-landing'
  and author_id = 'a0000004-0000-0000-0000-000000000004';

-- 댓글 수 맞추기 (기존 시드 댓글 제거 후 재삽입 — 같은 글 기준)
delete from public.comments
where post_id in (
  select p.id from public.posts p
  where p.app_slug = 'online-class-landing'
    and p.author_id in (
      'a0000001-0000-0000-0000-000000000001',
      'a0000002-0000-0000-0000-000000000002',
      'a0000003-0000-0000-0000-000000000003',
      'a0000004-0000-0000-0000-000000000004'
    )
);

do $$
declare
  v_kim  uuid := 'a0000001-0000-0000-0000-000000000001';
  v_park uuid := 'a0000002-0000-0000-0000-000000000002';
  v_lee  uuid := 'a0000003-0000-0000-0000-000000000003';
  v_choi uuid := 'a0000004-0000-0000-0000-000000000004';
  pid uuid;
  i int;
begin
  select id into pid from public.posts where app_slug = 'online-class-landing' and author_id = v_kim limit 1;
  if pid is not null then
    for i in 1..7 loop
      insert into public.comments (post_id, author_id, content)
      values (pid, v_park, '도움되는 답글 예시 ' || i || ' — 클린업에서 취소 처리하면 됩니다.');
    end loop;
  end if;

  select id into pid from public.posts where app_slug = 'online-class-landing' and author_id = v_park limit 1;
  if pid is not null then
    for i in 1..3 loop
      insert into public.comments (post_id, author_id, content)
      values (pid, v_kim, 'apply/transform 차이 요약 ' || i);
    end loop;
  end if;

  select id into pid from public.posts where app_slug = 'online-class-landing' and author_id = v_lee limit 1;
  if pid is not null then
    for i in 1..5 loop
      insert into public.comments (post_id, author_id, content)
      values (pid, v_choi, '토큰 우선순위 팁 ' || i);
    end loop;
  end if;

  select id into pid from public.posts where app_slug = 'online-class-landing' and author_id = v_choi limit 1;
  if pid is not null then
    insert into public.comments (post_id, author_id, content)
    values (pid, v_lee, '글로벌 핸들러 + 도메인별 확장을 추천합니다.');
  end if;
end $$;
