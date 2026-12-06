# TAKATAK Intelligence OS

**Le moteur d'intelligence, d'expérimentation et d'optimisation de GROUPE TAKATAK.**

**Status / Statut (2026-12-06 18:45 UTC): P0 policy MERGED in V1 main `bda696520f43dd738db7aa5b3ea8ef7016271edd` ([PR #518](https://github.com/takatakca/takatak-v1/pull/518), exact-head CI 47683591165 145/145; main CI 47684800146 green). NOT LIVE yet: GUARDIAN probe at 18:40 UTC shows production still serving `7dbaae67b5df7caa08aee15a829e43c7fbf279f1`; the Coolify deploy workflow fails closed because the owner-side secrets `COOLIFY_TAKATAK_DEPLOY_WEBHOOK` / `COOLIFY_TAKATAK_API_TOKEN` are not set. Even once served, P0 is a default-OFF helper with no route.**

This is the **product architecture, coordination and integration-contract repository** for TAKATAK Intelligence OS. The existing [TAKATAK-V1](https://github.com/takatakca/takatak-v1) application remains the deployable dashboard, authority for client accounts, billing and production releases. Do not create a second customer database, login or production environment here.

## Vision

A customer should be able to ask TAKATAK:

> « Pourquoi mon site ne convertit pas ? Analyse les résultats, propose deux variantes, demande mon approbation, lance un test sécurisé et explique quelle version fonctionne le mieux. »

**Human approval → verified site and permissions → experiment → measured conversions → AI recommendation → controlled improvement.**

Unlike a standalone content generator, this loop connects the existing website, analytics, SEO, Studio and Social tools. AI must distinguish observed data, hypotheses and tested outcomes.

## Existing TAKATAK integration

| Responsibility | Existing authority | Intelligence OS addition |
| --- | --- | --- |
| Customer identity & tenant | TAKATAK-V1 AUTH / access context | Reuse signed-in active client; never trust client IDs from a browser |
| AI and provider routing | Existing TAKBOT and provider store | Growth agent suggestions and reviewed drafts |
| Credits and billing | Existing AI credit ledger | Transparent metering, no surprise charges |
| Web / SEO / Social | Existing providers and dashboards | Read-only evidence and measured site changes |
| Studio and organizer | Existing project / approval model | Reusable content workflow patterns, not an alternate store |
| Deployment | TAKATAK-V1 main → existing Coolify production | Incremental feature flags, canary and rollback |

## Repositories and progress

- **This repository:** durable product decisions, technical contracts, rollout plan and cross-repository mission coordination.
- **Executable implementation:** [TAKATAK-V1](https://github.com/takatakca/takatak-v1), where the web UI, API, database schemas and runtime should live unless a separately justified service is approved.
- [Current Intelligence OS mission #2](https://github.com/takatakca/TAKATAK-Intelligence-OS/issues/2) is the canonical cross-repository tracker. Issue #1 is the earlier closed documentation milestone.
- [V1 implementation issue #512](https://github.com/takatakca/takatak-v1/issues/512) tracks executable work.
- Historical V1 [PR #335](https://github.com/takatakca/takatak-v1/pull/335) was **closed unmerged on 2026-11-29**; its code is not on main. Fresh-main PR #513 was superseded and closed because main advanced during concurrent work; it was not merged.
- Canonical [V1 PR #518](https://github.com/takatakca/takatak-v1/pull/518) is open and unmerged. Head `106af820be167c405ff7dd72b13ba6fec8e8eb98`, base `685433e66bde62af98b250761ff54294c3917abe` (current V1 main), `draft=false`, `mergeable=true`, `mergeable_state=clean`. Exact-head [CI run 47606051942](https://github.com/takatakca/takatak-v1/actions/runs/47606051942) succeeded (144/144 steps, including TypeScript, ESLint, `qa:analytics-experiments` and the ephemeral PostgreSQL/RLS suites). Earlier drafts #513/#514 were superseded; #335 was closed unmerged. **Merge awaits Matt's approval. No UI/API, DB migration, event persistence, website changes, provider spend or billing; NOT LIVE.**

## Start here

1. [Architecture and boundaries](docs/ARCHITECTURE.md)
2. [Implementation roadmap and acceptance](docs/ROADMAP.md)
3. [Integration contract for V1](docs/INTEGRATION_CONTRACT.md)
4. [P1 tenant-safe data model design](docs/DATA_MODEL.md)
5. [P1 experiment manager UI specification](docs/EXPERIMENT_MANAGER_UI.md)
6. [Instructions for collaborating agents](AGENTS.md)

## Non-negotiable guardrails

- **Production target only**: do not build or maintain unused staging infrastructure. CI can run isolated, disposable test databases; that is not a staging deployment.
- Production schema changes require a reviewed backup and migration plan. No experiment changes customer traffic until explicitly enabled, verified and reversible.
- Default OFF, isolated tenant data, domain-verified site, human approval, consent-aware analytics, accurate statistical reporting and full audit.
- **Never auto-publish, modify DNS, buy ads, charge customers, spend provider credits or activate external APIs** based on an AI recommendation alone.
- Keep protected credentials, customer files and personal information out of this public repository.
- Verify live Coolify-served revision and real client-specific results before claiming a feature is operational.

Inspired by the direction of modern digital experience platforms such as [Optimizely](https://www.optimizely.com/developers); independent first-party implementation, not copied proprietary code.
