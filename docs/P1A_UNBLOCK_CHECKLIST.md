# P1a unblock — settle `20261007190000_customer_intelligence_foundation` (checklist)

Prepared **2026-12-11 22:42 UTC by Taktak**; latest update 2026-12-16 16:30 UTC (row settled, see below). This checklist turns runbook §4c, step 1 ("read-only first: compare what that migration creates with what already exists in production"), into a single query whose result says which of the two allowed resolutions is safe. No agent has run it against production.

## Where things stand (re-checked 2026-12-11 22:40 UTC)

- **P1a is still not applied.** `20261206190000_growth_experiments_p1` is in `APPROVED_DEPLOY_MIGRATIONS` on takatak-v1 `main` (`d8df45db`).
- The last production reconcile run is 47788481520 (2026-12-07 09:17 UTC). There has been none since.
- That run stopped at its first guard (`scripts/reconcile-production-migrations.mjs`, "Production has incomplete Prisma migrations"). The cause is the `_prisma_migrations` row `20261007190000_customer_intelligence_foundation`, which has neither `finished_at` nor `rolled_back_at`.
- `20261007190000` itself is **not** in `APPROVED_DEPLOY_MIGRATIONS`.
- **Authority:** `docs/INSTRUCTIONS-MATT.md` §12 in takatak-v1 says "Migrations = toujours oui, ne plus jamais demander (2026-12-08)".
  - The safety rules still apply: take a verified backup first, settle only this one row, never run `--applied` in bulk, and never force `migrate deploy`.
  - This session was ordered on 2026-12-11 at 17:34 EST not to touch production. So it prepared and tested the check, and stopped there.

## Update 2026-12-16 16:30 UTC (Taktak) — the `20261007190000` row is settled; one repository blocker is left

**The stuck row is settled.** takatak-v1 PR #598 (merged 2026-12-13 04:55 UTC) fixed the one-shot workflow "Resolve TAKATAK customer intelligence baseline" (`.github/workflows/resolve-customer-intelligence-baseline.yml`). The merge triggered it right away (run 49069017410). Its log says:
- "Fingerprint matches exactly; resolving only 20261007190000_customer_intelligence_foundation."
- "Migration 20261007190000_customer_intelligence_foundation marked as applied."
- "BASELINE PASS. No migration SQL or EMPLOIDIRECT enum was applied."

A second run on 2026-12-14 (49291628951) logged "Already reconciled; fingerprint still matches." No production reconcile run has happened since 2026-12-12 20:56 UTC (49025229024, stopped by a guard).

**What is left for P1a** (re-checked on takatak-v1 `main` `4fdfd072`):
- **Repository gate.** `main` still has `KNOWN_PRODUCTION_ONLY_MIGRATIONS` together with the 13 restored folders. `20261201010000_workspace_files` is applied in production but has no folder on `main`. The next audit stops at both.
- **The fix is draft PR #594**, successor of #575 (`fix/restore-migrations-575-main-9ab5e0cc`, head `2c1539c4`).
  - Its restored-list module and `workspace_files` file are identical to #575's.
  - It keeps the EMPLOIDIRECT approval that `main` added.
  - GitHub reports it `mergeable=clean` against `main`, and its exact-head CI is green (12-13). The PR is still a draft.
- **Checked here on 2026-12-16, without production access:**
  - #594 merges into `main` `4fdfd072` without conflict (local merge, not pushed).
  - On that merge, `verify-production-migration-normalization.mjs` passes and both scripts pass `node --check`.
  - The P1a migration file is unchanged since `d8df45db`.
- **What merging #594 triggers.** Merging it starts the production reconcile workflow in **audit** mode only (push trigger). Applying the train needs a manual `workflow_dispatch` with `apply=true` and the project ref typed in.
- **The apply train now holds two approved migrations:** `20261206190000_growth_experiments_p1` and `20261212141500_emploidirect_manage_employment`. The resolver did not apply the second one.

**Which pre-flight to run now.** Both are read-only, regenerated from `main` `4fdfd072` with [`tools/p1a_audit/extract_lists.py`](../tools/p1a_audit/extract_lists.py). The extractor reproduces the old `d8df45db` lists exactly.

| takatak-v1 `main` | File | Expected on today's production |
| --- | --- | --- |
| Before #594 is merged | [`docs/sql/p1a_preflight_readonly.sql`](sql/p1a_preflight_readonly.sql) | `NOT READY: 2 blocker(s)`: the 13 folders, and `workspace_files` applied but missing from the repository |
| After #594 is merged | [`docs/sql/p1a_preflight_readonly_after_pr594.sql`](sql/p1a_preflight_readonly_after_pr594.sql) | `READY` if the 14 checksums match, as #575's author reported on 12-12 |

These replace `p1a_preflight_readonly_after_pr575.sql`, which was removed because #594 supersedes #575. Local tests: 25 checks pass. They include today's production state as reported in the notes: the row settled, two older rolled-back attempts, and `workspace_files` applied. That state gives 2 blockers on the main gate and `READY` on the #594 gate.

**Order, updated** (owner, or a session allowed to change production):
1. Mark #594 ready and merge it.
2. Run the after-#594 pre-flight. It must say `READY`, and the automatic audit must pass.
3. Dispatch the reconcile workflow with `apply=true`, after a verified backup.
4. Run [`p1a_postapply_verify_readonly.sql`](sql/p1a_postapply_verify_readonly.sql). It must say `VERIFIED`.
5. Merge #554.

## Update 2026-12-12 05:03 UTC (Taktak) — takatak-v1 PR #575 handles the second blocker; which pre-flight to run

**A new draft PR deals with the second blocker described in the 00:06 update below.** takatak-v1 PR #575 (`fix/verify-restored-migration-checksums-20261211`, head `b07968b0`) was opened on 2026-12-12 at 04:55 UTC by another agent. It is not merged.
- It replaces `KNOWN_PRODUCTION_ONLY_MIGRATIONS` with `scripts/restored-production-migrations.mjs`. Each of 14 restored files must now have exactly one finished Prisma row, and that row's checksum must equal the SHA-256 of the file. This is stricter than item 2 of the 00:06 update (removing the 13 names), and it replaces that item.
- It also restores `prisma/migrations/20261201010000_workspace_files/migration.sql`. The file (blob `39ef3f0d`) comes from commit `c2209a2c` (2026-12-05), which never reached `main`. Production has this migration applied, but `main` has no file for it. This 14th item could not be seen from here without production access.
- Its description reports a read-only production check made on 2026-12-11 at 23:51 EST:
  - four blockers;
  - a structural match for `20261007190000`: 5 tables, 91 columns, 34 indexes, 17 keys, row-level security and 5 policies. These are exactly the counts that [`p1a_unblock_readonly_audit.sql`](sql/p1a_unblock_readonly_audit.sql) expects for `MATCH`.
  - These figures come from that agent. This session ran nothing in production.

**Independent check of #575 here** (repository only, no production access):
- `node scripts/verify-production-migration-normalization.mjs` passes on `b07968b0`. `node --check` passes for both changed scripts.
- The SHA-256 of the 13 restored files is identical to the values recorded from `main` `d8df45db` in `tools/p1a_audit/expected_p1a/lists.json`. For `workspace_files` it is `2e2a92dc…`, the value the PR's own test asserts.
- No other migration on `main` creates `workspace_files`, and `prisma/schema.prisma` has no model for it. Restoring the file brings the history in line with production. A new database built from `main` would now also get the table: the migration is additive, turns row-level security on, and guards its storage bucket insert with `IF EXISTS`.
- `APPROVED_DEPLOY_MIGRATIONS`, `RECONCILE_MIGRATIONS` and the 1LV target are unchanged. No reference to `KNOWN_PRODUCTION_ONLY_MIGRATIONS` remains.

**Which pre-flight to run.** Both files are one read-only `SELECT`.

| takatak-v1 `main` | File | Expected today |
| --- | --- | --- |
| Before #575 is merged | [`docs/sql/p1a_preflight_readonly.sql`](sql/p1a_preflight_readonly.sql) | `NOT READY: 4 blocker(s)`: the unfinished row, the 13 folders, `workspace_files` applied but missing from the repository, and `20261007190000` pending without approval. This corrects the 3 expected in the 00:06 update. |
| After #575 is merged | [`docs/sql/p1a_preflight_readonly_after_pr575.sql`](sql/p1a_preflight_readonly_after_pr575.sql) | `NOT READY: 2 blocker(s)` until the `20261007190000` row is settled, then `READY` if nothing else changed. |

The after-#575 file applies the PR's rule: one blocker per restored file without exactly one finished row or with a different checksum, plus every applied migration missing from the repository. It was tested locally with `tools/p1a_audit/run_p1a_local_test.sh`, which covers these cases:

| Case | Result |
| --- | --- |
| Settled ledger | `READY`, with 14 `MATCH` checksum rows |
| Production as #575 describes it | 2 blockers |
| One checksum different | 1 blocker |
| Two finished rows for one restored file | 1 blocker |
| A restored row missing | 2 blockers (it is also pending without approval) |
| An applied migration absent from the repository | 1 blocker |

The same harness confirms the 4 blockers for the main gate on the production state #575 describes.

**Confirmed 2026-12-12 05:56 UTC.** #575's exact-head CI is green: run 48933403340 on `b07968b0`. The PR author re-ran its read-only pre-flight with the branch's 149 folders and reported (comment of 05:06 UTC):
- all 14 checksums match single finished entries;
- the four findings on `main` drop to two on the branch, both for `20261007190000`: the unfinished entry and the pending migration. These are the counts our two files expect.
- The production ledger has three rows for `20261007190000`: two older attempts that were rolled back, and a third attempt from 2026-11-21 06:58:16 UTC with both `finished_at` and `rolled_back_at` empty. Only that third row is the blocker. Both pre-flight files now list every ledger row of `20261007190000` with its start time, oldest first (fixed 05:58 UTC). Before, they showed only one of the three, chosen arbitrarily, which could have been a rolled-back attempt.
- Before settling it, they ask the operator to prove a restore on a separate instance and to review the history. The full reconcile audit must then pass on the approved SHA.

**Order, updated** (owner, or Taktak in a session allowed to act):
1. Merge #575 once its exact-head CI is green.
2. Settle the `20261007190000` row as the `MATCH` verdict says (`--applied`), after a verified backup.
3. Run the after-#575 pre-flight. It must say `READY`.
4. Run the reconcile audit, then the apply, then the post-apply check.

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
