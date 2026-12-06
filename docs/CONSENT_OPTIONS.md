# P2 — consent mechanism options (no decision taken)

Prepared 2026-12-06 by **Taktak** for Matt's decision. This document lists options only and recommends none. It is not legal advice: the chosen option must be reviewed against Québec's Law 25 (private sector act, notably s. 8.1 on technologies able to identify, locate or profile, and the consent rules) by qualified counsel before any visitor is enrolled.

## What already exists (verified in V1 `main` 3af9ba0d)

- `public/takatak-analytics.js` is cookie-free first-party analytics: no cookies, no storage, honours Global Privacy Control and Do Not Track. Visitors are counted with a **daily** hash derived from IP and user agent.
- The P0 policy (`src/lib/intelligence/experiments/policy.ts`, served) assigns only with consent evidence: status `granted`, purpose `analytics_experimentation`, a version, a timestamp and an optional expiry. It refuses denied, withdrawn and expired consent. The subject must be an opaque UUID issued **after** consent, never an email, IP address, phone, auth id or the daily `visitorHash`.
- The P1a schema (#533) stores only an HMAC of the subject, plus `consentVersion` and `consentedAt` (both required) on each assignment.
- The website privacy manager handles marketing-communication consent. No experimentation consent exists yet.

## Requirements for every option (from the reviewed design)

- Off by default. Nothing happens before an explicit opt-in.
- GPC/DNT: never enrolled, never asked again in that session.
- Withdrawal as easy as opting in; it stops new events at once and triggers deletion or anonymization of that subject's assignment and events.
- A versioned consent text in FR and EN; a version change requires asking again.
- Server-side evidence: purpose, version, time, site, tenant; no raw identifier in the database.
- Retention limit decided before launch (to be chosen; not set here).

## Options

### A. TAKATAK first-party consent prompt in the site snippet

The site snippet shows a small FR/EN prompt dedicated to experimentation on the client's verified site. On "Accept", the server issues an opaque UUID, kept in first-party storage on that site, and records the consent (purpose, version, time).

- For: full control of wording, versioning and evidence; matches the P0 contract exactly; works for anonymous visitors.
- Against: adds a prompt to client sites, which may already have one; we own the UI, accessibility and translations; first-party storage needs its own disclosure in the client's privacy policy.
- Build: prompt component, consent endpoint (rate-limited, origin-checked), consent table or extra columns, withdrawal link.

### B. Reuse the client site's existing consent manager (CMP)

The snippet reads a consent signal the site already collects, through a documented hook or a standard framework, and enrolls only on an explicit grant mapped to experimentation.

- For: one prompt for the visitor; fits sites that already run a CMP.
- Against: signals vary from site to site and are often bundled ("analytics" ≠ "experimentation"); weaker server-side evidence (we receive a claim, not the dialog); every new CMP needs an integration and a test; the client becomes responsible for the wording.
- Build: an adapter per supported signal, a strict mapping table, a fallback to option A or to "no enrollment".

### C. Signed-in users only (TAKATAK AUTH)

Experiments run only for people signed in through TAKATAK AUTH on the client's property. They grant experimentation consent in their account settings, and the subject is a server-generated pseudonym tied to the account.

- For: strongest evidence and easiest withdrawal (account setting); no anonymous tracking at all.
- Against: small audience (most website visitors are anonymous), so conversion tests on public pages are mostly impossible; requires sites that use TAKATAK AUTH.
- Build: an account-level consent setting, a pseudonym table, and a server-side assignment call from authenticated pages.

### D. Consent-free aggregate mode (no identifier, no storage)

Randomize per page view on the server, without any identifier or storage. Store aggregate counts per variant only, in the spirit of the existing cookie-free analytics.

- For: no prompt, no personal identifier, consistent with today's analytics stance.
- Against: assignment is not sticky (a visitor can see A then B), which adds statistical noise and visual flicker; the funnel cannot be attributed beyond one page; the current P0 policy and P1a schema require consent and a subject, so the policy and schema would change. Whether s. 8.1 is triggered still needs counsel.
- Build: policy variant, aggregate-only counters, no assignment rows.

## Comparison

| | A. Own prompt | B. Client CMP | C. Signed-in only | D. Aggregate |
| --- | --- | --- | --- | --- |
| Works for anonymous visitors | Yes | Yes | No | Yes |
| Sticky assignment | Yes | Yes | Yes | No |
| Evidence held server-side | Strong | Weak to medium | Strong | No subject (no identifier) |
| Fits P0 + P1a as built | Yes | Yes, with a mapping | Yes | No (changes needed) |
| Extra prompt on client sites | Yes | No | No | No |
| Build effort | Medium | Medium per CMP | Medium | Low to medium |

## Decisions needed from Matt (none made here)

1. Which option(s): one, or a combination (for example A with B where a CMP exists).
2. Consent text owner and the first version (FR/EN).
3. Retention period for assignments and events, and what happens on withdrawal (delete or anonymize).
4. Whether counsel review is required before the first pilot, and on which client site the pilot runs.

— Taktak
