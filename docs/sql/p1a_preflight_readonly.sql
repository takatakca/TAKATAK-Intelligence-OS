-- TAKATAK V1 — P1a PRE-FLIGHT (READ-ONLY): would the production reconcile audit pass, and can
-- migration 20261206190000_growth_experiments_p1 run cleanly?
-- Source lists: takatak-v1 main 4fdfd0723b57751f3cc34d5e787a557bf2860827 (scripts/reconcile-production-migrations.mjs, prisma/migrations).
-- One SELECT statement. It reads the system catalog, public._prisma_migrations and
-- supabase_migrations.schema_migrations only. It writes nothing, reads no customer row, needs no secret.
-- Where: Supabase SQL editor of the production project (ref pcjfahhlozsseqqevimi).
-- Prepared 2026-12-12, regenerated 2026-12-16 by Taktak (TAKATAK-Intelligence-OS docs/P1A_UNBLOCK_CHECKLIST.md). First row = verdict.
with
repo(name) as (values
    ('20260710075404_phase4_core_schema'),
    ('20260710164714_phase5_social_foundation'),
    ('20260713190146_phase7_web_hosting_foundation'),
    ('20260715205310_phase9_ai_studio_foundation'),
    ('20260716024707_phase10_reporting_foundation'),
    ('20260716030924_phase11_local_listings_foundation'),
    ('20260716204626_phase12_leads_foundation'),
    ('20260728133019_authentication_1_1_user_registration'),
    ('20260728180000_authentication_1_2_permissions_memberships'),
    ('20260729010321_authentication_1_2_users_roles'),
    ('20260729024838_authentication_1_2_user_invitations'),
    ('20260730004759_authentication_1_2_platform_user_deletion'),
    ('20260730131134_authentication_1_2_split_platform_workspace_roles'),
    ('20260730164031_platform_1_0_workspace_brand_locations'),
    ('20260731022709_social_services_metricool_accounts'),
    ('20260802012445_social_platform_core_1_0_connections'),
    ('20260802024142_social_platform_core_1_0_connections'),
    ('20260805112001_social_onboarding_1_0'),
    ('20260806023025_social_summary_analytics_1_0'),
    ('20260810000000_add_client_subscription'),
    ('20260810010000_social_credential_status_2c'),
    ('20260810020000_social_brand_page_assignment_2d'),
    ('20260810030000_social_oauth_processing_status_4'),
    ('20260811000000_social_multi_account_connections'),
    ('20260811010000_facebook_page_workspace_uniqueness_5'),
    ('20260812000000_business_brand_image_url'),
    ('20260813000000_canonical_meta_connection_page'),
    ('20260814000000_facebook_page_initial_sync'),
    ('20260815000000_facebook_page_sync_generation'),
    ('20260816000000_brand_selector_sync_durability'),
    ('20260817000000_job_leases_sync_worker'),
    ('20260818000000_facebook_step7_incremental_backfill'),
    ('20260819000000_facebook_step8_content_items'),
    ('20260820000000_facebook_step9_competitors'),
    ('20260826000000_instagram_professional_uniqueness'),
    ('20260826010000_instagram_threads_providers'),
    ('20260827000000_profile_upmind_client_id'),
    ('20260828000000_profile_otp_auth'),
    ('20260828000000_youtube_channel_uniqueness'),
    ('20260828020000_tiktok_account_uniqueness'),
    ('20260829000000_subscription_status_free'),
    ('20260829010000_brand_settings'),
    ('20260829020000_brand_voice_instructions'),
    ('20260829030000_profile_account_settings'),
    ('20260829040000_client_billing_profile'),
    ('20260829050000_subscription_lifecycle_states'),
    ('20260829060000_brand_freeze_blocked_posts'),
    ('20260829070000_stripe_webhook_events'),
    ('20260829070000_x_account_uniqueness'),
    ('20260909080000_workspace_custom_roles'),
    ('20260909170000_public_rls_and_fk_indexes'),
    ('20260915194303_add_master_identity_sync'),
    ('20260915231548_add_sync_response_payload'),
    ('20260921000000_remove_social_free_plan_code'),
    ('20260924010000_bluesky_oauth_encrypted_store'),
    ('20260924030000_google_business_independent_provider'),
    ('20260930164500_add_rentauto_vertical_enums'),
    ('20260930171000_create_rentauto_domain_foundation'),
    ('20260930172000_shared_auth_master_identity_bridge'),
    ('20260930173000_rentauto_account_bootstrap'),
    ('20260930174000_rentauto_marketplace_booking_core'),
    ('20260930175000_rentauto_booking_authority'),
    ('20260930180000_rentauto_operational_lifecycle'),
    ('20260930181000_rentauto_edge_only_booking_rpc'),
    ('20260930182000_rentauto_source_profile_bootstrap'),
    ('20260930183000_rentauto_stripe_checkout_authority'),
    ('20260930184000_rentauto_trip_lifecycle_tracking_authority'),
    ('20260930185000_rentauto_client_compatibility_surface'),
    ('20260930190000_rentauto_anon_schema_usage'),
    ('20260930191000_rentauto_host_verification_submission'),
    ('20260930192000_rentauto_concierge_travel_planner'),
    ('20260930193000_rentauto_host_application_workflow'),
    ('20260930205500_rentauto_rls_performance_hardening'),
    ('20260930210000_fix_rentauto_review_trip_vehicle_policy'),
    ('20260930211000_sync_platform_admin_to_rentauto'),
    ('20260930211500_repair_source_sync_response_payload'),
    ('20260930212000_harden_platform_admin_sync'),
    ('20260930232000_rentauto_car_activation_readiness'),
    ('20260930232100_rentauto_car_document_verification_authority'),
    ('20260930232200_rentauto_vehicle_document_storage'),
    ('20260930234000_rentauto_host_trip_notifications'),
    ('20260930235000_rentauto_host_verification_authority'),
    ('20261001010000_web_site_provider'),
    ('20261001012100_rentauto_driver_verification_authority'),
    ('20261001015000_rentauto_request_to_book'),
    ('20261001020000_web_site_uniqueness'),
    ('20261001021500_rentauto_driver_verification_reviewer_index'),
    ('20261001030000_blog_provider'),
    ('20261001040000_blog_uniqueness'),
    ('20261001050000_twitch_account_uniqueness'),
    ('20261001060000_meta_ads_provider'),
    ('20261001070000_meta_ads_uniqueness'),
    ('20261001080000_google_ads_provider'),
    ('20261001090000_google_ads_uniqueness'),
    ('20261001100000_looker_studio_provider'),
    ('20261001110000_looker_studio_uniqueness'),
    ('20261001114000_takatak_phone_first_identity_authority'),
    ('20261001114500_takatak_phone_identity_update_trigger'),
    ('20261001155500_1lv_master_bridge'),
    ('20261002180000_food_hub_schema'),
    ('20261003062000_hockey_membership_foundation'),
    ('20261003063500_hockey_parent_team_preferences'),
    ('20261003064000_hockey_membership_rls_lockdown'),
    ('20261003065000_hockey_supporter_thankyou_grants'),
    ('20261003071000_hockey_parent_event_engine'),
    ('20261003073000_hockey_google_calendar'),
    ('20261003080000_hockey_smart_departure'),
    ('20261003081500_hockey_family_team_isolation'),
    ('20261003083500_hockey_family_guardian_invites'),
    ('20261003085000_hockey_family_game_logistics'),
    ('20261003090000_hockey_family_event_rsvp'),
    ('20261003152000_ahmv_product_catalog'),
    ('20261003180000_twitch_competitor_platform'),
    ('20261003194500_ahmv_schedule_snapshot'),
    ('20261003194500_takatak_ads_foundation'),
    ('20261004020000_social_avatar_storage'),
    ('20261004190000_community_content_moderation'),
    ('20261005043500_ahmv_smart_departure_entitlement'),
    ('20261006120000_takatak_billing_invoice_requests'),
    ('20261006140000_client_stripe_connect_accounts'),
    ('20261006150000_billing_invoice_checkout_sessions'),
    ('20261007190000_customer_intelligence_foundation'),
    ('20261008090000_website_lead_attachments'),
    ('20261008153000_phone_only_profile_email'),
    ('20261009010000_growth_reputation_and_ai_credits'),
    ('20261009020000_growth_analytics_and_conversations'),
    ('20261009030000_growth_agents_and_delivery'),
    ('20261009040000_growth_agent_schedules'),
    ('20261009050000_growth_review_showcase'),
    ('20261009060000_growth_google_data_sources'),
    ('20261009070000_growth_google_business_profile'),
    ('20261009080000_growth_plan_subscriptions'),
    ('20261009090000_growth_site_domain_verification'),
    ('20261009100000_ai_provider_key_store'),
    ('20261010051000_integration_request_nonces'),
    ('20261010100000_revers_product_access'),
    ('20261016054500_knowledgeai_product_grants'),
    ('20261016094500_knowledgeai_workspace_grants'),
    ('20261020152736_takatak_inventory'),
    ('20261020154310_inventory_label_layout'),
    ('20261104080000_security_checks'),
    ('20261115120000_provider_accounts'),
    ('20261116043000_ai_file_organizer_workspace_policy'),
    ('20261116060000_ai_file_organizer_consent_gate'),
    ('20261116080000_ai_file_organizer_filing_proposals'),
    ('20261127070000_social_smartlinks'),
    ('20261127080000_member_brand_access'),
    ('20261206190000_growth_experiments_p1'),
    ('20261212141500_emploidirect_manage_employment')),
approved(name) as (values
    ('20261003062000_hockey_membership_foundation'),
    ('20261003063500_hockey_parent_team_preferences'),
    ('20261003064000_hockey_membership_rls_lockdown'),
    ('20261003065000_hockey_supporter_thankyou_grants'),
    ('20261003071000_hockey_parent_event_engine'),
    ('20261003073000_hockey_google_calendar'),
    ('20261003080000_hockey_smart_departure'),
    ('20261003081500_hockey_family_team_isolation'),
    ('20261003083500_hockey_family_guardian_invites'),
    ('20261003085000_hockey_family_game_logistics'),
    ('20261003090000_hockey_family_event_rsvp'),
    ('20261003152000_ahmv_product_catalog'),
    ('20261003194500_ahmv_schedule_snapshot'),
    ('20261003194500_takatak_ads_foundation'),
    ('20261004190000_community_content_moderation'),
    ('20261005043500_ahmv_smart_departure_entitlement'),
    ('20261006120000_takatak_billing_invoice_requests'),
    ('20261006140000_client_stripe_connect_accounts'),
    ('20261006150000_billing_invoice_checkout_sessions'),
    ('20261008090000_website_lead_attachments'),
    ('20261008153000_phone_only_profile_email'),
    ('20261009010000_growth_reputation_and_ai_credits'),
    ('20261009020000_growth_analytics_and_conversations'),
    ('20261009030000_growth_agents_and_delivery'),
    ('20261009040000_growth_agent_schedules'),
    ('20261009050000_growth_review_showcase'),
    ('20261009060000_growth_google_data_sources'),
    ('20261009070000_growth_google_business_profile'),
    ('20261009080000_growth_plan_subscriptions'),
    ('20261009090000_growth_site_domain_verification'),
    ('20261009100000_ai_provider_key_store'),
    ('20261010051000_integration_request_nonces'),
    ('20261010100000_revers_product_access'),
    ('20261206190000_growth_experiments_p1'),
    ('20261212141500_emploidirect_manage_employment')),
reconcile(name) as (values
    ('20260930164500_add_rentauto_vertical_enums'),
    ('20260930171000_create_rentauto_domain_foundation'),
    ('20260930172000_shared_auth_master_identity_bridge'),
    ('20260930173000_rentauto_account_bootstrap'),
    ('20260930174000_rentauto_marketplace_booking_core'),
    ('20260930175000_rentauto_booking_authority'),
    ('20260930180000_rentauto_operational_lifecycle'),
    ('20260930181000_rentauto_edge_only_booking_rpc'),
    ('20260930182000_rentauto_source_profile_bootstrap'),
    ('20260930183000_rentauto_stripe_checkout_authority'),
    ('20260930184000_rentauto_trip_lifecycle_tracking_authority'),
    ('20260930185000_rentauto_client_compatibility_surface'),
    ('20260930190000_rentauto_anon_schema_usage'),
    ('20260930191000_rentauto_host_verification_submission'),
    ('20260930192000_rentauto_concierge_travel_planner'),
    ('20260930193000_rentauto_host_application_workflow'),
    ('20260930205500_rentauto_rls_performance_hardening'),
    ('20260930210000_fix_rentauto_review_trip_vehicle_policy'),
    ('20260930211000_sync_platform_admin_to_rentauto'),
    ('20260930211500_repair_source_sync_response_payload'),
    ('20260930212000_harden_platform_admin_sync'),
    ('20260930232000_rentauto_car_activation_readiness'),
    ('20260930232100_rentauto_car_document_verification_authority'),
    ('20260930232200_rentauto_vehicle_document_storage'),
    ('20260930234000_rentauto_host_trip_notifications'),
    ('20260930235000_rentauto_host_verification_authority'),
    ('20261001012100_rentauto_driver_verification_authority'),
    ('20261001015000_rentauto_request_to_book'),
    ('20261001021500_rentauto_driver_verification_reviewer_index'),
    ('20261001114000_takatak_phone_first_identity_authority'),
    ('20261001114500_takatak_phone_identity_update_trigger')),
prod_only(name) as (values
    ('20260924010000_bluesky_oauth_encrypted_store'),
    ('20260924030000_google_business_independent_provider'),
    ('20261001010000_web_site_provider'),
    ('20261001020000_web_site_uniqueness'),
    ('20261001030000_blog_provider'),
    ('20261001040000_blog_uniqueness'),
    ('20261001050000_twitch_account_uniqueness'),
    ('20261001060000_meta_ads_provider'),
    ('20261001070000_meta_ads_uniqueness'),
    ('20261001080000_google_ads_provider'),
    ('20261001090000_google_ads_uniqueness'),
    ('20261001100000_looker_studio_provider'),
    ('20261001110000_looker_studio_uniqueness')),
restored(name, repo_sha256) as (values
    ('20260924010000_bluesky_oauth_encrypted_store', 'a4984ca5021d13172199b2b72211b56acb27e647ce669b0ded67a0564d0aa3e9'),
    ('20260924030000_google_business_independent_provider', '40b5b4e57a9e8e8d60070dad86cbd76bcd403908c7e2adef565681e8839d5a66'),
    ('20261001010000_web_site_provider', '005786315d1260e1d12cc743fb9db4a7077977d33d101eafd66519057f031abd'),
    ('20261001020000_web_site_uniqueness', 'c2bc0d0ba89549ace1744ee8d59a7d2c860088090e8a9df71199be2538849d46'),
    ('20261001030000_blog_provider', 'e0311223a1ab64a31929576fde72bbfb2e5c3a92c6cbc943899989c022e405fe'),
    ('20261001040000_blog_uniqueness', 'f87b9701e22ea05943a33b2ca8893903a483b912a96d23916738c77df7dd9181'),
    ('20261001050000_twitch_account_uniqueness', 'f7601e2dad506e53f44b8ab5eae6111c8d2d48213bcf133e66a65709abe42de4'),
    ('20261001060000_meta_ads_provider', 'b4c4ab2127f8e200b323b12a86d9089350c777e0acf033ebac7e56d135dda5f3'),
    ('20261001070000_meta_ads_uniqueness', 'b9cdd5bb6f2038c077d4d28b81d1bda6e3a800d580fdc1c64195bbf693fdaadf'),
    ('20261001080000_google_ads_provider', '72171375c219ee95ea4953678220ff1333eed90fbc7edc39e79d2b33121a90b2'),
    ('20261001090000_google_ads_uniqueness', '76ae1ba562c4d747857235acdf28457245ac44a043a7c9b0b2e1e7e80012f954'),
    ('20261001100000_looker_studio_provider', '38ec8a6de4856df243014605ff81f7217a2af22e6934139e5e3198cec3777298'),
    ('20261001110000_looker_studio_uniqueness', '8ae6c8b8b5624ea122f20e85c9bf3f597f52d84fceea62ae64bdadefdb058964')),
p1a_tables(name) as (values
    ('growth_experiment_approvals'),
    ('growth_experiment_assignments'),
    ('growth_experiment_audits'),
    ('growth_experiment_events'),
    ('growth_experiment_variants'),
    ('growth_experiments')),
p1a_types(name) as (values
    ('GrowthExperimentApprovalDecision'),
    ('GrowthExperimentEventType'),
    ('GrowthExperimentStatus')),
p1a_functions(sig) as (values
    ('public.growth_experiment_append_only_guard()'),
    ('public.growth_experiment_variant_immutable_guard()')),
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
  select 'repository', count(*)::text || ' production-only migration folder(s) present in prisma/migrations',
         'BLOCKER: the script stops at its "reappeared locally" guard (lines 211-216). Fix in a reviewed PR after the checksum rows below match: remove these names from KNOWN_PRODUCTION_ONLY_MIGRATIONS.'
  from restored where name is not null having count(*) > 0
  union all
  select 'ledger', p.name, 'BLOCKER: expected production-only history entry is missing'
  from prod_only p where p.name not in (select name from applied)
  union all
  select 'ledger', a.name, 'BLOCKER: applied in production but missing from the repository'
  from applied a where a.name not in (select name from repo) and a.name not in (select name from prod_only)
  union all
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
    and r.name <> '20261001155500_1lv_master_bridge' and r.name not in (select name from approved)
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
              when '20261009020000_growth_analytics_and_conversations' in (select name from approved) and '20261009020000_growth_analytics_and_conversations' not in (select name from applied)
                then 'WARNING: missing now, but created earlier in the same run by the approved pending migration 20261009020000_growth_analytics_and_conversations'
              else 'BLOCKER: missing or not uuid although 20261009020000_growth_analytics_and_conversations is recorded as applied or not approved (P1a indexes and references it)' end
  union all
  select 'dependency', 'analytics_sites.id is unique',
         case when exists (select 1 from pg_index i join pg_class c on c.oid = i.indrelid
                             join pg_attribute a on a.attrelid = c.oid and a.attnum = i.indkey[0]
                             where c.oid = to_regclass('public.analytics_sites') and i.indisunique
                               and i.indnatts = 1 and a.attname = 'id')
                then 'OK'
              when '20261009020000_growth_analytics_and_conversations' in (select name from approved) and '20261009020000_growth_analytics_and_conversations' not in (select name from applied)
                then 'WARNING: table not there yet; 20261009020000_growth_analytics_and_conversations creates it with id as primary key in the same run'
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
         case when a.name = '20261206190000_growth_experiments_p1' then 'P1a: will be applied by the reconcile apply'
              else 'approved: will be applied in the same run' end as status
  from approved a where a.name not in (select name from applied)
  union all
  select 2, 'target', '20261001155500_1lv_master_bridge',
         case when '20261001155500_1lv_master_bridge' in (select name from applied) then 'already applied in Prisma'
              when exists (select 1 from history where name in ('1lv_master_bridge', 'takatak_1lv_master_bridge_20261001155500'))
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
  from public._prisma_migrations m where m.migration_name = '20261007190000_customer_intelligence_foundation'
  union all
  select 3, 'ledger', '20261007190000_customer_intelligence_foundation', 'no row'
  where not exists (select 1 from public._prisma_migrations m where m.migration_name = '20261007190000_customer_intelligence_foundation')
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
