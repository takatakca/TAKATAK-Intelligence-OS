#!/usr/bin/env bash
# Re-verify docs/sql/p1a_unblock_readonly_audit.sql on a THROWAWAY local PostgreSQL.
# Never point this at production. Needs PostgreSQL 16+ binaries (initdb, pg_ctl, psql) and python3.
#
# Usage: tools/p1a_audit/run_local_test.sh /path/to/takatak-v1/prisma/migrations/20261007190000_customer_intelligence_foundation/migration.sql
#
# 1. Builds a local database from the migration file (plus stand-ins for clients, business_brands,
#    private.has_client_access and the authenticated role) and regenerates expected/*.json from it.
# 2. Regenerates the audit SQL and checks it is one read-only SELECT.
# 3. Runs it on three local databases and checks the verdicts:
#    A objects as the migration creates them -> MATCH
#    B no objects                            -> ABSENT
#    C five deliberate differences           -> DIVERGENT with exactly those five rows
set -euo pipefail
MIGRATION=${1:?path to 20261007190000 migration.sql}
HERE=$(cd "$(dirname "$0")" && pwd)
SQL="$HERE/../../docs/sql/p1a_unblock_readonly_audit.sql"
BIN=$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1 || true)
export PATH="${BIN:+$BIN:}$PATH"
WORK=$(mktemp -d /tmp/p1a-audit-XXXXXX); chmod 777 "$WORK"
PORT=54399
RUNAS=""; [ "$(id -u)" = "0" ] && RUNAS="su -s /bin/bash postgres -c"
start() { if [ -n "$RUNAS" ]; then $RUNAS "PATH=$PATH; initdb -D $WORK/data -U postgres -A trust >/dev/null && pg_ctl -D $WORK/data -o \"-p $PORT -k $WORK -c listen_addresses=''\" -l $WORK/log.txt start >/dev/null";
          else initdb -D "$WORK/data" -U postgres -A trust >/dev/null && pg_ctl -D "$WORK/data" -o "-p $PORT -k $WORK -c listen_addresses=''" -l "$WORK/log.txt" start >/dev/null; fi; sleep 2; }
stop() { if [ -n "$RUNAS" ]; then $RUNAS "PATH=$PATH; pg_ctl -D $WORK/data stop -m fast >/dev/null" || true; else pg_ctl -D "$WORK/data" stop -m fast >/dev/null || true; fi; }
trap stop EXIT
start
P="psql -h $WORK -p $PORT -U postgres -v ON_ERROR_STOP=1 -q"
T="('customer_profiles','customer_reservations','customer_source_evidence','customer_interactions','customer_import_batches')"

# A: model database built from the migration itself, with an unfinished ledger row like production
$P -c "create database model"; $P -d model -f "$HERE/scaffold.sql"; $P -d model -f "$MIGRATION" 2>/dev/null
$P -d model -c "insert into _prisma_migrations(id,checksum,migration_name,started_at) values ('t','t','20261007190000_customer_intelligence_foundation',now())"
Q="$P -d model -At -c"
$Q "select json_agg(json_build_object('t',table_name,'c',column_name,'dt',data_type,'n',is_nullable,'d',column_default) order by table_name, ordinal_position) from information_schema.columns where table_schema='public' and table_name in $T" > "$HERE/expected/cols.json"
$Q "select json_agg(json_build_object('t',tablename,'i',indexname,'def',indexdef) order by tablename, indexname) from pg_indexes where schemaname='public' and tablename in $T" > "$HERE/expected/idx.json"
$Q "select json_agg(json_build_object('t',conrelid::regclass::text,'c',conname,'k',contype,'def',pg_get_constraintdef(oid)) order by conrelid::regclass::text, conname) from pg_constraint where conrelid::regclass::text in $T" > "$HERE/expected/con.json"
$Q "select json_agg(json_build_object('t',tablename,'p',policyname,'cmd',cmd,'roles',array_to_string(roles,','),'qual',qual) order by tablename) from pg_policies where schemaname='public' and tablename in $T" > "$HERE/expected/pol.json"
python3 "$HERE/gen_audit.py" >/dev/null

# read-only lint: exactly one statement, no write keyword outside comments and string literals
python3 - "$SQL" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
body = re.sub(r"'(?:[^']|'')*'", "''", re.sub(r"--[^\n]*", "", s))
assert body.count(';') == 1, 'more than one statement'
bad = [w for w in ['insert','update','delete','alter','drop','create','truncate','grant','revoke','copy','call','set','begin','commit','do'] if re.search(r'\b'+w+r'\b', body, re.I)]
assert not bad, f'write keywords found: {bad}'
print('lint: one read-only SELECT')
PY

# B: no objects
$P -c "create database empty"; $P -d empty -f "$HERE/scaffold.sql"
# C: five deliberate differences
$P -c "create database diverged template model"
$P -d diverged -c 'drop index "customer_interactions_occurredAt_idx"' -c 'alter table customer_profiles alter column "metadata" type text' \
  -c 'alter table customer_reservations add column "legacyNote" text' -c 'alter table customer_import_batches disable row level security' \
  -c 'drop policy "customer_interactions_select_by_workspace" on customer_interactions'

verdict() { $P -d "$1" -At -F '|' -f "$SQL" | head -1 | cut -d'|' -f2; }
A=$(verdict model); B=$(verdict empty); C=$(verdict diverged)
echo "A: $A"; echo "B: $B"; echo "C: $C"
[[ $A == MATCH:* ]] || { echo "FAIL A"; exit 1; }
[[ $B == ABSENT:* ]] || { echo "FAIL B"; exit 1; }
[[ $C == "DIVERGENT: 5 difference(s), 5/5 tables present" ]] || { echo "FAIL C"; exit 1; }
DIFFS=$($P -d diverged -At -F '|' -f "$SQL" | awk -F'|' '$1!="VERDICT" && $1!="ledger" && $1!="rows (estimate)"' | sort)
echo "$DIFFS"
[ "$(echo "$DIFFS" | wc -l)" = "5" ] || { echo "FAIL C rows"; exit 1; }
echo "ALL LOCAL CHECKS PASSED"
