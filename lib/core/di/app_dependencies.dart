import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/api/api_admin_repository.dart';
import '../../data/api/api_auth_repository.dart';
import '../../data/api/api_counter_repository.dart';
import '../../data/models/app_models.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/counter_repository.dart';
import '../localization/app_strings.dart';
import '../network/api_client.dart';
import '../storage/session_storage.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _authRepository;
  final ApiClient? _apiClient;
  final SessionStorage? _sessionStorage;
  final Future<void> Function(AppUser user)? _onAuthenticated;
  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthController(
    this._authRepository, {
    ApiClient? apiClient,
    SessionStorage? sessionStorage,
    Future<void> Function(AppUser user)? onAuthenticated,
  })  : _apiClient = apiClient,
        _sessionStorage = sessionStorage,
        _onAuthenticated = onAuthenticated;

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

  Future<void> restoreSession() async {
    final storage = _sessionStorage;
    if (storage == null) return;
    final saved = await storage.loadSession();
    if (saved == null) return;

    _apiClient?.setToken(saved.token);
    _currentUser = saved.user;
    notifyListeners();
    unawaited(_onAuthenticated?.call(saved.user));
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
      final token = _apiClient?.token;
      if (token != null && token.isNotEmpty) {
        await _sessionStorage?.saveSession(token: token, user: user);
      }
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
    await _sessionStorage?.clearSession();
    _apiClient?.setToken(null);
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}

/// Central dependency container (API-only).
class AppDependencies {
  final AuthRepository authRepository;
  final AuthController authController;
  final CounterRepository counterRepository;
  final AdminRepository adminRepository;
  final AppSettingsController settingsController;

  AppDependencies._({
    required this.authRepository,
    required this.authController,
    required this.counterRepository,
    required this.adminRepository,
    required this.settingsController,
  });

  factory AppDependencies.create({String? baseUrl}) {
    final client = ApiClient(baseUrl: baseUrl);
    final authRepo = ApiAuthRepository(client);
    final counterRepo = ApiCounterRepository(client);
    final adminRepo = ApiAdminRepository(client);

    final authCtrl = AuthController(
      authRepo,
      apiClient: client,
      sessionStorage: SessionStorage(),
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
      settingsController: AppSettingsController(),
    );
  }
}

class AppScope extends InheritedNotifier<AppSettingsController> {
  final AppDependencies deps;

  AppScope({
    super.key,
    required this.deps,
    required super.child,
  }) : super(notifier: deps.settingsController);

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.deps;
  }
}
