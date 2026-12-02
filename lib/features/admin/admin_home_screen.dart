import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/error_banner.dart';
import '../../data/models/app_models.dart';
import 'admin_more_screens.dart';
import 'admin_transactions_screen.dart';

/// Admin Mobile 1: Home
class AdminHomeScreen extends StatefulWidget {
  final VoidCallback onViewAllTransactions;
  final VoidCallback onOpenInventory;
  final VoidCallback? onOpenApprovals;
  final VoidCallback? onOpenDayClosing;

  const AdminHomeScreen({
    super.key,
    required this.onViewAllTransactions,
    required this.onOpenInventory,
    this.onOpenApprovals,
    this.onOpenDayClosing,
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
          appBar: AppBar(
            titleSpacing: AppSpacing.lg,
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.sports_tennis,
                    color: Theme.of(context).colorScheme.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  context.tr('appName'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.tr('profile'),
                onPressed: () => Scaffold.of(context).openEndDrawer(),
                icon: Icon(Icons.menu, size: 22),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: repo.refreshAll,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (repo.isLoading)
                  Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                if (repo.errorMessage != null)
                  ErrorRetryBanner(
                    message: repo.errorMessage!,
                    onRetry: repo.refreshAll,
                  ),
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
                        selectedColor: Theme.of(context).colorScheme.primaryContainer,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Theme.of(context).colorScheme.onPrimaryContainer
                              : Theme.of(context).colorScheme.onSurfaceVariant,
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
                      label: context.tr('totalCollection'),
                      value: txns.isEmpty
                          ? '-'
                          : AppTypography.formatRupees(totalCollection),
                      highlight: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _KpiCard(
                      label: context.tr('totalTransactions'),
                      value: txns.isEmpty ? '-' : '${txns.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: context.tr('cashCollection'),
                      value: txns.isEmpty
                          ? '-'
                          : AppTypography.formatRupees(cashTotal),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _KpiCard(
                      label: context.tr('upiCollection'),
                      value: txns.isEmpty
                          ? '-'
                          : AppTypography.formatRupees(upiTotal),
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
                      Icon(Icons.inventory_2_outlined, color: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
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
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.onWarningContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.warning),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              AppCard(
                onTap: () {
                  if (widget.onOpenApprovals != null) {
                    widget.onOpenApprovals!();
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminApprovalsScreen(),
                      ),
                    );
                  }
                },
                child: Row(
                  children: [
                    Icon(Icons.fact_check_outlined, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pending Approvals',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$pendingApprovals correction requests awaiting review',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                onTap: () {
                  if (widget.onOpenDayClosing != null) {
                    widget.onOpenDayClosing!();
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminDayClosingScreen(),
                      ),
                    );
                  }
                },
                child: Row(
                  children: [
                    Icon(Icons.summarize_outlined, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pending Day Closings',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$pendingClosings employee shifts to verify',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                  Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: widget.onViewAllTransactions,
                    child: Text('View All'),
                  ),
                ],
              ),
              if (txns.isEmpty)
                const EmptyStateView(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions yet',
                  subtitle: 'Counter transactions will appear here.',
                )
              else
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
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${txn.submittedBy} • ${txn.paymentMethod.label} • ${txn.timestampLabel}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                          color: Theme.of(context).colorScheme.primary,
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
          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.55)
          : Theme.of(context).colorScheme.surface,
      borderColor: highlight
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
          : Theme.of(context).colorScheme.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlight
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.tabular.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
