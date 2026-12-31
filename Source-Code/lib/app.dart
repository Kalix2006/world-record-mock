import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'services/event_repository.dart';
import 'theme/app_theme.dart';

class ClubPassApp extends StatefulWidget {
  const ClubPassApp({super.key, this.repository});

  final EventRepository? repository;

  @override
  State<ClubPassApp> createState() => _ClubPassAppState();
}

class _ClubPassAppState extends State<ClubPassApp> {
  late Future<EventRepository> _repositoryFuture;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _repositoryFuture = _loadRepository();
  }

  Future<EventRepository> _loadRepository() async {
    final injectedRepository = widget.repository;
    if (injectedRepository != null) {
      return injectedRepository;
    }

    return EventRepository(await SharedPreferences.getInstance());
  }

  void _retryRepositoryLoad() {
    setState(() => _repositoryFuture = _loadRepository());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClubPass',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: FutureBuilder<EventRepository>(
        future: _repositoryFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _buildRepositoryError(context, snapshot.error!);
          }
          if (!snapshot.hasData) {
            return _buildStartupLoading();
          }

          final repository = snapshot.data!;
          const destinations = <Widget>[HistoryScreen()];

          return Scaffold(
            appBar: AppBar(title: const Text('ClubPass')),
            body: SafeArea(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  DashboardScreen(repository: repository),
                  ...destinations,
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.event_note_outlined),
                  selectedIcon: Icon(Icons.event_note),
                  label: 'Events',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history),
                  label: 'History',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStartupLoading() {
    return Scaffold(
      appBar: AppBar(title: const Text('ClubPass')),
      body: const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Loading local events',
        ),
      ),
    );
  }

  Widget _buildRepositoryError(BuildContext context, Object error) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('ClubPass')),
      body: Center(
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
                  'Could not load local event data.',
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
                FilledButton.icon(
                  onPressed: _retryRepositoryLoad,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
