\set ON_ERROR_STOP 1
select t.ok(not exists (select 1 from public.places p join t.seed_snapshot s using (id)
                        where p.image_url <> s.image_url and p.id <> 'mirissa-beach'),
            'rollback restores every previous image_url');
select t.ok((select image_url from public.places where id = 'mirissa-beach') = 'https://changed.example/mirissa.jpg',
            'rollback leaves the place it never changed alone');
select t.ok((select count(*) from public.place_images) = 0, 'rollback removes the hero rows');
select t.ok((select count(*) from public.place_image_history where reason like 'rolled back:%') = 19,
            'rollback is recorded in history, once per place');
