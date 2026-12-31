import 'package:material_ui/material_ui.dart';

/// Shared empty/placeholder state for feature tabs that are not built yet.
///
/// Keeps the shell honest: every destination is reachable and shows what is
/// coming, instead of a blank screen or fake data.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.commitLabel,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? commitLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42, color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (commitLabel != null) ...[
              const SizedBox(height: 18),
              Chip(
                avatar: const Icon(Icons.construction, size: 16),
                label: Text(commitLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
