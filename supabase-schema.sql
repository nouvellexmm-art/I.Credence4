create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('educator','student')),
  first_name text not null default '',
  last_name text not null default '',
  email text not null default '',
  grad_year text,
  points integer not null default 0,
  profile_photo text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_app_state (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  role text not null check (role in ('educator','student')),
  points integer not null default 0,
  profile_photo text,
  activities jsonb not null default '[]'::jsonb,
  notifications jsonb not null default '[]'::jsonb,
  selected_role text,
  current_hub_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.hubs (
  id uuid primary key default gen_random_uuid(),
  educator_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  grade text,
  teacher_name text not null,
  goal text not null,
  goal_target integer not null default 0,
  goal_unit text not null default 'items',
  students_count integer not null default 0,
  progress integer not null default 0,
  code text not null unique,
  banner_img text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.hub_members (
  hub_id uuid not null references public.hubs(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  progress integer not null default 0,
  points integer not null default 0,
  submission_note text,
  submission_time text,
  submission_img text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (hub_id, student_id)
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists user_app_state_set_updated_at on public.user_app_state;
create trigger user_app_state_set_updated_at
before update on public.user_app_state
for each row execute function public.set_updated_at();

drop trigger if exists hubs_set_updated_at on public.hubs;
create trigger hubs_set_updated_at
before update on public.hubs
for each row execute function public.set_updated_at();

drop trigger if exists hub_members_set_updated_at on public.hub_members;
create trigger hub_members_set_updated_at
before update on public.hub_members
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.user_app_state enable row level security;
alter table public.hubs enable row level security;
alter table public.hub_members enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own" on public.profiles
for select using (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles
for insert with check (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
for update using (auth.uid() = id);

drop policy if exists "user_app_state_select_own" on public.user_app_state;
create policy "user_app_state_select_own" on public.user_app_state
for select using (auth.uid() = user_id);

drop policy if exists "user_app_state_insert_own" on public.user_app_state;
create policy "user_app_state_insert_own" on public.user_app_state
for insert with check (auth.uid() = user_id);

drop policy if exists "user_app_state_update_own" on public.user_app_state;
create policy "user_app_state_update_own" on public.user_app_state
for update using (auth.uid() = user_id);

drop policy if exists "educator_select_own_hubs" on public.hubs;
create policy "educator_select_own_hubs" on public.hubs
for select using (
  auth.uid() = educator_id
  or exists (
    select 1 from public.hub_members hm
    where hm.hub_id = hubs.id and hm.student_id = auth.uid()
  )
);

drop policy if exists "educator_insert_own_hubs" on public.hubs;
create policy "educator_insert_own_hubs" on public.hubs
for insert with check (auth.uid() = educator_id);

drop policy if exists "educator_update_own_hubs" on public.hubs;
create policy "educator_update_own_hubs" on public.hubs
for update using (auth.uid() = educator_id);

drop policy if exists "hub_members_select_related" on public.hub_members;
create policy "hub_members_select_related" on public.hub_members
for select using (
  auth.uid() = student_id
  or exists (
    select 1 from public.hubs h
    where h.id = hub_members.hub_id and h.educator_id = auth.uid()
  )
);

drop policy if exists "students_insert_own_membership" on public.hub_members;
create policy "students_insert_own_membership" on public.hub_members
for insert with check (auth.uid() = student_id);

drop policy if exists "students_update_own_membership" on public.hub_members;
create policy "students_update_own_membership" on public.hub_members
for update using (auth.uid() = student_id);

comment on table public.profiles is 'Private per-user account profile data';
comment on table public.user_app_state is 'Private saved app state per user';
comment on table public.hubs is 'Educator-created hubs that students can join by code';
comment on table public.hub_members is 'Student membership, progress, points, and submission state per hub';
