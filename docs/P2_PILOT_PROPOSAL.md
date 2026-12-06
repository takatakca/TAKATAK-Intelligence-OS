# P2 — consent pilot proposal (for Matt's choice)

Prepared 2026-12-06 by **Taktak**. This is a **proposal**: nothing is decided, built or enabled until Matt chooses and counsel has reviewed it. It is not legal advice. Before any visitor is enrolled, the consent text, retention and the privacy-policy update must be reviewed against Québec's Law 25 (private sector act: s. 8.1 on technologies able to identify, locate or profile a person, and the consent rules) by qualified counsel.

Options background: [CONSENT_OPTIONS.md](CONSENT_OPTIONS.md).

## Decision 2026-12-06 (Matt) — ⚠️ NOT CONFIRMED

> **Status (2026-12-06 18:50 HNE, Taktak coordination): this decision was recorded by commit `c21b8869` (PR #3) but Matt has NOT confirmed it.** Do not treat option A or the takatak.ca pilot as established, and do not start the P2 build on this basis. Until Matt confirms in writing, every item below stays a proposal and the checkboxes in §7 read as "proposed", not "decided".


Matt approved this proposal on 2026-12-06 (standing order: unblock and do everything; the Meta/Threads authorization stays his own step):

- Mechanism: **option A** (TAKATAK first-party prompt), pilot only.
- Pilot site: **takatak.ca** (TAKATAK's own site).
- Consent text v1 (FR/EN, §4): approved as a draft for counsel review, not as final legal text.
- Retention (§5): as proposed — assignments/events deleted 90 days after the experiment completes, never more than 180 days after assignment; withdrawal deletes within 7 days; browser identifier at most 12 months.
- Counsel review (Law 25) required before any visitor is enrolled; the privacy-page « Experiments » section is added before the pilot.
- Go to start the P2 build on a draft branch (code only; nothing enabled, no visitor enrolled).

The P2 build itself is not done by this decision; it is follow-up work for the V1 session, behind the gates in §6.

## 1. Proposed mechanism: option A (TAKATAK first-party prompt), limited to one pilot site

Why A for a pilot (Matt can pick another):
- It works for anonymous visitors, which is where conversion tests matter (public pages).
- TAKATAK controls the wording, the version and the server-side evidence, so we can prove that nothing ran before the opt-in.
- It matches the P0 policy (served) and the P1a schema (#533) without changing either.
- B depends on each client's CMP and gives weaker evidence; C reaches too few visitors for a website test; D breaks stickiness and needs policy and schema changes.

Option C (signed-in users) can be added later as a second source of consent; it is not part of the pilot.

## 2. Proposed pilot site: takatak.ca (TAKATAK's own site)

- It is TAKATAK's own property, so there is no third-party client contract, client privacy policy or client data to manage.
- It is served by V1 itself, so the team controls the release, the prompt and the privacy page.
- Precondition (verified 2026-12-06): `takatak.ca` does **not** load `takatak-analytics.js` today. It must first be registered as a TAKATAK Analytics site and its domain verified (the existing ownership flow) before it is eligible.

Alternative if Matt prefers a client site: one client with a verified domain, a written agreement, and its own privacy-policy update. That adds legal work per client.

## 3. Proposed pilot experiment

| Item | Proposal |
| --- | --- |
| Page | takatak.ca home page, main call to action only |
| Variants | Control (current text) + one variant (new CTA wording); text only, no layout change |
| Traffic | 10% of **consenting** visitors (allocation 1000 bps); everyone else sees the control and is never asked again in that session if they decline |
| Primary goal | `lead_submit` (existing lead intake) |
| Duration | 4 weeks, or earlier stop on a defect |
| Stop rules | Any error on lead intake, any assignment without consent evidence, any complaint: pause at once (the pause step already exists in #535) |
| Result | Descriptive counts per variant plus an uncertainty interval; no "winner" claim without a pre-set minimum sample (to be fixed before launch) |

## 4. Proposed consent text (draft v1, FR/EN)

Shown only on the pilot site, only to visitors without GPC/DNT, only after the page is usable (no blocking wall).

**FR**
> **Aidez-nous à améliorer ce site**
> Avec votre accord, nous vous montrons parfois une version différente d'un texte du site et nous mesurons, sans votre nom ni votre courriel, si elle aide les visiteurs à nous joindre. Un identifiant aléatoire est conservé dans votre navigateur pour ce site seulement. Vous pouvez retirer votre accord en tout temps (lien « Expériences » en bas de page).
> [Accepter] [Refuser] — [En savoir plus]

**EN**
> **Help us improve this site**
> With your permission, we sometimes show you a different version of some text on this site and measure, without your name or email, whether it helps visitors reach us. A random identifier is kept in your browser for this site only. You can withdraw at any time ("Experiments" link in the footer).
> [Accept] [Decline] — [Learn more]

The text is versioned (`exp-consent-v1`). Any wording change creates a new version, and the visitor is asked again.

## 5. Proposed retention and withdrawal

| Data | Proposal |
| --- | --- |
| Consent record (purpose, version, time, site) | Kept as evidence for as long as its assignment exists, then deleted with it |
| Assignment (HMAC subject, variant, revision) | Deleted 90 days after the experiment completes, and never kept more than 180 days after assignment |
| Exposure / conversion events | Same limit as the assignment |
| Aggregate results (counts per variant, no identifier) | Kept with the experiment record |
| Browser identifier | Removed by the prompt script on withdrawal; valid at most 12 months, then asked again |
| Withdrawal | Stops new events immediately; the subject's assignment and events are deleted within 7 days |

The existing privacy page (`/privacy`) has no section on analytics or experiments, and its retention section is generic. A dedicated "Experiments" section (purpose, identifier, retention, withdrawal, contact of the person responsible for personal information) would be added before the pilot.

## 6. What has to exist before the first visitor is enrolled

1. Owner gates already listed in [GO_LIVE_RUNBOOK.md](GO_LIVE_RUNBOOK.md): P1a migration approved and applied, #533 → #534 → #535 merged, flag on.
2. P2 build (not started): consent prompt and endpoint, assignment endpoint (server-side, HMAC), exposure/conversion endpoint (idempotent), withdrawal and deletion job, retention job, and tests on the disposable database.
3. takatak.ca registered as an analytics site with its domain verified.
4. Privacy-page update and counsel review of sections 4 and 5.
5. Matt's explicit go for the pilot.

## 7. Decisions for Matt

- [x] Mechanism: A (proposed) — **decided 2026-12-06: A**
- [x] Pilot site: takatak.ca (proposed) — **decided 2026-12-06: takatak.ca**
- [x] Consent text v1: approve, edit, or send to counsel first — **decided 2026-12-06: approved as draft for counsel review**
- [x] Retention: 90 days after completion / 180-day cap / 7-day withdrawal (proposed), or other values — **decided 2026-12-06: as proposed**
- [x] Counsel review: who, and before which step — **decided 2026-12-06: required before any visitor is enrolled**
- [x] Go to start the P2 build on a draft branch (code only; nothing enabled) — **decided 2026-12-06: go**

— Taktak

