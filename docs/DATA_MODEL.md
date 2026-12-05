# P1 data model — draft design, not a migration

Date: 2026-12-05. Tracking: [issue #2](https://github.com/takatakca/TAKATAK-Intelligence-OS/issues/2).

This is a reviewable relational design for the existing TAKATAK-V1 PostgreSQL/Prisma application. **No table, migration or production database has been changed by this document.** The model must be reconciled against the live current V1 Prisma schema and protected production backup before implementation.

## Design rules

1. One tenant authority: V1 `Client` and `ClientMembership`. Never create an Intelligence OS customer table.
2. One website authority: V1 `AnalyticsSite`, including its existing `clientId`, `active` and `domainVerifiedAt`. Never infer ownership from a submitted URL, GA4 property or a browser flag.
3. All experiment, variant, assignment, event and approval records belong to the same `clientId` as their site and parent experiment.
4. Composite foreign keys enforce tenant consistency in PostgreSQL, not just application filters.
5. V1 Prisma server path only. Every new public table must have RLS enabled, no anon/authenticated grants and no PostgREST write policy unless a separate security review authorizes a specific safe read.
6. No raw IP, email, phone, Supabase auth ID, URL query string or user-entered PII in assignments/events.
7. Experiment assignment is possible only after explicit `analytics_experimentation` consent and when Global Privacy Control is not set. Consent withdrawal stops new assignment and event collection.
8. Approval is revision-bound. Editing a draft after approval invalidates that approval; live content is immutable for that revision.
9. No arbitrary script injection. A future adapter may only render a strictly allowlisted set of first-party text/CTA fields.
10. No production migration without a verified protected backup, reviewed SQL/RLS, rollback plan and exact-head CI.

## Proposed tables

Names are proposed and must be reconciled with the current schema.

### `growth_experiments`

- `id UUID PK`
- `clientId UUID NOT NULL FK clients(id)`
- `siteId UUID NOT NULL`
- `name VARCHAR(100)`, `hypothesis TEXT`
- `status`: draft / approved / running / paused / completed
- `revision INTEGER NOT NULL CHECK (revision >= 1)`
- `allocationBps INTEGER NOT NULL CHECK (0 <= allocationBps <= 10000)`
- `primaryGoalKey VARCHAR(64)` (allowlisted key, never arbitrary SQL/path)
- `createdByProfileId UUID`, `createdAt`, `updatedAt`, `startsAt`, `endsAt`, `pausedAt`, `completedAt`
- Composite FK `(siteId, clientId) → analytics_sites(id, clientId)`
- Unique `(id, clientId)` for tenant-bound child references.
- Indexes `(clientId,status,updatedAt)` and `(siteId,status)`.

The referenced AnalyticsSite needs a unique constraint on `(id,clientId)`; its `id` is already unique, so this adds a composite target without changing identity.

### `growth_experiment_variants`

- `id UUID PK`, `clientId UUID NOT NULL`, `experimentId UUID NOT NULL`
- `key VARCHAR(32)`, `name VARCHAR(80)`, `weightBps INTEGER`, `isControl BOOLEAN`
- `contentJson JSONB` (only a future versioned allowlist of plain text surfaces; no HTML, JS, URLs to arbitrary hosts or style injection)
- `contentHash CHAR(64)`, `createdAt`
- Composite FK `(experimentId,clientId) → growth_experiments(id,clientId)`
- Unique `(experimentId,key)` and `(id,experimentId,clientId)`
- Exactly 2–5 variants; exactly one control; weights sum to 10000; every weight positive. Enforce in transactional service + DB constraint/trigger as reviewed.

### `growth_experiment_approvals`

Append-only approval decisions, rather than a mutable `approved=true` flag:

- `id UUID PK`, `clientId`, `experimentId`, `revision`
- `approverProfileId UUID NOT NULL`, `decision` = approved / revoked
- `reviewNote VARCHAR(1000)`, `decidedAt`
- Composite FK `(experimentId,clientId)`
- Index `(clientId,experimentId,revision,decidedAt)`.

The launch transaction must load the latest decision for the exact current revision and require `approved`. The server checks current `approve_content` permission when recording an approval and records the authenticated profile ID. `manage_services` controls draft edits and lifecycle actions. No browser-supplied approver identity.

### `growth_experiment_assignments`

- `id UUID PK`, `clientId`, `experimentId`, `variantId`, `revision`
- `assignmentKeyHash CHAR(64) NOT NULL`: HMAC-SHA256 of client + site + experiment + revision + opaque consented subject UUID; never store the raw subject UUID.
- `consentVersion VARCHAR(64)`, `consentedAt TIMESTAMP`, `assignedAt TIMESTAMP`, `expiresAt TIMESTAMP`
- Composite FK `(experimentId,clientId)`; composite FK `(variantId,experimentId,clientId)`
- Unique `(experimentId,revision,assignmentKeyHash)` for sticky, idempotent assignment.
- Index `(clientId,experimentId,assignedAt)`.

Do **not** reuse V1 `AnalyticsEvent.visitorHash`: it rotates daily and is not a stable consented experiment subject.

### `growth_experiment_events`

- `id UUID PK`, `clientId`, `experimentId`, `assignmentId`
- `type`: exposure / conversion
- `goalKey VARCHAR(64)`, `idempotencyKey VARCHAR(128)`, `occurredAt TIMESTAMP`
- Optional JSON metadata limited to safe, allowlisted non-personal values.
- Composite FK to experiment and assignment, same client.
- Unique `(clientId,idempotencyKey)`; index `(experimentId,type,goalKey,occurredAt)`.

Only server-validated events for allowlisted goal keys are accepted. Exposure must be deduped per assignment. Conversion attribution window is explicit and fixed per experiment; events outside it are excluded. A retry cannot double-count. Never accept revenue or a conversion value merely because the browser says so.

### `growth_experiment_audits`

Append-only lifecycle and configuration history:
- `id UUID PK`, `clientId`, `experimentId`, `actorProfileId UUID`
- `action VARCHAR(40)`, `fromStatus`, `toStatus`, `revision`, `reason`, `createdAt`
- Composite FK `(experimentId,clientId)`
- Index `(clientId,experimentId,createdAt)`.

Audit rows are never updated/deleted by application flows. A correction is a new event.

## Event and privacy lifecycle

- Generate an opaque visitor UUID only after the consent manager records the specific experimentation purpose. No auth identity or IP/UA fingerprint.
- Assignment and event requests are first-party, site-key/domain-bound, rate-limited, payload-bounded and idempotent.
- A visitor's variant remains sticky for one experiment revision. A new revision gets a new assignment key; no silent mid-flight rebucketing.
- Respect GPC and consent withdrawal. If consent is absent/expired/withdrawn, do not assign, expose or record a conversion.
- Define retention, deletion, access/export and backup purge rules with the privacy owner before live collection. This document deliberately does not invent a retention duration.
- Dashboard reports raw sample sizes, exposure counts, conversion counts, attribution window and uncertainty. Suppress winner claims for low sample sizes, sample-ratio mismatch or overlapping/confounded tests.
- Do not use "uplift", "revenue generated" or "winner" when the source data does not prove it.

## Migration / release sequence

1. Reconcile the proposed relations against current `prisma/schema.prisma` and migration history.
2. Add additive Prisma models and SQL constraints, RLS enabled with zero Data API grants; do not modify existing analytics data.
3. Run the exact full CI against its disposable PostgreSQL fixture. This is CI testing, not a staging environment.
4. Independently review SQL, RLS, indexes, cascade behavior and cross-tenant negative tests.
5. Verify a protected production backup and restoration/rollback path before production migration.
6. Deploy with all Intelligence flags OFF; verify current site/analytics behavior unchanged.
7. Only after authenticated two-tenant tests, explicit owner opt-in and a site-specific rollback/kill switch may a single client pilot be enabled.

**Current status:** design only. No schema or event storage is implemented or live.
