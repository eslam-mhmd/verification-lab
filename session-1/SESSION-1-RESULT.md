# Session 1 result — 2026-12-14

Run by Muse through the connected Supabase account (Management API),
on Islam's project `vqauqctqlrpgylddmfkd` (eu-west-1, ACTIVE_HEALTHY).

## Verification output

```
domains=3, scenarios=6, redemptions=1
```

Exactly as expected.

## Tables created (Row Level Security enabled on all)

- `approved_domains` — RLS: true
- `device_redemptions` — RLS: true
- `verification_attempts` — RLS: true
- `verification_checks` — RLS: true

## Problems hit

None. The schema ran clean on the first attempt and is safe to re-run.

## Open question for Session 2

Scenario 6 (manual review due to attempt pattern): should the engine
count attempts from the same device within an hour, or distinct
accounts from the same device? Threshold is Islam's decision.
