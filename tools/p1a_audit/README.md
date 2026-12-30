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
| `expected_p1a/lists.json` | Migration lists read from takatak-v1 `main` (`4fdfd072` since 2026-12-16; `d8df45db` before): repository folders, `APPROVED_DEPLOY_MIGRATIONS`, `RECONCILE_MIGRATIONS`, `KNOWN_PRODUCTION_ONLY_MIGRATIONS`, the 1LV target, and the SHA-256 of the 13 restored production-only files. `main` `4fdfd072` adds one approved migration, `20261212141500_emploidirect_manage_employment`. |
| `extract_lists.py` | Builds a lists file from a takatak-v1 checkout. It parses the reconcile script (nothing is executed) and lists `prisma/migrations`. It reproduces the original `d8df45db` lists exactly. |
| `expected_p1a/lists_after_pr594.json` | The lists for `main` `4fdfd072` with PR #594 (head `2c1539c4`, successor of #575) merged locally, with `"gate": "restored"`. This is a simulation and was not pushed. It carries the 14 restored files of `scripts/restored-production-migrations.mjs` and their SHA-256. |
| `expected_p1a/*.json` (others) | P1a objects taken from a local database built from the P1a migration file. |
| `gen_p1a_checks.py` | With no argument, writes `docs/sql/p1a_preflight_readonly.sql` and `docs/sql/p1a_postapply_verify_readonly.sql` (main gate). With `lists_after_pr594 p1a_preflight_readonly_after_pr594.sql`, writes the pre-flight for after PR #594 is merged. |
| `run_p1a_local_test.sh` | Rebuilds the expected objects, regenerates the queries, lints them, and checks the pre-flight and post-apply verdicts on throwaway databases: 17 checks for the main-gate pre-flight and the post-apply query, and 8 for the after-#594 pre-flight. Four of them model production: the 2026-12-12 state reported in #575, and the 2026-12-16 state after the baseline resolver settled `20261007190000`, with its two rolled-back attempts. |

Run it with:

```sh
tools/p1a_audit/run_p1a_local_test.sh /path/to/takatak-v1/prisma/migrations/20261206190000_growth_experiments_p1/migration.sql
```

Last run: 2026-12-16 16:20 UTC by Taktak, with the P1a migration file of `main` `4fdfd072` (unchanged since `d8df45db`). Result: `ALL P1a LOCAL CHECKS PASSED`.

If `main` changes the migration lists or the reconcile script, refresh `expected_p1a/lists.json` first. Rebuild both lists with `extract_lists.py` when `main` or #594 changes: `python3 extract_lists.py <checkout> expected_p1a/lists.json`, and the same on a local merge of #594 into `main` for `lists_after_pr594.json`.

## Offline regression tests

Run `python3 tools/p1a_audit/test_fixtures.py -v` from the repository root
with Python 3 and Git. The tests create a temporary checkout with synthetic
migration metadata, exercise both ledger formats, check that a missing restored
migration is rejected, and reproduce the four SQL snapshots byte for byte.
They never connect to a database or execute the fixture JavaScript.

This repository contains planning material and verification tools. The runtime
lives in takatak-v1. Use the two PostgreSQL scripts above with the corresponding
V1 migrations for database behavior. The offline suite cannot certify a live
database or a deployed revision.
