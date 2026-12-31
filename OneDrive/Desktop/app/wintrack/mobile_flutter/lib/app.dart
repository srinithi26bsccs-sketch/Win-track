import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'screens/achievements_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/evidence_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_scaffold.dart';

/// WinTrack application shell.
///
/// Starts on [WelcomeScreen] (unless [showWelcome] is false) and transitions
/// into the Android-first five-destination shell wrapped in [AppStateScope].
class WinTrackApp extends StatefulWidget {
  const WinTrackApp({
    super.key,
    this.appState,
    this.showWelcome = true,
  });

  final AppState? appState;
  final bool showWelcome;

  @override
  State<WinTrackApp> createState() => _WinTrackAppState();
}

class _WinTrackAppState extends State<WinTrackApp> {
  late final AppState _appState = widget.appState ?? AppState();
  late bool _showWelcome = widget.showWelcome;
  int _selectedIndex = 0;

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  void _enterApp() => setState(() => _showWelcome = false);

  void _openRegister(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => RegisterScreen(
          onRegistrationComplete: () {
            Navigator.of(routeContext).pop();
            _enterApp();
          },
        ),
      ),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => LoginScreen(
          onLoginSuccess: () {
            Navigator.of(routeContext).pop();
            _enterApp();
          },
          onCreateAccount: () {
            Navigator.of(routeContext).pop();
            _openRegister(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      DashboardScreen(
        onOpenAchievements: () => _selectTab(1),
        onOpenEvidence: () => _selectTab(2),
        onOpenReports: () => _selectTab(3),
      ),
      const AchievementsScreen(),
      const EvidenceScreen(),
      const ReportsScreen(),
      ProfileScreen(
        onLoggedOut: () => setState(() {
          _selectedIndex = 0;
          _showWelcome = true;
        }),
      ),
    ];

    return AppStateScope(
      state: _appState,
      child: MaterialApp(
        title: 'WinTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: _showWelcome
            ? Builder(
                builder: (innerContext) => WelcomeScreen(
                  onCreateAccount: () => _openRegister(innerContext),
                  onLogin: () => _openLogin(innerContext),
                  onSkipToApp: _enterApp,
                ),
              )
            : ResponsiveScaffold(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectTab,
                destinations: WinTrackDestinations.primary,
                body: IndexedStack(index: _selectedIndex, children: screens),
              ),
      ),
    );
  }
}
