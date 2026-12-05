# Experiment Manager — P1 product and UX contract

Date: 2026-12-05. Design only; no screen or route is implemented yet.

## Where it lives

Inside the existing TAKATAK-V1 Growth Analytics experience. Proposed route: `/dashboard/growth/experiments`. Do not create a separate login, client switcher, database or billing flow. The page inherits the current account language and active client workspace.

## Main screen

### Summary

- Experiments in draft, awaiting approval, running, paused and completed.
- Site name/domain and domain-verification status.
- Primary goal, traffic allocation, current revision and schedule.
- Observed exposure and conversion counts only when event data is available.
- Clear empty state: no experiments yet; no fabricated performance.

### Experiment list

| Column | Meaning |
|---|---|
| Name | Owner-authored name and hypothesis |
| Website | V1 AnalyticsSite, active and domain-verified before launch |
| Status | Draft / Approved / Running / Paused / Completed |
| Goal | One predeclared conversion event key |
| Traffic | Explicit allocation percentage, 0–100% |
| Results | Exposure count, conversion count, conversion rate; `Insufficient data` until valid |
| Updated | Actual stored timestamp |

## Create / edit flow

1. Choose an existing AnalyticsSite from the active client only. Sites without verified ownership may be used for a draft, never launched.
2. Enter name and hypothesis. Keep hypothesis descriptive, not a promise of increased sales.
3. Select one primary conversion goal from an allowlisted list of configured first-party events. Do not accept arbitrary event SQL or revenue values from the browser.
4. Choose two to five variants. Exactly one is the control; variant weights total 100%. Use supported plain-text fields only (for example heading, body text and CTA label). No arbitrary HTML, JavaScript, CSS, third-party tags or external redirect URLs.
5. Set traffic allocation, start/end time and attribution window. Defaults are conservative and all experiments are OFF until approval and explicit launch.
6. Preview each variant side-by-side on the verified site adapter. Preview does not publish or alter the live website.
7. Save as Draft. The server assigns a revision and audit record.

## Approval and launch

- Draft creation/edit: active client manager with V1 `manage_services`.
- Approval: a separately authenticated actor with V1 `approve_content`; record profile, revision, decision and timestamp.
- Launch/resume: current manager permission, active verified site, current approval for the exact revision, explicit client opt-in and a consent-ready visitor adapter.
- Changing a variant or goal after approval creates a new revision and invalidates the previous approval.
- Pause and global kill switch are always available; no AI provider needs to be online to stop a test.
- No experiment starts automatically after approval. Launch is a separate deliberate action.

## Results screen

Display:
- eligible visits / assignments / exposures;
- conversions attributed to each variant within the declared window;
- conversion rate with numerator and denominator;
- absolute difference and relative difference only when mathematically valid;
- confidence interval / uncertainty, sample-ratio mismatch warnings and test duration;
- missing/withdrawn consent, bot filtering, data gaps and excluded events;
- source provenance and last successful event receipt.

Do not declare a winner merely because one variant is ahead. A winner recommendation requires the predeclared metric, adequate sample, no material sample-ratio mismatch and a statistically defensible interval. Otherwise show `Insufficient evidence` and continue or stop at the owner's choice.

## AI recommendations

TAKBOT may inspect only authorized first-party Analytics/SEO/Social/Creative Intelligence data for the active client. Every recommendation must label observed facts versus hypotheses and cite its source metrics. AI may prepare a draft variant, but:
- it cannot approve its own content;
- it cannot start/pause a live test without a human action;
- it cannot edit a production website, publish social posts, buy ads, change DNS or spend provider credits without separate approved actions;
- any generation uses the existing TAKATAK provider store and central credit ledger with a quote and idempotency.

## Accessibility, localization and mobile

- French and English from the current account language; no mixed-language page.
- Keyboard-operable variant comparison and status controls; visible focus, semantic labels and accessible charts/tables.
- Mobile layout prioritizes status, primary goal, traffic, pause/kill and core results.
- No color-only status meaning; no fabricated demo results presented as real customer data.

## Release acceptance

A client manager can create a draft in their own workspace; a distinct authorized approver approves that exact revision; only the same verified active site can launch it; another client cannot read, approve, launch or see its results; consent/GPC gates prevent assignment; pause/kill stops new assignment; reports use actual idempotent exposures/conversions; the production served SHA is verified before any LIVE claim.