import 'package:material_ui/material_ui.dart';

/// WinTrack blue-and-white brand color tokens.
///
/// Colors are chosen to maintain >= 4.5:1 contrast for body text and >= 3:1
/// for large headings, icons, and interactive boundaries.
abstract final class AppColors {
  // Primary Brand Blues
  static const Color primaryBlue = Color(0xFF1E4E9C); // Deep royal blue
  static const Color primaryBlueHover = Color(0xFF173E7D);
  static const Color accentBlue = Color(0xFF2563EB); // Vibrant accent blue
  static const Color skyContainer = Color(0xFFE8F0FE); // Soft blue tint
  static const Color skyContainerBorder = Color(0xFFC7DAFC);

  // Crisp White & Neutral Surfaces (Light)
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color canvasLight = Color(0xFFF6F9FE); // Cool white-blue canvas
  static const Color surfaceSubtle = Color(0xFFEEF4FC);
  static const Color borderLight = Color(0xFFD9E3F0);

  // Accessible Text Neutrals (Light)
  static const Color inkPrimary = Color(0xFF0F172A); // Slate 900 (~17:1 on white)
  static const Color inkSecondary = Color(0xFF475569); // Slate 600 (~7:1 on white)
  static const Color inkMuted = Color(0xFF64748B);

  // Dark Mode Surfaces
  static const Color canvasDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF131C31);
  static const Color surfaceDarkElevated = Color(0xFF1B2742);
  static const Color borderDark = Color(0xFF263554);
  static const Color primaryBlueLight = Color(0xFF7AA7FF);

  // Semantic Status
  static const Color success = Color(0xFF15803D);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFB91C1C);
  static const Color errorContainer = Color(0xFFFEE2E2);
}
