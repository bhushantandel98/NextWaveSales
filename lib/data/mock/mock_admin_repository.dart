import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../repositories/admin_repository.dart';
import 'mock_seed_data.dart';

class MockAdminRepository extends AdminRepository {
  final List<Product> _products = MockSeedData.initialProducts();
  late final List<TransactionRecord> _transactions =
      MockSeedData.initialTransactions(_products);
  final List<EmployeeProfile> _employees = MockSeedData.initialEmployees();
  final List<ApprovalRequest> _approvals = MockSeedData.initialApprovals();
  final List<DayClosingRecord> _dayClosings =
      MockSeedData.initialDayClosings();
  final List<SlotBooking> _slotBookings = MockSeedData.initialSlotBookings();
  FacilitySettings _settings = MockSeedData.initialSettings;

  @override
  List<TransactionRecord> get transactions => List.unmodifiable(_transactions);

  @override
  List<Product> get products => List.unmodifiable(_products);

  @override
  List<EmployeeProfile> get employees => List.unmodifiable(_employees);

  @override
  List<ApprovalRequest> get approvals => List.unmodifiable(_approvals);

  @override
  List<DayClosingRecord> get dayClosings => List.unmodifiable(_dayClosings);

  @override
  List<SlotBooking> get slotBookings => List.unmodifiable(_slotBookings);

  @override
  FacilitySettings get settings => _settings;

  @override
  Future<void> addStock({
    required String productId,
    required int quantity,
    String? notes,
  }) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final p = _products[idx];
    _products[idx] = p.copyWith(
      stockQty: p.stockQty + quantity,
      isAvailable: true,
    );
    notifyListeners();
  }

  @override
  Future<void> adjustStock({
    required String productId,
    required int delta,
    required String reason,
  }) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final p = _products[idx];
    final nextQty = (p.stockQty + delta).clamp(0, 99999);
    _products[idx] = p.copyWith(
      stockQty: nextQty,
      isAvailable: nextQty > 0,
    );
    notifyListeners();
  }

  @override
  Future<void> toggleProductAvailability(String productId) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final p = _products[idx];
    _products[idx] = p.copyWith(isAvailable: !p.isAvailable);
    notifyListeners();
  }

  @override
  Future<void> addOrUpdateProduct({
    String? id,
    required String name,
    required ProductCategory category,
    required int price,
    required int stockQty,
  }) async {
    if (id != null) {
      final idx = _products.indexWhere((p) => p.id == id);
      if (idx != -1) {
        _products[idx] = _products[idx].copyWith(
          name: name,
          category: category,
          price: price,
          stockQty: stockQty,
          isAvailable: stockQty > 0,
        );
        notifyListeners();
        return;
      }
    }
    _products.insert(
      0,
      Product(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        category: category,
        price: price,
        stockQty: stockQty,
        isAvailable: stockQty > 0,
        icon: Icons.inventory_2_outlined,
      ),
    );
    notifyListeners();
  }

  @override
  Future<void> toggleEmployeeActive(String employeeId) async {
    final idx = _employees.indexWhere((e) => e.id == employeeId);
    if (idx == -1) return;
    _employees[idx] =
        _employees[idx].copyWith(isActive: !_employees[idx].isActive);
    notifyListeners();
  }

  @override
  Future<void> addEmployee({
    required String name,
    required String code,
    required String shiftLabel,
  }) async {
    _employees.insert(
      0,
      EmployeeProfile(
        id: 'emp_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        code: code,
        shiftLabel: shiftLabel,
        isActive: true,
        todayCollection: 0,
        todayTransactions: 0,
      ),
    );
    notifyListeners();
  }

  @override
  Future<void> resolveApproval({
    required String approvalId,
    required bool approved,
  }) async {
    final idx = _approvals.indexWhere((a) => a.id == approvalId);
    if (idx == -1) return;
    _approvals[idx] = _approvals[idx].copyWith(
      status: approved ? ApprovalStatus.approved : ApprovalStatus.rejected,
    );
    notifyListeners();
  }

  @override
  Future<void> updateDayClosingStatus({
    required String closingId,
    required DayClosingStatus status,
  }) async {
    final idx = _dayClosings.indexWhere((d) => d.id == closingId);
    if (idx == -1) return;
    _dayClosings[idx] = _dayClosings[idx].copyWith(status: status);
    notifyListeners();
  }

  @override
  Future<void> updateSettings(FacilitySettings updated) async {
    _settings = updated;
    notifyListeners();
  }

  @override
  Future<void> updateSlotPaymentStatus({
    required String slotId,
    required PaymentStatus status,
  }) async {
    final idx = _slotBookings.indexWhere((s) => s.id == slotId);
    if (idx == -1) return;
    _slotBookings[idx] = _slotBookings[idx].copyWith(paymentStatus: status);
    notifyListeners();
  }
}
