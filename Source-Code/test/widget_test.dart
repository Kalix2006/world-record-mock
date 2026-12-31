import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/widgets/event_card.dart';

void main() {
  testWidgets('app shell shows events and history navigation', (tester) async {
    await tester.pumpWidget(const ClubPassApp());

    expect(find.text('ClubPass'), findsOneWidget);
    expect(find.text('Your events'), findsOneWidget);
    expect(find.text('No events yet'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Calculate'), findsNothing);
  });

  testWidgets('history navigation opens the attendance history empty state', (
    tester,
  ) async {
    await tester.pumpWidget(const ClubPassApp());

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Attendance history'), findsOneWidget);
    expect(
      find.text('Past events and their attendance summaries will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('event card shows event details and attendance counts', (
    tester,
  ) async {
    var opened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EventCard(
            title: 'Club doubles',
            subtitle: 'Saturday - Main court',
            registeredCount: 12,
            checkedInCount: 3,
            onTap: () => opened = true,
          ),
        ),
      ),
    );

    expect(find.text('Club doubles'), findsOneWidget);
    expect(find.text('Saturday - Main court'), findsOneWidget);
    expect(find.text('12 registered'), findsOneWidget);
    expect(find.text('3 checked in'), findsOneWidget);

    await tester.tap(find.byType(EventCard));
    expect(opened, isTrue);
  });

  testWidgets('dashboard and event card fit a narrow phone screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ClubPassApp());
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EventCard(
            title: 'Club doubles tournament',
            subtitle: 'Saturday - Main court',
            registeredCount: 12,
            checkedInCount: 3,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
