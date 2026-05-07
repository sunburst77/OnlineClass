-- ============================================================
-- Migration v12: split community post category into board type + course
-- ============================================================

alter table public.posts
  add column if not exists post_type text not null default 'free';

update public.posts
  set post_type = 'free'
  where post_type not in ('free', 'qa');

alter table public.posts
  drop constraint if exists posts_post_type_chk;

alter table public.posts
  add constraint posts_post_type_chk
  check (post_type in ('free', 'qa'));

create index if not exists posts_post_type_idx
  on public.posts (post_type);
