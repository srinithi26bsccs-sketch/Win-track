import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wintrack/app.dart';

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

    // Target the destination widget itself: its label can be represented by
    // more than one Text during the M3 label transition.
    final reportsDestination = find.widgetWithText(
      NavigationDestination,
      'Reports',
    );
    expect(reportsDestination, findsOneWidget);

    await tester.tap(reportsDestination);
    await tester.pumpAndSettle();

    expect(find.textContaining('Quarterly appraisal'), findsOneWidget);
  });
}
