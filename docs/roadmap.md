# Roadmap

> Current phase: **Phase 0 — Foundation**. No application code or visual design yet.

## Phase 0 — Foundation (in progress)

**Purpose:** agree on how ONEROOF works, who owns what, and how it is paid for before writing code.

Done:

- [x] Research current free-tier rules for Render, Vercel, GitHub, and Supabase (14 Dec 2026)
- [x] Write product, architecture, access, cost, and design-brief docs
- [x] Create a public GitHub repository for sharing and feedback
- [x] Standardize Render on the dedicated newer ONEROOF account: default `render` CLI profile signed in, legacy profile and API key archived locally outside the repo, old machine-level `RENDER_API_KEY` removed
- [x] Confirm the newer Render workspace exists and has no services yet (14 Dec 2026)
- [x] Verify CLI toolkit: Render CLI (new account), Vercel CLI (installed, Hobby), AWS CLI v2 (installed, unconfigured), `psql` (installed)

Next:

- [ ] Business owner reviews the docs and reacts to the open questions
- [ ] Rename the Render workspace from its default name to something identifiable (optional, in the Render dashboard)
- [ ] Decide GitHub co-ownership: create a free organization with both humans as owners, or keep the personal repo and invite the other person as a collaborator for now
- [ ] Invite the second human to the repository and a GitHub Project board once their GitHub handle is known
- [ ] Confirm the business owner's Supabase organization and domain registrar plan (Render dashboard access for the Owner requires Render Pro later)
- [ ] Convert the repo to **private** before any real lead data, lead sources, or agent secrets are added
- [ ] Decide whether to register a domain now or launch on an `onrender.com` URL first

## Phase 1 — Design specification (not started)

**Purpose:** give the frontend a clear target so the build does not guess. **No UI code in this phase.**

- [ ] Complete [design-brief.md](design-brief.md) with the business owner
- [ ] Confirm Model A (brokerage/referral) vs Model B (multi-service sales house) and the first services
- [ ] Agree landing-page sitemap/sections and draft copy
- [ ] Agree admin-dashboard information architecture:
  - overview metrics
  - leads inbox and lead detail
  - pipeline board/stages
  - agent runs and approvals
  - settings and admin users
- [ ] Choose visual direction and produce a lightweight style guide (colors, type, spacing, components)
- [ ] Produce low-fidelity wireframes for landing page (mobile + desktop) and the admin dashboard
- [ ] Define analytics events and success metrics
- [ ] Owner signs off on the design brief and wireframes

**Exit criteria:** someone who has never seen the project can build the UI from the approved brief and wireframes without asking product questions.

## Phase 2 — MVP build (not started)

**Purpose:** ship the landing page, database, API, and admin login at $0.

- [ ] Choose the frontend framework (static output) and API stack; record the decision
- [ ] Make the repo private before adding environment secrets or real data
- [ ] Create Supabase project (Owner's org): schema migrations, RLS policies, invite-only admin auth
- [ ] Build the public landing page with lead form, consent text, validation, and first-party event capture
- [ ] Build the ONEROOF API:
  - `POST /api/leads` with rate limiting/anti-bot protection
  - admin-authenticated lead/pipeline/analytics endpoints
  - health endpoint
- [ ] Build the admin dashboard overview, leads inbox, pipeline, and login/logout
- [ ] Add seed/demo data that contains no real personal information
- [ ] Add automated checks for schema/RLS and API endpoints
- [ ] Use the dedicated newer ONEROOF Render account/workspace: deploy the static site and free web service; confirm no payment method is attached
- [ ] Smoke-test on mobile and desktop, confirm cold-start behavior is explained in the UI
- [ ] Review bandwidth/build/instance usage in Render dashboard

**Exit criteria:** a test lead submitted on the landing page appears in the Owner's dashboard, and the Owner can log in and move it through the pipeline.

## Phase 3 — Agent pilot (not started)

**Purpose:** let agents do useful prospecting work with a human approving outreach.

- [ ] Agree one narrow ideal-customer profile and scoring rubric
- [ ] Choose approved lead source(s) that work within free limits and terms of service
- [ ] Build `lead-agent` workflow in GitHub Actions (`schedule` + `workflow_dispatch`)
- [ ] Implement: find → normalize → dedupe → score → reason stored with lead
- [ ] Record every run in `agent_runs`; expose run history and stale-run warning in dashboard
- [ ] Add optional draft generation in a human approval queue (no auto-send)
- [ ] Add suppression/consent checks and redaction of logs
- [ ] Run for two weeks, review lead quality and Actions usage, tune criteria
- [ ] Only if clearly justified: add email sending via HTTPS API with Owner approval and unsubscribe handling

**Exit criteria:** scheduled runs reliably add scored, deduplicated leads that the Owner reviews, with no manual intervention beyond approvals and tuning.

## Phase 4 — Paid upgrades (only after revenue)

Trigger an upgrade only when a specific limit is causing lost opportunities:

- Custom domain (first real cash cost, ~$10–15/year)
- Render Starter web service ($7/month) if cold starts hurt
- Render Pro workspace ($25/month) when both humans need Render access or bandwidth exceeds 5 GB
- Vercel Pro ($20/month + seats) if moving the frontend is worth it
- Render background worker / cron (from $7 / ~$1 per month) if Actions is too limiting
- Supabase Pro ($25/month) when production reliability/backups matter

## Decision log

| ID | Decision | Status | Notes |
| --- | --- | --- | --- |
| D1 | Do not run commercial ONEROOF on Vercel Hobby; use Render static site for the $0 frontend | Accepted | Vercel Hobby is non-commercial only and lacks private-repo collaboration |
| D2 | Render web service = API/control plane, not always-on agent runner | Accepted | Free service sleeps; no free workers/cron |
| D3 | GitHub Actions runs scheduled/on-demand agent jobs in v0 | Accepted for pilot | Revisit if Actions limits or delays hurt |
| D4 | Supabase Free for Postgres + Auth + RLS is the system of record; no Render persistent disk | Proposed | Confirm project owner and region before creating; `psql` is available for access |
| D13 | Object storage (if needed) via Supabase Storage, R2, or S3; S3 is never the database | Accepted | AWS Free plan for new accounts is credit-based and lasts 6 months; AWS CLI installed but unconfigured |
| D5 | Render runs on the dedicated newer ONEROOF account; default CLI profile signed in to its workspace | **Accepted** | Legacy profile/API key retired and archived locally; no services created yet. Hobby single seat = account holder; Owner has app admin + GitHub co-ownership; Render Pro needed for an Owner dashboard seat |
| D6 | GitHub co-ownership via free organization | **Pending** | Needs second person's GitHub handle; can invite as collaborator in the meantime |
| D7 | Repository visibility: public for now, private before live data/agents | Accepted | Public copies/forks cannot be recalled |
| D8 | Frontend framework, API language, and repo layout | Open | Decide at start of Phase 2 |
| D9 | Brokerage model and first service categories | Open | Needed for design brief and data model |
| D10 | Lead sources and scoring criteria | Open | Needed for Phase 3 |
| D11 | Domain name and registrar | Open | Owner's asset; optional for pilot |
| D12 | LLM provider / free-tier limits for drafting | Open | Core scoring must work without paid LLM |

## Definition of ready to start building

- [ ] D6, D8, D9 decided
- [ ] Design brief and wireframes approved
- [ ] Repo is private (or confirmed safe for the build stage)
- [ ] Accounts are ready: GitHub org, Supabase org, domain plan; ONEROOF Render workspace is already logged in and empty
- [ ] No paid plans or payment methods attached anywhere
