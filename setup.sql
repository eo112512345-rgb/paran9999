-- 특별실 예약 테이블
create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  date date not null,
  room text not null check (char_length(room) between 1 and 30),
  pi smallint not null check (pi between 0 and 11),
  period text check (char_length(period) <= 20),
  cls text not null check (char_length(cls) between 1 and 12),
  teacher text not null check (char_length(teacher) between 1 and 20),
  purpose text check (char_length(purpose) <= 60),
  owner_token text not null check (char_length(owner_token) between 16 and 64),
  created_at timestamptz not null default now(),
  unique (date, room, pi)
);

alter table public.bookings enable row level security;

drop policy if exists "anyone can read" on public.bookings;
create policy "anyone can read" on public.bookings
  for select to anon, authenticated using (true);

drop policy if exists "anyone can add" on public.bookings;
create policy "anyone can add" on public.bookings
  for insert to anon, authenticated
  with check (date >= (now() at time zone 'Asia/Seoul')::date
              and extract(isodow from date) < 6);

-- 취소용 비밀 토큰(owner_token)은 아무도 읽을 수 없게
revoke all on public.bookings from anon, authenticated;
grant select (id, date, room, pi, period, cls, teacher, purpose, created_at)
  on public.bookings to anon, authenticated;
grant insert (date, room, pi, period, cls, teacher, purpose, owner_token)
  on public.bookings to anon, authenticated;

-- 예약한 브라우저만 취소 가능
create or replace function public.cancel_booking(p_id uuid, p_token text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare n int;
begin
  delete from public.bookings where id = p_id and owner_token = p_token;
  get diagnostics n = row_count;
  return n > 0;
end
$$;

revoke all on function public.cancel_booking(uuid, text) from public;
grant execute on function public.cancel_booking(uuid, text) to anon, authenticated;
