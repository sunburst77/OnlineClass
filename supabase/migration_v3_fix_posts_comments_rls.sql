-- v3: posts/comments RLS 안정화
-- 목적: user_metadata(app_slugs) 토큰 반영 지연으로 인한 403(Forbidden) 제거

-- posts
drop policy if exists "게시글 작성" on public.posts;
create policy "게시글 작성"
  on public.posts for insert
  with check (
    auth.uid() = author_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
  );

drop policy if exists "게시글 수정 본인" on public.posts;
create policy "게시글 수정 본인"
  on public.posts for update
  using (auth.uid() = author_id)
  with check (
    auth.uid() = author_id
    and exists (select 1 from public.app_registry r where r.slug = app_slug)
  );

drop policy if exists "게시글 삭제 본인" on public.posts;
create policy "게시글 삭제 본인"
  on public.posts for delete
  using (auth.uid() = author_id);

-- comments
drop policy if exists "댓글 작성" on public.comments;
create policy "댓글 작성"
  on public.comments for insert
  with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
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
    )
  )
  with check (
    auth.uid() = author_id
    and exists (
      select 1 from public.posts p
      where p.id = post_id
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
    )
  );

