import 'package:material_ui/material_ui.dart';

import '../models/event.dart';
import '../services/event_repository.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.repository});

  final EventRepository repository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Event>> _eventsFuture;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _EventSortOrder _sortOrder = _EventSortOrder.nameAscending;

  @override
  void initState() {
    super.initState();
    _eventsFuture = widget.repository.getEvents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reloadEvents() {
    setState(() {
      _eventsFuture = widget.repository.getEvents();
    });
  }

  Future<void> _createEvent() async {
    final event = await Navigator.of(context).push<Event>(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(onSave: widget.repository.saveEvent),
      ),
    );

    if (!mounted) {
      return;
    }
    if (event != null) {
      _reloadEvents();
    }
  }

  Future<void> _openEvent(Event event) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            EventDetailScreen(event: event, repository: widget.repository),
      ),
    );

    if (mounted) {
      _reloadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return FutureBuilder<List<Event>>(
      future: _eventsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildLoadError(context, snapshot.error!);
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading events'),
          );
        }

        final events = snapshot.data!;
        final visibleEvents = _filterAndSortEvents(events);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              children: [
                Text(
                  'SPORTS EVENT CHECK-IN',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your events',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Keep club registrations and arrivals organized in one place.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: _createEvent,
                    icon: const Icon(Icons.add),
                    label: const Text('Create event'),
                  ),
                ),
                const SizedBox(height: 24),
                if (events.isEmpty)
                  _buildEmptyState(context)
                else ...[
                  Text(
                    '${visibleEvents.length} of ${events.length} events',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('event-search'),
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            labelText: 'Search events',
                            hintText: 'Search by event name',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: _clearSearch,
                                    icon: const Icon(Icons.clear),
                                  ),
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            setState(() => _searchQuery = value);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<_EventSortOrder>(
                        tooltip: 'Sort events',
                        initialValue: _sortOrder,
                        onSelected: (sortOrder) {
                          setState(() => _sortOrder = sortOrder);
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: _EventSortOrder.nameAscending,
                            child: Text('Name: A to Z'),
                          ),
                          PopupMenuItem(
                            value: _EventSortOrder.nameDescending,
                            child: Text('Name: Z to A'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (visibleEvents.isEmpty)
                    _buildNoSearchResults(context)
                  else
                    for (final event in visibleEvents) ...[
                      EventCard(
                        title: event.name,
                        subtitle: 'Participant check-in list',
                        registeredCount: 0,
                        checkedInCount: 0,
                        onTap: () => _openEvent(event),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<Event> _filterAndSortEvents(List<Event> events) {
    final query = _searchQuery.trim().toLowerCase();
    final visibleEvents = events
        .where((event) => event.name.toLowerCase().contains(query))
        .toList();
    visibleEvents.sort((first, second) {
      final nameOrder = first.name.toLowerCase().compareTo(
        second.name.toLowerCase(),
      );
      if (nameOrder != 0) {
        return _sortOrder == _EventSortOrder.nameAscending
            ? nameOrder
            : -nameOrder;
      }
      return first.id.compareTo(second.id);
    });
    return visibleEvents;
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  Widget _buildNoSearchResults(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'No events match "${_searchQuery.trim()}".',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.event_note_outlined,
                color: colors.onPrimaryContainer,
                size: 30,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No events yet',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Create an event to keep its participant list and arrivals together.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadError(BuildContext context, Object error) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: colors.error, size: 40),
              const SizedBox(height: 16),
              Text(
                'Could not load your events.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _reloadEvents,
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _EventSortOrder { nameAscending, nameDescending }
