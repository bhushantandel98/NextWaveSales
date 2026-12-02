import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/error_banner.dart';

/// Screen 8: Employee Day Summary
class EmployeeDaySummaryScreen extends StatelessWidget {
  const EmployeeDaySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final user = deps.authController.currentUser!;
    final repo = deps.counterRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final summary = repo.getDaySummary(user.name);

        return Scaffold(
              appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Day Summary', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(
                  '${summary.dateLabel} • ${summary.employeeName}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Submitted Amount',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      summary.totalTransactions == 0
                          ? '-'
                          : AppTypography.formatRupees(summary.totalSubmittedAmount),
                      style: AppTypography.tabular.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.totalTransactions == 0
                          ? 'No finalized transactions today'
                          : '${summary.totalTransactions} finalized transactions today',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.payments_outlined,
                      label: 'Cash Collection',
                      value: summary.totalTransactions == 0
                          ? '-'
                          : AppTypography.formatRupees(summary.cashCollection),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.qr_code_2,
                      label: 'UPI Collection',
                      value: summary.totalTransactions == 0
                          ? '-'
                          : AppTypography.formatRupees(summary.upiCollection),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.badge_outlined,
                      label: 'Customer Cards',
                      value: summary.totalTransactions == 0
                          ? '-'
                          : '${summary.customerCardsCount}',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.bolt,
                      label: 'Quick Transactions',
                      value: summary.totalTransactions == 0
                          ? '-'
                          : '${summary.quickTransactionsCount}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(Icons.local_parking, color: Theme.of(context).colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Total Parking Entries',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      summary.totalTransactions == 0
                          ? '-'
                          : '${summary.parkingEntriesCount}',
                      style: AppTypography.tabular.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
              ),
              child: FilledButton.icon(
                onPressed: summary.isDayClosed
                    ? null
                    : () async {
                        try {
                          await repo.closeEmployeeDay(user.name);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Day summary submitted for Admin review'),
                            ),
                          );
                        } catch (e) {
                          if (context.mounted) showErrorSnackBar(context, e);
                        }
                      },
                icon: Icon(Icons.task_alt, size: 20),
                label: Text(
                  summary.isDayClosed
                      ? 'Day Summary Submitted'
                      : 'Close Day & Submit Summary',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.tabular.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
