-- Row-level security for the new tables and bucket, as anon, an ordinary
-- signed-in user, and an admin. Writes that succeed are rolled back.
\set ON_ERROR_STOP 1
\set img 'insert into public.place_images (place_id, role, sort, storage_prefix, original_path, original_content_type, original_sha1, width, height, variant_widths, alt_text, author, licence, source_url, attribution_text) values (''mirissa-beach'', ''hero'', 0, ''p'', ''p/o.jpg'', ''image/jpeg'', repeat(''a'', 40), 1, 1, ''{720}'', ''a'', ''a'', ''CC0'', ''s'', ''a'')'
\set obj 'insert into storage.objects (bucket_id, name) values (''place-images'', ''places/x/y/w720.webp'')'
\set hist 'insert into public.place_image_history (place_id, previous_image_url, new_image_url, reason) values (''odel'', ''a'', ''b'', ''c'')'

select t.ok((select public from storage.buckets where id = 'place-images'), 'bucket place-images is public (read by URL)');
insert into storage.objects (bucket_id, name) values ('place-images', 'places/seeded/abc/w720.webp');

set role anon;
select t.ok((select count(*) from public.place_images) > 0, 'anon can read place_images (credits)');
select t.ok((select count(*) from public.place_image_history) = 0, 'anon cannot read image history');
select t.denied(:'img', 'anon cannot insert place_images');
select t.affects('update public.place_images set alt_text = ''x''', 0, 'anon cannot update place_images');
select t.affects('delete from public.place_images', 0, 'anon cannot delete place_images');
select t.denied(:'obj', 'anon cannot upload into place-images');
select t.ok((select count(*) from storage.objects where bucket_id = 'place-images') = 0, 'anon cannot list place-images');
select t.denied(:'hist', 'anon cannot write image history');
reset role;

set role authenticated;
set request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000b';
select t.ok((select count(*) from public.place_images) > 0, 'user can read place_images');
select t.ok((select count(*) from public.place_image_history) = 0, 'user cannot read image history');
select t.denied(:'img', 'user cannot insert place_images');
select t.affects('update public.place_images set alt_text = ''x''', 0, 'user cannot update place_images');
select t.affects('delete from public.place_images', 0, 'user cannot delete place_images');
select t.denied(:'obj', 'user cannot upload into place-images');
select t.ok((select count(*) from storage.objects where bucket_id = 'place-images') = 0, 'user cannot list place-images');
select t.affects('update storage.objects set name = name || ''x'' where bucket_id = ''place-images''', 0, 'user cannot overwrite place-images objects');
select t.affects('delete from storage.objects where bucket_id = ''place-images''', 0, 'user cannot delete place-images objects');
select t.denied(:'hist', 'user cannot write image history');
begin;
select t.affects('insert into storage.objects (bucket_id, name) values (''place-photos'', ''00000000-0000-0000-0000-00000000000b/r.jpg'')',
                 1, 'user uploads to place-photos (own folder) still work');
rollback;

set request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000a';
select t.ok((select count(*) from public.place_image_history) > 0, 'admin can read image history');
select t.ok((select count(*) from storage.objects where bucket_id = 'place-images') = 1, 'admin can list place-images');
select t.denied(:'hist', 'admin cannot write image history either (migrations only)');
begin;
select t.affects(:'obj', 1, 'admin can upload into place-images');
select t.affects('update public.place_images set alt_text = alt_text', 16, 'admin can update place_images');
select t.affects('delete from public.place_images where place_id = ''sigiriya''', 1, 'admin can delete place_images');
select t.affects('delete from storage.objects where bucket_id = ''place-images''', 2, 'admin can delete place-images objects');
rollback;
reset role;
reset request.jwt.claim.sub;
delete from storage.objects where bucket_id = 'place-images';
