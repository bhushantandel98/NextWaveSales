import '../../core/network/api_client.dart';
import '../models/app_models.dart';
import '../repositories/auth_repository.dart';
import 'api_mappers.dart';

class ApiAuthRepository implements AuthRepository {
  final ApiClient _client;

  ApiAuthRepository(this._client);

  @override
  Future<AppUser> signInWithCredentials({
    required String identifier,
    required String password,
  }) async {
    final trimmedId = identifier.trim();
    if (trimmedId.isEmpty || password.isEmpty) {
      throw const ApiException('Please enter both ID/Email and password.');
    }

    final data = await _client.post(
      '/api/auth/login',
      body: {
        'identifier': trimmedId,
        'password': password,
      },
    ) as Map<String, dynamic>;

    final token = data['token'] as String?;
    final userJson = data['user'] as Map<String, dynamic>?;
    if (token == null || token.isEmpty || userJson == null) {
      throw const ApiException('Invalid login response from server.');
    }

    _client.setToken(token);
    return ApiMappers.userFromJson(userJson);
  }

  @override
  Future<AppUser> signInAsRole(UserRole role) async {
    final data = await _client.post(
      '/api/auth/quick-login',
      body: {'role': ApiMappers.userRoleToApi(role)},
    ) as Map<String, dynamic>;

    final token = data['token'] as String?;
    final userJson = data['user'] as Map<String, dynamic>?;
    if (token == null || token.isEmpty || userJson == null) {
      throw const ApiException('Invalid quick-login response from server.');
    }

    _client.setToken(token);
    return ApiMappers.userFromJson(userJson);
  }

  @override
  Future<void> signOut() async {
    _client.setToken(null);
  }
}
