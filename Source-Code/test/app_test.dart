import 'package:flutter_test/flutter_test.dart';
import 'package:senior_sync/app.dart';

void main() {
  testWidgets('SeniorSync app opens on the dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SeniorSyncApp());

    expect(find.text('SeniorSync'), findsOneWidget);
    expect(find.text('Good day!'), findsOneWidget);
  });

  testWidgets('dashboard exposes navigation cards',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SeniorSyncApp());

    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
  });
}
