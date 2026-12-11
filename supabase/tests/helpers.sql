-- Test helpers (schema t, test database only). Each check prints "ok - …" or
-- raises "FAIL: …", which stops the run.
create schema t;
create table t.seed_snapshot as select id, image_url from public.places;

create function t.ok(cond boolean, msg text) returns void language plpgsql as $$
begin
  if coalesce(cond, false) then raise notice 'ok - %', msg;
  else raise exception 'FAIL: %', msg; end if;
end $$;

-- Runs a statement with the caller's role and expects a privilege/RLS error.
create function t.denied(stmt text, msg text) returns void language plpgsql as $$
begin
  execute stmt;
  raise exception 'FAIL: % (statement was allowed)', msg;
exception when insufficient_privilege then
  raise notice 'ok - %', msg;
end $$;

-- Runs a statement with the caller's role and checks how many rows it touched.
create function t.affects(stmt text, expected int, msg text) returns void language plpgsql as $$
declare n int;
begin
  execute stmt;
  get diagnostics n = row_count;
  perform t.ok(n = expected, format('%s (%s rows, expected %s)', msg, n, expected));
end $$;

grant usage on schema t to anon, authenticated;
grant execute on all functions in schema t to anon, authenticated;
