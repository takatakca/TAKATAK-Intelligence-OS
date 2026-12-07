# Go-live runbook — TAKATAK V1 (Intelligence OS slices)

Prepared 2026-12-06 by **Taktak**. Names only: no secret value, token, password or database URL belongs in this public repository, in an issue, or on the agent board.

## 1. Verified live state (re-checked 2026-12-06 22:33 UTC)

| Item | Value | Evidence |
| --- | --- | --- |
| V1 `main` | `3af9ba0dcae871c604a559246eda3a4d006af60b` (unchanged since 18:59 UTC) | GitHub API |
| Served release (`X-TAKATAK-Release`) | `3af9ba0dcae871c604a559246eda3a4d006af60b` = `main` | [GUARDIAN run 47710757033](https://github.com/takatakca/takatak-v1/actions/runs/47710757033): 0 failed checks, readiness "database and Supabase ok" |
| P0 experiment policy (#518, `bda69652`) | **Served** (ancestor of `3af9ba0d`) | same run; default-OFF helper, no route |
| P1a schema — draft PR #533 | Not merged, not applied | head `7ea27129`, exact-head CI green (47691124673) |
| P1b manager — draft PR #534 (on #533) | Not merged, flag off | head `e0a9fb2d`, exact-head CI green (47705117602) |
| Lifecycle (approve/launch/pause/resume/complete) — draft PR #535 (on #534) | Not merged, flag off | CI green on `d37cd6e4` (47711178544); final head `0d96a7fc` is a WORKLOG-only change |
| Other open V1 PRs | #531 (finalization notes), #519 (workspace files, owner-gated migration) | not touched |

The move from `7dbaae67` to `3af9ba0d` happened through Coolify itself, not through the GitHub deploy workflow (still fail-closed, see section 2).

## 2. Owner action A — automatic deploy from GitHub (Matt)

The workflow `.github/workflows/coolify-production-deploy.yml` runs after green CI on a push to `main`. It reads two **environment secrets** and refuses to run without them (fail-closed, no fallback).

Where to set them: GitHub → `takatakca/takatak-v1` → **Settings → Environments → `production` → Environment secrets → Add secret**. Set them on the `production` environment, not as repository secrets: the job declares `environment: production`.

| Secret name | What it must contain | Guard in the workflow |
| --- | --- | --- |
| `COOLIFY_TAKATAK_DEPLOY_WEBHOOK` | The deploy webhook URL that Coolify shows for the takatak.ca application (VPS1 application `lt05flq7furdzxfqtmfmujek` per V1 `docs/DEPLOYMENT.md`; confirm the UUID in Coolify before copying) | Must start with `https://coolify.takatak.ca/api/v1/deploy`, otherwise the job stops |
| `COOLIFY_TAKATAK_API_TOKEN` | A Coolify API token allowed to deploy that application, created in Coolify's API token settings | Sent as `Authorization: Bearer …`; never printed |

Verification after setting them (no new code needed):
1. The next push to `main` (or re-run the latest failed `TAKATAK Coolify production deploy` run) should pass the step "Request Coolify deploy from exact main source".
2. The workflow then polls readiness until `X-TAKATAK-Release` equals the CI-verified SHA.
3. Independent check: dispatch `GUARDIAN public smoke` and confirm `apex_release` shows the expected `main` SHA.

Until then, a release only goes live if someone deploys from Coolify by hand, and an agent cannot do it from a session that has no browser.

## 3. CI triage on `bda69652` / `3af9ba0d`

| Failing check | Cause (from the logs) | New with #518? | Owner of the fix |
| --- | --- | --- | --- |
| TAKATAK Coolify production deploy | `Production deploy blocked: set COOLIFY_TAKATAK_DEPLOY_WEBHOOK and COOLIFY_TAKATAK_API_TOKEN in the GitHub production environment` | No; it was the same on `7dbaae67` | Matt (section 2) |
| Reconcile staging migrations (audit) | `Staging has applied Prisma migrations missing from this checkout: 20261201010000_workspace_files` | No; it also failed on `7dbaae67` (run 47668920517) | Owner. The staging database holds a record from an earlier workspace-files attempt; the current proposal (#519) uses a different name, `20261201233500_workspace_files`. Resolve it together with #519: remove or rename the stale record in staging under an owner-approved procedure, or land #519 with a matching name. No agent writes to staging or production databases without approval. |

CI, artifact validation and GUARDIAN are green on `3af9ba0d`.

## 4. Owner action B — P1a migration (draft PR #533)

The migration is **source-only**. Never add it to the approved list or run `apply` without Matt's explicit authorization and a verified protected backup (the same rule as #519).

Blocker found on 2026-12-06: the last manual production reconcile run ([46775651069](https://github.com/takatakca/takatak-v1/actions/runs/46775651069), 2026-12-02) failed with `TAKATAK_PRODUCTION_DATABASE_URL secret is missing`. Push-triggered audits only warn and skip in that case. Production migrations therefore cannot be audited or applied from GitHub until the owner restores that secret.

Exact sequence, once authorized:
1. **Backup.** Take and verify a protected production backup, then record the backup reference privately (never here).
2. **Secret.** Make sure `TAKATAK_PRODUCTION_DATABASE_URL` exists for `takatakca/takatak-v1` Actions (name only).
3. **Approve in code.** In PR #533, append `"20261206190000_growth_experiments_p1"` to `APPROVED_DEPLOY_MIGRATIONS` in `scripts/reconcile-production-migrations.mjs`, with a comment naming the approval date and the backup check. Wait for exact-head CI to go green.
4. **Merge** #533. The push audit runs in `audit` mode only.
5. **Apply.** Actions → `Reconcile TAKATAK production migrations` → Run workflow on `main`, `confirm_project_ref` = the production project ref, `apply` = true.
6. **Verify (read-only):**
   - The six `growth_experiment*` tables exist with `relrowsecurity = true`.
   - `information_schema.role_table_grants` lists no `anon`, `authenticated` or `PUBLIC` grants on them.
   - The index `analytics_sites_id_clientId_key` exists.
   - A second audit run passes.
7. **Rollback, if needed and before any data exists.** Drop the six tables, the two guard functions, the three enums and the index `analytics_sites_id_clientId_key`, all within one owner-approved transaction. Nothing else is touched.

## 5. Owner action C — enable P1b after the migration

1. Merge #534 (stacked on #533) after #533 is merged and the migration is applied and verified. Re-run exact-head CI first.
2. Set the application environment variable `TAKATAK_EXPERIMENTS_MANAGER=on` in Coolify for takatak.ca (name only), then redeploy.
3. Verify live: `X-TAKATAK-Release` equals the merged `main` SHA. A manager can open `/dashboard/growth/experiments` and create one draft on a domain-verified site; the draft shows 0% traffic and one `created` audit row. Without the variable, the page returns 404.

## 6. Finalization checklist (Intelligence OS slice)

| # | Item | State 2026-12-06 22:35 UTC | Who |
| --- | --- | --- | --- |
| 1 | P0 policy merged and served | ✅ verified live (`X-TAKATAK-Release` = `3af9ba0d`) | done |
| 2 | GitHub automatic deploy (`COOLIFY_TAKATAK_DEPLOY_WEBHOOK`, `COOLIFY_TAKATAK_API_TOKEN`) | 🟡 **secrets now set** (02:27 UTC, 2026-12-07): the deploy request for `75a033bd` was accepted (step success), but production still served `3af9ba0d` 13 minutes later (GUARDIAN 47736711944). The Coolify deployment log must be read | Matt (Coolify) |
| 3 | Production migration channel (`TAKATAK_PRODUCTION_DATABASE_URL`) | 🟡 **secret now set**, but the connection fails: the host resolves only to IPv6 (`ENETUNREACH 2a05:…:5432`), and GitHub-hosted runners have no IPv6. An IPv4-reachable connection string (for example the provider's session pooler) is needed | Matt |
| 4 | Staging audit (`20261201010000_workspace_files` record) | ✅ staging reconcile succeeded on `75a033bd` (run 47734977186) | done |
| 5 | P1a schema #533 | 🟡 **merged** by `takatakca` into `main` `75a033bd` (02:08 UTC), with the migration added to `APPROVED_DEPLOY_MIGRATIONS`; `apply` dispatched (run 47733655995) but it **failed before any SQL** (row 3), so the migration is **not applied** | Matt (row 3) |
| 6 | P1b manager #534 | 🟡 CI-green draft; flag `TAKATAK_EXPERIMENTS_MANAGER` off | after 5 |
| 7 | Lifecycle #535 | 🟡 CI-green draft | after 6 |
| 8 | P2 assignment, consent, exposure/conversion events | ⬜ not built; options in [CONSENT_OPTIONS.md](CONSENT_OPTIONS.md), pilot proposal in [P2_PILOT_PROPOSAL.md](P2_PILOT_PROPOSAL.md), decision pending | Matt |
| 9 | P3–P5 results, AI suggestions, provider adapters | ⬜ not built | later |

## 7. What stays off

The work in sections 1–4 adds no visible route, manager UI, event collection, website snippet, provider spend or billing. P1b (the manager UI) starts after section 4, or as a draft stacked on #533 that stays behind a default-OFF flag.

— Taktak
