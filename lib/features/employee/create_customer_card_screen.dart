import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/error_banner.dart';
import '../../core/widgets/quantity_stepper.dart';
import '../../data/models/app_models.dart';
import 'product_selection_screen.dart';

/// Screen 2: Create Customer Card
class CreateCustomerCardScreen extends StatefulWidget {
  const CreateCustomerCardScreen({super.key});

  @override
  State<CreateCustomerCardScreen> createState() =>
      _CreateCustomerCardScreenState();
}

class _CreateCustomerCardScreenState extends State<CreateCustomerCardScreen> {
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  String _selectedCourt = 'Court 1';
  final Map<String, int> _quantities = {};
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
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

  Future<void> _saveAndContinue(List<Product> products) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a customer name')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final deps = AppScope.of(context);
      final user = deps.authController.currentUser!;
      final items = _quantities.entries
          .map((e) => CartItem(
                product: products.firstWhere((p) => p.id == e.key),
                quantity: e.value,
              ))
          .toList();

      final created = await deps.counterRepository.createCard(
        customerName: name,
        courtNumber: _selectedCourt,
        mobileNumber: _mobileCtrl.text,
        items: items,
        employeeName: user.name,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProductSelectionScreen(card: created),
        ),
      );
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = AppScope.of(context).counterRepository.products;
    final totalItems = _quantities.values.fold(0, (s, q) => s + q);
    final totalAmount = _quantities.entries.fold<int>(0, (s, e) {
      final product = products.firstWhere((p) => p.id == e.key);
      return s + product.price * e.value;
    });

    final parking =
        products.where((p) => p.category == ProductCategory.parking).toList();
    final beverages =
        products.where((p) => p.category == ProductCategory.beverages).toList();
    final equipment =
        products.where((p) => p.category == ProductCategory.equipment).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Customer', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(
              'Create Customer Card',
              style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.lg),
            child: StatusPill(label: 'Draft', tone: StatusTone.warning),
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
                const Text(
                  'Customer Name',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Rahul or Court 2 Walk-in',
                    prefixIcon: Icon(Icons.person_outline, size: 20),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Court Number (Court 1 – 4)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['Court 1', 'Court 2', 'Court 3', 'Court 4']
                      .map((court) {
                    final selected = _selectedCourt == court;
                    return ChoiceChip(
                      label: Text(court),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedCourt = court),
                      selectedColor: AppColors.primaryContainer,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.onPrimaryContainer
                            : AppColors.onSurface,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Mobile Number (Optional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _mobileCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: '98765 43210',
                    prefixIcon: Icon(Icons.call_outlined, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionTitle(title: 'Parking'),
          ...parking.map((p) => _ProductRow(
                product: p,
                qty: _quantities[p.id] ?? 0,
                onIncrement: () => _updateQty(p.id, 1),
                onDecrement: () => _updateQty(p.id, -1),
              )),
          const SizedBox(height: AppSpacing.lg),
          _SectionTitle(title: 'Beverages'),
          ...beverages.map((p) => _ProductRow(
                product: p,
                qty: _quantities[p.id] ?? 0,
                onIncrement: () => _updateQty(p.id, 1),
                onDecrement: () => _updateQty(p.id, -1),
              )),
          const SizedBox(height: AppSpacing.lg),
          _SectionTitle(title: 'Sports Equipment'),
          ...equipment.map((p) => _ProductRow(
                product: p,
                qty: _quantities[p.id] ?? 0,
                onIncrement: () => _updateQty(p.id, 1),
                onDecrement: () => _updateQty(p.id, -1),
              )),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalItems items selected',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      AppTypography.formatRupees(totalAmount),
                      style: AppTypography.tabular.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _saving ? null : () => _saveAndContinue(products),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Save'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  final Product product;
  final int qty;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _ProductRow({
    required this.product,
    required this.qty,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(product.icon, size: 20, color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    product.isOutOfStock
                        ? 'Out of Stock • ${AppTypography.formatRupees(product.price)}'
                        : '${AppTypography.formatRupees(product.price)} each',
                    style: TextStyle(
                      fontSize: 13,
                      color: product.isOutOfStock
                          ? AppColors.warning
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            QuantityStepper(
              quantity: qty,
              enabled: !product.isOutOfStock,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
          ],
        ),
      ),
    );
  }
}
