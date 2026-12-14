// Template for FlutterFire configuration.
//
// Run `flutterfire configure --project=<your-project>` to replace this file with
// real values. Until then `AppConfig.useFirebase` stays false and the app runs
// on the bundled demo backend.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static bool get isConfigured => false;

  static FirebaseOptions get currentPlatform {
    if (!isConfigured) {
      throw UnsupportedError(
        'Firebase is not configured yet. Run flutterfire configure, then start the '
        'app with --dart-define=USE_FIREBASE=true.',
      );
    }
    return const FirebaseOptions(
      apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
      appId: String.fromEnvironment('FIREBASE_APP_ID'),
      messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
      projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
      storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    );
  }
}
