# ONEROOF

**One roof. Many services. One system to sell and run them.**

ONEROOF is a sales and brokerage business that brings multiple services together under one brand. This repository will hold the public landing page, the admin dashboard, the backend API, and the agent workflows that help find and qualify leads.

> **Status: planning and foundation.** There is no application code and no frontend design yet. This phase decides how the pieces fit, who owns what, and what can be run for $0.

## Start here

| Document | What it answers |
| --- | --- |
| [Product brief](docs/product-brief.md) | What ONEROOF is, the surfaces we are building, the first agent roles, and what is still undecided |
| [Architecture](docs/architecture.md) | How the landing page, admin dashboard, backend, database, and background agents fit together |
| [Access and ownership](docs/access-and-ownership.md) | Who owns which account, how the owner and AI agents get in, and how to use the isolated Render CLI profile |
| [Costs and limits](docs/costs-and-limits.md) | What $0 actually gets us, where the traps are, and what each upgrade costs |
| [Design brief](docs/design-brief.md) | The template to fill in before any frontend design or build starts |
| [Roadmap](docs/roadmap.md) | Phased plan, next actions, and the open decision log |

AI coding agents working in this repository should read [AGENTS.md](AGENTS.md) first.

## Architecture at a glance

```mermaid
flowchart LR
    V[Visitor] --> FE[Landing page + admin SPA<br/>static site on Render]
    A[Business owner / admin] --> FE
    FE -->|auth + API calls| API[ONEROOF API<br/>Render free web service]
    API --> DB[(Supabase Postgres<br/>+ Auth + RLS)]
    API -->|trigger run| GH[GitHub Actions<br/>agent jobs]
    GH -->|leads, scores, drafts, run logs| DB
    GH --> EXT[Approved data + LLM APIs]
    API --> DASH[Analytics / pipeline / approvals]
    DASH --> FE
```

## The zero-cost decision (December 2026)

- **Vercel + Render is the right long-term split, but not on Vercel Hobby for this business.** Vercel's Hobby plan is restricted to non-commercial personal use, and it does not support collaboration on private repositories. ONEROOF is a commercial sales/brokerage business. For the $0 phase, the landing page and admin frontend are a **static site on Render**, with the frontend kept portable so it can move to Vercel Pro later without rewriting the backend.
- **Render hosts the API, not the background agent.** A free Render web service sleeps after 15 minutes of inactivity and has no free background workers or cron jobs. The API handles requests and admin actions; scheduled and on-demand lead-agent runs execute in **GitHub Actions** and write results to Supabase. A paid Render worker can replace this when volume justifies it.
- **Supabase holds the data and admin login.** Render's free Postgres expires after 30 days, so it is only suitable for a throwaway demo. Supabase Free supplies Postgres, Auth, and row-level security.
- **One person owns the Render workspace on the free plan.** Render Hobby allows a single member, and services cannot be moved between workspaces later. The business owner should own that seat; the builder and agents work through GitHub, the app's own admin login, and scoped API keys stored as secrets.
- **No secrets in this repo.** It is public right now to make it easy to show around. Before connecting real lead sources, storing personal data, or running agents, move the repository to private.

Full details, sources, and prices are in [docs/costs-and-limits.md](docs/costs-and-limits.md) and [docs/access-and-ownership.md](docs/access-and-ownership.md).

## Repository visibility

This repository is **public for now** so it can be shared easily. Public means:

- Anyone can read it, fork it, and clone it. Making it private later does not take those copies back.
- Never commit API keys, `.env` files, tokens, client data, or lead records.
- Do not put personal data in issues, Actions logs, artifacts, or workflow summaries.
- Treat the public phase as planning and showcase only. Real lead-agent automation should run from a private repository.

## Render CLI: use the isolated ONEROOF profile

The normal Render CLI setup on the builder's machine points at a different workspace, and an inherited `RENDER_API_KEY` overrides any new login. Do not use the default profile for ONEROOF.

```powershell
# Log in to the Render account/workspace reserved for ONEROOF
.\scripts\render-oneroof.ps1 login

# Check which workspace that profile is using
.\scripts\render-oneroof.ps1 workspace current -o json

# Any normal Render CLI command works through the wrapper
.\scripts\render-oneroof.ps1 services list -o json
```

The wrapper stores its login separately in `~/.render-oneroof`, removes the machine-level `RENDER_API_KEY` for that process, and only uses an ONEROOF-scoped API key if `ONEROOF_RENDER_API_KEY` is explicitly set. See [docs/access-and-ownership.md](docs/access-and-ownership.md) for the full setup.

## Ground rules

1. No paid plans, compute instances, or payment methods until someone explicitly decides to fund them.
2. No app code or visual design until the [design brief](docs/design-brief.md) is agreed.
3. Agents may research, score, and draft. A human approves outreach before anything is sent.
4. Lead sources must be allowed by their terms, by robots/rate limits, and by applicable law.
5. The business owner's accounts own the business assets: GitHub organization/repository, domain, Render workspace, Supabase project, and the ONEROOF admin role.

---

Planning notes verified against official documentation on **14 December 2026**. Re-check prices and limits before upgrading anything.
