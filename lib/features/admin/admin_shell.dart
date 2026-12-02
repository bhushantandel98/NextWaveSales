import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_side_drawer.dart';
import '../../data/models/app_models.dart';
import 'admin_home_screen.dart';
import 'admin_inventory_screen.dart';
import 'admin_more_screens.dart';
import 'admin_products_screen.dart';
import 'admin_slot_bookings_screen.dart';
import 'admin_transactions_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  // 0: Home, 1: Transactions, 2: Inventory, 3: Products
  // 4: Slot Bookings, 5: Employees, 6: Approvals, 7: Reports, 8: Day Closing, 9: Settings
  int _tabIndex = 0;

  void _openMoreSheet() {
    final deps = AppScope.of(context);
    final pendingApprovals = deps.adminRepository.approvals
        .where((a) => a.status == ApprovalStatus.pending)
        .length;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'More Admin Modules',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                _MoreTile(
                  icon: Icons.calendar_month_outlined,
                  title: context.tr('slotBookings'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _tabIndex = 4);
                  },
                ),
                _MoreTile(
                  icon: Icons.group_outlined,
                  title: context.tr('employees'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _tabIndex = 5);
                  },
                ),
                _MoreTile(
                  icon: Icons.fact_check_outlined,
                  title: context.tr('approvals'),
                  badgeCount: pendingApprovals,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _tabIndex = 6);
                  },
                ),
                _MoreTile(
                  icon: Icons.bar_chart,
                  title: context.tr('reports'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _tabIndex = 7);
                  },
                ),
                _MoreTile(
                  icon: Icons.summarize_outlined,
                  title: context.tr('dayClosing'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _tabIndex = 8);
                  },
                ),
                _MoreTile(
                  icon: Icons.settings_outlined,
                  title: context.tr('settings'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _tabIndex = 9);
                  },
                ),
                const Divider(),
                _MoreTile(
                  icon: Icons.logout,
                  title: 'Logout / Switch Role',
                  color: AppColors.error,
                  onTap: () {
                    Navigator.pop(ctx);
                    deps.authController.signOut();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AdminHomeScreen(
        onViewAllTransactions: () => setState(() => _tabIndex = 1),
        onOpenInventory: () => setState(() => _tabIndex = 2),
        onOpenApprovals: () => setState(() => _tabIndex = 6),
        onOpenDayClosing: () => setState(() => _tabIndex = 8),
      ),
      const AdminTransactionsScreen(),
      const AdminInventoryScreen(),
      const AdminProductsScreen(),
      const AdminSlotBookingsScreen(),
      const AdminEmployeesScreen(),
      const AdminApprovalsScreen(),
      const AdminReportsScreen(),
      const AdminDayClosingScreen(),
      const AdminSettingsScreen(),
    ];

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      endDrawer: const AppSideDrawer(),
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex >= 4 ? 4 : _tabIndex,
        backgroundColor: cs.surface,
        indicatorColor: cs.primaryContainer,
        onDestinationSelected: (idx) {
          if (idx == 4) {
            _openMoreSheet();
          } else {
            setState(() => _tabIndex = idx);
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: cs.primary),
            label: context.tr('home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: cs.primary),
            label: context.tr('transactions'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2, color: cs.primary),
            label: context.tr('inventory'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.sell_outlined),
            selectedIcon: Icon(Icons.sell, color: cs.primary),
            label: context.tr('products'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu),
            selectedIcon: Icon(Icons.menu, color: cs.primary),
            label: context.tr('more'),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final int badgeCount;
  final Color? color;
  final VoidCallback onTap;

  const _MoreTile({
    required this.icon,
    required this.title,
    this.badgeCount = 0,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.onSurface),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: color ?? AppColors.onSurface,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: AppColors.warningContainer,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onWarningContainer,
                ),
              ),
            ),
          Icon(Icons.chevron_right, color: color ?? AppColors.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}
