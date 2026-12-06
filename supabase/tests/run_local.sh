#!/usr/bin/env bash
# Tests the place-photo migrations and their rollbacks on a throwaway local
# PostgreSQL (no production access, no credentials). Needs PostgreSQL 15+
# server binaries (initdb, pg_ctl) and python3.
#   supabase/tests/run_local.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
pgbin="${PGBIN:-$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1)}"
work="$(mktemp -d)"
chmod 755 "$work"
as_pg=()
if [ "$(id -u)" = 0 ]; then as_pg=(runuser -u postgres --); chown postgres "$work"; fi
cleanup() { "${as_pg[@]}" "$pgbin/pg_ctl" -D "$work/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

"${as_pg[@]}" "$pgbin/initdb" -D "$work/db" -U postgres -A trust >/dev/null
"${as_pg[@]}" "$pgbin/pg_ctl" -D "$work/db" -o "-k $work -c listen_addresses=''" -l "$work/log" -w start >/dev/null
export PGHOST="$work" PGUSER=postgres PGDATABASE=postgres
psql_() { psql -X -q -v ON_ERROR_STOP=1 "$@"; }
check() { psql_ -o /dev/null "$@" 2>&1 | sed 's/^.*NOTICE:  //'; }
step() { printf '\n== %s\n' "$1"; }
expect_fail() { # file, description
  if psql_ -f "$1" >/dev/null 2>"$work/err"; then echo "FAIL: $2 (it ran)"; exit 1; fi
  echo "ok - $2: $(grep -o 'ERROR: .*' "$work/err" | head -1)"
}

python3 "$here/make_fixtures.py" "$work"
python3 "$repo/tools/place_images/pipeline.py" sql --manifest "$work/test_manifest.json" \
  --selection "$repo/tools/place_images/selection.json" --out-dir "$work" 2>/dev/null
mig="$repo/supabase/migrations"; rb="$repo/supabase/rollback"

step "stub Supabase schema + seed of the 21 audited places"
psql_ -f "$here/stub_supabase.sql" -f "$work/seed_places.sql" -f "$here/helpers.sql"

step "schema migration (twice must fail loudly, not half-apply)"
psql_ -f "$mig/20261206000100_place_images_schema.sql"
expect_fail "$mig/20261206000100_place_images_schema.sql" "re-applying the schema migration is refused"

step "data migration (mirissa-beach changed since the audit)"
psql_ -c "update public.places set image_url = 'https://changed.example/mirissa.jpg' where id = 'mirissa-beach'"
psql_ -f "$work/20261206000200_place_images_data.sql"
check -f "$here/assert_after_data.sql"

step "data migration again (idempotent)"
before="$(psql_ -At -c "select md5(string_agg(id || image_url, ',' order by id)) || (select count(*) from public.place_images) || (select count(*) from public.place_image_history) from public.places")"
psql_ -f "$work/20261206000200_place_images_data.sql"
after="$(psql_ -At -c "select md5(string_agg(id || image_url, ',' order by id)) || (select count(*) from public.place_images) || (select count(*) from public.place_image_history) from public.places")"
[ "$before" = "$after" ] && echo "ok - second run changes nothing" || { echo "FAIL: second run changed data"; exit 1; }

step "new destinations (separate data change)"
psql_ -f "$work/20261206000300_add_sigiriya_nine_arch_bridge.sql"
psql_ -f "$work/20261206000300_add_sigiriya_nine_arch_bridge.sql"
check -f "$here/assert_new_places.sql"

step "security: anon / user / admin"
check -f "$here/assert_security.sql"

step "rollbacks"
psql_ -c "insert into public.favorites values ('00000000-0000-0000-0000-00000000000b', 'sigiriya')"
expect_fail "$rb/20261206000300_add_sigiriya_nine_arch_bridge.down.sql" "new-places rollback refuses while a user has saved one"
psql_ -c "delete from public.favorites"
psql_ -f "$rb/20261206000300_add_sigiriya_nine_arch_bridge.down.sql"
check -c "select t.ok(not exists (select 1 from public.places where id in ('sigiriya','nine-arch-bridge')) and not exists (select 1 from public.place_images where place_id in ('sigiriya','nine-arch-bridge')), 'new places and their image rows removed')"
psql_ -f "$rb/20261206000200_place_images_data.down.sql"
psql_ -f "$rb/20261206000200_place_images_data.down.sql"
check -f "$here/assert_after_rollback.sql"
psql_ -c "insert into storage.objects (bucket_id, name) values ('place-images', 'places/x/y/w720.webp')"
expect_fail "$rb/20261206000100_place_images_schema.down.sql" "schema rollback refuses while the bucket has objects"
psql_ -c "delete from storage.objects where bucket_id = 'place-images'"
psql_ -f "$rb/20261206000100_place_images_schema.down.sql"
check -c "select t.ok(to_regclass('public.place_images') is null and to_regclass('public.place_image_history') is null and not exists (select 1 from storage.buckets where id = 'place-images') and (select count(*) from pg_policies where tablename = 'objects') = 2, 'schema rollback removes tables, bucket and policies; place-photos policies remain')"

step "re-apply everything after rollback"
psql_ -f "$mig/20261206000100_place_images_schema.sql" -f "$work/20261206000200_place_images_data.sql" -f "$work/20261206000300_add_sigiriya_nine_arch_bridge.sql"
check -c "select t.ok((select count(*) from public.place_images) = 16, 'migrations re-apply cleanly after a full rollback')"

printf '\nall migration tests passed\n'
