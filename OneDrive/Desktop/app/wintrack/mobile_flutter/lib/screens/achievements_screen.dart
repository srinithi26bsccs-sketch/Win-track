import 'package:material_ui/material_ui.dart';

import '../widgets/coming_soon_view.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: const ComingSoonView(
        icon: Icons.emoji_events_outlined,
        title: 'No achievements yet',
        message:
            'Record academic, technical and professional wins with dates, '
            'categories, measurable outcomes, skills and evidence. Create, '
            'edit, archive and delete flows arrive in Commits 09–12.',
        commitLabel: 'Commits 09–12',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: null,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
