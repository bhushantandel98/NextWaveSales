import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_side_drawer.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/error_banner.dart';
import '../../data/models/app_models.dart';
import 'create_customer_card_screen.dart';
import 'customer_card_summary_screen.dart';
import 'employee_day_summary_screen.dart';
import 'product_selection_screen.dart';
import 'quick_transaction_screen.dart';
import 'slot_booking_screen.dart';
import 'transaction_details_screen.dart';

/// Screens 1 (Saved Cards Dashboard) & 6 (Submitted Cards Dashboard).
class EmployeeShell extends StatefulWidget {
  const EmployeeShell({super.key});

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _dockRight = true;
  double? _dockTop;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final user = deps.authController.currentUser!;
    final repo = deps.counterRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final saved = repo.savedCards;
        final submitted = repo.submittedTransactions;
        final summary = repo.getDaySummary(user.name);

        final cs = Theme.of(context).colorScheme;

        return Scaffold(
          endDrawer: const AppSideDrawer(),
          appBar: AppBar(
            titleSpacing: AppSpacing.lg,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.sports_tennis,
                    color: cs.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('facilityCounter'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${user.name} • 01 Dec',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const QuickTransactionScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bolt, size: 17),
                  label: Text(context.tr('quickEntry')),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Builder(
                builder: (ctx) => IconButton(
                  tooltip: context.tr('profile'),
                  onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                  icon: const Icon(Icons.menu, size: 22),
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: cs.primary,
              unselectedLabelColor: cs.onSurfaceVariant,
              indicatorColor: cs.primary,
              indicatorWeight: 2.5,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              tabs: [
                Tab(text: '${context.tr('savedCards')} (${saved.length})'),
                Tab(text: '${context.tr('submitted')} (${submitted.length})'),
              ],
            ),
          ),
          body: Column(
            children: [
              if (repo.isLoading)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                ),
              if (repo.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: ErrorRetryBanner(
                    message: repo.errorMessage!,
                    onRetry: repo.refreshAll,
                  ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const btnSize = 46.0;
                    final maxY = (constraints.maxHeight - btnSize - 12)
                        .clamp(12.0, double.infinity);
                    final topPos = (_dockTop ?? (maxY - 8)).clamp(12.0, maxY);

                    return Stack(
                      children: [
                        TabBarView(
                          controller: _tabController,
                          children: [
                            RefreshIndicator(
                              onRefresh: repo.refreshAll,
                              child: _SavedCardsTab(cards: saved),
                            ),
                            RefreshIndicator(
                              onRefresh: repo.refreshAll,
                              child: _SubmittedCardsTab(
                                transactions: submitted,
                                summary: summary,
                              ),
                            ),
                          ],
                        ),
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOut,
                          left: _dockRight ? null : 0,
                          right: _dockRight ? 0 : null,
                          top: topPos,
                          child: GestureDetector(
                            onPanUpdate: (details) {
                              setState(() {
                                _dockTop =
                                    (topPos + details.delta.dy).clamp(12.0, maxY);
                                if (details.globalPosition.dx <
                                    constraints.maxWidth / 2) {
                                  _dockRight = false;
                                } else {
                                  _dockRight = true;
                                }
                              });
                            },
                            child: Tooltip(
                              message: context.tr('slotBooking'),
                              child: Material(
                                color: cs.primary.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.horizontal(
                                  left: _dockRight
                                      ? const Radius.circular(24)
                                      : Radius.zero,
                                  right: _dockRight
                                      ? Radius.zero
                                      : const Radius.circular(24),
                                ),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const SlotBookingScreen(),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.horizontal(
                                    left: _dockRight
                                        ? const Radius.circular(24)
                                        : Radius.zero,
                                    right: _dockRight
                                        ? Radius.zero
                                        : const Radius.circular(24),
                                  ),
                                  child: Container(
                                    width: btnSize,
                                    height: btnSize,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                            cs.onPrimary.withValues(alpha: 0.35),
                                      ),
                                      borderRadius: BorderRadius.horizontal(
                                        left: _dockRight
                                            ? const Radius.circular(24)
                                            : Radius.zero,
                                        right: _dockRight
                                            ? Radius.zero
                                            : const Radius.circular(24),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month_outlined,
                                      color: cs.onPrimary,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outlineVariant),
                ),
              ),
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CreateCustomerCardScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1, size: 20),
                label: Text(context.tr('addNewCustomerCard')),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SavedCardsTab extends StatelessWidget {
  final List<CustomerCard> cards;

  const _SavedCardsTab({required this.cards});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (cards.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: cs.outline.withValues(alpha: 0.6),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No saved customer cards',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap "Add New Customer Card" below to start a draft tab.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: cards.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final card = cards[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.customerName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${card.totalItems} products • ${card.courtNumber} • Updated ${card.updatedAtLabel}',
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const StatusPill(label: 'Saved', tone: StatusTone.warning),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Text(
                    AppTypography.formatRupees(card.totalAmount),
                    style: AppTypography.tabular.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductSelectionScreen(card: card),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: Text(context.tr('edit')),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CustomerCardSummaryScreen(card: card),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: Text(context.tr('submit')),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SubmittedCardsTab extends StatelessWidget {
  final List<TransactionRecord> transactions;
  final EmployeeDaySummary summary;

  const _SubmittedCardsTab({
    required this.transactions,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Today's Summary Banner -> Screen 8 (Employee Day Summary)
        AppCard(
          color: cs.primaryContainer.withValues(alpha: 0.55),
          borderColor: cs.primary.withValues(alpha: 0.3),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const EmployeeDaySummaryScreen(),
              ),
            );
          },
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    context.tr('todaysSummary'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    context.tr('daySummary'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: cs.primary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('todaysCollection'),
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary.totalTransactions == 0
                              ? '-'
                              : AppTypography.formatRupees(
                                  summary.totalSubmittedAmount,
                                ),
                          style: AppTypography.tabular.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        context.tr('submittedTxns'),
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summary.totalTransactions == 0
                            ? '-'
                            : '${summary.totalTransactions}',
                        style: AppTypography.tabular.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        if (transactions.isEmpty)
          const EmptyStateView(
            icon: Icons.receipt_long_outlined,
            title: 'No submitted transactions yet',
            subtitle: 'Completed customer cards and quick sales will appear here.',
          )
        else
          for (final txn in transactions) ...[
          AppCard(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TransactionDetailsScreen(transaction: txn),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                txn.customerName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                txn.cardCode ?? txn.txnCode,
                                style: AppTypography.mono.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'By ${txn.submittedBy} • ${txn.timestampLabel}',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: 'Paid • ${txn.paymentMethod.label}',
                      tone: StatusTone.success,
                      icon: Icons.lock_outline,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Text(
                      AppTypography.formatRupees(txn.totalAmount),
                      style: AppTypography.tabular.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: cs.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
