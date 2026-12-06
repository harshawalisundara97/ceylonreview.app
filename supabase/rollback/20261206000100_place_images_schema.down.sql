-- Rollback for 20261206000100_place_images_schema.sql.
-- Run the data rollbacks first. Refuses to run while the bucket still has
-- objects (delete them through the Storage API first; SQL must not delete
-- storage objects directly).
begin;

do $$
begin
  if exists (select 1 from storage.objects where bucket_id = 'place-images') then
    raise exception 'place-images still has objects; empty it via the Storage API first';
  end if;
end $$;

drop table if exists public.place_image_history;
drop table if exists public.place_images;

drop policy if exists "Admins can list place images" on storage.objects;
drop policy if exists "Admins can upload place images" on storage.objects;
drop policy if exists "Admins can update place images" on storage.objects;
drop policy if exists "Admins can delete place images" on storage.objects;

delete from storage.buckets where id = 'place-images';

commit;
