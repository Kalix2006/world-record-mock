import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/event.dart';
import 'package:rainwater_calculator/screens/event_form_screen.dart';

void main() {
  testWidgets('requires a non-empty event name', (tester) async {
    Event? savedEvent;
    await _openEventForm(tester, onSave: (event) async => savedEvent = event);

    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    expect(find.text('Enter an event name.'), findsOneWidget);
    expect(savedEvent, isNull);
  });

  testWidgets('trims and saves a new event name', (tester) async {
    Event? savedEvent;
    await _openEventForm(tester, onSave: (event) async => savedEvent = event);

    await tester.enterText(
      find.byKey(const ValueKey('event-name')),
      '  Saturday match  ',
    );
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    expect(savedEvent?.name, 'Saturday match');
    expect(savedEvent?.id, isNotEmpty);
    expect(find.text('Open event form'), findsOneWidget);
  });

  testWidgets('preserves the event ID when editing', (tester) async {
    final original = Event(id: 'event-1', name: 'Old name');
    Event? savedEvent;
    await _openEventForm(
      tester,
      event: original,
      onSave: (event) async => savedEvent = event,
    );

    await tester.enterText(
      find.byKey(const ValueKey('event-name')),
      'New name',
    );
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    expect(savedEvent?.id, original.id);
    expect(savedEvent?.name, 'New name');
  });

  testWidgets('keeps form values and surfaces storage errors', (tester) async {
    await _openEventForm(
      tester,
      onSave: (_) async => throw StateError('Storage is unavailable.'),
    );

    await tester.enterText(
      find.byKey(const ValueKey('event-name')),
      'Saturday match',
    );
    await tester.tap(find.text('Save event'));
    await tester.pumpAndSettle();

    expect(find.text('Saturday match'), findsOneWidget);
    expect(
      find.text(
        'Could not save the event. Storage is unavailable. Please try again.',
      ),
      findsOneWidget,
    );
  });
}

Future<void> _openEventForm(
  WidgetTester tester, {
  Event? event,
  required Future<void> Function(Event event) onSave,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () {
                Navigator.of(context).push<Event>(
                  MaterialPageRoute(
                    builder: (_) =>
                        EventFormScreen(event: event, onSave: onSave),
                  ),
                );
              },
              child: const Text('Open event form'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open event form'));
  await tester.pumpAndSettle();
}
