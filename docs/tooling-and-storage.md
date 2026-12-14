# Tooling and storage

> Status as of 14 December 2026. No paid resources, no AWS account, and no cloud database have been created.

## The short answer: where ONEROOF data lives

**Supabase Free is the storage layer.** No Render persistent disk, no S3, no AWS account is needed.

| What you need to keep | Where it goes | Free allowance |
| --- | --- | --- |
| Leads, contact details, pipeline, admin users, analytics events, agent-run history, SEO recommendations | **Supabase Postgres** | 500 MB database |
| Uploaded/generated files (PDFs, images, exports, reports) | **Supabase Storage** (included in the same project) | 1 GB storage |
| Admin login sessions | **Supabase Auth** (included) | 50,000 monthly active users |

- Supabase Free requires **no credit card** and does not expire after 30 days. Data stays when Render or Vercel is redeployed, restarted, or wiped.
- It pauses after 7 days of low activity; a few daily requests or a small scheduled heartbeat keep it active, and it can be restored from the dashboard.
- No downloadable backups on Free: keep the database schema in git migrations and export important tables periodically.
- **Render free web service and Vercel keep nothing.** Do not use their local filesystem for SQLite, JSON files, uploads, or logs you care about.
- **S3 is not a database.** It would only be for files/backups, and AWS's new-account free plan lasts 6 months. If 1 GB of files is not enough later, **Cloudflare R2** gives 10 GB/month free with the same S3-compatible API.

## CLI status

| Tool | Installed? | Authenticated? | Intended use |
| --- | --- | --- | --- |
| **Render CLI** | Yes, v2.7.1 | Yes — default `~/.render` profile is signed in to the dedicated newer ONEROOF account/workspace (no services yet) | Deploying and inspecting Render static site, web service, logs, env vars |
| **Vercel CLI** | Yes, v59.11.2 (v69.1.0 is available) | Yes — signed in on a Hobby account | Available for previews/experiments only. Not for commercial ONEROOF hosting on Hobby |
| **AWS CLI** | Yes, v2.44.0 (per-user install via the official signed installer) | **No** — no AWS account or credentials configured | Managing S3 buckets, optional DynamoDB tables, or S3-compatible object storage once credentials exist |
| **`psql`** | Yes (PostgreSQL 18 client) | Not connected | Running SQL against the Supabase Postgres database using its connection string |
| **Supabase CLI** | Not installed | — | Optional local tooling; install when migrations/local development begin |

### AWS CLI setup (after an AWS or S3-compatible account exists)

Never put access keys in this repository or in shell history you share. Prefer short-lived sign-in (`aws login`) or an IAM Identity Center profile over long-lived access keys. If an IAM user must be used, create a dedicated one with least privilege and store credentials in the AWS CLI's local profile only.

```powershell
# Verify the CLI is installed
aws --version

# Sign in / configure a named profile when an account is ready (do not paste secrets into chat or files)
aws configure --profile oneroof
# or (newer accounts): aws login --profile oneroof

# Verify identity and inspect buckets
aws sts get-caller-identity --profile oneroof
aws s3 ls --profile oneroof

# Example: create a private bucket in the chosen region
aws s3 mb s3://YOUR-UNIQUE-ONEROOF-BUCKET --region us-east-1 --profile oneroof
```

## S3 is object storage, not a database

Amazon S3 stores whole objects (files) in buckets. It is excellent for:

- user uploads, documents, images, and generated exports;
- backups and snapshots;
- static assets and data-lake style files (CSV/JSON/Parquet);
- replicating a SQLite database's write-ahead log as a **backup** (for example with Litestream).

It is **not** a replacement for the application database:

- No tables, rows, queries, joins, indexes, or transactions.
- Updating one field means replacing the whole object (or using awkward external indexes).
- No row-level locking or concurrent-writer safety.
- SQLite cannot run with its live database file on S3; SQLite needs a local writable filesystem with working file locks. A "SQLite plus S3" pattern still needs a real disk somewhere to run the database, which a free Render web service does not have.
- Render's free web service filesystem is ephemeral. A local SQLite file there would disappear on every redeploy, restart, or spin-down.

**Decision:** the ONEROOF system of record is **Supabase Free Postgres** (database + Auth + row-level security). No Render persistent disk is needed. Object storage is only for files/backups and can be added later when a real feature needs it.

## What AWS Free Tier actually offers in December 2026

The old "5 GB S3 free for 12 months + 750-hour RDS" offer applies only to legacy accounts created before **15 July 2025**. New AWS accounts get the newer credit-based plan:

| Offer | New-account reality | Fit for ONEROOF |
| --- | --- | --- |
| **Free plan** | $100 in credits at sign-up plus up to $100 more for guided activities; lasts **6 months** or until credits run out, whichever comes first. When it ends, the account closes automatically (data retained for 90 days, then deleted) unless upgraded to a Paid plan. | Good for a short experiment only; not a durable free home for business data |
| **Amazon S3** | Credit-based for new accounts rather than a permanent 5 GB/month free tier. Requests, storage, and data transfer consume credits or bill on a Paid plan. | Fine as a temporary object store or backup target; not a database |
| **Amazon DynamoDB** | Always-free allowance of 25 GB storage, 25 write capacity units, and 25 read capacity units per month; a real NoSQL key-value/document database with an AWS CLI (`aws dynamodb`). | Possible side project, but still tied to the AWS account (which must be upgraded to Paid to survive past 6 months) and separate from Supabase Auth/SQL. Not recommended as the core database |
| **Amazon RDS / Aurora** | Credit-based trial resources on the Free plan; not permanently free for new accounts. | Not a $0 option for ONEROOF |

An AWS account signup requires the user's own identity and payment verification, so it cannot be created on the user's behalf by an agent, and we should not add a payment method while the budget is $0.

## Free object-storage alternatives when files are actually needed

| Option | Free allowance | Notes |
| --- | --- | --- |
| **Supabase Storage** | 1 GB storage included with Supabase Free | Simplest: same project/account, same access rules via RLS. Good default for small uploads |
| **Cloudflare R2** | 10 GB-month storage, 1 million Class A operations, 10 million Class B operations, free egress per month | S3-compatible API; works with AWS CLI using `--endpoint-url https://<account-id>.r2.cloudflarestorage.com`; requires a Cloudflare account (not created yet) |
| **AWS S3 (new Free plan)** | Credit-based, 6-month account window | Only if an AWS account already exists or a short-lived experiment is worth it; configure AWS CLI with a `oneroof` profile |

## Rules

- Do not add an AWS account, payment method, bucket, database, or other cloud resource until the build actually needs it and the account owner approves.
- Do not commit `~/.aws/credentials`, access keys, bucket secrets, or connection strings.
- Prefer one least-privilege IAM user/role per purpose (for example, an agent that may only read/write one bucket prefix) over root credentials.
- Supabase service-role keys, database URLs, and AWS keys belong in the secret store for the app or agent that uses them, never in frontend code.

## Sources

- AWS: [Free Tier](https://aws.amazon.com/free/), [Free Tier FAQs](https://aws.amazon.com/free/free-tier-faqs/), [Choosing a Free Tier plan](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier-plans.html), [Free databases](https://aws.amazon.com/free/database/), [S3 pricing — Free Tier](https://aws.amazon.com/s3/pricing/), [DynamoDB pricing — free tier](https://aws.amazon.com/dynamodb/pricing/), [Installing the AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- Render: [Deploy for Free](https://render.com/docs/free)
- Supabase: [About billing](https://supabase.com/docs/guides/platform/billing-on-supabase)
- Cloudflare: [R2 pricing](https://developers.cloudflare.com/r2/pricing/)
- Litestream: [Replicating to Amazon S3](https://litestream.io/guides/s3), [VFS limitations](https://litestream.io/reference/vfs)

Verified 14 December 2026.
