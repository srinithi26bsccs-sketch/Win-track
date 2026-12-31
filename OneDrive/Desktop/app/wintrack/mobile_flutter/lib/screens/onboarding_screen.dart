import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.badge,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String badge;
  final String title;
  final String description;
}

/// Skippable four-step onboarding tour covering WinTrack's core workflow:
/// achievement records, proof attachments, skill tags, and career outputs.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
    this.onCreateAccount,
    this.onLogin,
  });

  final VoidCallback onComplete;
  final VoidCallback? onCreateAccount;
  final VoidCallback? onLogin;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      icon: Icons.emoji_events_rounded,
      badge: '01 · ACHIEVEMENT RECORDS',
      title: 'Capture every milestone',
      description:
          'Log academic, technical, leadership, and work accomplishments with '
          'dates, organizations, and measurable outcomes as they happen.',
    ),
    _OnboardingPageData(
      icon: Icons.folder_copy_rounded,
      badge: '02 · PROOF ATTACHMENTS',
      title: 'Back wins with real evidence',
      description:
          'Attach certificates, screenshots, performance feedback, and PDFs '
          'to each record so your proof stays organized and ready.',
    ),
    _OnboardingPageData(
      icon: Icons.local_offer_rounded,
      badge: '03 · SKILL TAGS',
      title: 'Tag skills & track growth',
      description:
          'Connect every achievement to built-in or custom skill tags to see '
          'strengths across quarters, projects, and roles.',
    ),
    _OnboardingPageData(
      icon: Icons.assessment_rounded,
      badge: '04 · CAREER OUTPUTS',
      title: 'Generate appraisals & resumes',
      description:
          'Turn your verified achievements into quarterly appraisal drafts '
          'and crisp resume bullet points—never invented, always grounded.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 640,
          child: Padding(
            padding: AppSpacing.pagePadding(context),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_currentPage + 1} / ${_pages.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onComplete,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  page.icon,
                                  size: 46,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              Chip(label: Text(page.badge)),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                page.title,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                page.description,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        width: i == _currentPage ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _currentPage
                              ? colors.primary
                              : colors.outline,
                          borderRadius: BorderRadius.circular(AppSpacing.xs),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                if (isLast &&
                    widget.onCreateAccount != null &&
                    widget.onLogin != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: widget.onCreateAccount,
                      child: const Text('Create Account'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: widget.onLogin,
                      child: const Text('Login'),
                    ),
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _nextPage,
                      child: Text(isLast ? 'Get Started' : 'Next'),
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
