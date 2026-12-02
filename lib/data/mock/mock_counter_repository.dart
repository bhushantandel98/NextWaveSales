import '../models/app_models.dart';
import '../repositories/counter_repository.dart';
import 'mock_seed_data.dart';

class MockCounterRepository extends CounterRepository {
  final List<Product> _products = MockSeedData.initialProducts();
  late final List<CustomerCard> _savedCards =
      MockSeedData.initialSavedCards(_products);
  late final List<TransactionRecord> _transactions =
      MockSeedData.initialTransactions(_products);
  final List<SlotBooking> _slotBookings = [];

  int _cardCounter = 1043;
  int _txnCounter = 1042;
  int _slotCounter = 307;
  bool _dayClosed = false;

  @override
  List<Product> get products => List.unmodifiable(_products);

  @override
  List<CustomerCard> get savedCards => List.unmodifiable(_savedCards);

  @override
  List<TransactionRecord> get submittedTransactions =>
      List.unmodifiable(_transactions);

  @override
  List<SlotBooking> get slotBookings => List.unmodifiable(_slotBookings);

  @override
  EmployeeDaySummary getDaySummary(String employeeName) {
    final mine =
        _transactions.where((t) => t.submittedBy == employeeName).toList();
    final cash = mine
        .where((t) => t.paymentMethod == PaymentMethod.cash)
        .fold(0, (s, t) => s + t.totalAmount);
    final upi = mine
        .where((t) => t.paymentMethod == PaymentMethod.upi)
        .fold(0, (s, t) => s + t.totalAmount);
    final cardsCount =
        mine.where((t) => t.type == TransactionType.customerCard).length;
    final quickCount =
        mine.where((t) => t.type == TransactionType.quickSale).length;
    final parkingCount = mine.fold<int>(
      0,
      (s, t) =>
          s +
          t.items
              .where((i) => i.product.category == ProductCategory.parking)
              .fold(0, (ps, i) => ps + i.quantity),
    );

    return EmployeeDaySummary(
      dateLabel: '01 Dec 2026',
      employeeName: employeeName,
      totalSubmittedAmount: cash + upi,
      totalTransactions: mine.length,
      cashCollection: cash,
      upiCollection: upi,
      customerCardsCount: cardsCount,
      quickTransactionsCount: quickCount,
      parkingEntriesCount: parkingCount,
      isDayClosed: _dayClosed,
    );
  }

  @override
  Future<CustomerCard> createCard({
    required String customerName,
    required String courtNumber,
    String? mobileNumber,
    required List<CartItem> items,
    required String employeeName,
  }) async {
    final code = '#FC-${_cardCounter++}';
    final card = CustomerCard(
      id: 'card_${DateTime.now().millisecondsSinceEpoch}',
      cardCode: code,
      customerName: customerName.trim(),
      courtNumber: courtNumber,
      mobileNumber:
          mobileNumber?.trim().isEmpty == true ? null : mobileNumber?.trim(),
      items: List.unmodifiable(items),
      status: CardStatus.saved,
      createdBy: employeeName,
      createdAtLabel: 'Just now',
      updatedAtLabel: 'Just now',
    );
    _savedCards.insert(0, card);
    notifyListeners();
    return card;
  }

  @override
  Future<CustomerCard> updateCardItems({
    required String cardId,
    required List<CartItem> items,
  }) async {
    final idx = _savedCards.indexWhere((c) => c.id == cardId);
    if (idx == -1) {
      throw StateError('Card not found: $cardId');
    }
    final updated = _savedCards[idx].copyWith(
      items: List.unmodifiable(items),
      updatedAtLabel: 'Just now',
    );
    _savedCards[idx] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<TransactionRecord> submitCard({
    required String cardId,
    required PaymentMethod paymentMethod,
    required String employeeName,
    required String employeeCode,
  }) async {
    final idx = _savedCards.indexWhere((c) => c.id == cardId);
    if (idx == -1) {
      throw StateError('Card not found: $cardId');
    }
    final card = _savedCards.removeAt(idx);
    final txn = TransactionRecord(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      txnCode: '#TXN-${_txnCounter++}',
      cardCode: card.cardCode,
      customerName: card.customerName,
      mobileNumber: card.mobileNumber,
      courtNumber: card.courtNumber,
      type: TransactionType.customerCard,
      items: card.items,
      totalAmount: card.totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus: PaymentStatus.paid,
      submittedBy: employeeName,
      employeeCode: employeeCode,
      timestampLabel: '01 Dec 2026, Just now',
      createdAtLabel: card.createdAtLabel,
    );
    _transactions.insert(0, txn);
    notifyListeners();
    return txn;
  }

  @override
  Future<TransactionRecord> submitQuickTransaction({
    required List<CartItem> items,
    required PaymentMethod paymentMethod,
    required String employeeName,
    required String employeeCode,
  }) async {
    final total = items.fold(0, (s, i) => s + i.lineTotal);
    final txn = TransactionRecord(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      txnCode: '#QT-${_txnCounter++}',
      customerName: 'Walk-in Customer',
      type: TransactionType.quickSale,
      items: List.unmodifiable(items),
      totalAmount: total,
      paymentMethod: paymentMethod,
      paymentStatus: PaymentStatus.paid,
      submittedBy: employeeName,
      employeeCode: employeeCode,
      timestampLabel: '01 Dec 2026, Just now',
      createdAtLabel: 'Just now',
    );
    _transactions.insert(0, txn);
    notifyListeners();
    return txn;
  }

  @override
  Future<void> closeEmployeeDay(String employeeName) async {
    _dayClosed = true;
    notifyListeners();
  }

  @override
  Future<SlotBooking> bookSlot({
    required DateTime date,
    required String startTimeLabel,
    required String endTimeLabel,
    required String courtNumber,
    required String customerName,
    required String employeeName,
  }) async {
    final booking = SlotBooking(
      id: 'slot_${DateTime.now().millisecondsSinceEpoch}',
      slotCode: '#SLT-${_slotCounter++}',
      date: date,
      startTimeLabel: startTimeLabel,
      endTimeLabel: endTimeLabel,
      courtNumber: courtNumber,
      customerName: customerName.trim(),
      bookedBy: employeeName,
      paymentStatus: PaymentStatus.pending,
    );
    _slotBookings.insert(0, booking);
    notifyListeners();
    return booking;
  }
}
