-- 기존 DB에 프로필 필드 추가
-- Supabase 대시보드 → SQL Editor 에서 실행하세요.

alter table public.profiles
  add column if not exists bio    text,
  add column if not exists phone  text,
  add column if not exists job    text;
