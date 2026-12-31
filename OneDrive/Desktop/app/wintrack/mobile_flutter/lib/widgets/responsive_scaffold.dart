import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'navigation/app_bottom_nav.dart';
import 'navigation/app_nav_rail.dart';
import 'navigation/nav_destination_item.dart';

export 'navigation/app_bottom_nav.dart';
export 'navigation/app_nav_rail.dart';
export 'navigation/nav_destination_item.dart';

/// Adaptive navigation shell: Android-first [AppBottomNav] on compact
/// viewports and [AppNavRail] on medium/expanded viewports.
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestinationItem> destinations;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final compact = AppSpacing.isCompact(context);
    final colors = Theme.of(context).colorScheme;

    if (compact) {
      return Scaffold(
        body: body,
        bottomNavigationBar: AppBottomNav(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: destinations,
        ),
      );
    }

    final expanded = AppSpacing.isExpanded(context);
    return Scaffold(
      body: Row(
        children: [
          AppNavRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: destinations,
            extended: expanded,
          ),
          VerticalDivider(width: 1, color: colors.outlineVariant),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Centers page content with a comfortable max width on larger screens.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
