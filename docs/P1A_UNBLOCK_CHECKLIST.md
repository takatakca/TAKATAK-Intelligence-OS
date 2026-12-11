# P1a unblock — settle `20261007190000_customer_intelligence_foundation` (checklist)

Prepared **2026-12-11 22:55 UTC by Taktak**. This checklist turns runbook §4c, step 1 ("read-only first: compare what that migration creates with what already exists in production"), into a single query whose result says which of the two allowed resolutions is safe. No agent has run it against production.

## Where things stand (re-checked 2026-12-11 22:40 UTC)

- **P1a is still not applied.** `20261206190000_growth_experiments_p1` is in `APPROVED_DEPLOY_MIGRATIONS` on takatak-v1 `main` (`d8df45db`).
- The last production reconcile run is 47788481520 (2026-12-07 09:17 UTC). There has been none since.
- That run stopped at its first guard (`scripts/reconcile-production-migrations.mjs`, "Production has incomplete Prisma migrations"). The cause is the `_prisma_migrations` row `20261007190000_customer_intelligence_foundation`, which has neither `finished_at` nor `rolled_back_at`.
- `20261007190000` itself is **not** in `APPROVED_DEPLOY_MIGRATIONS`.
- **Authority:** `docs/INSTRUCTIONS-MATT.md` §12 in takatak-v1 says "Migrations = toujours oui, ne plus jamais demander (2026-12-08)".
  - The safety rules still apply: take a verified backup first, settle only this one row, never run `--applied` in bulk, and never force `migrate deploy`.
  - This session was ordered on 2026-12-11 at 17:34 EST not to touch production. So it prepared and tested the check, and stopped there.

## Step 1 — read-only comparison (one minute, changes nothing)

1. Open the Supabase **SQL editor** of the production project `pcjfahhlozsseqqevimi`.
2. Paste [`docs/sql/p1a_unblock_readonly_audit.sql`](sql/p1a_unblock_readonly_audit.sql) and run it.

It is a single `SELECT`. It reads the system catalog and `public._prisma_migrations` only. It reads no customer row and needs no secret. It compares production with exactly what the migration creates:

| Object type | Count |
| --- | ---: |
| Tables | 5 |
| Columns | 91 |
| Indexes | 34 |
| Primary and foreign keys | 17 |
| Row-level-security flags | 5 |
| `SELECT` policies | 5 |
| Function the migration drops (must be absent) | 1 |

The first row is the verdict. The rows after it list every difference, followed by the ledger row and approximate row counts.

## Step 2 — act on the verdict (owner, after a verified backup)

| Verdict | Meaning | Allowed next step |
| --- | --- | --- |
| `MATCH` | All objects exist and are identical; the migration's work is already in production. | `npx prisma migrate resolve --applied 20261007190000_customer_intelligence_foundation`. This marks **this one migration** as applied and closes the failed attempt, so the guard passes. Run it from a trusted shell with the production URL in the environment, never in a file, issue or chat. |
| `ABSENT` | None of the objects exist. | `npx prisma migrate resolve --rolled-back 20261007190000_customer_intelligence_foundation`. The reconcile script will then see `20261007190000` as pending. It will refuse to apply it until it is added to `APPROVED_DEPLOY_MIGRATIONS` through a reviewed PR, because it would create five customer tables. |
| `DIVERGENT` | Some objects are missing or different, or production has extras. | **Resolve neither way.** Write a reviewed corrective migration from the listed differences, then re-run this check until it says `MATCH`. |

Then, per runbook §4:
1. Run **Actions → Reconcile TAKATAK production migrations** in `audit` mode on `main`; it must pass.
2. Run the P1a `apply` once.
3. Do the read-only verification in runbook §4, step 6.

## How the query was verified (2026-12-11, local only)

- Built a throwaway local PostgreSQL 16 database from the migration file. Local stand-ins supplied what the migration references: `clients`, `business_brands`, `private.has_client_access(uuid)` and the role `authenticated`.
- The expected values in the query (`tools/p1a_audit/expected/*.json`) were **generated from that database**, not typed by hand. That is why the 63-character truncated index name `customer_reservations_clientId_sourceSystem_reservationNumber_k` is exact.
- Ran `tools/p1a_audit/run_local_test.sh <migration.sql>` on three cases. All three passed:
  - **A, migration applied →** `MATCH`;
  - **B, no objects →** `ABSENT`;
  - **C, five deliberate differences →** `DIVERGENT: 5 difference(s), 5/5 tables present`, with exactly those five rows. The differences were a column type changed, an extra column, a dropped index, row-level security turned off and a dropped policy.
- **Lint:** the file is exactly one statement, with no write keyword outside comments and string literals.
- The five Prisma models in takatak-v1 `prisma/schema.prisma` map to exactly the migration's columns: 23, 24, 14, 14 and 16. No later migration touches these tables. So `MATCH` also means the code model and production agree for them.

## Limits

- Production runs PostgreSQL 17; the test ran on 16. A rendering difference in an index or key definition is possible in principle. Every `DIFFERENT` row prints the expected and the found text side by side, so a cosmetic-only difference is easy to spot before deciding.
- The query does not check grants. The runbook's post-apply verification (§4, step 6) covers the P1a tables' grants separately.
