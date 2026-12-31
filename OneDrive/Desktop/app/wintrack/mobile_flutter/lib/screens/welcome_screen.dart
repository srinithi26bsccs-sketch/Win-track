import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/wintrack_logo.dart';
import 'onboarding_screen.dart';

/// Entry welcome screen introducing WinTrack and offering Create Account,
/// Login, Quick Tour (skippable onboarding), and Skip to App actions.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onCreateAccount,
    required this.onLogin,
    required this.onSkipToApp,
  });

  final VoidCallback onCreateAccount;
  final VoidCallback onLogin;
  final VoidCallback onSkipToApp;

  void _openOnboarding(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingScreen(
          onComplete: () {
            Navigator.of(context).pop();
            onSkipToApp();
          },
          onCreateAccount: () {
            Navigator.of(context).pop();
            onCreateAccount();
          },
          onLogin: () {
            Navigator.of(context).pop();
            onLogin();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 560,
          child: SingleChildScrollView(
            padding: AppSpacing.pagePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const WinTrackLogo(size: 40),
                    TextButton(
                      onPressed: onSkipToApp,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxxl),
                Text(
                  'Track every win.\nProve your impact.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 32,
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Your structured career achievement log for students and '
                  'professionals.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Column(
                      children: [
                        _PillarTile(
                          icon: Icons.emoji_events_outlined,
                          title: 'Achievement records',
                          subtitle: 'Dates, categories, organizations & outcomes',
                        ),
                        Divider(),
                        _PillarTile(
                          icon: Icons.folder_copy_outlined,
                          title: 'Proof attachments',
                          subtitle: 'Certificates, screenshots & review notes',
                        ),
                        Divider(),
                        _PillarTile(
                          icon: Icons.local_offer_outlined,
                          title: 'Skill tags',
                          subtitle: 'Built-in & custom skills mapped to each win',
                        ),
                        Divider(),
                        _PillarTile(
                          icon: Icons.assessment_outlined,
                          title: 'Career outputs',
                          subtitle: 'Quarterly appraisals & resume highlights',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onCreateAccount,
                    child: const Text('Create Account'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onLogin,
                    child: const Text('Login'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: TextButton.icon(
                    onPressed: () => _openOnboarding(context),
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Take a quick tour'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillarTile extends StatelessWidget {
  const _PillarTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Icon(icon, color: colors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }
}
