-- Rollback for 20261206000200_place_images_data.sql.
-- Restores each place's previous image_url (only where the place still shows
-- the URL this migration set) and removes the curated hero rows of the
-- existing places. History rows are kept as an audit trail, and one
-- 'rolled back: …' row is added per place actually restored, so running this
-- twice changes nothing the second time.
begin;

with last_change as (
  select distinct on (place_id) place_id, previous_image_url, new_image_url, reason
  from public.place_image_history
  order by place_id, changed_at desc, id desc
),
restored as (
  update public.places p
  set image_url = lc.previous_image_url
  from last_change lc
  where p.id = lc.place_id
    and lc.reason not like 'rolled back:%'
    and p.image_url = lc.new_image_url
    and p.id not in ('sigiriya', 'nine-arch-bridge')
  returning p.id, lc.previous_image_url, lc.new_image_url, lc.reason
)
insert into public.place_image_history (place_id, previous_image_url, new_image_url, reason)
select id, new_image_url, previous_image_url, 'rolled back: ' || reason from restored;

delete from public.place_images
where role = 'hero' and place_id not in ('sigiriya', 'nine-arch-bridge');

commit;
