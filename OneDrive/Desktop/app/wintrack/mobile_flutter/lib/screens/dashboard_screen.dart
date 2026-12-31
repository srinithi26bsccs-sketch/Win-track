import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/achievement_card.dart';
import '../widgets/hero_banner_card.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/wintrack_logo.dart';
import 'achievement_detail_screen.dart';
import 'add_achievement_screen.dart';

/// Home overview screen displaying live backend metrics, recent
/// accomplishments, empty states, and quick shortcuts.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenAchievements,
    required this.onOpenEvidence,
    required this.onOpenReports,
  });

  final VoidCallback onOpenAchievements;
  final VoidCallback onOpenEvidence;
  final VoidCallback onOpenReports;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      final state = AppStateScope.of(context);
      if (state.auth.isAuthenticated && state.achievements.items.isEmpty) {
        state.achievements.loadAchievements();
      }
    }
  }

  Future<void> _openAddAchievement() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AddAchievementScreen(),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Achievement saved.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final achievements = AppStateScope.of(context).achievements;
    final isCompact = AppSpacing.isCompact(context);

    return SafeArea(
      child: ResponsiveContent(
        child: ListenableBuilder(
          listenable: achievements,
          builder: (context, _) {
            final recent = achievements.recentAccomplishments;
            final statCards = <Widget>[
              StatCard(
                label: 'Achievements',
                value: '${achievements.totalCount}',
                icon: Icons.emoji_events_outlined,
              ),
              StatCard(
                label: 'With Evidence',
                value: '${achievements.recordsWithEvidenceCount}',
                icon: Icons.verified_outlined,
              ),
              StatCard(
                label: 'Skills',
                value: '${achievements.uniqueSkillsCount}',
                icon: Icons.local_offer_outlined,
              ),
              const StatCard(
                label: 'Reports',
                value: '0',
                icon: Icons.assessment_outlined,
              ),
            ];

            return RefreshIndicator(
              onRefresh: achievements.loadAchievements,
              child: ListView(
                padding: AppSpacing.pagePadding(context),
                children: [
                  Row(
                    children: [
                      if (isCompact) ...[
                        const WinTrackLogo(showWordmark: false, size: 40),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WinTrack',
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Career achievement log',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  HeroBannerCard(
                    eyebrow: 'RECORD · PROVE · PRESENT',
                    headline:
                        'Log accomplishments, attach proof, and generate appraisal summaries.',
                    primaryLabel: 'Add achievement',
                    primaryIcon: Icons.add_rounded,
                    onPrimaryPressed: _openAddAchievement,
                    secondaryLabel: 'View reports',
                    secondaryIcon: Icons.assessment_outlined,
                    onSecondaryPressed: widget.onOpenReports,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'Your snapshot'),
                  const SizedBox(height: AppSpacing.md),
                  if (isCompact) ...[
                    Row(
                      children: [
                        Expanded(child: statCards[0]),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: statCards[1]),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(child: statCards[2]),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: statCards[3]),
                      ],
                    ),
                  ] else
                    Row(
                      children: [
                        for (var i = 0; i < statCards.length; i++) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.md),
                          Expanded(child: statCards[i]),
                        ],
                      ],
                    ),
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'Quick shortcuts'),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Log Achievement'),
                        onPressed: _openAddAchievement,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.folder_copy_outlined, size: 18),
                        label: const Text('Evidence Vault'),
                        onPressed: widget.onOpenEvidence,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.assessment_outlined, size: 18),
                        label: const Text('Quarterly Reports'),
                        onPressed: widget.onOpenReports,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionHeader(
                    title: 'Recent accomplishments',
                    actionLabel: recent.isEmpty ? null : 'See all',
                    onActionPressed:
                        recent.isEmpty ? null : widget.onOpenAchievements,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (recent.isEmpty)
                    _EmptyAccomplishmentsCard(
                      onAddAchievement: _openAddAchievement,
                      onOpenEvidence: widget.onOpenEvidence,
                    )
                  else
                    for (var i = 0; i < recent.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      AchievementCard(
                        achievement: recent[i],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AchievementDetailScreen(
                              achievementId: recent[i].id,
                            ),
                          ),
                        ),
                      ),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyAccomplishmentsCard extends StatelessWidget {
  const _EmptyAccomplishmentsCard({
    required this.onAddAchievement,
    required this.onOpenEvidence,
  });

  final VoidCallback onAddAchievement;
  final VoidCallback onOpenEvidence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events_outlined, color: colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'No accomplishments recorded yet',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Start by logging a recent project, award, or milestone. You can '
              'attach proof and tag skills anytime.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: onAddAchievement,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Log your first win'),
                ),
                OutlinedButton.icon(
                  onPressed: onOpenEvidence,
                  icon: const Icon(Icons.folder_copy_outlined),
                  label: const Text('Open Evidence Vault'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
