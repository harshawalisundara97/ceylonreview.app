-- After the data migration. The run tampers with mirissa-beach first, so its
-- guard must skip it.
\set ON_ERROR_STOP 1
select t.ok((select count(*) from public.place_images) = 14, 'hero rows for 15 replace/rehost places minus the changed one');
select t.ok((select count(*) from public.places p join public.place_images i on i.place_id = p.id
             where p.image_url = 'https://jrepeqykdgsckrlvujnt.supabase.co/storage/v1/object/public/place-images/'
                                 || i.storage_prefix || '/w1280.webp') = 14,
            'places.image_url points at each hero''s w1280 WebP in place-images');
select t.ok((select count(*) from public.places where image_url = '' and id in
             ('beach-wadiya', 'ministry-of-crab', 'nuga-gama', 'tri-hotel', 'odel')) = 5,
            'the 5 misleading venue images are removed (placeholder)');
select t.ok((select count(*) from public.place_image_history) = 19, 'one history row per changed place (14 + 5)');
select t.ok(not exists (select 1 from public.place_image_history h join t.seed_snapshot s on s.id = h.place_id
                        where h.previous_image_url <> s.image_url), 'history keeps every previous URL exactly');
select t.ok((select image_url from public.places where id = 'mirissa-beach') = 'https://changed.example/mirissa.jpg',
            'guard: a place changed since the audit is left alone');
select t.ok(not exists (select 1 from public.place_image_history where place_id = 'mirissa-beach')
            and not exists (select 1 from public.place_images where place_id = 'mirissa-beach'),
            'guard: no history or hero row for the changed place');
select t.ok((select image_url from public.places where id = 'a00992e2-a8b3-4975-95ba-82e3389993fb')
            = (select image_url from t.seed_snapshot where id = 'a00992e2-a8b3-4975-95ba-82e3389993fb'),
            'hotel sudu araliya keeps its own community image');
select t.ok(exists (select 1 from public.place_image_history
                    where place_id = '25c66d97-f897-4a42-9f2e-4e2b679948ec'
                      and previous_image_url like '%/place-photos/%'
                      and reason like '%original community upload kept in history%'),
            'Ella Rock Lookout: original community upload recorded in history');
select t.ok((select added_by from public.places where id = '25c66d97-f897-4a42-9f2e-4e2b679948ec')
            = '00000000-0000-0000-0000-00000000000b', 'Ella Rock Lookout: creator and record untouched');
select t.ok(not exists (select 1 from public.place_images where author = '' or licence = '' or source_url = ''
                        or attribution_text = '' or alt_text = ''), 'every hero has author, licence, source, attribution, alt text');
select t.ok((select count(*) from public.places) = 21, 'no place added or removed');
