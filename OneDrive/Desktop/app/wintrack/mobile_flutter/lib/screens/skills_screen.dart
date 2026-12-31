import 'package:material_ui/material_ui.dart';

import '../widgets/coming_soon_view.dart';

class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skills')),
      body: const ComingSoonView(
        icon: Icons.local_offer_outlined,
        title: 'Skill library',
        message:
            'Browse built-in skills such as programming, communication, '
            'leadership, teamwork, research and problem solving. Add custom '
            'skills and tag achievements in Commit 15.',
        commitLabel: 'Commit 15',
      ),
    );
  }
}
