import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/section_header.dart';
import 'settings_screen.dart';
import 'skills_screen.dart';

/// Profile destination: account status, career context, and quick links
/// to Skills and Settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onLoggedOut});

  final VoidCallback? onLoggedOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final auth = AppStateScope.of(context).auth;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ResponsiveContent(
          child: ListenableBuilder(
            listenable: auth,
            builder: (context, _) {
              final user = auth.user;
              return ListView(
                padding: AppSpacing.pagePadding(context),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colors.primaryContainer,
                            child: Icon(
                              Icons.person_rounded,
                              size: 28,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'WinTrack Member',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  user?.email ?? 'Sign in to sync your profile',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'Workspace'),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.local_offer_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Skills library'),
                          subtitle: const Text(
                            'Manage built-in and custom skill tags',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SkillsScreen(),
                            ),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Icon(
                            Icons.settings_outlined,
                            color: colors.primary,
                          ),
                          title: const Text('Settings & privacy'),
                          subtitle: const Text(
                            'Notifications, sharing links and account controls',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (auth.isAuthenticated) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await auth.logout();
                        onLoggedOut?.call();
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Log Out'),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
