import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'screens/achievements_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/evidence_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_spacing.dart';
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

  Future<void> _openAuthDialog(
    BuildContext context, {
    required bool isRegister,
  }) async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isRegister ? 'Create Account' : 'Login'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isRegister) ...[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(isRegister ? 'Create Account' : 'Login'),
          ),
        ],
      ),
    );

    if (submitted != true) return;

    final email = emailController.text.trim().isEmpty
        ? 'member@wintrack.local'
        : emailController.text.trim();
    final password = passwordController.text.isEmpty
        ? 'password123'
        : passwordController.text;

    final ok = isRegister
        ? await _appState.auth.register(
            name: nameController.text.trim().isEmpty
                ? 'WinTrack Member'
                : nameController.text.trim(),
            email: email,
            password: password,
          )
        : await _appState.auth.login(email: email, password: password);

    if (ok && mounted) {
      _enterApp();
    }
  }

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
        home: _showWelcome
            ? Builder(
                builder: (innerContext) => WelcomeScreen(
                  onCreateAccount: () =>
                      _openAuthDialog(innerContext, isRegister: true),
                  onLogin: () =>
                      _openAuthDialog(innerContext, isRegister: false),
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
