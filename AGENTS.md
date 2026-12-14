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
6. `docs/design-brief.md`
7. `docs/roadmap.md`

## Hard rules

- **$0 budget.** Do not create paid plans, paid compute, paid add-ons, or attach payment methods on Render, Vercel, Supabase, GitHub, domain registrars, or AI/data providers.
- **Do not deploy anything yet.** No Render services, Vercel projects, Supabase projects, domains, or DNS changes until the owner and build plan are confirmed.
- **No secrets in the repo.** This repository is public right now. Never commit `.env` files, API keys, tokens, service-account files, or connection strings.
- **No personal data in public places.** Do not put leads, emails, phone numbers, or scraped data in issues, commits, Actions logs, artifacts, or workflow summaries.
- **Use the isolated Render profile.** Never call the default `render` profile for ONEROOF. Use `.\scripts\render-oneroof.ps1 ...`, which ignores the machine-level `RENDER_API_KEY` and uses `~/.render-oneroof`. Do not edit or delete the default `~/.render` profile.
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
├─ agents/                 # scheduled/on-demand lead-agent jobs (GitHub Actions)
├─ packages/               # shared types/schema when needed
├─ supabase/               # migrations + RLS policies
├─ docs/                   # planning, architecture, decisions
└─ scripts/                # local helpers (e.g., isolated Render CLI wrapper)
```

Do not create these folders until the roadmap says to start the build.

## Key decisions already made

- Render hosts the backend API; Render static site hosts the frontend for the $0 phase.
- Vercel is deferred until Pro can be funded.
- Supabase Free holds Postgres, Auth, and RLS; Render Free Postgres is only for throwaway demos.
- Agent workloads run in GitHub Actions (scheduled + `workflow_dispatch`) for the $0 phase, writing to Supabase.
- App-level admin access is separate from infrastructure accounts.

## Open decisions

See the decision log in `docs/roadmap.md`. When a decision is made, update the relevant docs in the same commit.

## Working commands

```powershell
# ONEROOF-scoped Render CLI profile only
.\scripts\render-oneroof.ps1 login
.\scripts\render-oneroof.ps1 workspace current -o json
```

There are no build or test commands yet.
