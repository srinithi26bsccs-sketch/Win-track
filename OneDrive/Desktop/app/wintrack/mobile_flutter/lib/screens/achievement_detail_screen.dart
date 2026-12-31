import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';
import 'add_achievement_screen.dart';

/// Displays full achievement details with Edit, Archive, and Delete actions.
class AchievementDetailScreen extends StatelessWidget {
  const AchievementDetailScreen({
    super.key,
    required this.achievementId,
  });

  final String achievementId;

  Future<void> _edit(BuildContext context, Achievement item) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddAchievementScreen(initialAchievement: item),
      ),
    );
    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Achievement updated.')),
      );
    }
  }

  Future<void> _confirmArchive(BuildContext context, Achievement item) async {
    final archiving = !item.isArchived;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(archiving ? 'Archive achievement?' : 'Restore achievement?'),
        content: Text(
          archiving
              ? 'This hides "${item.title}" from your active list. You can restore it anytime.'
              : 'Restore "${item.title}" to your active achievements list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(archiving ? 'Archive' : 'Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final ok =
        await AppStateScope.of(context).achievements.toggleArchive(item);
    if (ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            archiving ? 'Achievement archived.' : 'Achievement restored.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Achievement item) async {
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete achievement?'),
        content: Text(
          'Permanently delete "${item.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final ok =
        await AppStateScope.of(context).achievements.removeAchievement(item.id);
    if (ok && context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Achievement deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final provider = AppStateScope.of(context).achievements;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final item = provider.findById(achievementId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Achievement')),
            body: const Center(child: Text('Achievement not found.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Achievement Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => _edit(context, item),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: item.isArchived ? 'Restore' : 'Archive',
                onPressed: () => _confirmArchive(context, item),
                icon: Icon(
                  item.isArchived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () => _confirmDelete(context, item),
                icon: Icon(Icons.delete_outline_rounded, color: colors.error),
              ),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContent(
              maxWidth: 720,
              child: ListView(
                padding: AppSpacing.pagePadding(context),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Chip(label: Text(item.category.label)),
                              if (item.isArchived)
                                const Chip(label: Text('Archived')),
                              Text(
                                item.achievedOn,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            item.title,
                            style: theme.textTheme.headlineSmall,
                          ),
                          if (item.organization.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              item.organization,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (item.description.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              item.description,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (item.outcomes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Measurable Outcomes',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              item.outcomes,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (item.skills.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Skills', style: theme.textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                for (final skill in item.skills)
                                  Chip(label: Text(skill)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _edit(context, item),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _confirmArchive(context, item),
                        icon: Icon(
                          item.isArchived
                              ? Icons.unarchive_outlined
                              : Icons.archive_outlined,
                        ),
                        label: Text(item.isArchived ? 'Restore' : 'Archive'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                        ),
                        onPressed: () => _confirmDelete(context, item),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
