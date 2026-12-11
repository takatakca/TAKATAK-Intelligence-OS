-- TAKATAK V1 — P1a unblock: READ-ONLY audit of migration 20261007190000_customer_intelligence_foundation
-- Prepared 2026-12-11 by Taktak (TAKATAK-Intelligence-OS docs/P1A_UNBLOCK_CHECKLIST.md).
-- One SELECT statement: it reads the system catalog and public._prisma_migrations only.
-- It writes nothing, reads no customer row and needs no secret.
-- Where: Supabase SQL editor of the production project (ref pcjfahhlozsseqqevimi).
-- Expected values below were generated from a database built from the migration file itself.
-- First row = verdict. Following rows = every difference (none when the verdict is MATCH),
-- then information rows (migration ledger state, approximate row counts).
with
expected_tables(table_name) as (values
    ('customer_import_batches'),
    ('customer_interactions'),
    ('customer_profiles'),
    ('customer_reservations'),
    ('customer_source_evidence')),
expected_columns(table_name, column_name, data_type, is_nullable, column_default) as (values
    ('customer_import_batches', 'id', 'uuid', 'NO', NULL),
    ('customer_import_batches', 'clientId', 'uuid', 'NO', NULL),
    ('customer_import_batches', 'businessBrandId', 'uuid', 'YES', NULL),
    ('customer_import_batches', 'sourceName', 'text', 'NO', NULL),
    ('customer_import_batches', 'sourceFileSha256', 'text', 'NO', NULL),
    ('customer_import_batches', 'status', 'text', 'NO', '''prepared''::text'),
    ('customer_import_batches', 'sourcePeriodStart', 'timestamp without time zone', 'YES', NULL),
    ('customer_import_batches', 'sourcePeriodEnd', 'timestamp without time zone', 'YES', NULL),
    ('customer_import_batches', 'customerRows', 'integer', 'NO', '0'),
    ('customer_import_batches', 'reservationRows', 'integer', 'NO', '0'),
    ('customer_import_batches', 'evidenceRows', 'integer', 'NO', '0'),
    ('customer_import_batches', 'interactionRows', 'integer', 'NO', '0'),
    ('customer_import_batches', 'errorMessage', 'text', 'YES', NULL),
    ('customer_import_batches', 'importedAt', 'timestamp without time zone', 'YES', NULL),
    ('customer_import_batches', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('customer_import_batches', 'updatedAt', 'timestamp without time zone', 'NO', NULL),
    ('customer_interactions', 'id', 'uuid', 'NO', NULL),
    ('customer_interactions', 'clientId', 'uuid', 'NO', NULL),
    ('customer_interactions', 'customerProfileId', 'uuid', 'YES', NULL),
    ('customer_interactions', 'externalKey', 'text', 'NO', NULL),
    ('customer_interactions', 'occurredAt', 'timestamp without time zone', 'YES', NULL),
    ('customer_interactions', 'direction', 'text', 'YES', NULL),
    ('customer_interactions', 'channel', 'text', 'NO', '''email''::text'),
    ('customer_interactions', 'subject', 'text', 'YES', NULL),
    ('customer_interactions', 'snippet', 'text', 'YES', NULL),
    ('customer_interactions', 'sourceAccount', 'text', 'YES', NULL),
    ('customer_interactions', 'sourceMessageId', 'text', 'YES', NULL),
    ('customer_interactions', 'sourceUrl', 'text', 'YES', NULL),
    ('customer_interactions', 'metadata', 'jsonb', 'YES', NULL),
    ('customer_interactions', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('customer_profiles', 'id', 'uuid', 'NO', NULL),
    ('customer_profiles', 'clientId', 'uuid', 'NO', NULL),
    ('customer_profiles', 'businessBrandId', 'uuid', 'YES', NULL),
    ('customer_profiles', 'externalKey', 'text', 'NO', NULL),
    ('customer_profiles', 'displayName', 'text', 'YES', NULL),
    ('customer_profiles', 'firstName', 'text', 'YES', NULL),
    ('customer_profiles', 'lastName', 'text', 'YES', NULL),
    ('customer_profiles', 'email', 'text', 'YES', NULL),
    ('customer_profiles', 'normalizedEmail', 'text', 'YES', NULL),
    ('customer_profiles', 'phone', 'text', 'YES', NULL),
    ('customer_profiles', 'normalizedPhone', 'text', 'YES', NULL),
    ('customer_profiles', 'addressLine1', 'text', 'YES', NULL),
    ('customer_profiles', 'addressLine2', 'text', 'YES', NULL),
    ('customer_profiles', 'city', 'text', 'YES', NULL),
    ('customer_profiles', 'region', 'text', 'YES', NULL),
    ('customer_profiles', 'postalCode', 'text', 'YES', NULL),
    ('customer_profiles', 'country', 'text', 'YES', NULL),
    ('customer_profiles', 'evidenceStatus', 'text', 'NO', '''observed''::text'),
    ('customer_profiles', 'firstSeenAt', 'timestamp without time zone', 'YES', NULL),
    ('customer_profiles', 'lastSeenAt', 'timestamp without time zone', 'YES', NULL),
    ('customer_profiles', 'metadata', 'jsonb', 'YES', NULL),
    ('customer_profiles', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('customer_profiles', 'updatedAt', 'timestamp without time zone', 'NO', NULL),
    ('customer_reservations', 'id', 'uuid', 'NO', NULL),
    ('customer_reservations', 'clientId', 'uuid', 'NO', NULL),
    ('customer_reservations', 'businessBrandId', 'uuid', 'YES', NULL),
    ('customer_reservations', 'customerProfileId', 'uuid', 'YES', NULL),
    ('customer_reservations', 'reservationNumber', 'text', 'NO', NULL),
    ('customer_reservations', 'sourceSystem', 'text', 'NO', NULL),
    ('customer_reservations', 'accommodationCode', 'text', 'YES', NULL),
    ('customer_reservations', 'accommodationType', 'text', 'YES', NULL),
    ('customer_reservations', 'arrivalDate', 'date', 'YES', NULL),
    ('customer_reservations', 'departureDate', 'date', 'YES', NULL),
    ('customer_reservations', 'nights', 'integer', 'YES', NULL),
    ('customer_reservations', 'adults', 'integer', 'YES', NULL),
    ('customer_reservations', 'children', 'integer', 'YES', NULL),
    ('customer_reservations', 'statusText', 'text', 'YES', NULL),
    ('customer_reservations', 'totalMinor', 'integer', 'YES', NULL),
    ('customer_reservations', 'paidMinor', 'integer', 'YES', NULL),
    ('customer_reservations', 'balanceMinor', 'integer', 'YES', NULL),
    ('customer_reservations', 'currency', 'text', 'NO', '''CAD''::text'),
    ('customer_reservations', 'sourceDate', 'timestamp without time zone', 'YES', NULL),
    ('customer_reservations', 'sourceMessageId', 'text', 'YES', NULL),
    ('customer_reservations', 'sourceUrl', 'text', 'YES', NULL),
    ('customer_reservations', 'metadata', 'jsonb', 'YES', NULL),
    ('customer_reservations', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('customer_reservations', 'updatedAt', 'timestamp without time zone', 'NO', NULL),
    ('customer_source_evidence', 'id', 'uuid', 'NO', NULL),
    ('customer_source_evidence', 'clientId', 'uuid', 'NO', NULL),
    ('customer_source_evidence', 'customerProfileId', 'uuid', 'YES', NULL),
    ('customer_source_evidence', 'customerReservationId', 'uuid', 'YES', NULL),
    ('customer_source_evidence', 'externalKey', 'text', 'NO', NULL),
    ('customer_source_evidence', 'sourceType', 'text', 'NO', NULL),
    ('customer_source_evidence', 'sourceSystem', 'text', 'NO', NULL),
    ('customer_source_evidence', 'sourceAccount', 'text', 'YES', NULL),
    ('customer_source_evidence', 'sourceRecordId', 'text', 'YES', NULL),
    ('customer_source_evidence', 'sourceDate', 'timestamp without time zone', 'YES', NULL),
    ('customer_source_evidence', 'subject', 'text', 'YES', NULL),
    ('customer_source_evidence', 'sourceUrl', 'text', 'YES', NULL),
    ('customer_source_evidence', 'metadata', 'jsonb', 'YES', NULL),
    ('customer_source_evidence', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP')),
expected_indexes(table_name, index_name, index_def) as (values
    ('customer_import_batches', 'customer_import_batches_businessBrandId_idx', 'CREATE INDEX "customer_import_batches_businessBrandId_idx" ON customer_import_batches USING btree ("businessBrandId")'),
    ('customer_import_batches', 'customer_import_batches_clientId_idx', 'CREATE INDEX "customer_import_batches_clientId_idx" ON customer_import_batches USING btree ("clientId")'),
    ('customer_import_batches', 'customer_import_batches_clientId_sourceFileSha256_key', 'CREATE UNIQUE INDEX "customer_import_batches_clientId_sourceFileSha256_key" ON customer_import_batches USING btree ("clientId", "sourceFileSha256")'),
    ('customer_import_batches', 'customer_import_batches_pkey', 'CREATE UNIQUE INDEX customer_import_batches_pkey ON customer_import_batches USING btree (id)'),
    ('customer_import_batches', 'customer_import_batches_status_idx', 'CREATE INDEX customer_import_batches_status_idx ON customer_import_batches USING btree (status)'),
    ('customer_interactions', 'customer_interactions_clientId_externalKey_key', 'CREATE UNIQUE INDEX "customer_interactions_clientId_externalKey_key" ON customer_interactions USING btree ("clientId", "externalKey")'),
    ('customer_interactions', 'customer_interactions_clientId_idx', 'CREATE INDEX "customer_interactions_clientId_idx" ON customer_interactions USING btree ("clientId")'),
    ('customer_interactions', 'customer_interactions_customerProfileId_idx', 'CREATE INDEX "customer_interactions_customerProfileId_idx" ON customer_interactions USING btree ("customerProfileId")'),
    ('customer_interactions', 'customer_interactions_occurredAt_idx', 'CREATE INDEX "customer_interactions_occurredAt_idx" ON customer_interactions USING btree ("occurredAt")'),
    ('customer_interactions', 'customer_interactions_pkey', 'CREATE UNIQUE INDEX customer_interactions_pkey ON customer_interactions USING btree (id)'),
    ('customer_interactions', 'customer_interactions_sourceMessageId_idx', 'CREATE INDEX "customer_interactions_sourceMessageId_idx" ON customer_interactions USING btree ("sourceMessageId")'),
    ('customer_profiles', 'customer_profiles_businessBrandId_idx', 'CREATE INDEX "customer_profiles_businessBrandId_idx" ON customer_profiles USING btree ("businessBrandId")'),
    ('customer_profiles', 'customer_profiles_clientId_externalKey_key', 'CREATE UNIQUE INDEX "customer_profiles_clientId_externalKey_key" ON customer_profiles USING btree ("clientId", "externalKey")'),
    ('customer_profiles', 'customer_profiles_clientId_idx', 'CREATE INDEX "customer_profiles_clientId_idx" ON customer_profiles USING btree ("clientId")'),
    ('customer_profiles', 'customer_profiles_lastSeenAt_idx', 'CREATE INDEX "customer_profiles_lastSeenAt_idx" ON customer_profiles USING btree ("lastSeenAt")'),
    ('customer_profiles', 'customer_profiles_normalizedEmail_idx', 'CREATE INDEX "customer_profiles_normalizedEmail_idx" ON customer_profiles USING btree ("normalizedEmail")'),
    ('customer_profiles', 'customer_profiles_normalizedPhone_idx', 'CREATE INDEX "customer_profiles_normalizedPhone_idx" ON customer_profiles USING btree ("normalizedPhone")'),
    ('customer_profiles', 'customer_profiles_pkey', 'CREATE UNIQUE INDEX customer_profiles_pkey ON customer_profiles USING btree (id)'),
    ('customer_reservations', 'customer_reservations_arrivalDate_idx', 'CREATE INDEX "customer_reservations_arrivalDate_idx" ON customer_reservations USING btree ("arrivalDate")'),
    ('customer_reservations', 'customer_reservations_businessBrandId_idx', 'CREATE INDEX "customer_reservations_businessBrandId_idx" ON customer_reservations USING btree ("businessBrandId")'),
    ('customer_reservations', 'customer_reservations_clientId_idx', 'CREATE INDEX "customer_reservations_clientId_idx" ON customer_reservations USING btree ("clientId")'),
    ('customer_reservations', 'customer_reservations_clientId_sourceSystem_reservationNumber_k', 'CREATE UNIQUE INDEX "customer_reservations_clientId_sourceSystem_reservationNumber_k" ON customer_reservations USING btree ("clientId", "sourceSystem", "reservationNumber")'),
    ('customer_reservations', 'customer_reservations_customerProfileId_idx', 'CREATE INDEX "customer_reservations_customerProfileId_idx" ON customer_reservations USING btree ("customerProfileId")'),
    ('customer_reservations', 'customer_reservations_departureDate_idx', 'CREATE INDEX "customer_reservations_departureDate_idx" ON customer_reservations USING btree ("departureDate")'),
    ('customer_reservations', 'customer_reservations_pkey', 'CREATE UNIQUE INDEX customer_reservations_pkey ON customer_reservations USING btree (id)'),
    ('customer_reservations', 'customer_reservations_sourceMessageId_idx', 'CREATE INDEX "customer_reservations_sourceMessageId_idx" ON customer_reservations USING btree ("sourceMessageId")'),
    ('customer_source_evidence', 'customer_source_evidence_clientId_externalKey_key', 'CREATE UNIQUE INDEX "customer_source_evidence_clientId_externalKey_key" ON customer_source_evidence USING btree ("clientId", "externalKey")'),
    ('customer_source_evidence', 'customer_source_evidence_clientId_idx', 'CREATE INDEX "customer_source_evidence_clientId_idx" ON customer_source_evidence USING btree ("clientId")'),
    ('customer_source_evidence', 'customer_source_evidence_customerProfileId_idx', 'CREATE INDEX "customer_source_evidence_customerProfileId_idx" ON customer_source_evidence USING btree ("customerProfileId")'),
    ('customer_source_evidence', 'customer_source_evidence_customerReservationId_idx', 'CREATE INDEX "customer_source_evidence_customerReservationId_idx" ON customer_source_evidence USING btree ("customerReservationId")'),
    ('customer_source_evidence', 'customer_source_evidence_pkey', 'CREATE UNIQUE INDEX customer_source_evidence_pkey ON customer_source_evidence USING btree (id)'),
    ('customer_source_evidence', 'customer_source_evidence_sourceDate_idx', 'CREATE INDEX "customer_source_evidence_sourceDate_idx" ON customer_source_evidence USING btree ("sourceDate")'),
    ('customer_source_evidence', 'customer_source_evidence_sourceRecordId_idx', 'CREATE INDEX "customer_source_evidence_sourceRecordId_idx" ON customer_source_evidence USING btree ("sourceRecordId")'),
    ('customer_source_evidence', 'customer_source_evidence_sourceSystem_idx', 'CREATE INDEX "customer_source_evidence_sourceSystem_idx" ON customer_source_evidence USING btree ("sourceSystem")')),
expected_constraints(table_name, constraint_name, contype, constraint_def) as (values
    ('customer_import_batches', 'customer_import_batches_businessBrandId_fkey', 'f', 'FOREIGN KEY ("businessBrandId") REFERENCES business_brands(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_import_batches', 'customer_import_batches_clientId_fkey', 'f', 'FOREIGN KEY ("clientId") REFERENCES clients(id) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('customer_import_batches', 'customer_import_batches_pkey', 'p', 'PRIMARY KEY (id)'),
    ('customer_interactions', 'customer_interactions_clientId_fkey', 'f', 'FOREIGN KEY ("clientId") REFERENCES clients(id) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('customer_interactions', 'customer_interactions_customerProfileId_fkey', 'f', 'FOREIGN KEY ("customerProfileId") REFERENCES customer_profiles(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_interactions', 'customer_interactions_pkey', 'p', 'PRIMARY KEY (id)'),
    ('customer_profiles', 'customer_profiles_businessBrandId_fkey', 'f', 'FOREIGN KEY ("businessBrandId") REFERENCES business_brands(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_profiles', 'customer_profiles_clientId_fkey', 'f', 'FOREIGN KEY ("clientId") REFERENCES clients(id) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('customer_profiles', 'customer_profiles_pkey', 'p', 'PRIMARY KEY (id)'),
    ('customer_reservations', 'customer_reservations_businessBrandId_fkey', 'f', 'FOREIGN KEY ("businessBrandId") REFERENCES business_brands(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_reservations', 'customer_reservations_clientId_fkey', 'f', 'FOREIGN KEY ("clientId") REFERENCES clients(id) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('customer_reservations', 'customer_reservations_customerProfileId_fkey', 'f', 'FOREIGN KEY ("customerProfileId") REFERENCES customer_profiles(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_reservations', 'customer_reservations_pkey', 'p', 'PRIMARY KEY (id)'),
    ('customer_source_evidence', 'customer_source_evidence_clientId_fkey', 'f', 'FOREIGN KEY ("clientId") REFERENCES clients(id) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('customer_source_evidence', 'customer_source_evidence_customerProfileId_fkey', 'f', 'FOREIGN KEY ("customerProfileId") REFERENCES customer_profiles(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_source_evidence', 'customer_source_evidence_customerReservationId_fkey', 'f', 'FOREIGN KEY ("customerReservationId") REFERENCES customer_reservations(id) ON UPDATE CASCADE ON DELETE SET NULL'),
    ('customer_source_evidence', 'customer_source_evidence_pkey', 'p', 'PRIMARY KEY (id)')),
expected_policies(table_name, policy_name, cmd, roles, qual) as (values
    ('customer_import_batches', 'customer_import_batches_select_by_workspace', 'SELECT', 'authenticated', 'private.has_client_access("clientId")'),
    ('customer_interactions', 'customer_interactions_select_by_workspace', 'SELECT', 'authenticated', 'private.has_client_access("clientId")'),
    ('customer_profiles', 'customer_profiles_select_by_workspace', 'SELECT', 'authenticated', 'private.has_client_access("clientId")'),
    ('customer_reservations', 'customer_reservations_select_by_workspace', 'SELECT', 'authenticated', 'private.has_client_access("clientId")'),
    ('customer_source_evidence', 'customer_source_evidence_select_by_workspace', 'SELECT', 'authenticated', 'private.has_client_access("clientId")')),
actual_columns as (
  select table_name::text, column_name::text, data_type::text, is_nullable::text, column_default::text
  from information_schema.columns
  where table_schema = 'public' and table_name in ('customer_import_batches', 'customer_interactions', 'customer_profiles', 'customer_reservations', 'customer_source_evidence')),
actual_indexes as (
  select tablename::text as table_name, indexname::text as index_name,
         replace(indexdef, 'ON public.', 'ON ') as index_def
  from pg_indexes where schemaname = 'public' and tablename in ('customer_import_batches', 'customer_interactions', 'customer_profiles', 'customer_reservations', 'customer_source_evidence')),
actual_constraints as (
  select c.conrelid::regclass::text as table_name, c.conname::text as constraint_name, c.contype::text as contype,
         replace(pg_get_constraintdef(c.oid), 'REFERENCES public.', 'REFERENCES ') as constraint_def
  from pg_constraint c join pg_class r on r.oid = c.conrelid join pg_namespace n on n.oid = r.relnamespace
  where n.nspname = 'public' and r.relname in ('customer_import_batches', 'customer_interactions', 'customer_profiles', 'customer_reservations', 'customer_source_evidence')),
actual_policies as (
  select tablename::text as table_name, policyname::text as policy_name, cmd::text,
         array_to_string(roles, ',') as roles, qual::text
  from pg_policies where schemaname = 'public' and tablename in ('customer_import_batches', 'customer_interactions', 'customer_profiles', 'customer_reservations', 'customer_source_evidence')),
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
  from pg_stat_user_tables s where s.schemaname = 'public' and s.relname in ('customer_import_batches', 'customer_interactions', 'customer_profiles', 'customer_reservations', 'customer_source_evidence'))
select kind, object, status from (
  select ord, kind, object, status from verdict
  union all
  select 1, kind, object, status from checks, summary where status <> 'OK' and summary.objects_present > 0
  union all
  select ord, kind, object, status from info) all_rows
order by ord, kind, object;
