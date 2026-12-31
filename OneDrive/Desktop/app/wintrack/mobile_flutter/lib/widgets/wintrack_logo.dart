import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Blue-and-white WinTrack emblem and optional wordmark.
class WinTrackLogo extends StatelessWidget {
  const WinTrackLogo({
    super.key,
    this.showWordmark = true,
    this.size = 36,
  });

  final bool showWordmark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Icon(
            Icons.emoji_events_rounded,
            color: colors.onPrimary,
            size: size * 0.56,
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: AppSpacing.md),
          Text(
            'WinTrack',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ],
    );
  }
}
