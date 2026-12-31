import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/hero_banner_card.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/wintrack_logo.dart';

/// Home overview screen displaying live state counts and responsive layout.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenAchievements,
    required this.onOpenReports,
  });

  final VoidCallback onOpenAchievements;
  final VoidCallback onOpenReports;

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
            final statCards = <Widget>[
              StatCard(
                label: 'Achievements',
                value: '${achievements.totalCount}',
                icon: Icons.emoji_events_outlined,
              ),
              const StatCard(
                label: 'Evidence',
                value: '0',
                icon: Icons.attach_file_rounded,
              ),
              const StatCard(
                label: 'Skills',
                value: '0',
                icon: Icons.local_offer_outlined,
              ),
              const StatCard(
                label: 'Reports',
                value: '0',
                icon: Icons.assessment_outlined,
              ),
            ];

            return ListView(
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
                        Text('WinTrack', style: theme.textTheme.headlineMedium),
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
                  onPrimaryPressed: onOpenAchievements,
                  secondaryLabel: 'View reports',
                  secondaryIcon: Icons.assessment_outlined,
                  onSecondaryPressed: onOpenReports,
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
                _NextStepsCard(onOpenAchievements: onOpenAchievements),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NextStepsCard extends StatelessWidget {
  const _NextStepsCard({required this.onOpenAchievements});

  final VoidCallback onOpenAchievements;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.flag_outlined, color: colors.primary),
              title: const Text('Blue-and-white design system active'),
              subtitle: const Text(
                'Material 3 typography, spacing, accessible contrast and responsive navigation.',
              ),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.emoji_events_outlined, color: colors.primary),
              title: const Text('Record your first achievement'),
              subtitle: const Text(
                'Title, date, category, skills, outcomes and evidence.',
              ),
              trailing: FilledButton(
                onPressed: onOpenAchievements,
                child: const Text('Open'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
