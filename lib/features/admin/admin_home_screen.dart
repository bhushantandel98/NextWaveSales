import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/error_banner.dart';
import '../../data/models/app_models.dart';
import 'admin_more_screens.dart';
import 'admin_transactions_screen.dart';

/// Admin Mobile 1: Home
class AdminHomeScreen extends StatefulWidget {
  final VoidCallback onViewAllTransactions;
  final VoidCallback onOpenInventory;

  const AdminHomeScreen({
    super.key,
    required this.onViewAllTransactions,
    required this.onOpenInventory,
  });

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String _period = 'Today';

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final user = deps.authController.currentUser!;
    final repo = deps.adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final txns = repo.transactions;
        final totalCollection = txns.fold(0, (s, t) => s + t.totalAmount);
        final cashTotal = txns
            .where((t) => t.paymentMethod == PaymentMethod.cash)
            .fold(0, (s, t) => s + t.totalAmount);
        final upiTotal = txns
            .where((t) => t.paymentMethod == PaymentMethod.upi)
            .fold(0, (s, t) => s + t.totalAmount);
        final lowStockProducts =
            repo.products.where((p) => p.isLowStock || p.isOutOfStock).toList();
        final pendingApprovals = repo.approvals
            .where((a) => a.status == ApprovalStatus.pending)
            .length;
        final pendingClosings = repo.dayClosings
            .where((d) => d.status != DayClosingStatus.verified)
            .length;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            titleSpacing: AppSpacing.lg,
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.sports_tennis,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  repo.settings.facilityName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Logout / Switch Role',
                onPressed: () => deps.authController.signOut(),
                icon: const Icon(Icons.logout, size: 20),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primaryContainer,
                  child: Text(
                    user.initials,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: repo.refreshAll,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (repo.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      color: AppColors.primary,
                    ),
                  ),
                if (repo.errorMessage != null)
                  ErrorRetryBanner(
                    message: repo.errorMessage!,
                    onRetry: repo.refreshAll,
                  ),
                Text(
                'Good morning, ${user.name}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Mon, 1 Dec • Admin Overview',
                style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Today', 'Yesterday', 'This Week', 'This Month']
                      .map((p) {
                    final selected = _period == p;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(p),
                        selected: selected,
                        onSelected: (_) => setState(() => _period = p),
                        selectedColor: AppColors.primaryContainer,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? AppColors.onPrimaryContainer
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // KPI Grid
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'Total Collection',
                      value: AppTypography.formatRupees(totalCollection),
                      highlight: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _KpiCard(
                      label: 'Total Transactions',
                      value: '${txns.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'Cash Collection',
                      value: AppTypography.formatRupees(cashTotal),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _KpiCard(
                      label: 'UPI Collection',
                      value: AppTypography.formatRupees(upiTotal),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Alerts & Action Queues
              if (lowStockProducts.isNotEmpty) ...[
                AppCard(
                  color: AppColors.warningContainer.withValues(alpha: 0.45),
                  borderColor: AppColors.warning.withValues(alpha: 0.3),
                  onTap: widget.onOpenInventory,
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, color: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Low Stock Alerts',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onWarningContainer,
                              ),
                            ),
                            Text(
                              lowStockProducts
                                  .take(3)
                                  .map((p) => '${p.name} (${p.stockQty})')
                                  .join(' • '),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onWarningContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.warning),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              AppCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminApprovalsScreen()),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.fact_check_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pending Approvals',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$pendingApprovals correction requests awaiting review',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: '$pendingApprovals',
                      tone: pendingApprovals > 0
                          ? StatusTone.warning
                          : StatusTone.success,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              AppCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDayClosingScreen()),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.summarize_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pending Day Closings',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$pendingClosings employee shifts to verify',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: '$pendingClosings',
                      tone: pendingClosings > 0
                          ? StatusTone.warning
                          : StatusTone.success,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: widget.onViewAllTransactions,
                    child: const Text('View All'),
                  ),
                ],
              ),
              for (final txn in txns.take(3)) ...[
                AppCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminTransactionDetailsScreen(transaction: txn),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${txn.customerName} • ${txn.cardCode ?? txn.txnCode}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${txn.submittedBy} • ${txn.paymentMethod.label} • ${txn.timestampLabel}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AppTypography.formatRupees(txn.totalAmount),
                        style: AppTypography.tabular.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            ),
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _KpiCard({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: highlight
          ? AppColors.primaryContainer.withValues(alpha: 0.55)
          : AppColors.surface,
      borderColor: highlight
          ? AppColors.primary.withValues(alpha: 0.3)
          : AppColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlight
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.tabular.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
