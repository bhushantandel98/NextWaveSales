import 'dart:typed_data';
import '../../core/network/api_client.dart';
import '../models/app_models.dart';
import '../repositories/admin_repository.dart';
import 'api_mappers.dart';

class ApiAdminRepository extends AdminRepository {
  final ApiClient _client;

  List<TransactionRecord> _transactions = [];
  List<Product> _products = [];
  List<EmployeeProfile> _employees = [];
  List<ApprovalRequest> _approvals = [];
  List<DayClosingRecord> _dayClosings = [];
  List<SlotBooking> _slotBookings = [];
  List<PlayerProfile> _players = [];
  FacilitySettings _settings = const FacilitySettings(
    facilityName: 'SmashCourt Pickleball',
    courtCount: 4,
    upiId: 'smashcourt@okaxis',
    lowStockThreshold: 10,
    allowQuickEntry: true,
  );
  bool _isLoading = false;
  String? _errorMessage;

  ApiAdminRepository(this._client);

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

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
  List<PlayerProfile> get players => List.unmodifiable(_players);

  @override
  FacilitySettings get settings => _settings;

  @override
  Future<void> refreshAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _client.get('/api/admin/transactions'),
        _client.get('/api/admin/products'),
        _client.get('/api/admin/employees'),
        _client.get('/api/admin/approvals'),
        _client.get('/api/admin/day-closings'),
        _client.get('/api/admin/slot-bookings'),
        _client.get('/api/admin/settings'),
        _client.get('/api/admin/players'),
      ]);

      _transactions = (results[0] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.transactionFromJson)
          .toList();
      _products = (results[1] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.productFromJson)
          .toList();
      _employees = (results[2] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.employeeFromJson)
          .toList();
      _approvals = (results[3] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.approvalFromJson)
          .toList();
      _dayClosings = (results[4] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.dayClosingFromJson)
          .toList();
      _slotBookings = (results[5] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ApiMappers.slotBookingFromJson)
          .toList();
      if (results[6] is Map<String, dynamic>) {
        _settings =
            ApiMappers.settingsFromJson(results[6] as Map<String, dynamic>);
      }
      _players = (results[7] as List<dynamic>)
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
  Future<void> addStock({
    required String productId,
    required int quantity,
    String? notes,
  }) async {
    final json = await _client.post(
      '/api/admin/inventory/$productId/add-stock',
      body: {
        'quantity': quantity,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    ) as Map<String, dynamic>;
    _replaceProduct(ApiMappers.productFromJson(json));
  }

  @override
  Future<void> adjustStock({
    required String productId,
    required int delta,
    required String reason,
  }) async {
    final json = await _client.post(
      '/api/admin/inventory/$productId/adjust',
      body: {'delta': delta, 'reason': reason.trim()},
    ) as Map<String, dynamic>;
    _replaceProduct(ApiMappers.productFromJson(json));
  }

  @override
  Future<void> toggleProductAvailability(String productId) async {
    final json =
        await _client.patch('/api/admin/products/$productId/toggle')
            as Map<String, dynamic>;
    _replaceProduct(ApiMappers.productFromJson(json));
  }

  @override
  Future<void> addOrUpdateProduct({
    String? id,
    required String name,
    required ProductCategory category,
    ProductSaleType saleType = ProductSaleType.sell,
    required int price,
    required int stockQty,
  }) async {
    final body = {
      'name': name.trim(),
      'category': ApiMappers.categoryToApi(category),
      'saleType': ApiMappers.saleTypeToApi(saleType),
      'price': price,
      'stockQty': stockQty,
    };
    if (id != null) {
      final json = await _client.put('/api/admin/products/$id', body: body)
          as Map<String, dynamic>;
      _replaceProduct(ApiMappers.productFromJson(json));
    } else {
      final json = await _client.post('/api/admin/products', body: body)
          as Map<String, dynamic>;
      _products.insert(0, ApiMappers.productFromJson(json));
      notifyListeners();
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _client.delete('/api/admin/products/$productId');
    _products.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  @override
  Future<void> toggleEmployeeActive(String employeeId) async {
    final json =
        await _client.patch('/api/admin/employees/$employeeId/toggle')
            as Map<String, dynamic>;
    final updated = ApiMappers.employeeFromJson(json);
    final idx = _employees.indexWhere((e) => e.id == employeeId);
    if (idx != -1) {
      _employees[idx] = updated;
    }
    notifyListeners();
  }

  @override
  Future<void> addEmployee({
    required String name,
    required String code,
    required String shiftLabel,
  }) async {
    final cleanCode = code.trim();
    final emailSlug = cleanCode.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final json = await _client.post(
      '/api/admin/employees',
      body: {
        'name': name.trim(),
        'employeeCode': cleanCode,
        'email': '$emailSlug@smashcourt.in',
        'password': '1234',
        'shiftLabel': shiftLabel.trim(),
      },
    ) as Map<String, dynamic>;
    _employees.insert(0, ApiMappers.employeeFromJson(json));
    notifyListeners();
  }

  @override
  Future<void> resolveApproval({
    required String approvalId,
    required bool approved,
  }) async {
    final json = await _client.post(
      '/api/admin/approvals/$approvalId/resolve',
      body: {'approved': approved},
    ) as Map<String, dynamic>;
    final updated = ApiMappers.approvalFromJson(json);
    final idx = _approvals.indexWhere((a) => a.id == approvalId);
    if (idx != -1) {
      _approvals[idx] = updated;
    }
    notifyListeners();
  }

  @override
  Future<void> updateDayClosingStatus({
    required String closingId,
    required DayClosingStatus status,
  }) async {
    final json = await _client.patch(
      '/api/admin/day-closings/$closingId/status',
      body: {'status': ApiMappers.dayClosingStatusToApi(status)},
    ) as Map<String, dynamic>;
    final updated = ApiMappers.dayClosingFromJson(json);
    final idx = _dayClosings.indexWhere((d) => d.id == closingId);
    if (idx != -1) {
      _dayClosings[idx] = updated;
    }
    notifyListeners();
  }

  @override
  Future<void> updateSettings(FacilitySettings updated) async {
    final json = await _client.put(
      '/api/admin/settings',
      body: {
        'facilityName': updated.facilityName,
        'courtCount': updated.courtCount,
        'upiId': updated.upiId,
        'lowStockThreshold': updated.lowStockThreshold,
        'allowQuickEntry': updated.allowQuickEntry,
      },
    ) as Map<String, dynamic>;
    _settings = ApiMappers.settingsFromJson(json);
    notifyListeners();
  }

  @override
  Future<void> updateSlotPaymentStatus({
    required String slotId,
    required PaymentStatus status,
  }) async {
    final json = await _client.patch(
      '/api/admin/slot-bookings/$slotId/payment-status',
      body: {'status': ApiMappers.paymentStatusToApi(status)},
    ) as Map<String, dynamic>;
    final updated = ApiMappers.slotBookingFromJson(json);
    final idx = _slotBookings.indexWhere((s) => s.id == slotId);
    if (idx != -1) {
      _slotBookings[idx] = updated;
    }
    notifyListeners();
  }

  @override
  Future<void> addPlayer(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final json = await _client.post(
      '/api/admin/players',
      body: {'name': trimmed},
    ) as Map<String, dynamic>;
    _players.insert(0, ApiMappers.playerFromJson(json));
    _players.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    notifyListeners();
  }

  @override
  Future<void> removePlayer(String playerId) async {
    await _client.delete('/api/admin/players/$playerId');
    _players.removeWhere((p) => p.id == playerId);
    notifyListeners();
  }

  Future<Uint8List> exportSlotBookingsCsv() {
    return _client.getBytes('/api/admin/slot-bookings/export/csv');
  }

  Future<Uint8List> exportSlotBookingsPdf() {
    return _client.getBytes('/api/admin/slot-bookings/export/pdf');
  }

  void _replaceProduct(Product updated) {
    final idx = _products.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _products[idx] = updated;
    }
    notifyListeners();
  }
}
