-- 기존에 schema.sql(구버전)만 적용한 DB용 마이그레이션
-- SQL Editor에서 한 번 실행하세요. (이미 app_slug가 있으면 오류나 일부는 건너뛰면 됩니다.)

-- ---------------------------------------------------------------------------
-- 앱 식별자 화이트리스트
-- ---------------------------------------------------------------------------
create table if not exists public.app_registry (
  slug text primary key
);

insert into public.app_registry (slug) values ('online-class-landing')
on conflict (slug) do nothing;

-- 다른 프론트용 slug 추가 예:
-- insert into public.app_registry (slug) values ('my-other-app') on conflict do nothing;

-- ---------------------------------------------------------------------------
-- posts.app_slug
-- ---------------------------------------------------------------------------
alter table public.posts add column if not exists app_slug text;

update public.posts set app_slug = 'online-class-landing' where app_slug is null;

do $$
begin
  alter table public.posts alter column app_slug set not null;
exception
  when others then null;
end $$;

do $$
begin
  alter table public.posts
    drop constraint if exists posts_app_slug_fkey;
  alter table public.posts
    add constraint posts_app_slug_fkey foreign key (app_slug) references public.app_registry (slug);
exception
  when duplicate_object then null;
end $$;

create index if not exists posts_app_slug_idx on public.posts (app_slug);

-- ---------------------------------------------------------------------------
-- RLS 헬퍼 · 정책 교체
-- ---------------------------------------------------------------------------
create or replace function public.user_can_access_app(p_slug text)
returns boolean
language sql
stable
security invoker
set search_path = public
as $$
  select
    exists (
      select 1
      from jsonb_array_elements_text(
        coalesce((auth.jwt()->'user_metadata'->'app_slugs')::jsonb, '[]'::jsonb)
      ) as t (slug)
      where t.slug = p_slug
    )
    or coalesce(auth.jwt()->'user_metadata'->>'app_slug', '') = p_slug;
$$;

drop policy if exists "게시글 조회 허용" on public.posts;
create policy "게시글 조회 허용"
  on public.posts for select
  using (true);

drop policy if exists "게시글 작성" on public.posts;
create policy "게시글 작성"
  on public.posts for insert
  with check (
    auth.uid() = author_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
    and public.user_can_access_app(app_slug)
  );

drop policy if exists "게시글 수정 본인" on public.posts;
create policy "게시글 수정 본인"
  on public.posts for update
  using (
    auth.uid() = author_id
    and public.user_can_access_app(app_slug)
  )
  with check (
    auth.uid() = author_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
    and public.user_can_access_app(app_slug)
  );

drop policy if exists "게시글 삭제 본인" on public.posts;
create policy "게시글 삭제 본인"
  on public.posts for delete
  using (
    auth.uid() = author_id
    and public.user_can_access_app(app_slug)
  );

drop policy if exists "댓글 조회 허용" on public.comments;
create policy "댓글 조회 허용"
  on public.comments for select
  using (true);

drop policy if exists "댓글 작성" on public.comments;
create policy "댓글 작성"
  on public.comments for insert
  with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
        and public.user_can_access_app(p.app_slug)
    )
  );

drop policy if exists "댓글 수정 본인" on public.comments;
create policy "댓글 수정 본인"
  on public.comments for update
  using (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
        and public.user_can_access_app(p.app_slug)
    )
  )
  with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
        and public.user_can_access_app(p.app_slug)
    )
  );

drop policy if exists "댓글 삭제 본인" on public.comments;
create policy "댓글 삭제 본인"
  on public.comments for delete
  using (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
        and public.user_can_access_app(p.app_slug)
    )
  );
