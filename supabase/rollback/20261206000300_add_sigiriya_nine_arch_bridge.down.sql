-- Rollback for 20261206000300_add_sigiriya_nine_arch_bridge.sql.
-- Removes the two new places (and, by cascade, their image rows) only if
-- nobody has reviewed or saved them yet; otherwise it stops and changes nothing.
begin;

do $$
begin
  if exists (select 1 from public.reviews where place_id in ('sigiriya', 'nine-arch-bridge'))
     or exists (select 1 from public.favorites where place_id in ('sigiriya', 'nine-arch-bridge')) then
    raise exception 'new places already have reviews or favourites; not removing them';
  end if;
end $$;

delete from public.places where id in ('sigiriya', 'nine-arch-bridge');

commit;
