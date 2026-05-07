-- ============================================================
-- 마이그레이션 v11: courses 테이블에 줌 강의 링크(zoom_url) 추가
-- ============================================================
-- 각 강의마다 고유한 Zoom 링크가 하나씩 저장됩니다.
-- Supabase SQL Editor에서 이 파일을 전체 실행하세요.
-- ============================================================

-- 1. courses 테이블에 zoom_url 컬럼 추가
alter table public.courses
  add column if not exists zoom_url text;

-- 2. 각 강좌별 Zoom 링크 설정
--    (실제 운영 시 강사로부터 받은 실제 Zoom 링크로 교체하세요)

update public.courses
  set zoom_url = 'https://us05web.zoom.us/j/81234567891?pwd=react-nextjs-live-2026'
where id = 'react-nextjs'
  and app_slug = 'online-class-landing';

update public.courses
  set zoom_url = 'https://us05web.zoom.us/j/82345678912?pwd=python-data-live-2026'
where id = 'python-data'
  and app_slug = 'online-class-landing';

update public.courses
  set zoom_url = 'https://us05web.zoom.us/j/83456789123?pwd=uxui-design-live-2026'
where id = 'ux-ui-design'
  and app_slug = 'online-class-landing';

update public.courses
  set zoom_url = 'https://us05web.zoom.us/j/84567891234?pwd=nodejs-api-live-2026'
where id = 'nodejs-api'
  and app_slug = 'online-class-landing';

update public.courses
  set zoom_url = 'https://us05web.zoom.us/j/85678912345?pwd=ai-automation-live-2026'
where id = 'ai-automation'
  and app_slug = 'online-class-landing';

update public.courses
  set zoom_url = 'https://us05web.zoom.us/j/86789123456?pwd=performance-mkt-live-2026'
where id = 'performance-marketing'
  and app_slug = 'online-class-landing';

-- 3. courses 행이 아직 없는 환경을 위한 INSERT fallback
--    courses.id 가 PK이므로 ON CONFLICT (id) 로 upsert합니다.
--    이미 존재하는 row는 zoom_url만 갱신하고, 없으면 최소 데이터로 새로 삽입합니다.

insert into public.courses (id, app_slug, name, zoom_url)
values
  ('react-nextjs',          'online-class-landing', 'React & Next.js 프로덕션 레벨 웹앱',   'https://us05web.zoom.us/j/81234567891?pwd=react-nextjs-live-2026'),
  ('python-data',           'online-class-landing', 'Python 데이터 분석 & 시각화 마스터클래스', 'https://us05web.zoom.us/j/82345678912?pwd=python-data-live-2026'),
  ('ux-ui-design',          'online-class-landing', 'UX/UI 디자인 시스템 실전 워크숍',       'https://us05web.zoom.us/j/83456789123?pwd=uxui-design-live-2026'),
  ('nodejs-api',            'online-class-landing', 'Node.js API 설계와 운영 자동화',        'https://us05web.zoom.us/j/84567891234?pwd=nodejs-api-live-2026'),
  ('ai-automation',         'online-class-landing', '생성형 AI 실무 자동화 프로젝트',         'https://us05web.zoom.us/j/85678912345?pwd=ai-automation-live-2026'),
  ('performance-marketing', 'online-class-landing', '퍼포먼스 마케팅 데이터 실전 캠프',       'https://us05web.zoom.us/j/86789123456?pwd=performance-mkt-live-2026')
on conflict (id)
do update set zoom_url = excluded.zoom_url;

-- 4. 결과 확인용 조회
select id, app_slug, name, zoom_url
from public.courses
where app_slug = 'online-class-landing'
order by sort_order;
