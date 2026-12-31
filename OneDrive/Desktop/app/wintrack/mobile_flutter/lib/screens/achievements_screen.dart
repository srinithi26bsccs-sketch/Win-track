import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/achievement_card.dart';
import '../widgets/responsive_scaffold.dart';
import 'achievement_detail_screen.dart';
import 'add_achievement_screen.dart';

/// Displays the user's logged achievements and navigates to detail/create flows.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  Future<void> _openAddAchievement(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AddAchievementScreen(),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Achievement saved.')),
      );
    }
  }

  void _openDetail(BuildContext context, String achievementId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AchievementDetailScreen(achievementId: achievementId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final achievements = AppStateScope.of(context).achievements;

    return ListenableBuilder(
      listenable: achievements,
      builder: (context, _) {
        final items = achievements.filteredItems;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Achievements'),
            actions: [
              FilterChip(
                label: const Text('Archived'),
                selected: achievements.showArchived,
                onSelected: achievements.setShowArchived,
              ),
              const SizedBox(width: AppSpacing.md),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContent(
              child: achievements.isLoading && items.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            padding: AppSpacing.pagePadding(context),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.xxxl),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding:
                                          const EdgeInsets.all(AppSpacing.xl),
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.emoji_events_outlined,
                                        size: 40,
                                        color: colors.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                    Text(
                                      'No achievements yet',
                                      style: theme.textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'Record academic, technical, and work wins '
                                      'with dates, skills, and measurable outcomes.',
                                      textAlign: TextAlign.center,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                    FilledButton.icon(
                                      onPressed: () =>
                                          _openAddAchievement(context),
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('Add Achievement'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: AppSpacing.pagePadding(context),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return AchievementCard(
                              achievement: item,
                              onTap: () => _openDetail(context, item.id),
                            );
                          },
                        ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddAchievement(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add'),
          ),
        );
      },
    );
  }
}
