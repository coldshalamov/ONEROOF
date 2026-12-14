# ONEROOF

**One roof. Many services. One system to sell and run them.**

ONEROOF is a sales and brokerage business that brings multiple services together under one brand. This repository will hold the public landing page, the admin dashboard, the backend API, and the agent workflows that help find and qualify leads.

> **Status: planning and foundation.** There is no application code and no frontend design yet. This phase decides how the pieces fit, who owns what, and what can be run for $0.

## Start here

| Document | What it answers |
| --- | --- |
| [Product brief](docs/product-brief.md) | What ONEROOF is, the surfaces we are building, the first agent roles, and what is still undecided |
| [Architecture](docs/architecture.md) | How the landing page, admin dashboard, backend, database, and background agents fit together |
| [Access and ownership](docs/access-and-ownership.md) | Who owns which account, how the owner and AI agents get in, and how the Render CLI is set up on the new account |
| [Costs and limits](docs/costs-and-limits.md) | What $0 actually gets us, where the traps are, and what each upgrade costs |
| [Tooling and storage](docs/tooling-and-storage.md) | Which CLIs are installed, how database access works, why S3 is not a database, and what AWS Free Tier really includes |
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
- **The dedicated ONEROOF Render account is the main Render setup.** The newer Render account replaces the retired legacy account, and the default `render` CLI is signed in there. Render Hobby allows a single member, so the account holder has the Render dashboard seat; the business owner gets app-level admin in ONEROOF and co-ownership on GitHub. Adding the owner to the Render dashboard requires the paid Pro workspace later.
- **No secrets in this repo.** It is public right now to make it easy to show around. Before connecting real lead sources, storing personal data, or running agents, move the repository to private.

Full details, sources, and prices are in [docs/costs-and-limits.md](docs/costs-and-limits.md) and [docs/access-and-ownership.md](docs/access-and-ownership.md).

## Repository visibility

This repository is **public for now** so it can be shared easily. Public means:

- Anyone can read it, fork it, and clone it. Making it private later does not take those copies back.
- Never commit API keys, `.env` files, tokens, client data, or lead records.
- Do not put personal data in issues, Actions logs, artifacts, or workflow summaries.
- Treat the public phase as planning and showcase only. Real lead-agent automation should run from a private repository.

## Render CLI: the new account is the default

The standard `render` CLI profile is now signed in to the dedicated ONEROOF Render account. The legacy account's CLI config and API key were archived locally outside this repo, and the old machine-level `RENDER_API_KEY` was removed so it cannot override the new login.

```powershell
# Confirm the profile is on the ONEROOF account/workspace
render workspace current -o json

# List services in that workspace (none yet as of 14 Dec 2026)
render services list -o json
```

Open a fresh terminal if an older one still has the retired `RENDER_API_KEY` loaded. For automation later, create a scoped API key in the ONEROOF workspace and store it only in the CI/secret store. See [docs/access-and-ownership.md](docs/access-and-ownership.md).

## Ground rules

1. No paid plans, compute instances, or payment methods until someone explicitly decides to fund them.
2. No app code or visual design until the [design brief](docs/design-brief.md) is agreed.
3. Agents may research, score, and draft. A human approves outreach before anything is sent.
4. Lead sources must be allowed by their terms, by robots/rate limits, and by applicable law.
5. Access is explicit: the business owner gets co-ownership on GitHub and the ONEROOF app owner role; hosting uses dedicated ONEROOF credentials and is never mixed with unrelated projects.

---

Planning notes verified against official documentation on **14 December 2026**. Re-check prices and limits before upgrading anything.
