import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/router_guard.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../providers/auth_providers.dart';

/// Screen 2: Sign up / Log in — rebuilt natively from Stitch layout.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.initialSignUp = false});

  final bool initialSignUp;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late bool _isSignUp;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (trimmed.isEmpty || !emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address (for example, name@domain.in).';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    ref.read(authControllerProvider.notifier).clearError();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final controller = ref.read(authControllerProvider.notifier);
    if (_isSignUp) {
      await controller.signUpWithEmail(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      await controller.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    FocusScope.of(context).unfocus();
    ref.read(authControllerProvider.notifier).clearError();
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    String? dialogError;
    bool sending = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Reset password',
                style: AvvareTextStyles.title,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your account email and we will send a reset link.',
                    style: AvvareTextStyles.caption,
                  ),
                  const SizedBox(height: AvvareSpacing.lg),
                  AvvareTextField(
                    label: 'Email address',
                    controller: resetEmailController,
                    hintText: 'you@domain.in',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: AvvareSpacing.md),
                    AvvareErrorBanner(message: dialogError!),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      sending ? null : () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancel',
                    style: AvvareTextStyles.label.copyWith(
                      color: AvvareColors.textSecondary,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: sending
                      ? null
                      : () async {
                          final validation =
                              _validateEmail(resetEmailController.text);
                          if (validation != null) {
                            setDialogState(() => dialogError = validation);
                            return;
                          }
                          setDialogState(() {
                            sending = true;
                            dialogError = null;
                          });
                          final err = await ref
                              .read(authControllerProvider.notifier)
                              .sendPasswordReset(resetEmailController.text);
                          if (!context.mounted) return;
                          if (err != null) {
                            setDialogState(() {
                              sending = false;
                              dialogError = err;
                            });
                            return;
                          }
                          if (!dialogContext.mounted) return;
                          Navigator.of(dialogContext).pop();
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'If an account exists for that email, a reset link has been sent.',
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AvvareColors.primary,
                    foregroundColor: AvvareColors.onPrimary,
                    minimumSize: const Size(96, AvvareSpacing.minTapTarget),
                  ),
                  child: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AvvareColors.onPrimary,
                          ),
                        )
                      : const Text('Send link'),
                ),
              ],
            );
          },
        );
      },
    );

    resetEmailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final errorMessage =
        authState.hasError ? authState.error.toString() : null;

    final isDesktop = AvvareBreakpoints.isDesktop(context);

    final formContent = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isDesktop) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: AvvareBackButton(
                tooltip: 'Go back to welcome',
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AvvareRoutes.welcome);
                  }
                },
              ),
            ),
            const SizedBox(height: AvvareSpacing.lg),
          ],
          Text(
            _isSignUp ? 'Create your account' : 'Sign in to Avvare',
            style: AvvareTextStyles.display,
          ),
          const SizedBox(height: AvvareSpacing.sm),
          Text(
            'Your demo test history stays private to your account.',
            style: AvvareTextStyles.body,
          ),
          const SizedBox(height: AvvareSpacing.xxl),
          if (errorMessage != null) ...[
            AvvareErrorBanner(message: errorMessage),
            const SizedBox(height: AvvareSpacing.lg),
          ],
          if (_isSignUp) ...[
            AvvareTextField(
              label: 'Name',
              controller: _nameController,
              hintText: 'Your first name',
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: (val) {
                if (_isSignUp && (val?.trim().isEmpty ?? true)) {
                  return 'Please enter your name.';
                }
                return null;
              },
            ),
            const SizedBox(height: AvvareSpacing.lg),
          ],
          AvvareTextField(
            label: 'Email address',
            controller: _emailController,
            hintText: 'you@domain.in',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: _validateEmail,
          ),
          const SizedBox(height: AvvareSpacing.lg),
          AvvareTextField(
            label: 'Password',
            controller: _passwordController,
            hintText: _isSignUp
                ? 'Create a password (6+ characters)'
                : 'Enter your password',
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: [
              _isSignUp ? AutofillHints.newPassword : AutofillHints.password,
            ],
            validator: _validatePassword,
            trailingLabel: _isSignUp
                ? null
                : TextButton(
                    onPressed: isLoading ? null : _showForgotPasswordDialog,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(
                        AvvareSpacing.minTapTarget,
                        AvvareSpacing.minTapTarget,
                      ),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    child: Text(
                      'Forgot password?',
                      style: AvvareTextStyles.label.copyWith(
                        color: AvvareColors.primary,
                      ),
                    ),
                  ),
            suffixIcon: IconButton(
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AvvareColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AvvareSpacing.xl),
          AvvarePrimaryButton(
            label: _isSignUp ? 'Create account' : 'Continue',
            isLoading: isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: AvvareSpacing.lg),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AvvareSpacing.md,
                ),
                child: Text('or', style: AvvareTextStyles.caption),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: AvvareSpacing.lg),
          AvvareSecondaryButton(
            label: 'Continue with Google',
            borderColor: AvvareColors.border,
            textColor: AvvareColors.text,
            icon: const Icon(
              Icons.g_mobiledata_rounded,
              size: 26,
              color: AvvareColors.primary,
            ),
            onPressed: isLoading ? null : _handleGoogleSignIn,
          ),
          const SizedBox(height: AvvareSpacing.xl),
          Center(
            child: TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      ref.read(authControllerProvider.notifier).clearError();
                      setState(() => _isSignUp = !_isSignUp);
                    },
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AvvareSpacing.minTapTarget,
                  AvvareSpacing.minTapTarget,
                ),
              ),
              child: Text(
                _isSignUp
                    ? 'Already have an account? Log in'
                    : 'New to Avvare? Create an account',
                textAlign: TextAlign.center,
                style: AvvareTextStyles.label.copyWith(
                  color: AvvareColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: AvvarePageContainer(
            maxWidth: isDesktop ? 1040 : 520,
            padding: EdgeInsets.symmetric(
              horizontal: AvvareSpacing.screenPadding,
              vertical:
                  isDesktop ? AvvareSpacing.xxxl : AvvareSpacing.screenPadding,
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(
                          padding:
                              const EdgeInsets.only(right: AvvareSpacing.xxxl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AvvareBackButton(
                                tooltip: 'Go back to welcome',
                                onPressed: () {
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go(AvvareRoutes.welcome);
                                  }
                                },
                              ),
                              const SizedBox(height: AvvareSpacing.lg),
                              const AvvareConceptBadge(),
                              const SizedBox(height: AvvareSpacing.lg),
                              const AvvareSectionHeader(
                                eyebrow: 'Meet Avvare',
                                title: AvvareConstants.appName,
                                subtitle:
                                    'A calm, private walkthrough for at-home urine hormone screening. Sign in to keep your simulated test history in your own account.',
                                centered: false,
                              ),
                              const SizedBox(height: AvvareSpacing.xl),
                              const AvvareDisclaimerCard(),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: AvvareCard(
                          color: AvvareColors.surface,
                          borderColor: AvvareColors.border,
                          padding: const EdgeInsets.all(AvvareSpacing.xxl),
                          child: formContent,
                        ),
                      ),
                    ],
                  )
                : formContent,
          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
