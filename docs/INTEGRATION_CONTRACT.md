# TAKATAK-V1 ↔ Intelligence OS integration contract

Draft contract, verification update 2026-12-06. This is not a claim that endpoints, storage or a live experiment exist.

## 1. Responsibility boundaries

- Executable runtime remains in `takatakca/takatak-v1`; this repository owns architecture and cross-repository planning.
- Resolve the active client and permissions from V1 server access context. Never accept a tenant override, approver identity or site ownership claim from browser data.
- Validate every experiment site against the same `clientId`; reuse V1 `AnalyticsSite` and its existing DNS TXT / same-domain homepage meta verification.
- Reuse V1 TAKBOT/provider routing and central AI credit ledger. No duplicate API-key store, client registry or billing system.
- No staging deployment. Disposable CI PostgreSQL fixtures are test infrastructure, not staging.

## 2. Existing V1 authorities

| Concern | Current authority | Contract |
|---|---|---|
| Identity / tenant | `getServerAccessContext()` | server-resolved active client only |
| Site and domain proof | `AnalyticsSite`, `verifySiteDomain()` | same tenant, active site, `domainVerifiedAt` required before launch |
| Manage permission | `hasEffectivePermission(access, 'manage_services')` | draft and lifecycle management |
| Approve permission | `hasEffectivePermission(access, 'approve_content')` | revision-bound approval record |
| Analytics | `AnalyticsEvent` / Growth Analytics | existing `visitorHash` rotates daily; never use as a sticky experiment subject |
| AI and billing | TAKBOT, provider store, central AI credit ledger | no direct provider spend or duplicated credits |

## 3. P0 policy currently proposed in V1 PR #518

V1 [PR #518](https://github.com/takatakca/takatak-v1/pull/518) adds `src/lib/intelligence/experiments/policy.ts`, a server-only pure policy module. It is the canonical fresh-main replacement after #335 was closed unmerged and drafts #513/#514 were superseded during concurrent main advancement.

The policy requires:
- a server-only feature flag explicitly enabled (default OFF at caller);
- authenticated active client matching the experiment, and an active, domain-verified `AnalyticsSite` belonging to that client;
- a persisted approval record for the exact experiment revision, with a valid approver profile;
- a running experiment within its configured time window;
- a purpose-specific `analytics_experimentation` consent record that is granted, current and not expired, with GPC explicitly false;
- an opaque UUID subject issued only after consent, and a private HMAC secret of at least 32 bytes;
- 2–5 variants with unique keys, exactly one control and weights totaling 10000 basis points.

The output contains only experiment/revision/variant and an HMAC assignment-key hash. The helper performs no I/O and is not connected to a route or site adapter. Current PR metadata returns head `afac1d953b7f78fb50c16377e6db722b2c778301` and base `3c1a0ce48d58cb76729000167eb606177fe43c68`; the PR is open and unmerged, with `draft=false` and `mergeable=false`. The combined status endpoint returned no status entries, so exact-head CI is not verified here. Earlier commits had reported passing TypeScript, ESLint, policy QA and ephemeral PostgreSQL/RLS/tenant-isolation suites, but those results do not prove the latest head. **This is not a live A/B service.**

## 4. P1 proposed relational model

See [DATA_MODEL.md](DATA_MODEL.md). It defines experiments, immutable variants, append-only approvals, sticky pseudonymous assignments, idempotent exposure/conversion events and audit records.

Required database properties:
- composite foreign keys bind `siteId + clientId`, `experimentId + clientId` and `variantId + experimentId + clientId`;
- unique assignment key per experiment revision and unique event idempotency key;
- RLS enabled and no direct anon/authenticated grants; Prisma server path only;
- no raw IP, email, phone, auth user ID, arbitrary URL query string or raw visitor UUID persisted;
- retention/deletion rules must be approved before production collection.

## 5. Lifecycle invariants

- Drafts may be edited only by a manager with current `manage_services` permission.
- Approval requires current `approve_content` permission and records the exact revision, actor and time.
- Launch/resume requires current workspace, active verified first-party site and latest approval for the exact revision.
- Running variant content is immutable; edits create a new revision and invalidate prior approval.
- Pause/complete and a global server kill switch remain available even when AI providers fail.
- No arbitrary JavaScript, third-party script injection, remote snippets, DNS writes or unrestricted CSS.
- Credits, paid APIs, publishing, ads, DNS and site mutations each require separate authorization and approval.

## 6. Event and measurement contract

- Assignment uses an opaque consented subject UUID, not email/IP/auth ID or the daily rotating AnalyticsEvent visitorHash.
- Respect consent withdrawal and Global Privacy Control; no consent means no assignment or event.
- Exposure and conversion goals are server-validated and allowlisted; events are idempotent and rate-limited.
- Define the primary goal and attribution window before launch; suppress conclusions on low sample size, sample-ratio mismatch or overlapping tests.
- Show observed counts and uncertainty; do not invent uplift, revenue or a winner.

## 7. Release gates

- Exact-head full CI and review before merge.
- Additive schema/RLS changes tested against disposable CI PostgreSQL; production migration only after protected backup verification, reviewed SQL, rollback plan and explicit release gate.
- One opt-in first-party site only, explicit human approval, consent, kill switch and rollback.
- Verify actual Coolify-served SHA, authenticated client A/B isolation and real exposure/conversion receipts before claiming LIVE.