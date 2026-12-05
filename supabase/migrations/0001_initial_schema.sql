-- Elokent — Migration initiale (Phase 0)
-- PostgreSQL / Supabase avec Row Level Security (RLS)

create extension if not exists pgcrypto;

-- ============================================================================
-- 1. PROFILS UTILISATEURS
-- ============================================================================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null default '',
  current_level text not null default 'beginner'
    check (current_level in ('beginner', 'intermediate', 'advanced', 'expert')),
  daily_goal_minutes integer not null default 5
    check (daily_goal_minutes between 1 and 120),
  teleprompter_prefs jsonb not null default '{
    "wpm": 135,
    "fontSize": 28,
    "useSerif": true,
    "showMarkers": true,
    "themeMode": "dark"
  }'::jsonb,
  current_streak integer not null default 0 check (current_streak >= 0),
  longest_streak integer not null default 0 check (longest_streak >= 0),
  last_practice_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ============================================================================
-- 2. CONTENUS ÉDITORIAUX PUBLICS (gérés via content/<lang>/)
-- ============================================================================
create table if not exists public.speeches (
  id uuid primary key default gen_random_uuid(),
  slug text not null,
  language text not null default 'fr',
  title text not null,
  author text not null,
  context text not null,
  level text not null
    check (level in ('beginner', 'intermediate', 'advanced', 'expert')),
  category text not null
    check (category in ('inspiration', 'plaidoyer', 'storytelling', 'classique', 'professionnel', 'esprit')),
  content text not null,
  word_count integer not null check (word_count > 0),
  estimated_seconds integer not null check (estimated_seconds > 0),
  focus_skills text[] not null default '{}',
  license text not null default 'CC BY-SA 4.0',
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (language, slug)
);

create index if not exists idx_speeches_lang_level on public.speeches (language, level) where is_published = true;
create index if not exists idx_speeches_category on public.speeches (category) where is_published = true;

create table if not exists public.quotes (
  id uuid primary key default gen_random_uuid(),
  slug text not null,
  language text not null default 'fr',
  text text not null,
  author text not null,
  theme text not null,
  default_tone text not null default 'Posé',
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  unique (language, slug)
);

create index if not exists idx_quotes_lang_theme on public.quotes (language, theme) where is_published = true;

create table if not exists public.tips (
  id uuid primary key default gen_random_uuid(),
  slug text not null,
  language text not null default 'fr',
  title text not null,
  pillar text not null
    check (pillar in ('voix_souffle', 'diction', 'rythme_silences', 'rhetorique', 'posture_trac')),
  summary text not null,
  body_markdown text not null,
  read_minutes integer not null default 2 check (read_minutes between 1 and 15),
  related_speech_slugs text[] not null default '{}',
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  unique (language, slug)
);

create index if not exists idx_tips_lang_pillar on public.tips (language, pillar) where is_published = true;

create table if not exists public.exercises (
  id uuid primary key default gen_random_uuid(),
  slug text not null,
  language text not null default 'fr',
  type text not null
    check (type in ('tongue_twister', 'breathing', 'improvisation')),
  title text not null,
  difficulty text not null default 'beginner'
    check (difficulty in ('beginner', 'intermediate', 'advanced')),
  prompt_content text not null,
  config jsonb not null default '{}'::jsonb,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  unique (language, slug)
);

create index if not exists idx_exercises_lang_type on public.exercises (language, type) where is_published = true;

-- ============================================================================
-- 3. DONNÉES PERSONNELLES UTILISATEUR
-- ============================================================================
create table if not exists public.user_speeches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  content text not null,
  word_count integer not null default 0 check (word_count >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_user_speeches_user on public.user_speeches (user_id, updated_at desc);

create table if not exists public.practice_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  speech_id uuid references public.speeches(id) on delete set null,
  user_speech_id uuid references public.user_speeches(id) on delete set null,
  exercise_id uuid references public.exercises(id) on delete set null,
  session_type text not null
    check (session_type in ('speech', 'user_speech', 'quote', 'exercise')),
  duration_seconds integer not null check (duration_seconds >= 0),
  wpm_setting integer check (wpm_setting between 60 and 260),
  score_clarity smallint check (score_clarity between 1 and 5),
  score_rhythm smallint check (score_rhythm between 1 and 5),
  score_presence smallint check (score_presence between 1 and 5),
  notes text,
  completed_at timestamptz not null default now()
);

create index if not exists idx_practice_sessions_user_date
  on public.practice_sessions (user_id, completed_at desc);

create table if not exists public.user_favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_type text not null check (item_type in ('speech', 'quote', 'tip')),
  item_id uuid not null,
  created_at timestamptz not null default now(),
  unique (user_id, item_type, item_id)
);

create index if not exists idx_user_favorites_user on public.user_favorites (user_id, item_type);

create table if not exists public.tip_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  tip_id uuid not null references public.tips(id) on delete cascade,
  completed_at timestamptz not null default now(),
  primary key (user_id, tip_id)
);

-- ============================================================================
-- 4. FONCTIONS & TRIGGERS
-- ============================================================================
create or replace function public.handle_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.handle_updated_at();

drop trigger if exists trg_speeches_updated_at on public.speeches;
create trigger trg_speeches_updated_at
  before update on public.speeches
  for each row execute function public.handle_updated_at();

drop trigger if exists trg_user_speeches_updated_at on public.user_speeches;
create trigger trg_user_speeches_updated_at
  before update on public.user_speeches
  for each row execute function public.handle_updated_at();

-- Création automatique du profil à l'inscription
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'username', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Mise à jour du streak lors d'une session terminée
create or replace function public.update_streak_on_practice()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_today date := (new.completed_at at time zone 'UTC')::date;
  v_last_date date;
  v_current integer;
  v_longest integer;
begin
  select last_practice_date, current_streak, longest_streak
    into v_last_date, v_current, v_longest
    from public.profiles
   where id = new.user_id
   for update;

  if not found then
    return new;
  end if;

  if v_last_date is null or v_last_date < v_today - interval '1 day' then
    v_current := 1;
  elsif v_last_date = v_today - interval '1 day' then
    v_current := v_current + 1;
  end if;

  if v_current > v_longest then
    v_longest := v_current;
  end if;

  update public.profiles
     set current_streak = v_current,
         longest_streak = v_longest,
         last_practice_date = greatest(coalesce(last_practice_date, v_today), v_today)
   where id = new.user_id;

  return new;
end;
$$;

drop trigger if exists trg_practice_sessions_streak on public.practice_sessions;
create trigger trg_practice_sessions_streak
  after insert on public.practice_sessions
  for each row execute function public.update_streak_on_practice();

-- ============================================================================
-- 5. ROW LEVEL SECURITY (RLS)
-- ============================================================================
alter table public.profiles enable row level security;
alter table public.speeches enable row level security;
alter table public.quotes enable row level security;
alter table public.tips enable row level security;
alter table public.exercises enable row level security;
alter table public.user_speeches enable row level security;
alter table public.practice_sessions enable row level security;
alter table public.user_favorites enable row level security;
alter table public.tip_progress enable row level security;

-- Contenus publics : lecture autorisée uniquement sur les éléments publiés
create policy "speeches_read_published" on public.speeches
  for select using (is_published = true);

create policy "quotes_read_published" on public.quotes
  for select using (is_published = true);

create policy "tips_read_published" on public.tips
  for select using (is_published = true);

create policy "exercises_read_published" on public.exercises
  for select using (is_published = true);

-- Profil : accès strictement limité au propriétaire
create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = id);

create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

-- Mes discours personnels
create policy "user_speeches_crud_own" on public.user_speeches
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Sessions de pratique
create policy "practice_sessions_crud_own" on public.practice_sessions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Favoris
create policy "user_favorites_crud_own" on public.user_favorites
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Progression sur les astuces
create policy "tip_progress_crud_own" on public.tip_progress
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
