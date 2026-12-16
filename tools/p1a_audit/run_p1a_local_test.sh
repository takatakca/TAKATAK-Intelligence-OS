#!/usr/bin/env bash
# Re-verify docs/sql/p1a_preflight_readonly.sql and docs/sql/p1a_postapply_verify_readonly.sql
# on a THROWAWAY local PostgreSQL. Never point this at production. Needs PostgreSQL 16+ and python3.
#
# Usage: tools/p1a_audit/run_p1a_local_test.sh /path/to/takatak-v1/prisma/migrations/20261206190000_growth_experiments_p1/migration.sql
#
# 1. Builds a local database (scaffold_p1a.sql + the P1a migration) and records the P1a objects in expected_p1a/.
# 2. Regenerates both checks and lints them as one read-only SELECT each.
# 3. Pre-flight: on a settled ledger only the repository-side blocker remains (13 restored folders at d8df45db);
#    one more blocker each when the 20261007190000 row is unfinished, when a
#    P1a object already exists, when analytics_sites is missing, or when an unapproved migration is pending.
#    With the production state described in takatak-v1 PR #575 (20261007190000 unfinished, workspace_files
#    applied but absent from main): 4 blockers; once the row is settled (2026-12-13 resolver run): 2.
# 3b. Variant for after PR #594 (expected_p1a/lists_after_pr594.json, restored-files gate): READY on a settled
#    ledger with 14 checksum MATCH rows, and on the production state of 2026-12-16; one blocker each for a checksum
#    mismatch, a duplicate finished row, an applied migration absent from the repository; two when a restored row is
#    missing or 20261007190000 is unfinished.
# 4. Post-apply: VERIFIED after the migration; PROBLEMS after a grant to authenticated, row level security
#    turned off, a dropped index, or an added policy.
set -euo pipefail
MIGRATION=${1:?path to 20261206190000 migration.sql}
HERE=$(cd "$(dirname "$0")" && pwd)
DOCS="$HERE/../../docs/sql"
BIN=$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1 || true)
export PATH="${BIN:+$BIN:}$PATH"
WORK=$(mktemp -d /tmp/p1a-checks-XXXXXX); chmod 777 "$WORK"; PORT=54398
RUNAS=""; [ "$(id -u)" = "0" ] && RUNAS="su -s /bin/bash postgres -c"
pgctl() { if [ -n "$RUNAS" ]; then $RUNAS "PATH=$PATH; $*"; else bash -c "$*"; fi; }
pgctl "initdb -D $WORK/data -U postgres -A trust >/dev/null && pg_ctl -D $WORK/data -o \"-p $PORT -k $WORK -c listen_addresses=''\" -l $WORK/log.txt start >/dev/null"
trap 'pgctl "pg_ctl -D $WORK/data stop -m fast >/dev/null" || true' EXIT
sleep 2
P="psql -h $WORK -p $PORT -U postgres -v ON_ERROR_STOP=1 -q"
T="('growth_experiments','growth_experiment_variants','growth_experiment_approvals','growth_experiment_assignments','growth_experiment_events','growth_experiment_audits')"

# Ledger and Supabase history for a production that is ready for P1a (everything applied except approved migrations).
python3 - "$HERE/expected_p1a/lists.json" > "$WORK/ready_ledger.sql" <<'PY'
import json, sys, re
L = json.load(open(sys.argv[1]))
rows = [n for n in L["repo"] if n not in L["approved"] and n not in L["prod_only"]] + L["prod_only"]
sha = L.get("prod_only_repo_sha256", {})
for i, n in enumerate(rows):
    print(f"insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) values ('r{i}','{sha.get(n, 'x')}','{n}',now(),1);")
for n in L["reconcile"] + ["00000000000000_rentauto_vehicle_authority_service_role_fix"]:
    slug = re.sub(r'^\d+_', '', n)
    print(f"insert into supabase_migrations.schema_migrations(version,name,statements) values ('{n[:14]}{len(slug)}','{slug}','{{}}');")
PY

newdb() { $P -c "create database $1"; $P -d "$1" -f "$HERE/scaffold_p1a.sql"; $P -d "$1" -f "$WORK/ready_ledger.sql"; }

# 1. Local database after P1a, and the objects it creates
newdb after
$P -d after -f "$MIGRATION"
$P -d after -c "insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) values ('p1a','x','20261206190000_growth_experiments_p1',now(),1)"
Q="$P -d after -At -c"
$Q "select json_agg(json_build_object('t',table_name,'c',column_name,'dt',data_type,'n',is_nullable,'d',column_default) order by table_name, ordinal_position) from information_schema.columns where table_schema='public' and table_name in $T" > "$HERE/expected_p1a/cols.json"
$Q "select json_agg(json_build_object('t',tablename,'i',indexname,'def',indexdef) order by tablename, indexname) from pg_indexes where schemaname='public' and (tablename in $T or indexname='analytics_sites_id_clientId_key')" > "$HERE/expected_p1a/idx.json"
$Q "select json_agg(json_build_object('t',r.relname,'c',c.conname,'def',pg_get_constraintdef(c.oid)) order by r.relname, c.conname) from pg_constraint c join pg_class r on r.oid=c.conrelid where r.relnamespace='public'::regnamespace and r.relname in $T" > "$HERE/expected_p1a/con.json"
$Q "select json_agg(json_build_object('n',t.typname,'labels',(select string_agg(enumlabel, ',' order by enumsortorder) from pg_enum e where e.enumtypid=t.oid)) order by t.typname) from pg_type t where t.typnamespace='public'::regnamespace and t.typname like 'GrowthExperiment%' and t.typtype='e'" > "$HERE/expected_p1a/types.json"
$Q "select json_agg(json_build_object('sig', 'public.' || quote_ident(p.proname) || '()') order by p.proname) from pg_proc p where p.pronamespace='public'::regnamespace and p.proname like 'growth_experiment_%_guard'" > "$HERE/expected_p1a/funcs.json"
$Q "select json_agg(json_build_object('t',c.relname,'g',t.tgname,'def',pg_get_triggerdef(t.oid)) order by t.tgname) from pg_trigger t join pg_class c on c.oid=t.tgrelid where not t.tgisinternal and c.relname in $T" > "$HERE/expected_p1a/trigs.json"
python3 "$HERE/gen_p1a_checks.py" >/dev/null
V594="$HERE/expected_p1a/lists_after_pr594.json"; VAR="$DOCS/p1a_preflight_readonly_after_pr594.sql"
[ -f "$V594" ] && python3 "$HERE/gen_p1a_checks.py" lists_after_pr594 p1a_preflight_readonly_after_pr594.sql >/dev/null

# 2. Lint: exactly one statement, no write keyword outside comments and string literals
for f in "$DOCS/p1a_preflight_readonly.sql" "$DOCS/p1a_postapply_verify_readonly.sql" $([ -f "$V594" ] && echo "$VAR"); do
python3 - "$f" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
body = re.sub(r"'(?:[^']|'')*'", "''", re.sub(r"--[^\n]*", "", s))
assert body.count(';') == 1, 'more than one statement'
bad = [w for w in ['insert','update','delete','alter','drop','create','truncate','grant','revoke','copy','call','set','begin','commit','do','execute'] if re.search(r'\b'+w+r'\b', body, re.I)]
assert not bad, f'write keywords found: {bad}'
print('lint ok:', sys.argv[1].split('/')[-1])
PY
done

verdict() { $P -d "$1" -At -F '|' -f "$2" | head -1 | cut -d'|' -f2; }
rows() { $P -d "$1" -At -F '|' -f "$2" | awk -F'|' -v k="$3" '$1==k' | wc -l; }
fails=0
expect() { local got="$1" want="$2" label="$3"; if [[ $got == $want* ]]; then echo "PASS $label: $got"; else echo "FAIL $label: $got (want $want)"; fails=$((fails+1)); fi; }
PRE="$DOCS/p1a_preflight_readonly.sql"; POST="$DOCS/p1a_postapply_verify_readonly.sql"

# 3. Pre-flight
newdb ready
expect "$(verdict ready "$PRE")" "NOT READY: 1 blocker(s)" "pre-flight, settled ledger (repository-side guard only)"
R=$($P -d ready -At -F '|' -f "$PRE" | awk -F'|' '$1=="repository"' | wc -l); C=$($P -d ready -At -F '|' -f "$PRE" | grep -c '^checksum|.*|MATCH' || true)
[ "$R" = 1 ] && [ "$C" = 13 ] && echo "PASS pre-flight, repository row + 13 checksum MATCH rows" || { echo "FAIL repository/checksum rows ($R/$C)"; fails=$((fails+1)); }
newdb blocked
$P -d blocked -c "delete from public._prisma_migrations where migration_name='20261007190000_customer_intelligence_foundation'" \
  -c "insert into public._prisma_migrations(id,checksum,migration_name) values ('stuck','x','20261007190000_customer_intelligence_foundation')"
expect "$(verdict blocked "$PRE")" "NOT READY: 3 blocker(s)" "pre-flight, unfinished 20261007190000 row"
newdb collision
$P -d collision -c "create table public.growth_experiments (id uuid)"
expect "$(verdict collision "$PRE")" "NOT READY: 2 blocker(s)" "pre-flight, a P1a table already exists"
newdb nodep
$P -d nodep -c "drop table public.analytics_sites" \
  -c "insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) values ('s','x','20261009020000_growth_analytics_and_conversations',now(),1)"
expect "$(verdict nodep "$PRE")" "NOT READY: 3 blocker(s)" "pre-flight, analytics_sites missing although its migration is recorded"
newdb nodep_pending
$P -d nodep_pending -c "drop table public.analytics_sites"
expect "$(verdict nodep_pending "$PRE")" "NOT READY: 1 blocker(s)" "pre-flight, analytics_sites created earlier in the same run"
W=$($P -d nodep_pending -At -F '|' -f "$PRE" | grep -c '^dependency|.*|WARNING' || true)
[ "$W" = 2 ] && echo "PASS pre-flight, 2 dependency warnings" || { echo "FAIL dependency warnings ($W)"; fails=$((fails+1)); }
newdb pending
$P -d pending -c "delete from public._prisma_migrations where migration_name='20261127080000_member_brand_access'"
expect "$(verdict pending "$PRE")" "NOT READY: 2 blocker(s)" "pre-flight, unapproved migration pending"
newdb prod575
$P -d prod575 -c "delete from public._prisma_migrations where migration_name='20261007190000_customer_intelligence_foundation'" \
  -c "insert into public._prisma_migrations(id,checksum,migration_name) values ('stuck','x','20261007190000_customer_intelligence_foundation')" \
  -c "insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) values ('wf','2e2a92dc5b3fbefd480918ffe6e1c601143789e6b034e0978b83252f7523863d','20261201010000_workspace_files',now(),1)"
expect "$(verdict prod575 "$PRE")" "NOT READY: 4 blocker(s)" "pre-flight (main gate), production as described in takatak-v1 PR #575"
# Production keeps two earlier rolled-back attempts of 20261007190000 besides the unfinished one (#575, 05:06 UTC).
$P -d prod575 -c "insert into public._prisma_migrations(id,checksum,migration_name,started_at,rolled_back_at) values ('rb1','x','20261007190000_customer_intelligence_foundation','2026-10-07 19:00+00','2026-10-08 00:00+00'),('rb2','x','20261007190000_customer_intelligence_foundation','2026-11-20 00:00+00','2026-11-20 01:00+00')"
expect "$(verdict prod575 "$PRE")" "NOT READY: 4 blocker(s)" "pre-flight (main gate), same with two rolled-back attempts"
L3=$($P -d prod575 -At -F '|' -f "$PRE" | grep -c '^ledger|20261007190000_customer_intelligence_foundation|started' || true)
U1=$($P -d prod575 -At -F '|' -f "$PRE" | grep -c '^ledger|20261007190000_customer_intelligence_foundation|BLOCKER: unfinished' || true)
[ "$L3" = 3 ] && [ "$U1" = 1 ] && echo "PASS pre-flight, 3 ledger rows listed, 1 unfinished blocker" || { echo "FAIL ledger rows ($L3/$U1)"; fails=$((fails+1)); }
# 2026-12-13 04:55 UTC: the baseline resolver marked 20261007190000 applied (takatak-v1 run 49069017410).
$P -d prod575 -c "update public._prisma_migrations set finished_at=now(), applied_steps_count=1 where id='stuck'"
expect "$(verdict prod575 "$PRE")" "NOT READY: 2 blocker(s)" "pre-flight (main gate), production of 2026-12-16 (row settled, workspace_files applied)"

# 3b. Pre-flight variant for after takatak-v1 PR #594 (restored-files gate, successor of #575)
if [ -f "$V594" ]; then
python3 - "$V594" > "$WORK/ready_ledger_575.sql" <<'PY'
import json, sys, re
L = json.load(open(sys.argv[1]))
sha = L["restored_repo_sha256"]
for i, n in enumerate(n for n in L["repo"] if n not in L["approved"]):
    print(f"insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) values ('r{i}','{sha.get(n, 'x')}','{n}',now(),1);")
for n in L["reconcile"] + ["00000000000000_rentauto_vehicle_authority_service_role_fix"]:
    slug = re.sub(r'^\d+_', '', n)
    print(f"insert into supabase_migrations.schema_migrations(version,name,statements) values ('{n[:14]}{len(slug)}','{slug}','{{}}');")
PY
newdb575() { $P -c "create database $1"; $P -d "$1" -f "$HERE/scaffold_p1a.sql"; $P -d "$1" -f "$WORK/ready_ledger_575.sql"; }
newdb575 v_ready
expect "$(verdict v_ready "$VAR")" "READY" "after-#594 pre-flight, settled ledger"
C=$($P -d v_ready -At -F '|' -f "$VAR" | grep -c '^checksum|.*|MATCH' || true)
[ "$C" = 14 ] && echo "PASS after-#594 pre-flight, 14 checksum MATCH rows" || { echo "FAIL after-#575 checksum rows ($C)"; fails=$((fails+1)); }
newdb575 v_stuck
$P -d v_stuck -c "delete from public._prisma_migrations where migration_name='20261007190000_customer_intelligence_foundation'" \
  -c "insert into public._prisma_migrations(id,checksum,migration_name) values ('stuck','x','20261007190000_customer_intelligence_foundation')"
expect "$(verdict v_stuck "$VAR")" "NOT READY: 2 blocker(s)" "after-#594 pre-flight, 20261007190000 unfinished (state of 2026-12-12)"
newdb575 v_prod
$P -d v_prod -c "insert into public._prisma_migrations(id,checksum,migration_name,started_at,rolled_back_at) values ('rb1','x','20261007190000_customer_intelligence_foundation','2026-10-07 19:00+00','2026-10-08 00:00+00'),('rb2','x','20261007190000_customer_intelligence_foundation','2026-11-20 00:00+00','2026-11-20 01:00+00')"
expect "$(verdict v_prod "$VAR")" "READY" "after-#594 pre-flight, production of 2026-12-16 (row settled, two rolled-back attempts)"
newdb575 v_mismatch
$P -d v_mismatch -c "update public._prisma_migrations set checksum=repeat('0',64) where migration_name='20261201010000_workspace_files'"
expect "$(verdict v_mismatch "$VAR")" "NOT READY: 1 blocker(s)" "after-#594 pre-flight, restored checksum differs"
newdb575 v_dup
$P -d v_dup -c "insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) select 'dup',checksum,migration_name,now(),1 from public._prisma_migrations where migration_name='20260924010000_bluesky_oauth_encrypted_store'"
expect "$(verdict v_dup "$VAR")" "NOT READY: 1 blocker(s)" "after-#594 pre-flight, two finished rows for one restored file"
newdb575 v_missing
$P -d v_missing -c "delete from public._prisma_migrations where migration_name='20260924010000_bluesky_oauth_encrypted_store'"
expect "$(verdict v_missing "$VAR")" "NOT READY: 2 blocker(s)" "after-#594 pre-flight, restored row missing (also pending, unapproved)"
newdb575 v_unknown
$P -d v_unknown -c "insert into public._prisma_migrations(id,checksum,migration_name,finished_at,applied_steps_count) values ('u','x','20261211000000_not_in_repository',now(),1)"
expect "$(verdict v_unknown "$VAR")" "NOT READY: 1 blocker(s)" "after-#594 pre-flight, applied migration absent from the repository"
fi

# 4. Post-apply
expect "$(verdict after "$POST")" "VERIFIED" "post-apply, migration applied"
for case in grant rls index policy; do $P -c "create database post_$case template after"; done
$P -d post_grant -c "grant select on public.growth_experiments to authenticated"
$P -d post_rls -c "alter table public.growth_experiment_events disable row level security"
$P -d post_index -c 'drop index public."growth_experiment_events_reporting_idx"'
$P -d post_policy -c "create policy p on public.growth_experiments for select to authenticated using (true)"
for case in grant rls index policy; do expect "$(verdict post_$case "$POST")" "PROBLEMS: 1 difference(s)" "post-apply, $case"; done

[ $fails = 0 ] && echo "ALL P1a LOCAL CHECKS PASSED" || { echo "$fails FAILED"; exit 1; }
