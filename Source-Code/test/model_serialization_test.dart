import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/event.dart';
import 'package:rainwater_calculator/models/participant.dart';

void main() {
  group('Event', () {
    test('trims values and round-trips through JSON', () {
      final event = Event(id: ' event-1 ', name: ' Saturday match ');
      final restored = Event.fromJson(event.toJson());

      expect(restored.id, 'event-1');
      expect(restored.name, 'Saturday match');
    });

    test('rejects blank identifiers and names', () {
      expect(() => Event(id: ' ', name: 'Match'), throwsArgumentError);
      expect(() => Event(id: 'event-1', name: '  '), throwsArgumentError);
    });

    test('rejects malformed serialized data', () {
      expect(
        () => Event.fromJson({'id': 1, 'name': 'Match'}),
        throwsFormatException,
      );
      expect(
        () => Event.fromJson({'id': 'event-1', 'name': ' '}),
        throwsFormatException,
      );
    });
  });

  group('Participant', () {
    test('defaults to not checked in and round-trips through JSON', () {
      final registered = Participant(id: 'participant-1', name: ' Alex ');
      final restored = Participant.fromJson(registered.toJson());

      expect(registered.name, 'Alex');
      expect(restored.id, 'participant-1');
      expect(restored.name, 'Alex');
      expect(restored.isCheckedIn, isFalse);
    });

    test('preserves checked-in state through JSON', () {
      final checkedIn = Participant(
        id: 'participant-2',
        name: 'Sam',
        isCheckedIn: true,
      );

      expect(Participant.fromJson(checkedIn.toJson()).isCheckedIn, isTrue);
    });

    test('rejects invalid names and check-in values', () {
      expect(
        () => Participant(id: 'participant-1', name: ''),
        throwsArgumentError,
      );
      expect(
        () => Participant.fromJson({
          'id': 'participant-1',
          'name': 'Alex',
          'isCheckedIn': 'yes',
        }),
        throwsFormatException,
      );
    });
  });
}
