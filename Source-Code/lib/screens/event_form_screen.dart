import 'package:material_ui/material_ui.dart';

import '../models/event.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, required this.onSave, this.event});

  final Event? event;
  final Future<void> Function(Event event) onSave;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSaving = false;
  String? _saveError;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.event?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final event = Event(
      id: widget.event?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text,
    );

    try {
      await widget.onSave(event);
      if (mounted) {
        Navigator.of(context).pop(event);
      }
    } on StateError catch (error) {
      _showSaveError(error.message.toString());
    } on Exception catch (error) {
      _showSaveError(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSaveError(String details) {
    setState(() {
      _saveError = 'Could not save the event. $details Please try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit event' : 'Create event')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  _isEditing ? 'Update event details' : 'Set up an event',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Give your club event a clear name. You can add its participants next.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  key: const ValueKey('event-name'),
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: 'Event name',
                    hintText: 'For example, Saturday club match',
                    helperText: 'Required',
                    prefixIcon: Icon(Icons.event_note_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter an event name.';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _saveEvent(),
                ),
                if (_saveError != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _saveError!,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveEvent,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_isSaving ? 'Saving...' : 'Save event'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
