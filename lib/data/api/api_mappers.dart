import 'package:flutter/material.dart';
import '../../data/models/app_models.dart';

class ApiMappers {
  ApiMappers._();

  static UserRole userRoleFromString(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'ADMIN' => UserRole.admin,
      _ => UserRole.employee,
    };
  }

  static String userRoleToApi(UserRole role) => switch (role) {
        UserRole.admin => 'ADMIN',
        UserRole.employee => 'EMPLOYEE',
      };

  static AppUser userFromJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?) ?? 'User';
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (name.isNotEmpty ? name[0].toUpperCase() : 'U');

    return AppUser(
      id: (json['id'] ?? '').toString(),
      name: name,
      employeeCode: (json['employeeCode'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: userRoleFromString(json['role'] as String?),
      initials: initials,
    );
  }

  static ProductCategory categoryFromString(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'PARKING' => ProductCategory.parking,
      'BEVERAGES' => ProductCategory.beverages,
      'EQUIPMENT' => ProductCategory.equipment,
      _ => ProductCategory.others,
    };
  }

  static String categoryToApi(ProductCategory category) => switch (category) {
        ProductCategory.parking => 'PARKING',
        ProductCategory.beverages => 'BEVERAGES',
        ProductCategory.equipment => 'EQUIPMENT',
        ProductCategory.others => 'OTHERS',
      };

  static ProductSaleType saleTypeFromString(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'RENT' => ProductSaleType.rent,
      _ => ProductSaleType.sell,
    };
  }

  static String saleTypeToApi(ProductSaleType saleType) => switch (saleType) {
        ProductSaleType.rent => 'RENT',
        ProductSaleType.sell => 'SELL',
      };

  static IconData iconFromKey(String? key) {
    return switch (key) {
      'two_wheeler' => Icons.two_wheeler,
      'directions_car' => Icons.directions_car,
      'water_drop' => Icons.water_drop_outlined,
      'local_drink' => Icons.local_drink_outlined,
      'bolt' => Icons.bolt,
      'sports_bar' => Icons.sports_bar_outlined,
      'sports_tennis' => Icons.sports_tennis,
      'sports_baseball' => Icons.sports_baseball_outlined,
      'dry_cleaning' => Icons.dry_cleaning_outlined,
      'lock' => Icons.lock_outline,
      _ => Icons.inventory_2_outlined,
    };
  }

  static Product productFromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] as String?) ?? '',
      category: categoryFromString(json['category'] as String?),
      saleType: saleTypeFromString(json['saleType'] as String?),
      price: (json['price'] as num?)?.toInt() ?? 0,
      stockQty: (json['stockQty'] as num?)?.toInt() ?? 0,
      isAvailable: (json['available'] as bool?) ??
          (json['isAvailable'] as bool?) ??
          true,
      icon: iconFromKey(json['iconKey'] as String?),
    );
  }

  static PaymentMethod paymentMethodFromString(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'CASH' => PaymentMethod.cash,
      _ => PaymentMethod.upi,
    };
  }

  static String paymentMethodToApi(PaymentMethod method) => switch (method) {
        PaymentMethod.cash => 'CASH',
        PaymentMethod.upi => 'UPI',
      };

  static PaymentStatus paymentStatusFromString(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'PAID' => PaymentStatus.paid,
      _ => PaymentStatus.pending,
    };
  }

  static String paymentStatusToApi(PaymentStatus status) => switch (status) {
        PaymentStatus.paid => 'PAID',
        PaymentStatus.pending => 'PENDING',
      };

  static TransactionType txnTypeFromString(String? raw) {
    return switch ((raw ?? '').toUpperCase()) {
      'CUSTOMER_CARD' => TransactionType.customerCard,
      'PARKING' => TransactionType.parking,
      _ => TransactionType.quickSale,
    };
  }

  static CartItem cartItemFromJson(Map<String, dynamic> json) {
    final productJson = json['product'] as Map<String, dynamic>? ?? const {};
    var product = productFromJson(productJson);
    final unitPrice = (json['unitPrice'] as num?)?.toInt();
    if (unitPrice != null && unitPrice > 0 && product.price == 0) {
      product = product.copyWith(price: unitPrice);
    }
    return CartItem(
      product: product,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  static CustomerCard customerCardFromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(cartItemFromJson)
        .toList();
    return CustomerCard(
      id: (json['id'] ?? '').toString(),
      cardCode: (json['cardCode'] as String?) ?? '',
      customerName: (json['customerName'] as String?) ?? '',
      courtNumber: (json['courtNumber'] as String?) ?? 'Court 1',
      mobileNumber: json['mobileNumber'] as String?,
      items: itemsList,
      status: ((json['status'] as String?) ?? '').toUpperCase() == 'SUBMITTED'
          ? CardStatus.submitted
          : CardStatus.saved,
      createdBy: (json['createdBy'] as String?) ?? '',
      createdAtLabel: _formatIsoTimestamp(json['createdAt'] as String?),
      updatedAtLabel: _formatIsoTimestamp(json['updatedAt'] as String?),
    );
  }

  static TransactionRecord transactionFromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(cartItemFromJson)
        .toList();
    return TransactionRecord(
      id: (json['id'] ?? '').toString(),
      txnCode: (json['txnCode'] as String?) ?? '',
      cardCode: json['cardCode'] as String?,
      customerName: (json['customerName'] as String?) ?? 'Walk-in Customer',
      mobileNumber: json['mobileNumber'] as String?,
      courtNumber: json['courtNumber'] as String?,
      type: txnTypeFromString(json['type'] as String?),
      items: itemsList,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      paymentMethod: paymentMethodFromString(json['paymentMethod'] as String?),
      paymentStatus: paymentStatusFromString(json['paymentStatus'] as String?),
      submittedBy: (json['submittedBy'] as String?) ?? '',
      employeeCode: (json['employeeCode'] as String?) ?? '',
      timestampLabel: _formatIsoTimestamp(json['createdAt'] as String?),
      createdAtLabel: _formatIsoTimestamp(json['createdAt'] as String?),
    );
  }

  static SlotBooking slotBookingFromJson(Map<String, dynamic> json) {
    final dateStr =
        (json['bookingDate'] as String?) ?? (json['date'] as String?);
    final parsedDate =
        dateStr != null ? (DateTime.tryParse(dateStr) ?? DateTime.now()) : DateTime.now();
    return SlotBooking(
      id: (json['id'] ?? '').toString(),
      slotCode: (json['slotCode'] as String?) ?? '',
      date: parsedDate,
      startTimeLabel: (json['startTimeLabel'] as String?) ?? '',
      endTimeLabel: (json['endTimeLabel'] as String?) ?? '',
      courtNumber: (json['courtNumber'] as String?) ?? 'Court 1',
      customerName: (json['customerName'] as String?) ?? '',
      bookedBy: (json['bookedBy'] as String?) ?? '',
      paymentStatus: paymentStatusFromString(json['paymentStatus'] as String?),
    );
  }

  static EmployeeProfile employeeFromJson(Map<String, dynamic> json) {
    return EmployeeProfile(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] as String?) ?? '',
      code: (json['employeeCode'] as String?) ?? '',
      shiftLabel: (json['shiftLabel'] as String?) ?? '',
      isActive: (json['active'] as bool?) ?? (json['isActive'] as bool?) ?? true,
      todayCollection: (json['todayCollection'] as num?)?.toInt() ?? 0,
      todayTransactions: (json['todayTransactions'] as num?)?.toInt() ?? 0,
    );
  }

  static PlayerProfile playerFromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] as String?) ?? '',
      mobileNumber: json['mobileNumber'] as String?,
      isActive: (json['active'] as bool?) ?? (json['isActive'] as bool?) ?? true,
    );
  }

  static ApprovalRequest approvalFromJson(Map<String, dynamic> json) {
    final statusStr = ((json['status'] as String?) ?? '').toUpperCase();
    final status = switch (statusStr) {
      'APPROVED' => ApprovalStatus.approved,
      'REJECTED' => ApprovalStatus.rejected,
      _ => ApprovalStatus.pending,
    };
    return ApprovalRequest(
      id: (json['id'] ?? '').toString(),
      txnCode: (json['txnCode'] as String?) ?? '',
      requestedBy: (json['requestedBy'] as String?) ?? '',
      requestType: (json['requestType'] as String?) ?? '',
      reason: (json['reason'] as String?) ?? '',
      originalAmount: (json['originalAmount'] as num?)?.toInt() ?? 0,
      requestedAmount: (json['requestedAmount'] as num?)?.toInt() ?? 0,
      requestedAt: _formatIsoTimestamp(json['requestedAt'] as String?),
      status: status,
    );
  }

  static DayClosingRecord dayClosingFromJson(Map<String, dynamic> json) {
    final statusStr = ((json['status'] as String?) ?? '').toUpperCase();
    final status = switch (statusStr) {
      'VERIFIED' || 'APPROVED' => DayClosingStatus.verified,
      'FLAGGED' => DayClosingStatus.flagged,
      _ => DayClosingStatus.pending,
    };
    return DayClosingRecord(
      id: (json['id'] ?? '').toString(),
      employeeName: (json['employeeName'] as String?) ?? '',
      employeeCode: (json['employeeCode'] as String?) ?? '',
      dateLabel: (json['dateLabel'] as String?) ?? '',
      expectedCash: (json['expectedCash'] as num?)?.toInt() ?? 0,
      declaredCash: (json['declaredCash'] as num?)?.toInt() ?? 0,
      upiTotal: (json['upiTotal'] as num?)?.toInt() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
      status: status,
    );
  }

  static String dayClosingStatusToApi(DayClosingStatus status) => switch (status) {
        DayClosingStatus.pending => 'PENDING',
        DayClosingStatus.verified => 'VERIFIED',
        DayClosingStatus.flagged => 'FLAGGED',
      };

  static FacilitySettings settingsFromJson(Map<String, dynamic> json) {
    return FacilitySettings(
      facilityName:
          (json['facilityName'] as String?) ?? 'SmashCourt Pickleball',
      courtCount: (json['courtCount'] as num?)?.toInt() ?? 4,
      upiId: (json['upiId'] as String?) ?? 'smashcourt@okaxis',
      lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt() ?? 10,
      allowQuickEntry: (json['allowQuickEntry'] as bool?) ?? true,
    );
  }

  static EmployeeDaySummary daySummaryFromJson(Map<String, dynamic> json) {
    return EmployeeDaySummary(
      dateLabel: 'Today',
      employeeName: (json['employeeName'] as String?) ?? '',
      totalSubmittedAmount:
          (json['totalSubmittedAmount'] as num?)?.toInt() ?? 0,
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      cashCollection: (json['cashCollection'] as num?)?.toInt() ?? 0,
      upiCollection: (json['upiCollection'] as num?)?.toInt() ?? 0,
      customerCardsCount: (json['customerCardsCount'] as num?)?.toInt() ?? 0,
      quickTransactionsCount:
          (json['quickTransactionsCount'] as num?)?.toInt() ?? 0,
      parkingEntriesCount: (json['parkingEntriesCount'] as num?)?.toInt() ?? 0,
    );
  }

  static String _formatIsoTimestamp(String? raw) {
    if (raw == null || raw.isEmpty) return 'Just now';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} $h12:$min $period';
  }
}
