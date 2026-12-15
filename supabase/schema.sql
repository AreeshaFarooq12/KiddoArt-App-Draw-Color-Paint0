-- =====================================================================
-- KiddoArt database schema (v2)
-- Supabase Dashboard > SQL Editor > New query > paste this > Run
-- Is file ko dobara run karna safe hai (purani v1 tables ko bhi update kar deti hai).
-- =====================================================================

-- 1) PROFILES: har user ka profile (name, avatar, stars, settings)
create table if not exists public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  name          text        not null default 'Little Artist',
  avatar        text        not null default '🦊',
  stars         integer     not null default 0,
  theme_mode    text        not null default 'light',   -- 'light' | 'dark'
  seed_index    integer     not null default 0,         -- app color (0..5)
  sound         boolean     not null default true,
  music         boolean     not null default true,
  notifications boolean     not null default true,
  created_at    timestamptz not null default now()
);
alter table public.profiles add column if not exists avatar text not null default '🦊';

-- 2) DRAWINGS: saved artwork (strokes JSON mein)
create table if not exists public.drawings (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid        not null default auth.uid()
                            references auth.users (id) on delete cascade,
  title         text        not null,
  strokes       jsonb       not null,
  canvas_width  double precision not null,
  canvas_height double precision not null,
  created_at    timestamptz not null default now()
);
create index if not exists drawings_user_created_idx
  on public.drawings (user_id, created_at desc);

-- 3) ACTIVITIES: bachay ne kya kiya (draw, coloring, lesson, mix, challenge)
create table if not exists public.activities (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid        not null default auth.uid()
                          references auth.users (id) on delete cascade,
  type        text        not null,   -- draw | coloring | lesson | mix | challenge
  detail      text        not null default '',
  stars       integer     not null default 0,
  created_at  timestamptz not null default now()
);
create index if not exists activities_user_created_idx
  on public.activities (user_id, created_at desc);

-- 4) ACHIEVEMENTS: unlock hue badges
create table if not exists public.achievements (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid        not null default auth.uid()
                          references auth.users (id) on delete cascade,
  badge_key   text        not null,
  unlocked_at timestamptz not null default now(),
  unique (user_id, badge_key)
);

-- 5) NOTIFICATIONS: in-app notifications
create table if not exists public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid        not null default auth.uid()
                          references auth.users (id) on delete cascade,
  title       text        not null,
  body        text        not null default '',
  icon        text        not null default '🔔',
  read        boolean     not null default false,
  created_at  timestamptz not null default now()
);
create index if not exists notifications_user_created_idx
  on public.notifications (user_id, created_at desc);

-- 6) ROW LEVEL SECURITY: har user sirf apna data dekh/badal sake
alter table public.profiles      enable row level security;
alter table public.drawings      enable row level security;
alter table public.activities    enable row level security;
alter table public.achievements  enable row level security;
alter table public.notifications enable row level security;

-- profiles
drop policy if exists "profiles_select_own" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = id);
create policy "profiles_insert_own" on public.profiles
  for insert with check (auth.uid() = id);
create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

-- drawings
drop policy if exists "drawings_select_own" on public.drawings;
drop policy if exists "drawings_insert_own" on public.drawings;
drop policy if exists "drawings_delete_own" on public.drawings;
create policy "drawings_select_own" on public.drawings
  for select using (auth.uid() = user_id);
create policy "drawings_insert_own" on public.drawings
  for insert with check (auth.uid() = user_id);
create policy "drawings_delete_own" on public.drawings
  for delete using (auth.uid() = user_id);

-- activities
drop policy if exists "activities_select_own" on public.activities;
drop policy if exists "activities_insert_own" on public.activities;
create policy "activities_select_own" on public.activities
  for select using (auth.uid() = user_id);
create policy "activities_insert_own" on public.activities
  for insert with check (auth.uid() = user_id);

-- achievements
drop policy if exists "achievements_select_own" on public.achievements;
drop policy if exists "achievements_insert_own" on public.achievements;
create policy "achievements_select_own" on public.achievements
  for select using (auth.uid() = user_id);
create policy "achievements_insert_own" on public.achievements
  for insert with check (auth.uid() = user_id);

-- notifications
drop policy if exists "notifications_select_own" on public.notifications;
drop policy if exists "notifications_insert_own" on public.notifications;
drop policy if exists "notifications_update_own" on public.notifications;
drop policy if exists "notifications_delete_own" on public.notifications;
create policy "notifications_select_own" on public.notifications
  for select using (auth.uid() = user_id);
create policy "notifications_insert_own" on public.notifications
  for insert with check (auth.uid() = user_id);
create policy "notifications_update_own" on public.notifications
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "notifications_delete_own" on public.notifications
  for delete using (auth.uid() = user_id);

-- 7) TRIGGER: signup hote hi profile + welcome notification ban jaye
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, name)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data ->> 'name', ''), 'Little Artist')
  )
  on conflict (id) do nothing;

  insert into public.notifications (user_id, title, body, icon)
  values (new.id, 'Welcome to KiddoArt!',
          'Start drawing and collect stars and badges.', '🎉');
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
