# Costs and limits

> All prices and limits below were checked against official documentation on **14 December 2026** (USD, before tax). Re-check before upgrading anything.

## Budget rule

**The pilot runs at $0/month with no payment method attached.** That makes overages fail closed (features pause or suspend) instead of turning into a surprise bill. The only likely unavoidable cash cost is a custom domain (roughly $10–15/year), and even that can wait until after the pilot.

## What $0 gets us

| Piece | Service / plan | Free allowance | The catch that matters |
| --- | --- | --- | --- |
| **Source control + board** | GitHub Free (org) | Unlimited public/private repos; unlimited collaborators; Projects; multiple org owners | Private repos lack some advanced protections (protected branches, code owners) on Free; public repos expose code and logs |
| **Landing page + admin UI** | Vercel Hobby (build/preview) or a free commercial-friendly static host (Cloudflare Pages / Render Static Site) for public launch | Vercel Hobby: free static hosting, CDN, previews. Render Static Site: free, 2 custom domains on Hobby, shares 5 GB/month bandwidth | **Vercel Hobby is non-commercial only and cannot host the public commercial launch.** Build there first; at launch either use Vercel Pro or move the static build to a free commercial-friendly host |
| **API + HTTP-triggered agents** | Render Web Service, `free` plan | 0.1 CPU, 512 MB RAM, 750 free instance hours per workspace/month | Sleeps after 15 minutes idle; ~1 minute cold start; ephemeral disk; no SSH/shell; no persistent disk; no inbound private networking; SMTP ports blocked; can be suspended for high outbound traffic volume. Keep each triggered job short; do not store data locally |
| **Database + files + auth** | Supabase Free | 2 active projects; 500 MB database; 5 GB egress; 50,000 monthly active users; 1 GB file storage | Project pauses after 7 days of low activity; no downloadable backups. This is the only persistent storage layer — no Render disk, no S3 needed |
| **Long / scheduled agent runner (optional)** | GitHub Actions | Public repos: free standard GitHub-hosted runners. Private repos (Free plan): **$12/month of included compute** shared with other eligible usage (roughly 2,000 standard Linux minutes at $0.006/min) | Only needed when an agent job is too long or too frequent for HTTP-triggered Render requests. Public-repo logs/artifacts are public; schedules can be delayed; scheduled workflows in public repos auto-disable after 60 days without repo activity |
| **Render CLI profile** | Render CLI v2.x | Free | Interactive login tokens expire; use scoped API keys only in automation |
| **Object storage (only if needed later)** | Supabase Storage (included) / Cloudflare R2 / AWS S3 | Supabase Storage: 1 GB. R2: 10 GB-month, 1M Class A + 10M Class B ops, free egress. AWS S3 on new accounts: credit-based; AWS Free plan lasts 6 months then the account closes unless upgraded | S3 is object storage, not a database. AWS's old 5 GB / 12-month S3 offer applies only to accounts created before 15 July 2025. See [tooling-and-storage.md](tooling-and-storage.md) |

### Render Hobby workspace limits

- Workspace plan: **$0/month**; single team member.
- **5 GB/month outbound bandwidth** included. Overage is $0.15/GB **if a payment method is attached**; without one, Render suspends free services for the rest of the month.
- **500 build minutes/month** included. Overage is $5 per 1,000 minutes (or new builds pause without a payment method).
- **25 services** maximum per workspace.
- **2 custom domains** included; extra domains cost $0.25/domain/month.
- Free Postgres: **1 GB and expires 30 days after creation**. You get a 14-day grace period to upgrade to a paid plan before Render deletes the data. No backups. Do not use it for real ONEROOF data.
- Free Key Value: 25 MB, in-memory only (data lost on restart).
- Background workers and cron jobs are **not free**. Cron jobs have a minimum monthly charge of about $1; the cheapest paid compute is $7/month.

Render also describes its free instances as intended for testing, hobby projects, and previews rather than production. That is acceptable for a zero-cost pilot with known cold starts, but plan to upgrade the pieces that hurt the customer experience once there is revenue.

### Supabase Free limits

- Up to **2 active free projects** (counted across organizations where you are Owner/Admin); paused projects do not count.
- **500 MB database**, **5 GB egress**, **1 GB file storage**, **50,000 monthly active users**.
- A project with low activity for **7 days** may be paused. A few requests per day are typically enough to avoid it; a daily agent job writing to the database helps. Paused projects can be restored from the dashboard for up to a year.
- No downloadable backups on Free. Keep schema/migrations in git and export important data on a schedule you control.
- Free project limits and org collaboration features can change; do not build a critical dependency on being able to add many Supabase org members on the free tier.

### GitHub Actions limits

- **Public repositories:** standard GitHub-hosted runners are free, but logs and artifacts are public. Never log lead PII, API responses, or secrets. Scheduled workflows are disabled after 60 days of no repository activity.
- **Private repositories:** the Free plan includes about $12/month of compute usage (roughly 2,000 standard Linux minutes) shared with cloud sandbox usage; usage over the allowance can be billed to the repository owner.
- Scheduled events can be delayed under load (especially at the top of the hour) and may be dropped. Schedule off-peak and make every run idempotent/retryable.
- Minimum schedule interval is 5 minutes; jobs have a maximum duration. Keep agent jobs short and batched.

## Vercel Hobby: fine to build on, not for commercial launch

Vercel's own documentation is explicit:

- **Hobby is non-commercial personal use only.** All commercial use requires Pro or Enterprise. Commercial includes "advertising the sale of a product or service" and "receiving payment to create, update, or host the site".
- **Hobby does not support collaboration on private repositories.** To deploy a private repo on Hobby, the commit author must be the Hobby team owner. Pro is required for team members.
- Pro is **$20/month** (includes $20 monthly usage credit and one deploying seat); additional deploying seats are **$20/month each**; read-only Viewer seats are free on Pro.
- Hobby also cannot connect to private repositories owned by GitHub organizations. A public repo avoids that particular limit, but not the commercial-use restriction.

**Plan:** build and preview the landing page on Vercel Hobby, and do not point a real commercial launch at it. At launch, either upgrade to Vercel Pro or move the same static build to Cloudflare Pages/Render Static Site for free. Storage does not change — Supabase stays the data layer.

## Cost of removing each limitation

Only spend when a specific pain is real and revenue can cover it.

| Trigger | Upgrade | Price (Dec 2026) | What it fixes |
| --- | --- | --- | --- |
| Cold-start delay hurts visitors/admins, or Render suspends/wakes too often | Render Web Service `0.5c-512mb` | **$7/month** | No spin-down, more CPU/RAM, SSH/shell, persistent disks available |
| Owner + Builder both need Render dashboard access, or need >5 GB bandwidth | Render Pro workspace | **$25/month** + compute | Unlimited members, unlimited services, 25 GB bandwidth, previews, audit logs |
| Want to keep Vercel for the public commercial launch and team previews | Vercel Pro | **$20/month** + **$20/month** per extra deploying seat (Viewers free) | Commercial use, team collaboration, more included usage. Alternative at $0: move the static build to Cloudflare Pages or Render Static Site |
| Agent jobs need always-on or frequent runs, or outgrow HTTP requests/Actions | Render Background Worker | From **$7/month** compute | Continuous worker on a queue; no 512 MB/ephemeral limits |
| Simple scheduled jobs are enough | Render Cron Job | From about **$1/month** minimum (usage-based) | Managed schedule on Render; at most one active run per job |
| Database needs no pausing, backups, or more space | Supabase Pro | From **$25/month** (check current pricing) | No inactivity pause, backups, higher limits |
| Want database inside Render instead of Supabase | Render Postgres `0.1c-256mb` | From **$6/month** | Integrated managed Postgres (paid compute needed to avoid the 30-day free expiry) |
| Brand needs a real domain | Domain registrar | ~**$10–15/year** | Custom domain; Render Hobby includes 2 domains |
| Approved outreach needs to send email | Email provider API | Free tier may exist; check limits | HTTPS API sending (Render blocks SMTP ports 25/465/587) |

A realistic first paid milestone is **custom domain + Render Starter web service** (about $7/month plus the annual domain) if cold starts are the main pain. Team seats on Render Pro matter only when both humans need dashboard access.

## Free-tier traps to avoid

1. **Adding a card "just in case."** On Render, a payment method turns a bandwidth/build overage into a bill. Keep cards off free accounts.
2. **Using Render Free Postgres for real data.** It expires after 30 days and is deleted after a short grace period. Real leads go in Supabase.
3. **Relying on a public repo for private work.** Logs, artifacts, and workflow summaries are public. Make the repo private before live lead data or provider keys are used.
4. **Setting Vercel Hobby live.** Non-commercial only. Do not launch ONEROOF there.
5. **Ping/keep-alive hacks for Render.** Waking the free service every few minutes to simulate a worker works against the free tier's design, burns the 750 instance hours, and risks suspension. Keep HTTP-triggered agent jobs short; move heavy or scheduled jobs to GitHub Actions (or a paid worker later).
6. **Writing app data to Render or Vercel's local disk.** Both are ephemeral: local files disappear on redeploy, restart, or spin-down. Put records in Supabase Postgres and files in Supabase Storage. S3 is not a database.
7. **Letting a free Supabase project go quiet.** Seven days of low activity can pause it. Daily agent activity or a small scheduled database touch prevents surprises; know how to restore it.
8. **Letting a GitHub Actions schedule die silently.** Public repos disable schedules after 60 days of no activity; even private schedules can delay or fail. The dashboard must show "last successful run" and alert the owner if stale.
9. **Assuming LLM or data APIs are free.** Many have free tiers or trial credits that can change without notice. Keep the core scoring/qualification deterministic so the system still works without a paid model, cap calls, and never enable auto-recharge.
10. **Free GitHub Actions compute exhaustion on a private repo.** Budget runs: prefer official APIs with compact responses over headless browsers, cache what is allowed, and track minutes in the dashboard or GitHub billing.
11. **Exposing the Supabase service-role key in the browser.** Only the publishable/anon key reaches the frontend. RLS stays on everywhere.

## Sources

- Render: [Pricing](https://render.com/pricing), [Deploy for Free](https://render.com/docs/free), [Static Sites](https://render.com/docs/static-sites), [Background Workers](https://render.com/docs/background-workers), [Cron Jobs](https://render.com/docs/cronjobs), [Workspaces, Members, and Roles](https://render.com/docs/team-members)
- Vercel: [Fair Use Guidelines — Commercial usage](https://vercel.com/docs/limits/fair-use-guidelines), [Hobby Plan](https://vercel.com/docs/plans/hobby), [Pro Plan](https://vercel.com/docs/plans/pro-plan), [Troubleshoot project collaboration](https://vercel.com/docs/deployments/troubleshoot-project-collaboration), [Deploying Git Repositories](https://vercel.com/docs/git)
- GitHub: [GitHub's plans](https://docs.github.com/en/get-started/learning-about-github/githubs-plans), [Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions), [Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)
- Supabase: [About billing on Supabase](https://supabase.com/docs/guides/platform/billing-on-supabase), [Free project pausing](https://supabase.com/docs/guides/platform/free-project-pausing)

Verified 14 December 2026.
