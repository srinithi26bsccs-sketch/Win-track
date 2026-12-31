import 'package:material_ui/material_ui.dart';

/// Consistent spacing, radius, and responsive breakpoint tokens.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusXxl = 24;

  // Responsive breakpoints (logical pixels)
  static const double compactMax = 600;
  static const double mediumMax = 1024;
  static const double maxContentWidth = 1040;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactMax;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mediumMax;

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= mediumMax) {
      return const EdgeInsets.fromLTRB(xxxl, xxl, xxxl, xxxl);
    }
    if (width >= compactMax) {
      return const EdgeInsets.fromLTRB(xxl, xl, xxl, xxl);
    }
    return const EdgeInsets.fromLTRB(xl, lg, xl, xxl);
  }
}
