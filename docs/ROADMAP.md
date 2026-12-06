# Execution roadmap — TAKATAK Intelligence OS

Date: 2026-12-06 verification update. Canonical tracker: [issue #2](https://github.com/takatakca/TAKATAK-Intelligence-OS/issues/2). V1 implementation: [issue #512](https://github.com/takatakca/takatak-v1/issues/512).

All executable stages belong in existing TAKATAK-V1. No separate auth, client database, billing ledger, hosting platform or staging environment.

| Phase | Deliverable | Acceptance evidence | Current status |
|---|---|---|---|
| P0 | First-party experiment lifecycle + allocation policy | Tenant/site/approval/consent gates, synthetic QA, exact-head CI | **Merged and served.** [V1 PR #518](https://github.com/takatakca/takatak-v1/pull/518) → `bda69652`; production `X-TAKATAK-Release` = `3af9ba0d` (descendant), GUARDIAN run 47703260090 OK. Default-OFF helper, no route |
| P1 | Manager experiments UI + audited tenant-owned schema | FR/EN, access checks, verified site, approval lifecycle, RLS and two-workspace tests | **Source-only, CI-green, owner-gated.** Schema [#533](https://github.com/takatakca/takatak-v1/pull/533) → manager [#534](https://github.com/takatakca/takatak-v1/pull/534) → approval/launch lifecycle [#535](https://github.com/takatakca/takatak-v1/pull/535) (titled P2a), stacked drafts with exact-head CI green (47691124673, 47705117602, 47711178544). Drafts, variants, revision-bound approval, launch/pause/resume/complete through the P0 policy, all audited; flag `TAKATAK_EXPERIMENTS_MANAGER` off. Nothing applied or enabled in production |
| P2 | Sticky assignments, consent-aware exposure and conversion events | Server validation, idempotency, retention/deletion, statistical uncertainty | Not built. Options: [CONSENT_OPTIONS.md](CONSENT_OPTIONS.md). Pilot proposal for Matt's choice: [P2_PILOT_PROPOSAL.md](P2_PILOT_PROPOSAL.md) (proposes option A on takatak.ca, draft FR/EN text, 90-day/180-day retention, 7-day withdrawal). A decision was recorded by commit c21b8869 (PR #3) but is **not confirmed by Matt**: not established, no P2 build on this basis. Counsel review required |
| P3 | TAKBOT growth recommendations | Read-only verified analytics/SEO/creative evidence, cited provenance, central credit metering and human approval | Not built/verified |
| P4 | First controlled live website experiment | One owner-verified site, kill switch, rollback, actual Coolify SHA and two-tenant smoke | Not built/verified |
| P5 | Repeatable approved optimization/personalization | Consent-aware targeting, accurate reports, approval and rollback | Not built/verified |

## Historical correction

- V1 PR #335 was closed **unmerged** on 2026-11-29; its code is absent from main.
- Fresh-main PRs #513 and #514 were superseded and closed because V1 main advanced during concurrent work; neither was merged.
- Canonical PR #518 remains open and unmerged. Correction 2026-12-06: the earlier "no status entries" finding came from the legacy combined-status endpoint, which this repository's GitHub Actions checks do not populate. Actions runs are the evidence: head `afac1d95` was already green (run 47589352437), and the current head is green too (see table).

## Immediate next actions

1. **Owner (Matt):** set `COOLIFY_TAKATAK_DEPLOY_WEBHOOK` and `COOLIFY_TAKATAK_API_TOKEN` in the GitHub `production` environment of takatak-v1 (or deploy main from Coolify), then confirm `X-TAKATAK-Release` equals the main SHA.
2. **P1 (schema + manager UI) is owner-gated:** it adds a production Prisma migration. The 2026-12-06 finalization (V1 #530/#519) parks every production migration until Matt authorizes it with verified backup; the staging-migration reconcile workflow is also failing on main. Do not start P1 migrations without that authorization.
3. Implement P1 additive Prisma models, composite tenant/site foreign keys, audit and RLS in V1. Use disposable CI PostgreSQL tests only; before any production migration, verify a protected backup and rollback.
4. Implement manager UI and server actions with current V1 AUTH, `manage_services` and `approve_content` permissions. Never accept tenant, approver or site ownership from the browser.
5. Implement P2 consent-aware sticky assignment persistence and idempotent exposure/conversion events before website visitor traffic is touched.
6. Connect TAKBOT for recommendations only after measured data exists; charge through existing AI credits and require approval for edits/publishing/ads.
7. Enable one real pilot only after site ownership, consent, kill switch, rollback and Coolify-served SHA are verified.

## Coordination

- Read V1 `AGENTS.md`, `WORKLOG.md`, `docs/AGENT_HANDOFF.md`, latest main and open PRs before touching V1.
- Shared agent board: https://github.com/takatakca/foodhubca/issues/105.
- Preserve other active agents' changes; rebase onto fresh main if it advances.
- Status labels: `planned`, `source-only`, `CI-green`, `merged`, `runtime-verified`. Never label LIVE without exact served-SHA and client-level evidence.