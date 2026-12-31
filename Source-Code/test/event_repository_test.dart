import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/event.dart';
import 'package:rainwater_calculator/models/participant.dart';
import 'package:rainwater_calculator/services/event_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late EventRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = EventRepository(await SharedPreferences.getInstance());
  });

  test('returns an empty event list when storage has no events', () async {
    expect(await repository.getEvents(), isEmpty);
  });

  test('saves and reloads events from SharedPreferences', () async {
    final events = [
      Event(id: 'event-1', name: 'Saturday match'),
      Event(id: 'event-2', name: 'Club finals'),
    ];

    await repository.saveEvents(events);

    final restored = await repository.getEvents();
    expect(restored.map((event) => event.id), ['event-1', 'event-2']);
    expect(restored.map((event) => event.name), [
      'Saturday match',
      'Club finals',
    ]);
  });

  test('upserts events by identifier without creating duplicates', () async {
    await repository.saveEvent(Event(id: 'event-1', name: 'First name'));
    await repository.saveEvent(Event(id: 'event-1', name: 'Updated name'));

    final events = await repository.getEvents();
    expect(events, hasLength(1));
    expect(events.single.name, 'Updated name');
  });

  test('deletes only the selected event', () async {
    await repository.saveEvents([
      Event(id: 'event-1', name: 'Saturday match'),
      Event(id: 'event-2', name: 'Club finals'),
    ]);

    await repository.deleteEvent('event-1');

    final events = await repository.getEvents();
    expect(events.map((event) => event.id), ['event-2']);
  });

  test('persists separate event rosters and check-in states', () async {
    await repository.saveEvents([
      Event(id: 'event-1', name: 'Saturday match'),
      Event(id: 'event-2', name: 'Club finals'),
    ]);

    await repository.saveParticipant(
      'event-1',
      Participant(id: 'participant-1', name: 'Alex', isCheckedIn: true),
    );
    await repository.saveParticipant(
      'event-2',
      Participant(id: 'participant-2', name: 'Sam'),
    );

    final firstEventRoster = await repository.getParticipants('event-1');
    final secondEventRoster = await repository.getParticipants('event-2');

    expect(firstEventRoster, hasLength(1));
    expect(firstEventRoster.single.name, 'Alex');
    expect(firstEventRoster.single.isCheckedIn, isTrue);
    expect(secondEventRoster, hasLength(1));
    expect(secondEventRoster.single.name, 'Sam');
    expect(secondEventRoster.single.isCheckedIn, isFalse);
  });

  test(
    'upserts participants by identifier and can remove a roster entry',
    () async {
      await repository.saveEvent(Event(id: 'event-1', name: 'Saturday match'));
      await repository.saveParticipant(
        'event-1',
        Participant(id: 'participant-1', name: 'Alex'),
      );
      await repository.saveParticipant(
        'event-1',
        Participant(id: 'participant-1', name: 'Alex', isCheckedIn: true),
      );

      expect(await repository.getParticipants('event-1'), hasLength(1));
      expect(
        (await repository.getParticipants('event-1')).single.isCheckedIn,
        isTrue,
      );

      await repository.deleteParticipant('event-1', 'participant-1');
      expect(await repository.getParticipants('event-1'), isEmpty);
    },
  );

  test('deleting an event removes its stored roster', () async {
    await repository.saveEvent(Event(id: 'event-1', name: 'Saturday match'));
    await repository.saveParticipant(
      'event-1',
      Participant(id: 'participant-1', name: 'Alex'),
    );

    await repository.deleteEvent('event-1');
    await repository.saveEvent(Event(id: 'event-1', name: 'Replacement event'));

    expect(await repository.getParticipants('event-1'), isEmpty);
  });

  test('rejects participant operations for unknown events', () async {
    await expectLater(
      repository.getParticipants('missing-event'),
      throwsStateError,
    );
    await expectLater(
      repository.saveParticipant(
        'missing-event',
        Participant(id: 'participant-1', name: 'Alex'),
      ),
      throwsStateError,
    );
  });
}
