# Product brief

> Status: working hypothesis. Nothing here is final until the business owner signs off.

## One-liner

**ONEROOF** is a sales and brokerage business that lets a customer get multiple services through one trusted front door — "all under one roof" — while an admin dashboard and AI agents help the owner find, qualify, and work leads.

## The problem we are testing

A customer who needs several related services usually has to find, vet, and coordinate several separate providers. A broker who sells multiple services has the opposite problem: leads arrive through scattered channels, follow-up is manual, and there is no single view of what is working.

ONEROOF is intended to solve both sides:

- **For customers:** one place to describe what they need and get matched to the right service(s), with less friction and more trust.
- **For the business:** one dashboard for leads, pipeline, analytics, and an agent-assisted prospecting engine.

## Two possible brokerage models (undecided)

The phrase "sales/brokerage service for many different services" can describe two different businesses. The choice changes the data model, the agent workflows, and the landing page.

| Model | How money is made | What the product needs |
| --- | --- | --- |
| **A. Brokerage / referral** | ONEROOF captures demand, qualifies it, and routes it to vetted service providers for a commission or fee | Provider directory, lead routing, consent to share details, partner portal later, attribution tracking |
| **B. Multi-service sales house** | ONEROOF sells and fulfills its own bundle of services under one brand, possibly with subcontractors | Service catalog, pricing/quote flow, pipeline, fulfillment status, customer communication |

A hybrid is possible, but v0 should pick one primary model.

## Who it serves

| Audience | What they need |
| --- | --- |
| **Visitor / prospective customer** | Clear explanation of the services, proof of trust, and a short way to ask for help or a quote |
| **Business owner / admin** | A secure login, an at-a-glance view of the business, a leads inbox, pipeline, and control over what the agents do |
| **AI agents / automation** | Scoped credentials, clear tasks, guardrails, and an easy way to record results back to the system |
| **Future service partners** (if Model A) | A way to receive qualified leads and report outcomes (out of scope for v0) |

## Surfaces

### 1. Public landing page

- Explains ONEROOF and the services offered "under one roof".
- Builds trust: who it is for, how it works, proof, FAQs, contact/consent language.
- Captures demand through a short lead form (name, contact, service needed, location, consent).
- Sends conversion/analytics events to the ONEROOF API.
- Design and copy are **not started**; see [design-brief.md](design-brief.md).

### 2. Admin dashboard

- Protected by a real login; invite-only, no public sign-up.
- Shows analytics that matter to a sales/brokerage business — for example: new leads over time, leads by service and source, pipeline by stage, estimated pipeline value, conversion rate, and stale leads needing follow-up.
- Includes a leads inbox with status, notes, owner assignment, and activity history.
- Shows agent runs: what ran, when, what it found, whether it succeeded, and what needs approval.
- Provides an approval queue for any agent-drafted outreach before it is sent.
- Visual design and exact screens are **not started**; they belong in the design brief.

### 3. Agent operations (backend)

- Finds potential leads from allowed sources.
- Normalizes, deduplicates, and enriches them.
- Scores fit and explains the score.
- Drafts personalized outreach for human approval.
- Produces a periodic summary for the owner.
- Runs on a schedule and on demand from the dashboard.

### 4. Backend API

- Single entry point for the frontend.
- Verifies the admin's login on every protected request.
- Owns business logic, validation, analytics queries, and agent-run dispatch.
- Keeps all secret keys server-side.

## First agent roles

| Agent role | Job | Output | Guardrail |
| --- | --- | --- | --- |
| **Lead scout** | Search approved sources for businesses/people matching the ideal customer profile | Raw candidate records with source and timestamp | Respect source terms, robots.txt, rate limits, and privacy law |
| **Enricher** | Fill in useful firmographic/contact details from allowed sources | Normalized lead records with provenance | Do not buy or scrape data that the source forbids; do not guess emails |
| **Scorer** | Compare each lead against agreed fit criteria | 0–100 score + short reason + recommended service | Explainable; criteria are visible and editable by the admin |
| **Drafter** | Write a short, relevant outreach draft | Draft message in the approval queue | **Never auto-sends**; human approves first |
| **Reporter** | Summarize runs, lead quality, and pipeline movement | Dashboard stats + daily/weekly digest | No sensitive data in public logs |

The pilot should start with **one** narrow agent loop (for example: find → dedupe → score → admin review) before adding more roles.

## What "agentic" means in v0

1. An admin or a schedule starts a run.
2. The run is recorded with an ID, trigger, status, timestamps, counts, and errors.
3. Agents call approved tools/APIs with scoped secrets, check results, and write structured output to the database.
4. A human sees the results in the dashboard and decides what happens next.
5. Every step is idempotent and retry-safe; partial runs never leave duplicate leads.

This is deliberately **human-in-the-loop**. The agents do the repetitive research and preparation; the owner keeps control of the customer relationship.

## Non-goals for v0

- Auto-sending cold email or SMS without approval.
- Payment processing, invoicing, or commission payouts.
- Provider/partner portal and multi-tenant accounts.
- Native mobile apps.
- Complex CRM replacement (integrations can come later).
- Storing lead data in the public repository or public Actions logs.

## What success looks like for the pilot

- A visitor can understand the offer and submit a lead on a phone in under two minutes.
- The owner can log in, see the lead, and understand where it came from.
- A scheduled agent run finds new candidates, avoids duplicates, scores them, and produces a review list without manual babysitting.
- The owner can see, in one screen, whether the agent work is producing pipeline.
- Total monthly infrastructure cost remains **$0** during the pilot, with no surprise charges.

## Open product questions

These block the design brief or the build. See the decision log in [roadmap.md](roadmap.md).

1. Which model — A (brokerage/referral), B (multi-service sales house), or hybrid?
2. Which services are offered first, and in what order of priority?
3. What geography is served, and does that change how leads are sourced and contacted?
4. What makes ONEROOF different from going directly to each provider?
5. What is the primary conversion action: form, phone call, booking link, or chat?
6. What happens after a lead arrives today, and who follows up?
7. Which lead sources are allowed and worth paying for later (if any)?
8. What does the business owner want to see first when logging in?
9. Which languages, legal disclaimers, and consent wording are required?
10. What is the brand name treatment, domain, and visual direction?
