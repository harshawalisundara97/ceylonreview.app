import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/auth_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/choice_row.dart';
import '../../widgets/ui/glass.dart';
import 'login_screen.dart';

/// Shown after the user follows a password-reset email link, which
/// establishes a temporary recovery session. Lets them set a new password
/// to finish the reset.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.onDone});

  /// Called once the password has been updated successfully.
  final VoidCallback onDone;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(authProvider.notifier);
      await auth.updatePassword(_password.text);
      // The recovery session is already a real, signed-in session — sync
      // authProvider so the app treats the user as signed in immediately,
      // instead of bouncing them to the login screen to sign in again.
      auth.refresh();
      if (mounted) widget.onDone();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldNotUpdatePassword);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    await ref.read(authProvider.notifier).signOut();
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final tokens = context.tokens;

    return Scaffold(
      body: CategoryGlow(
        alignment: const Alignment(0, -1),
        radius: 1.3,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.accent.withValues(alpha: 0.16),
                        border: Border.all(color: tokens.accentBright),
                      ),
                      child: Icon(Icons.lock_reset_rounded,
                          size: 34, color: tokens.accentBright),
                    ),
                    Text(l10n.setNewPassword,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.setNewPasswordBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: tokens.textSecondary)),
                    const SizedBox(height: AppSpacing.xl),
                    GlassPanel(
                      padding: const EdgeInsets.all(AppSpacing.xlg),
                      tint: AppColors.surfaceRaised.withValues(alpha: 0.72),
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PasswordField(
                                controller: _password,
                                label: l10n.newPassword,
                                enabled: !_busy,
                                textInputAction: TextInputAction.next,
                                validator: (v) => (v == null || v.length < 6)
                                    ? l10n.passwordMin6
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              PasswordField(
                                controller: _confirm,
                                label: l10n.confirmPassword,
                                enabled: !_busy,
                                textInputAction: TextInputAction.done,
                                validator: (v) => v != _password.text
                                    ? l10n.passwordsDontMatch
                                    : null,
                                onSubmitted: (_) => _submit(),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: AppSpacing.lg),
                                InlineError(_error!),
                              ],
                              const SizedBox(height: AppSpacing.xl),
                              FilledButton(
                                onPressed: _busy ? null : _submit,
                                style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 52)),
                                child: _busy
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2))
                                    : Text(l10n.updatePassword),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton(
                                onPressed: _busy ? null : _cancel,
                                child: Text(l10n.cancel),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
