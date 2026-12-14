import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthDataSource _dataSource;

  @override
  Stream<AppUser?> authStateChanges() => _dataSource.authStateChanges();

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _dataSource.signInWithEmail(email, password);
    } on Failure {
      rethrow;
    } catch (error) {
      final text = error.toString();
      if (text.contains('invalid-credential') ||
          text.contains('wrong-password') ||
          text.contains('user-not-found')) {
        throw Failure.invalidCredentials();
      }
      if (text.contains('network')) throw Failure.network();
      throw Failure.unknown();
    }
  }

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<bool> canUseBiometrics() => _dataSource.canUseBiometrics();

  @override
  Future<AppUser> signInWithBiometrics() async {
    try {
      return await _dataSource.signInWithBiometrics();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const Failure(
        FailureKind.invalidCredentials,
        'Biometric sign-in is not available for this account yet.',
      );
    }
  }

  @override
  Future<AppUser> updateProfile({String? displayName, String? photoPath}) =>
      _dataSource.updateProfile(displayName: displayName, photoPath: photoPath);
}
