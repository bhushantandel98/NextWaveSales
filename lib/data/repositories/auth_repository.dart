import '../models/app_models.dart';

/// Contract for authentication.
/// Replace [MockAuthRepository] with an API-backed implementation when backend is ready.
abstract class AuthRepository {
  Future<AppUser> signInWithCredentials({
    required String identifier,
    required String password,
  });

  /// Quick role-based sign-in for testing / demoing Employee and Admin flows.
  Future<AppUser> signInAsRole(UserRole role);

  Future<void> signOut();
}
