# mElon Mobile (Flutter)

Cross-platform learner app for **mElon Basic Education**. Shares the existing Cognito pool, HTTP API, and DynamoDB with the web SPA in `../frontend`.

Admin content tools stay on the **web SPA** for v1.

## Setup

```bash
cd mobile
flutter pub get
flutter run                 # uses **dev** API by default
flutter run --dart-define=STEM_ENV=prod
```

Config lives in `lib/config/stem_config.dart` (same values as `frontend/index.html` `STEM_CONFIG`).

## Form factors

- **Phone:** bottom navigation — Home · Study · Insights · Profile  
- **Tablet** (`shortestSide >= 600`): navigation rail + multi-pane layouts  

## Architecture

```
Flutter app → Cognito (SRP, same web client id)
           → API Gateway HTTP API (Bearer id token)
           → Lambda → DynamoDB / S3 media
```

Web deploy (S3/CloudFront) is **unchanged**. This app is an additional client.

## Mockups

See `../docs/mockups/mElon_Mobile_Tablet_UI_Mockups.pdf`.
