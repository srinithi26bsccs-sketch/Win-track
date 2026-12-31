import 'package:material_ui/material_ui.dart';

import '../widgets/coming_soon_view.dart';

class EvidenceScreen extends StatelessWidget {
  const EvidenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evidence Vault')),
      body: const ComingSoonView(
        icon: Icons.folder_copy_outlined,
        title: 'Evidence Vault is empty',
        message:
            'Upload screenshots, certificates, feedback documents and PDFs as '
            'proof. Files are validated on device and server, stored securely, '
            'and linked to achievements. Upload and vault arrive in Commits 13–14.',
        commitLabel: 'Commits 13–14',
      ),
    );
  }
}
