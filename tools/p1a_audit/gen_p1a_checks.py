"""Generate the two READ-ONLY P1a checks:
  docs/sql/p1a_preflight_readonly.sql      (before apply: would the reconcile audit pass, and can P1a run?)
  docs/sql/p1a_postapply_verify_readonly.sql (after apply: runbook section 4, step 6)
Inputs (tools/p1a_audit/expected_p1a/):
  lists.json  - migration lists read from takatak-v1 scripts/reconcile-production-migrations.mjs and prisma/migrations
  lists_after_pr594.json - the same lists for main with takatak-v1 PR #594 merged (its gate replaces
                KNOWN_PRODUCTION_ONLY_MIGRATIONS with scripts/restored-production-migrations.mjs)
  Both files come from extract_lists.py.
Usage: gen_p1a_checks.py                      -> both checks from lists.json (main gate)
       gen_p1a_checks.py LISTS OUT.sql        -> pre-flight only, from expected_p1a/LISTS.json, into docs/sql/OUT.sql
                                                 (e.g. lists_after_pr594 p1a_preflight_readonly_after_pr594.sql)
  *.json      - P1a objects taken from a local database built from the P1a migration file (run_p1a_local_test.sh)
Signed: Taktak."""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
EXP = os.path.join(HERE, "expected_p1a")
OUT = os.path.join(HERE, "..", "..", "docs", "sql")


def load(name):
    return json.load(open(os.path.join(EXP, name + ".json")))


def q(v):
    return "NULL" if v is None else "'" + str(v).replace("'", "''") + "'"


def values(rows):
    return ",\n    ".join("(" + ", ".join(q(v) for v in r) + ")" for r in rows)


LISTS = sys.argv[1] if len(sys.argv) > 1 else "lists"
PRE_OUT = sys.argv[2] if len(sys.argv) > 2 else None
L = load(LISTS)
# "prod_only": main d8df45db, KNOWN_PRODUCTION_ONLY_MIGRATIONS exemption list.
# "restored": takatak-v1 PR #594 (successor of #575), each restored file needs exactly one finished Prisma row with the same SHA-256.
GATE = L.get("gate", "prod_only")
assert GATE in ("prod_only", "restored")
cols, idx, con, types, funcs, trigs = (load(n) for n in ("cols", "idx", "con", "types", "funcs", "trigs"))
tables = sorted({c["t"] for c in cols})
tlist = ", ".join(q(t) for t in tables)
target = L["target"]
p1a = "20261206190000_growth_experiments_p1"
blocking_row = "20261007190000_customer_intelligence_foundation"
sites_mig = "20261009020000_growth_analytics_and_conversations"  # creates analytics_sites
assert p1a in L["approved"] and all(a in L["repo"] for a in L["approved"])
if GATE == "restored":
    # PR #594 gate: verifyRestoredHistory() — one finished row per restored file, checksum = SHA-256 of the file.
    restored = sorted(L["restored"])
    sha = L["restored_repo_sha256"]
    assert not L["prod_only"] and all(n in L["repo"] and n in sha for n in restored)
else:
    # Repository-side guard (script lines 211-216): production-only names must NOT exist as folders in prisma/migrations.
    restored = sorted(set(L["prod_only"]) & set(L["repo"]))
    sha = L.get("prod_only_repo_sha256", {})

HEADER = """-- Source lists: takatak-v1 main {sha} (scripts/reconcile-production-migrations.mjs, prisma/migrations).
-- One SELECT statement. It reads the system catalog, public._prisma_migrations and
-- supabase_migrations.schema_migrations only. It writes nothing, reads no customer row, needs no secret.
-- Where: Supabase SQL editor of the production project (ref pcjfahhlozsseqqevimi).
-- Prepared 2026-12-12, regenerated 2026-12-16 by Taktak (TAKATAK-Intelligence-OS docs/P1A_UNBLOCK_CHECKLIST.md). First row = verdict.
""".format(sha=L["source_sha"])
if GATE == "restored":
    HEADER = HEADER.replace("-- Source lists: takatak-v1 main", "-- Source lists: takatak-v1", 1) + (
        "-- Source: " + L.get("source_ref", "takatak-v1 PR #594") + "\n"
        "-- Gate: scripts/restored-production-migrations.mjs (PR #594, successor of #575). Run this file only once\n"
        "-- PR #594 is merged; before that, use docs/sql/p1a_preflight_readonly.sql (KNOWN_PRODUCTION_ONLY_MIGRATIONS gate).\n")

PROD_ONLY_GUARDS = """  select 'repository', count(*)::text || ' production-only migration folder(s) present in prisma/migrations',
         'BLOCKER: the script stops at its "reappeared locally" guard (lines 211-216). Fix in a reviewed PR after the checksum rows below match: remove these names from KNOWN_PRODUCTION_ONLY_MIGRATIONS.'
  from restored where name is not null having count(*) > 0
  union all
  select 'ledger', p.name, 'BLOCKER: expected production-only history entry is missing'
  from prod_only p where p.name not in (select name from applied)
  union all
  select 'ledger', a.name, 'BLOCKER: applied in production but missing from the repository'
  from applied a where a.name not in (select name from repo) and a.name not in (select name from prod_only)
"""
RESTORED_GUARDS = """  select 'ledger', r.name,
         case when f.n <> 1
              then 'BLOCKER: restored file needs exactly one finished Prisma row (verifyRestoredHistory); found ' || f.n::text
              else 'BLOCKER: Prisma checksum differs from the SHA-256 of the restored repository file' end
  from restored r cross join lateral (
    select count(*) as n, min(m.checksum) as checksum from public._prisma_migrations m
    where m.migration_name = r.name and m.finished_at is not null and m.rolled_back_at is null) f
  where r.name is not null and (f.n <> 1 or f.checksum is distinct from r.repo_sha256)
  union all
  select 'ledger', a.name, 'BLOCKER: applied in production but missing from the repository'
  from applied a where a.name not in (select name from repo)
"""
REPO_GUARDS = RESTORED_GUARDS if GATE == "restored" else PROD_ONLY_GUARDS

pre = f"""-- TAKATAK V1 — P1a PRE-FLIGHT (READ-ONLY): would the production reconcile audit pass, and can
-- migration {p1a} run cleanly?
{HEADER}with
repo(name) as (values
    {values([(n,) for n in L["repo"]])}),
approved(name) as (values
    {values([(n,) for n in L["approved"]])}),
reconcile(name) as (values
    {values([(n,) for n in L["reconcile"]])}),
prod_only(name) as (values
    {values([(n,) for n in L["prod_only"]]) or "(NULL::text)"}),
restored(name, repo_sha256) as (values
    {values([(n, sha.get(n)) for n in restored]) if restored else "(NULL::text, NULL::text)"}),
p1a_tables(name) as (values
    {values([(t,) for t in tables])}),
p1a_types(name) as (values
    {values([(t["n"],) for t in types])}),
p1a_functions(sig) as (values
    {values([(f["sig"],) for f in funcs])}),
ledger as (
  select migration_name::text as name, finished_at, rolled_back_at from public._prisma_migrations),
applied as (
  select distinct name from ledger where finished_at is not null and rolled_back_at is null),
history as (
  select name::text as name from supabase_migrations.schema_migrations),
checks(kind, object, status) as (
  -- guards of scripts/reconcile-production-migrations.mjs, in the order the script runs them
  select 'ledger', name, 'BLOCKER: unfinished row (finished_at and rolled_back_at both empty); settle it first (docs/P1A_UNBLOCK_CHECKLIST.md)'
  from ledger where finished_at is null and rolled_back_at is null
  union all
{REPO_GUARDS}  union all
  select 'history', 'rentauto_vehicle_authority_service_role_fix', 'BLOCKER: required Rentauto hotfix missing from Supabase history'
  where not exists (select 1 from history where name = 'rentauto_vehicle_authority_service_role_fix')
  union all
  select 'history', r.name, 'BLOCKER: missing from Supabase history (checked by name; the script also compares the SQL text)'
  from reconcile r where regexp_replace(r.name, '^[0-9]+_', '') not in (select name from history)
  union all
  select 'function', 'rentauto.enforce_car_activation_readiness / enforce_car_document_verification_authority',
         'BLOCKER: Rentauto vehicle authority hardening not fully active'
  where (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
         where n.nspname = 'rentauto'
           and p.proname in ('enforce_car_activation_readiness', 'enforce_car_document_verification_authority')
           and strpos(pg_get_functiondef(p.oid), 'COALESCE(rentauto.has_role(''admin''::rentauto.app_role), false)') > 0
           and strpos(pg_get_functiondef(p.oid), 'auth.role() = ''service_role''') > 0) <> 2
  union all
  select 'pending', r.name, 'BLOCKER: pending and not approved, so the reconcile audit refuses it'
  from repo r
  where r.name not in (select name from applied) and r.name not in (select name from reconcile)
    and r.name <> {q(target)} and r.name not in (select name from approved)
  union all
  -- what P1a itself needs
  select 'dependency', 'public.clients(id uuid)',
         case when exists (select 1 from information_schema.columns where table_schema = 'public'
                             and table_name = 'clients' and column_name = 'id' and data_type = 'uuid')
              then 'OK' else 'BLOCKER: missing (P1a references it)' end
  union all
  select 'dependency', 'public.analytics_sites(id uuid, "clientId" uuid)',
         case when (select count(*) from information_schema.columns where table_schema = 'public'
                      and table_name = 'analytics_sites' and column_name in ('id', 'clientId') and data_type = 'uuid') = 2
                then 'OK'
              when {q(sites_mig)} in (select name from approved) and {q(sites_mig)} not in (select name from applied)
                then 'WARNING: missing now, but created earlier in the same run by the approved pending migration {sites_mig}'
              else 'BLOCKER: missing or not uuid although {sites_mig} is recorded as applied or not approved (P1a indexes and references it)' end
  union all
  select 'dependency', 'analytics_sites.id is unique',
         case when exists (select 1 from pg_index i join pg_class c on c.oid = i.indrelid
                             join pg_attribute a on a.attrelid = c.oid and a.attnum = i.indkey[0]
                             where c.oid = to_regclass('public.analytics_sites') and i.indisunique
                               and i.indnatts = 1 and a.attname = 'id')
                then 'OK'
              when {q(sites_mig)} in (select name from approved) and {q(sites_mig)} not in (select name from applied)
                then 'WARNING: table not there yet; {sites_mig} creates it with id as primary key in the same run'
              else 'BLOCKER: no unique index on id alone, so the new (id, clientId) unique index is not guaranteed to build' end
  union all
  select 'collision', 'table public.' || t.name, 'BLOCKER: already exists (P1a would fail)'
  from p1a_tables t where to_regclass('public.' || quote_ident(t.name)) is not null
  union all
  select 'collision', 'type public.' || t.name, 'BLOCKER: already exists (P1a would fail)'
  from p1a_types t where to_regtype('public.' || quote_ident(t.name)) is not null
  union all
  select 'collision', 'function ' || f.sig, 'WARNING: already exists (P1a replaces it with CREATE OR REPLACE)'
  from p1a_functions f where to_regprocedure(f.sig) is not null
  union all
  select 'collision', 'index public."analytics_sites_id_clientId_key"', 'BLOCKER: already exists (P1a would fail)'
  where to_regclass('public."analytics_sites_id_clientId_key"') is not null),
summary as (
  select count(*) filter (where status like 'BLOCKER%') as blockers,
         count(*) filter (where status like 'WARNING%') as warnings
  from checks),
verdict as (
  select 0 as ord, 'VERDICT' as kind,
         case when blockers = 0 then 'READY: every guard checked here passes and P1a can run'
              else 'NOT READY: ' || blockers || ' blocker(s)' end as object,
         case when blockers = 0
                then 'After a verified backup: run the reconcile workflow in audit mode, then apply once (runbook section 4). This query does not compare migration SQL text; the audit does.'
              else 'Fix the BLOCKER rows below first. Nothing was changed by this query.' end as status
  from summary),
info as (
  select 2 as ord, 'approved pending' as kind, a.name as object,
         case when a.name = {q(p1a)} then 'P1a: will be applied by the reconcile apply'
              else 'approved: will be applied in the same run' end as status
  from approved a where a.name not in (select name from applied)
  union all
  select 2, 'target', {q(target)},
         case when {q(target)} in (select name from applied) then 'already applied in Prisma'
              when exists (select 1 from history where name in ({", ".join(q(n) for n in L["target_history_names"])}))
                then 'applied outside Prisma: the apply records it without replay'
              else 'pending: allowed by the script' end
  union all
  select 2, 'checksum', r.name,
         coalesce((select case when m.checksum = r.repo_sha256 then 'MATCH: production ledger checksum = repository file'
                               else 'MISMATCH: ledger ' || left(m.checksum, 16) || '… / repository ' || left(r.repo_sha256, 16) || '…' end
                   from public._prisma_migrations m where m.migration_name = r.name
                     and m.finished_at is not null and m.rolled_back_at is null
                   order by m.finished_at desc limit 1), 'NO APPLIED ROW')
  from restored r where r.name is not null
  union all
  -- every ledger row of the stuck migration (production has several attempts), oldest first
  select 3, 'ledger', m.migration_name::text,
         'started ' || coalesce(m.started_at::text, '?') || ', finished ' || coalesce(m.finished_at::text, 'NULL')
         || ', rolled back ' || coalesce(m.rolled_back_at::text, 'NULL')
  from public._prisma_migrations m where m.migration_name = {q(blocking_row)}
  union all
  select 3, 'ledger', {q(blocking_row)}, 'no row'
  where not exists (select 1 from public._prisma_migrations m where m.migration_name = {q(blocking_row)})
  union all
  select 3, 'lock estimate', 'public.analytics_sites',
         coalesce((select n_live_tup::text from pg_stat_user_tables where schemaname = 'public' and relname = 'analytics_sites'), '?')
           || ' rows (the new unique index is built without CONCURRENTLY: writes to this table wait while it builds)')
select kind, object, status from (
  select ord, kind, object, status from verdict
  union all
  select 1, kind, object, status from checks where status <> 'OK'
  union all
  select ord, kind, object, status from info) all_rows
order by ord, kind, object, status;
"""

exp_cols = values([(c["t"], c["c"], c["dt"], c["n"], c["d"]) for c in cols])
exp_idx = values([(i["t"], i["i"], i["def"].replace("ON public.", "ON ")) for i in idx])
exp_con = values([(c["t"], c["c"], c["def"].replace("REFERENCES public.", "REFERENCES ")) for c in con])
exp_types = values([(t["n"], t["labels"]) for t in types])
exp_trigs = values([(t["t"], t["g"], t["def"]) for t in trigs])

post = f"""-- TAKATAK V1 — P1a POST-APPLY VERIFICATION (READ-ONLY): runbook section 4, step 6.
-- Run it after the reconcile apply. Expected values come from a database built from the P1a migration file.
{HEADER}with
p1a_tables(table_name) as (values
    {values([(t,) for t in tables])}),
expected_columns(table_name, column_name, data_type, is_nullable, column_default) as (values
    {exp_cols}),
expected_indexes(table_name, index_name, index_def) as (values
    {exp_idx}),
expected_constraints(table_name, constraint_name, constraint_def) as (values
    {exp_con}),
expected_types(type_name, labels) as (values
    {exp_types}),
expected_triggers(table_name, trigger_name, trigger_def) as (values
    {exp_trigs}),
actual_columns as (
  select table_name::text, column_name::text, data_type::text, is_nullable::text, column_default::text
  from information_schema.columns where table_schema = 'public' and table_name in ({tlist})),
actual_indexes as (
  select tablename::text as table_name, indexname::text as index_name, replace(indexdef, 'ON public.', 'ON ') as index_def
  from pg_indexes where schemaname = 'public' and (tablename in ({tlist}) or indexname = 'analytics_sites_id_clientId_key')),
actual_constraints as (
  select r.relname::text as table_name, c.conname::text as constraint_name,
         replace(pg_get_constraintdef(c.oid), 'REFERENCES public.', 'REFERENCES ') as constraint_def
  from pg_constraint c join pg_class r on r.oid = c.conrelid
  where r.relnamespace = 'public'::regnamespace and r.relname in ({tlist})),
checks(kind, object, status) as (
  select 'ledger', {q(p1a)},
         case when exists (select 1 from public._prisma_migrations where migration_name = {q(p1a)}
                             and finished_at is not null and rolled_back_at is null)
              then 'OK' else 'PROBLEM: not recorded as applied' end
  union all
  select 'ledger', migration_name::text, 'PROBLEM: unfinished row'
  from public._prisma_migrations where finished_at is null and rolled_back_at is null
  union all
  select 'table', t.table_name,
         case when r.oid is null then 'PROBLEM: missing'
              when not r.relrowsecurity then 'PROBLEM: row level security is OFF'
              else 'OK' end
  from p1a_tables t left join pg_class r on r.relname = t.table_name and r.relkind = 'r' and r.relnamespace = 'public'::regnamespace
  union all
  -- runbook: no anon, authenticated or PUBLIC access at all
  select 'grant', r.relname || ' → ' || case when a.grantee = 0 then 'PUBLIC' else pg_get_userbyid(a.grantee) end,
         'PROBLEM: ' || string_agg(a.privilege_type, ', ' order by a.privilege_type) || ' granted'
  from pg_class r cross join lateral aclexplode(r.relacl) a
  where r.relnamespace = 'public'::regnamespace and r.relname in ({tlist})
    and (a.grantee = 0 or pg_get_userbyid(a.grantee) in ('anon', 'authenticated'))
  group by r.relname, a.grantee
  union all
  select 'policy', tablename || '.' || policyname, 'PROBLEM: unexpected policy (the tables are server-only)'
  from pg_policies where schemaname = 'public' and tablename in ({tlist})
  union all
  select 'column', e.table_name || '.' || e.column_name,
         case when a.column_name is null then 'PROBLEM: missing'
              when a.data_type is distinct from e.data_type or a.is_nullable is distinct from e.is_nullable
                   or a.column_default is distinct from e.column_default
              then 'PROBLEM: expected ' || e.data_type || ' nullable=' || e.is_nullable || ' default=' || coalesce(e.column_default, 'none')
                   || ' / found ' || a.data_type || ' nullable=' || a.is_nullable || ' default=' || coalesce(a.column_default, 'none')
              else 'OK' end
  from expected_columns e left join actual_columns a using (table_name, column_name)
  union all
  select 'column', a.table_name || '.' || a.column_name, 'PROBLEM: extra column'
  from actual_columns a left join expected_columns e using (table_name, column_name) where e.column_name is null
  union all
  select 'index', e.index_name,
         case when a.index_name is null then 'PROBLEM: missing'
              when a.index_def <> e.index_def then 'PROBLEM: found ' || a.index_def else 'OK' end
  from expected_indexes e left join actual_indexes a using (table_name, index_name)
  union all
  select 'constraint', e.constraint_name,
         case when a.constraint_name is null then 'PROBLEM: missing'
              when a.constraint_def <> e.constraint_def then 'PROBLEM: found ' || a.constraint_def else 'OK' end
  from expected_constraints e left join actual_constraints a using (table_name, constraint_name)
  union all
  select 'type', e.type_name,
         case when to_regtype('public.' || quote_ident(e.type_name)) is null then 'PROBLEM: missing'
              when (select string_agg(enumlabel, ',' order by enumsortorder) from pg_enum
                    where enumtypid = to_regtype('public.' || quote_ident(e.type_name))) is distinct from e.labels
              then 'PROBLEM: labels differ' else 'OK' end
  from expected_types e
  union all
  select 'trigger', e.trigger_name,
         case when t.oid is null then 'PROBLEM: missing'
              when t.tgenabled = 'D' then 'PROBLEM: disabled'
              when pg_get_triggerdef(t.oid) <> e.trigger_def then 'PROBLEM: found ' || pg_get_triggerdef(t.oid)
              else 'OK' end
  from expected_triggers e
  left join pg_trigger t on t.tgname = e.trigger_name and not t.tgisinternal
       and t.tgrelid = to_regclass('public.' || quote_ident(e.table_name))
  union all
  select 'function', f.sig,
         case when to_regprocedure(f.sig) is null then 'PROBLEM: missing'
              when exists (select 1 from pg_proc p cross join lateral aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                           where p.oid = to_regprocedure(f.sig) and a.grantee = 0 and a.privilege_type = 'EXECUTE')
              then 'PROBLEM: PUBLIC can still execute it' else 'OK' end
  from (values {", ".join("(" + q(f["sig"]) + ")" for f in funcs)}) f(sig)),
summary as (select count(*) filter (where status like 'PROBLEM%') as problems from checks),
verdict as (
  select 0 as ord, 'VERDICT' as kind,
         case when problems = 0 then 'VERIFIED: P1a is applied and matches the migration ({len(tables)} tables, row level security on, no anon/authenticated/PUBLIC access)'
              else 'PROBLEMS: ' || problems || ' difference(s)' end as object,
         case when problems = 0 then 'Next: run the reconcile audit once more; it must pass (runbook section 4, step 6).'
              else 'Do not enable anything. Review the rows below; rollback is in runbook section 4, step 7.' end as status
  from summary)
select kind, object, status from (
  select ord, kind, object, status from verdict
  union all
  select 1, kind, object, status from checks where status <> 'OK') all_rows
order by ord, kind, object;
"""

if PRE_OUT:
    open(os.path.join(OUT, PRE_OUT), "w").write(pre)
    print("written", PRE_OUT, len(pre.splitlines()))
else:
    open(os.path.join(OUT, "p1a_preflight_readonly.sql"), "w").write(pre)
    open(os.path.join(OUT, "p1a_postapply_verify_readonly.sql"), "w").write(post)
    print("written", len(pre.splitlines()), len(post.splitlines()))
