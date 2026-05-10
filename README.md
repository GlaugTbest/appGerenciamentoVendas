# Iraê Doce Controle

A Flutter application for managing brigadeiro sales, production expenses, and business metrics. Built for Android with offline-first data persistence and Firebase cloud sync.

## Features

- Order registration with customer name, quantity, unit price, payment method, and status
- Production expense tracking by category
- Dashboard with daily and monthly sales metrics, estimated profit, and a 7-day bar chart
- PIX payment screen with static QR code and manual payment confirmation
- Google Sign-In and email/password authentication with account creation
- Dark mode toggle
- PDF and Excel report export
- Offline-first: all data persists locally via Hive and syncs to Firestore when online
- Pull-to-refresh on all list screens

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3 (Dart) |
| State management | Riverpod 2 (AsyncNotifier, Notifier, Provider) |
| Navigation | GoRouter |
| Remote database | Cloud Firestore |
| Authentication | Firebase Auth (email/password + Google Sign-In) |
| Crash reporting | Firebase Crashlytics |
| Analytics | Firebase Analytics |
| File storage | Firebase Storage |
| Local storage | Hive + Hive Flutter |
| Settings cache | SharedPreferences |
| HTTP client | Dio |
| PIX payments | Mercado Pago API |
| Charts | fl_chart |
| PDF export | pdf + printing |
| Excel export | excel |
| Environment variables | flutter_dotenv |
| UUID generation | uuid |
| Internationalization | intl + flutter_localizations |
| Network detection | connectivity_plus |
| Image picking | image_picker |
| Sharing | share_plus |
| App icon generation | flutter_launcher_icons |

## Architecture

Clean Architecture with three layers:

```
lib/
  core/           # Constants, errors, network, theme, utils
  features/
    auth/         # Authentication (datasource, repository, controller, pages)
    orders/       # Order management
    expenses/     # Expense management
    dashboard/    # Summary metrics and chart
    pix/          # PIX payment screen
    reports/      # Export to PDF and Excel
    settings/     # App settings and user profile
  shared/         # Reusable widgets and services (router, app shell)
```

Each feature follows the pattern: `domain` (entities, repository interface) -> `data` (models, datasources, repository implementation) -> `presentation` (controllers, pages).

Data flow for orders and expenses is offline-first: writes go to Hive immediately, then to Firestore if connected. Reads come from Firestore when online and update the local cache; on failure or offline, the cache is served as fallback.

## Setup

**1. Clone the repository.**

**2. Create a `.env` file at the project root.** This file is excluded from version control.

```env
MERCADO_PAGO_ACCESS_TOKEN=your_token
MERCADO_PAGO_PUBLIC_KEY=your_public_key
MERCADO_PAGO_BASE_URL=https://api.mercadopago.com
MERCADO_PAGO_TEST_PAYER_EMAIL=test_email
PIX_KEY=your_pix_key
APP_NAME=Iraê Doce Controle
APP_VERSION=1.0.0
ENVIRONMENT=development
```

Set `ENVIRONMENT=production` to enable real Mercado Pago API calls. In development mode the PIX screen renders a static QR code without calling the API.

**3. Add `google-services.json` to `android/app/`.** This file is excluded from version control. Download it from the Firebase Console after registering the SHA-1 fingerprint of your signing certificate.

**4. Install dependencies.**

```bash
flutter pub get
```

**5. Run on a connected Android device.**

```bash
flutter run
```

## Google Sign-In

Google Sign-In requires the SHA-1 fingerprint of the signing certificate to be registered in the Firebase Console under Project Settings > Your apps > Android app. After adding the fingerprint, re-download `google-services.json` and enable Google as a sign-in method under Firebase Authentication > Sign-in method.

To obtain the debug SHA-1:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

## Notes

- PIX integration uses the Mercado Pago API. In production mode a real payment is created and the app polls for status every 5 seconds. In development mode a static QR code image (`assets/images/pix_qrcode.png`) is displayed instead.
- The app targets Android only. Google Sign-In is guarded against web and desktop platforms at runtime.
- Hive adapters (`order_model.g.dart`, `expense_model.g.dart`) are committed intentionally because `hive_generator` conflicts with `riverpod_generator` on the `analyzer` version constraint.


## AI-Assisted Development

Parts of the development process were supported by the use of Anthropic's Claude Sonnet 4.6 as an AI-assisted programming tool. The model was used under direct supervision of the development team to support tasks such as code generation, refactoring, debugging assistance, architectural suggestions, and technical documentation.

All architectural decisions, validations, integrations, and final implementations were reviewed, adapted, and approved by the project developers.
