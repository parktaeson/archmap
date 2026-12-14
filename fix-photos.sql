-- Gridmap: 사진 올리기 복구용 (여러 번 실행해도 괜찮아요)

-- 1) 사진 보관함(photos)이 없으면 만들고, 있으면 공개·크기·형식 설정을 맞춥니다.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- 2) 사진 파일: 로그인한 사람만 올리기, 누구나 보기, 내 사진 파일만 지우기
drop policy if exists "사진 올리기" on storage.objects;
drop policy if exists "로그인해서 사진 올리기" on storage.objects;
drop policy if exists "사진 보기" on storage.objects;
drop policy if exists "내 사진 파일 지우기" on storage.objects;
create policy "로그인해서 사진 올리기" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy "사진 보기" on storage.objects for select using (bucket_id = 'photos');
create policy "내 사진 파일 지우기" on storage.objects for delete to authenticated using (bucket_id = 'photos' and owner = auth.uid());

-- 3) 사진 기록 표(photos): 누구나 보기, 로그인해서 올리기
alter table photos add column if not exists uid uuid default auth.uid();
drop policy if exists "모두 읽기" on photos;
drop policy if exists "로그인해서 올리기" on photos;
create policy "모두 읽기" on photos for select using (true);
create policy "로그인해서 올리기" on photos for insert to authenticated with check (uid = auth.uid() and octet_length(data::text) < 2000);
grant select on photos to anon, authenticated;
grant select, insert, update, delete on photos to authenticated;

-- 확인: 아래 결과에 photos 한 줄이 나오고 public 이 true 면 정상이에요.
select id, public, file_size_limit, allowed_mime_types from storage.buckets where id = 'photos';
