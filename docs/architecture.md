# Architecture

> Status: agreed pilot shape for a $0 budget — Vercel landing page, Render free web service as the HTTP-triggered agent/API, Supabase as the external storage layer. No infrastructure has been created yet.

## The rule that prevents data loss

**Nothing permanent is stored on Render, Vercel, or GitHub at runtime.**

| Platform | What it keeps | What happens to anything written there |
| --- | --- | --- |
| **Vercel** | A built copy of the static landing page (HTML/CSS/JS) | Every deploy replaces the build. There is no writable persistent disk for the app. |
| **Render free web service** | The running app process and its temporary filesystem | Files written locally are lost on every redeploy, restart, or spin-down. Free services cannot attach a persistent disk. |
| **GitHub** | Source code, SQL migrations, workflow files, issues | Not a runtime database. Do not store lead data or app state here, especially while the repo is public. |
| **Supabase Free (external)** | Postgres database (500 MB), file storage (1 GB), and Auth | **Persists across Render and Vercel deploys.** This is where all app data and uploaded/generated files live. |

So the answer to "where does storage come from?" is: **a free Supabase project, not Render's disk, not Vercel, and not S3.** Render and Vercel stay disposable; Supabase holds the state.

- No credit card is needed for Supabase Free.
- It does not expire after 30 days like Render's free Postgres.
- It pauses after 7 days of low activity; a few daily requests (for example, a daily agent or heartbeat request) keep it active, and it can be restored from the dashboard for up to a year.
- It has no downloadable backups on Free: keep schema changes in git migrations and export important data periodically.

## Agent workspace: where each part lives

An agent's "workspace" is split by what kind of thing it is. The agent's **code and instructions** live in GitHub; its **runtime workspace and state** live in Supabase.

| What it is | Examples | Where it lives | What happens on deploy |
| --- | --- | --- | --- |
| **Agent code + versioned instructions** | System prompts, tool handlers, workflow definitions, score rubric defaults | GitHub repo; deployed to Render | Replaced with the new commit on every push — this is how an instruction update reaches Render |
| **Admin-tunable configuration** | Active campaigns, scoring weights, enabled agents, target services | Supabase Postgres settings tables | Unchanged; editable from the dashboard without a redeploy |
| **Agent memory and work state** | Notes, task queue, `agent_runs`, checkpoints, lead candidates, summaries | Supabase Postgres (rows and JSONB) | Unchanged and safe |
| **Workspace files** | Uploaded documents, generated reports, exports, images, scraped source snapshots | Supabase Storage bucket; metadata/path in Postgres | Unchanged and safe |
| **Throwaway scratch** | Temporary download or intermediate file for one request | Render local disk / temp directory | Wiped freely; never the only copy of anything |

A push to GitHub updates the agent by triggering a Render redeploy: Render builds the new commit and restarts the service with the new code/instructions. Its local scratch is wiped, but Supabase is untouched, so the agent's workspace (leads, memory, queued tasks, files) is exactly as it left it. The next HTTP request picks up the new instructions and continues from stored state.

Useful workspace tables to start with:

- `agent_tasks` — queue of work items (`queued`, `running`, `done`, `failed`), input payload, checkpoint/step state, attempts, timestamps.
- `agent_runs` — one row per execution attempt with counts, duration, error summary, and which agent/instruction version ran.
- `workspace_notes` or `agent_memory` — text/JSONB notes the agent writes and reads (for example, learned source quirks or campaign context).
- `workspace_files` — bucket, object path, content type, size, checksum, owner, created_at; the actual bytes are in Supabase Storage.

Limits to remember: Postgres is not an operating-system filesystem. Agent tools must read/write through Supabase queries and Storage APIs. If a library insists on local files, download them from Supabase Storage to Render's temp directory at the start of the request and upload the result back before returning. For anything too long for one request, save progress in `agent_tasks` and continue in a later request or a GitHub Actions/paid worker run.

For instructions, a useful split is:

- **Static instructions and code** (things that should be reviewed and versioned) live in GitHub; pushing them updates Render.
- **Operating settings** (which services are active, scoring thresholds, daily limits) live in Supabase and can be changed from the admin dashboard without waiting for a deploy.

## Target pilot architecture

```mermaid
flowchart TB
    Visitor[Visitor] --> FE["Vercel<br/>static landing page + /admin SPA"]
    Admin[Business owner / admin] --> FE

    FE -->|"form submit / analytics / agent trigger<br/>HTTPS"| API["Render free web service<br/>ONEROOF API + HTTP-triggered agents"]
    FE -->|"sign in"| Auth["Supabase Auth"]
    FE -->|"JWT for admin calls"| API

    API -->|"read/write records<br/>(service-role key)"| DB[("Supabase Postgres<br/>leads, events, agent runs,<br/>SEO tasks, files metadata")]
    API -->|"upload/download files<br/>(1 GB free)"| Files[("Supabase Storage")]
    API -->|"short, allowed API calls"| External["Lead data / enrichment / LLM APIs"]
    API -->|"approved SEO change:<br/>commit or pull request"| GH["GitHub repo"]
    GH -->|"auto-deploy"| FE
```

### Component responsibilities

| Component | Host | Responsibility | Must never hold |
| --- | --- | --- | --- |
| **Landing page + admin SPA** | Vercel (Hobby while prototyping; see note below) | Marketing page, lead form, admin login UI, dashboard screens. Calls Render over HTTPS. | Supabase service-role key, GitHub token, LLM keys, any server secret |
| **ONEROOF API + HTTP-triggered agents** | Render Web Service (Free: 0.1 CPU, 512 MB RAM) | Verifies admin JWTs; accepts public form submissions/events; runs short agent actions (lead research, scoring, SEO analysis); reads/writes Supabase on every request; returns JSON | Persistent state on its local disk |
| **Postgres** | Supabase (Free) | System of record: services, leads, lead events, site analytics, agent runs, SEO recommendations, outreach drafts, admin users | — |
| **File storage** | Supabase Storage (Free, 1 GB) | Uploaded/generated files, exports, documents; store metadata + path in Postgres | Relational records, secrets |
| **Auth** | Supabase Auth (included) | Invite-only admin login and sessions | Open public sign-up |
| **Source control** | GitHub | Code, SQL migrations, workflow files, issues, project board; applying approved static-site SEO changes | Lead data, API keys, `.env` files |
| **Object storage later (optional)** | Cloudflare R2 (10 GB free, S3-compatible) or AWS S3 | Extra files/backups if 1 GB is outgrown | Live relational database |

### What each piece is for

- **Vercel landing page:** fast static site. On a form submit or page view, it makes an HTTPS request to the Render API. It never writes to its own disk.
- **Render web service:** stateless worker. It wakes on an HTTP request (free tier: about a minute cold start after 15 minutes idle), does its work, writes results to Supabase, and returns a response. If it is redeployed or restarted, nothing is lost because it owns no data.
- **Supabase:** the only place data lives. Leads, analytics events, agent-run history, SEO task results, admin accounts, and files all live here. Both Render and the admin dashboard reach it over HTTPS using keys kept in environment variables.

## How the intended agent actions work

### Landing page lead → lead research / scraping

1. A visitor submits the form on the Vercel landing page.
2. The page calls `POST /api/leads` (or a dedicated event endpoint) on Render.
3. Render validates and rate-limits the request, stores the lead and event in Supabase, and creates an `agent_runs` row.
4. If the action is short enough for one HTTP request, Render can run the lead-scout step immediately: query allowed data sources, normalize, dedupe against existing Supabase leads, score, and save candidates in Supabase.
5. If the action would be long or calls many external sources, Render stores the task and returns quickly; a scheduled/long-running runner (GitHub Actions, or later a paid Render worker) picks it up. The next HTTP request or dashboard refresh reads results from Supabase.

Free-tier limits to design around:

- Keep each HTTP-triggered job short. Render can restart or spin down a free service, so progress must be saved to Supabase in small batches.
- Rate-limit public triggers so a stranger cannot spam form submissions to burn through external API credits or CPU.
- Render free services can be suspended for an unusually high volume of outbound traffic. Keep scraping light, use official APIs where possible, and never use aggressive crawling against a source that forbids it.
- Do not keep the service artificially awake with pings. A paid Render instance/worker removes these limits later.

### Analytics → SEO optimization

1. The landing page sends page-view/conversion events to Render; Render stores them in `site_events` in Supabase. (First-party analytics avoids needing another account.)
2. An agent run (triggered by the dashboard button, a webhook, or a schedule) reads those events plus the landing page's current metadata, and writes concrete recommendations to `seo_recommendations` (title, meta description, headings, missing content, priority, reason, status).
3. The owner reviews and approves them in the admin dashboard.
4. **Applying a change to a static Vercel page is a deploy, not a file edit.** The approved change is committed/opened as a pull request in GitHub (via the GitHub API); Vercel automatically rebuilds and deploys. The agent cannot persistently rewrite files inside the running Render or Vercel service.
5. Results and history stay in Supabase, so a redeploy never wipes the analytics or recommendations.

If the page later becomes server-rendered or fetches content dynamically, some SEO changes can be applied via data instead of a rebuild, but the pilot should assume static edits go through GitHub.

### File uploads / generated files

- Upload from the browser or Render to **Supabase Storage** (for example, a private `oneroof-files` bucket).
- Store the file path, owner, and metadata in Supabase Postgres.
- Serve files through short-lived signed URLs or a Render endpoint that checks admin auth.
- Never write uploads to Render or Vercel's local filesystem.

## Why not S3, and why not SQLite on Render?

- **S3 is object storage, not a database.** It stores whole files and cannot run SQL queries, log users in, or update individual lead records. Even paid S3 cannot replace Postgres for the admin dashboard and pipeline.
- **SQLite on Render Free loses data.** A free Render service has an ephemeral filesystem. A SQLite file written there disappears on redeploy, restart, or spin-down. Running SQLite on a persistent disk requires a paid Render instance with a paid disk, which breaks the $0 rule.
- **SQLite on S3 does not work as a live database.** SQLite needs a local filesystem with working file locks. Tools like Litestream can copy SQLite changes to object storage as a backup, but the database itself still needs a real disk somewhere.
- **You do not need AWS for this build.** If storage needs outgrow Supabase's 1 GB file allowance, Cloudflare R2 has a permanent 10 GB/month free tier with an S3-compatible API, so the AWS CLI and S3-style tools still work. AWS's own new-account free plan is a 6-month credit trial, not a permanent free tier; see [tooling-and-storage.md](tooling-and-storage.md).

## Vercel Hobby note (separate from storage)

Vercel's free Hobby plan is fine for building, testing, and showing the landing page, but its Fair Use Guidelines restrict Hobby to **non-commercial personal use**, and team collaboration on private repos needs Pro. Because ONEROOF is intended to be a commercial sales/brokerage business, there are three honest options when it is ready to launch publicly:

1. Move the static landing page to a free commercial-friendly host such as **Cloudflare Pages** or **Render Static Site** (the frontend build is portable).
2. Upgrade to **Vercel Pro** (from $20/month + seats) once revenue justifies it.
3. Keep Vercel Hobby for internal previews only, not the public commercial launch.

This does not change the storage plan: Supabase remains the external storage either way.

## Data model (first sketch)

Final schema will be written as SQL migrations in `supabase/migrations/` during the build phase.

| Table | Purpose | Notes |
| --- | --- | --- |
| `admin_users` | Maps Supabase Auth users to admin roles | Invite-only; enforced by API and RLS |
| `services` | ONEROOF service catalog | Name, slug, description, active flag, sort order |
| `leads` | Inbound leads and agent-found prospects | Source, contact fields, service interest, status, score + reason, owner, consent fields, timestamps |
| `lead_events` | Timeline of lead activity | Created, status changed, note added, agent scored, draft approved/sent |
| `site_events` | Landing-page analytics | Event name, path, referrer/UTM, anonymous session ID; no sensitive PII |
| `agent_runs` | One row per agent execution | Agent type, trigger, status, started/finished, counts, error summary, requested_by |
| `seo_recommendations` | SEO findings and their status | Page, field, current value, proposed value, reason, priority, status (proposed/approved/applied/rejected), GitHub PR link |
| `outreach_drafts` | Draft messages awaiting/after approval | Lead, channel, subject/body, status, approved_by/at, sent_at |
| `files` | Metadata for files stored in Supabase Storage | Bucket, object path, owner, content type, size, created_at |
| `suppression_list` (later) | Contacts who must not be contacted | Added when sending exists |

Security baseline:

- Row Level Security on every table, default deny.
- Admin access checked in the API and via RLS helper/JWT claims.
- The Supabase service-role key and all external API keys live only in Render environment variables (and later in the agent runner's secrets). The browser only gets the publishable/anon key.
- Public writes go through the Render API so validation, rate limiting, and anti-spam live in one place.

## Authentication and authorization

| Identity | How it authenticates | What it can do |
| --- | --- | --- |
| **Business owner** | Supabase Auth invite-only account, MFA recommended | Full app admin: analytics, leads, pipeline, SEO recommendations, approvals, trigger agents, manage admins |
| **Builder / operator** (optional) | Separate Supabase Auth account invited by owner | Only the permissions the owner grants |
| **Public visitor** | None | Read landing page, submit a lead, emit anonymous analytics events |
| **Agent actions** | Server-side code inside Render (or a later runner) using secrets from env/secret store | Read campaign criteria, call allowed APIs, write leads/runs/SEO suggestions; no dashboard login |

Platform accounts (Render, Vercel, GitHub, Supabase, domain) are infrastructure access and are separate from app admin access. See [access-and-ownership.md](access-and-ownership.md).

## Secret boundaries

| Secret | Where it lives | Who can read it |
| --- | --- | --- |
| Supabase anon/publishable key | Vercel frontend build/env | Public (safe by design with RLS) |
| Supabase service-role key | Render API environment variables | Render server code only — never the browser or repo |
| Lead source / LLM provider keys | Render API environment variables (or agent-runner secrets) | Server/agent code only |
| GitHub fine-grained token for applying SEO changes | Render API environment variables | Server only, scoped to this repository |
| Email provider key (future) | Render API environment variables | Server only |
| Render API key / deploy hook | GitHub Actions secrets or password manager | Deploy automation only |
| Vercel token | Local CLI config / secret store | Only if/when automated deploys need it |

## Availability and failure handling

| Failure | Effect | Mitigation |
| --- | --- | --- |
| Render free service is asleep | First HTTP request waits ~1 minute | Show a clear "waking agent" status in the UI; queue/retry the task; upgrade to a paid instance if it hurts conversion |
| Render restarts/redeploys mid-request | In-flight request lost; local files lost | Stateless API; save progress to Supabase in small batches; idempotent writes |
| Long scraping/API job exceeds request lifetime | Request fails | Keep synchronous jobs short; queue heavier jobs for a scheduled/long runner; record failures in `agent_runs` |
| Supabase Free project pauses | API/data calls fail until restored | A few daily requests avoid pause; surface errors clearly; restore from dashboard |
| Free Render outbound traffic too high | Service suspension risk | Light, rate-limited, API-first research; move heavy scraping to a proper runner/paid worker later |
| Bandwidth cap reached | Render suspends free services for the month (no payment method) | Keep pages/assets light; monitor usage; don't attach a card accidentally |
| Secret leaked | Abuse / unexpected bills | Rotate keys; scoped keys; no secrets in repo or public logs |

## Domains and environments

- **Local:** frontend dev server + local API; Supabase local stack or a separate dev project (decided at build time).
- **Production pilot:** Vercel static frontend (preview) + Render free web service + Supabase Free. Use the provided `*.vercel.app` and `*.onrender.com` URLs until a custom domain is bought.
- **When a domain exists:** for example `www.oneroof.example` pointing to the frontend and `api.oneroof.example` (or a proxied `/api` path) pointing to Render. Render Hobby includes 2 custom domains; a domain is the only likely unavoidable cash cost (~$10–15/year).
- **CORS:** allow only the production frontend origin and local dev origin(s); never `*` on authenticated endpoints.

## Upgrade path (only when revenue exists)

1. **Vercel Pro** ($20/month + seats) if keeping Vercel for commercial hosting and collaboration matters — or move the static frontend to a free commercial-friendly host instead.
2. **Render paid web instance** ($7/month) to remove cold starts and give more CPU/RAM.
3. **Render background worker** ($7/month compute) or **cron job** (from about $1/month) if agent work outgrows HTTP-triggered requests and GitHub Actions.
4. **Supabase Pro** (from $25/month; check current pricing) to remove project pausing, add backups, and raise limits.
5. **Cloudflare R2** (free 10 GB) for extra object storage; paid tiers only if files exceed that.
6. **Custom domain** (~$10–15/year).

No step requires throwing away the frontend, API, Supabase schema, or stored data.

## Sources

- Render: [Deploy for Free](https://render.com/docs/free), [Web Services](https://render.com/docs/web-services), [Static Sites](https://render.com/docs/static-sites), [Background Workers](https://render.com/docs/background-workers)
- Vercel: [Fair Use Guidelines](https://vercel.com/docs/limits/fair-use-guidelines), [Hobby Plan](https://vercel.com/docs/plans/hobby), [Troubleshoot project collaboration](https://vercel.com/docs/deployments/troubleshoot-project-collaboration)
- Supabase: [About billing](https://supabase.com/docs/guides/platform/billing-on-supabase), [Project pausing](https://supabase.com/docs/guides/platform/free-project-pausing)
- Cloudflare: [R2 pricing](https://developers.cloudflare.com/r2/pricing/)
- Litestream: [Replicating to Amazon S3](https://litestream.io/guides/s3)

Verified 14 December 2026.
