import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wintrack/app.dart';
import 'package:wintrack/models/achievement.dart';
import 'package:wintrack/models/user_profile.dart';
import 'package:wintrack/providers/app_state.dart';
import 'package:wintrack/theme/app_colors.dart';
import 'package:wintrack/theme/app_theme.dart';
import 'package:wintrack/widgets/navigation/app_bottom_nav.dart';
import 'package:wintrack/widgets/navigation/app_nav_rail.dart';

void main() {
  testWidgets('WelcomeScreen shows Create Account, Login, and skippable tour', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    expect(find.text('Track every win.\nProve your impact.'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Take a quick tour'), findsOneWidget);

    await tester.tap(find.text('Take a quick tour'));
    await tester.pumpAndSettle();

    expect(find.text('Capture every milestone'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('LoginScreen supports show/hide password, Forgot Password, and Login', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    // Toggle show/hide password
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    // Enter valid credentials and login
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sri@example.com');
    await tester.enterText(fields.at(1), 'Password1');

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('RegisterScreen validates inputs and verifies email', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join WinTrack'), findsOneWidget);

    // Submit empty form to trigger validation
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    // Fill valid registration fields
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Srinithi');
    await tester.enterText(fields.at(1), 'sri@example.com');
    await tester.enterText(fields.at(2), 'Password1');
    await tester.enterText(fields.at(3), 'Password1');

    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Verify Email'), findsOneWidget);
    expect(find.textContaining('Dev preview code: 123456'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Verify Email'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('LoginScreen supports show/hide password, Forgot Password, and Login', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    // Toggle show/hide password
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    // Enter valid credentials and login
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sri@example.com');
    await tester.enterText(fields.at(1), 'Password1');

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('WinTrack shell renders 5-tab AppBottomNav on compact viewports', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp(showWelcome: false));

    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('Evidence'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('WinTrack shell renders AppNavRail on wide viewports', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp(showWelcome: false));

    expect(find.byType(AppNavRail), findsOneWidget);
    expect(find.byType(AppBottomNav), findsNothing);
  });

  testWidgets('Navigation updates active tab to Reports and Profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp(showWelcome: false));

    await tester.tap(find.widgetWithText(NavigationDestination, 'Reports'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Quarterly appraisal'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();
    expect(find.text('WinTrack Member'), findsOneWidget);
    expect(find.text('Skills library'), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Professional'), findsOneWidget);

    await tester.tap(find.text('Professional'));
    await tester.pump();
    expect(find.text('Company / Organization'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile saved.'), findsOneWidget);
  });

  test('AppState ProfileProvider updates roleType', () async {
    final state = AppState();
    final ok = await state.profile.saveProfile(
      const UserProfile(
        roleType: ProfileRoleType.professional,
        organization: 'WinTrack Labs',
      ),
    );
    expect(ok, isTrue);
    expect(state.profile.profile.roleType, ProfileRoleType.professional);
    expect(state.profile.profile.organization, 'WinTrack Labs');
  });

  testWidgets('Dashboard reflects achievements, skills, evidence, and recent list', (
    tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(WinTrackApp(appState: appState, showWelcome: false));

    expect(find.text('No accomplishments recorded yet'), findsOneWidget);

    await appState.achievements.addAchievement(
      title: 'Organized WinTrack architecture',
      achievedOn: '2026-12-31',
      category: AchievementCategory.technical,
      skills: const ['Flutter', 'SQLite'],
      evidenceReferences: const ['architecture.pdf'],
    );
    await tester.pump();

    expect(find.text('Organized WinTrack architecture'), findsOneWidget);
    expect(find.text('No accomplishments recorded yet'), findsNothing);
    expect(find.text('1'), findsNWidgets(2)); // Achievements & With Evidence
    expect(find.text('2'), findsOneWidget); // Skills represented
  });

  test('AppTheme uses blue-and-white Material 3 palette', () {
    final light = AppTheme.light;
    expect(light.useMaterial3, isTrue);
    expect(light.colorScheme.primary, AppColors.primaryBlue);
    expect(light.colorScheme.surface, AppColors.pureWhite);
  });

  test('Achievement model round-trips all fields including skills and evidence', () {
    final ach = Achievement.fromJson({
      'id': 'ach-1',
      'ownerId': 'user-1',
      'title': 'Published paper',
      'description': 'Peer-reviewed systems paper',
      'achievedOn': '2026-12-31',
      'category': 'academic',
      'organization': 'ACM',
      'skills': ['Research', 'Technical Writing'],
      'outcomes': 'Best paper finalist',
      'evidenceReferences': ['paper.pdf'],
      'createdAt': '2026-12-31T10:00:00.000Z',
      'updatedAt': '2026-12-31T10:05:00.000Z',
    });

    expect(ach.ownerId, 'user-1');
    expect(ach.skills, ['Research', 'Technical Writing']);
    expect(ach.evidenceReferences, ['paper.pdf']);
    expect(ach.createdAt, isNotNull);
    expect(ach.toJson()['category'], 'academic');
  });

  testWidgets('AddAchievementScreen validates inputs and saves to list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp(showWelcome: false));

    await tester.tap(find.widgetWithText(NavigationDestination, 'Achievements'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Achievement'));
    await tester.pumpAndSettle();

    expect(find.text('Add Achievement'), findsOneWidget);

    // Trigger validation on empty title & outcomes
    await tester.tap(find.widgetWithText(FilledButton, 'Save Achievement'));
    await tester.pump();
    expect(
      find.text('Enter a title (at least 3 characters).'),
      findsOneWidget,
    );

    // Fill required fields
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Launched WinTrack MVP');
    await tester.enterText(fields.at(1), 'Built Flutter and Node.js modules.');
    await tester.enterText(fields.at(3), 'WinTrack Team');
    await tester.enterText(fields.at(4), 'Delivered 6 verified API suites.');

    await tester.tap(find.widgetWithText(FilledButton, 'Save Achievement'));
    await tester.pumpAndSettle();

    expect(find.text('Launched WinTrack MVP'), findsOneWidget);

    // Open detail screen
    await tester.tap(find.text('Launched WinTrack MVP'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement Details'), findsOneWidget);

    // Open Edit mode and verify validation failure preserves entered data
    await tester.tap(find.widgetWithText(FilledButton, 'Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Achievement'), findsOneWidget);

    final editFields = find.byType(TextFormField);
    await tester.enterText(editFields.at(0), 'Launched WinTrack v2');
    await tester.enterText(editFields.at(4), ''); // Clear required outcomes
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pump();

    expect(
      find.text('Describe at least one measurable outcome.'),
      findsOneWidget,
    );
    // Preserved title remains in the field after validation failure
    expect(find.text('Launched WinTrack v2'), findsOneWidget);

    await tester.enterText(editFields.at(4), 'Improved test coverage.');
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Launched WinTrack v2'), findsOneWidget);

    // Archive with confirmation
    await tester.tap(find.widgetWithText(OutlinedButton, 'Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Archive achievement?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Archived'), findsOneWidget);

    // Delete with confirmation
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete achievement?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No achievements yet'), findsOneWidget);
  });
}
