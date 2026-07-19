# RashiOm Firebase API Setup

The Flutter app now supports a Firebase Functions proxy for astrology API calls.
This keeps the FreeAstroAPI key out of the APK.

## 1. Select your Firebase project

Update `.firebaserc` and replace `rashiom` with your real Firebase project id.

## 2. Install Functions dependencies

```sh
cd functions
npm install
```

## 3. Store the API key in Firebase Secret Manager

```sh
firebase functions:secrets:set FREE_ASTRO_API_KEY
```

Paste your FreeAstroAPI key when prompted.

## 4. Deploy the proxy

```sh
firebase deploy --only functions
```

After deploy, the proxy URL will look similar to:

```text
https://asia-south1-YOUR_PROJECT_ID.cloudfunctions.net/api
```

## 5. Build the app with the Firebase proxy URL

```sh
flutter build apk --release \
  --dart-define=FIREBASE_ASTRO_API_BASE_URL=https://asia-south1-YOUR_PROJECT_ID.cloudfunctions.net/api
```

For local debugging, use the same `--dart-define` with `flutter run`.

## Fallback

If `FIREBASE_ASTRO_API_BASE_URL` is not provided, the app can still call FreeAstroAPI
directly only when `FREE_ASTRO_API_KEY` is explicitly passed with `--dart-define`.
Do not use that direct-key fallback for production.
