import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';

import '../../features/auth/data/datasources/auth_data_source.dart';
import '../../features/auth/data/datasources/demo_auth_data_source.dart';
import '../../features/auth/data/datasources/demo_store.dart';
import '../../features/auth/data/datasources/firebase_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/check_in/data/datasources/demo_check_in_data_source.dart';
import '../../features/check_in/data/datasources/demo_location_data_source.dart';
import '../../features/check_in/data/datasources/firestore_check_in_data_source.dart';
import '../../features/check_in/data/datasources/geolocator_location_data_source.dart';
import '../../features/check_in/data/datasources/location_data_source.dart';
import '../../features/check_in/data/repositories/check_in_repository_impl.dart';
import '../../features/check_in/domain/repositories/check_in_repository.dart';
import '../../features/check_in/domain/services/check_in_policy.dart';
import '../../features/check_in/domain/usecases/check_in_to_session.dart';
import '../../features/learning/data/datasources/catalogue_data_source.dart';
import '../../features/learning/data/datasources/demo_progress_data_source.dart';
import '../../features/learning/data/datasources/firestore_progress_data_source.dart';
import '../../features/learning/data/datasources/http_catalogue_data_source.dart';
import '../../features/learning/data/datasources/mock_rest_catalogue_data_source.dart';
import '../../features/learning/data/datasources/progress_data_source.dart';
import '../../features/learning/data/repositories/learning_repository_impl.dart';
import '../../features/learning/domain/repositories/learning_repository.dart';
import '../../features/learning/domain/usecases/learning_usecases.dart';
import '../../features/learning/presentation/bloc/learning_bloc.dart';
import '../../features/profile/data/avatar_picker_service.dart';
import '../config/app_config.dart';

/// Single composition root. Every widget receives abstractions from here, so
/// swapping Firebase for the demo backend never touches the UI.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies({bool useFirebase = AppConfig.useFirebase}) async {
  if (getIt.isRegistered<AuthRepository>()) return;

  getIt.registerLazySingleton<AvatarPickerService>(AvatarPickerService.new);

  final AuthDataSource authDataSource;
  final ProgressDataSource progressDataSource;
  final CatalogueDataSource catalogueDataSource;
  final LocationDataSource locationDataSource;
  final FirestoreCheckInDataSource? firestoreCheckIns;
  final DemoCheckInDataSource? demoCheckIns;

  if (useFirebase) {
    authDataSource = FirebaseAuthDataSource(FirebaseAuth.instance, LocalAuthentication());
    progressDataSource = FirestoreProgressDataSource(FirebaseFirestore.instance);
    catalogueDataSource = HttpCatalogueDataSource(http.Client());
    locationDataSource = const GeolocatorLocationDataSource();
    firestoreCheckIns = FirestoreCheckInDataSource(FirebaseFirestore.instance);
    demoCheckIns = null;
  } else {
    final store = await DemoStore.open();
    authDataSource = DemoAuthDataSource(store: store);
    progressDataSource = DemoProgressDataSource(store: store);
    catalogueDataSource = const MockRestCatalogueDataSource();
    locationDataSource = const DemoLocationDataSource();
    firestoreCheckIns = null;
    demoCheckIns = DemoCheckInDataSource();
  }

  getIt
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(authDataSource))
    ..registerLazySingleton<LearningRepository>(
      () => LearningRepositoryImpl(catalogueDataSource, progressDataSource),
    )
    ..registerLazySingleton<CheckInRepository>(
      () => CheckInRepositoryImpl(
        location: locationDataSource,
        firestore: firestoreCheckIns,
        demo: demoCheckIns,
      ),
    )
    ..registerLazySingleton<CheckInPolicy>(() => const CheckInPolicy())
    ..registerLazySingleton<SignInWithEmail>(() => SignInWithEmail(getIt()))
    ..registerLazySingleton<SignUpWithEmail>(() => SignUpWithEmail(getIt()))
    ..registerLazySingleton<SignInWithBiometrics>(() => SignInWithBiometrics(getIt()))
    ..registerLazySingleton<CanUseBiometrics>(() => CanUseBiometrics(getIt()))
    ..registerLazySingleton<SignOut>(() => SignOut(getIt()))
    ..registerLazySingleton<WatchAuthState>(() => WatchAuthState(getIt()))
    ..registerLazySingleton<UpdateProfile>(() => UpdateProfile(getIt()))
    ..registerLazySingleton<LoadCatalogue>(() => LoadCatalogue(getIt()))
    ..registerLazySingleton<WatchModuleProgress>(() => WatchModuleProgress(getIt()))
    ..registerLazySingleton<CompleteModule>(() => CompleteModule(getIt()))
    ..registerLazySingleton<CheckInToSession>(() => CheckInToSession(getIt(), getIt()))
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        watchAuthState: getIt(),
        signInWithEmail: getIt(),
        signUpWithEmail: getIt(),
        signInWithBiometrics: getIt(),
        canUseBiometrics: getIt(),
        signOut: getIt(),
        updateProfile: getIt(),
      ),
    )
    ..registerFactory<LearningBloc>(
      () => LearningBloc(
        loadCatalogue: getIt(),
        watchModuleProgress: getIt(),
        completeModule: getIt(),
      ),
    );
}
