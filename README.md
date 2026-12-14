# TalentLink

Flutter capstone for GlobalTech Industries: a mobile learning hub with
authentication, real-time module progress, profile photos, biometric re-entry
and GPS check-in for in-person cohort sessions.

**Live web demo:** https://ayareda155.github.io/talentlink/ — the same code base
compiled for the browser, running on the offline demo backend. Open it on a
phone for the best view.

## What the app does

| Flow | What a learner sees |
| --- | --- |
| Sign in / create account | Validated email and password, inline errors, and a "New here? Create an account" form with name, email and password. |
| Learning dashboard | Progress header and the module catalogue from a mock REST payload, mapped into typed models with factory constructors. Tapping a module marks it complete in real time. |
| Cohort events | Employer sessions with a cover image, venue, trainer and start time. Each card states its check-in window. |
| Venue check-in | A real map (venue pin, the learner's own position, the distance between them) and a check-in window that opens 30 minutes before the session and closes 30 minutes after it starts. Outside the window the page explains when it opens; inside it, one tap checks the learner in. |
| Profile | Picked photo (camera or gallery), account details, biometric status explained in plain words, sign out. |

Device features degrade honestly: if location is off the app says so and shows
an approximate position, and in a browser it explains that Face ID and
fingerprint need the phone build instead of hiding the button.

## Architecture

Clean Architecture with three layers per feature and a single composition root.

```
lib/
  core/
    config/     build-time configuration and the Firebase options template
    di/         GetIt composition root
    error/      Failure types shared by every layer
    utils/      validators, coordinates, distance maths
    widgets/    reusable form, button and banner widgets
  features/
    auth/       data / domain / presentation for sign-in, sign-up, biometrics, profile
    learning/   catalogue, modules, progress
    check_in/   GPS check-in policy, location and check-in data sources
    profile/    avatar picking with image_picker
  app.dart      MaterialApp and the auth gate
  main.dart     bootstrap
test/           28 unit and widget tests plus a rendered login golden
docs/           architecture report (PDF), pitch deck (PDF), architecture notes
```

- **Domain** holds entities (`AppUser`, `CohortSession`, `CheckInDecision`,
  `LocationFix`), repository interfaces and use cases. It imports no Firebase,
  plugin or Flutter widget types.
- **Data** implements those interfaces against Firebase or the offline demo
  backend, and translates platform exceptions into `Failure` values.
- **Presentation** is BLoC plus widgets; no business rules live in a widget.
- **DI** wires everything through GetIt, so swapping Firebase for the demo
  backend never touches the UI.

See `docs/ARCHITECTURE.md` and `docs/TalentLink_Architecture_Report.pdf` for the
long version.

## Data model

| Collection | Document | Fields |
| --- | --- | --- |
| `users` | `{uid}` | `email`, `display_name`, `photo_url`, `biometrics_enabled` |
| `users/{uid}/module_progress` | `{moduleId}` | `completed`, `completed_at` |
| `check_ins` | `{eventId}_{uid}` | `event_id`, `user_id`, `latitude`, `longitude`, `distance_meters`, `checked_in_at` |

Cohort sessions and the module catalogue come from the REST catalogue
(`assets/mock/*.json` in demo mode, `HttpCatalogueDataSource` in production).

## Running it

```bash
flutter pub get
flutter run          # demo mode: no Firebase project needed, create an account from the login screen
```

To connect the real backend:

```bash
flutterfire configure --project=<globaltech-project>
flutter run --dart-define=USE_FIREBASE=true
```

`AppConfig` reads every credential from `--dart-define`, so no key is committed.
`lib/core/config/firebase_options.dart` is a template until `flutterfire
configure` overwrites it.

Build the web demo:

```bash
flutter build web --release --base-href /talentlink/
```

## Quality checks

```bash
flutter analyze     # no errors
flutter test        # 28 tests pass
```

The suite covers validators, the check-in policy (window, radius, duplicates),
catalogue parsing, per-account progress isolation, the demo auth store, the
avatar rendering path, the check-in page and a rendered login golden.

## Documentation

- `docs/TalentLink_Architecture_Report.pdf` — Clean Architecture, state
  management decisions and the Firebase data model.
- `docs/TalentLink_Pitch_Deck.pdf` — the business story in 10 slides.
- `docs/ARCHITECTURE.md` — layer-by-layer notes and decision log.

## Images

Event cover images are free-licensed and bundled with the app; sources and
licenses are listed in [CREDITS.md](CREDITS.md).

## Known limitations

- No Firebase project exists yet, so the Firebase code paths have not been run
  against a live project; the app ships with a demo backend so every flow can be
  reviewed without one.
- Biometrics, camera capture and GPS are exercised on a device or emulator; in
  the browser build the app states which of them are unavailable instead of
  failing silently.
- The web demo maps with OpenStreetMap tiles, so it needs no API key. The native
  build can use Google Maps when `GOOGLE_MAPS_API_KEY` is supplied.
