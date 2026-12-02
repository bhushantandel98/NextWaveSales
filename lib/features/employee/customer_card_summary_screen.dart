import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/error_banner.dart';
import '../../core/widgets/payment_and_success.dart';
import '../../data/models/app_models.dart';
import 'product_selection_screen.dart';

/// Screen 4: Customer Card Summary
class CustomerCardSummaryScreen extends StatefulWidget {
  final CustomerCard card;

  const CustomerCardSummaryScreen({super.key, required this.card});

  @override
  State<CustomerCardSummaryScreen> createState() =>
      _CustomerCardSummaryScreenState();
}

class _CustomerCardSummaryScreenState extends State<CustomerCardSummaryScreen> {
  PaymentMethod _paymentMethod = PaymentMethod.upi;
  bool _submitting = false;

  Future<void> _recordTransaction() async {
    setState(() => _submitting = true);
    try {
      final deps = AppScope.of(context);
      final user = deps.authController.currentUser!;
      final txn = await deps.counterRepository.submitCard(
        cardId: widget.card.id,
        paymentMethod: _paymentMethod,
        employeeName: user.name,
        employeeCode: user.employeeCode,
      );
      if (!mounted) return;
      await showTransactionSuccessDialog(
        context: context,
        referenceLabel: 'Card ${txn.cardCode ?? widget.card.cardCode}',
        paymentMethod: _paymentMethod,
        totalAmount: txn.totalAmount,
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Card Summary', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(card.cardCode, style: AppTypography.mono),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => ProductSelectionScreen(card: card),
                ),
              );
            },
            icon: Icon(Icons.add, size: 18),
            label: Text('Add Items'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_outline, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Customer',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      Text(
                        card.customerName,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${card.courtNumber}${card.mobileNumber != null ? ' • ${card.mobileNumber}' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selected Items',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    StatusPill(
                      label: '${card.totalItems} items',
                      tone: StatusTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                for (final item in card.items) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.product.name} × ${item.quantity}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${AppTypography.formatRupees(item.product.price)} each',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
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
                      'Total',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      AppTypography.formatRupees(card.totalAmount),
                      style: AppTypography.tabular.copyWith(
                        fontSize: 22,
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
          Text(
            'Payment Method (for Submit)',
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
            onPressed: _submitting || card.items.isEmpty
                ? null
                : _recordTransaction,
            icon: Icon(Icons.check_circle_outline, size: 20),
            label: Text(
              'Record Transaction • ${AppTypography.formatRupees(card.totalAmount)}',
            ),
          ),
        ),
      ),
    );
  }
}
