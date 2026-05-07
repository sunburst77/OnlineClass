# Online Class — 온라인 클래스 랜딩

실무형 온라인 강좌 플랫폼 UI입니다. 정적 HTML·Tailwind(CSS CDN)·Supabase(인증·DB)로 동작합니다.

**저장소:** [github.com/sunburst77/OnlineClass](https://github.com/sunburst77/OnlineClass)

## 기능 개요

- **랜딩** (`index.html`) — 히어로, 통계, 인기 강좌 카드, 커뮤니티 미리보기
- **전체 강좌** (`courses.html`) — 트랙 필터·수강 중 필터, 강좌 카드
- **강의 상세** (`course-detail.html`) — 정보·커리큘럼·강사·수강평·커뮤니티 탭, 수강 신청·Zoom 안내 모달
- **커뮤니티** (`community.html`) — 게시글 목록·필터·좋아요 등
- **마이페이지** (`dashboard.html`) — 프로필, 수강 강좌, Zoom 입장 안내 등
- **로그인/회원가입** (`login.html`)

디자인 톤앤매너 기준 페이지는 `master.html`입니다.

## 요구 사항

- 최신 브라우저
- Supabase 프로젝트(API URL · anon 키 · 테이블/RLS)
- 로컬에서 열 경우 **HTTPS가 아니면** 브라우저 클립보드 등 일부 API가 제한될 수 있으므로, 가능하면 간단한 정적 서버로 제공하는 것을 권장합니다.

## 설정

`js/config.js`에서 다음을 프로젝트에 맞게 수정합니다.

- `ONLINE_CLASS_SUPABASE_URL`
- `ONLINE_CLASS_SUPABASE_ANON_KEY` (공개 anon 키 — **서비스 롤 키는 저장소에 넣지 마세요**)
- `APP_SLUG` — Supabase `app_registry.slug` 및 마이그레이션 스크립트와 동일해야 합니다.

운영 저장소에는 비밀 번호만 별도 환경 변수·CI 시크릿으로 두는 편이 안전합니다.

## 데이터베이스

`supabase/schema.sql`을 기준으로 스키마를 맞추고, 순서대로 `migration_v*.sql` 파일을 검토 후 Supabase SQL Editor 등에서 필요한 파일만 실행하세요.

수강평 기능은 예를 들어 `migration_v14_course_reviews.sql` · `migration_v15_seed_reviews.sql` 등을 참고합니다. Zoom 주소 등은 해당 마이그레이션 파일 주석을 확인하세요.

## 로컬 실행 예시

```bash
# Python 3
python -m http.server 5500

# Node (npx)
npx serve .
```

브라우저에서 `http://localhost:5500` 등으로 `index.html`을 엽니다.

## 라이선스

교육·포트폴리오 목적에 맞게 사용하시면 됩니다. 상업 이용 시 포함된 에셋(이미지·폰트) 라이선스를 각각 확인하세요.
