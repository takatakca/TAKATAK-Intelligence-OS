-- Minimal local stand-ins for objects the migration references (test only, never production)
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF; END $$;
CREATE SCHEMA IF NOT EXISTS private;
CREATE OR REPLACE FUNCTION private.has_client_access(uuid) RETURNS boolean LANGUAGE sql STABLE AS 'SELECT true';
CREATE TABLE public.clients (id uuid PRIMARY KEY);
CREATE TABLE public.business_brands (id uuid PRIMARY KEY);
CREATE TABLE public._prisma_migrations (
  id varchar(36) PRIMARY KEY, checksum varchar(64) NOT NULL, finished_at timestamptz,
  migration_name varchar(255) NOT NULL, logs text, rolled_back_at timestamptz,
  started_at timestamptz NOT NULL DEFAULT now(), applied_steps_count integer NOT NULL DEFAULT 0);
