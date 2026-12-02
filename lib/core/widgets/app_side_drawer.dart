import 'package:flutter/material.dart';
import '../di/app_dependencies.dart';
import '../localization/app_strings.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// Side menu (Drawer) with Profile details, Language switcher (EN/MR/HI),
/// Light/Dark mode toggle, and Logout.
class AppSideDrawer extends StatelessWidget {
  const AppSideDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final user = deps.authController.currentUser;
    final settings = deps.settingsController;
    final cs = Theme.of(context).colorScheme;

    return Drawer(
      backgroundColor: cs.surface,
      child: SafeArea(
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            final loc = settings.locale;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Header
                if (user != null)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.45),
                      border: Border(
                        bottom: BorderSide(color: cs.outlineVariant),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: cs.primary,
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                children: [
                                  StatusPill(
                                    label: user.role.label,
                                    tone: StatusTone.success,
                                  ),
                                  StatusPill(
                                    label: user.employeeCode,
                                    tone: StatusTone.neutral,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      // Language Selector
                      Text(
                        AppStrings.get('language', loc),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppLocale.values.map((l) {
                          final selected = settings.locale == l;
                          return ChoiceChip(
                            label: Text(l.nativeName),
                            selected: selected,
                            onSelected: (_) => settings.setLocale(l),
                            selectedColor: cs.primaryContainer,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? cs.onPrimaryContainer
                                  : cs.onSurface,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Dark / Light Mode Toggle
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            settings.isDarkMode
                                ? Icons.dark_mode
                                : Icons.light_mode_outlined,
                            color: cs.primary,
                          ),
                          title: Text(
                            AppStrings.get('darkMode', loc),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          value: settings.isDarkMode,
                          onChanged: settings.toggleThemeMode,
                        ),
                      ),
                    ],
                  ),
                ),

                // Logout Footer
                if (user != null)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        deps.authController.signOut();
                      },
                      icon: Icon(Icons.logout, color: cs.error),
                      label: Text(
                        AppStrings.get('logout', loc),
                        style: TextStyle(color: cs.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: cs.error),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
