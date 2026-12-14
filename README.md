# TalentLink

Flutter capstone for GlobalTech Industries: a mobile learning hub with Firebase
authentication, real-time module progress, and GPS check-in for in-person cohort
sessions.

## What is in this repository

```
lib/
  core/
    config/     build-time configuration and the Firebase options template
    di/         GetIt composition root
    error/      Failure types shared by every layer
    utils/      validators, coordinates, distance maths
    widgets/    reusable form, button and banner widgets
  features/
    auth/       data / domain / presentation for sign-in, biometrics, profile
    learning/   catalogue, modules, progress
    check_in/   GPS check-in policy, location and Firestore data sources
    profile/    avatar picking with image_picker
  app.dart      MaterialApp and the auth gate
  main.dart     bootstrap
test/           14 unit and widget tests plus a rendered login golden
docs/           architecture report, pitch deck, decision log
```

## Running it

The app ships with a demo backend so it can be run and demonstrated without any
Firebase project.

```bash
flutter pub get
flutter run                 # demo mode: aya@globaltech.example / Talent123
```

To connect the real backend:

```bash
flutterfire configure --project=<globaltech-project>
flutter run --dart-define=USE_FIREBASE=true \
            --dart-define=GOOGLE_MAPS_API_KEY=<maps-key>
```

`AppConfig` reads every credential from `--dart-define`, so no key is committed.
`lib/core/config/firebase_options.dart` is a template until `flutterfire
configure` overwrites it.

## Checks that were run

```bash
flutter analyze          # no errors
flutter test             # 14 tests pass
flutter build web        # builds (build/web)
```

## Data model

| Collection | Document | Fields |
| --- | --- | --- |
| `users` | `{uid}` | `email`, `display_name`, `photo_url`, `biometrics_enabled` |
| `users/{uid}/module_progress` | `{moduleId}` | `completed`, `completed_at` |
| `check_ins` | `{eventId}_{uid}` | `event_id`, `user_id`, `latitude`, `longitude`, `distance_meters`, `checked_in_at` |

Cohort sessions and the module catalogue come from the REST catalogue
(`assets/mock/*.json` in demo mode, `HttpCatalogueDataSource` in production).

## Not covered by this build

- No Firebase project exists yet, so the Firebase code paths have not been run
  against a live project.
- Biometrics, camera capture and GPS have not been exercised on a physical
  device or emulator; only the permission handling and the policy logic are
  tested.
- The Google Map renders only when `GOOGLE_MAPS_API_KEY` is supplied.
