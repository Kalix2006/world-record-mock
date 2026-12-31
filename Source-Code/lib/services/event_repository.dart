import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';

class EventRepository {
  EventRepository(this._preferences);

  static const _eventsKey = 'clubpass.events.v1';

  final SharedPreferences _preferences;

  Future<List<Event>> getEvents() async {
    return _readObjects(_eventsKey).map(Event.fromJson).toList(growable: false);
  }

  Future<void> saveEvents(List<Event> events) async {
    await _writeObjects(_eventsKey, events.map((event) => event.toJson()));
  }

  Future<void> saveEvent(Event event) async {
    final events = (await getEvents()).toList();
    final index = events.indexWhere((savedEvent) => savedEvent.id == event.id);

    if (index == -1) {
      events.add(event);
    } else {
      events[index] = event;
    }

    await saveEvents(events);
  }

  Future<void> deleteEvent(String eventId) async {
    if (eventId.trim().isEmpty) {
      throw ArgumentError.value(eventId, 'eventId', 'must not be empty');
    }

    final events = (await getEvents()).toList()
      ..removeWhere((event) => event.id == eventId);
    await saveEvents(events);
  }

  List<Map<String, Object?>> _readObjects(String key) {
    final storedValue = _preferences.getString(key);
    if (storedValue == null) {
      return const [];
    }

    final decoded = jsonDecode(storedValue);
    if (decoded is! List) {
      throw const FormatException('Stored collection must be a JSON list.');
    }

    return decoded
        .map((value) {
          if (value is! Map<String, dynamic>) {
            throw const FormatException(
              'Stored collection entries must be JSON objects.',
            );
          }
          return Map<String, Object?>.from(value);
        })
        .toList(growable: false);
  }

  Future<void> _writeObjects(
    String key,
    Iterable<Map<String, Object?>> values,
  ) async {
    final saved = await _preferences.setString(
      key,
      jsonEncode(values.toList()),
    );
    if (!saved) {
      throw StateError('Failed to save local event data.');
    }
  }
}
