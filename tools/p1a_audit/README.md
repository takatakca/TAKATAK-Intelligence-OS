# tools/p1a_audit

These files generate and re-verify [`docs/sql/p1a_unblock_readonly_audit.sql`](../../docs/sql/p1a_unblock_readonly_audit.sql). That query is the read-only check described in [`docs/P1A_UNBLOCK_CHECKLIST.md`](../../docs/P1A_UNBLOCK_CHECKLIST.md).

| File | Role |
| --- | --- |
| `scaffold.sql` | Local stand-ins for the objects the migration references. For tests only; never run it on a real project. |
| `expected/*.json` | Columns, indexes, keys and policies, taken from a local database built from the migration file. |
| `gen_audit.py` | Writes the audit SQL from `expected/*.json`. |
| `run_local_test.sh` | Rebuilds `expected/`, regenerates the SQL, lints it as one read-only `SELECT`, and checks the verdicts `MATCH`, `ABSENT` and `DIVERGENT` on three throwaway databases. |

Run it with:

```sh
tools/p1a_audit/run_local_test.sh /path/to/takatak-v1/prisma/migrations/20261007190000_customer_intelligence_foundation/migration.sql
```

It needs local PostgreSQL 16+ binaries and python3. It starts and stops its own temporary cluster and never connects to a remote database.

Last run: 2026-12-11 22:40 UTC by Taktak. Result: `ALL LOCAL CHECKS PASSED`.

## P1a pre-flight and post-apply checks (added 2026-12-12 by Taktak)

| File | Role |
| --- | --- |
| `scaffold_p1a.sql` | Local stand-ins for Supabase roles and their default grants, the Prisma ledger, the Supabase migration history, the Rentauto hardening functions, and `clients`/`analytics_sites`. For tests only. |
| `expected_p1a/lists.json` | Migration lists read from takatak-v1 `main` `d8df45db`: repository folders, `APPROVED_DEPLOY_MIGRATIONS`, `RECONCILE_MIGRATIONS`, `KNOWN_PRODUCTION_ONLY_MIGRATIONS`, the 1LV target, and the SHA-256 of the 13 restored production-only files. |
| `expected_p1a/*.json` (others) | P1a objects taken from a local database built from the P1a migration file. |
| `gen_p1a_checks.py` | Writes `docs/sql/p1a_preflight_readonly.sql` and `docs/sql/p1a_postapply_verify_readonly.sql`. |
| `run_p1a_local_test.sh` | Rebuilds the expected objects, regenerates both queries, lints them, and checks the pre-flight and post-apply verdicts on throwaway databases (13 checks). |

Run it with:

```sh
tools/p1a_audit/run_p1a_local_test.sh /path/to/takatak-v1/prisma/migrations/20261206190000_growth_experiments_p1/migration.sql
```

Last run: 2026-12-12 00:04 UTC by Taktak. Result: `ALL P1a LOCAL CHECKS PASSED`.

If `main` changes the migration lists or the reconcile script, refresh `expected_p1a/lists.json` first.
