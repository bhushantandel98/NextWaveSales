import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/error_banner.dart';
import '../../core/widgets/payment_and_success.dart';
import '../../core/widgets/quantity_stepper.dart';
import '../../data/models/app_models.dart';

/// Screen 5: Quick Individual Transaction
class QuickTransactionScreen extends StatefulWidget {
  const QuickTransactionScreen({super.key});

  @override
  State<QuickTransactionScreen> createState() => _QuickTransactionScreenState();
}

class _QuickTransactionScreenState extends State<QuickTransactionScreen> {
  final Map<String, int> _quantities = {};
  PaymentMethod _paymentMethod = PaymentMethod.upi;
  bool _submitting = false;

  void _updateQty(String id, int delta) {
    setState(() {
      final next = (_quantities[id] ?? 0) + delta;
      if (next <= 0) {
        _quantities.remove(id);
      } else {
        _quantities[id] = next;
      }
    });
  }

  Future<void> _submit(List<Product> products) async {
    final items = _quantities.entries
        .map((e) => CartItem(
              product: products.firstWhere((p) => p.id == e.key),
              quantity: e.value,
            ))
        .toList();
    if (items.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final deps = AppScope.of(context);
      final user = deps.authController.currentUser!;
      final txn = await deps.counterRepository.submitQuickTransaction(
        items: items,
        paymentMethod: _paymentMethod,
        employeeName: user.name,
        employeeCode: user.employeeCode,
      );
      if (!mounted) return;
      await showTransactionSuccessDialog(
        context: context,
        referenceLabel: 'Quick Entry ${txn.txnCode}',
        paymentMethod: _paymentMethod,
        totalAmount: txn.totalAmount,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = AppScope.of(context).counterRepository.products;
    final totalAmount = _quantities.entries.fold<int>(0, (s, e) {
      final p = products.firstWhere((p) => p.id == e.key);
      return s + p.price * e.value;
    });

    final bevAndParking = products
        .where((p) =>
            p.category == ProductCategory.beverages ||
            p.category == ProductCategory.parking)
        .toList();
    final equipmentAndOthers = products
        .where((p) =>
            p.category == ProductCategory.equipment ||
            p.category == ProductCategory.others)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quick Entry', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(
              'Single-item direct submit',
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.lg),
            child: StatusPill(label: 'Direct Submit', tone: StatusTone.success),
          ),
        ],
      ),
      body: products.isEmpty
          ? const EmptyStateView(
              icon: Icons.bolt,
              title: 'No products available',
              subtitle: 'Products added by Admin will appear here.',
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (bevAndParking.isNotEmpty) ...[
                  _buildGroup('Beverages & Parking', bevAndParking),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (equipmentAndOthers.isNotEmpty) ...[
                  _buildGroup('Equipment & Others', equipmentAndOthers),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(
                  'Payment Method',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.sm),
                PaymentMethodSelector(
                  selected: _paymentMethod,
                  onChanged: (m) => setState(() => _paymentMethod = m),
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
            onPressed:
                _submitting || totalAmount == 0 ? null : () => _submit(products),
            icon: const Icon(Icons.check, size: 20),
            label: Text(
              'Confirm & Submit • ${AppTypography.formatRupees(totalAmount)}',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(String title, List<Product> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        for (final p in list) ...[
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(p.icon, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        p.isOutOfStock
                            ? 'Out of Stock'
                            : AppTypography.formatRupees(p.price),
                        style: TextStyle(
                          fontSize: 13,
                          color: p.isOutOfStock
                              ? AppColors.warning
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                QuantityStepper(
                  quantity: _quantities[p.id] ?? 0,
                  enabled: !p.isOutOfStock,
                  onIncrement: () => _updateQty(p.id, 1),
                  onDecrement: () => _updateQty(p.id, -1),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
