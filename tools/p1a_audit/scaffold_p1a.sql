-- Local stand-ins for testing the P1a read-only checks (test only; never run on a real project).
-- Mimics what the production checks read: Supabase roles and their default grants,
-- the Prisma ledger, the Supabase migration history, the Rentauto hardening functions,
-- and the two tables P1a depends on (clients, analytics_sites).
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN CREATE ROLE anon NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN CREATE ROLE service_role NOLOGIN; END IF;
END $$;
-- Supabase grants new public tables to these roles by default; P1a must revoke anon/authenticated.
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated, service_role;

CREATE TABLE public._prisma_migrations (
  id varchar(36) PRIMARY KEY, checksum varchar(64) NOT NULL, finished_at timestamptz,
  migration_name varchar(255) NOT NULL, logs text, rolled_back_at timestamptz,
  started_at timestamptz NOT NULL DEFAULT now(), applied_steps_count integer NOT NULL DEFAULT 0);

CREATE SCHEMA supabase_migrations;
CREATE TABLE supabase_migrations.schema_migrations (version text PRIMARY KEY, name text, statements text[]);

CREATE SCHEMA rentauto;
CREATE FUNCTION rentauto.enforce_car_activation_readiness() RETURNS trigger LANGUAGE plpgsql AS $f$
BEGIN
  IF NOT (COALESCE(rentauto.has_role('admin'::rentauto.app_role), false) OR auth.role() = 'service_role') THEN
    RAISE EXCEPTION 'denied';
  END IF;
  RETURN NEW;
END $f$;
CREATE FUNCTION rentauto.enforce_car_document_verification_authority() RETURNS trigger LANGUAGE plpgsql AS $f$
BEGIN
  IF NOT (COALESCE(rentauto.has_role('admin'::rentauto.app_role), false) OR auth.role() = 'service_role') THEN
    RAISE EXCEPTION 'denied';
  END IF;
  RETURN NEW;
END $f$;

CREATE TABLE public.clients (id uuid PRIMARY KEY);
CREATE TABLE public.analytics_sites (id uuid PRIMARY KEY, "clientId" uuid NOT NULL REFERENCES public.clients(id));
