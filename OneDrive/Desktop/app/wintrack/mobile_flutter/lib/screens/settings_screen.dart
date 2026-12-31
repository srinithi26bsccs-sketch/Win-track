import 'package:material_ui/material_ui.dart';

import '../widgets/coming_soon_view.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const ComingSoonView(
        icon: Icons.settings_outlined,
        title: 'Settings & account controls',
        message:
            'Manage profile, notifications, privacy sharing, sessions and '
            'account deletion. Secure settings endpoints arrive in Commit 26.',
        commitLabel: 'Commit 26',
      ),
    );
  }
}
