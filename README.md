# TalentLink | Local prototype

Run `flutter pub get`, then `flutter run -d chrome`. This is a synthetic-data prototype, not the connected capstone. No sign-in is needed and no information leaves the app. It shows a learning module, local progress, and on-site/off-site check-in examples with an original fictional cohort.

`domain/` holds the cohort type, check-in policy and repository interface. `data/` implements local progress and check-ins. `presentation/` contains the Cubit. `main.dart` wires the dependencies and displays the result. Replace the demo repository with configured Firebase and HTTP adapters before collecting data. The 150 m radius is a demo choice and has not been confirmed as a production requirement.

`flutter test` checks check-in window, distance and invalid coordinates. The source builds for Chrome. No native device test, Firebase connection, hardware permissions, biometric sign-in, photograph upload, real device position, or production maps are included. The capstone video and the final submission are not ready.
