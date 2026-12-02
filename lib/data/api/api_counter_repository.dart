import '../../core/network/api_client.dart';
import '../models/app_models.dart';
import '../repositories/counter_repository.dart';
import 'api_mappers.dart';

class ApiCounterRepository extends CounterRepository {
  final ApiClient _client;

  List<Product> _products = [];
  List<CustomerCard> _savedCards = [];
  List<TransactionRecord> _transactions = [];
  List<SlotBooking> _slotBookings = [];
  List<PlayerProfile> _players = [];
  EmployeeDaySummary? _daySummary;
  bool _isLoading = false;
  String? _errorMessage;
  bool _dayClosed = false;

  ApiCounterRepository(this._client);

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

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
  List<PlayerProfile> get players => List.unmodifiable(_players);

  @override
  EmployeeDaySummary getDaySummary(String employeeName) {
    if (_daySummary != null) {
      return EmployeeDaySummary(
        dateLabel: _daySummary!.dateLabel,
        employeeName: _daySummary!.employeeName.isNotEmpty
            ? _daySummary!.employeeName
            : employeeName,
        totalSubmittedAmount: _daySummary!.totalSubmittedAmount,
        totalTransactions: _daySummary!.totalTransactions,
        cashCollection: _daySummary!.cashCollection,
        upiCollection: _daySummary!.upiCollection,
        customerCardsCount: _daySummary!.customerCardsCount,
        quickTransactionsCount: _daySummary!.quickTransactionsCount,
        parkingEntriesCount: _daySummary!.parkingEntriesCount,
        isDayClosed: _dayClosed,
      );
    }
    return EmployeeDaySummary(
      dateLabel: 'Today',
      employeeName: employeeName,
      totalSubmittedAmount: 0,
      totalTransactions: 0,
      cashCollection: 0,
      upiCollection: 0,
      customerCardsCount: 0,
      quickTransactionsCount: 0,
      parkingEntriesCount: 0,
      isDayClosed: _dayClosed,
    );
  }

  @override
  Future<void> refreshAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _client.get('/api/counter/products'),
        _client.get('/api/counter/cards'),
        _client.get('/api/counter/transactions'),
        _client.get('/api/counter/slot-bookings'),
        _client.get('/api/counter/day-summary'),
        _client.get('/api/counter/players'),
      ]);

      _products = (results[0] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.productFromJson)
          .toList();
      _savedCards = (results[1] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.customerCardFromJson)
          .toList();
      _transactions = (results[2] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.transactionFromJson)
          .toList();
      _slotBookings = (results[3] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.slotBookingFromJson)
          .toList();
      if (results[4] is Map<String, dynamic>) {
        _daySummary =
            ApiMappers.daySummaryFromJson(results[4] as Map<String, dynamic>);
      }
      _players = (results[5] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.playerFromJson)
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  Future<CustomerCard> createCard({
    required String customerName,
    required String courtNumber,
    String? mobileNumber,
    required List<CartItem> items,
    required String employeeName,
  }) async {
    final json = await _client.post(
      '/api/counter/cards',
      body: {
        'customerName': customerName.trim(),
        'courtNumber': courtNumber,
        if (mobileNumber != null && mobileNumber.trim().isNotEmpty)
          'mobileNumber': mobileNumber.trim(),
        'items': items
            .map((i) => {'productId': i.product.id, 'quantity': i.quantity})
            .toList(),
      },
    ) as Map<String, dynamic>;

    final created = ApiMappers.customerCardFromJson(json);
    _savedCards.insert(0, created);
    notifyListeners();
    return created;
  }

  @override
  Future<CustomerCard> updateCardItems({
    required String cardId,
    required List<CartItem> items,
  }) async {
    final json = await _client.put(
      '/api/counter/cards/$cardId/items',
      body: {
        'items': items
            .map((i) => {'productId': i.product.id, 'quantity': i.quantity})
            .toList(),
      },
    ) as Map<String, dynamic>;

    final updated = ApiMappers.customerCardFromJson(json);
    final idx = _savedCards.indexWhere((c) => c.id == cardId);
    if (idx != -1) {
      _savedCards[idx] = updated;
    }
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
    final json = await _client.post(
      '/api/counter/cards/$cardId/submit',
      body: {'paymentMethod': ApiMappers.paymentMethodToApi(paymentMethod)},
    ) as Map<String, dynamic>;

    final txn = ApiMappers.transactionFromJson(json);
    _savedCards.removeWhere((c) => c.id == cardId);
    _transactions.insert(0, txn);
    await _refreshSummaryAndProducts();
    return txn;
  }

  @override
  Future<TransactionRecord> submitQuickTransaction({
    required List<CartItem> items,
    required PaymentMethod paymentMethod,
    required String employeeName,
    required String employeeCode,
  }) async {
    final json = await _client.post(
      '/api/counter/quick-transactions',
      body: {
        'items': items
            .map((i) => {'productId': i.product.id, 'quantity': i.quantity})
            .toList(),
        'paymentMethod': ApiMappers.paymentMethodToApi(paymentMethod),
      },
    ) as Map<String, dynamic>;

    final txn = ApiMappers.transactionFromJson(json);
    _transactions.insert(0, txn);
    await _refreshSummaryAndProducts();
    return txn;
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
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final json = await _client.post(
      '/api/counter/slot-bookings',
      body: {
        'date': dateStr,
        'startTimeLabel': startTimeLabel,
        'endTimeLabel': endTimeLabel,
        'courtNumber': courtNumber,
        'customerName': customerName.trim(),
      },
    ) as Map<String, dynamic>;

    final booking = ApiMappers.slotBookingFromJson(json);
    _slotBookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  @override
  Future<void> closeEmployeeDay(String employeeName) async {
    final declaredCash = _daySummary?.cashCollection ?? 0;
    await _client.post(
      '/api/counter/day-summary/close',
      body: {'declaredCash': declaredCash},
    );
    _dayClosed = true;
    notifyListeners();
  }

  Future<void> _refreshSummaryAndProducts() async {
    try {
      final res = await Future.wait([
        _client.get('/api/counter/products'),
        _client.get('/api/counter/day-summary'),
      ]);
      _products = (res[0] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.productFromJson)
          .toList();
      if (res[1] is Map<String, dynamic>) {
        _daySummary =
            ApiMappers.daySummaryFromJson(res[1] as Map<String, dynamic>);
      }
    } catch (_) {
      // Keep local optimistic update if background refresh fails
    }
    notifyListeners();
  }
}
