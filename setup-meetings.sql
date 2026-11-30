-- 부장회의 결과 테이블
create table if not exists public.meetings (
  id uuid primary key default gen_random_uuid(),
  meeting_date date not null,
  title text not null check (char_length(title) between 1 and 80),
  content text not null check (char_length(content) between 1 and 8000),
  author text not null check (char_length(author) between 1 and 20),
  owner_token text not null check (char_length(owner_token) between 16 and 64),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.meetings enable row level security;

drop policy if exists "anyone can read" on public.meetings;
create policy "anyone can read" on public.meetings
  for select to anon, authenticated using (true);

drop policy if exists "anyone can add" on public.meetings;
create policy "anyone can add" on public.meetings
  for insert to anon, authenticated with check (true);

revoke all on public.meetings from anon, authenticated;
grant select (id, meeting_date, title, content, author, created_at, updated_at)
  on public.meetings to anon, authenticated;
grant insert (meeting_date, title, content, author, owner_token)
  on public.meetings to anon, authenticated;

-- 글을 쓴 브라우저만 수정
create or replace function public.update_meeting(
  p_id uuid, p_token text, p_date date, p_title text, p_content text, p_author text)
returns boolean language plpgsql security definer set search_path = public as $$
declare n int;
begin
  update public.meetings
     set meeting_date = p_date, title = p_title, content = p_content,
         author = p_author, updated_at = now()
   where id = p_id and owner_token = p_token;
  get diagnostics n = row_count;
  return n > 0;
end $$;

-- 글을 쓴 브라우저만 삭제
create or replace function public.delete_meeting(p_id uuid, p_token text)
returns boolean language plpgsql security definer set search_path = public as $$
declare n int;
begin
  delete from public.meetings where id = p_id and owner_token = p_token;
  get diagnostics n = row_count;
  return n > 0;
end $$;

revoke all on function public.update_meeting(uuid, text, date, text, text, text) from public;
revoke all on function public.delete_meeting(uuid, text) from public;
grant execute on function public.update_meeting(uuid, text, date, text, text, text) to anon, authenticated;
grant execute on function public.delete_meeting(uuid, text) to anon, authenticated;
