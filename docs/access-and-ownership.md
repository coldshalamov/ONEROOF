# Access and ownership

> Status: Render account decided (dedicated newer ONEROOF account, now the default CLI profile). The business owner's GitHub handle, GitHub organization, Supabase organization, and domain are still pending.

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
| **Render Hobby** | **One member per workspace.** Pro ($25/month + compute) unlocks unlimited members. Services cannot be moved between workspaces later. | ONEROOF runs from the dedicated newer Render account (the main Render setup). The account holder has the single dashboard seat; the business owner gets app-level admin in ONEROOF and co-ownership on GitHub. |
| **Vercel Hobby** | Non-commercial personal use only; no private-repo collaboration. Pro is $20/month plus $20/month for each additional deploying seat. | Used to build/preview the landing page; not for the public commercial launch. At launch, use Vercel Pro or move the static build to a free commercial-friendly host; storage stays on Supabase. |
| **Supabase Free** | The organization owner controls projects; team/role features vary by plan. App users (the ONEROOF dashboard logins) are separate from Supabase organization members and are free up to 50,000 monthly active users. | The Owner controls the Supabase org/project. The Builder works through committed migrations and scoped API tokens shared as secrets. App admins are invited inside ONEROOF, not by adding them to the Supabase organization. |
| **Domain registrar / DNS** | No meaningful free tier for the domain itself | Register in the Owner's name. The Builder gets delegated access only if needed. |

## Ownership plan

### 1. GitHub: shared, co-owned

- Create a **free GitHub organization** for the business (for example, an ONEROOF org, name permitting) and make both the Owner and the Builder **organization owners**.
- Move this repository into that organization. Keep it public while it is only planning material; convert it to private before real lead sources, API keys, or client data exist.
- Put the project board at the organization level so both humans can administer it.
- Give the Owner (and Builder) the repository roles they need. Add the Owner as a collaborator immediately if the org is not created yet.
- **Agents on GitHub:** prefer a GitHub App installed only on this repository, or a dedicated machine user with a fine-grained personal access token scoped to this one repository. Never give an agent a human's login, SSH key, or broad classic token.

**Current state:** the repository lives under the Builder's personal GitHub account and is public. A personal repo cannot have two owners. Until it moves to an org, the Owner can be added as a collaborator (write access) and as a member of any user-level Project; true co-ownership requires the org or a transfer to the Owner's account.

### 2. Render: dedicated newer ONEROOF account (decided)

The newer Render account is the **main Render setup** for ONEROOF, replacing the retired legacy account. As of 14 December 2026:

- The default `render` CLI profile is signed in to the newer account and its workspace. The workspace currently has **no services**.
- The legacy account's CLI config and API key were archived locally outside this repository. The old machine/user-level `RENDER_API_KEY` was removed so it cannot override the new login.
- ONEROOF will be built in the newer account's workspace. Never create ONEROOF services in the retired legacy workspace.

**What this means for access:** Render Hobby allows one member per workspace, so the newer ONEROOF account holder has the single Render dashboard seat. The business owner still gets real administrative control through:

- co-ownership of the GitHub organization/repository and project board;
- the `owner` role inside the ONEROOF admin dashboard (backed by Supabase Auth, independent of Render);
- a documented handover path and business continuity plan for the Render account.

If the business owner also needs direct Render dashboard access later, add them as a member on Render Pro ($25/month + compute). Do not share passwords or 2FA codes to work around the single-seat limit.

The Builder manages deployments through GitHub; pushes/merges to the production branch trigger Render. If the business owner later holds the Render account, the same model works in reverse: the Builder works through GitHub, and any deploy hook or scoped API key needed for automation is stored only as a GitHub Actions secret.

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
| Render workspace & services | Co-owner on GitHub; app `owner` role in ONEROOF; no Render dashboard seat on Hobby (Pro seat later if needed) | Account holder/admin on the dedicated newer ONEROOF Render account (single Hobby seat); deploys via GitHub | Scoped API key/deploy hook via secrets only | No |
| Supabase org / project | Owner | Project-scoped tokens via secrets | Service-role key or scoped DB role via secrets | No |
| Supabase migrations | Reviews/approves | Authors via PR | Not applicable | Read-only code while public |
| Domain / DNS | Owner | Delegated only if needed | No | No |
| ONEROOF dashboard | `owner` role | `admin` or `operator` only if Owner invites | No human login; machine tokens for API/agent tasks | No |
| ONEROOF database content | Full via dashboard | Per granted role | Only the tables/scopes each agent needs | No |
| LLM / data-provider keys | Owns billing relationship (future) | Manager access via secret store | Secret-scoped use only | No |

## Agents: how they get access safely

Agents are powerful but should have narrow, replaceable credentials:

1. **App actions** happen through HTTP-triggered ONEROOF agent endpoints on Render (server-side, using env secrets) or later through a long/scheduled runner that writes to Supabase with keys stored as secrets. Every result is persisted to Supabase, never to the Render or Vercel filesystem.
2. **Render actions**, if ever needed, use a scoped workspace API key created by the workspace owner and stored as an Actions secret. Prefer Render's deploy hook (one service, deploy-only) over a broad account key.
3. **Source changes** go through pull requests from a GitHub App or machine user, never by sharing a human's password or session.
4. **One credential per purpose** so a leaked key can be revoked without breaking everything. Log which credential belongs to which agent; rotate on offboarding or suspicion.
5. **Public repo rule:** no agent credential may ever be printed, committed, or written to an Actions log or artifact. While the repo is public, agent jobs must not write lead PII into workflow output. Real agent operations should begin only after the repo is private.

## Render CLI: main setup

The **default** Render CLI profile (`~/.render/cli.yaml`) is now authenticated to the dedicated newer ONEROOF account. Use plain `render` commands for ONEROOF:

```powershell
# Confirm the active account/workspace
render workspace current -o json

# Confirm the workspace is still empty before the build phase
render services list -o json
```

Why the old profile was reset:

- An environment-level `RENDER_API_KEY` takes precedence over a CLI login. The old user-level key belonged to the retired legacy account, so it was removed; the old CLI config and key were archived locally outside this repo.
- `render login` does not switch accounts when a valid token already exists, so the default profile was reset before logging in to the newer account.
- Open a fresh terminal if an old one still has `RENDER_API_KEY` loaded.

Rules:

- Never add credentials, tokens, or `cli.yaml` to this repository.
- For CI or agents, create a **scoped** Render API key in the ONEROOF workspace and store it only as a GitHub Actions secret. Do not set a broad account key globally.
- If a login expires, run `render login` and choose the newer ONEROOF account in the browser.
- Do not authenticate to the retired legacy Render account for ONEROOF work.

## Continuity and offboarding checklist

- [ ] Owner has organization-owner access and repository admin access on GitHub.
- [ ] Owner has the GitHub organization/repository admin access and the ONEROOF app `owner` login with MFA enabled.
- [ ] Supabase organization and domain registrar are under the Owner's accounts.
- [ ] Dedicated ONEROOF Render account has a documented handover/continuity plan (or Owner is added via Render Pro when funded).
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
