# P1a unblock — settle `20261007190000_customer_intelligence_foundation` (checklist)

Prepared **2026-12-11 22:42 UTC by Taktak**. This checklist turns runbook §4c, step 1 ("read-only first: compare what that migration creates with what already exists in production"), into a single query whose result says which of the two allowed resolutions is safe. No agent has run it against production.

## Where things stand (re-checked 2026-12-11 22:40 UTC)

- **P1a is still not applied.** `20261206190000_growth_experiments_p1` is in `APPROVED_DEPLOY_MIGRATIONS` on takatak-v1 `main` (`d8df45db`).
- The last production reconcile run is 47788481520 (2026-12-07 09:17 UTC). There has been none since.
- That run stopped at its first guard (`scripts/reconcile-production-migrations.mjs`, "Production has incomplete Prisma migrations"). The cause is the `_prisma_migrations` row `20261007190000_customer_intelligence_foundation`, which has neither `finished_at` nor `rolled_back_at`.
- `20261007190000` itself is **not** in `APPROVED_DEPLOY_MIGRATIONS`.
- **Authority:** `docs/INSTRUCTIONS-MATT.md` §12 in takatak-v1 says "Migrations = toujours oui, ne plus jamais demander (2026-12-08)".
  - The safety rules still apply: take a verified backup first, settle only this one row, never run `--applied` in bulk, and never force `migrate deploy`.
  - This session was ordered on 2026-12-11 at 17:34 EST not to touch production. So it prepared and tested the check, and stopped there.

## Update 2026-12-12 00:06 UTC (Taktak) — a second, hidden blocker, and a full pre-flight

**A second blocker sits right behind the stuck row.** Settling `20261007190000` is not enough on its own. In `scripts/reconcile-production-migrations.mjs` at `main` `d8df45db`:
- The guard that stopped run 47788481520 (line 195, "incomplete Prisma migrations") runs first.
- The guard right after it (lines 211–216) fails if any name in `KNOWN_PRODUCTION_ONLY_MIGRATIONS` (lines 53–67) also exists as a folder in `prisma/migrations`. Its message is "A production-only migration file reappeared locally. Verify its original checksum before removing the exception".
- **All 13 of those names exist as folders on `main`.** All 13 were added on 2026-10-07 by commit `5d3d33a1` ("connected socials").
- This guard runs before the `audit` exit. So the very next audit or apply will stop there, and P1a cannot be applied until it is fixed.
- No run has ever reached this guard, so it is not in any earlier note.

**The fix is a small change to the gate script, made in a reviewed PR.** It is not done here, because it is a code change to a safety-critical script.
1. Run the pre-flight below. Its `checksum` rows compare each of the 13 production ledger checksums with the SHA-256 of the repository file.
2. If **all 13 say `MATCH`**, the restored files are the originals. Remove those 13 names from `KNOWN_PRODUCTION_ONLY_MIGRATIONS` in a reviewed PR, with exact-head CI green.
3. If any says `MISMATCH` or `NO APPLIED ROW`, stop and investigate before changing anything.

**One apply runs the whole pending approved train, not P1a alone.** The script applies every migration in `APPROVED_DEPLOY_MIGRATIONS` that is still pending: 34 are listed at `d8df45db`. The pre-flight lists exactly which ones are pending in production (`approved pending` rows). For example, if `20261009020000_growth_analytics_and_conversations` is pending, it creates `analytics_sites` in the same run, before P1a needs it.

### Step 0 — pre-flight (read-only, before anything else)

Paste [`docs/sql/p1a_preflight_readonly.sql`](sql/p1a_preflight_readonly.sql) into the Supabase SQL editor of `pcjfahhlozsseqqevimi`. It is one `SELECT`, and it changes nothing. It shows every guard the reconcile script checks, in the order the script runs them:

| Check | What it looks at |
| --- | --- |
| Stuck rows | Unfinished ledger rows |
| Restored folders | The 13 folders, with their checksum rows |
| Production-only entries | Production-only entries missing from the ledger |
| Unknown applied rows | Applied rows that are not in the repository |
| Supabase history | Hotfix and reconcile names in the Supabase history (by name only; the script also compares the SQL text) |
| Rentauto hardening | The two Rentauto hardening functions |
| Unapproved pending | Pending migrations that are not approved |
| P1a dependencies | `clients`, and `analytics_sites` with a unique `id` |
| Name collisions | Any P1a table, type, function or index that already exists |

The first row is the verdict, `READY` or `NOT READY: n blocker(s)`. With the stuck row and the 13 folders, expect `NOT READY: 3 blocker(s)` today:
- the unfinished row;
- `20261007190000` counted as pending and not approved;
- the restored folders.

### Step 4 — after the apply: verification (read-only)

Paste [`docs/sql/p1a_postapply_verify_readonly.sql`](sql/p1a_postapply_verify_readonly.sql). It checks runbook §4, step 6 against a database built from the P1a migration file:
- the 6 tables exist, with row-level security on;
- **no** `anon`, `authenticated` or `PUBLIC` access remains (Supabase grants new tables to them by default, and the migration revokes it);
- no policy exists on these tables;
- all 65 columns, 23 indexes (including `analytics_sites_id_clientId_key`) and 35 keys and checks match;
- the 3 enums, 3 triggers and 2 guard functions exist, and `PUBLIC` cannot execute the functions;
- the ledger row exists.

The first row says `VERIFIED` or `PROBLEMS: n`.

**How both were verified (local, 2026-12-12):** `tools/p1a_audit/run_p1a_local_test.sh <P1a migration.sql>` builds a local database that stands in for Supabase (roles, default grants, Prisma ledger, Supabase history, Rentauto functions). All 13 checks passed (`ALL P1a LOCAL CHECKS PASSED`):

| Query | Case | Verdict |
| --- | --- | --- |
| Pre-flight | Settled ledger | `NOT READY: 1 blocker(s)` (the restored folders), with 13 `MATCH` checksum rows |
| Pre-flight | Stuck row | 3 blockers |
| Pre-flight | Existing P1a table | 2 blockers |
| Pre-flight | `analytics_sites` missing though its migration is recorded | 3 blockers |
| Pre-flight | `analytics_sites` created by an approved pending migration in the same run | 2 warnings, no extra blocker |
| Pre-flight | Unapproved pending migration | 2 blockers |
| Post-apply | Migration applied | `VERIFIED` |
| Post-apply | Grant to `authenticated`, row-level security off, dropped index, added policy (four separate cases) | `PROBLEMS: 1 difference(s)` each |

Both files passed the one-statement, no-write-keyword lint.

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
