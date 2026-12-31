import 'package:material_ui/material_ui.dart';

import 'screens/achievements_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/evidence_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/skills_screen.dart';
import 'theme/app_theme.dart';

/// WinTrack application shell.
///
/// Commit 04 deliverable: six-destination responsive navigation shell
/// (Dashboard, Achievements, Evidence Vault, Skills, Reports, Settings).
/// Feature screens are placeholders until their respective commits.
class WinTrackApp extends StatefulWidget {
  const WinTrackApp({super.key});

  @override
  State<WinTrackApp> createState() => _WinTrackAppState();
}

class _WinTrackAppState extends State<WinTrackApp> {
  int _selectedIndex = 0;

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      DashboardScreen(
        onOpenAchievements: () => _selectTab(1),
        onOpenReports: () => _selectTab(4),
      ),
      const AchievementsScreen(),
      const EvidenceScreen(),
      const SkillsScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];

    return MaterialApp(
      title: 'WinTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(Icons.emoji_events),
              label: 'Achievements',
            ),
            NavigationDestination(
              icon: Icon(Icons.folder_copy_outlined),
              selectedIcon: Icon(Icons.folder_copy),
              label: 'Evidence',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_offer_outlined),
              selectedIcon: Icon(Icons.local_offer),
              label: 'Skills',
            ),
            NavigationDestination(
              icon: Icon(Icons.assessment_outlined),
              selectedIcon: Icon(Icons.assessment),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
