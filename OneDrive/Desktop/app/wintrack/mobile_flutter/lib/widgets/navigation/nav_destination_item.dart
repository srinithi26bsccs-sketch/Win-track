import 'package:material_ui/material_ui.dart';

/// Descriptor for a top-level WinTrack navigation destination.
class NavDestinationItem {
  const NavDestinationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.tooltip,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? tooltip;
}

/// Canonical Android-first top-level destinations for WinTrack.
abstract final class WinTrackDestinations {
  static const List<NavDestinationItem> primary = [
    NavDestinationItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      tooltip: 'Overview & snapshot',
    ),
    NavDestinationItem(
      label: 'Achievements',
      icon: Icons.emoji_events_outlined,
      selectedIcon: Icons.emoji_events_rounded,
      tooltip: 'Log & manage achievements',
    ),
    NavDestinationItem(
      label: 'Evidence',
      icon: Icons.folder_copy_outlined,
      selectedIcon: Icons.folder_copy_rounded,
      tooltip: 'Proof & attachments',
    ),
    NavDestinationItem(
      label: 'Reports',
      icon: Icons.assessment_outlined,
      selectedIcon: Icons.assessment_rounded,
      tooltip: 'Appraisals & resume bullets',
    ),
    NavDestinationItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      tooltip: 'Account, skills & settings',
    ),
  ];
}
