import 'package:material_ui/material_ui.dart';

import '../models/participant.dart';

class ParticipantFormScreen extends StatefulWidget {
  const ParticipantFormScreen({super.key, required this.onSave});

  final Future<void> Function(Participant participant) onSave;

  @override
  State<ParticipantFormScreen> createState() => _ParticipantFormScreenState();
}

class _ParticipantFormScreenState extends State<ParticipantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isSaving = false;
  String? _saveError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveParticipant() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final participant = Participant(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text,
    );

    try {
      await widget.onSave(participant);
      if (mounted) {
        Navigator.of(context).pop(participant);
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
      _saveError =
          'Could not register the participant. $details Please try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add participant')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Register for this event',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add a participant to the event check-in list.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  key: const ValueKey('participant-name'),
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: 'Participant name',
                    hintText: 'For example, Alex Morgan',
                    helperText: 'Required',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a participant name.';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _saveParticipant(),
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
                  key: const ValueKey('participant-submit'),
                  onPressed: _isSaving ? null : _saveParticipant,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.person_add_alt_1),
                  label: Text(_isSaving ? 'Saving...' : 'Add participant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
