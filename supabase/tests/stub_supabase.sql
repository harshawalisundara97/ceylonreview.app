-- Minimal stand-in for the parts of a Supabase project the photo migrations
-- touch, so they can be tested on plain PostgreSQL without production access.
-- Mirrors: roles anon/authenticated/service_role, auth.uid() from the JWT
-- claim setting, storage.buckets/objects with RLS, and the app's existing
-- public tables, is_admin() and policies as documented in docs/BACKEND_PLAN.md
-- and docs/superpowers/plans/*.

create role anon nologin;
create role authenticated nologin;
create role service_role nologin bypassrls;

create schema auth;
create table auth.users (id uuid primary key);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;

create schema storage;
create table storage.buckets (
  id text primary key, name text not null, public boolean default false,
  file_size_limit bigint, allowed_mime_types text[], created_at timestamptz default now()
);
create table storage.objects (
  id uuid primary key default gen_random_uuid(),
  bucket_id text references storage.buckets(id), name text not null,
  owner uuid default auth.uid(), metadata jsonb, created_at timestamptz default now(),
  unique (bucket_id, name)
);
alter table storage.objects enable row level security;
create function storage.foldername(name text) returns text[] language sql immutable as $$
  select (string_to_array(name, '/'))[1:array_length(string_to_array(name, '/'), 1) - 1]
$$;

create type place_category as enum ('food', 'nature', 'beach', 'hotels', 'temples', 'shopping');

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  name text not null, email text not null,
  role text not null default 'user' check (role in ('user', 'admin')),
  created_at timestamptz not null default now()
);

create table public.places (
  id text primary key, name text not null, category place_category not null,
  district text not null, latitude double precision not null, longitude double precision not null,
  rating numeric(2,1) not null default 0, review_count int not null default 0,
  description text not null, image_url text not null, trending boolean not null default false,
  created_at timestamptz not null default now(),
  price_level int, opens_at text, closes_at text,
  added_by uuid references public.profiles(id)
);
create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  place_id text not null references public.places on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  author_name text not null, rating int not null, text text not null,
  photo_urls text[] not null default '{}', created_at timestamptz not null default now()
);
create table public.favorites (
  user_id uuid not null references public.profiles on delete cascade,
  place_id text not null references public.places on delete cascade,
  created_at timestamptz not null default now(), primary key (user_id, place_id)
);

create function public.is_admin() returns boolean language sql security definer stable as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
$$;

alter table public.places enable row level security;
create policy "Places are publicly readable" on public.places for select using (true);
create policy "Authenticated users can add places" on public.places for insert to authenticated
  with check (added_by = auth.uid());
create policy "Creators can update their places" on public.places for update to authenticated
  using (added_by = auth.uid());
create policy "Admins can delete any place" on public.places for delete to authenticated
  using (public.is_admin());

insert into storage.buckets (id, name, public) values ('place-photos', 'place-photos', true);
create policy "Public read for place photos" on storage.objects for select using (bucket_id = 'place-photos');
create policy "Users upload into their own folder" on storage.objects for insert to authenticated
  with check (bucket_id = 'place-photos' and (storage.foldername(name))[1] = auth.uid()::text);

-- Supabase's default grants: RLS, not grants, is the gatekeeper.
grant usage on schema public, storage, auth to anon, authenticated, service_role;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
grant all on all tables in schema public to anon, authenticated, service_role;
grant all on all tables in schema storage to anon, authenticated, service_role;
grant execute on all functions in schema public, auth, storage to anon, authenticated, service_role;

-- Fixtures: one admin, one ordinary user (the community creator).
insert into auth.users values ('00000000-0000-0000-0000-00000000000a'), ('00000000-0000-0000-0000-00000000000b');
insert into public.profiles (id, name, email, role) values
  ('00000000-0000-0000-0000-00000000000a', 'Admin', 'admin@example.invalid', 'admin'),
  ('00000000-0000-0000-0000-00000000000b', 'User', 'user@example.invalid', 'user');
