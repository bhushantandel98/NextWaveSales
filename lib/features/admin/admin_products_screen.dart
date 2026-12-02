import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/error_banner.dart';
import '../../data/models/app_models.dart';

/// Admin Mobile 5: Products & Pricing
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  ProductCategory? _filter;

  void _openProductSheet(BuildContext context, {Product? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl =
        TextEditingController(text: existing != null ? '${existing.price}' : '');
    final stockCtrl = TextEditingController(
      text: existing != null ? '${existing.stockQty}' : '20',
    );
    var category = existing?.category ?? ProductCategory.beverages;
    var saleType = existing?.saleType ?? ProductSaleType.sell;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add Product' : 'Edit Product',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 8,
                  children: ProductCategory.values.map((c) {
                    return ChoiceChip(
                      label: Text(c.label),
                      selected: category == c,
                      onSelected: (_) => setSheetState(() => category = c),
                      selectedColor: Theme.of(context).colorScheme.primaryContainer,
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Type',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: ProductSaleType.values.map((t) {
                    return ChoiceChip(
                      label: Text(t.label),
                      selected: saleType == t,
                      onSelected: (_) => setSheetState(() => saleType = t),
                      selectedColor: Theme.of(context).colorScheme.primaryContainer,
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Selling Price (₹)'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stock Qty'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
                    final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;
                    if (name.isEmpty || price <= 0) return;
                    try {
                      await AppScope.of(context)
                          .adminRepository
                          .addOrUpdateProduct(
                            id: existing?.id,
                            name: name,
                            category: category,
                            saleType: saleType,
                            price: price,
                            stockQty: stock,
                          );
                      if (ctx.mounted) Navigator.pop(ctx);
                    } catch (e) {
                      if (context.mounted) showErrorSnackBar(context, e);
                    }
                  },
                  child: Text('Save Product'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteProduct(BuildContext context, Product p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "${p.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await AppScope.of(context).adminRepository.deleteProduct(p.id);
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final list = _filter == null
            ? repo.products
            : repo.products.where((p) => p.category == _filter).toList();

        return Scaffold(
              appBar: AppBar(
            title: Text('Products & Pricing', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: FilledButton.icon(
                  onPressed: () => _openProductSheet(context),
                  icon: Icon(Icons.add, size: 18),
                  label: Text('Add Product'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: AppColors.onPrimary,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('All'),
                        selected: _filter == null,
                        onSelected: (_) => setState(() => _filter = null),
                        selectedColor: Theme.of(context).colorScheme.primaryContainer,
                      ),
                    ),
                    ...ProductCategory.values.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c.label),
                          selected: _filter == c,
                          onSelected: (_) => setState(() => _filter = c),
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (list.isEmpty)
                const EmptyStateView(
                  icon: Icons.sell_outlined,
                  title: 'No products found',
                  subtitle: 'Tap "Add Product" above to create one.',
                )
              else
                for (final p in list) ...[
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
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${p.saleType.label} ${AppTypography.formatRupees(p.price)}${p.isRent ? ' • No Stock Deduction' : ' • Stock ${p.stockQty}'}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: p.isAvailable,
                        activeThumbColor: Theme.of(context).colorScheme.primary,
                        onChanged: (_) => repo.toggleProductAvailability(p.id),
                      ),
                      IconButton(
                        tooltip: 'Edit Price',
                        onPressed: () => _openProductSheet(context, existing: p),
                        icon: Icon(Icons.edit_outlined, size: 20),
                      ),
                      IconButton(
                        tooltip: 'Delete Product',
                        onPressed: () => _confirmDeleteProduct(context, p),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        );
      },
    );
  }
}
