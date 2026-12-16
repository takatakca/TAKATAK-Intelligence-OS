-- TAKATAK V1 — P1a POST-APPLY VERIFICATION (READ-ONLY): runbook section 4, step 6.
-- Run it after the reconcile apply. Expected values come from a database built from the P1a migration file.
-- Source lists: takatak-v1 main 4fdfd0723b57751f3cc34d5e787a557bf2860827 (scripts/reconcile-production-migrations.mjs, prisma/migrations).
-- One SELECT statement. It reads the system catalog, public._prisma_migrations and
-- supabase_migrations.schema_migrations only. It writes nothing, reads no customer row, needs no secret.
-- Where: Supabase SQL editor of the production project (ref pcjfahhlozsseqqevimi).
-- Prepared 2026-12-12, regenerated 2026-12-16 by Taktak (TAKATAK-Intelligence-OS docs/P1A_UNBLOCK_CHECKLIST.md). First row = verdict.
with
p1a_tables(table_name) as (values
    ('growth_experiment_approvals'),
    ('growth_experiment_assignments'),
    ('growth_experiment_audits'),
    ('growth_experiment_events'),
    ('growth_experiment_variants'),
    ('growth_experiments')),
expected_columns(table_name, column_name, data_type, is_nullable, column_default) as (values
    ('growth_experiment_approvals', 'id', 'uuid', 'NO', 'gen_random_uuid()'),
    ('growth_experiment_approvals', 'clientId', 'uuid', 'NO', NULL),
    ('growth_experiment_approvals', 'experimentId', 'uuid', 'NO', NULL),
    ('growth_experiment_approvals', 'revision', 'integer', 'NO', NULL),
    ('growth_experiment_approvals', 'approverProfileId', 'uuid', 'NO', NULL),
    ('growth_experiment_approvals', 'decision', 'USER-DEFINED', 'NO', NULL),
    ('growth_experiment_approvals', 'reviewNote', 'character varying', 'YES', NULL),
    ('growth_experiment_approvals', 'decidedAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('growth_experiment_assignments', 'id', 'uuid', 'NO', 'gen_random_uuid()'),
    ('growth_experiment_assignments', 'clientId', 'uuid', 'NO', NULL),
    ('growth_experiment_assignments', 'experimentId', 'uuid', 'NO', NULL),
    ('growth_experiment_assignments', 'variantId', 'uuid', 'NO', NULL),
    ('growth_experiment_assignments', 'revision', 'integer', 'NO', NULL),
    ('growth_experiment_assignments', 'assignmentKeyHash', 'character', 'NO', NULL),
    ('growth_experiment_assignments', 'consentVersion', 'character varying', 'NO', NULL),
    ('growth_experiment_assignments', 'consentedAt', 'timestamp without time zone', 'NO', NULL),
    ('growth_experiment_assignments', 'assignedAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('growth_experiment_assignments', 'expiresAt', 'timestamp without time zone', 'YES', NULL),
    ('growth_experiment_audits', 'id', 'uuid', 'NO', 'gen_random_uuid()'),
    ('growth_experiment_audits', 'clientId', 'uuid', 'NO', NULL),
    ('growth_experiment_audits', 'experimentId', 'uuid', 'NO', NULL),
    ('growth_experiment_audits', 'actorProfileId', 'uuid', 'YES', NULL),
    ('growth_experiment_audits', 'action', 'character varying', 'NO', NULL),
    ('growth_experiment_audits', 'fromStatus', 'USER-DEFINED', 'YES', NULL),
    ('growth_experiment_audits', 'toStatus', 'USER-DEFINED', 'YES', NULL),
    ('growth_experiment_audits', 'revision', 'integer', 'NO', NULL),
    ('growth_experiment_audits', 'reason', 'character varying', 'YES', NULL),
    ('growth_experiment_audits', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('growth_experiment_events', 'id', 'uuid', 'NO', 'gen_random_uuid()'),
    ('growth_experiment_events', 'clientId', 'uuid', 'NO', NULL),
    ('growth_experiment_events', 'experimentId', 'uuid', 'NO', NULL),
    ('growth_experiment_events', 'assignmentId', 'uuid', 'NO', NULL),
    ('growth_experiment_events', 'type', 'USER-DEFINED', 'NO', NULL),
    ('growth_experiment_events', 'goalKey', 'character varying', 'YES', NULL),
    ('growth_experiment_events', 'idempotencyKey', 'character varying', 'NO', NULL),
    ('growth_experiment_events', 'metadata', 'jsonb', 'NO', '''{}''::jsonb'),
    ('growth_experiment_events', 'occurredAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('growth_experiment_variants', 'id', 'uuid', 'NO', 'gen_random_uuid()'),
    ('growth_experiment_variants', 'clientId', 'uuid', 'NO', NULL),
    ('growth_experiment_variants', 'experimentId', 'uuid', 'NO', NULL),
    ('growth_experiment_variants', 'revision', 'integer', 'NO', NULL),
    ('growth_experiment_variants', 'key', 'character varying', 'NO', NULL),
    ('growth_experiment_variants', 'name', 'character varying', 'NO', NULL),
    ('growth_experiment_variants', 'weightBps', 'integer', 'NO', NULL),
    ('growth_experiment_variants', 'isControl', 'boolean', 'NO', 'false'),
    ('growth_experiment_variants', 'contentJson', 'jsonb', 'NO', '''{}''::jsonb'),
    ('growth_experiment_variants', 'contentHash', 'character', 'NO', NULL),
    ('growth_experiment_variants', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('growth_experiments', 'id', 'uuid', 'NO', 'gen_random_uuid()'),
    ('growth_experiments', 'clientId', 'uuid', 'NO', NULL),
    ('growth_experiments', 'siteId', 'uuid', 'NO', NULL),
    ('growth_experiments', 'name', 'character varying', 'NO', NULL),
    ('growth_experiments', 'hypothesis', 'text', 'YES', NULL),
    ('growth_experiments', 'status', 'USER-DEFINED', 'NO', '''draft''::"GrowthExperimentStatus"'),
    ('growth_experiments', 'revision', 'integer', 'NO', '1'),
    ('growth_experiments', 'allocationBps', 'integer', 'NO', '0'),
    ('growth_experiments', 'primaryGoalKey', 'character varying', 'NO', NULL),
    ('growth_experiments', 'attributionWindowHours', 'integer', 'NO', '168'),
    ('growth_experiments', 'createdByProfileId', 'uuid', 'YES', NULL),
    ('growth_experiments', 'startsAt', 'timestamp without time zone', 'YES', NULL),
    ('growth_experiments', 'endsAt', 'timestamp without time zone', 'YES', NULL),
    ('growth_experiments', 'pausedAt', 'timestamp without time zone', 'YES', NULL),
    ('growth_experiments', 'completedAt', 'timestamp without time zone', 'YES', NULL),
    ('growth_experiments', 'createdAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP'),
    ('growth_experiments', 'updatedAt', 'timestamp without time zone', 'NO', 'CURRENT_TIMESTAMP')),
expected_indexes(table_name, index_name, index_def) as (values
    ('analytics_sites', 'analytics_sites_id_clientId_key', 'CREATE UNIQUE INDEX "analytics_sites_id_clientId_key" ON analytics_sites USING btree (id, "clientId")'),
    ('growth_experiment_approvals', 'growth_experiment_approvals_lookup_idx', 'CREATE INDEX growth_experiment_approvals_lookup_idx ON growth_experiment_approvals USING btree ("clientId", "experimentId", revision, "decidedAt")'),
    ('growth_experiment_approvals', 'growth_experiment_approvals_pkey', 'CREATE UNIQUE INDEX growth_experiment_approvals_pkey ON growth_experiment_approvals USING btree (id)'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_client_assigned_idx', 'CREATE INDEX growth_experiment_assignments_client_assigned_idx ON growth_experiment_assignments USING btree ("clientId", "experimentId", "assignedAt")'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_id_experimentId_clientId_key', 'CREATE UNIQUE INDEX "growth_experiment_assignments_id_experimentId_clientId_key" ON growth_experiment_assignments USING btree (id, "experimentId", "clientId")'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_pkey', 'CREATE UNIQUE INDEX growth_experiment_assignments_pkey ON growth_experiment_assignments USING btree (id)'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_sticky_key', 'CREATE UNIQUE INDEX growth_experiment_assignments_sticky_key ON growth_experiment_assignments USING btree ("experimentId", revision, "assignmentKeyHash")'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_variantId_idx', 'CREATE INDEX "growth_experiment_assignments_variantId_idx" ON growth_experiment_assignments USING btree ("variantId")'),
    ('growth_experiment_audits', 'growth_experiment_audits_clientId_experimentId_createdAt_idx', 'CREATE INDEX "growth_experiment_audits_clientId_experimentId_createdAt_idx" ON growth_experiment_audits USING btree ("clientId", "experimentId", "createdAt")'),
    ('growth_experiment_audits', 'growth_experiment_audits_pkey', 'CREATE UNIQUE INDEX growth_experiment_audits_pkey ON growth_experiment_audits USING btree (id)'),
    ('growth_experiment_events', 'growth_experiment_events_clientId_idempotencyKey_key', 'CREATE UNIQUE INDEX "growth_experiment_events_clientId_idempotencyKey_key" ON growth_experiment_events USING btree ("clientId", "idempotencyKey")'),
    ('growth_experiment_events', 'growth_experiment_events_one_exposure_per_assignment', 'CREATE UNIQUE INDEX growth_experiment_events_one_exposure_per_assignment ON growth_experiment_events USING btree ("assignmentId") WHERE (type = ''exposure''::"GrowthExperimentEventType")'),
    ('growth_experiment_events', 'growth_experiment_events_pkey', 'CREATE UNIQUE INDEX growth_experiment_events_pkey ON growth_experiment_events USING btree (id)'),
    ('growth_experiment_events', 'growth_experiment_events_reporting_idx', 'CREATE INDEX growth_experiment_events_reporting_idx ON growth_experiment_events USING btree ("experimentId", type, "goalKey", "occurredAt")'),
    ('growth_experiment_variants', 'growth_experiment_variants_clientId_idx', 'CREATE INDEX "growth_experiment_variants_clientId_idx" ON growth_experiment_variants USING btree ("clientId")'),
    ('growth_experiment_variants', 'growth_experiment_variants_experimentId_revision_key_key', 'CREATE UNIQUE INDEX "growth_experiment_variants_experimentId_revision_key_key" ON growth_experiment_variants USING btree ("experimentId", revision, key)'),
    ('growth_experiment_variants', 'growth_experiment_variants_one_control_per_revision', 'CREATE UNIQUE INDEX growth_experiment_variants_one_control_per_revision ON growth_experiment_variants USING btree ("experimentId", revision) WHERE "isControl"'),
    ('growth_experiment_variants', 'growth_experiment_variants_pkey', 'CREATE UNIQUE INDEX growth_experiment_variants_pkey ON growth_experiment_variants USING btree (id)'),
    ('growth_experiment_variants', 'growth_experiment_variants_tenant_revision_key', 'CREATE UNIQUE INDEX growth_experiment_variants_tenant_revision_key ON growth_experiment_variants USING btree (id, "experimentId", "clientId", revision)'),
    ('growth_experiments', 'growth_experiments_clientId_status_updatedAt_idx', 'CREATE INDEX "growth_experiments_clientId_status_updatedAt_idx" ON growth_experiments USING btree ("clientId", status, "updatedAt")'),
    ('growth_experiments', 'growth_experiments_id_clientId_key', 'CREATE UNIQUE INDEX "growth_experiments_id_clientId_key" ON growth_experiments USING btree (id, "clientId")'),
    ('growth_experiments', 'growth_experiments_pkey', 'CREATE UNIQUE INDEX growth_experiments_pkey ON growth_experiments USING btree (id)'),
    ('growth_experiments', 'growth_experiments_siteId_status_idx', 'CREATE INDEX "growth_experiments_siteId_status_idx" ON growth_experiments USING btree ("siteId", status)')),
expected_constraints(table_name, constraint_name, constraint_def) as (values
    ('growth_experiment_approvals', 'growth_experiment_approvals_experimentId_clientId_fkey', 'FOREIGN KEY ("experimentId", "clientId") REFERENCES growth_experiments(id, "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_approvals', 'growth_experiment_approvals_pkey', 'PRIMARY KEY (id)'),
    ('growth_experiment_approvals', 'growth_experiment_approvals_revision_check', 'CHECK ((revision >= 1))'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_consent_check', 'CHECK ((((char_length(btrim(("consentVersion")::text)) >= 1) AND (char_length(btrim(("consentVersion")::text)) <= 64)) AND ("consentedAt" <= "assignedAt")))'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_experimentId_clientId_fkey', 'FOREIGN KEY ("experimentId", "clientId") REFERENCES growth_experiments(id, "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_expiry_check', 'CHECK ((("expiresAt" IS NULL) OR ("expiresAt" > "assignedAt")))'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_hash_check', 'CHECK (("assignmentKeyHash" ~ ''^[0-9a-f]{64}$''::text))'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_pkey', 'PRIMARY KEY (id)'),
    ('growth_experiment_assignments', 'growth_experiment_assignments_variant_fkey', 'FOREIGN KEY ("variantId", "experimentId", "clientId", revision) REFERENCES growth_experiment_variants(id, "experimentId", "clientId", revision) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_audits', 'growth_experiment_audits_action_check', 'CHECK (((action)::text ~ ''^[a-z_]{1,40}$''::text))'),
    ('growth_experiment_audits', 'growth_experiment_audits_experimentId_clientId_fkey', 'FOREIGN KEY ("experimentId", "clientId") REFERENCES growth_experiments(id, "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_audits', 'growth_experiment_audits_pkey', 'PRIMARY KEY (id)'),
    ('growth_experiment_audits', 'growth_experiment_audits_revision_check', 'CHECK ((revision >= 1))'),
    ('growth_experiment_events', 'growth_experiment_events_assignment_fkey', 'FOREIGN KEY ("assignmentId", "experimentId", "clientId") REFERENCES growth_experiment_assignments(id, "experimentId", "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_events', 'growth_experiment_events_experimentId_clientId_fkey', 'FOREIGN KEY ("experimentId", "clientId") REFERENCES growth_experiments(id, "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_events', 'growth_experiment_events_goal_check', 'CHECK ((((type = ''exposure''::"GrowthExperimentEventType") AND ("goalKey" IS NULL)) OR ((type = ''conversion''::"GrowthExperimentEventType") AND ("goalKey" IS NOT NULL) AND (("goalKey")::text ~ ''^[a-z0-9_]{1,64}$''::text))))'),
    ('growth_experiment_events', 'growth_experiment_events_idempotency_check', 'CHECK ((("idempotencyKey")::text ~ ''^[A-Za-z0-9._:-]{16,128}$''::text))'),
    ('growth_experiment_events', 'growth_experiment_events_metadata_check', 'CHECK (((jsonb_typeof(metadata) = ''object''::text) AND (octet_length((metadata)::text) <= 2048)))'),
    ('growth_experiment_events', 'growth_experiment_events_pkey', 'PRIMARY KEY (id)'),
    ('growth_experiment_variants', 'growth_experiment_variants_content_object_check', 'CHECK ((jsonb_typeof("contentJson") = ''object''::text))'),
    ('growth_experiment_variants', 'growth_experiment_variants_experimentId_clientId_fkey', 'FOREIGN KEY ("experimentId", "clientId") REFERENCES growth_experiments(id, "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiment_variants', 'growth_experiment_variants_hash_check', 'CHECK (("contentHash" ~ ''^[0-9a-f]{64}$''::text))'),
    ('growth_experiment_variants', 'growth_experiment_variants_key_check', 'CHECK (((key)::text ~ ''^[a-z0-9_-]{1,32}$''::text))'),
    ('growth_experiment_variants', 'growth_experiment_variants_pkey', 'PRIMARY KEY (id)'),
    ('growth_experiment_variants', 'growth_experiment_variants_revision_check', 'CHECK ((revision >= 1))'),
    ('growth_experiment_variants', 'growth_experiment_variants_weight_check', 'CHECK ((("weightBps" >= 1) AND ("weightBps" <= 10000)))'),
    ('growth_experiments', 'growth_experiments_allocation_check', 'CHECK ((("allocationBps" >= 0) AND ("allocationBps" <= 10000)))'),
    ('growth_experiments', 'growth_experiments_clientId_fkey', 'FOREIGN KEY ("clientId") REFERENCES clients(id) ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiments', 'growth_experiments_goal_key_check', 'CHECK ((("primaryGoalKey")::text ~ ''^[a-z0-9_]{1,64}$''::text))'),
    ('growth_experiments', 'growth_experiments_name_check', 'CHECK (((char_length(btrim((name)::text)) >= 1) AND (char_length(btrim((name)::text)) <= 100)))'),
    ('growth_experiments', 'growth_experiments_pkey', 'PRIMARY KEY (id)'),
    ('growth_experiments', 'growth_experiments_revision_check', 'CHECK ((revision >= 1))'),
    ('growth_experiments', 'growth_experiments_siteId_clientId_fkey', 'FOREIGN KEY ("siteId", "clientId") REFERENCES analytics_sites(id, "clientId") ON UPDATE CASCADE ON DELETE CASCADE'),
    ('growth_experiments', 'growth_experiments_time_window_check', 'CHECK ((("endsAt" IS NULL) OR ("startsAt" IS NULL) OR ("endsAt" > "startsAt")))'),
    ('growth_experiments', 'growth_experiments_window_check', 'CHECK ((("attributionWindowHours" >= 1) AND ("attributionWindowHours" <= 2160)))')),
expected_types(type_name, labels) as (values
    ('GrowthExperimentApprovalDecision', 'approved,revoked'),
    ('GrowthExperimentEventType', 'exposure,conversion'),
    ('GrowthExperimentStatus', 'draft,approved,running,paused,completed')),
expected_triggers(table_name, trigger_name, trigger_def) as (values
    ('growth_experiment_approvals', 'growth_experiment_approvals_append_only', 'CREATE TRIGGER growth_experiment_approvals_append_only BEFORE DELETE OR UPDATE ON public.growth_experiment_approvals FOR EACH ROW EXECUTE FUNCTION growth_experiment_append_only_guard()'),
    ('growth_experiment_audits', 'growth_experiment_audits_append_only', 'CREATE TRIGGER growth_experiment_audits_append_only BEFORE DELETE OR UPDATE ON public.growth_experiment_audits FOR EACH ROW EXECUTE FUNCTION growth_experiment_append_only_guard()'),
    ('growth_experiment_variants', 'growth_experiment_variants_immutable', 'CREATE TRIGGER growth_experiment_variants_immutable BEFORE UPDATE ON public.growth_experiment_variants FOR EACH ROW EXECUTE FUNCTION growth_experiment_variant_immutable_guard()')),
actual_columns as (
  select table_name::text, column_name::text, data_type::text, is_nullable::text, column_default::text
  from information_schema.columns where table_schema = 'public' and table_name in ('growth_experiment_approvals', 'growth_experiment_assignments', 'growth_experiment_audits', 'growth_experiment_events', 'growth_experiment_variants', 'growth_experiments')),
actual_indexes as (
  select tablename::text as table_name, indexname::text as index_name, replace(indexdef, 'ON public.', 'ON ') as index_def
  from pg_indexes where schemaname = 'public' and (tablename in ('growth_experiment_approvals', 'growth_experiment_assignments', 'growth_experiment_audits', 'growth_experiment_events', 'growth_experiment_variants', 'growth_experiments') or indexname = 'analytics_sites_id_clientId_key')),
actual_constraints as (
  select r.relname::text as table_name, c.conname::text as constraint_name,
         replace(pg_get_constraintdef(c.oid), 'REFERENCES public.', 'REFERENCES ') as constraint_def
  from pg_constraint c join pg_class r on r.oid = c.conrelid
  where r.relnamespace = 'public'::regnamespace and r.relname in ('growth_experiment_approvals', 'growth_experiment_assignments', 'growth_experiment_audits', 'growth_experiment_events', 'growth_experiment_variants', 'growth_experiments')),
checks(kind, object, status) as (
  select 'ledger', '20261206190000_growth_experiments_p1',
         case when exists (select 1 from public._prisma_migrations where migration_name = '20261206190000_growth_experiments_p1'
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
  where r.relnamespace = 'public'::regnamespace and r.relname in ('growth_experiment_approvals', 'growth_experiment_assignments', 'growth_experiment_audits', 'growth_experiment_events', 'growth_experiment_variants', 'growth_experiments')
    and (a.grantee = 0 or pg_get_userbyid(a.grantee) in ('anon', 'authenticated'))
  group by r.relname, a.grantee
  union all
  select 'policy', tablename || '.' || policyname, 'PROBLEM: unexpected policy (the tables are server-only)'
  from pg_policies where schemaname = 'public' and tablename in ('growth_experiment_approvals', 'growth_experiment_assignments', 'growth_experiment_audits', 'growth_experiment_events', 'growth_experiment_variants', 'growth_experiments')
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
  from (values ('public.growth_experiment_append_only_guard()'), ('public.growth_experiment_variant_immutable_guard()')) f(sig)),
summary as (select count(*) filter (where status like 'PROBLEM%') as problems from checks),
verdict as (
  select 0 as ord, 'VERDICT' as kind,
         case when problems = 0 then 'VERIFIED: P1a is applied and matches the migration (6 tables, row level security on, no anon/authenticated/PUBLIC access)'
              else 'PROBLEMS: ' || problems || ' difference(s)' end as object,
         case when problems = 0 then 'Next: run the reconcile audit once more; it must pass (runbook section 4, step 6).'
              else 'Do not enable anything. Review the rows below; rollback is in runbook section 4, step 7.' end as status
  from summary)
select kind, object, status from (
  select ord, kind, object, status from verdict
  union all
  select 1, kind, object, status from checks where status <> 'OK') all_rows
order by ord, kind, object;
