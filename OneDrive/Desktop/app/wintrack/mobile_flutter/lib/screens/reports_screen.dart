import 'package:material_ui/material_ui.dart';

import '../widgets/coming_soon_view.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: const ComingSoonView(
        icon: Icons.assessment_outlined,
        title: 'Reports & summaries',
        message:
            'Quarterly appraisal drafts and resume highlight bullets will be '
            'generated only from your saved achievements — never invented. '
            'Quarter selection, generators and PDF export arrive in Commits 18–21.',
        commitLabel: 'Commits 18–21',
      ),
    );
  }
}
