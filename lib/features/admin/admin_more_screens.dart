import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/app_models.dart';

/// Admin Mobile 6: Employees
class AdminEmployeesScreen extends StatelessWidget {
  const AdminEmployeesScreen({super.key});

  void _openAddEmployeeSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: 'EMP-118');
    final shiftCtrl =
        TextEditingController(text: 'Morning Shift • 06:00 AM – 02:00 PM');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => Padding(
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
            const Text(
              'Add Employee',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: 'Employee Code'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: shiftCtrl,
              decoration: const InputDecoration(labelText: 'Shift'),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await AppScope.of(context).adminRepository.addEmployee(
                      name: nameCtrl.text.trim(),
                      code: codeCtrl.text.trim(),
                      shiftLabel: shiftCtrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create Employee & PIN'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final employees = repo.employees;
        final active = employees.where((e) => e.isActive).length;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Employees', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            actions: [
              TextButton.icon(
                onPressed: () => _openAddEmployeeSheet(context),
                icon: const Icon(Icons.person_add_outlined, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _EmpStat(label: 'Total', value: '${employees.length}'),
                    _EmpStat(label: 'Active', value: '$active'),
                    _EmpStat(
                      label: 'Inactive',
                      value: '${employees.length - active}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final emp in employees) ...[
                AppCard(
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
                                  emp.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${emp.code} • ${emp.shiftLabel}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: emp.isActive,
                            activeThumbColor: AppColors.primary,
                            onChanged: (_) => repo.toggleEmployeeActive(emp.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Txns: ${emp.todayTransactions}",
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            "Collection: ${AppTypography.formatRupees(emp.todayCollection)}",
                            style: AppTypography.tabular.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _EmpStat extends StatelessWidget {
  final String label;
  final String value;
  const _EmpStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.tabular.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Admin Mobile 7: Approvals
class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final list = repo.approvals;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Approvals', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final req = list[index];
              final tone = switch (req.status) {
                ApprovalStatus.pending => StatusTone.warning,
                ApprovalStatus.approved => StatusTone.success,
                ApprovalStatus.rejected => StatusTone.error,
              };
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(req.txnCode, style: AppTypography.mono),
                        StatusPill(label: req.status.label, tone: tone),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      req.requestType,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'By ${req.requestedBy} • ${req.requestedAt}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Original: ${AppTypography.formatRupees(req.originalAmount)} → Requested: ${AppTypography.formatRupees(req.requestedAmount)}',
                      style: AppTypography.tabular.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reason: ${req.reason}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    if (req.status == ApprovalStatus.pending) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => repo.resolveApproval(
                                approvalId: req.id,
                                approved: false,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(color: AppColors.error),
                                minimumSize: const Size(0, 40),
                              ),
                              child: const Text('Reject'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => repo.resolveApproval(
                                approvalId: req.id,
                                approved: true,
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                              ),
                              child: const Text('Approve'),
                            ),
                          ),
                        ],
                      ),
                    ],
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

/// Admin Mobile 8: Reports
class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final txns = repo.transactions;
        final total = txns.fold(0, (s, t) => s + t.totalAmount);
        final cash = txns
            .where((t) => t.paymentMethod == PaymentMethod.cash)
            .fold(0, (s, t) => s + t.totalAmount);
        final upi = txns
            .where((t) => t.paymentMethod == PaymentMethod.upi)
            .fold(0, (s, t) => s + t.totalAmount);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Reports', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                color: AppColors.primaryContainer.withValues(alpha: 0.55),
                borderColor: AppColors.primary.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Revenue (Today)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppTypography.formatRupees(total),
                      style: AppTypography.tabular.copyWith(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      '${txns.length} finalized transactions',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cash',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppTypography.formatRupees(cash),
                            style: AppTypography.tabular.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UPI',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppTypography.formatRupees(upi),
                            style: AppTypography.tabular.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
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

/// Admin Mobile 9: Day Closing
class AdminDayClosingScreen extends StatelessWidget {
  const AdminDayClosingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final closings = repo.dayClosings;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Day Closing', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: closings.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final dc = closings[index];
              final tone = switch (dc.status) {
                DayClosingStatus.verified => StatusTone.success,
                DayClosingStatus.pending => StatusTone.warning,
                DayClosingStatus.flagged => StatusTone.error,
              };

              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dc.employeeName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        StatusPill(label: dc.status.label, tone: tone),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dc.employeeCode} • ${dc.dateLabel} • ${dc.transactionCount} txns',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Expected Cash: ${AppTypography.formatRupees(dc.expectedCash)}'),
                        Text('Actual: ${AppTypography.formatRupees(dc.declaredCash)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('UPI: ${AppTypography.formatRupees(dc.upiTotal)}'),
                        Text(
                          'Diff: ${dc.discrepancy >= 0 ? '' : '-'}₹${dc.discrepancy.abs()}',
                          style: AppTypography.tabular.copyWith(
                            fontWeight: FontWeight.w700,
                            color: dc.discrepancy == 0
                                ? AppColors.primary
                                : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    if (dc.status != DayClosingStatus.verified) ...[
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => repo.updateDayClosingStatus(
                            closingId: dc.id,
                            status: DayClosingStatus.verified,
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 40),
                          ),
                          child: const Text('Mark Verified'),
                        ),
                      ),
                    ],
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

/// Admin Mobile 10: Settings
class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final repo = deps.adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final s = repo.settings;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Settings', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.facilityName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.courtCount} Courts • UPI: ${s.upiId}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Allow Quick Individual Entry',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Enable single-item direct submit at counter',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: s.allowQuickEntry,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => repo.updateSettings(
                        s.copyWith(allowQuickEntry: v),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Low Stock Alert Threshold',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      trailing: Text(
                        '${s.lowStockThreshold} units',
                        style: AppTypography.tabular.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  deps.authController.signOut();
                },
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: const Text(
                  'Logout / Switch Role',
                  style: TextStyle(color: AppColors.error),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
