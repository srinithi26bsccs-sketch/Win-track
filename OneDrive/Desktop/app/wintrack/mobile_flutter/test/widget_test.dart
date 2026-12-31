import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wintrack/app.dart';
import 'package:wintrack/models/achievement.dart';
import 'package:wintrack/providers/app_state.dart';

void main() {
  testWidgets('WinTrack shell renders six navigation destinations', (
    tester,
  ) async {
    await tester.pumpWidget(const WinTrackApp());

    expect(find.byType(NavigationDestination), findsNWidgets(6));
    expect(find.text('WinTrack'), findsOneWidget);
    expect(find.text('Career achievement log'), findsOneWidget);
  });

  testWidgets('Navigation switches to the Reports tab', (tester) async {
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
}
