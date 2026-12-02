import 'package:flutter/material.dart';

enum UserRole {
  employee('Employee'),
  admin('Admin');

  final String label;
  const UserRole(this.label);
}

class AppUser {
  final String id;
  final String name;
  final String employeeCode;
  final String email;
  final UserRole role;
  final String initials;

  const AppUser({
    required this.id,
    required this.name,
    required this.employeeCode,
    required this.email,
    required this.role,
    required this.initials,
  });
}

enum ProductCategory {
  parking('Parking'),
  beverages('Beverages'),
  equipment('Sports Equipment'),
  others('Others');

  final String label;
  const ProductCategory(this.label);
}

enum ProductSaleType {
  sell('Sell'),
  rent('Rent');

  final String label;
  const ProductSaleType(this.label);
}

enum PaymentMethod {
  cash('Cash'),
  upi('UPI');

  final String label;
  const PaymentMethod(this.label);
}

enum CardStatus {
  saved('Saved'),
  submitted('Submitted');

  final String label;
  const CardStatus(this.label);
}

enum TransactionType {
  customerCard('Customer Card'),
  quickSale('Quick Sale'),
  parking('Parking');

  final String label;
  const TransactionType(this.label);
}

enum PaymentStatus {
  paid('Paid'),
  pending('Pending');

  final String label;
  const PaymentStatus(this.label);
}

enum ApprovalStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected');

  final String label;
  const ApprovalStatus(this.label);
}

enum DayClosingStatus {
  pending('Pending Verification'),
  verified('Verified'),
  flagged('Flagged');

  final String label;
  const DayClosingStatus(this.label);
}

class Product {
  final String id;
  final String name;
  final ProductCategory category;
  final ProductSaleType saleType;
  final int price;
  final int stockQty;
  final bool isAvailable;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    this.saleType = ProductSaleType.sell,
    required this.price,
    required this.stockQty,
    required this.isAvailable,
    required this.icon,
  });

  bool get isRent => saleType == ProductSaleType.rent;
  bool get isOutOfStock =>
      !isAvailable || (!isRent && stockQty <= 0);
  bool get isLowStock =>
      isAvailable && !isRent && stockQty > 0 && stockQty <= 10;

  Product copyWith({
    String? name,
    ProductCategory? category,
    ProductSaleType? saleType,
    int? price,
    int? stockQty,
    bool? isAvailable,
    IconData? icon,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      saleType: saleType ?? this.saleType,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      isAvailable: isAvailable ?? this.isAvailable,
      icon: icon ?? this.icon,
    );
  }
}

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  int get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

class CustomerCard {
  final String id;
  final String cardCode;
  final String customerName;
  final String courtNumber;
  final String? mobileNumber;
  final List<CartItem> items;
  final CardStatus status;
  final String createdBy;
  final String createdAtLabel;
  final String updatedAtLabel;
  final PaymentMethod? paymentMethod;

  const CustomerCard({
    required this.id,
    required this.cardCode,
    required this.customerName,
    required this.courtNumber,
    this.mobileNumber,
    required this.items,
    required this.status,
    required this.createdBy,
    required this.createdAtLabel,
    required this.updatedAtLabel,
    this.paymentMethod,
  });

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  int get totalAmount => items.fold(0, (sum, item) => sum + item.lineTotal);

  CustomerCard copyWith({
    String? customerName,
    String? courtNumber,
    String? mobileNumber,
    List<CartItem>? items,
    CardStatus? status,
    String? updatedAtLabel,
    PaymentMethod? paymentMethod,
  }) {
    return CustomerCard(
      id: id,
      cardCode: cardCode,
      customerName: customerName ?? this.customerName,
      courtNumber: courtNumber ?? this.courtNumber,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      items: items ?? this.items,
      status: status ?? this.status,
      createdBy: createdBy,
      createdAtLabel: createdAtLabel,
      updatedAtLabel: updatedAtLabel ?? this.updatedAtLabel,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class TransactionRecord {
  final String id;
  final String txnCode;
  final String? cardCode;
  final String customerName;
  final String? mobileNumber;
  final String? courtNumber;
  final TransactionType type;
  final List<CartItem> items;
  final int totalAmount;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String submittedBy;
  final String employeeCode;
  final String timestampLabel;
  final String createdAtLabel;

  const TransactionRecord({
    required this.id,
    required this.txnCode,
    this.cardCode,
    required this.customerName,
    this.mobileNumber,
    this.courtNumber,
    required this.type,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.submittedBy,
    required this.employeeCode,
    required this.timestampLabel,
    required this.createdAtLabel,
  });

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
}

class EmployeeDaySummary {
  final String dateLabel;
  final String employeeName;
  final int totalSubmittedAmount;
  final int totalTransactions;
  final int cashCollection;
  final int upiCollection;
  final int customerCardsCount;
  final int quickTransactionsCount;
  final int parkingEntriesCount;
  final bool isDayClosed;

  const EmployeeDaySummary({
    required this.dateLabel,
    required this.employeeName,
    required this.totalSubmittedAmount,
    required this.totalTransactions,
    required this.cashCollection,
    required this.upiCollection,
    required this.customerCardsCount,
    required this.quickTransactionsCount,
    required this.parkingEntriesCount,
    this.isDayClosed = false,
  });
}

class EmployeeProfile {
  final String id;
  final String name;
  final String code;
  final String shiftLabel;
  final bool isActive;
  final int todayCollection;
  final int todayTransactions;

  const EmployeeProfile({
    required this.id,
    required this.name,
    required this.code,
    required this.shiftLabel,
    required this.isActive,
    required this.todayCollection,
    required this.todayTransactions,
  });

  EmployeeProfile copyWith({bool? isActive}) => EmployeeProfile(
        id: id,
        name: name,
        code: code,
        shiftLabel: shiftLabel,
        isActive: isActive ?? this.isActive,
        todayCollection: todayCollection,
        todayTransactions: todayTransactions,
      );
}

class ApprovalRequest {
  final String id;
  final String txnCode;
  final String requestedBy;
  final String requestType;
  final String reason;
  final int originalAmount;
  final int requestedAmount;
  final String requestedAt;
  final ApprovalStatus status;

  const ApprovalRequest({
    required this.id,
    required this.txnCode,
    required this.requestedBy,
    required this.requestType,
    required this.reason,
    required this.originalAmount,
    required this.requestedAmount,
    required this.requestedAt,
    required this.status,
  });

  ApprovalRequest copyWith({ApprovalStatus? status}) => ApprovalRequest(
        id: id,
        txnCode: txnCode,
        requestedBy: requestedBy,
        requestType: requestType,
        reason: reason,
        originalAmount: originalAmount,
        requestedAmount: requestedAmount,
        requestedAt: requestedAt,
        status: status ?? this.status,
      );
}

class DayClosingRecord {
  final String id;
  final String employeeName;
  final String employeeCode;
  final String dateLabel;
  final int expectedCash;
  final int declaredCash;
  final int upiTotal;
  final int totalAmount;
  final int transactionCount;
  final DayClosingStatus status;

  const DayClosingRecord({
    required this.id,
    required this.employeeName,
    required this.employeeCode,
    required this.dateLabel,
    required this.expectedCash,
    required this.declaredCash,
    required this.upiTotal,
    required this.totalAmount,
    required this.transactionCount,
    required this.status,
  });

  int get discrepancy => declaredCash - expectedCash;

  DayClosingRecord copyWith({DayClosingStatus? status}) => DayClosingRecord(
        id: id,
        employeeName: employeeName,
        employeeCode: employeeCode,
        dateLabel: dateLabel,
        expectedCash: expectedCash,
        declaredCash: declaredCash,
        upiTotal: upiTotal,
        totalAmount: totalAmount,
        transactionCount: transactionCount,
        status: status ?? this.status,
      );
}

class FacilitySettings {
  final String facilityName;
  final int courtCount;
  final String upiId;
  final int lowStockThreshold;
  final bool allowQuickEntry;

  const FacilitySettings({
    required this.facilityName,
    required this.courtCount,
    required this.upiId,
    required this.lowStockThreshold,
    required this.allowQuickEntry,
  });

  FacilitySettings copyWith({
    String? facilityName,
    int? courtCount,
    String? upiId,
    int? lowStockThreshold,
    bool? allowQuickEntry,
  }) {
    return FacilitySettings(
      facilityName: facilityName ?? this.facilityName,
      courtCount: courtCount ?? this.courtCount,
      upiId: upiId ?? this.upiId,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      allowQuickEntry: allowQuickEntry ?? this.allowQuickEntry,
    );
  }
}

class SlotBooking {
  final String id;
  final String slotCode;
  final DateTime date;
  final String startTimeLabel;
  final String endTimeLabel;
  final String courtNumber;
  final String customerName;
  final String bookedBy;
  final PaymentStatus paymentStatus;

  const SlotBooking({
    required this.id,
    required this.slotCode,
    required this.date,
    required this.startTimeLabel,
    required this.endTimeLabel,
    required this.courtNumber,
    required this.customerName,
    required this.bookedBy,
    this.paymentStatus = PaymentStatus.pending,
  });

  SlotBooking copyWith({PaymentStatus? paymentStatus}) => SlotBooking(
        id: id,
        slotCode: slotCode,
        date: date,
        startTimeLabel: startTimeLabel,
        endTimeLabel: endTimeLabel,
        courtNumber: courtNumber,
        customerName: customerName,
        bookedBy: bookedBy,
        paymentStatus: paymentStatus ?? this.paymentStatus,
      );
}

class PlayerProfile {
  final String id;
  final String name;
  final String? mobileNumber;
  final bool isActive;

  const PlayerProfile({
    required this.id,
    required this.name,
    this.mobileNumber,
    this.isActive = true,
  });
}
