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
    V[Visitor] --> FE["Vercel<br/>static landing page + admin SPA"]
    A[Business owner / admin] --> FE
    FE -->|"form / analytics / agent trigger"| API["Render free web service<br/>API + HTTP-triggered agents"]
    FE -->|"admin JWT"| API
    API --> DB[("Supabase Free<br/>Postgres 500 MB + Auth + RLS")]
    API --> FILES[("Supabase Storage<br/>1 GB files")]
    API --> EXT[Approved data / LLM APIs]
    API -->|"approved SEO change"| GH[GitHub repo] -->|auto-deploy| FE
```

## The zero-cost decision (December 2026)

- **Nothing permanent is stored on Render or Vercel.** Their free filesystems are wiped on deploy, restart, or spin-down. **Supabase Free is the storage layer:** a 500 MB Postgres database, 1 GB file storage, and Auth, with no credit card and no 30-day expiry. All records, analytics, agent-run history, SEO results, and files live there and survive every deploy.
- **Frontend on Vercel, agent/API on Render.** The landing page is a static site on Vercel that calls the Render web service over HTTPS. Render handles those HTTP-triggered agent actions (lead research, SEO analysis) and writes everything to Supabase. Free Render sleeps after 15 minutes idle (~1 minute cold start), so each job must stay short or be broken into steps; heavy/scheduled work can move to GitHub Actions or a paid worker later.
- **Vercel Hobby is fine for building and previewing, not for a commercial launch.** Vercel restricts Hobby to non-commercial personal use. When ONEROOF is ready to go live publicly, use Vercel Pro, or move the same static frontend to a free commercial-friendly host such as Cloudflare Pages or Render Static Site. This is separate from storage.
- **S3 is not needed and is not a database.** It only stores files and, on new AWS accounts, is a six-month credit trial. Supabase covers both the database and 1 GB of files; Cloudflare R2 (10 GB free, S3-compatible) is the fallback if files outgrow that.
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
