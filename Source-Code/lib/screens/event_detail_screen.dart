import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../models/participant.dart';
import '../services/event_repository.dart';
import 'event_form_screen.dart';
import 'participant_form_screen.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    required this.repository,
  });

  final Event event;
  final EventRepository repository;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Event _event = widget.event;
  late Future<List<Participant>> _participantsFuture = _loadParticipants();
  String? _updatingParticipantId;

  Future<List<Participant>> _loadParticipants() =>
      widget.repository.getParticipants(_event.id);

  void _reloadParticipants() {
    setState(() {
      _participantsFuture = _loadParticipants();
    });
  }

  Future<void> _addParticipant() async {
    if (_updatingParticipantId != null) {
      return;
    }

    final participant = await Navigator.of(context).push<Participant>(
      MaterialPageRoute(
        builder: (_) => ParticipantFormScreen(
          onSave: (participant) =>
              widget.repository.saveParticipant(_event.id, participant),
        ),
      ),
    );

    if (mounted && participant != null) {
      _reloadParticipants();
    }
  }

  Future<void> _toggleParticipantCheckIn(Participant participant) async {
    if (_updatingParticipantId != null) {
      return;
    }

    setState(() => _updatingParticipantId = participant.id);
    try {
      await widget.repository.saveParticipant(
        _event.id,
        Participant(
          id: participant.id,
          name: participant.name,
          isCheckedIn: !participant.isCheckedIn,
        ),
      );
      if (mounted) {
        _reloadParticipants();
      }
    } on StateError catch (error) {
      _showCheckInError(error.message.toString());
    } on Exception catch (error) {
      _showCheckInError(error.toString());
    } finally {
      if (mounted) {
        setState(() => _updatingParticipantId = null);
      }
    }
  }

  void _showCheckInError(String details) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not update attendance. $details Please retry.'),
      ),
    );
  }

  Future<void> _editEvent() async {
    final updatedEvent = await Navigator.of(context).push<Event>(
      MaterialPageRoute(
        builder: (_) =>
            EventFormScreen(event: _event, onSave: widget.repository.saveEvent),
      ),
    );

    if (mounted && updatedEvent != null) {
      setState(() => _event = updatedEvent);
    }
  }

  Future<void> _deleteEvent() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          title: const Text('Delete event?'),
          content: Text(
            'Delete "${_event.name}" and its participant list? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldDelete != true) {
      return;
    }

    try {
      await widget.repository.deleteEvent(_event.id);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on StateError catch (error) {
      _showDeleteError(error.message.toString());
    } on Exception catch (error) {
      _showDeleteError(error.toString());
    }
  }

  void _showDeleteError(String details) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Could not delete the event. $details Please try again.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event details'),
        actions: [
          IconButton(
            onPressed: _editEvent,
            tooltip: 'Edit event',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _deleteEvent,
            tooltip: 'Delete event',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'EVENT',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _event.name,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 24),
              _buildParticipantsSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticipantsSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Participants',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _updatingParticipantId == null ? _addParticipant : null,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add participant'),
          ),
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<Participant>>(
          future: _participantsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Could not load participants.',
                        style: TextStyle(color: colors.error),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _reloadParticipants,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading participants',
                ),
              );
            }

            final participants = snapshot.data!;
            final count = participants.length;
            final countLabel =
                '$count ${count == 1 ? 'participant' : 'participants'} registered';
            final checkedInCount = participants
                .where((participant) => participant.isCheckedIn)
                .length;

            if (participants.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.group_outlined,
                        color: colors.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No participants yet',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Add registered participants to build this event’s check-in list.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 24,
                  runSpacing: 8,
                  children: [
                    Text(
                      countLabel,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '$checkedInCount checked in',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final participant in participants)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: const Icon(Icons.person_outline),
                      ),
                      title: Text(participant.name),
                      subtitle: Text(
                        participant.isCheckedIn ? 'Checked in' : 'Not arrived',
                      ),
                      trailing: IconButton(
                        tooltip: participant.isCheckedIn
                            ? 'Undo check-in for ${participant.name}'
                            : 'Check in ${participant.name}',
                        onPressed: _updatingParticipantId == null
                            ? () => _toggleParticipantCheckIn(participant)
                            : null,
                        icon: _updatingParticipantId == participant.id
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                participant.isCheckedIn
                                    ? Icons.how_to_reg
                                    : Icons.how_to_reg_outlined,
                              ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
