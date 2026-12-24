import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senior_sync/core/theme/app_colors.dart';
import 'package:senior_sync/shared/widgets/app_empty_state.dart';
import 'package:senior_sync/shared/widgets/app_status_message.dart';
import 'package:senior_sync/shared/widgets/event_card.dart';
import 'package:senior_sync/shared/widgets/primary_button.dart';

void main() {
  testWidgets('primary button keeps a senior-friendly minimum size',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            label: 'Continue',
            onPressed: () {},
          ),
        ),
      ),
    );

    final Finder button = find.byType(FilledButton);
    expect(button, findsOneWidget);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(56));
  });

  testWidgets('event card displays title, description, and date',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EventCard(
            title: 'Community Walk',
            description: 'A gentle walk with neighbours.',
            dateLabel: 'Tomorrow',
          ),
        ),
      ),
    );

    expect(find.text('Community Walk'), findsOneWidget);
    expect(find.text('A gentle walk with neighbours.'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
  });

  testWidgets('status message and empty state render',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              AppStatusMessage(
                message: 'Changes saved',
                type: AppStatusType.success,
              ),
              Expanded(
                child: AppEmptyState(
                  title: 'Nothing here yet',
                  message: 'New items will appear here.',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Changes saved'), findsOneWidget);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  test('SeniorSync palette includes required warm colours', () {
    expect(AppColors.darkBlue, isNot(AppColors.teal));
    expect(AppColors.warmWhite, const Color(0xFFFFFCF7));
  });
}
