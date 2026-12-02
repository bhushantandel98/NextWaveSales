import 'package:flutter/material.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/error_banner.dart';
import '../../data/models/app_models.dart';
import 'admin_players_screen.dart';

/// Admin Mobile 11: Slot Bookings
class AdminSlotBookingsScreen extends StatefulWidget {
  const AdminSlotBookingsScreen({super.key});

  @override
  State<AdminSlotBookingsScreen> createState() =>
      _AdminSlotBookingsScreenState();
}

class _AdminSlotBookingsScreenState extends State<AdminSlotBookingsScreen> {
  String _selectedCourt = 'All Courts';
  PaymentStatus? _selectedPaymentStatus;
  String _selectedEmployee = 'All Employees';
  String _bookingNameQuery = '';
  final _bookingNameCtrl = TextEditingController();

  @override
  void dispose() {
    _bookingNameCtrl.dispose();
    super.dispose();
  }

  String _formatShortDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${months[d.month - 1]}';
  }

  void _openFilterSheet(List<EmployeeProfile> employees) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => StatefulBuilder(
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
                        'Filter Slot Bookings',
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
                    'Booking Name',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _bookingNameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search by customer / booking name',
                      prefixIcon: Icon(Icons.search, size: 20),
                      suffixIcon: _bookingNameQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _bookingNameCtrl.clear();
                                setSheetState(() => _bookingNameQuery = '');
                                setState(() {});
                              },
                              icon: Icon(Icons.clear, size: 18),
                            )
                          : null,
                    ),
                    onChanged: (val) {
                      setSheetState(() => _bookingNameQuery = val.trim());
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Court No',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'All Courts',
                      'Court 1',
                      'Court 2',
                      'Court 3',
                      'Court 4',
                    ].map((c) {
                      return ChoiceChip(
                        label: Text(c),
                        selected: _selectedCourt == c,
                        onSelected: (_) {
                          setSheetState(() => _selectedCourt = c);
                          setState(() {});
                        },
                        selectedColor: Theme.of(context).colorScheme.primaryContainer,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Payment Status',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text('All'),
                        selected: _selectedPaymentStatus == null,
                        onSelected: (_) {
                          setSheetState(() => _selectedPaymentStatus = null);
                          setState(() {});
                        },
                        selectedColor: Theme.of(context).colorScheme.primaryContainer,
                      ),
                      ...PaymentStatus.values.map((s) {
                        return ChoiceChip(
                          label: Text(s.label),
                          selected: _selectedPaymentStatus == s,
                          onSelected: (_) {
                            setSheetState(() => _selectedPaymentStatus = s);
                            setState(() {});
                          },
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Booked By',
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
                      return ChoiceChip(
                        label: Text(name),
                        selected: _selectedEmployee == name,
                        onSelected: (_) {
                          setSheetState(() => _selectedEmployee = name);
                          setState(() {});
                        },
                        selectedColor: Theme.of(context).colorScheme.primaryContainer,
                      );
                    }).toList(),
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
      ),
    );
  }

  void _openUpdatePaymentSheet(SlotBooking booking) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update Payment Status',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${booking.slotCode} • ${booking.customerName}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        try {
                          await AppScope.of(context)
                              .adminRepository
                              .updateSlotPaymentStatus(
                                slotId: booking.id,
                                status: PaymentStatus.pending,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          if (mounted) showErrorSnackBar(context, e);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.warning,
                        side: BorderSide(color: AppColors.warning),
                      ),
                      child: Text('Pending'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        try {
                          await AppScope.of(context)
                              .adminRepository
                              .updateSlotPaymentStatus(
                                slotId: booking.id,
                                status: PaymentStatus.paid,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          if (mounted) showErrorSnackBar(context, e);
                        }
                      },
                      child: Text('Paid'),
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

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context).adminRepository;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final all = repo.slotBookings;
        final filtered = all.where((b) {
          if (_selectedCourt != 'All Courts' &&
              b.courtNumber != _selectedCourt) {
            return false;
          }
          if (_selectedPaymentStatus != null &&
              b.paymentStatus != _selectedPaymentStatus) {
            return false;
          }
          if (_selectedEmployee != 'All Employees' &&
              b.bookedBy != _selectedEmployee) {
            return false;
          }
          if (_bookingNameQuery.isNotEmpty &&
              !b.customerName
                  .toLowerCase()
                  .contains(_bookingNameQuery.toLowerCase())) {
            return false;
          }
          return true;
        }).toList();

        final totalCount = filtered.length;
        final pendingCount =
            filtered.where((b) => b.paymentStatus == PaymentStatus.pending).length;
        final paidCount =
            filtered.where((b) => b.paymentStatus == PaymentStatus.paid).length;

        return Scaffold(
              appBar: AppBar(
            title: Text(
              'Slot Bookings',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AdminPlayersScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.people_outline, size: 18),
                label: const Text('Players'),
              ),
              TextButton.icon(
                onPressed: () => _openFilterSheet(repo.employees),
                icon: Icon(Icons.tune, size: 18),
                label: Text('Filters'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SlotStat(
                      label: 'Total',
                      value: all.isEmpty ? '-' : '$totalCount',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _SlotStat(
                      label: 'Pending',
                      value: all.isEmpty ? '-' : '$pendingCount',
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _SlotStat(
                      label: 'Paid',
                      value: all.isEmpty ? '-' : '$paidCount',
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$_selectedCourt • ${_selectedPaymentStatus?.label ?? 'All Payment'} • $_selectedEmployee${_bookingNameQuery.isNotEmpty ? ' • "$_bookingNameQuery"' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (filtered.isEmpty)
                const EmptyStateView(
                  icon: Icons.calendar_month_outlined,
                  title: 'No slot bookings found',
                  subtitle: 'Court reservations will appear here.',
                )
              else
                for (final b in filtered) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${b.slotCode} • ${b.courtNumber}',
                            style: AppTypography.mono,
                          ),
                          StatusPill(
                            label: b.paymentStatus.label,
                            tone: b.paymentStatus == PaymentStatus.paid
                                ? StatusTone.success
                                : StatusTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b.customerName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatShortDate(b.date)} • ${b.startTimeLabel} – ${b.endTimeLabel}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Booked by ${b.bookedBy}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Payment Status',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _openUpdatePaymentSheet(b),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                            ),
                            child: Text('Update Payment'),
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

class _SlotStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _SlotStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.tabular.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color ?? Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
