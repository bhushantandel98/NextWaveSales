import '../models/app_models.dart';

/// Contract for authentication.
abstract class AuthRepository {
  Future<AppUser> signInWithCredentials({
    required String identifier,
    required String password,
  });

  Future<void> signOut();
}
