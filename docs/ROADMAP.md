# Execution roadmap — TAKATAK Intelligence OS

Date: 2026-12-06 verification update. Canonical tracker: [issue #2](https://github.com/takatakca/TAKATAK-Intelligence-OS/issues/2). V1 implementation: [issue #512](https://github.com/takatakca/takatak-v1/issues/512).

All executable stages belong in existing TAKATAK-V1. No separate auth, client database, billing ledger, hosting platform or staging environment.

| Phase | Deliverable | Acceptance evidence | Current status |
|---|---|---|---|
| P0 | First-party experiment lifecycle + allocation policy | Tenant/site/approval/consent gates, synthetic QA, exact-head CI | **CI-green, unmerged.** [V1 PR #518](https://github.com/takatakca/takatak-v1/pull/518): head `106af820be167c405ff7dd72b13ba6fec8e8eb98`, base `685433e66bde62af98b250761ff54294c3917abe`, `mergeable_state=clean`; exact-head [CI run 47606051942](https://github.com/takatakca/takatak-v1/actions/runs/47606051942) success 144/144. Merge pending Matt's approval; NOT LIVE |
| P1 | Manager experiments UI + audited tenant-owned schema | FR/EN, access checks, verified site, approval lifecycle, RLS and two-workspace tests | Data model and manager UX documented in [DATA_MODEL.md](DATA_MODEL.md) and [EXPERIMENT_MANAGER_UI.md](EXPERIMENT_MANAGER_UI.md); executable schema/UI not built |
| P2 | Sticky assignments, consent-aware exposure and conversion events | Server validation, idempotency, retention/deletion, statistical uncertainty | Not built/verified |
| P3 | TAKBOT growth recommendations | Read-only verified analytics/SEO/creative evidence, cited provenance, central credit metering and human approval | Not built/verified |
| P4 | First controlled live website experiment | One owner-verified site, kill switch, rollback, actual Coolify SHA and two-tenant smoke | Not built/verified |
| P5 | Repeatable approved optimization/personalization | Consent-aware targeting, accurate reports, approval and rollback | Not built/verified |

## Historical correction

- V1 PR #335 was closed **unmerged** on 2026-11-29; its code is absent from main.
- Fresh-main PRs #513 and #514 were superseded and closed because V1 main advanced during concurrent work; neither was merged.
- Canonical PR #518 remains open and unmerged. Correction 2026-12-06: the earlier "no status entries" finding came from the legacy combined-status endpoint, which this repository's GitHub Actions checks do not populate. Actions runs are the evidence: head `afac1d95` was already green (run 47589352437), and the current head is green too (see table).

## Immediate next actions

1. **Merge PR #518** once Matt approves (exact head `106af820be167c405ff7dd72b13ba6fec8e8eb98` is CI-green and clean against main `685433e66bde62af98b250761ff54294c3917abe`). If main advances first, merge main into the branch again (no force-push) and re-run exact-head CI.
2. After merge, record the merged main SHA here. P0 is a pure helper with no route; merging it does not make anything LIVE.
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