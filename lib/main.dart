import 'package:flutter/material.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'data/models/app_models.dart';
import 'features/admin/admin_shell.dart';
import 'features/auth/login_screen.dart';
import 'features/employee/employee_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies.create();
  await dependencies.authController.restoreSession();
  runApp(FacilityCounterApp(dependencies: dependencies));
}

class FacilityCounterApp extends StatelessWidget {
  final AppDependencies dependencies;

  const FacilityCounterApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      deps: dependencies,
      child: ListenableBuilder(
        listenable: dependencies.settingsController,
        builder: (context, _) {
          return MaterialApp(
            title: 'NextWave Sales',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: dependencies.settingsController.themeMode,
            home: ListenableBuilder(
              listenable: dependencies.authController,
              builder: (context, _) {
                final user = dependencies.authController.currentUser;
                if (user == null) {
                  return const LoginScreen();
                }
                return switch (user.role) {
                  UserRole.employee => const EmployeeShell(),
                  UserRole.admin => const AdminShell(),
                };
              },
            ),
          );
        },
      ),
    );
  }
}
