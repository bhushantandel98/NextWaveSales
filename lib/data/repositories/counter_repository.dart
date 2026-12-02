import 'package:flutter/foundation.dart';
import '../models/app_models.dart';

/// Contract for Employee / Counter POS operations.
/// Replace [MockCounterRepository] with an API-backed implementation when backend is ready.
abstract class CounterRepository extends ChangeNotifier {
  bool get isLoading => false;
  String? get errorMessage => null;
  Future<void> refreshAll() async {}

  List<Product> get products;
  List<CustomerCard> get savedCards;
  List<TransactionRecord> get submittedTransactions;
  List<SlotBooking> get slotBookings;
  List<PlayerProfile> get players => const [];
  EmployeeDaySummary getDaySummary(String employeeName);

  Future<SlotBooking> bookSlot({
    required DateTime date,
    required String startTimeLabel,
    required String endTimeLabel,
    required String courtNumber,
    required String customerName,
    required String employeeName,
  });

  Future<CustomerCard> createCard({
    required String customerName,
    required String courtNumber,
    String? mobileNumber,
    required List<CartItem> items,
    required String employeeName,
  });

  Future<CustomerCard> updateCardItems({
    required String cardId,
    required List<CartItem> items,
  });

  Future<TransactionRecord> submitCard({
    required String cardId,
    required PaymentMethod paymentMethod,
    required String employeeName,
    required String employeeCode,
  });

  Future<TransactionRecord> submitQuickTransaction({
    required List<CartItem> items,
    required PaymentMethod paymentMethod,
    required String employeeName,
    required String employeeCode,
  });

  Future<void> closeEmployeeDay(String employeeName);
}
