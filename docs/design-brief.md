# Design brief (to complete before any frontend work)

> Status: **not started.** Do not choose colors, write UI code, or scaffold a frontend until this brief is filled in and approved by the business owner.

Use this as a working document. Short, specific answers are more useful than long ones. "Not sure" is a valid answer that becomes a decision to make.

## 1. Business basics

- What services does ONEROOF offer first? List them in priority order.
- Which brokerage model applies: referral/brokerage, multi-service sales house, or hybrid? (See [product-brief.md](product-brief.md).)
- What geography is served (city, state, country, remote)?
- What is the legal business name, and what contact details must appear on the site?
- What makes ONEROOF different from contacting each provider directly?
- What proof can we show (years of experience, licenses, partners, testimonials, numbers, guarantees)?

## 2. Audience and conversion

- Who is the ideal customer? Describe one or two realistic examples.
- What is the one action a visitor should take (form, call, booking, chat)?
- What are the top three objections a visitor will have?
- What fields must the lead form collect, and which are optional?
- What consent language is required to contact the lead?
- What happens after the form is submitted today?

## 3. Brand direction

- Three to five adjectives the brand should feel like.
- Brands, sites, or styles to reference (links/screenshots welcome).
- Things to avoid (clichés, colors, imagery, tone).
- Is there an existing logo, color palette, or font? Attach or link it.
- Tone of voice: formal, plain-spoken, premium, friendly, local, etc.
- Photography/illustration direction; any required accessibility considerations.

## 4. Public landing page

- Page sections in order (for example: hero, services, how it works, proof, FAQ, final call to action).
- Core headline and subheadline, or key message points if copy is still open.
- Service descriptions and any pricing/offer details that can be public.
- Trust elements and legal links needed (privacy policy, terms, licensing).
- Mobile-first expectations and any device/browser constraints.
- SEO basics: page title, description, target searches, social share image.

## 5. Admin dashboard

- Who logs in (Owner only, Owner + Builder, others)?
- What are the first three numbers or charts the Owner wants to see on login?
- Walk through the main jobs:
  - reviewing a new lead
  - moving a lead through the pipeline
  - adding a note or setting a follow-up
  - starting an agent run
  - approving or rejecting an outreach draft
- Lead fields, pipeline stages, and service categories to show.
- What should be filterable, searchable, or exportable?
- Is mobile use of the dashboard important, or mostly desktop?
- Notification preferences (email digest, in-app only, stale-lead warnings).

## 6. Agents

- Which lead sources are allowed and available at $0?
- Ideal-customer criteria and what makes a lead score high or low.
- How often should the lead scout run (daily, hourly, weekdays only)?
- What should happen to low-score leads?
- What outreach channels will be used later (email, phone, SMS, none in v0)?
- Who approves drafts, and what is the turnaround expectation?
- What must the dashboard show about a run so the Owner trusts it?

## 7. Technical and quality constraints

- Static frontend built for Vercel (Hobby for build/preview; commercial launch uses Vercel Pro or a free commercial-friendly host). Must stay portable.
- The frontend calls the Render API over HTTPS and never stores app data locally; admin authentication is via Supabase Auth, invite-only.
- Accessibility target: WCAG 2.1 AA basics (keyboard navigation, contrast, labels, focus states).
- Performance target: fast on mid-range phones; keep image/font weight low because the Render API has 5 GB/month bandwidth on Hobby and Supabase Free has 5 GB egress.
- Privacy: collect only what is needed; no third-party trackers without approval; first-party analytics events only.
- Required browsers/devices.

## 8. Sign-off

- [ ] Business model and first services agreed
- [ ] Copy/messaging approved
- [ ] Brand direction approved
- [ ] Landing page sections approved
- [ ] Dashboard jobs and first-screen metrics approved
- [ ] Agent sources, scoring, and approval flow approved
- [ ] Owner has reviewed and approved the complete brief
