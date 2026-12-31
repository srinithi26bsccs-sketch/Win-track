import 'package:material_ui/material_ui.dart';

import 'nav_destination_item.dart';

/// Reusable Android-first Material 3 bottom navigation bar with clear
/// active states and bottom safe-area handling.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestinationItem> destinations;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            for (var i = 0; i < destinations.length; i++)
              NavigationDestination(
                icon: Icon(destinations[i].icon),
                selectedIcon: Icon(destinations[i].selectedIcon),
                label: destinations[i].label,
                tooltip: destinations[i].tooltip,
              ),
          ],
        ),
      ),
    );
  }
}
