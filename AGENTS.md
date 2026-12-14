# AGENTS.md — working in ONEROOF

This file is for AI coding agents and the humans pairing with them.

## What this repository is

ONEROOF is a sales and brokerage business offering multiple services "all under one roof". The repository will eventually contain:

- a public marketing landing page with lead capture
- an admin dashboard with analytics, leads, pipeline, and agent-run controls
- a backend API
- agent workflows that research and qualify leads

## Current phase: planning only

**Do not scaffold an app, pick a visual design, or write frontend code yet.** The frontend needs a design brief first. Read, in order:

1. `README.md`
2. `docs/product-brief.md`
3. `docs/architecture.md`
4. `docs/access-and-ownership.md`
5. `docs/costs-and-limits.md`
6. `docs/tooling-and-storage.md`
7. `docs/design-brief.md`
8. `docs/roadmap.md`

## Hard rules

- **$0 budget.** Do not create paid plans, paid compute, paid add-ons, or attach payment methods on Render, Vercel, Supabase, GitHub, domain registrars, or AI/data providers.
- **Do not deploy anything yet.** No Render services, Vercel projects, Supabase projects, AWS resources, buckets, domains, or DNS changes until the owner and build plan are confirmed. AWS CLI is installed but unconfigured; never create an AWS account or add a payment method on the user's behalf.
- **Database vs object storage.** S3 is object storage, not a database. ONEROOF's system of record is Supabase Free Postgres; no Render persistent disk. Object storage (Supabase Storage, R2, or S3) is only for files/backups when a feature needs it.
- **No secrets in the repo.** This repository is public right now. Never commit `.env` files, API keys, tokens, service-account files, or connection strings.
- **No personal data in public places.** Do not put leads, emails, phone numbers, or scraped data in issues, commits, Actions logs, artifacts, or workflow summaries.
- **Use the dedicated ONEROOF Render account.** The default `render` CLI profile is signed in to the new ONEROOF account/workspace; that is the main Render setup. Never authenticate with the retired legacy Render account, never copy archived legacy credentials into this repo, and never create ONEROOF services before the build phase. Do not create services or modify Render resources yet.
- **Do not use Vercel Hobby for production.** Vercel Hobby forbids commercial use and private-repo collaboration. Vercel Pro only becomes an option when funded.
- **Human approval gates outreach.** Agents may find, deduplicate, enrich, score, and draft. They do not auto-send cold email/messages or publish scraped data.
- **Respect source terms and privacy law.** Only use APIs/sources whose terms allow the use. Honor robots.txt, rate limits, suppression lists, and applicable marketing/privacy law.
- **Least privilege for agents.** Agents use scoped API keys or GitHub Actions secrets, never a human's password or session. Never share MFA codes or account logins.

## Planned structure (not built yet)

```text
ONEROOF/
├─ apps/
│  └─ web/                 # static landing page + admin dashboard (TBD framework)
├─ services/
│  └─ api/                 # ONEROOF API (Render web service)
├─ agents/                 # HTTP-triggered lead/SEO agent logic (optional scheduled runner later)
├─ packages/               # shared types/schema when needed
├─ supabase/               # migrations + RLS policies
└─ docs/                   # planning, architecture, decisions
```

Do not create these folders until the roadmap says to start the build.

## Key decisions already made

- **External storage rule:** nothing permanent lives on Render, Vercel, or GitHub at runtime. Supabase Free is the storage layer: 500 MB Postgres + 1 GB Storage + Auth, no card, no 30-day expiry. No Render persistent disk; S3 is not a database and is not required.
- **Pilot shape:** Vercel static landing page (Hobby is build/preview only; commercial launch needs Pro or a free commercial-friendly host) calls the Render free web service over HTTPS. Render handles the API and short HTTP-triggered agent actions (lead research, SEO analysis) and persists every result to Supabase. Heavy or scheduled jobs can use GitHub Actions or a paid Render worker later.
- **SEO changes to the static Vercel page go through GitHub commits/PRs** (which trigger a Vercel redeploy) after admin approval. Agents never rely on editing files inside Render or Vercel at runtime.
- Render runs on the dedicated newer ONEROOF account, which is the default `render` CLI profile. The legacy profile and its API key are retired and archived locally outside this repo.
- Render Hobby has one seat, held by the ONEROOF Render account holder. The business owner gets co-ownership on GitHub and the ONEROOF app `owner` role; a Render dashboard seat for the owner needs Render Pro later.
- CLIs: Render CLI (default profile on the new ONEROOF account) and Vercel CLI are installed; AWS CLI v2 is installed but has no credentials/account yet; `psql` is installed for Postgres access.
- App-level admin access is separate from infrastructure accounts.

## Open decisions

See the decision log in `docs/roadmap.md`. When a decision is made, update the relevant docs in the same commit.

## Working commands

```powershell
# Default Render CLI profile (dedicated ONEROOF account)
render workspace current -o json
render services list -o json
```

There are no build or test commands yet.
