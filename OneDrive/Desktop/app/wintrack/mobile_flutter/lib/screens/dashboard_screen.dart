import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/hero_banner_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Home overview screen displaying live state counts and quick navigation.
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

    return SafeArea(
      child: ListenableBuilder(
        listenable: achievements,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Text(
                'WinTrack',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Career achievement log',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              HeroBannerCard(
                eyebrow: 'RECORD · PROVE · PRESENT',
                headline:
                    'Log accomplishments, attach proof, and generate appraisal summaries.',
                primaryLabel: 'Add achievement',
                primaryIcon: Icons.add,
                onPrimaryPressed: onOpenAchievements,
                secondaryLabel: 'View reports',
                secondaryIcon: Icons.assessment_outlined,
                onSecondaryPressed: onOpenReports,
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Your snapshot'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Achievements',
                      value: '${achievements.totalCount}',
                      icon: Icons.emoji_events_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: StatCard(
                      label: 'Evidence',
                      value: '0',
                      icon: Icons.attach_file,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Skills',
                      value: '0',
                      icon: Icons.local_offer_outlined,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Reports',
                      value: '0',
                      icon: Icons.assessment_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _NextStepsCard(onOpenAchievements: onOpenAchievements),
            ],
          );
        },
      ),
    );
  }
}

class _NextStepsCard extends StatelessWidget {
  const _NextStepsCard({required this.onOpenAchievements});

  final VoidCallback onOpenAchievements;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.flag_outlined),
              title: Text('Architecture ready'),
              subtitle: Text(
                'Models, services, state providers and reusable widgets are organized.',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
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
