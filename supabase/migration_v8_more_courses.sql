-- ============================================================
-- 마이그레이션 v8: 강좌 3개 추가 (총 9개로 3x3 그리드 완성)
-- ============================================================

-- 강좌 기본 등록
insert into public.courses (id, app_slug, name) values
  ('spring-boot-api',    'online-class-landing', 'Spring Boot & JPA 실전 서버 개발'),
  ('flutter-mobile',     'online-class-landing', 'Flutter 앱 개발 A to Z'),
  ('sql-analytics',      'online-class-landing', 'SQL & 데이터 분석 실무')
on conflict (id) do update set name = excluded.name;

-- Spring Boot
update public.courses set
  track                = 'Backend',
  duration_label       = '8주 과정',
  level                = '중급',
  instructor_name      = '김도현',
  instructor_avatar_char = '김',
  thumbnail_url        = 'Slice 7.png',
  badge_label          = 'NEW',
  live_count           = 178,
  rating               = 4.8,
  price_krw            = 129000,
  start_at             = '2026-06-05 20:00:00+09',
  end_at               = '2026-07-31 22:00:00+09',
  short_desc           = 'Spring Boot 3, JPA, QueryDSL로 실무 수준의 REST API를 구축합니다.',
  long_desc            = 'Spring Boot 3 기반으로 실제 서비스에서 쓰이는 RESTful API를 설계·개발하는 과정입니다. JPA와 QueryDSL을 활용한 쿼리 최적화, Spring Security 인증, Actuator 기반 운영 모니터링까지 다룹니다.',
  objectives           = ARRAY['Spring Boot 3 기반 RESTful API 설계', 'JPA / QueryDSL 쿼리 최적화', 'Spring Security JWT 인증 구현', 'Actuator + 모니터링 운영 자동화'],
  prerequisites        = ARRAY['Java 기본 문법 이해', 'HTTP REST 개념 이해'],
  instructor_bio       = '카카오 백엔드팀 출신. 대규모 트래픽 Java 서비스 설계와 JPA 최적화 경험을 바탕으로 강의합니다.',
  is_open              = true,
  sort_order           = 7
where id = 'spring-boot-api';

-- Flutter
update public.courses set
  track                = 'Mobile',
  duration_label       = '9주 과정',
  level                = '입문-중급',
  instructor_name      = '박지수',
  instructor_avatar_char = '박',
  thumbnail_url        = 'Slice 8.png',
  badge_label          = 'HOT',
  live_count           = 312,
  rating               = 4.9,
  price_krw            = 149000,
  start_at             = '2026-06-08 19:30:00+09',
  end_at               = '2026-08-10 21:30:00+09',
  short_desc           = 'Flutter로 iOS/Android 동시 대응 앱을 처음부터 배포까지 완성합니다.',
  long_desc            = 'Dart 기초부터 Flutter 위젯 트리, 상태관리(Riverpod), REST API 연동, Firebase 인증, App Store / Play Store 배포까지 한 강의에서 다룹니다. 실전 프로젝트로 포트폴리오를 완성합니다.',
  objectives           = ARRAY['Flutter 위젯 트리와 레이아웃 이해', 'Riverpod 기반 상태관리 패턴', 'REST API 연동 및 Firebase 인증', 'iOS / Android 배포 전 과정'],
  prerequisites        = ARRAY['객체지향 프로그래밍 기초', '모바일 앱 사용 경험'],
  instructor_bio       = '라인 모바일팀 출신. Flutter 상용 앱 5개 이상 출시 경험을 바탕으로 실전 위주 강의를 진행합니다.',
  is_open              = true,
  sort_order           = 8
where id = 'flutter-mobile';

-- SQL & 데이터분석
update public.courses set
  track                = 'Data',
  duration_label       = '6주 과정',
  level                = '입문',
  instructor_name      = '이수진',
  instructor_avatar_char = '이',
  thumbnail_url        = 'Slice 9.png',
  badge_label          = 'BEST',
  live_count           = 425,
  rating               = 4.9,
  price_krw            = 89000,
  start_at             = '2026-06-10 20:00:00+09',
  end_at               = '2026-07-22 22:00:00+09',
  short_desc           = 'SQL 기초부터 데이터 분석, 보고서 자동화까지 비개발자도 OK.',
  long_desc            = '엑셀만 쓰던 분도 수강 가능한 SQL 입문부터 시작합니다. SELECT, JOIN, 서브쿼리, 윈도우함수, 인덱스 최적화까지 다루며, Google Looker Studio를 활용한 데이터 시각화 대시보드 제작까지 완성합니다.',
  objectives           = ARRAY['SQL SELECT·JOIN·서브쿼리 마스터', '윈도우 함수와 성능 최적화', 'Looker Studio 데이터 시각화', '실무 분석 보고서 자동화'],
  prerequisites        = ARRAY['엑셀 기본 사용 가능', '데이터 분석에 대한 관심'],
  instructor_bio       = '네이버 데이터팀 출신. 비개발자를 위한 SQL 입문 강의로 누적 수강생 3,000명을 달성했습니다.',
  is_open              = true,
  sort_order           = 9
where id = 'sql-analytics';

-- 커리큘럼 추가
insert into public.course_curriculum (course_id, week_number, title, description, sort_order) values
  ('spring-boot-api', 1, 'Spring Boot 3 프로젝트 셋업',       'Gradle, 의존성, 패키지 구조', 1),
  ('spring-boot-api', 2, 'JPA 엔티티 설계와 연관관계',         '단방향/양방향, N+1 문제', 2),
  ('spring-boot-api', 3, 'RESTful API 설계와 예외처리',        'Controller/Service/Repository 패턴', 3),
  ('spring-boot-api', 4, 'QueryDSL 동적 쿼리',                 '조건 검색, 페이지네이션, 정렬', 4),
  ('spring-boot-api', 5, 'Spring Security JWT 인증',           '토큰 발급·검증, RBAC', 5),
  ('spring-boot-api', 6, '테스트 코드 작성',                   'JUnit5, MockMvc, Testcontainers', 6),
  ('spring-boot-api', 7, 'Docker 배포와 Actuator 모니터링',    'Dockerize, Health check, 메트릭', 7),
  ('spring-boot-api', 8, '실전 프로젝트 완성',                 '코드 리뷰, 배포, 문서화', 8),
  ('flutter-mobile',  1, 'Dart 언어와 Flutter 환경 셋업',      '변수, 함수, OOP, 에뮬레이터', 1),
  ('flutter-mobile',  2, '위젯 트리와 레이아웃',               'Row, Column, Stack, Scaffold', 2),
  ('flutter-mobile',  3, '상태관리 – Riverpod',                'Provider, AsyncNotifier, 의존성 주입', 3),
  ('flutter-mobile',  4, 'REST API 연동',                      'Dio, JSON 직렬화, 에러 처리', 4),
  ('flutter-mobile',  5, 'Firebase 인증과 Firestore',          '이메일·소셜 로그인, 실시간 DB', 5),
  ('flutter-mobile',  6, '지도·위치·카메라 활용',              'Google Maps, Geolocator, image_picker', 6),
  ('flutter-mobile',  7, '앱 성능 최적화',                     'Lazy loading, 이미지 캐싱, 프로파일링', 7),
  ('flutter-mobile',  8, 'App Store / Play Store 배포',        '서명, 빌드 최적화, 심사 가이드', 8),
  ('flutter-mobile',  9, '실전 프로젝트 완성',                  '쇼핑몰 앱 처음부터 배포까지', 9),
  ('sql-analytics',   1, 'SQL 환경 셋업과 기초 쿼리',          'SELECT, WHERE, ORDER BY', 1),
  ('sql-analytics',   2, '집계 함수와 GROUP BY',               'COUNT, SUM, AVG, HAVING', 2),
  ('sql-analytics',   3, 'JOIN으로 테이블 연결하기',           'INNER, LEFT, RIGHT JOIN 실습', 3),
  ('sql-analytics',   4, '서브쿼리와 CTE',                     'IN, EXISTS, WITH 구문', 4),
  ('sql-analytics',   5, '윈도우 함수 마스터',                 'ROW_NUMBER, RANK, LAG/LEAD', 5),
  ('sql-analytics',   6, 'Looker Studio 대시보드 제작',        'BigQuery 연동, 차트, 자동화 보고서', 6)
on conflict do nothing;
