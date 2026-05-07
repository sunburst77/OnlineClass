-- ============================================================
-- 마이그레이션 v6: 강좌 상세페이지용 확장 데이터
-- ============================================================

-- 1) courses 확장 컬럼
alter table public.courses
  add column if not exists long_desc text,
  add column if not exists objectives text[],
  add column if not exists prerequisites text[],
  add column if not exists instructor_bio text,
  add column if not exists instructor_image_url text;

-- 2) 커리큘럼 테이블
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

-- 3) 시드 데이터: courses 확장 필드

update public.courses set
  long_desc = 'Next.js 13/14 App Router를 활용한 실전 프로젝트를 처음부터 배포까지 완성합니다. SSR, ISR, CSR을 상황별로 선택하는 방법, 이미지·번들 최적화, 인증 연동, Vercel 배포까지 현업에서 바로 쓸 수 있는 기술을 깊이 있게 다룹니다.',
  objectives = ARRAY['Next.js App Router 기반 풀스택 웹앱 설계', 'SSR/ISR/CSR 렌더링 전략 선택과 최적화', 'Supabase 인증·DB 연동 실전 패턴', 'Vercel 기반 CI/CD 배포 자동화'],
  prerequisites = ARRAY['JavaScript ES6+ 기본 문법 이해', 'React 컴포넌트/Hook 기초 경험'],
  instructor_bio = '네이버, 카카오를 거쳐 현재 스타트업 CTO로 활동 중. 프론트엔드 아키텍처와 성능 최적화를 전문으로 강의합니다.'
where id = 'react-nextjs';

update public.courses set
  long_desc = '실무에서 가장 많이 쓰이는 Pandas, NumPy, Matplotlib, Seaborn을 한 과정에서 마스터합니다. EDA부터 대시보드 자동화까지, 데이터 직군 취업과 실무에 필요한 핵심 역량을 프로젝트 중심으로 익힙니다.',
  objectives = ARRAY['Pandas를 활용한 데이터 전처리/분석', 'Matplotlib·Seaborn 시각화 실전', '자동화 리포팅 파이프라인 구축', '포트폴리오용 EDA 프로젝트 완성'],
  prerequisites = ARRAY['Python 기본 문법 (변수, 반복문, 함수)', '엑셀 피벗테이블 수준의 데이터 이해'],
  instructor_bio = '삼성전자 데이터분석팀 출신. 현재 프리랜서 데이터 컨설턴트로 활동하며 데이터 교육 콘텐츠를 제작하고 있습니다.'
where id = 'python-data';

update public.courses set
  long_desc = 'Figma를 활용해 디자인 토큰, 컴포넌트 라이브러리, 페이지 템플릿까지 체계적인 디자인 시스템을 구축합니다. 개발팀과의 핸드오프, 디자인 QA, 다크모드 대응까지 실무 전 과정을 워크숍 형태로 진행합니다.',
  objectives = ARRAY['디자인 토큰 설계 및 관리 방법론', '재사용 가능한 컴포넌트 라이브러리 구축', '개발팀 협업을 위한 핸드오프 전략', '다크모드 · 반응형 대응 패턴'],
  prerequisites = ARRAY['Figma 기본 조작 경험', 'UI/UX 기초 개념 이해'],
  instructor_bio = '토스, 라인 등에서 10년간 프로덕트 디자이너로 활동. 현재 디자인 시스템 컨설팅 회사를 운영하고 있습니다.'
where id = 'ux-ui-design';

update public.courses set
  long_desc = 'Express/Fastify 기반 REST API 설계부터 JWT 인증, 로깅, 모니터링, Docker 컨테이너화, CI/CD 파이프라인까지 백엔드 운영 전반을 한 과정에서 다룹니다. 실제 서비스 장애 대응 시나리오도 실습합니다.',
  objectives = ARRAY['Express/Fastify RESTful API 설계 패턴', 'JWT 인증과 역할 기반 접근 제어', 'Docker + GitHub Actions CI/CD 구축', '로깅·모니터링·알림 운영 자동화'],
  prerequisites = ARRAY['JavaScript/TypeScript 기본 문법', 'HTTP 요청/응답 개념 이해'],
  instructor_bio = '쿠팡 백엔드팀 출신. 대규모 트래픽 환경에서의 API 설계와 운영 자동화를 전문으로 강의합니다.'
where id = 'nodejs-api';

update public.courses set
  long_desc = 'ChatGPT API, LangChain, RAG 파이프라인을 활용해 실제 업무에 적용 가능한 자동화 워크플로우를 구축합니다. 프롬프트 엔지니어링 기초부터 슬랙 봇, 문서 요약, 이메일 자동 분류까지 실전 프로젝트로 배웁니다.',
  objectives = ARRAY['프롬프트 엔지니어링 핵심 패턴', 'LangChain 기반 RAG 파이프라인 구축', '업무 자동화 봇 (슬랙·이메일) 개발', 'AI 서비스 배포와 비용 최적화'],
  prerequisites = ARRAY['Python 기본 문법 이해', 'API 호출 개념 (REST)'],
  instructor_bio = 'OpenAI 파트너 개발사 소속. AI 자동화 솔루션 설계와 프롬프트 엔지니어링을 전문으로 하고 있습니다.'
where id = 'ai-automation';

update public.courses set
  long_desc = 'Google Ads, Meta Ads 데이터를 기반으로 캠페인 성과를 분석하고 예산을 최적화하는 전략을 배웁니다. GA4 이벤트 설계, UTM 관리, ROAS 분석, A/B 테스트 설계까지 퍼포먼스 마케터의 핵심 역량을 한 과정에 담았습니다.',
  objectives = ARRAY['GA4 이벤트 설계와 전환 추적', 'Google/Meta Ads 캠페인 최적화', 'ROAS·LTV 기반 예산 배분 전략', 'A/B 테스트 설계와 통계적 의사결정'],
  prerequisites = ARRAY['디지털 마케팅 기초 개념', '스프레드시트 기본 활용 능력'],
  instructor_bio = '배달의민족 그로스팀 출신. 월 10억+ 규모 광고 예산 운용 경험을 바탕으로 실전 중심 강의를 진행합니다.'
where id = 'performance-marketing';

-- 4) 시드 데이터: 커리큘럼

insert into public.course_curriculum (course_id, week_number, title, description, sort_order) values
  ('react-nextjs', 1, 'Next.js 프로젝트 셋업과 App Router', '환경 설정, 폴더 구조, 라우팅 기초', 1),
  ('react-nextjs', 2, 'SSR vs ISR vs CSR 렌더링 전략', '각 방식의 장단점과 실전 선택 기준', 2),
  ('react-nextjs', 3, 'Supabase 인증 연동', '이메일/소셜 로그인, 세션 관리', 3),
  ('react-nextjs', 4, 'DB 모델링과 CRUD API', 'Supabase RLS, 관계형 쿼리 실습', 4),
  ('react-nextjs', 5, '이미지·번들 최적화', 'next/image, 코드 스플리팅, Lazy Loading', 5),
  ('react-nextjs', 6, 'UI 컴포넌트와 디자인 시스템', 'Tailwind + Headless UI 패턴', 6),
  ('react-nextjs', 7, '테스트와 에러 핸들링', 'Vitest, Error Boundary, Sentry 연동', 7),
  ('react-nextjs', 8, 'Vercel 배포와 CI/CD', '프리뷰 배포, 환경 변수 관리, 모니터링', 8),
  ('python-data', 1, 'Python 환경 셋업과 데이터 타입', 'Jupyter, venv, 기본 자료구조', 1),
  ('python-data', 2, 'NumPy 핵심과 배열 연산', '다차원 배열, 벡터화 연산, 브로드캐스팅', 2),
  ('python-data', 3, 'Pandas DataFrame 마스터', '인덱싱, 필터링, 그룹화, 피벗', 3),
  ('python-data', 4, '데이터 전처리 실전', '결측치, 이상치, 타입 변환, 병합', 4),
  ('python-data', 5, 'Matplotlib 시각화', '선/막대/산점도, 서브플롯, 스타일링', 5),
  ('python-data', 6, 'Seaborn 고급 시각화', '히트맵, 박스플롯, 페어플롯, 통계 시각화', 6),
  ('python-data', 7, 'EDA 프로젝트', '실제 데이터셋으로 탐색적 분석 수행', 7),
  ('python-data', 8, '리포팅 자동화', 'Jupyter → HTML/PDF, 스케줄링', 8),
  ('ux-ui-design', 1, '디자인 시스템 개론', '토큰, 컴포넌트, 패턴 개념 정립', 1),
  ('ux-ui-design', 2, '디자인 토큰 설계', '색상, 타이포그래피, 스페이싱 체계', 2),
  ('ux-ui-design', 3, '컴포넌트 라이브러리 구축', '버튼, 인풋, 카드 등 기본 컴포넌트', 3),
  ('ux-ui-design', 4, '복합 컴포넌트와 패턴', '네비게이션, 모달, 폼 패턴', 4),
  ('ux-ui-design', 5, '다크모드와 반응형', '토큰 기반 테마 전환, 브레이크포인트 전략', 5),
  ('ux-ui-design', 6, '핸드오프와 QA', '개발 전달 방법, 디자인 QA 체크리스트', 6),
  ('nodejs-api', 1, 'Express/Fastify 프로젝트 구조', '라우팅, 미들웨어, 환경 설정', 1),
  ('nodejs-api', 2, 'RESTful API 설계 패턴', 'CRUD, 페이지네이션, 에러 응답 규격', 2),
  ('nodejs-api', 3, 'JWT 인증과 RBAC', '토큰 발급/갱신, 역할 기반 접근 제어', 3),
  ('nodejs-api', 4, 'DB 연동 (PostgreSQL)', 'Prisma ORM, 마이그레이션, 시딩', 4),
  ('nodejs-api', 5, '파일 업로드와 스토리지', 'Multer, S3 연동, 이미지 리사이징', 5),
  ('nodejs-api', 6, '로깅과 모니터링', 'Winston, Pino, Datadog/Grafana 기초', 6),
  ('nodejs-api', 7, 'Docker 컨테이너화와 CI/CD', 'Dockerfile, GitHub Actions, 스테이지 배포', 7),
  ('ai-automation', 1, '생성형 AI와 프롬프트 기초', 'ChatGPT API, 프롬프트 패턴', 1),
  ('ai-automation', 2, 'LangChain 입문', '체인, 에이전트, 메모리 개념', 2),
  ('ai-automation', 3, 'RAG 파이프라인 구축', '임베딩, 벡터DB, 검색 증강 생성', 3),
  ('ai-automation', 4, '업무 자동화 봇 개발', '슬랙 봇, 이메일 분류기 실습', 4),
  ('ai-automation', 5, '배포와 비용 최적화', 'FastAPI 서빙, 토큰 절약 전략', 5),
  ('performance-marketing', 1, 'GA4 이벤트 설계와 세팅', '이벤트 분류, 맞춤 이벤트, 디버그뷰', 1),
  ('performance-marketing', 2, '전환 추적과 UTM 관리', '전환 설정, UTM 규칙, 어트리뷰션 모델', 2),
  ('performance-marketing', 3, 'Google Ads 캠페인 최적화', '입찰 전략, 타겟팅, 광고 소재 테스트', 3),
  ('performance-marketing', 4, 'ROAS 분석과 예산 배분', 'LTV 기반 예산 최적화, 보고서 자동화', 4)
on conflict do nothing;
