# Execution roadmap — TAKATAK Intelligence OS

Date: 2026-12-05. Canonical tracker: [issue #2](https://github.com/takatakca/TAKATAK-Intelligence-OS/issues/2). V1 implementation: [issue #512](https://github.com/takatakca/takatak-v1/issues/512).

All executable stages belong in existing TAKATAK-V1. No separate auth, client database, billing ledger, hosting platform or staging environment.

| Phase | Deliverable | Acceptance evidence | Current status |
|---|---|---|---|
| P0 | First-party experiment lifecycle + allocation policy | Tenant/site/approval/consent gates, synthetic QA, exact-head CI | Current [V1 draft PR #514](https://github.com/takatakca/takatak-v1/pull/514), latest head `898742ce`; exact-head CI #47580576934 queued. Previous head `48808d16` passed typecheck, lint, policy QA and ephemeral PostgreSQL/RLS/tenant-isolation checks; docs-only handoff commits triggered a fresh exact-head run. NOT LIVE |
| P1 | Manager experiments UI + audited tenant-owned schema | FR/EN, access checks, verified site, approval lifecycle, RLS and two-workspace tests | Data model and manager UX documented in [DATA_MODEL.md](DATA_MODEL.md) and [EXPERIMENT_MANAGER_UI.md](EXPERIMENT_MANAGER_UI.md); executable schema/UI not built |
| P2 | Sticky assignments, consent-aware exposure and conversion events | Server validation, idempotency, retention/deletion, statistical uncertainty | Not built/verified |
| P3 | TAKBOT growth recommendations | Read-only verified analytics/SEO/creative evidence, cited provenance, central credit metering and human approval | Not built/verified |
| P4 | First controlled live website experiment | One owner-verified site, kill switch, rollback, actual Coolify SHA and two-tenant smoke | Not built/verified |
| P5 | Repeatable approved optimization/personalization | Consent-aware targeting, accurate reports, approval and rollback | Not built/verified |

## Historical correction

- V1 PR #335 was closed **unmerged** on 2026-11-29; its code is absent from main.
- Fresh-main PR #513 was superseded and closed because V1 main advanced during concurrent work; it was not merged.
- Current PR #514 was recreated from updated V1 main `07da0f1`. It remains a draft. Do not report P0 as merged or live until exact-head CI and review complete.

## Immediate next actions

1. Finish exact-head CI for V1 PR #514 and inspect every result; correct any test/type/lint/build failures on the same branch.
2. Obtain review, reconcile against current main and merge only the reviewed exact head.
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