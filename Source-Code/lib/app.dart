import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';

class ClubPassApp extends StatefulWidget {
  const ClubPassApp({super.key});

  @override
  State<ClubPassApp> createState() => _ClubPassAppState();
}

class _ClubPassAppState extends State<ClubPassApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const destinations = <Widget>[DashboardScreen(), HistoryScreen()];

    return MaterialApp(
      title: 'ClubPass',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        appBar: AppBar(title: const Text('ClubPass')),
        body: SafeArea(
          child: IndexedStack(index: _selectedIndex, children: destinations),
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
      ),
    );
  }
}
