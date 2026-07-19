# Supabase Push Automation

RashiOm can send the daily Firebase Cloud Messaging campaigns from Supabase
Edge Functions instead of Firebase Functions.

## Function

The Edge Function is:

```text
supabase/functions/daily-push
```

It accepts:

```json
{"campaign":"morning"}
```

Allowed campaigns:

- `morning`
- `focus`
- `luckyTime`
- `evening`
- `night`

## Required Supabase Secrets

Set these Edge Function secrets:

```bash
supabase secrets set FIREBASE_PROJECT_ID="rashiom-6292a"
supabase secrets set FIREBASE_CLIENT_EMAIL="firebase-adminsdk-...@rashiom-6292a.iam.gserviceaccount.com"
supabase secrets set FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
supabase secrets set RASHIOM_DAILY_PUSH_SECRET="generate-a-long-random-secret"
```

Use a Firebase service account that has permission to send Firebase Cloud
Messaging messages.

## Deploy Function

```bash
supabase functions deploy daily-push --no-verify-jwt
```

## Cron Setup

Migration:

```text
supabase/migrations/20260718175000_schedule_daily_push.sql
```

Before applying it, add these Vault secrets in Supabase SQL editor, replacing
the values:

```sql
select vault.create_secret(
  'https://rpbioyifbsoumuwojxgp.supabase.co/functions/v1/daily-push',
  'rashiom_daily_push_url'
);

select vault.create_secret(
  'same-long-random-secret-as-RASHIOM_DAILY_PUSH_SECRET',
  'rashiom_daily_push_secret'
);
```

Then apply the migration:

```bash
supabase db push
```

## Schedule

Supabase Cron runs in UTC. These jobs preserve the intended Asia/Kolkata times:

- `02:00 UTC` - `07:30 IST` morning rashi
- `05:00 UTC` - `10:30 IST` best move/focus
- `07:30 UTC` - `13:00 IST` lucky time
- `12:00 UTC` - `17:30 IST` evening do/don't
- `15:00 UTC` - `20:30 IST` night reflection

## Images

The function uses the uploaded i.ibb.co images directly:

- `https://i.ibb.co/6JbLD3Yc/call-NQd-Mpco94tlfpj-Fj-PNswz-Zmt.png`
- `https://i.ibb.co/JRGQgkhx/call-v-Qp-Lydoobc2kw-S79na-A5p5n-M.png`
- `https://i.ibb.co/7x2zq2TX/call-3k58tx-Mw6-KDHC98lpq-Qxoz-G2.png`
- `https://i.ibb.co/60tztLtN/call-mo-Krxo-S7fsos-Glcdr-DF9pz-Yj.png`
- `https://i.ibb.co/Dgtb2z3S/call-1go-R3-Sg-Ob37-BWTb7-QBu1-Kl3-N.png`

