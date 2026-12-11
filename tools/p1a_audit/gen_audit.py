"""Generate a single read-only SELECT that compares production with migration
20261007190000_customer_intelligence_foundation. Expected values come from a local
PostgreSQL built from the migration file itself (ground truth, not hand-typed)."""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))
EXP = os.path.join(HERE, "expected")
OUT = os.path.join(HERE, "..", "..", "docs", "sql", "p1a_unblock_readonly_audit.sql")

def q(v):
    return 'NULL' if v is None else "'" + str(v).replace("'", "''") + "'"

cols = json.load(open(os.path.join(EXP, 'cols.json')))
idx = json.load(open(os.path.join(EXP, 'idx.json')))
con = json.load(open(os.path.join(EXP, 'con.json')))
pol = json.load(open(os.path.join(EXP, 'pol.json')))
tables = sorted({c['t'] for c in cols})
tlist = ', '.join(q(t) for t in tables)

def values(rows):
    return ',\n    '.join('(' + ', '.join(q(v) for v in r) + ')' for r in rows)

exp_cols = values([(c['t'], c['c'], c['dt'], c['n'], c['d']) for c in cols])
exp_idx = values([(i['t'], i['i'], i['def'].replace('ON public.', 'ON ')) for i in idx])
exp_con = values([(c['t'], c['c'], c['k'], c['def'].replace('REFERENCES public.', 'REFERENCES ')) for c in con])
exp_pol = values([(p['t'], p['p'], p['cmd'], p['roles'], p['qual']) for p in pol])
exp_tab = values([(t,) for t in tables])

sql = f"""-- TAKATAK V1 — P1a unblock: READ-ONLY audit of migration 20261007190000_customer_intelligence_foundation
-- Prepared 2026-12-11 by Taktak (TAKATAK-Intelligence-OS docs/P1A_UNBLOCK_CHECKLIST.md).
-- One SELECT statement: it reads the system catalog and public._prisma_migrations only.
-- It writes nothing, reads no customer row and needs no secret.
-- Where: Supabase SQL editor of the production project (ref pcjfahhlozsseqqevimi).
-- Expected values below were generated from a database built from the migration file itself.
-- First row = verdict. Following rows = every difference (none when the verdict is MATCH),
-- then information rows (migration ledger state, approximate row counts).
with
expected_tables(table_name) as (values
    {exp_tab}),
expected_columns(table_name, column_name, data_type, is_nullable, column_default) as (values
    {exp_cols}),
expected_indexes(table_name, index_name, index_def) as (values
    {exp_idx}),
expected_constraints(table_name, constraint_name, contype, constraint_def) as (values
    {exp_con}),
expected_policies(table_name, policy_name, cmd, roles, qual) as (values
    {exp_pol}),
actual_columns as (
  select table_name::text, column_name::text, data_type::text, is_nullable::text, column_default::text
  from information_schema.columns
  where table_schema = 'public' and table_name in ({tlist})),
actual_indexes as (
  select tablename::text as table_name, indexname::text as index_name,
         replace(indexdef, 'ON public.', 'ON ') as index_def
  from pg_indexes where schemaname = 'public' and tablename in ({tlist})),
actual_constraints as (
  select c.conrelid::regclass::text as table_name, c.conname::text as constraint_name, c.contype::text as contype,
         replace(pg_get_constraintdef(c.oid), 'REFERENCES public.', 'REFERENCES ') as constraint_def
  from pg_constraint c join pg_class r on r.oid = c.conrelid join pg_namespace n on n.oid = r.relnamespace
  where n.nspname = 'public' and r.relname in ({tlist})),
actual_policies as (
  select tablename::text as table_name, policyname::text as policy_name, cmd::text,
         array_to_string(roles, ',') as roles, qual::text
  from pg_policies where schemaname = 'public' and tablename in ({tlist})),
checks as (
  -- tables and row level security
  select 'table' as kind, e.table_name as object,
         case when r.oid is null then 'MISSING'
              when not r.relrowsecurity then 'DIFFERENT: row level security is OFF'
              else 'OK' end as status
  from expected_tables e
  left join pg_class r on r.relname = e.table_name and r.relkind = 'r'
       and r.relnamespace = 'public'::regnamespace
  union all
  -- columns
  select 'column', e.table_name || '.' || e.column_name,
         case when a.column_name is null then 'MISSING'
              when a.data_type is distinct from e.data_type or a.is_nullable is distinct from e.is_nullable
                   or a.column_default is distinct from e.column_default
              then 'DIFFERENT: expected ' || e.data_type || ' nullable=' || e.is_nullable || ' default=' || coalesce(e.column_default, 'none')
                   || ' / found ' || a.data_type || ' nullable=' || a.is_nullable || ' default=' || coalesce(a.column_default, 'none')
              else 'OK' end
  from expected_columns e left join actual_columns a using (table_name, column_name)
  union all
  select 'column', a.table_name || '.' || a.column_name, 'EXTRA in production (not created by this migration)'
  from actual_columns a left join expected_columns e using (table_name, column_name)
  where e.column_name is null
  union all
  -- indexes
  select 'index', e.index_name,
         case when a.index_name is null then 'MISSING'
              when a.index_def <> e.index_def then 'DIFFERENT: found ' || a.index_def
              else 'OK' end
  from expected_indexes e left join actual_indexes a using (table_name, index_name)
  union all
  select 'index', a.index_name, 'EXTRA in production: ' || a.index_def
  from actual_indexes a left join expected_indexes e using (table_name, index_name)
  where e.index_name is null
  union all
  -- primary and foreign keys
  select 'constraint', e.constraint_name,
         case when a.constraint_name is null then 'MISSING'
              when a.constraint_def <> e.constraint_def then 'DIFFERENT: found ' || a.constraint_def
              else 'OK' end
  from expected_constraints e left join actual_constraints a using (table_name, constraint_name)
  union all
  select 'constraint', a.constraint_name, 'EXTRA in production: ' || a.constraint_def
  from actual_constraints a left join expected_constraints e using (table_name, constraint_name)
  where e.constraint_name is null
  union all
  -- policies
  select 'policy', e.policy_name,
         case when a.policy_name is null then 'MISSING'
              when a.cmd is distinct from e.cmd or a.roles is distinct from e.roles or a.qual is distinct from e.qual
              then 'DIFFERENT: found ' || a.cmd || ' to ' || a.roles || ' using ' || coalesce(a.qual, 'none')
              else 'OK' end
  from expected_policies e left join actual_policies a using (table_name, policy_name)
  union all
  select 'policy', a.policy_name, 'EXTRA in production: ' || a.cmd || ' to ' || a.roles
  from actual_policies a left join expected_policies e using (table_name, policy_name)
  where e.policy_name is null
  union all
  -- the migration ends by dropping this function
  select 'function', 'public.customer_intelligence_has_access(uuid)',
         case when to_regprocedure('public.customer_intelligence_has_access(uuid)') is null
              then 'OK' else 'DIFFERENT: still present (the migration drops it)' end),
summary as (
  select count(*) filter (where kind = 'table' and status <> 'MISSING') as tables_present,
         count(*) filter (where status <> 'OK') as problems,
         count(*) filter (where status <> 'MISSING' and status not like 'EXTRA%' and kind <> 'function') as objects_present
  from checks),
verdict as (
  select 0 as ord, 'VERDICT' as kind,
         case when tables_present = 5 and problems = 0
                then 'MATCH: all 5 tables, 91 columns, 34 indexes, 17 keys, row level security and 5 policies are identical'
              when objects_present = 0
                then 'ABSENT: none of the objects exist'
              else 'DIVERGENT: ' || problems || ' difference(s), ' || tables_present || '/5 tables present' end as object,
         case when tables_present = 5 and problems = 0
                then 'Owner may mark ONLY this migration applied, after a verified backup: prisma migrate resolve --applied 20261007190000_customer_intelligence_foundation'
              when objects_present = 0
                then 'Owner may mark it rolled back: prisma migrate resolve --rolled-back 20261007190000_customer_intelligence_foundation (re-running it then needs its own approval)'
              else 'Do NOT resolve either way. A reviewed corrective migration is needed first (see the rows below).' end as status
  from summary),
info as (
  select 2 as ord, 'ledger' as kind, m.migration_name::text as object,
         'started ' || coalesce(m.started_at::text, '?') || ', finished ' || coalesce(m.finished_at::text, 'NULL')
         || ', rolled back ' || coalesce(m.rolled_back_at::text, 'NULL') || ', applied steps ' || m.applied_steps_count as status
  from public._prisma_migrations m
  where m.migration_name in ('20261007190000_customer_intelligence_foundation', '20261206190000_growth_experiments_p1')
     or (m.finished_at is null and m.rolled_back_at is null)
  union all
  select 3, 'rows (estimate)', s.relname::text, coalesce(s.n_live_tup, 0)::text
  from pg_stat_user_tables s where s.schemaname = 'public' and s.relname in ({tlist}))
select kind, object, status from (
  select ord, kind, object, status from verdict
  union all
  select 1, kind, object, status from checks, summary where status <> 'OK' and summary.objects_present > 0
  union all
  select ord, kind, object, status from info) all_rows
order by ord, kind, object;
"""
open(OUT, 'w').write(sql)
print(len(sql.splitlines()), 'lines')
