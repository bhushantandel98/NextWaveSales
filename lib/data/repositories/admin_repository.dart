import 'package:flutter/foundation.dart';
import '../models/app_models.dart';

/// Contract for Admin operations.
/// Replace [MockAdminRepository] with an API-backed implementation when backend is ready.
abstract class AdminRepository extends ChangeNotifier {
  bool get isLoading => false;
  String? get errorMessage => null;
  Future<void> refreshAll() async {}

  List<TransactionRecord> get transactions;
  List<Product> get products;
  List<EmployeeProfile> get employees;
  List<ApprovalRequest> get approvals;
  List<DayClosingRecord> get dayClosings;
  List<SlotBooking> get slotBookings;
  List<PlayerProfile> get players => const [];
  FacilitySettings get settings;

  Future<void> addPlayer(String name) async {}
  Future<void> removePlayer(String playerId) async {}

  Future<void> updateSlotPaymentStatus({
    required String slotId,
    required PaymentStatus status,
  });

  Future<void> addStock({
    required String productId,
    required int quantity,
    String? notes,
  });

  Future<void> adjustStock({
    required String productId,
    required int delta,
    required String reason,
  });

  Future<void> toggleProductAvailability(String productId);

  Future<void> addOrUpdateProduct({
    String? id,
    required String name,
    required ProductCategory category,
    ProductSaleType saleType = ProductSaleType.sell,
    required int price,
    required int stockQty,
  });

  Future<void> deleteProduct(String productId) async {}

  Future<void> toggleEmployeeActive(String employeeId);

  Future<void> addEmployee({
    required String name,
    required String code,
    required String shiftLabel,
  });

  Future<void> resolveApproval({
    required String approvalId,
    required bool approved,
  });

  Future<void> updateDayClosingStatus({
    required String closingId,
    required DayClosingStatus status,
  });

  Future<void> updateSettings(FacilitySettings updated);
}
