import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wintrack/app.dart';
import 'package:wintrack/models/achievement.dart';
import 'package:wintrack/providers/app_state.dart';
import 'package:wintrack/theme/app_colors.dart';
import 'package:wintrack/theme/app_theme.dart';

void main() {
  testWidgets('WinTrack shell renders NavigationBar on compact viewports', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(6));
    expect(find.text('WinTrack'), findsOneWidget);
    expect(find.text('Career achievement log'), findsOneWidget);
  });

  testWidgets('WinTrack shell renders NavigationRail on wide viewports', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Navigation switches to the Reports tab', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WinTrackApp());

    final reportsDestination = find.widgetWithText(
      NavigationDestination,
      'Reports',
    );
    expect(reportsDestination, findsOneWidget);

    await tester.tap(reportsDestination);
    await tester.pumpAndSettle();

    expect(find.textContaining('Quarterly appraisal'), findsOneWidget);
  });

  testWidgets('Dashboard reflects achievements added to AppState', (
    tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(WinTrackApp(appState: appState));

    await appState.achievements.addAchievement(
      title: 'Organized WinTrack architecture',
      achievedOn: '2026-12-31',
      category: AchievementCategory.technical,
    );
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  test('AppTheme uses blue-and-white Material 3 palette', () {
    final light = AppTheme.light;
    expect(light.useMaterial3, isTrue);
    expect(light.colorScheme.primary, AppColors.primaryBlue);
    expect(light.colorScheme.surface, AppColors.pureWhite);
  });
}
