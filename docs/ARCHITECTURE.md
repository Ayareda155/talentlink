# TalentLink architecture report

## The problem

GlobalTech's 5,000 employees use a legacy web portal that nobody opens, and the
talent team cannot tell who actually attended the mandatory in-person cohort
sessions. TalentLink is a mobile-first hub that makes signing in frictionless,
shows learning progress as it happens, and proves physical attendance with the
device's own location hardware.

## Approach

The app is split into three layers per feature, with dependencies pointing
inwards:

- **presentation** holds widgets and BLoCs. It knows nothing about Firebase.
- **domain** holds entities, repository contracts, use cases and pure policies.
- **data** holds Firebase and REST implementations of those contracts.

`lib/core/di/injection.dart` is the only place that chooses an implementation.
Switching between the demo backend and Firebase changes one boolean, because the
UI depends on `AuthRepository`, `LearningRepository` and `CheckInRepository`
rather than on Firebase classes.

State management uses `flutter_bloc`. `AuthBloc` owns the session,
`LearningBloc` owns the catalogue and progress stream, and `CheckInBloc` owns a
single check-in attempt. Each BLoC exposes an immutable state built with
`equatable`, so widgets rebuild only when something they read changes.

## Firebase data model

| Path | Purpose |
| --- | --- |
| `users/{uid}` | profile: email, display name, photo URL, biometric preference |
| `users/{uid}/module_progress/{moduleId}` | `completed`, `completed_at`, read with a snapshot listener so progress syncs across devices |
| `check_ins/{eventId}_{uid}` | attendance record with coordinates, distance and timestamp; the compound document id makes a duplicate check-in impossible |

Cohort sessions and modules are read from the REST catalogue and mapped into
typed domain entities through factory constructors, so a payload change is a
one-file fix.

## Device features

- **Camera and gallery** through `image_picker`, wrapped in
  `AvatarPickerService` so widgets never touch the plugin.
- **Biometrics** through `local_auth`. Firebase keeps the refresh token on
  device, so a successful Face ID or fingerprint check restores the session
  without re-entering the password. Android needs `FlutterFragmentActivity`,
  which the manifest and `MainActivity` already use.
- **Location** through `geolocator`. Permission denial, a disabled location
  service and a permanently denied permission each produce a specific message
  instead of a silent failure.
- **Permissions** are declared in `AndroidManifest.xml` and `Info.plist`, with
  the usage strings Apple requires.

## Check-in rules

`CheckInPolicy` is pure Dart with no plugins, so it is fully unit tested. A
check-in is accepted only when the attendee is inside the venue radius, the
session window is open (30 minutes before the start to 30 minutes after), and no
record exists for that event yet. Rejections carry the measured distance so the
UI can tell the attendee how far away they are.

## Trade-offs

- **Firebase over a custom backend.** The brief rules a custom backend out, and
  Firestore's offline cache gives real-time sync without extra work.
- **Demo backend beside the real one.** Two data source families is more code,
  but it means the app is demonstrable and testable before a Firebase project
  exists, and it keeps the domain layer honest about its contracts.
- **Maps behind a config flag.** A live Google Map needs an API key and a billing
  account. The screen shows the venue coordinates and the radius when no key is
  present rather than crashing or shipping a fake map.
- **No global state library beyond BLoC.** GetIt handles wiring, BLoC handles
  state; adding a second state mechanism would blur ownership.

## What was verified

- `flutter analyze` reports no errors.
- `flutter test` runs 14 tests: form validation, the check-in policy for all five
  outcomes, distance maths, catalogue parsing and progress round-tripping.
- `flutter build web` completes, and a golden render of the login screen was
  captured and inspected.
- A widget test asserts the login screen shows the title, the sign-in button and
  the biometric option when the device reports biometric support.

## Limits

- The Firebase code paths are written but not executed, because no Firebase
  project exists yet.
- Biometrics, the camera and GPS were not exercised on a device or emulator.
- The 3-second cold-start target is not measured; it needs a release build on a
  real device.

## How each sprint is used in this build

| Sprint | What it contributes |
| --- | --- |
| 1, Flutter fundamentals | Responsive layouts, reusable widgets in `core/widgets`, and email and password validation rules shared with the tests. |
| 2, Data and state | `flutter_bloc` for session, catalogue and progress, typed models with factory constructors, and a REST catalogue mapped into domain entities. |
| 3, Firebase and device features | Firebase Authentication, Firestore progress and check-in writes, `image_picker`, `local_auth`, `geolocator`, and the platform permission entries. |
| 4, Design patterns | Clean Architecture layering, dependency injection through GetIt, and a factory pattern for choosing the data source family at start-up. |

## Testing

| Area | What is asserted |
| --- | --- |
| Validation | Empty, malformed and valid email; short passwords; digits-only passwords |
| Check-in policy | Allowed inside the radius, rejected outside it with a distance message, rejected before the window, rejected after it, rejected as a duplicate |
| Distance maths | A known Cairo to Giza pair returns a plausible range in metres |
| Catalogue | The mock REST payload maps into three sessions and five modules with typed fields |
| Progress model | `ModuleProgressModel` survives a JSON round trip |
| Login screen | A widget test asserts the title, sign-in button and biometric option, and a golden image captures the layout |

## Setup checklist for the handover

1. `flutter pub get`
2. Create a Firebase project, enable Email/Password sign-in and Firestore.
3. `flutterfire configure --project=<project>` replaces `firebase_options.dart`.
4. Create the Firestore rules so a user can read and write only their own documents:
   `match /users/{uid} { allow read, write: if request.auth.uid == uid; }` and the same for `users/{uid}/module_progress/{doc}`.
5. Run with `--dart-define=USE_FIREBASE=true`.
6. Add `--dart-define=GOOGLE_MAPS_API_KEY=<key>` to show the live map, and add the key to the Android and iOS maps entries.

## Decision log

| Decision | Why |
| --- | --- |
| Repository interfaces in domain, implementations in data | Keeps Firebase out of the UI and lets tests run without a project. |
| `CheckInPolicy` as a plain class | Attendance rules are the riskiest logic in the app, so they are isolated and unit tested. |
| Failure types instead of raw exceptions | The UI shows one consistent tone for every backend error. |
| Demo data sources shipped in the app | The capstone can be reviewed before the client's Firebase project exists. |
| Photo upload kept behind `AvatarPickerService` | Camera and gallery handling stays out of widgets, and the `XFile` path is normalised in one place. |
