import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/event.dart';
import 'package:rainwater_calculator/models/participant.dart';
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

    final repository = await _createRepository();
    await repository.saveEvent(
      Event(id: 'narrow-event', name: 'Saturday training'),
    );

    await tester.pumpWidget(ClubPassApp(repository: repository));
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
    expect(find.text('No participants yet'), findsOneWidget);
  });

  testWidgets('registers and displays a participant for an event', (
    tester,
  ) async {
    final repository = await _createRepository();
    await repository.saveEvent(Event(id: 'event-1', name: 'Saturday match'));

    await tester.pumpWidget(ClubPassApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add participant'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('participant-name')),
      'Alex Morgan',
    );
    await tester.tap(find.byKey(const ValueKey('participant-submit')));
    await tester.pumpAndSettle();

    expect(await repository.getParticipants('event-1'), hasLength(1));
    expect(find.text('1 participant registered'), findsOneWidget);
    expect(find.text('Alex Morgan'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);
  });

  testWidgets('checks participants in and updates the attendance count', (
    tester,
  ) async {
    final repository = await _createRepository();
    await repository.saveEvent(Event(id: 'event-1', name: 'Saturday match'));
    await repository.saveParticipant(
      'event-1',
      Participant(id: 'participant-1', name: 'Alex Morgan'),
    );
    await repository.saveParticipant(
      'event-1',
      Participant(id: 'participant-2', name: 'Jamie Lee', isCheckedIn: true),
    );

    await tester.pumpWidget(ClubPassApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();

    expect(find.text('2 participants registered'), findsOneWidget);
    expect(find.text('1 checked in'), findsOneWidget);
    expect(find.text('Not arrived'), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);

    await tester.tap(find.byTooltip('Check in Alex Morgan'));
    await tester.pumpAndSettle();

    expect(find.text('2 checked in'), findsOneWidget);
    expect(
      (await repository.getParticipants('event-1'))
          .singleWhere((participant) => participant.id == 'participant-1')
          .isCheckedIn,
      isTrue,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();
    expect(find.text('2 checked in'), findsOneWidget);
  });

  testWidgets('dashboard reflects registration and check-in totals', (
    tester,
  ) async {
    final repository = await _createRepository();
    await repository.saveEvent(Event(id: 'event-1', name: 'Saturday match'));
    await repository.saveParticipant(
      'event-1',
      Participant(id: 'participant-1', name: 'Alex Morgan'),
    );
    await repository.saveParticipant(
      'event-1',
      Participant(id: 'participant-2', name: 'Jamie Lee', isCheckedIn: true),
    );

    await tester.pumpWidget(ClubPassApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('2 registered'), findsOneWidget);
    expect(find.text('1 checked in'), findsOneWidget);

    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Check in Alex Morgan'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('2 registered'), findsOneWidget);
    expect(find.text('2 checked in'), findsOneWidget);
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

  testWidgets('confirms before deleting an event and its roster', (
    tester,
  ) async {
    final repository = await _createRepository();
    final event = Event(id: 'event-1', name: 'Club finals');
    await repository.saveEvent(event);
    await repository.saveParticipant(
      event.id,
      Participant(id: 'participant-1', name: 'Alex'),
    );

    await tester.pumpWidget(ClubPassApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EventCard));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete event'));
    await tester.pumpAndSettle();
    expect(find.text('Delete event?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await repository.getEvents(), hasLength(1));
    expect(find.text('Event details'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete event'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(await repository.getEvents(), isEmpty);
    await repository.saveEvent(Event(id: event.id, name: 'Replacement event'));
    expect(await repository.getParticipants(event.id), isEmpty);
    expect(find.text('No events yet'), findsOneWidget);
  });

  testWidgets('sorts events alphabetically and filters by name', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = await _createRepository();
    await repository.saveEvents([
      Event(id: 'event-z', name: 'Zebra cup'),
      Event(id: 'event-b', name: 'Alpine match'),
      Event(id: 'event-a', name: 'Alpha training'),
    ]);

    await tester.pumpWidget(ClubPassApp(repository: repository));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Alpha training')).dy,
      lessThan(tester.getTopLeft(find.text('Alpine match')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Alpine match')).dy,
      lessThan(tester.getTopLeft(find.text('Zebra cup')).dy),
    );

    await tester.enterText(
      find.byKey(const ValueKey('event-search')),
      'TRAINING',
    );
    await tester.pump();
    expect(find.text('Alpha training'), findsOneWidget);
    expect(find.text('Alpine match'), findsNothing);
    expect(find.text('Zebra cup'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('event-search')),
      'does not exist',
    );
    await tester.pump();
    expect(find.text('No events match "does not exist".'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha training'), findsOneWidget);
    expect(find.text('Zebra cup'), findsOneWidget);

    await tester.tap(find.byTooltip('Sort events'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name: Z to A'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Zebra cup')).dy,
      lessThan(tester.getTopLeft(find.text('Alpine match')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Alpine match')).dy,
      lessThan(tester.getTopLeft(find.text('Alpha training')).dy),
    );
  });
}

Future<EventRepository> _createRepository() async {
  SharedPreferences.setMockInitialValues({});
  return EventRepository(await SharedPreferences.getInstance());
}
