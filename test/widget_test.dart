import 'package:flutter_test/flutter_test.dart';
import 'package:sales_force/core/di/app_dependencies.dart';
import 'package:sales_force/main.dart';

void main() {
  testWidgets('Login screen renders Employee and Admin quick-flow buttons', (
    WidgetTester tester,
  ) async {
    final deps = AppDependencies.mock();
    await tester.pumpWidget(FacilityCounterApp(dependencies: deps));

    expect(find.text('SmashCourt POS'), findsOneWidget);
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);

    // Tap Employee quick button
    await tester.ensureVisible(find.text('Employee'));
    await tester.tap(find.text('Employee'));
    await tester.pumpAndSettle();
    expect(find.text('Facility Counter'), findsOneWidget);

    // Tap Slot Booking floating button
    await tester.tap(find.text('Slot Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Reserve a court time slot'), findsOneWidget);
    expect(find.text('Submit Slot'), findsOneWidget);
  });

  testWidgets('Admin quick button opens Admin Home flow', (
    WidgetTester tester,
  ) async {
    final deps = AppDependencies.mock();
    await tester.pumpWidget(FacilityCounterApp(dependencies: deps));

    await tester.ensureVisible(find.text('Admin'));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Vikram Mehta'), findsOneWidget);

    // Open More -> Slot Bookings
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Slot Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('#SLT-306 • Court 1'), findsOneWidget);
  });
}
