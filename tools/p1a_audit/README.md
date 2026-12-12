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
| `expected_p1a/lists_after_pr575.json` | The same lists at takatak-v1 PR #575 head `b07968b0`, with `"gate": "restored"`. Instead of the production-only list, it carries the 14 restored files of `scripts/restored-production-migrations.mjs` and their SHA-256. Built from `lists.json` after checking that the only repository change is the added `20261201010000_workspace_files` folder, that the 13 checksums are unchanged, and that the approved, reconcile and target lists are unchanged. |
| `expected_p1a/*.json` (others) | P1a objects taken from a local database built from the P1a migration file. |
| `gen_p1a_checks.py` | With no argument, writes `docs/sql/p1a_preflight_readonly.sql` and `docs/sql/p1a_postapply_verify_readonly.sql` (main gate). With `lists_after_pr575 p1a_preflight_readonly_after_pr575.sql`, writes the pre-flight for after PR #575 is merged. |
| `run_p1a_local_test.sh` | Rebuilds the expected objects, regenerates the queries, lints them, and checks the pre-flight and post-apply verdicts on throwaway databases: 16 checks for the main-gate pre-flight and the post-apply query (three of them cover the production state described in #575, including its two rolled-back attempts of `20261007190000`), and 7 for the after-#575 pre-flight. |

Run it with:

```sh
tools/p1a_audit/run_p1a_local_test.sh /path/to/takatak-v1/prisma/migrations/20261206190000_growth_experiments_p1/migration.sql
```

Last run: 2026-12-12 05:58 UTC by Taktak, with the P1a migration file of PR #575 head `b07968b0` (unchanged from `main`). Result: `ALL P1a LOCAL CHECKS PASSED`.

If `main` changes the migration lists or the reconcile script, refresh `expected_p1a/lists.json` first. If #575 changes before it is merged, rebuild `lists_after_pr575.json` from its new head.
