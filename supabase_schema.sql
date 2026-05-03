-- supabase_schema.sql
-- DragonFist — Supabase PostgreSQL schema + Row Level Security policies.
-- Run this entire file in the Supabase SQL Editor to set up the database.

-- ═══════════════════════════════════════════════════════════════
-- EXTENSIONS
-- ═══════════════════════════════════════════════════════════════
create extension if not exists "uuid-ossp";

-- ═══════════════════════════════════════════════════════════════
-- USERS TABLE (mirrors Supabase auth.users)
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.users (
  id          uuid primary key references auth.users(id) on delete cascade,
  name        text        not null,
  email       text        not null,
  phone       text        default '',
  role        text        not null default 'student' check (role in ('student', 'teacher')),
  profile_pic text,
  created_at  timestamptz not null default now()
);

alter table public.users enable row level security;

-- ═══════════════════════════════════════════════════════════════
-- HELPER FUNCTIONS
-- ═══════════════════════════════════════════════════════════════

-- Function to check if user is a teacher (Security Definer avoids recursion)
create or replace function public.is_teacher()
returns boolean
language plpgsql
security definer set search_path = public
as $$
begin
  return exists (
    select 1 from public.users
    where id = auth.uid()
    and role = 'teacher'
  );
end;
$$;

-- ═══════════════════════════════════════════════════════════════
-- USERS TABLE POLICIES
-- ═══════════════════════════════════════════════════════════════

-- Users can read their own profile; teachers can read all
drop policy if exists "Users: read own" on public.users;
create policy "Users: read own" on public.users
  for select using (auth.uid() = id);

drop policy if exists "Teachers: read all users" on public.users;
create policy "Teachers: read all users" on public.users
  for select using (is_teacher());

drop policy if exists "Teachers: write users" on public.users;
create policy "Teachers: write users" on public.users
  for all using (is_teacher());

-- ═══════════════════════════════════════════════════════════════
-- STUDENTS TABLE
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.students (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid        not null references public.users(id) on delete cascade,
  batch       text        not null default 'morning' check (batch in ('morning', 'evening', 'weekend')),
  belt_rank   text        not null default 'white'
    check (belt_rank in ('white','yellow','orange','green','blue','brown','black')),
  join_date   date        not null default current_date,
  monthly_fee numeric     not null default 0,
  fcm_token   text,
  created_at  timestamptz not null default now()
);

alter table public.students enable row level security;

drop policy if exists "Students: read own record" on public.students;
create policy "Students: read own record" on public.students
  for select using (user_id = auth.uid());

drop policy if exists "Teachers: full access to students" on public.students;
create policy "Teachers: full access to students" on public.students
  for all using (is_teacher());

-- ═══════════════════════════════════════════════════════════════
-- ATTENDANCE TABLE
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.attendance (
  id           uuid primary key default uuid_generate_v4(),
  student_id   uuid        not null references public.students(id) on delete cascade,
  date         date        not null,
  status       text        not null default 'absent' check (status in ('present', 'absent')),
  marked_by    uuid        references public.users(id),
  session_type text        not null default 'regular',
  created_at   timestamptz not null default now(),
  unique (student_id, date)
);

alter table public.attendance enable row level security;

drop policy if exists "Students: read own attendance" on public.attendance;
create policy "Students: read own attendance" on public.attendance
  for select using (
    student_id in (
      select id from public.students where user_id = auth.uid()
    )
  );

drop policy if exists "Teachers: full attendance access" on public.attendance;
create policy "Teachers: full attendance access" on public.attendance
  for all using (is_teacher());

-- ═══════════════════════════════════════════════════════════════
-- FEES TABLE
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.fees (
  id         uuid primary key default uuid_generate_v4(),
  student_id uuid        not null references public.students(id) on delete cascade,
  month      text        not null, -- "YYYY-MM"
  amount     numeric     not null,
  due_date   date        not null,
  status     text        not null default 'pending' check (status in ('paid','pending','overdue')),
  paid_date  date,
  method     text        check (method in ('cash','upi','bank')),
  receipt_id text,
  created_at timestamptz not null default now()
);

alter table public.fees enable row level security;

drop policy if exists "Students: read own fees" on public.fees;
create policy "Students: read own fees" on public.fees
  for select using (
    student_id in (
      select id from public.students where user_id = auth.uid()
    )
  );

drop policy if exists "Teachers: full fees access" on public.fees;
create policy "Teachers: full fees access" on public.fees
  for all using (is_teacher());

-- ═══════════════════════════════════════════════════════════════
-- CLASSES TABLE
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.classes (
  id           uuid primary key default uuid_generate_v4(),
  batch        text        not null,
  date         date        not null,
  start_time   text        not null,
  end_time     text        not null,
  session_type text        not null default 'regular',
  notes        text        default '',
  created_by   uuid        references public.users(id),
  created_at   timestamptz not null default now()
);

alter table public.classes enable row level security;

drop policy if exists "Students: read classes for their batch" on public.classes;
create policy "Students: read classes for their batch" on public.classes
  for select using (
    batch in (
      select s.batch from public.students s where s.user_id = auth.uid()
    )
  );

drop policy if exists "Teachers: full classes access" on public.classes;
create policy "Teachers: full classes access" on public.classes
  for all using (is_teacher());

-- ═══════════════════════════════════════════════════════════════
-- ACTIVITIES TABLE
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.activities (
  id          uuid primary key default uuid_generate_v4(),
  title       text        not null,
  description text        default '',
  date        date        not null,
  image_url   text,
  created_by  uuid        references public.users(id),
  created_at  timestamptz not null default now()
);

alter table public.activities enable row level security;

drop policy if exists "All authenticated: read activities" on public.activities;
create policy "All authenticated: read activities" on public.activities
  for select using (auth.uid() is not null);

drop policy if exists "Teachers: write activities" on public.activities;
create policy "Teachers: write activities" on public.activities
  for all using (is_teacher());

-- ═══════════════════════════════════════════════════════════════
-- NOTIFICATIONS TABLE
-- ═══════════════════════════════════════════════════════════════
create table if not exists public.notifications (
  id           uuid primary key default uuid_generate_v4(),
  target_batch text        not null default 'all',
  title        text        not null,
  body         text        not null,
  sent_at      timestamptz not null default now(),
  sent_by      uuid        references public.users(id)
);

alter table public.notifications enable row level security;

drop policy if exists "Teachers: write notifications" on public.notifications;
create policy "Teachers: write notifications" on public.notifications
  for all using (is_teacher());
-- ═══════════════════════════════════════════════════════════════
-- AUTO-PROFILE TRIGGER
-- ═══════════════════════════════════════════════════════════════

-- Function to handle new user signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.users (id, name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', 'New User'),
    new.email,
    'teacher' -- Default role for self-registrations via the new teacher flow
  );
  return new;
end;
$$;

-- Trigger to call the function on signup
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
