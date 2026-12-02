import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../data/models/app_models.dart';
import 'admin_more_screens.dart';

/// Admin Mobile 2 (Transactions) & 3 (Transaction Details)
class AdminTransactionsScreen extends StatefulWidget {
  const AdminTransactionsScreen({super.key});

  @override
  State<AdminTransactionsScreen> createState() =>
      _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState extends State<AdminTransactionsScreen> {
  String _selectedEmployee = 'All Employees';
  PaymentMethod? _selectedMethod;

  void _openFilterSheet(List<EmployeeProfile> employees) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Transactions',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Employee',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'All Employees',
                        ...employees.map((e) => e.name),
                      ].map((name) {
                        final selected = _selectedEmployee == name;
                        return ChoiceChip(
                          label: Text(name),
                          selected: selected,
                          onSelected: (_) {
                            setSheetState(() => _selectedEmployee = name);
                            setState(() {});
                          },
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Payment Method',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text('All'),
                          selected: _selectedMethod == null,
                          onSelected: (_) {
                            setSheetState(() => _selectedMethod = null);
                            setState(() {});
                          },
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                        ),
                        ...PaymentMethod.values.map((m) {
                          return ChoiceChip(
                            label: Text(m.label),
                            selected: _selectedMethod == m,
                            onSelected: (_) {
                              setSheetState(() => _selectedMethod = m);
                              setState(() {});
                            },
                            selectedColor: Theme.of(context).colorScheme.primaryContainer,
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final filtered = repo.transactions.where((t) {
          if (_selectedEmployee != 'All Employees' &&
              t.submittedBy != _selectedEmployee) {
            return false;
          }
          if (_selectedMethod != null && t.paymentMethod != _selectedMethod) {
            return false;
          }
          return true;
        }).toList();

        final total = filtered.fold(0, (s, t) => s + t.totalAmount);

        return Scaffold(
              appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Transactions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(
                  filtered.isEmpty
                      ? 'No entries'
                      : '${filtered.length} entries • ${AppTypography.formatRupees(total)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () => _openFilterSheet(repo.employees),
                icon: Icon(Icons.tune, size: 18),
                label: Text('Filters'),
              ),
            ],
          ),
          body: filtered.isEmpty
              ? const EmptyStateView(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions found',
                  subtitle: 'Try adjusting your filters or wait for new sales.',
                )
              : ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final txn = filtered[index];
              return AppCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AdminTransactionDetailsScreen(transaction: txn),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(txn.txnCode, style: AppTypography.mono),
                        StatusPill(
                          label:
                              '${txn.paymentStatus.label} • ${txn.paymentMethod.label}',
                          tone: txn.paymentStatus == PaymentStatus.paid
                              ? StatusTone.success
                              : StatusTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${txn.customerName}${txn.cardCode != null ? ' • ${txn.cardCode}' : ''}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${txn.submittedBy} • ${txn.itemCount} items',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AppTypography.formatRupees(txn.totalAmount),
                          style: AppTypography.tabular.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusPill(
                          label: txn.type.label,
                          tone: StatusTone.neutral,
                        ),
                        Text(
                          txn.timestampLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Admin Mobile 3: Transaction Details
class AdminTransactionDetailsScreen extends StatelessWidget {
  final TransactionRecord transaction;

  const AdminTransactionDetailsScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transaction Details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(transaction.txnCode, style: AppTypography.mono),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.lg),
            child: StatusPill(label: 'Finalized', tone: StatusTone.success),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${transaction.customerName}${transaction.cardCode != null ? ' • ${transaction.cardCode}' : ''}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Submitted By ${transaction.submittedBy} (${transaction.employeeCode})',
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.timestampLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Items & Pricing',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final item in transaction.items) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.product.name} × ${item.quantity}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          AppTypography.formatRupees(item.lineTotal),
                          style: AppTypography.tabular.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      AppTypography.formatRupees(transaction.totalAmount),
                      style: AppTypography.tabular.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminApprovalsScreen()),
              );
            },
            icon: Icon(Icons.fact_check_outlined, size: 18),
            label: Text('Review Correction Requests'),
          ),
        ],
      ),
    );
  }
}
