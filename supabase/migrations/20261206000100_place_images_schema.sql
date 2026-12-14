-- Curated place photography: storage bucket, image records and change history.
--
-- * Bucket `place-images`: public read (served from /storage/v1/object/public),
--   writes only for admins (`public.is_admin()`); the service role bypasses RLS
--   and is used only by tools/place_images/pipeline.py from an operator's
--   environment. User uploads stay in `place-photos` and are not affected.
-- * `place_images`: one row per curated photo with licence, author, source and
--   attribution, the original's checksum, WebP variant widths and a focal point.
--   `places.image_url` keeps pointing at a display variant, so app versions that
--   predate this table keep working.
-- * `place_image_history`: every change to `places.image_url` made by the
--   photo migrations, so nothing (including community uploads) is lost.
-- Depends on: public.is_admin() (2026-07-22 moderation), public.places.

begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('place-images', 'place-images', true, 52428800,
        array['image/webp', 'image/jpeg', 'image/png'])
on conflict (id) do nothing;

-- No select policy for anon/authenticated: public objects are served by URL,
-- and listing the bucket is reserved for admins.
create policy "Admins can list place images"
  on storage.objects for select to authenticated
  using (bucket_id = 'place-images' and public.is_admin());

create policy "Admins can upload place images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'place-images' and public.is_admin());

create policy "Admins can update place images"
  on storage.objects for update to authenticated
  using (bucket_id = 'place-images' and public.is_admin())
  with check (bucket_id = 'place-images' and public.is_admin());

create policy "Admins can delete place images"
  on storage.objects for delete to authenticated
  using (bucket_id = 'place-images' and public.is_admin());

create table public.place_images (
  id uuid primary key default gen_random_uuid(),
  place_id text not null references public.places on delete cascade,
  role text not null check (role in ('hero', 'gallery')),
  sort int not null default 0,
  storage_prefix text not null,               -- places/<place_id>/<sha1[:10]>
  original_path text not null,                -- byte-for-byte original
  original_content_type text not null,
  original_sha1 text not null check (original_sha1 ~ '^[0-9a-f]{40}$'),
  width int not null check (width > 0),
  height int not null check (height > 0),
  variant_widths int[] not null check (cardinality(variant_widths) > 0),
  focal_x real not null default 0.5 check (focal_x between 0 and 1),
  focal_y real not null default 0.5 check (focal_y between 0 and 1),
  alt_text text not null,
  author text not null,
  licence text not null,
  licence_url text,
  source_url text not null,
  attribution_text text not null,
  permission_ref text,                        -- for venue-supplied photos
  created_at timestamptz not null default now(),
  unique (place_id, role, sort)
);
create unique index place_images_one_hero on public.place_images (place_id) where role = 'hero';

alter table public.place_images enable row level security;

create policy "Place images are publicly readable"
  on public.place_images for select to anon, authenticated
  using (true);

create policy "Admins can add place images"
  on public.place_images for insert to authenticated
  with check (public.is_admin());

create policy "Admins can update place images"
  on public.place_images for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Admins can delete place images"
  on public.place_images for delete to authenticated
  using (public.is_admin());

create table public.place_image_history (
  id bigint generated always as identity primary key,
  place_id text not null references public.places on delete cascade,
  previous_image_url text not null,
  new_image_url text not null,
  reason text not null,
  changed_at timestamptz not null default now()
);
create index on public.place_image_history (place_id, changed_at desc);

alter table public.place_image_history enable row level security;

-- Read-only for admins; rows are written only by migrations.
create policy "Admins can read image history"
  on public.place_image_history for select to authenticated
  using (public.is_admin());

commit;
