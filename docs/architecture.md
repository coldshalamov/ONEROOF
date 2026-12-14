# Architecture

> Status: recommended v0 architecture for a $0 budget. No infrastructure has been created yet.

## Goals and constraints

1. Serve a public landing page and a private admin dashboard from the same repository.
2. Let the owner (and trusted agents) run lead-finding workflows in the background without babysitting a laptop.
3. Spend **$0** during the pilot, with no payment method attached to any free account.
4. Give the business owner real administrative control rather than keeping them as a guest on someone else's accounts.
5. Avoid dead ends: every piece should be replaceable or upgradable without starting over.

## Why the original "static site + background agent" instinct needs adjusting

A static site is just files on a CDN. It cannot safely hold an AI or data-provider API key, and it cannot keep a long-running process alive. Something server-side has to exist.

The original idea — **Vercel frontend + Render backend** — is a sound long-term shape. Two things make it unsuitable for the $0 launch as-is:

| Issue | Detail |
| --- | --- |
| **Vercel Hobby is non-commercial only** | Vercel's Fair Use Guidelines restrict Hobby to non-commercial personal use. All commercial use requires Pro or Enterprise. ONEROOF is a commercial sales/brokerage business, so a production ONEROOF site on Vercel Hobby would break the terms. |
| **No free team collaboration on Vercel Hobby** | Hobby has no team collaboration features; private-repository collaboration is not supported. Pro adds team seats and costs money. |

The second issue — Render's free web service being unsuitable for reliable background work — is real, but the fix is to separate **the API** from **the agent runtime** instead of abandoning a web service altogether.

## Recommended v0 architecture

```mermaid
flowchart TB
    subgraph Public["Public internet"]
        Visitor[Visitor / lead]
        Admin[Business owner / admin]
    end

    subgraph Render["Render Hobby workspace (one member)"]
        FE["Static site<br/>Landing page + /admin SPA<br/>CDN-hosted, no secrets"]
        API["Web service (Free)<br/>ONEROOF API<br/>JWT auth, CRUD, analytics,<br/>agent dispatch, approvals"]
    end

    subgraph Supabase["Supabase (Free)"]
        Auth["Auth<br/>invite-only admin accounts"]
        DB[("Postgres + RLS<br/>leads, pipeline, events,<br/>agent_runs, drafts")]
    end

    subgraph GitHub["GitHub (private repo before real data)"]
        Repo["Source code + migrations + workflow definitions"]
        Actions["GitHub Actions runners<br/>scheduled + workflow_dispatch<br/>lead-agent jobs"]
    end

    subgraph External["Approved external APIs"]
        Sources["Lead data sources"]
        LLM["LLM / enrichment providers"]
    end

    Visitor --> FE
    Admin --> FE
    FE -->|"sign in"| Auth
    FE -->|"HTTPS + Bearer JWT"| API
    API -->|"verify session, read/write via server key"| DB
    API -->|"workflow_dispatch"| Actions
    Actions -->|"write results via service key"| DB
    Actions --> Sources
    Actions --> LLM
    API -->|"approval queue / analytics"| FE
    Actions -.->|"status visible in dashboard"| Repo
```

### Component responsibilities

| Component | Host | Responsibility | Must never hold |
| --- | --- | --- | --- |
| **Landing page + admin SPA** | Render Static Site (Free) | Marketing page, lead form, login UI, dashboard screens | Supabase service-role key, GitHub token, LLM keys, other server secrets |
| **ONEROOF API** | Render Web Service (Free plan: 0.1 CPU, 512 MB RAM) | Public lead intake, JWT verification, admin-only data endpoints, analytics queries, outreach approval, dispatching agent runs | Persistent state on disk |
| **Postgres** | Supabase (Free) | Source of truth for leads, activities, pipeline, agent runs, drafts, events. No Render persistent disk needed. | — |
| **Object storage (later, if needed)** | Supabase Storage / R2 / S3 | Uploads, exports, backups. **Not** the database: S3 cannot run SQL or serve as SQLite's live disk. | Application secrets, live relational data |
| **Auth** | Supabase Auth | Admin sign-in and session tokens | Open public sign-ups |
| **Agent jobs** | GitHub Actions | Scheduled and manually triggered lead research, dedupe, scoring, drafting, reporting | Long-lived secrets in code or data in public logs |
| **Source control** | GitHub | Code, migrations, workflow definitions, issues, project board | Any secrets or real lead data in public phase |

Render provides both the static site and the web service in the same workspace. That keeps billing, ownership, and deployment in one place while the budget is $0. The frontend is a static build with no Render-specific logic, so moving it to Vercel Pro or another static host later is a hosting change, not a rewrite.

## Why GitHub Actions runs the agents

Render's free web service:

- sleeps after 15 minutes without inbound traffic and takes about a minute to wake;
- has a 512 MB RAM limit and an ephemeral filesystem;
- cannot use free background workers or cron jobs (those service types require paid compute);
- can be suspended if it initiates an unusually high volume of outbound public traffic (for example, aggressive scraping or many external API calls).

Putting scheduled agent work inside the web service would mean either keeping it artificially awake (fragile and against the spirit of the free tier) or losing runs whenever it sleeps. Using GitHub Actions as the agent compute plane avoids all of that:

- **Schedules:** a workflow on a cron schedule runs the agent job without the Render API being awake.
- **On-demand:** the dashboard asks the API to start a run; the API calls GitHub's `workflow_dispatch` API with a fine-grained token, and the Actions job does the work.
- **Status:** the job writes progress and results into Supabase (`agent_runs`, `leads`, `outreach_drafts`); the dashboard reads those tables through the API.
- **No PII in logs:** the workflow writes only opaque run IDs and aggregate counts to its public-visible output. Details live in Supabase. This is mandatory while the repo is public; move to a private repo before live data anyway.

Trade-offs to accept at $0:

- Scheduled workflows can be delayed during peak load (GitHub recommends avoiding the top of the hour).
- Free included Actions compute for private repositories is limited; long browser-automation jobs will eat it quickly. Prefer API-based sources and short jobs.
- GitHub Actions has a maximum job duration, so a run must be designed as short, resumable steps rather than one endless worker.
- If a run is triggered while another is active, use concurrency groups and a run lock so two agents do not duplicate work.

When there is revenue, the clean upgrade is a Render background worker (paid, always-on) or Render cron job; the agent code and database schema do not need to change if the job is written as a standalone command.

## Core flows

### 1. Visitor submits a lead

1. The visitor loads the static landing page from Render's CDN.
2. The lead form posts to `POST /api/leads` on the ONEROOF API with explicit consent text.
3. The API validates input, applies rate limiting/anti-bot protection, inserts the lead into Supabase, and records a `lead_created` event with source/UTM data.
4. The API returns a neutral success message. No internal IDs or scoring details are exposed.
5. The admin dashboard shows the new lead immediately.

### 2. Admin signs in and uses the dashboard

1. The admin signs in through Supabase Auth (invite-only account, MFA recommended).
2. The browser holds the Supabase session (access + refresh tokens) and the publishable anon key only.
3. Dashboard data requests go to the ONEROOF API with `Authorization: Bearer <access_token>`.
4. The API verifies the token, checks that the user is an active admin, and queries Supabase server-side with the service-role key (or a narrowly scoped database role).
5. Analytics are computed from SQL views/queries; the UI renders charts, lists, and detail panels.
6. A signed-out or non-admin user receives `401`/`403` and sees nothing.

### 3. Agent run (manual or scheduled)

1. **Schedule:** GitHub Actions starts `lead-agent.yml` on a cron schedule.
   **Manual:** admin clicks "Run lead scout"; API writes a `queued` row in `agent_runs` and calls GitHub `workflow_dispatch` with a run ID/inputs.
2. The Actions job claims the run with an atomic database update (only one worker can claim it), marks it `running`, and fetches active campaign criteria from Supabase.
3. The agent step pulls candidates from approved sources, normalizes/deduplicates against existing leads, and stores raw provenance.
4. The scoring step assigns an explainable score and recommended service.
5. The drafting step optionally creates an `outreach_draft` with status `pending_approval`; nothing is sent.
6. The job marks the run `succeeded` or `failed` with counts, duration, error summary, and tokens/cost where applicable.
7. The dashboard shows the new leads, drafts, and run summary. The admin approves, edits, or rejects drafts.

### 4. Outreach (human-approved)

- v0 only creates drafts and records the admin's decision.
- Sending is added later through an email provider's HTTPS API (Render blocks outbound SMTP ports 25/465/587). Sending requires an approved draft, a valid unsubscribe/consent mechanism, and rate limits.
- Every sent message is logged on the lead's timeline.

## Agent run model

```mermaid
stateDiagram-v2
    [*] --> queued: schedule or admin click
    queued --> running: single worker claims atomically
    running --> succeeded: results saved
    running --> failed: error summary saved
    running --> cancelled: admin cancels / timeout
    failed --> queued: retry with same run key
    succeeded --> [*]
```

Rules that keep runs safe:

- **Idempotency:** every run has a unique key; lead dedupe uses normalized email/domain/phone plus source ID. A retry must not create duplicates.
- **Checkpointing:** write progress per batch (for example, 25 leads) so a timeout does not lose everything.
- **Concurrency lock:** one active run per agent type (GitHub Actions `concurrency` plus a database lock).
- **Secrets:** provider keys live in GitHub Actions secrets (and Render env vars for the API), never in code or the database.
- **Redaction:** logs store counts/status; lead PII stays in Postgres.
- **Kill switch:** an admin can disable schedules/triggers from the dashboard or disable the workflow in GitHub.

## Data model (first sketch)

Final schema will be written as SQL migrations in `supabase/migrations/` during the build phase.

| Table | Purpose | Notes |
| --- | --- | --- |
| `admin_users` | Maps Supabase Auth users to admin roles | Invite-only; role check enforced in API and RLS |
| `services` | ONEROOF service catalog | Name, slug, description, active flag, sort order |
| `leads` | People/businesses who may need a service | Source, contact fields, service interest, status, score, owner, consent fields, timestamps |
| `lead_events` | Timeline of lead activity | Created, status changed, note added, agent scored, draft approved/sent |
| `agent_runs` | One row per agent execution | Agent type, trigger, status, started/finished, counts, error summary, requested_by |
| `outreach_drafts` | Draft messages awaiting/after approval | Lead, channel, subject/body, status, approved_by/at, sent_at |
| `site_events` | Landing-page analytics | Event name, path, referrer/UTM, anonymous session ID; no sensitive PII |
| `suppression_list` (later) | Contacts who must not be contacted | Added when sending exists |

Security baseline for Supabase:

- Row Level Security enabled on every table, default deny.
- Admin access checked through an `is_admin()` helper or JWT claims; anon role gets only what the public site truly needs.
- Service-role key is used only in server/agent environments.
- Public lead intake goes through the API (not directly to Supabase) so validation, rate limiting, and anti-spam live in one place.

## Authentication and authorization

| Identity | How it authenticates | What it can do |
| --- | --- | --- |
| **Business owner** | Supabase Auth invite-only account, MFA recommended | Full app admin: analytics, leads, pipeline, approvals, trigger agents, manage admin list |
| **Builder / operator** (optional) | Separate Supabase Auth account invited by owner | Only the permissions the owner grants (e.g., admin or operator) |
| **Agent jobs** | GitHub Actions secrets + Supabase service-role key or a scoped DB role | Read campaign criteria, write leads/runs/drafts; cannot sign into the dashboard |
| **Public visitor** | None | Read landing page, submit a lead, emit anonymous analytics events |

Platform accounts (Render, GitHub, domain) are **infrastructure access** and are separate from app admin access. See [access-and-ownership.md](access-and-ownership.md).

## Secret boundaries

| Secret | Where it lives | Who can read it |
| --- | --- | --- |
| Supabase anon/publishable key | Static frontend build/env | Public (safe by design) |
| Supabase service-role key | Render API env, GitHub Actions secrets | Server/agents only — never the browser |
| GitHub fine-grained token for `workflow_dispatch` | Render API env | API server only |
| Lead source / LLM provider keys | GitHub Actions secrets (and API env only if the API calls them) | Agent jobs/server only |
| Email provider key (future) | Render API env | API server only |
| Render API key / deploy hook | GitHub Actions secrets or human password manager | Deploy automation only |
| Domain registrar login | Business owner's password manager | Owner + delegated builder as needed |

## Availability and failure handling

| Failure | Effect | Mitigation |
| --- | --- | --- |
| Render free API is asleep | First request waits ~1 minute | Show a clear "waking server" loading state; retry once; landing page stays static and fast; upgrade to paid instance if this hurts conversion |
| Render restarts/spins down mid-request | In-flight request lost; local files lost | Stateless API; all state in Supabase; idempotent writes |
| GitHub scheduled run delayed or dropped | Agent run happens later or must be retried | Schedule off the top of the hour; dashboard shows last successful run and flags stale runs; admin can trigger manually |
| Actions job times out or crashes | Run marked failed/partial | Batch checkpoints, retries, run status visible, manual rerun |
| Supabase Free project pauses | API and dashboard data calls fail | A daily agent/database touch normally keeps activity up; surface errors clearly; owner restores from dashboard; upgrade when production-critical |
| Bandwidth cap reached | Render services suspended for the month (if no payment method) | Lightweight images/fonts, no large video from Render, monitor usage |
| Secret leaked | Abuse / unexpected bills | Immediate rotation, scoped keys, no secrets in repo, separate keys per environment |

## Domains and environments

- **Local:** frontend dev server + local API; a separate Supabase project or local Supabase stack (decided at build time).
- **Production:** static site + API on Render; custom domain later (Render Hobby includes 2 custom domains; registration is the only unavoidable cash cost, roughly $10–15/year).
- **Suggested domain shape when a domain exists:** `oneroof.example` for the site and either `api.oneroof.example` or a reverse-proxied `/api` path for the API. Pick one before building auth/CORS. Until then, use the `*.onrender.com` URLs.
- **CORS:** allow only the production frontend origin and local dev origin(s); never `*` on authenticated endpoints.

## Upgrade path (when revenue exists)

1. **Vercel Pro** for the landing page/admin frontend if its CDN, previews, and collaboration are worth $20/month + seats. Static frontend moves as-is; API stays on Render.
2. **Render paid web instance** ($7/month) removes sleep/cold starts and gives more CPU/RAM.
3. **Render background worker** ($7/month compute) or **cron job** (from about $1/month) replaces GitHub Actions as the agent runner for always-on or frequent jobs.
4. **Supabase Pro** ($25/month, check current pricing) removes project pausing, adds backups, and larger limits.
5. **Custom domain** as soon as the brand has a name.
6. Optional: email provider API for sending approved outreach, and a privacy-friendly analytics tool if first-party events are not enough.

No step requires throwing away the frontend, API, or database schema.

## Sources

- Render: [Deploy for Free](https://render.com/docs/free), [Static Sites](https://render.com/docs/static-sites), [Background Workers](https://render.com/docs/background-workers), [Cron Jobs](https://render.com/docs/cronjobs)
- Vercel: [Fair Use Guidelines](https://vercel.com/docs/limits/fair-use-guidelines), [Hobby Plan](https://vercel.com/docs/plans/hobby), [Troubleshoot project collaboration](https://vercel.com/docs/deployments/troubleshoot-project-collaboration)
- GitHub: [Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows), [Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
- Supabase: [About billing](https://supabase.com/docs/guides/platform/billing-on-supabase), [Project pausing](https://supabase.com/docs/guides/platform/free-project-pausing)

Verified 14 December 2026.
