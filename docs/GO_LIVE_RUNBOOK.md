# Go-live runbook — TAKATAK V1 (Intelligence OS slices)

Prepared 2026-12-06 by **Taktak**. Names only: no secret value, token, password or database URL belongs in this public repository, in an issue, or on the agent board.

## 0. Current verified state (re-checked 2026-12-16 16:25 UTC, Taktak)

| Item | Value | Evidence |
| --- | --- | --- |
| V1 `main` | `4fdfd0723b57751f3cc34d5e787a557bf2860827` (#659, 16:06 UTC). Many merges since 2026-12-12, by Matt's other agents. | GitHub API |
| Served release | `2edf5a30` (#656, 15:27 UTC). A Coolify production deploy of `4fdfd072` was in progress at 16:25 UTC (run 49843500974, step "Follow Coolify deployment UUID to terminal state"). | `/api/release` 200; GUARDIAN 49844926512 (16:21 UTC): 11/11; `/api/health/ready` 200 |
| Deploy validation fix (was #553) | #553 was closed without merge on 2026-12-16 at 16:13 UTC. It is superseded by draft #578, which contains its head plus an opt-in and fresh-SHA guard; #578 is `dirty`. The selection fix itself reached `main` separately through #643 (merged 12:35 UTC). | PR API |
| Health-check fix #572 | Merged 2026-12-15 07:10 UTC. Still open from the memo: the owner checks Coolify's own health-check setting. | PR API; [decision memo](decisions/2026-12-11_PR572_HEALTHCHECK_DECISION.md) |
| Row `20261007190000` | **Settled.** The baseline resolver checked the exact schema fingerprint and marked only this migration applied on 2026-12-13 at 04:55 UTC (run 49069017410). A run on 2026-12-14 (49291628951) logged "Already reconciled". | Actions logs |
| P1a migration `20261206190000_growth_experiments_p1` | **Not applied.** The repository gate still blocks it: 13 production-only folders, plus `workspace_files` applied but missing. The fix is draft **#594** (successor of #575): CI green, `mergeable=clean`, and it merges cleanly into `4fdfd072` with its verification passing (local simulation). Read-only pre-flights are regenerated for today's `main`: expect `NOT READY: 2` before #594 and `READY` after it ([checklist](P1A_UNBLOCK_CHECKLIST.md)). | Local tests 25/25 |
| EMPLOIDIRECT migration | `20261212141500_emploidirect_manage_employment` is approved on `main` and still pending in production. It will run in the same apply train as P1a. | reconcile script; resolver log |
| P1b + P2a | **Draft #554**: the WORKLOG-only conflict was resolved on 2026-12-16 by merging `main` (no force-push, code unchanged), new head `2bf34a2a`, `mergeable=clean`. Its exact-head CI was running at 16:25 UTC. | PR API |
| P2 | Unchanged. The counsel package is ready ([`P2_COUNSEL_PACKAGE.md`](P2_COUNSEL_PACKAGE.md)); decision `c21b8869` is not confirmed by Matt. | — |
| Old site (takatak repo `7e97878`) | `/signup/` → `https://takatak.ca/register` (200), re-verified at 16:26 UTC. | Firecrawl, no cache |

Order of operations (owner, or a session allowed to change production — this session is not):
1. Mark #594 ready and merge it. This also starts an automatic production **audit** (read-only).
2. Run `docs/sql/p1a_preflight_readonly_after_pr594.sql`. It must say `READY`.
3. Dispatch "Reconcile TAKATAK production migrations" with `apply=true`, after a verified backup. This applies P1a and EMPLOIDIRECT.
4. Run `docs/sql/p1a_postapply_verify_readonly.sql`. It must say `VERIFIED`.
5. Merge #554 once its exact-head CI is green (flag OFF), then set `TAKATAK_EXPERIMENTS_MANAGER=on` and verify it (§5).
6. Get the P2 counsel review before any enrolment.
7. Separate owner decision: #578 (deploy opt-in and fresh-SHA guard, `dirty`).

## 0 (2026-12-11, historical). Verified state (re-checked 2026-12-11 22:40 UTC, Taktak)

| Item | Value | Evidence |
| --- | --- | --- |
| V1 `main` | `d8df45db7059afe4b257b29bb9b797d7f353ed0c`. The only changes since `a6b859ba` are docs: #571 `docs/INSTRUCTIONS-MATT.md` and #568 (newbuy). | GitHub API |
| Served release | `d8df45db…` = `main` | GUARDIAN 48890609173 (22:36 UTC): 11/11 checks. `/api/health/ready` returned 200 `{"ok":true}` twice, about one minute apart (22:37–22:38 UTC). |
| Availability incident, 2026-12-10/11 | Intermittent 503s and connection timeouts, about 17:00 Z → 05:45 Z. The site has been clean since the redeploy around 08:30 Z. The cause is not established. | Canonical note: takatak-v1 PR #567. Health-check fix: draft PR #572 (liveness-only, CI green). Supabase side clean: [`docs/incidents/2026-12-11_supabase-side-evidence.md`](incidents/2026-12-11_supabase-side-evidence.md). |
| Health-check fix #572 (decision) | CI green on `a9174633` (CI 48876756517, Coolify image 48876756534), `mergeable=clean`, not merged. Analysis and recommendation (merge after #553, with a verification and rollback plan): [`docs/decisions/2026-12-11_PR572_HEALTHCHECK_DECISION.md`](decisions/2026-12-11_PR572_HEALTHCHECK_DECISION.md). | PR API; local test `tools/pr572_healthcheck/run.sh` (7/7) |
| P2 counsel package | Ready for Matt to send himself (not sent): facts, data, hosting (`eu-west-1`), consent text v1, retention, privacy-page gaps and 11 questions for counsel. The P2 decision `c21b8869` is still NOT confirmed by Matt. [`docs/P2_COUNSEL_PACKAGE.md`](P2_COUNSEL_PACKAGE.md) | Supabase project list; https://takatak.ca/privacy read 2026-12-11 |
| Automatic deploy fix | **PR #553**: CI was green on `ea1bd903`. Merging #571/#568 into `main` created a WORKLOG-only conflict. It was resolved on 2026-12-11 by merging `main` into the branch, with no force-push and no code change. The new head is `90d8d1f1`, `mergeable=clean`; exact-head CI is **green** (run 48891620365). | PR API |
| P1a migration `20261206190000_growth_experiments_p1` | **Still not applied.** It is blocked by the unfinished row `20261007190000_customer_intelligence_foundation` (§4c). There has been no reconcile run since 47788481520 (2026-12-07). A read-only check that decides between `--applied` and `--rolled-back` was prepared and tested locally (not run in production): [`docs/P1A_UNBLOCK_CHECKLIST.md`](P1A_UNBLOCK_CHECKLIST.md). **Second blocker found 2026-12-12:** the 13 `KNOWN_PRODUCTION_ONLY_MIGRATIONS` exist as folders on `main` (commit `5d3d33a1`), so the script's "reappeared locally" guard (lines 211–216) will stop the next audit. A gate-script PR is needed after a checksum check; the read-only pre-flight and post-apply queries are in the checklist. **2026-12-12 05:03 UTC:** draft PR #575 (head `b07968b0`, another agent) is that gate-script PR. It checks 14 restored files against the Prisma checksums, the 13 plus `20261201010000_workspace_files`, which is applied in production but missing from `main`. It was cross-checked here without production access. The pre-flight to run after it merges is `docs/sql/p1a_preflight_readonly_after_pr575.sql`. | Actions API; local test `tools/p1a_audit/run_local_test.sh` |
| P1b + P2a | **Draft PR #554**, flag OFF. It had the same WORKLOG-only conflict, resolved the same way on 2026-12-11. The new head is `0151e677`, `mergeable=clean`; exact-head CI is **green** (run 48891624137). | PR API |
| Old site (takatak repo `11f0aa6`) | `/signup/` → `takatak.ca/register` and `/invoices/` → `takatak.ca/login?next=%2Fdashboard%2Finvoices`, re-verified 22:37–22:38 UTC. All 7 redirects were verified on 2026-12-09/10. | Firecrawl, no cache |
| Authority | `docs/INSTRUCTIONS-MATT.md` (takatak-v1, merged 2026-12-11): §1 says Taktak merges green PRs and redeploys fixes without asking; §12 says "Migrations = toujours oui". RESET, payments and external sends stay Matt's, item by item. This session was ordered not to touch production or deploy (2026-12-11 17:34 EST). | takatak-v1 `docs/INSTRUCTIONS-MATT.md` |

Order of operations (owner, or Taktak under INSTRUCTIONS-MATT §1/§12 in a session allowed to act):
1. Merge #553: the exact-head CI on `90d8d1f1` is green (run 48891620365).
2. Merge #575 (restored-migration checksums) once its exact-head CI is green.
3. Settle the `20261007190000` row as the read-only verdict says, after a verified backup. #575 reports a structural `MATCH`, which means `--applied`.
4. Run the after-#575 pre-flight (`READY`), then audit, then apply P1a, then the post-apply check.
5. Merge #554 instead of #534+#535.
6. Set `TAKATAK_EXPERIMENTS_MANAGER=on` and verify it (§5).
7. Get the P2 counsel review before any enrolment.

## 0-bis. Verified state (historical) (re-checked 2026-12-09 13:50 UTC, Taktak)

| Item | Value | Evidence |
| --- | --- | --- |
| V1 `main` | `a6b859bab9e5d8e997c9c4648c92fce44ff6f1f1` (docs-only #549) | GitHub API |
| Served release | `a6b859ba…` = `main` | GUARDIAN 48312520800 (13:27 UTC): 11/11 checks, `apex_release` = `a6b859ba…`; `/api/health/ready` 200 `{"ok":true}` at 13:50 UTC |
| Automatic deploy | Works, but shows false reds: duplicate `workflow_run` copies (67–123 per SHA) make the guard read a `skipped` validation copy, and superseded CI runs fail with "Main has moved since CI". **Fix: PR takatak-v1#553** (open, CI green, not merged — owner) | runs 48165209690, 48064780361 |
| P1a migration `20261206190000_growth_experiments_p1` | **Still not applied.** Last production reconcile 47788481520 (2026-12-07 09:17 UTC) stops on the unfinished row `20261007190000_customer_intelligence_foundation` (§4c). No run since. | Actions API |
| P1b + P2a | #534 / #535 drafts are stacked on the merged #533 branch (40 commits behind `main`). Their two feature commits re-apply on current `main` **with no code conflict**: **draft PR takatak-v1#554** (flag `TAKATAK_EXPERIMENTS_MANAGER` OFF). #534/#535 left open. | local cherry-pick; PR #554 exact-head CI `linux-quality-and-artifact` **success** on `451e64a2` |
| Old site (takatak repo `ceaced7`) | 7/7 redirects to takatak.ca verified 2026-12-09 08:15–10:21 UTC | Firecrawl, no cache |

Owner order of operations, unchanged in substance: (1) review/merge #553; (2) settle the `20261007190000` row after a verified backup (§4c); (3) audit, then apply P1a; (4) merge #554 instead of #534+#535; (5) set `TAKATAK_EXPERIMENTS_MANAGER=on` and verify (§5); (6) P2 counsel review before any enrolment (row 8).

## 1. Verified live state (historical) (re-checked 2026-12-07 03:12 UTC)

| Item | Value | Evidence |
| --- | --- | --- |
| V1 `main` | `75a033bdd99ef814f2136ad6d20553c3481ec29c` (PR #533 squash-merged 2026-12-07 01:40 UTC) | GitHub API |
| Served release (`X-TAKATAK-Release`) | `75a033bdd99ef814f2136ad6d20553c3481ec29c` = `main` | GET `/api/health/ready` 03:12 UTC: `X-TAKATAK-Release` and `X-TAKATAK-Revision` = `75a033bd…`, body `{"ok":true,"checks":{"process":"ok","database":"ok","supabase":"ok"}}` |
| P0 experiment policy (#518, `bda69652`) | **Served** (ancestor of `75a033bd`) | same check; default-OFF helper, no route |
| P1a schema — PR #533 | **Merged**, **not applied** (see §4) | exact-head CI green (run 47720709996, 4/4 checks) |
| P1b manager — draft PR #534 (on #533) | Not merged, flag off | head `e0a9fb2d`, exact-head CI green (47705117602) |
| Lifecycle (approve/launch/pause/resume/complete) — draft PR #535 (on #534) | Not merged, flag off | CI green on `d37cd6e4` (47711178544); final head `0d96a7fc` is a WORKLOG-only change |
| Other open V1 PRs | #531 (finalization notes), #519 (workspace files, owner-gated migration) | not touched |

How the release is verified (correction 2026-12-07): `X-TAKATAK-Release` is set ONLY on `/api/health/ready` (from the `SOURCE_COMMIT` environment variable, a full 40-hex SHA) and on `/api/health` (from the `BUILD_ID` file, `ci-<sha>` or `staging-<sha>`). It is NEVER set on the homepage or any other page — a missing header on `/` proves nothing. In Coolify builds `/api/health` emits no header (no `BUILD_ID` file); verify via `/api/health/ready` only.

Deploy timing: the webhook deployment of `75a033bd` took 31m 01s (21:08–21:39 EST); the GitHub deploy workflow's 6-minute wait is too short for a full build, so run #1257 failed even though the deploy succeeded. A second API deployment of the same SHA finished 02:58 UTC. The deploy workflow's wait window needs lengthening.

## 2. Owner action A — automatic deploy from GitHub (Matt)

The workflow `.github/workflows/coolify-production-deploy.yml` runs after green CI on a push to `main`. It reads two **environment secrets** and refuses to run without them (fail-closed, no fallback).

Where to set them: GitHub → `takatakca/takatak-v1` → **Settings → Environments → `production` → Environment secrets → Add secret**. Set them on the `production` environment, not as repository secrets: the job declares `environment: production`.

| Secret name | What it must contain | Guard in the workflow |
| --- | --- | --- |
| `COOLIFY_TAKATAK_DEPLOY_WEBHOOK` | The deploy webhook URL that Coolify shows for the takatak.ca application (Coolify application UUID confirmed live 2026-12-06: `cu7j0hwri5jmgri2gozfqc6v`; the `lt05flq7furdzxfqtmfmujek` reference in V1 `docs/DEPLOYMENT.md` is stale, 2026-11-07) | Must start with `https://coolify.takatak.ca/api/v1/deploy`, otherwise the job stops |
| `COOLIFY_TAKATAK_API_TOKEN` | A Coolify API token allowed to deploy that application, created in Coolify's API token settings (token `github-takatak-v1-deploy`, app-scoped Deploy+Read, created 2026-12-06, **expires 2027-01-05** — renew or replace before then) | Sent as `Authorization: Bearer …`; never printed |

Verification after setting them (no new code needed):
1. The next push to `main` (or re-run the latest failed `TAKATAK Coolify production deploy` run) should pass the step "Request Coolify deploy from exact main source".
2. The workflow then polls readiness until `X-TAKATAK-Release` equals the CI-verified SHA.
3. Independent check: dispatch `GUARDIAN public smoke` and confirm `apex_release` shows the expected `main` SHA.

Until then, a release only goes live if someone deploys from Coolify by hand, and an agent cannot do it from a session that has no browser.

## 3. CI triage on `75a033bd`

| Failing check | Cause (from the logs) | New with #518? | Owner of the fix |
| --- | --- | --- | --- |
| TAKATAK Coolify production deploy | Run #1257: the deploy request succeeded ("Coolify deploy queued"), but the 6-minute readiness wait expired before the 31-minute build finished. The deploy itself succeeded (live verified §1). The wait window is too short. | No | V1 session (lengthen the wait) |
| Reconcile production migrations (apply/audit) | `connect ENETUNREACH …:5432` — the runner resolves the production database host to IPv6 and has no IPv6 route. Runs #32, #33, #34 failed identically before any SQL. See §4. | No | V1 session (force IPv4, §4) |
| Reconcile staging migrations (audit) | Resolved: the stale `20261201010000_workspace_files` record was deleted from staging 2026-12-06 19:11–19:15 EST (verified 0 rows); the audit is green on `75a033bd` (run 47734977186). | No | done |

CI is green on `75a033bd` (run #2014). GUARDIAN was last green on `3af9ba0d` (run 47710757033); the live release is verified directly via `/api/health/ready` (§1).

## 4. Owner action B — P1a migration (PR #533, merged)

The migration is **source-only**. Never add it to the approved list or run `apply` without Matt's explicit authorization and a verified protected backup (the same rule as #519).

Status 2026-12-07: Matt authorized P1a on 2026-12-06. The approval is in code (commit `8a694cc6`, `20261206190000_growth_experiments_p1` appended to `APPROVED_DEPLOY_MIGRATIONS` with the backup check noted), the backup is verified (latest scheduled PHYSICAL backup 2026-12-06), and #533 is merged (2026-12-07 01:40 UTC). The earlier blocker (missing `TAKATAK_PRODUCTION_DATABASE_URL`, run 46775651069 on 2026-12-02) is resolved — the secret was set 2026-12-06.

Current blocker: the reconcile workflow cannot reach the production database at all. Runs #32 (push audit, 47733543422), #33 (apply dispatch, 47733655995) and #34 (apply retry, 47738421545) all failed identically before any SQL with `connect ENETUNREACH <IPv6>:5432`. The script (`scripts/reconcile-production-migrations.mjs`, `pg` `new Client({connectionString, ssl})`, no DNS/family option) relies on Node's default resolution, which picks the host's IPv6 address first; GitHub-hosted runners have no IPv6 route. Do NOT keep re-dispatching — it fails the same way every time.

Fix (V1 session; the gate script is safety-critical, so it goes through a reviewed PR): force IPv4 in the reconcile workflow — e.g. `NODE_OPTIONS=--dns-result-order=ipv4first` in the job env — or `dns.setDefaultResultOrder('ipv4first')` in the script. Alternative: point the repository secret at the provider's session pooler URL. Then re-dispatch `apply` and verify per step 6 below.

Exact sequence, once authorized:
1. **Backup.** Take and verify a protected production backup, then record the backup reference privately (never here). ✅ done 2026-12-06 (scheduled PHYSICAL backup verified).
2. **Secret.** Make sure `TAKATAK_PRODUCTION_DATABASE_URL` exists for `takatakca/takatak-v1` Actions (name only). ✅ done 2026-12-06.
3. **Approve in code.** In PR #533, append `"20261206190000_growth_experiments_p1"` to `APPROVED_DEPLOY_MIGRATIONS` in `scripts/reconcile-production-migrations.mjs`, with a comment naming the approval date and the backup check. Wait for exact-head CI to go green. ✅ done (commit `8a694cc6`, CI run 47720709996 green).
4. **Merge** #533. The push audit runs in `audit` mode only. ✅ done 2026-12-07 01:40 UTC.
5. **Apply.** Actions → `Reconcile TAKATAK production migrations` → Run workflow on `main`, `confirm_project_ref` = the production project ref, `apply` = true. 🔴 blocked — see the IPv6 blocker above; fix first, then dispatch once.
6. **Verify (read-only):**
   - The six `growth_experiment*` tables exist with `relrowsecurity = true`.
   - `information_schema.role_table_grants` lists no `anon`, `authenticated` or `PUBLIC` grants on them.
   - The index `analytics_sites_id_clientId_key` exists.
   - A second audit run passes.
7. **Rollback, if needed and before any data exists.** Drop the six tables, the two guard functions, the three enums and the index `analytics_sites_id_clientId_key`, all within one owner-approved transaction. Nothing else is touched.

### 4b. Fixing the IPv6-only connection (prepared 2026-12-07, Taktak — owner action, not done by an agent)

Finding, verified in runs 47733543422, 47733655995 and 47738421545: the current `TAKATAK_PRODUCTION_DATABASE_URL` points to a host that resolves only to IPv6 (`2a05:d018:…`). GitHub-hosted runners have no IPv6 route, so every audit or apply stops at `connect ENETUNREACH` before any SQL runs. The migration is **not applied**.

What the workflow accepts (read in `scripts/reconcile-production-migrations.mjs` on `main` `75a033bd`):
- The URL only has to **contain** the project ref `pcjfahhlozsseqqevimi`. A Supabase pooler URL carries it in the user name (`postgres.<ref>`), so it passes this check.
- The same URL is used for the `pg` client and for `prisma migrate` (`DATABASE_URL` and `DIRECT_URL`). Use the pooler in **session mode** (port 5432), which keeps session features. Transaction mode (port 6543) is not suitable for migrations.
- TLS is used (`ssl: { rejectUnauthorized: false }`).

Steps for Matt (no value ever goes in a repo, an issue or a chat):
1. In the Supabase dashboard of project `pcjfahhlozsseqqevimi`: **Connect → Session pooler**, copy the connection string (IPv4-compatible) and fill in the database password.
2. In GitHub: `takatakca/takatak-v1` → Settings → Secrets and variables → Actions, then replace `TAKATAK_PRODUCTION_DATABASE_URL` with that string. If the workflow reads the secret from the `production` environment instead, update it there.
3. Confirm that the protected backup is still valid, then run Actions → **Reconcile TAKATAK production migrations** on `main` with `confirm_project_ref = pcjfahhlozsseqqevimi` and `apply = true`.
4. An agent then checks, read-only, that the run reports the migration as applied and that a second audit run passes, and records the evidence here.

### 4c. Update 2026-12-07 09:40 UTC — IPv4 fixed; new blocker: an older migration left unfinished (Taktak)

Verified in run 47788481520 (audit, dispatched by `takatakca` at 09:17 UTC, `main` `75a033bd`):
- The connection now works: no `ENETUNREACH`. The script reached the production database. The owner step in §4b appears done.
- The audit stops at its first safety check (`scripts/reconcile-production-migrations.mjs`, lines 188-197). In `public._prisma_migrations`, one row has `finished_at` and `rolled_back_at` both empty: **`20261007190000_customer_intelligence_foundation`**.
- This is the known blocker in `takatak-v1/docs/mission-live-100/audit-30-jours.md`: this migration fails because its tables already exist, and the production database diverges from the model (shared database). The rule written there is: **never force `migrate deploy`, and never run `--applied` in bulk.**
- Consequence: P1a (`20261206190000_growth_experiments_p1`) **cannot be applied** until this row is settled. The workflow refuses, as it should. Nothing was written to the database.

Decision for Matt (no agent acts on it):
1. Read-only first: compare what that migration creates with what already exists in production.
2. Then settle that one row in one of two ways. Either mark it rolled back (`prisma migrate resolve --rolled-back 20261007190000_customer_intelligence_foundation`), if its objects must not be considered applied. Or mark it applied (`--applied` for that single migration), only if its objects are verified complete and identical. Do this after a verified backup.
3. Then run the audit again, and only after that the P1a apply.

### 4d. Note 2026-12-07 20:45 UTC — deploy wait window (Taktak)

PR #537 (merged 19:40 UTC, `5d564554`) widened the Coolify wait to 48 × 15 s (~15 min). The first run after it, 47906223837, still went red: health stayed OK, but the release header only showed `5d564554` after the window closed. GUARDIAN 47913905009 at 20:39 UTC then confirmed `5d564554` live with 0 failures. The Coolify build of this app takes **more than 15 minutes**. A red deploy run must be checked against GUARDIAN before it is read as a real failure. A longer window, or a second read of the release once Coolify reports success, would remove the false reds. That is Matt's decision; no agent changes the workflow.

## 5. Owner action C — enable P1b after the migration

1. Merge #534 (stacked on #533) after #533 is merged and the migration is applied and verified. Re-run exact-head CI first.
2. Set the application environment variable `TAKATAK_EXPERIMENTS_MANAGER=on` in Coolify for takatak.ca (name only), then redeploy.
3. Verify live: `X-TAKATAK-Release` equals the merged `main` SHA. A manager can open `/dashboard/growth/experiments` and create one draft on a domain-verified site; the draft shows 0% traffic and one `created` audit row. Without the variable, the page returns 404.

## 6. Finalization checklist (Intelligence OS slice)

| # | Item | State 2026-12-07 03:15 UTC | Who |
| --- | --- | --- | --- |
| 1 | P0 policy merged and served | ✅ verified live (`X-TAKATAK-Release` = `75a033bd` via `/api/health/ready`, 03:12 UTC) | done |
| 2 | GitHub automatic deploy (`COOLIFY_TAKATAK_DEPLOY_WEBHOOK`, `COOLIFY_TAKATAK_API_TOKEN`) | ✅ secrets set; deploy request accepted for `75a033bd`. The workflow timed out after 6 minutes, but production **serves `75a033bd`** at 04:08 UTC on 2026-12-07 (GUARDIAN 47747175143, 0 failures). The Coolify build is longer than the workflow's 6-minute window | done (window to widen) |
| 3 | Production migration channel (`TAKATAK_PRODUCTION_DATABASE_URL`) | ❌ secret set, but 3 runs (push 02:08, dispatch 02:09 and 02:51 UTC) fail before any SQL with `ENETUNREACH` to an IPv6-only host; GitHub-hosted runners have no IPv6. An IPv4-reachable connection string (for example the session pooler) is needed | Matt |
| 4 | Staging audit (`20261201010000_workspace_files` record) | ✅ orphan record deleted (2026-12-06, 19:11–19:15 EST, verified 0 rows); staging reconcile green on `75a033bd` (run 47734977186) | done |
| 5 | P1a schema #533 | 🟡 **merged** into `main` `75a033bd` (01:40 UTC), migration in `APPROVED_DEPLOY_MIGRATIONS`; `apply` dispatched 2× (runs 47733655995, 47738421545) but **failed before any SQL** (row 3), so the migration is **not applied** | V1 session (row 3) |
| 6 | P1b manager #534 | 🟡 CI-green draft; flag `TAKATAK_EXPERIMENTS_MANAGER` off | after 5 |
| 7 | Lifecycle #535 | 🟡 CI-green draft | after 6 |
| 8 | P2 assignment, consent, exposure/conversion events | 🟡 **decision recorded** (Intelligence-OS PR #3, main `c21b8869`): option A, pilot takatak.ca, retention 90 d / cap 180 d / withdrawal 7 d, Law 25 counsel review before any enrolment; **not built** | V1 session |
| 9 | P3–P5 results, AI suggestions, provider adapters | ⬜ not built | later |

## 7. What stays off

The work in sections 1–4 adds no visible route, manager UI, event collection, website snippet, provider spend or billing. P1b (the manager UI) starts after section 4, or as a draft stacked on #533 that stays behind a default-OFF flag.

— Taktak
