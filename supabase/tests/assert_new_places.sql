\set ON_ERROR_STOP 1
select t.ok((select count(*) from public.places where id in ('sigiriya', 'nine-arch-bridge')) = 2, 'two new destinations added');
select t.ok((select bool_and(rating = 0 and review_count = 0 and not trending and category = 'nature'
                             and added_by is null)
             from public.places where id in ('sigiriya', 'nine-arch-bridge')), 'new places start unrated, not trending');
select t.ok((select count(*) from public.place_images where place_id in ('sigiriya', 'nine-arch-bridge')) = 2,
            'new places have their licensed hero rows');
select t.ok((select latitude between 7.9 and 8.0 and longitude between 80.7 and 80.8 from public.places where id = 'sigiriya'),
            'Sigiriya coordinates in place');
select t.ok((select latitude between 6.85 and 6.9 and longitude between 81.0 and 81.1 from public.places where id = 'nine-arch-bridge'),
            'Nine Arch Bridge coordinates in place');
