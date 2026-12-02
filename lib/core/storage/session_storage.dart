import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/api/api_mappers.dart';
import '../../data/models/app_models.dart';

class SavedSession {
  final String token;
  final AppUser user;

  const SavedSession({required this.token, required this.user});
}

class SessionStorage {
  static const _keyToken = 'nw_auth_token';
  static const _keyUser = 'nw_auth_user';

  Future<void> saveSession({
    required String token,
    required AppUser user,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(
      _keyUser,
      jsonEncode({
        'id': user.id,
        'name': user.name,
        'employeeCode': user.employeeCode,
        'email': user.email,
        'role': ApiMappers.userRoleToApi(user.role),
      }),
    );
  }

  Future<SavedSession?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    final userRaw = prefs.getString(_keyUser);
    if (token == null || token.isEmpty || userRaw == null || userRaw.isEmpty) {
      return null;
    }
    try {
      final map = jsonDecode(userRaw) as Map<String, dynamic>;
      return SavedSession(
        token: token,
        user: ApiMappers.userFromJson(map),
      );
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUser);
  }
}
