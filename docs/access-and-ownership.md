# Access and ownership

> Status: recommended model; the business owner's GitHub handle and final account choices are still pending.

## The goal

The business owner ("Owner") and the builder ("Builder") both need to move work forward. AI agents need enough access to do useful work without holding the keys to everything. Nobody should be locked out of their own business because an account sits under someone else's personal login, and nobody should pay for a team plan just to add a second person.

The trick is that **free tiers limit platform seats**, so we choose ownership deliberately and use GitHub, the app's own login, and scoped keys for collaboration.

## Two kinds of admin

| Kind | What it controls | Where it lives |
| --- | --- | --- |
| **App admin** | ONEROOF dashboard: analytics, leads, pipeline, approvals, admin invites | Inside the ONEROOF product, backed by Supabase Auth and an `admin_users` table |
| **Infrastructure admin** | Source code, deployments, environment variables, database project, domain, billing | GitHub, Render, Supabase, domain registrar |

Agents and the Owner need app access. Only humans need infrastructure accounts. Keeping these separate is what lets the Owner be a real ONEROOF admin even when a hosting free tier only allows one workspace member.

## Platform rules that shape the plan (December 2026)

| Platform | Free reality | What it means for ONEROOF |
| --- | --- | --- |
| **GitHub Free** | Unlimited public and private repos with unlimited collaborators; personal repos have one owner, collaborators get write access; free organizations can have multiple owners and repo roles; Projects is available | Best place for true shared admin. A free GitHub organization with both humans as owners gives both people administrative control and a shared project board. |
| **Render Hobby** | **One member per workspace.** Pro ($25/month + compute) unlocks unlimited members. Services cannot be moved between workspaces later. | Only one person can log into the Render dashboard for ONEROOF on the free plan. Choose who owns the workspace **before** creating any service. |
| **Vercel Hobby** | Non-commercial personal use only; no private-repo collaboration. Pro is $20/month plus $20/month for each additional deploying seat. | Not used for the commercial launch. If adopted later, the business owns the Vercel team and seats are budgeted. |
| **Supabase Free** | The organization owner controls projects; team/role features vary by plan. App users (the ONEROOF dashboard logins) are separate from Supabase organization members and are free up to 50,000 monthly active users. | The Owner controls the Supabase org/project. The Builder works through committed migrations and scoped API tokens shared as secrets. App admins are invited inside ONEROOF, not by adding them to the Supabase organization. |
| **Domain registrar / DNS** | No meaningful free tier for the domain itself | Register in the Owner's name. The Builder gets delegated access only if needed. |

## Recommended ownership plan

### 1. GitHub: shared, co-owned

- Create a **free GitHub organization** for the business (for example, an ONEROOF org, name permitting) and make both the Owner and the Builder **organization owners**.
- Move this repository into that organization. Keep it public while it is only planning material; convert it to private before real lead sources, API keys, or client data exist.
- Put the project board at the organization level so both humans can administer it.
- Give the Owner (and Builder) the repository roles they need. Add the Owner as a collaborator immediately if the org is not created yet.
- **Agents on GitHub:** prefer a GitHub App installed only on this repository, or a dedicated machine user with a fine-grained personal access token scoped to this one repository. Never give an agent a human's login, SSH key, or broad classic token.

**Current state:** the repository lives under the Builder's personal GitHub account and is public. A personal repo cannot have two owners. Until it moves to an org, the Owner can be added as a collaborator (write access) and as a member of any user-level Project; true co-ownership requires the org or a transfer to the Owner's account.

### 2. Render: one Owner, chosen before deploying

Because Render Hobby has exactly one member and cannot move services between workspaces, pick one of these before the first deploy:

| Option | Who can open the Render dashboard | How the other human works | Verdict |
| --- | --- | --- | --- |
| **A. Owner's Render workspace** | Owner only (free) | Builder merges to GitHub; deploys run from GitHub. Owner can mint a scoped read-only/deploy API key for the Builder or agents if needed. | **Recommended** if the Owner must have infrastructure admin without paying. |
| **B. Builder's Render workspace** | Builder only (free) | Owner gets app-level admin, GitHub admin, and read access to this repo, but cannot open Render without sharing credentials (never do that) | Only if the Builder must operate Render day-to-day and the Owner accepts not having Render dashboard access. |
| **C. Paid Render Pro** | Both, with roles | Unlimited members | Later, once revenue justifies $25/month + compute. |

In Option A, the Builder does not need a Render dashboard seat to do the work. Pushing to the production branch triggers Render. If a deploy hook or scoped API key is needed, the Owner creates it in the ONEROOF workspace and stores it only as a GitHub Actions secret. For debugging, the Owner can share a scoped read-only log key, or the team can upgrade to Pro when that friction matters.

Do **not** create ONEROOF services in another project's Render workspace (including the Builder's older workspace) just because it is already open. That mixes billing, ownership, and data.

### 3. Supabase: Owner controls the org, Builder works through migrations

- Create the Supabase organization and project under the **Owner's** account. It can be transferred later, but starting in the right place avoids surprises.
- The Builder connects with project-scoped tokens/keys supplied through Render/GitHub secrets and local `.env.local` (never committed).
- Schema and RLS changes live in `supabase/migrations/` so access does not depend on dashboard clicks.
- Invite the Owner (and optional Builder account) as **ONEROOF app admins** inside the product. Those are Auth users in the ONEROOF project, not Supabase org members.
- Keep public sign-ups disabled. Only the Owner (or an admin) can invite another ONEROOF dashboard user.

### 4. Domain: Owner's asset from day one

- Register the domain in the Owner's registrar or Cloudflare account.
- If the Builder needs DNS access, add them to that account with the narrowest role available or make DNS edits through the Owner.
- Render Hobby includes two custom domains; plan for `www`/apex and optionally `api`.

### 5. Vercel: later, if funded

- No Vercel project for ONEROOF now. Hobby is non-commercial and lacks collaboration.
- When funded, create the Vercel Pro team under the Owner's account, connect it to the private org repo, and add the Builder as a member (paid seat) or viewer (read-only, free) as appropriate.

## Access matrix

| Asset | Business Owner | Builder | Agents | Public / visitor |
| --- | --- | --- | --- | --- |
| GitHub repo | Org owner / admin | Org owner / admin | Fine-grained repo access or GitHub App; PR-based changes | Read-only while public |
| GitHub Project board | Admin | Admin | Optional write via scoped token | No |
| Render workspace & services | Account owner / admin | No dashboard seat (Option A); deploys through GitHub | Scoped API key/deploy hook via secrets only | No |
| Supabase org / project | Owner | Project-scoped tokens via secrets | Service-role key or scoped DB role via secrets | No |
| Supabase migrations | Reviews/approves | Authors via PR | Not applicable | Read-only code while public |
| Domain / DNS | Owner | Delegated only if needed | No | No |
| ONEROOF dashboard | `owner` role | `admin` or `operator` only if Owner invites | No human login; machine tokens for API/agent tasks | No |
| ONEROOF database content | Full via dashboard | Per granted role | Only the tables/scopes each agent needs | No |
| LLM / data-provider keys | Owns billing relationship (future) | Manager access via secret store | Secret-scoped use only | No |

## Agents: how they get access safely

Agents are powerful but should have narrow, replaceable credentials:

1. **App actions** happen through the ONEROOF API with a dedicated service token or through GitHub Actions jobs that write to Supabase with the service-role key stored as a GitHub Actions secret.
2. **Render actions**, if ever needed, use a scoped workspace API key created by the workspace owner and stored as an Actions secret. Prefer Render's deploy hook (one service, deploy-only) over a broad account key.
3. **Source changes** go through pull requests from a GitHub App or machine user, never by sharing a human's password or session.
4. **One credential per purpose** so a leaked key can be revoked without breaking everything. Log which credential belongs to which agent; rotate on offboarding or suspicion.
5. **Public repo rule:** no agent credential may ever be printed, committed, or written to an Actions log or artifact. While the repo is public, agent jobs must not write lead PII into workflow output. Real agent operations should begin only after the repo is private.

## Render CLI: isolating the ONEROOF account

### Why normal `render login` is not enough on this machine

Two things can silently keep the Render CLI on the wrong account/workspace:

1. **An inherited `RENDER_API_KEY`.** Render's CLI gives an API key from the environment precedence over any token created by `render login`. If a machine/user-level `RENDER_API_KEY` belongs to another project, logging in does nothing until it is removed for that terminal.
2. **Shared default config.** The default profile lives in `~/.render/cli.yaml`. Logging in again overwrites the token for that profile.

Neither the default profile nor any other workspace is modified by this repository.

### The wrapper

`scripts/render-oneroof.ps1` runs the CLI against an isolated directory (`~/.render-oneroof` by default), removes the inherited `RENDER_API_KEY` for that process, and lets `render login` store its own token.

```powershell
# 1. Log in. Pick the account and workspace that should own ONEROOF.
.\scripts\render-oneroof.ps1 login

# 2. Confirm which workspace this profile sees.
.\scripts\render-oneroof.ps1 workspace current -o json

# 3. List services in that workspace.
.\scripts\render-oneroof.ps1 services list -o json
```

Notes:

- On first login, choose the second Render account / ONEROOF workspace in the browser. Do not pick the workspace with existing unrelated services.
- Interactive commands can be run with `-o json` to verify the workspace without opening the menu UI.
- **Automation only:** set `ONEROOF_RENDER_API_KEY` to a scoped API key from the ONEROOF workspace for that command. The wrapper will pass it to the CLI and print a warning; never save it in the repo or commit it.
- `ONEROOF_RENDER_CLI_CONFIG_DIR` can point the profile somewhere else if needed.
- Do not delete or rewrite the default `~/.render` profile or the machine-level `RENDER_API_KEY` while other projects still depend on them.

If the Owner holds the Render workspace (Option A), the Builder only needs this profile when they are the one operating Render (for example, if the workspace is the Builder's new second account, or during a transition before ownership is settled). Choose the workspace owner before creating any ONEROOF service.

## Continuity and offboarding checklist

- [ ] Owner has organization-owner access and repository admin access on GitHub.
- [ ] Owner has the Render workspace, Supabase organization, and domain registrar.
- [ ] Owner has the ONEROOF app `owner` login with MFA enabled.
- [ ] Builder has the access they need through GitHub and secret stores; no shared human passwords.
- [ ] Agent credentials are listed (owner, purpose, scope, date created) and can be revoked individually.
- [ ] Recovery codes/2FA backup are stored in the Owner's password manager, not in this repo.
- [ ] When the repo goes private, check that no historical secret or lead data remains in git history before pushing further work.

## Sources

- GitHub: [GitHub's plans](https://docs.github.com/en/get-started/learning-about-github/githubs-plans), [Managing access to your projects](https://docs.github.com/en/issues/planning-and-tracking-with-projects/managing-your-project/managing-access-to-your-projects), [Permission levels for a personal account repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/repository-access-and-collaboration/permission-levels-for-a-personal-account-repository), [Transferring a repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/transferring-a-repository)
- Render: [Workspaces, Members, and Roles](https://render.com/docs/team-members), [Platform Features by Plan](https://render.com/docs/platform-features-by-plan), [The Render CLI](https://render.com/docs/cli), [Render FAQ](https://render.com/docs/faq), [API Keys](https://render.com/docs/api-keys)
- Supabase: [Access Control](https://supabase.com/docs/guides/platform/access-control), [About billing](https://supabase.com/docs/guides/platform/billing-on-supabase)
- Vercel: [Hobby Plan](https://vercel.com/docs/plans/hobby), [Fair Use Guidelines](https://vercel.com/docs/limits/fair-use-guidelines), [Pro Plan](https://vercel.com/docs/plans/pro-plan)

Verified 14 December 2026.
