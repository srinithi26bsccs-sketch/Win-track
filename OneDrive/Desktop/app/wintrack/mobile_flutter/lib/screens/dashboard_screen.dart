import 'package:material_ui/material_ui.dart';

/// Commit 10 will replace the zero stats with real API data.
/// For the skeleton this is a static, clearly-labelled overview.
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

    return SafeArea(
      child: ListView(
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
          _HeroCard(
            onAdd: onOpenAchievements,
            onReports: onOpenReports,
          ),
          const SizedBox(height: 24),
          Text(
            'Your snapshot',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Achievements',
                  value: '0',
                  icon: Icons.emoji_events_outlined,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _StatCard(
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
                child: _StatCard(
                  label: 'Skills',
                  value: '0',
                  icon: Icons.local_offer_outlined,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _StatCard(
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
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onAdd, required this.onReports});

  final VoidCallback onAdd;
  final VoidCallback onReports;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RECORD · PROVE · PRESENT',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Log accomplishments, attach proof, and generate appraisal summaries.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colors.primary,
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add achievement'),
              ),
              OutlinedButton.icon(
                onPressed: onReports,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                icon: const Icon(Icons.assessment_outlined),
                label: const Text('View reports'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.flag_outlined),
              title: Text('Start with Commit 06'),
              subtitle: Text(
                'Authentication and profiles connect the app to the Node.js API.',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: const Text('Then record your first achievement'),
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
