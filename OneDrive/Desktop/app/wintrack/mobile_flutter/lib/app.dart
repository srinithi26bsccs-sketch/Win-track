import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'screens/achievements_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/evidence_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reports_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_scaffold.dart';

/// WinTrack application shell.
///
/// Android-first five-destination navigation shell wrapped in [AppStateScope]:
/// Dashboard, Achievements, Evidence, Reports, and Profile.
class WinTrackApp extends StatefulWidget {
  const WinTrackApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<WinTrackApp> createState() => _WinTrackAppState();
}

class _WinTrackAppState extends State<WinTrackApp> {
  late final AppState _appState = widget.appState ?? AppState();
  int _selectedIndex = 0;

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      DashboardScreen(
        onOpenAchievements: () => _selectTab(1),
        onOpenReports: () => _selectTab(3),
      ),
      const AchievementsScreen(),
      const EvidenceScreen(),
      const ReportsScreen(),
      const ProfileScreen(),
    ];

    return AppStateScope(
      state: _appState,
      child: MaterialApp(
        title: 'WinTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: ResponsiveScaffold(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: WinTrackDestinations.primary,
          body: IndexedStack(index: _selectedIndex, children: screens),
        ),
      ),
    );
  }
}
