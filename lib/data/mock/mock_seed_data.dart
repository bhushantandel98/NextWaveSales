import 'package:flutter/material.dart';
import '../models/app_models.dart';

/// ALL STATIC / DUMMY DATA LIVES HERE.
/// Once the backend API arrives, replace the Mock*Repository classes in
/// `lib/core/di/app_dependencies.dart` with API implementations and delete `lib/data/mock/`.
class MockSeedData {
  MockSeedData._();

  static const AppUser demoEmployee = AppUser(
    id: 'emp_104',
    name: 'Arjun Mehta',
    employeeCode: 'EMP-104',
    email: 'arjun.mehta@smashcourt.in',
    role: UserRole.employee,
    initials: 'AM',
  );

  static const AppUser demoAdmin = AppUser(
    id: 'adm_001',
    name: 'Vikram Mehta',
    employeeCode: 'ADM-001',
    email: 'vikram.mehta@smashcourt.in',
    role: UserRole.admin,
    initials: 'VM',
  );

  static List<Product> initialProducts() => const [
        Product(
          id: 'p_2w_parking',
          name: 'Two Wheeler Parking',
          category: ProductCategory.parking,
          price: 20,
          stockQty: 999,
          isAvailable: true,
          icon: Icons.two_wheeler,
        ),
        Product(
          id: 'p_4w_parking',
          name: 'Four Wheeler Parking',
          category: ProductCategory.parking,
          price: 50,
          stockQty: 999,
          isAvailable: true,
          icon: Icons.directions_car,
        ),
        Product(
          id: 'p_water',
          name: 'Water Bottle 500 ml',
          category: ProductCategory.beverages,
          price: 20,
          stockQty: 8,
          isAvailable: true,
          icon: Icons.water_drop_outlined,
        ),
        Product(
          id: 'p_gatorade',
          name: 'Gatorade 500 ml',
          category: ProductCategory.beverages,
          price: 50,
          stockQty: 36,
          isAvailable: true,
          icon: Icons.local_drink_outlined,
        ),
        Product(
          id: 'p_energy',
          name: 'Energy Drink',
          category: ProductCategory.beverages,
          price: 60,
          stockQty: 4,
          isAvailable: true,
          icon: Icons.bolt,
        ),
        Product(
          id: 'p_electrolyte',
          name: 'Electrolyte Sachet',
          category: ProductCategory.beverages,
          price: 30,
          stockQty: 0,
          isAvailable: false,
          icon: Icons.sports_bar_outlined,
        ),
        Product(
          id: 'p_paddle',
          name: 'Paddle Rental',
          category: ProductCategory.equipment,
          price: 50,
          stockQty: 14,
          isAvailable: true,
          icon: Icons.sports_tennis,
        ),
        Product(
          id: 'p_ball',
          name: 'Pickleball Ball',
          category: ProductCategory.equipment,
          price: 80,
          stockQty: 22,
          isAvailable: true,
          icon: Icons.sports_baseball_outlined,
        ),
        Product(
          id: 'p_towel',
          name: 'Court Towel',
          category: ProductCategory.others,
          price: 30,
          stockQty: 18,
          isAvailable: true,
          icon: Icons.dry_cleaning_outlined,
        ),
        Product(
          id: 'p_locker',
          name: 'Locker Rental',
          category: ProductCategory.others,
          price: 40,
          stockQty: 12,
          isAvailable: true,
          icon: Icons.lock_outline,
        ),
      ];

  static List<CustomerCard> initialSavedCards(List<Product> products) {
    Product byId(String id) => products.firstWhere((p) => p.id == id);
    return [
      CustomerCard(
        id: 'card_1042',
        cardCode: '#FC-1042',
        customerName: 'Rahul',
        courtNumber: 'Court 2',
        mobileNumber: '98765 43210',
        items: [
          CartItem(product: byId('p_water'), quantity: 2),
          CartItem(product: byId('p_energy'), quantity: 1),
          CartItem(product: byId('p_2w_parking'), quantity: 1),
          CartItem(product: byId('p_paddle'), quantity: 1),
        ],
        status: CardStatus.saved,
        createdBy: 'Arjun Mehta',
        createdAtLabel: '09:15 AM',
        updatedAtLabel: '09:40 AM',
      ),
      CustomerCard(
        id: 'card_1040',
        cardCode: '#FC-1040',
        customerName: 'Priya Nair',
        courtNumber: 'Court 1',
        mobileNumber: '98112 33445',
        items: [
          CartItem(product: byId('p_gatorade'), quantity: 2),
          CartItem(product: byId('p_towel'), quantity: 1),
        ],
        status: CardStatus.saved,
        createdBy: 'Arjun Mehta',
        createdAtLabel: '08:55 AM',
        updatedAtLabel: '09:15 AM',
      ),
      CustomerCard(
        id: 'card_1039',
        cardCode: '#FC-1039',
        customerName: 'Court 2 Walk-in',
        courtNumber: 'Court 2',
        items: [
          CartItem(product: byId('p_2w_parking'), quantity: 1),
          CartItem(product: byId('p_paddle'), quantity: 1),
        ],
        status: CardStatus.saved,
        createdBy: 'Arjun Mehta',
        createdAtLabel: '08:40 AM',
        updatedAtLabel: '08:52 AM',
      ),
    ];
  }

  static List<TransactionRecord> initialTransactions(List<Product> products) {
    Product byId(String id) => products.firstWhere((p) => p.id == id);
    return [
      TransactionRecord(
        id: 'txn_1041',
        txnCode: '#TXN-1041',
        cardCode: '#FC-1041',
        customerName: 'Vikram Rao',
        mobileNumber: '98201 44512',
        courtNumber: 'Court 3',
        type: TransactionType.customerCard,
        items: [
          CartItem(product: byId('p_4w_parking'), quantity: 1),
          CartItem(product: byId('p_gatorade'), quantity: 2),
          CartItem(product: byId('p_ball'), quantity: 1),
          CartItem(product: byId('p_water'), quantity: 1),
        ],
        totalAmount: 250,
        paymentMethod: PaymentMethod.upi,
        paymentStatus: PaymentStatus.paid,
        submittedBy: 'Arjun Mehta',
        employeeCode: 'EMP-104',
        timestampLabel: '01 Dec 2026, 09:32 AM',
        createdAtLabel: '09:10 AM',
      ),
      TransactionRecord(
        id: 'txn_1038',
        txnCode: '#TXN-1038',
        cardCode: '#FC-1038',
        customerName: 'Ananya Iyer',
        mobileNumber: '99001 77889',
        courtNumber: 'Court 1',
        type: TransactionType.customerCard,
        items: [
          CartItem(product: byId('p_paddle'), quantity: 1),
          CartItem(product: byId('p_energy'), quantity: 1),
        ],
        totalAmount: 110,
        paymentMethod: PaymentMethod.cash,
        paymentStatus: PaymentStatus.paid,
        submittedBy: 'Arjun Mehta',
        employeeCode: 'EMP-104',
        timestampLabel: '01 Dec 2026, 09:05 AM',
        createdAtLabel: '08:45 AM',
      ),
      TransactionRecord(
        id: 'txn_1037',
        txnCode: '#TXN-1037',
        cardCode: '#FC-1037',
        customerName: 'Walk-in Customer',
        type: TransactionType.quickSale,
        items: [
          CartItem(product: byId('p_ball'), quantity: 1),
        ],
        totalAmount: 80,
        paymentMethod: PaymentMethod.upi,
        paymentStatus: PaymentStatus.paid,
        submittedBy: 'Arjun Mehta',
        employeeCode: 'EMP-104',
        timestampLabel: '01 Dec 2026, 08:40 AM',
        createdAtLabel: '08:40 AM',
      ),
      TransactionRecord(
        id: 'txn_1036',
        txnCode: '#TXN-1036',
        customerName: 'Karan Patel',
        type: TransactionType.parking,
        items: [
          CartItem(product: byId('p_4w_parking'), quantity: 1),
        ],
        totalAmount: 50,
        paymentMethod: PaymentMethod.upi,
        paymentStatus: PaymentStatus.paid,
        submittedBy: 'Priya Nair',
        employeeCode: 'EMP-107',
        timestampLabel: '01 Dec 2026, 08:25 AM',
        createdAtLabel: '08:25 AM',
      ),
    ];
  }

  static List<EmployeeProfile> initialEmployees() => const [
        EmployeeProfile(
          id: 'emp_104',
          name: 'Arjun Mehta',
          code: 'EMP-104',
          shiftLabel: 'Morning Shift • 06:00 AM – 02:00 PM',
          isActive: true,
          todayCollection: 5480,
          todayTransactions: 16,
        ),
        EmployeeProfile(
          id: 'emp_107',
          name: 'Priya Nair',
          code: 'EMP-107',
          shiftLabel: 'Morning Shift • 06:00 AM – 02:00 PM',
          isActive: true,
          todayCollection: 4320,
          todayTransactions: 12,
        ),
        EmployeeProfile(
          id: 'emp_112',
          name: 'Rohan Verma',
          code: 'EMP-112',
          shiftLabel: 'Evening Shift • 02:00 PM – 10:00 PM',
          isActive: true,
          todayCollection: 3090,
          todayTransactions: 9,
        ),
        EmployeeProfile(
          id: 'emp_115',
          name: 'Sneha Kulkarni',
          code: 'EMP-115',
          shiftLabel: 'Evening Shift • 02:00 PM – 10:00 PM',
          isActive: false,
          todayCollection: 0,
          todayTransactions: 0,
        ),
      ];

  static List<ApprovalRequest> initialApprovals() => const [
        ApprovalRequest(
          id: 'req_204',
          txnCode: '#TXN-1036',
          requestedBy: 'Arjun Mehta',
          requestType: 'Refund / Item Return',
          reason: 'Customer returned unopened Gatorade',
          originalAmount: 120,
          requestedAmount: 80,
          requestedAt: '01 Dec, 09:40 AM',
          status: ApprovalStatus.pending,
        ),
        ApprovalRequest(
          id: 'req_203',
          txnCode: '#TXN-1029',
          requestedBy: 'Priya Nair',
          requestType: 'Payment Mode Change',
          reason: 'Payment mode selected incorrectly (Cash → UPI)',
          originalAmount: 50,
          requestedAmount: 50,
          requestedAt: '01 Dec, 08:50 AM',
          status: ApprovalStatus.pending,
        ),
      ];

  static List<DayClosingRecord> initialDayClosings() => const [
        DayClosingRecord(
          id: 'dc_1',
          employeeName: 'Rohan Verma',
          employeeCode: 'EMP-112',
          dateLabel: '01 Dec 2026',
          expectedCash: 1400,
          declaredCash: 1350,
          upiTotal: 1740,
          totalAmount: 3090,
          transactionCount: 9,
          status: DayClosingStatus.flagged,
        ),
        DayClosingRecord(
          id: 'dc_2',
          employeeName: 'Arjun Mehta',
          employeeCode: 'EMP-104',
          dateLabel: '01 Dec 2026',
          expectedCash: 2120,
          declaredCash: 2120,
          upiTotal: 3360,
          totalAmount: 5480,
          transactionCount: 16,
          status: DayClosingStatus.verified,
        ),
        DayClosingRecord(
          id: 'dc_3',
          employeeName: 'Priya Nair',
          employeeCode: 'EMP-107',
          dateLabel: '01 Dec 2026',
          expectedCash: 1600,
          declaredCash: 1600,
          upiTotal: 2720,
          totalAmount: 4320,
          transactionCount: 12,
          status: DayClosingStatus.pending,
        ),
      ];

  static const FacilitySettings initialSettings = FacilitySettings(
    facilityName: 'SmashCourt Pickleball',
    courtCount: 4,
    upiId: 'smashcourt@okaxis',
    lowStockThreshold: 10,
    allowQuickEntry: true,
  );

  static List<SlotBooking> initialSlotBookings() => [
        SlotBooking(
          id: 'slot_306',
          slotCode: '#SLT-306',
          date: DateTime(2026, 12, 2),
          startTimeLabel: '06:00 PM',
          endTimeLabel: '07:00 PM',
          courtNumber: 'Court 1',
          customerName: 'Rahul',
          bookedBy: 'Arjun Mehta',
          paymentStatus: PaymentStatus.pending,
        ),
        SlotBooking(
          id: 'slot_305',
          slotCode: '#SLT-305',
          date: DateTime(2026, 12, 2),
          startTimeLabel: '05:00 PM',
          endTimeLabel: '06:00 PM',
          courtNumber: 'Court 2',
          customerName: 'Priya Nair',
          bookedBy: 'Priya Nair',
          paymentStatus: PaymentStatus.paid,
        ),
        SlotBooking(
          id: 'slot_304',
          slotCode: '#SLT-304',
          date: DateTime(2026, 12, 2),
          startTimeLabel: '04:00 PM',
          endTimeLabel: '05:30 PM',
          courtNumber: 'Court 3',
          customerName: 'Ananya Group',
          bookedBy: 'Rohan Verma',
          paymentStatus: PaymentStatus.pending,
        ),
        SlotBooking(
          id: 'slot_303',
          slotCode: '#SLT-303',
          date: DateTime(2026, 12, 1),
          startTimeLabel: '02:00 PM',
          endTimeLabel: '03:00 PM',
          courtNumber: 'Court 4',
          customerName: 'Siddharth Rao',
          bookedBy: 'Arjun Mehta',
          paymentStatus: PaymentStatus.paid,
        ),
      ];
}
