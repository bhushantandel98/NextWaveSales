import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/error_banner.dart';
import '../../core/widgets/quantity_stepper.dart';
import '../../data/models/app_models.dart';
import 'customer_card_summary_screen.dart';

/// Screen 3: Product Selection
class ProductSelectionScreen extends StatefulWidget {
  final CustomerCard card;

  const ProductSelectionScreen({super.key, required this.card});

  @override
  State<ProductSelectionScreen> createState() => _ProductSelectionScreenState();
}

class _ProductSelectionScreenState extends State<ProductSelectionScreen> {
  late final Map<String, int> _quantities;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _quantities = {
      for (final item in widget.card.items) item.product.id: item.quantity,
    };
  }

  void _updateQty(String productId, int delta) {
    setState(() {
      final next = (_quantities[productId] ?? 0) + delta;
      if (next <= 0) {
        _quantities.remove(productId);
      } else {
        _quantities[productId] = next;
      }
    });
  }

  List<CartItem> _buildItems(List<Product> products) {
    return _quantities.entries
        .map((e) => CartItem(
              product: products.firstWhere((p) => p.id == e.key),
              quantity: e.value,
            ))
        .toList();
  }

  Future<void> _saveDraft(List<Product> products) async {
    setState(() => _busy = true);
    try {
      await AppScope.of(context).counterRepository.updateCardItems(
            cardId: widget.card.id,
            items: _buildItems(products),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _goToSummary(List<Product> products) async {
    setState(() => _busy = true);
    try {
      final updated = await AppScope.of(context).counterRepository.updateCardItems(
            cardId: widget.card.id,
            items: _buildItems(products),
          );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CustomerCardSummaryScreen(card: updated),
        ),
      );
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = AppScope.of(context).counterRepository.products;
    final totalItems = _quantities.values.fold(0, (s, q) => s + q);
    final totalAmount = _quantities.entries.fold<int>(0, (s, e) {
      final p = products.firstWhere((p) => p.id == e.key);
      return s + p.price * e.value;
    });

    final bevAndParking = products
        .where((p) =>
            p.category == ProductCategory.beverages ||
            p.category == ProductCategory.parking)
        .toList();
    final equipment =
        products.where((p) => p.category == ProductCategory.equipment).toList();
    final others =
        products.where((p) => p.category == ProductCategory.others).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.card.customerName,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Text(
              '${widget.card.cardCode} • ${widget.card.mobileNumber ?? widget.card.courtNumber}',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: StatusPill(
              label: '$totalItems items',
              tone: StatusTone.success,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _buildGroup('Beverages & Parking', bevAndParking),
          const SizedBox(height: AppSpacing.lg),
          _buildGroup('Sports Equipment', equipment),
          const SizedBox(height: AppSpacing.lg),
          _buildGroup('Others (Admin Configured)', others),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$totalItems items selected',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    AppTypography.formatRupees(totalAmount),
                    style: AppTypography.tabular.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy ? null : () => _saveDraft(products),
                      child: Text('SAVE'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy || totalItems == 0
                          ? null
                          : () => _goToSummary(products),
                      child: Text('SUBMIT'),
                    ),
                  ),
                ],
              ),
            ],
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
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        p.isOutOfStock
                            ? 'Out of Stock'
                            : '${p.isRent ? 'Rent • ' : ''}${AppTypography.formatRupees(p.price)} each',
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
