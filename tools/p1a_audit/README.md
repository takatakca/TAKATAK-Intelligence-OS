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

Last run: 2026-12-11 22:50 UTC by Taktak. Result: `ALL LOCAL CHECKS PASSED`.
