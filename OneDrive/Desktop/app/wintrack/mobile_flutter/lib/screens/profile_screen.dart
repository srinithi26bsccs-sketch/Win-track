import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/section_header.dart';
import 'settings_screen.dart';
import 'skills_screen.dart';

/// Profile destination: account status, Student/Professional details form
/// synced via Node.js, and quick links to Skills and Settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onLoggedOut});

  final VoidCallback? onLoggedOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _headlineController = TextEditingController();
  final _organizationController = TextEditingController();
  final _roleController = TextEditingController();
  final _locationController = TextEditingController();
  final _periodController = TextEditingController();
  final _bioController = TextEditingController();

  ProfileRoleType _roleType = ProfileRoleType.student;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final profile = AppStateScope.of(context).profile.profile;
      _applyProfile(profile);
    }
  }

  void _applyProfile(UserProfile profile) {
    _roleType = profile.roleType;
    _headlineController.text = profile.headline;
    _organizationController.text = profile.organization;
    _roleController.text = profile.departmentOrRole;
    _locationController.text = profile.location;
    _periodController.text = profile.graduationOrExperience;
    _bioController.text = profile.bio;
  }

  @override
  void dispose() {
    _headlineController.dispose();
    _organizationController.dispose();
    _roleController.dispose();
    _locationController.dispose();
    _periodController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final profileProvider = AppStateScope.of(context).profile;
    final updated = UserProfile(
      roleType: _roleType,
      headline: _headlineController.text.trim(),
      organization: _organizationController.text.trim(),
      departmentOrRole: _roleController.text.trim(),
      location: _locationController.text.trim(),
      graduationOrExperience: _periodController.text.trim(),
      bio: _bioController.text.trim(),
    );

    final ok = await profileProvider.saveProfile(updated);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Profile saved.'
              : (profileProvider.errorMessage ?? 'Could not save profile.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appState = AppStateScope.of(context);
    final auth = appState.auth;
    final profileProvider = appState.profile;
    final isStudent = _roleType == ProfileRoleType.student;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ResponsiveContent(
          child: ListenableBuilder(
            listenable: Listenable.merge([auth, profileProvider]),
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
                  const SectionHeader(title: 'Career details'),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<ProfileRoleType>(
                            segments: const [
                              ButtonSegment(
                                value: ProfileRoleType.student,
                                icon: Icon(Icons.school_outlined),
                                label: Text('Student'),
                              ),
                              ButtonSegment(
                                value: ProfileRoleType.professional,
                                icon: Icon(Icons.work_outline_rounded),
                                label: Text('Professional'),
                              ),
                            ],
                            selected: {_roleType},
                            onSelectionChanged: (selection) {
                              setState(() => _roleType = selection.first);
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextField(
                            controller: _headlineController,
                            decoration: InputDecoration(
                              labelText: isStudent
                                  ? 'Academic headline'
                                  : 'Professional headline',
                              hintText: isStudent
                                  ? 'e.g. B.Sc. Computer Science Student'
                                  : 'e.g. Senior Flutter Engineer',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _organizationController,
                            decoration: InputDecoration(
                              labelText: isStudent
                                  ? 'University / Institution'
                                  : 'Company / Organization',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _roleController,
                            decoration: InputDecoration(
                              labelText: isStudent
                                  ? 'Degree / Major'
                                  : 'Job Title / Department',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _locationController,
                                  decoration: const InputDecoration(
                                    labelText: 'Location',
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: TextField(
                                  controller: _periodController,
                                  decoration: InputDecoration(
                                    labelText: isStudent
                                        ? 'Graduation year'
                                        : 'Experience',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _bioController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Summary / Bio',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          FilledButton.icon(
                            onPressed:
                                profileProvider.isSaving ? null : _saveProfile,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              profileProvider.isSaving
                                  ? 'Saving...'
                                  : 'Save Profile',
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
                        profileProvider.clear();
                        widget.onLoggedOut?.call();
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
