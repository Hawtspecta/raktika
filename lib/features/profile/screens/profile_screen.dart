import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/data/user_profile.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// Screen 9: Profile — rebuilt natively from Stitch layout.
/// Shows "Concept demo" badge, name, email, log out, delete my data, delete account.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'A';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<bool> _confirmDialog(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title, style: AvvareTextStyles.title),
        content: Text(body, style: AvvareTextStyles.caption),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: AvvareTextStyles.label.copyWith(
                color: AvvareColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AvvareColors.primary,
              foregroundColor: AvvareColors.onPrimary,
              minimumSize: const Size(96, AvvareSpacing.minTapTarget),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<bool> _reauthenticateDialog(
    BuildContext context,
    WidgetRef ref,
    String email,
  ) async {
    final repo = ref.read(profileRepositoryProvider);

    if (!repo.isPasswordUser) {
      final confirm = await _confirmDialog(
        context,
        title: 'Confirm your identity',
        body:
            'For your privacy, please sign in with Google again before permanently deleting your account.',
        confirmLabel: 'Continue with Google',
      );
      if (!confirm) return false;
      try {
        return await repo.reauthenticateWithGoogle();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(readableAuthError(e))),
          );
        }
        return false;
      }
    }

    final passwordController = TextEditingController();
    String? err;
    bool busy = false;

    final reauthed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Confirm password', style: AvvareTextStyles.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'For your privacy, enter your password to confirm account deletion.',
                style: AvvareTextStyles.caption,
              ),
              const SizedBox(height: AvvareSpacing.lg),
              AvvareTextField(
                label: 'Password',
                controller: passwordController,
                obscureText: true,
                hintText: 'Your password',
              ),
              if (err != null) ...[
                const SizedBox(height: AvvareSpacing.md),
                AvvareErrorBanner(message: err!),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: AvvareTextStyles.label.copyWith(
                  color: AvvareColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (passwordController.text.isEmpty) {
                        setDialogState(
                          () => err = 'Please enter your password.',
                        );
                        return;
                      }
                      setDialogState(() {
                        busy = true;
                        err = null;
                      });
                      try {
                        await repo.reauthenticateWithPassword(
                          email: email,
                          password: passwordController.text,
                        );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      } catch (e) {
                        setDialogState(() {
                          busy = false;
                          err = readableAuthError(e);
                        });
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AvvareColors.primary,
                foregroundColor: AvvareColors.onPrimary,
                minimumSize: const Size(96, AvvareSpacing.minTapTarget),
              ),
              child: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AvvareColors.onPrimary,
                      ),
                    )
                  : const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
    passwordController.dispose();
    return reauthed ?? false;
  }

  Future<void> _handleDeleteData(BuildContext context, WidgetRef ref) async {
    final confirmed = await _confirmDialog(
      context,
      title: 'Delete all demo data?',
      body:
          'This removes your saved consent record and all simulated test history entries from Firestore. Your login account stays active.',
      confirmLabel: 'Delete data',
    );
    if (!confirmed) return;

    final ok = await ref.read(profileControllerProvider.notifier).deleteMyData();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your demo data has been deleted.')),
      );
    }
  }

  Future<void> _handleDeleteAccount(
    BuildContext context,
    WidgetRef ref,
    String email,
  ) async {
    final confirmed = await _confirmDialog(
      context,
      title: 'Delete account permanently?',
      body:
          'This deletes all of your simulated test history, your profile document, and your login account. This cannot be undone.',
      confirmLabel: 'Delete account',
    );
    if (!confirmed) return;

    final controller = ref.read(profileControllerProvider.notifier);
    final outcome = await controller.deleteAccount();
    if (!context.mounted) return;

    if (outcome == DeleteAccountOutcome.requiresRecentLogin) {
      final reauthed = await _reauthenticateDialog(context, ref, email);
      if (reauthed && context.mounted) {
        controller.clearError();
        await controller.deleteAccount();
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileStreamProvider);
    final authUser = ref.watch(authStateChangesProvider).asData?.value;
    final profileAction = ref.watch(profileControllerProvider);
    final isBusy = profileAction.isLoading;
    final actionError =
        profileAction.hasError ? profileAction.error.toString() : null;

    final profile = profileAsync.asData?.value;
    final name = (profile?.displayName.isNotEmpty ?? false)
        ? profile!.displayName
        : (authUser?.displayName?.isNotEmpty ?? false)
            ? authUser!.displayName!
            : 'Avvare user';
    final email = profile?.email.isNotEmpty ?? false
        ? profile!.email
        : (authUser?.email ?? '');

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: AvvarePageContainer(
            maxWidth: 680,
            padding: const EdgeInsets.fromLTRB(
              AvvareSpacing.screenPadding,
              AvvareSpacing.xxl,
              AvvareSpacing.screenPadding,
              AvvareSpacing.xxl,
            ),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Profile', style: AvvareTextStyles.display),
                  const AvvareConceptBadge(),
                ],
              ),
              const SizedBox(height: AvvareSpacing.xl),
              AvvareCard(
                color: AvvareColors.surfaceRose,
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AvvareColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _initials(name),
                        style: AvvareTextStyles.button,
                      ),
                    ),
                    const SizedBox(width: AvvareSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: AvvareTextStyles.cardTitle),
                          const SizedBox(height: AvvareSpacing.xs),
                          Text(email, style: AvvareTextStyles.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AvvareSpacing.xl),
              Text('Privacy & data', style: AvvareTextStyles.bodyStrong),
              const SizedBox(height: AvvareSpacing.sm),
              AvvareCard(
                color: AvvareColors.surface,
                borderColor: AvvareColors.border,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      color: AvvareColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: AvvareSpacing.md),
                    Expanded(
                      child: Text(
                        'Your simulated entries are private to your account. Strip photos stay on this device and are never uploaded. You can delete your data or account at any time.',
                        style: AvvareTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
              if (actionError != null) ...[
                const SizedBox(height: AvvareSpacing.lg),
                AvvareErrorBanner(message: actionError),
              ],
              const SizedBox(height: AvvareSpacing.xl),
              AvvareSecondaryButton(
                label: 'Log out',
                borderColor: AvvareColors.border,
                textColor: AvvareColors.text,
                onPressed: isBusy
                    ? null
                    : () =>
                        ref.read(authControllerProvider.notifier).signOut(),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AvvareSpacing.xl),
                child: Divider(),
              ),
              Text(
                'Manage your data',
                style: AvvareTextStyles.bodyStrong.copyWith(
                  color: AvvareColors.primary,
                ),
              ),
              const SizedBox(height: AvvareSpacing.md),
              AvvareSecondaryButton(
                label: 'Delete my data',
                onPressed: isBusy ? null : () => _handleDeleteData(context, ref),
              ),
              const SizedBox(height: AvvareSpacing.md),
              AvvarePrimaryButton(
                label: 'Delete account',
                isLoading: isBusy,
                onPressed: isBusy
                    ? null
                    : () => _handleDeleteAccount(context, ref, email),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
