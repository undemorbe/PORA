# PORA

PORA is a Flutter mobile app for shared household grocery planning, backed by
the Go API in `backend/`.

## Current Scope

- Phone / email OTP authentication, onboarding and tutorial.
- Family groups with invite links / QR codes and real-time shared lists.
- Personal lists, sections, urgent items, repeating reminders, member notify.
- Recipe import (web pages, YouTube, share sheet) into a chosen list.
- Pora AI chat and tips (with in-app reporting of AI answers).
- Purchase insights and restock predictions.
- Home widget, app shortcuts, Material You, iOS Live Activity.
- In-app account deletion (Settings → Delete account) and a public
  `/account/delete` page on the backend.

## Tech Stack

Mobile app:

- Flutter `3.50.1` (pinned in CI) with Dart SDK `^3.13.0`.
- `auto_route` for generated navigation.
- `mobx` and `flutter_mobx` for state management.
- `get_it` for dependency injection.
- `dio` and `retrofit` for HTTP clients, `web_socket_channel` for real-time
  updates.
- `json_serializable` for JSON models.
- `flutter_secure_storage` for token storage.
- `hive` and `hive_flutter` for local storage, `connectivity_plus` for network
  status.
- Firebase Cloud Messaging, Crashlytics and Analytics;
  `flutter_local_notifications` for local notifications.
- `home_widget`, `quick_actions`, `receive_sharing_intent` and `dynamic_color`
  for platform integrations.
- `recipe_scraper` for recipe import.
- `flutter_dotenv` for runtime environment configuration.
- `flutter gen-l10n` ARB localization.
- `talker_flutter` for logging and route observation.

Admin analytics site (`admin/`):

- Vue 3, `vue-router`, TypeScript and Vite.
- Vitest for tests.

Web version of the app (`web/`):

- Vue 3, TypeScript and Vite; Pinia and `vue-router`.
- Same Go API and accounts. Translations, product art and the shared Dart logic
  (product catalog, quick add, recipe import, AI prompts) are taken from the app
  by `npm run sync`; run it after changing them.
- `npm run dev` serves it on `http://localhost:5174`.

CI/CD: GitHub Actions and fastlane (Android releases).

## Project Layout

```text
lib/
  main.dart
  app/
    features/        Feature modules split into data/domain/presentation layers.
    internal/        App-wide infrastructure, theme, DI, routing, storage, l10n.
assets/
  fonts/            Inter font family.
android/
ios/
test/
```

Generated files live next to their sources (`*.g.dart`, `app_router.gr.dart`,
and `l10n/generated/*`). Do not edit generated files by hand.

## Environment

Create a local `.env` file in the project root:

```dotenv
API_URL=https://your-api.example.com
```

The `.env` file is listed as a Flutter asset and is intentionally ignored by
Git. CI creates a minimal `.env` during validation and release builds.

## Getting Started

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run
```

Run on a specific target:

```bash
flutter run -d ios
flutter run -d android
```

## Development Commands

```bash
flutter analyze
flutter test
dart format .
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs
flutter gen-l10n
```

Run a single test file or test name:

```bash
flutter test test/dummy_test.dart
flutter test --name "pattern"
```

## CI/CD

GitHub Actions workflow: `.github/workflows/dart.yml`.

The validation job runs on pull requests to `main` and `dev`, and checks:

- dependency installation;
- Dart formatting;
- Flutter static analysis;
- unit and widget tests with coverage.

The Android delivery job runs only after a successful push to `main`. It builds
a release App Bundle (`.aab`) and uploads it as a workflow artifact.

Required Android release secrets:

- `ANDROID_KEYSTORE_BASE64`: base64-encoded release keystore.
- `ANDROID_KEY_PROPERTIES`: contents of `android/key.properties`.

Optional runtime configuration:

- `API_URL`: GitHub Actions variable or secret used to generate `.env`.

## Notes

- `InjectionContainer.init()` must complete before `runApp`.
- Update generated code after editing routes, Retrofit clients, JSON models, or
  MobX stores.
- Keep feature code inside `lib/app/features/<feature>/` and shared UI or
  infrastructure inside `lib/app/internal/`.

## License

The source code is available for educational use only. Commercial use and any
AI use, including model training, are prohibited. See [LICENSE](LICENSE).
