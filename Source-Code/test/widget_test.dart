import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/services/event_repository.dart';
import 'package:rainwater_calculator/widgets/event_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app shell shows events and history navigation', (tester) async {
    await tester.pumpWidget(ClubPassApp(repository: await _createRepository()));
    await tester.pumpAndSettle();

    expect(find.text('ClubPass'), findsOneWidget);
    expect(find.text('Your events'), findsOneWidget);
    expect(find.text('No events yet'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Calculate'), findsNothing);
    expect(find.text('Create event'), findsOneWidget);
  });

  testWidgets('history navigation opens the attendance history empty state', (
    tester,
  ) async {
    await tester.pumpWidget(ClubPassApp(repository: await _createRepository()));
    await tester.pumpAndSettle();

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

    await tester.pumpWidget(ClubPassApp(repository: await _createRepository()));
    await tester.pumpAndSettle();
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

  testWidgets('creates an event and opens its details', (tester) async {
    await tester.pumpWidget(ClubPassApp(repository: await _createRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create event'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('event-name')),
      'Saturday match',
    );
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    expect(find.text('Saturday match'), findsOneWidget);
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();

    expect(find.text('Event details'), findsOneWidget);
    expect(
      find.text('Registered participants for this event will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('edits an event and refreshes its dashboard card', (
    tester,
  ) async {
    await tester.pumpWidget(ClubPassApp(repository: await _createRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create event'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('event-name')),
      'Saturday match',
    );
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit event'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('event-name')),
      'Club finals',
    );
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    expect(find.text('Club finals'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Club finals'), findsOneWidget);
    expect(find.text('Saturday match'), findsNothing);
  });
}

Future<EventRepository> _createRepository() async {
  SharedPreferences.setMockInitialValues({});
  return EventRepository(await SharedPreferences.getInstance());
}
