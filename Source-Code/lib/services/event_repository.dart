import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';
import '../models/participant.dart';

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
    final id = _requireIdentifier(eventId, 'eventId');

    final events = (await getEvents()).toList()
      ..removeWhere((event) => event.id == id);
    await saveEvents(events);
    final participantsKey = _participantsKey(id);
    final hadParticipants = _preferences.containsKey(participantsKey);
    final removed = await _preferences.remove(participantsKey);
    if (hadParticipants && !removed) {
      throw StateError('Failed to remove the event participant roster.');
    }
  }

  Future<List<Participant>> getParticipants(String eventId) async {
    final id = _requireIdentifier(eventId, 'eventId');
    await _requireEvent(id);

    return _readObjects(_participantsKey(id))
        .map(Participant.fromJson)
        .toList(growable: false);
  }

  Future<void> saveParticipant(String eventId, Participant participant) async {
    final id = _requireIdentifier(eventId, 'eventId');
    final participants = (await getParticipants(id)).toList();
    final index = participants.indexWhere(
      (savedParticipant) => savedParticipant.id == participant.id,
    );

    if (index == -1) {
      participants.add(participant);
    } else {
      participants[index] = participant;
    }

    await _writeObjects(
      _participantsKey(id),
      participants.map((savedParticipant) => savedParticipant.toJson()),
    );
  }

  Future<void> deleteParticipant(String eventId, String participantId) async {
    final id = _requireIdentifier(eventId, 'eventId');
    final participant = _requireIdentifier(participantId, 'participantId');
    final participants = (await getParticipants(id)).toList()
      ..removeWhere((savedParticipant) => savedParticipant.id == participant);
    await _writeObjects(
      _participantsKey(id),
      participants.map((savedParticipant) => savedParticipant.toJson()),
    );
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

  Future<void> _requireEvent(String eventId) async {
    final events = await getEvents();
    if (!events.any((event) => event.id == eventId)) {
      throw StateError('Cannot access participants for an unknown event.');
    }
  }

  String _participantsKey(String eventId) =>
      'clubpass.event.$eventId.participants.v1';

  String _requireIdentifier(String value, String name) {
    final id = value.trim();
    if (id.isEmpty) {
      throw ArgumentError.value(value, name, 'must not be empty');
    }
    return id;
  }
}
