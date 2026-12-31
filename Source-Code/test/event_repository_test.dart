import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/event.dart';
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
}
