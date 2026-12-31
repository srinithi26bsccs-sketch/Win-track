import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_spacing.dart';
import '../widgets/responsive_scaffold.dart';

/// Secure registration screen with name, email, password, confirmation,
/// and post-signup email verification.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegistrationComplete,
  });

  final VoidCallback onRegistrationComplete;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _codeController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _awaitingVerification = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = AppStateScope.of(context).auth;
    final ok = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      confirmPassword: _confirmController.text,
    );

    if (ok && mounted) {
      setState(() => _awaitingVerification = true);
    }
  }

  Future<void> _submitVerification() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    final auth = AppStateScope.of(context).auth;
    final ok = await auth.verifyEmail(
      email: _emailController.text.trim(),
      code: code,
    );

    if (ok && mounted) {
      widget.onRegistrationComplete();
    }
  }

  Future<void> _resendCode() async {
    final auth = AppStateScope.of(context).auth;
    await auth.resendVerification(email: _emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final auth = AppStateScope.of(context).auth;

    return Scaffold(
      appBar: AppBar(
        title: Text(_awaitingVerification ? 'Verify Email' : 'Create Account'),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 480,
          child: ListenableBuilder(
            listenable: auth,
            builder: (context, _) {
              return SingleChildScrollView(
                padding: AppSpacing.pagePadding(context),
                child: _awaitingVerification
                    ? _buildVerificationView(theme, colors, auth)
                    : _buildRegistrationForm(theme, colors, auth),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRegistrationForm(
    ThemeData theme,
    ColorScheme colors,
    dynamic auth,
  ) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Join WinTrack', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Create your account to record achievements and verify proof.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (auth.errorMessage != null) ...[
            _ErrorBanner(message: auth.errorMessage as String),
            const SizedBox(height: AppSpacing.lg),
          ],
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Enter your full name (at least 2 characters).';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              final v = value?.trim() ?? '';
              if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Password',
              helperText: 'At least 8 characters with a letter and a number.',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              final v = value ?? '';
              if (v.length < 8 ||
                  !RegExp(r'[A-Za-z]').hasMatch(v) ||
                  !RegExp(r'\d').hasMatch(v)) {
                return 'Use 8+ chars with at least one letter and one number.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _confirmController,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Confirm password',
              prefixIcon: const Icon(Icons.lock_reset_rounded),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value != _passwordController.text) {
                return 'Passwords do not match.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: auth.isLoading ? null : _submitRegistration,
            child: Text(auth.isLoading ? 'Creating account...' : 'Create Account'),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationView(
    ThemeData theme,
    ColorScheme colors,
    dynamic auth,
  ) {
    final devCode = auth.devVerificationCode as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Check your email',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Enter the 6-digit verification code sent to ${_emailController.text.trim()}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              if (devCode != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Dev preview code: $devCode',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (auth.errorMessage != null) ...[
          _ErrorBanner(message: auth.errorMessage as String),
          const SizedBox(height: AppSpacing.lg),
        ],
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Verification code',
            hintText: '6-digit code',
            prefixIcon: Icon(Icons.verified_user_outlined),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: auth.isLoading ? null : _submitVerification,
          child: Text(auth.isLoading ? 'Verifying...' : 'Verify Email'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: auth.isLoading ? null : _resendCode,
          child: const Text('Resend verification code'),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: colors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
