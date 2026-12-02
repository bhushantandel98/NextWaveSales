import 'package:flutter/material.dart';
import '../../data/api/api_admin_repository.dart';
import '../../data/api/api_auth_repository.dart';
import '../../data/api/api_counter_repository.dart';
import '../../data/mock/mock_admin_repository.dart';
import '../../data/mock/mock_auth_repository.dart';
import '../../data/mock/mock_counter_repository.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/counter_repository.dart';
import '../network/api_client.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _authRepository;
  final Future<void> Function(AppUser user)? _onAuthenticated;
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthController(
    this._authRepository, {
    Future<void> Function(AppUser user)? onAuthenticated,
  }) : _onAuthenticated = onAuthenticated;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signInWithCredentials({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authRepository.signInWithCredentials(
        identifier: identifier,
        password: password,
      );
      _currentUser = user;
      await _onAuthenticated?.call(user);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInAsRole(UserRole role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authRepository.signInAsRole(role);
      _currentUser = user;
      await _onAuthenticated?.call(user);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}

/// Central dependency container.
class AppDependencies {
  final AuthRepository authRepository;
  final AuthController authController;
  final CounterRepository counterRepository;
  final AdminRepository adminRepository;

  AppDependencies._({
    required this.authRepository,
    required this.authController,
    required this.counterRepository,
    required this.adminRepository,
  });

  /// Production / Live Spring Boot API dependencies.
  factory AppDependencies.create({String? baseUrl}) {
    final client = ApiClient(baseUrl: baseUrl);
    final authRepo = ApiAuthRepository(client);
    final counterRepo = ApiCounterRepository(client);
    final adminRepo = ApiAdminRepository(client);

    final authCtrl = AuthController(
      authRepo,
      onAuthenticated: (user) async {
        if (user.role == UserRole.admin) {
          await adminRepo.refreshAll();
        } else {
          await counterRepo.refreshAll();
        }
      },
    );

    return AppDependencies._(
      authRepository: authRepo,
      authController: authCtrl,
      counterRepository: counterRepo,
      adminRepository: adminRepo,
    );
  }

  /// Offline mock dependencies for widget tests.
  factory AppDependencies.mock() {
    final authRepo = MockAuthRepository();
    return AppDependencies._(
      authRepository: authRepo,
      authController: AuthController(authRepo),
      counterRepository: MockCounterRepository(),
      adminRepository: MockAdminRepository(),
    );
  }
}

class AppScope extends InheritedWidget {
  final AppDependencies deps;

  const AppScope({
    super.key,
    required this.deps,
    required super.child,
  });

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.deps;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}
