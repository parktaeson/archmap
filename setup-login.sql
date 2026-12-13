-- Gridmap: 구글 로그인용 추가 설정 (여러 번 실행해도 괜찮아요) (setup.sql을 실행한 뒤, SQL Editor에 통째로 붙여 넣고 Run)
-- 누가 올렸는지 기록하는 칸(uid)을 더하고, "내 것만 고치고 지우기"로 규칙을 바꿉니다.

alter table places  add column if not exists uid uuid default auth.uid();
alter table reviews add column if not exists uid uuid default auth.uid();
alter table photos  add column if not exists uid uuid default auth.uid();

-- 관리자 명단 (관리자는 모든 글을 고치고 지울 수 있음)
create table if not exists admins (uid uuid primary key);
alter table admins enable row level security;
drop policy if exists "내가 관리자인지 확인" on admins;
drop policy if exists "내가 관리자인지 확인" on admins;
create policy "내가 관리자인지 확인" on admins for select to authenticated using (uid = auth.uid());
grant select on admins to authenticated;

-- 예전 규칙(로그인 없이 올리기) 지우기
drop policy if exists "새로 올리기" on places;
drop policy if exists "새로 올리기" on reviews;
drop policy if exists "새로 올리기" on photos;
revoke insert on places, reviews, photos from anon;

-- 새 규칙: 로그인한 사람만 올리기 / 내 것(또는 관리자)만 고치기·지우기
drop policy if exists "로그인해서 올리기" on places;
create policy "로그인해서 올리기" on places  for insert to authenticated with check (uid = auth.uid() and octet_length(data::text) < 20000);
drop policy if exists "로그인해서 올리기" on reviews;
create policy "로그인해서 올리기" on reviews for insert to authenticated with check (uid = auth.uid() and octet_length(data::text) < 20000);
drop policy if exists "로그인해서 올리기" on photos;
create policy "로그인해서 올리기" on photos  for insert to authenticated with check (uid = auth.uid() and octet_length(data::text) < 2000);
drop policy if exists "내 것 고치기" on places;
create policy "내 것 고치기" on places  for update to authenticated using (uid = auth.uid() or exists (select 1 from admins a where a.uid = auth.uid())) with check (octet_length(data::text) < 20000);
drop policy if exists "내 것 고치기" on reviews;
create policy "내 것 고치기" on reviews for update to authenticated using (uid = auth.uid() or exists (select 1 from admins a where a.uid = auth.uid())) with check (octet_length(data::text) < 20000);
drop policy if exists "내 것 지우기" on places;
create policy "내 것 지우기" on places  for delete to authenticated using (uid = auth.uid() or exists (select 1 from admins a where a.uid = auth.uid()));
drop policy if exists "내 것 지우기" on reviews;
create policy "내 것 지우기" on reviews for delete to authenticated using (uid = auth.uid() or exists (select 1 from admins a where a.uid = auth.uid()));
drop policy if exists "내 것 지우기" on photos;
create policy "내 것 지우기" on photos  for delete to authenticated using (uid = auth.uid() or exists (select 1 from admins a where a.uid = auth.uid()));
grant select, insert, update, delete on places, reviews, photos to authenticated;

-- 사진 파일: 로그인한 사람만 올리기
drop policy if exists "사진 올리기" on storage.objects;
drop policy if exists "로그인해서 사진 올리기" on storage.objects;
create policy "로그인해서 사진 올리기" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
drop policy if exists "내 사진 파일 지우기" on storage.objects;
create policy "내 사진 파일 지우기" on storage.objects for delete to authenticated using (bucket_id = 'photos' and owner = auth.uid());

-- ▼ 처음 구글 로그인을 한 번 한 뒤, 아래 줄의 이메일을 내 구글 이메일로 바꿔서 이 줄만 따로 실행하면 관리자가 됩니다.
-- insert into admins select id from auth.users where email = '내구글이메일@gmail.com';
