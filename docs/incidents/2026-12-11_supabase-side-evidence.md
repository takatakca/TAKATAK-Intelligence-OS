# takatak.ca instability, 2026-12-10/11 — Supabase-side evidence (read-only addendum)

Signed **Taktak** (Claude, claude.ai cloud session), 2026-12-11 22:50 UTC.

This note adds one thing that the canonical incident note does not have: what the **production Supabase project** saw during the incident. The canonical note, with the public probes, the ranked causes and the owner checklist for the Coolify host, is in takatak-v1 PR #567 (`docs/incidents/2026-12-10_takatak-ca_instability.md` and `docs/incidents/2026-12-11_takatak-ca_followup.md`). The container health-check change it proposes is draft PR #572. This note does not replace either one.

## Method and limits

- Source: the Supabase unified log stream of the production project `pcjfahhlozsseqqevimi` ("TAKATAK User Official Dashboard V1"), read through the Supabase connector's log query tool on 2026-12-11 between about 06:05 and 06:15 UTC. Window: 2026-12-10 21:00 Z to 2026-12-11 06:20 Z.
- Read-only. Aggregate counts only. No user identifier, email, token or client address was copied, except the public address of the takatak.ca host itself (`31.220.96.134`, the DNS A record).
- No SQL ran against the database. One attempt to read the system catalog was refused by the session's safety layer; it was not retried another way.
- Log sources present in that window: `auth_logs` 538 lines, `edge_logs` 492, `auth_audit_logs` 60, `postgres_logs` 47. **The connection pooler (Supavisor) is not in this stream**, so pooler queues and waits stay unverified.

## Findings

**F1. PostgreSQL logged no error, restart or connection exhaustion.** The 47 `postgres_logs` lines are 23 routine timed checkpoints (start and complete) plus one line: `could not receive data from client: Connection reset by peer` at 02:28:47.319 Z, 0.7 s after a checkpoint `immediate force wait` at 02:28:46.644 Z. That pattern fits a backup or maintenance client disconnecting. There is no ERROR, FATAL or PANIC line, no shutdown or startup, and no "too many connections" or "remaining connection slots" line.

**F2. Write activity paused during the outage, but that is weak evidence.** Timed checkpoints only happen after data was written. There were none from 00:23:59 to 01:54:01 Z, which covers the full-503 window (at least 00:56–01:21 Z). Similar gaps also occur in quiet periods (22:38–23:23 Z, 02:38–03:33 Z, 04:23–04:53 Z), so this gap proves nothing by itself.

**F3. Every call from the takatak.ca host to the Supabase API succeeded.** These are the `edge_logs` requests whose client address is the takatak.ca host:

| 15-min bucket (Z) | Requests | 5xx |
| --- | ---: | ---: |
| 2026-12-10 21:45 | 3 | 0 |
| 22:00 | 22 | 0 |
| 23:15 | 51 | 0 |
| 2026-12-11 01:45 | 1 | 0 |
| 02:00 | 1 | 0 |
| 03:30 | 54 | 0 |
| 04:00 | 8 | 0 |
| 04:15 | 91 | 0 |
| 04:30 | 118 | 0 |
| 04:45 | 140 | 0 |
| 06:00 | 31 | 0 |
| 06:15 | 1 | 0 |

- Supabase answered no request with a 5xx. Its longest origin time was 1.9 s.
- From 23:00 Z on, every request got HTTP 200. They were mostly `GET /auth/v1/user` and `POST /auth/v1/token`, which the app server sends while it serves signed-in sessions.
- The only non-200 answers came before the incident (21:45–22:00 Z): 19 `POST /auth/v1/token` returned 400, and 6 `GET /rest/v1/seo_*` returned 404 (see side observations below).

**F4. At 04:36–04:39 Z, the host was serving signed-in users while GitHub could not connect to it.**
- In 3-minute buckets, the host made Auth calls in every bucket from 04:12 to 04:57 Z: 357 calls, all HTTP 200. That includes 20 at 04:36 Z and 44 at 04:39 Z.
- In the same minutes, GUARDIAN runs 48714425408 (created 04:35:50 Z) and 48714596743 (created 04:37:13 Z) failed with `connect ETIMEDOUT 31.220.96.134:443`.
- So the app process and the host's outbound network were working. The failure was on the **inbound** path, and only for some clients. This matches the probes from another vantage point in #567, which saw a mix of 200, 503 and timeouts at 04:37–05:05 Z.

**F5. Context for the first readiness failures.** Readiness reported `database: unavailable` at about 23:21–23:24 Z. A few minutes later (23:27–23:30 Z), the same host completed 51 Auth calls without error. This is context only: it does not show what the database ping saw at 23:21.

## What this rules out, and what it does not

- **Ruled out for 21:45 Z → 06:20 Z:** a Supabase-side outage, meaning a PostgreSQL restart or crash, Postgres-level connection exhaustion, or Auth server errors.
- **Not ruled out:**
  - waits in the Supabase pooler (not in this stream);
  - latency on the network path from the host to Supabase;
  - exhaustion of the app's own Prisma connection pool;
  - host CPU or memory pressure slowing the 2.5 s readiness ping.
- **Net effect:** the evidence points the same way as #567's ranking. The trigger sits on the **host side**: the proxy, the container health check, or host pressure. That is consistent with the coordinator's report that Coolify showed `running:unhealthy` (23:33 EST), and with the liveness-only HEALTHCHECK proposal in #572.

## Side observations (not blocking)

- At about 22:00 Z, the host requested six tables from the production Data API that do not exist in this project. The 404s were for `seo_prospects`, `seo_site_deletion_receipts`, `seo_briefs`, `seo_sites`, `seo_opportunities` and `seo_api_rate_buckets`.
  - This is consistent with the SEO tables belonging to the separate SEOTAKATAK database, which is not yet approved (V1 `docs/DEPLOYMENT.md`).
  - Worth confirming that this SEO path stays off in production.
- The 19 failed token requests (400) at 21:45–22:00 Z came before the incident. They look like failed sign-in or refresh attempts and are not linked to the outage.

## Owner checklist additions (read-only first; nothing here was done by an agent)

1. **Supabase dashboard → Database → connection pooler:** check client connections and wait times for 23:00–01:50 Z and 03:00–05:10 Z. This is the one Supabase signal agents could not see.
2. **Coolify:** check the container health log, restart count and OOM flag, then the Traefik "no available server" and handshake-timeout lines. The exact commands are in #567, "Read-only log checklist for the owner".
3. **Decide #572** (liveness-only container HEALTHCHECK, CI green, mergeable). `docs/INSTRUCTIONS-MATT.md` §1 lets Taktak merge green PRs and redeploy fixes without asking. This session was ordered (2026-12-11 17:34 EST) not to deploy, so it leaves the merge to the next authorized session or the coordinator.

## Queries used (ClickHouse, Supabase log stream; read-only)

```sql
-- sources present
select source, count(*) as n from logs group by source order by n desc;
-- PostgreSQL lines
select timestamp, substring(event_message, 1, 220) as msg
from logs where source = 'postgres_logs' order by timestamp;
-- calls from the takatak.ca host, 15-minute and 3-minute buckets
select toStartOfInterval(timestamp, INTERVAL 15 minute) as bucket,
       countIf(log_attributes['request.headers.cf_connecting_ip'] = '31.220.96.134') as from_host,
       countIf(log_attributes['response.status_code'] >= '500') as http5xx,
       max(toFloat64OrZero(log_attributes['response.origin_time'])) as max_origin_ms
from logs where source = 'edge_logs' group by bucket order by bucket;
-- methods, paths (ids masked) and statuses from the host, per hour
select toStartOfHour(timestamp) as hour, log_attributes['request.method'] as method,
       replaceRegexpAll(log_attributes['request.path'], '[0-9a-f]{8}-[0-9a-f-]{27,}', ':id') as path,
       log_attributes['response.status_code'] as status, count(*) as n
from logs where source = 'edge_logs'
  and log_attributes['request.headers.cf_connecting_ip'] = '31.220.96.134'
group by hour, method, path, status order by hour, n desc;
```

## Current state when this note was written (22:37–22:40 Z)

- GUARDIAN run 48890609173 (dispatched 22:36:52 Z) passed **11/11**. `apex_release` is `d8df45db7059afe4b257b29bb9b797d7f353ed0c`, which equals takatak-v1 `main`. PostgreSQL and Supabase are ok.
- Two direct reads of `https://takatak.ca/api/health/ready`, about one minute apart, both returned HTTP 200 `{"ok":true,"checks":{"process":"ok","database":"ok","supabase":"ok"}}`.
- On the old site, `/signup/` still redirects to `https://takatak.ca/register` and `/invoices/` to `https://takatak.ca/login?next=%2Fdashboard%2Finvoices`.
