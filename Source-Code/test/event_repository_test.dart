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
}
