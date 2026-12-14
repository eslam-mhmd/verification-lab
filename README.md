# Verification Lab — معمل التحقق

A small, legitimate lab for learning how eligibility-verification systems
work from the inside, by building one: approved domains, verification
attempts, rule checks, and device redemptions — with fake data only
(`.example.test` domains).

معمل صغير وشرعي لفهم أنظمة التحقق من الأهلية من جوّه، عن طريق بناء
نظام مصغّر: دومينات معتمدة، محاولات تحقق، فحوصات قواعد، واسترداد
أجهزة — ببيانات وهمية فقط.

## How this lab runs

- **Code:** this GitHub repo (account: eslam-mhmd)
- **Database:** Supabase (Postgres + Row Level Security)
- **Dashboard / hosting:** Cloudflare Workers (eslam-mhmd.workers.dev)
- **Execution:** Muse, through the connected GitHub and Cloudflare
  accounts; steps are planned and reviewed with Islam in chat.

## Sessions

| # | Session | Status |
|---|---------|--------|
| 1 | Database schema + seed scenarios (`session-1/schema.sql`) | Done 2026-12-14 — domains=3, scenarios=6, redemptions=1 |
| 2 | Checking engine (rules that accept / reject / manual-review) | Planned |
| 3 | Dashboard showing where each attempt stopped and why | Planned |
| 4 | Six gap scenarios, run and explained | Planned |
| 5 | Decision: B2B product angle or local agent | Planned |

Full plan: [PLAN.md](PLAN.md)

## Session 1 expected verification

After running `session-1/schema.sql` in the Supabase SQL Editor, the
final check query should return:

```
domains=3, scenarios=6, redemptions=1
```

## Rules of the lab

- Fake data only. No real emails, domains, or accounts.
- No secrets in this repo. Keys and passwords live outside git.
- The lab studies how verification decisions are made; it does not
  bypass anyone else's verification.
