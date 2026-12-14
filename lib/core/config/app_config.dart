/// Build-time configuration for TalentLink.
///
/// Nothing secret lives in the repository. Firebase and Maps credentials are
/// injected with `--dart-define` flags, and the app falls back to a fully
/// offline demo backend when no Firebase project is configured.
class AppConfig {
  const AppConfig._();

  /// Set to `true` with `--dart-define=USE_FIREBASE=true` once a Firebase
  /// project exists and `firebase_options.dart` has real values.
  static const bool useFirebase =
      bool.fromEnvironment('USE_FIREBASE', defaultValue: false);

  /// Mock REST endpoint that serves the employer cohort catalogue.
  static const String catalogBaseUrl = String.fromEnvironment(
    'CATALOG_BASE_URL',
    defaultValue: 'https://globaltech-catalog.example.com',
  );

  /// Google Maps key. When empty the check-in screen shows a coordinate
  /// placeholder instead of a live map.
  static const String googleMapsApiKey =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: '');

  /// Radius used when the catalogue does not define one for an event.
  static const double defaultCheckInRadiusMeters = 150;

  /// How early an attendee may check in before the session starts.
  static const Duration checkInOpensBefore = Duration(minutes: 30);

  /// How late an attendee may check in after the session starts.
  static const Duration checkInClosesAfter = Duration(minutes: 30);

  static bool get mapsEnabled => googleMapsApiKey.isNotEmpty;
}
