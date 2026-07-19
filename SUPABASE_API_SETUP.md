# RashiOm Supabase API Setup

This app uses a Supabase Edge Function as the protected astrology API proxy.
The FreeAstroAPI key must stay in Supabase secrets and must not be shipped in
the Android APK.

## Project

- Supabase project ref: `rpbioyifbsoumuwojxgp`
- Edge Function: `astro-api`
- App proxy URL:

```sh
https://rpbioyifbsoumuwojxgp.supabase.co/functions/v1/astro-api
```

## Required Secret

Set the real FreeAstroAPI key as a Supabase secret:

```sh
npx supabase secrets set --project-ref rpbioyifbsoumuwojxgp FREE_ASTRO_API_KEY=YOUR_FREEASTRO_KEY
```

## Deploy Function

```sh
npx supabase functions deploy astro-api \
  --project-ref rpbioyifbsoumuwojxgp \
  --no-verify-jwt \
  --use-api
```

## Build App

```sh
flutter build apk --debug \
  --dart-define=SUPABASE_ASTRO_API_BASE_URL=https://rpbioyifbsoumuwojxgp.supabase.co/functions/v1/astro-api
```

Do not pass `FREE_ASTRO_API_KEY` to Flutter builds.
