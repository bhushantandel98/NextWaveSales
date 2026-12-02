import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_force/core/di/app_dependencies.dart';
import 'package:sales_force/core/storage/session_storage.dart';
import 'package:sales_force/data/models/app_models.dart';
import 'package:sales_force/main.dart';

void main() {
  test('SessionStorage saves, restores, and clears login session', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SessionStorage();
    const user = AppUser(
      id: 'emp_104',
      name: 'Arjun Mehta',
      employeeCode: 'EMP-104',
      email: 'arjun.mehta@smashcourt.in',
      role: UserRole.employee,
      initials: 'AM',
    );

    await storage.saveSession(token: 'jwt-token-123', user: user);
    final restored = await storage.loadSession();
    expect(restored, isNotNull);
    expect(restored!.token, 'jwt-token-123');
    expect(restored.user.employeeCode, 'EMP-104');
    expect(restored.user.role, UserRole.employee);

    await storage.clearSession();
    expect(await storage.loadSession(), isNull);
  });

  test('Rent products remain available even when stockQty is 0 or 1', () {
    const rentZero = Product(
      id: 'p_rent',
      name: 'Paddle Rental',
      category: ProductCategory.equipment,
      saleType: ProductSaleType.rent,
      price: 50,
      stockQty: 0,
      isAvailable: true,
      icon: Icons.sports_tennis,
    );
    const sellZero = Product(
      id: 'p_sell',
      name: 'Water Bottle',
      category: ProductCategory.beverages,
      saleType: ProductSaleType.sell,
      price: 20,
      stockQty: 0,
      isAvailable: true,
      icon: Icons.water_drop_outlined,
    );

    expect(rentZero.isOutOfStock, isFalse);
    expect(rentZero.isLowStock, isFalse);
    expect(sellZero.isOutOfStock, isTrue);
  });

  testWidgets('Login screen renders API login form and side menu', (
    WidgetTester tester,
  ) async {
    final deps = AppDependencies.create();
    await tester.pumpWidget(FacilityCounterApp(dependencies: deps));

    expect(find.text('NextWave Pickleball'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Quick Flow Access'), findsNothing);

    // Open side menu & switch language to Hindi
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(find.text('साइन इन करें'), findsOneWidget);
  });
}
