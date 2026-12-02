import '../models/app_models.dart';
import '../repositories/auth_repository.dart';
import 'mock_seed_data.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<AppUser> signInWithCredentials({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalized = identifier.trim().toLowerCase();
    if (normalized.contains('admin') || normalized.contains('vikram')) {
      return MockSeedData.demoAdmin;
    }
    return MockSeedData.demoEmployee;
  }

  @override
  Future<AppUser> signInAsRole(UserRole role) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return switch (role) {
      UserRole.admin => MockSeedData.demoAdmin,
      UserRole.employee => MockSeedData.demoEmployee,
    };
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }
}
