import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/auth_provider.dart';
import '../../../application/locale_provider.dart';
import '../../../application/places_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/place.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../l10n/category_labels.dart';
import '../../widgets/language_picker.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/choice_row.dart';
import '../../widgets/ui/cinematic_image.dart';
import '../../widgets/ui/glass.dart';
import '../../widgets/ui/rating_inline.dart';
import '../../widgets/place_photo.dart';

/// Sign in / register against the real backend: a fanned stack of the
/// island's best-rated scenery over the brand, then a glass panel with a
/// segmented switch between signing in and creating an account. The
/// language can be changed before signing in.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _creatingAccount = false;
  bool _showPassword = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _setMode(bool create) => setState(() {
        _creatingAccount = create;
        _error = null;
        _info = null;
      });

  Future<void> _showForgotPasswordDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => _ForgotPasswordDialog(initialEmail: _email.text),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final auth = ref.read(authProvider.notifier);
    try {
      if (_creatingAccount) {
        await auth.signUp(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await auth.signIn(email: _email.text.trim(), password: _password.text);
      }
    } on EmailConfirmationRequired {
      if (mounted) {
        setState(() {
          _creatingAccount = false;
          _info = context.l10n.accountCreatedCheckEmail;
        });
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.genericConnectionError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final tokens = context.tokens;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    final form = AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l10n.signIn)),
                ButtonSegment(value: true, label: Text(l10n.register)),
              ],
              selected: {_creatingAccount},
              onSelectionChanged:
                  _busy ? null : (s) => _setMode(s.single),
            ),
            const SizedBox(height: AppSpacing.xl),
            AnimatedSize(
              duration: Motion.of(context, AppMotion.medium),
              curve: AppMotion.emphasized,
              alignment: Alignment.topCenter,
              child: _creatingAccount
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: TextFormField(
                        controller: _name,
                        enabled: !_busy,
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(
                          labelText: l10n.name,
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.enterYourName
                            : null,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            TextFormField(
              controller: _email,
              enabled: !_busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: l10n.email,
                prefixIcon: const Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) => (v == null || !v.contains('@'))
                  ? l10n.enterValidEmail
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _password,
              enabled: !_busy,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              autofillHints: [
                _creatingAccount
                    ? AutofillHints.newPassword
                    : AutofillHints.password
              ],
              decoration: InputDecoration(
                labelText: l10n.password,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: _VisibilityToggle(
                  visible: _showPassword,
                  onChanged: (v) => setState(() => _showPassword = v),
                ),
              ),
              validator: (v) =>
                  (v == null || v.length < 6) ? l10n.passwordMin6 : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            if (!_creatingAccount)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _busy ? null : _showForgotPasswordDialog,
                  style: TextButton.styleFrom(
                      foregroundColor: tokens.accentBright),
                  child: Text(l10n.forgotPassword),
                ),
              )
            else
              const SizedBox(height: AppSpacing.lg),
            if (_error != null) ...[
              InlineError(_error!),
              const SizedBox(height: AppSpacing.md),
            ],
            if (_info != null) ...[
              _InfoBanner(_info!),
              const SizedBox(height: AppSpacing.md),
            ],
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_creatingAccount ? l10n.createAccount : l10n.explore),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: CategoryGlow(
        alignment: const Alignment(0, -0.9),
        radius: 1.4,
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            final stackHeight =
                (constraints.maxHeight * 0.3).clamp(0.0, 260.0);
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    const Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _LanguageSwitch(),
                    ),
                    // Scenery steps aside while typing.
                    AnimatedSize(
                      duration: Motion.of(context, AppMotion.medium),
                      curve: AppMotion.emphasized,
                      child: keyboardOpen || stackHeight < 140
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(
                                  top: AppSpacing.lg, bottom: AppSpacing.xl),
                              child: SizedBox(
                                  height: stackHeight,
                                  child: const _SceneryStack()),
                            ),
                    ),
                    Kicker(l10n.discoverSriLanka, dot: true),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.appTitle, style: theme.textTheme.displaySmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.tagline,
                        style: AppTypography.italic(18, tokens.textSecondary)),
                    const SizedBox(height: AppSpacing.xl),
                    GlassPanel(
                      padding: const EdgeInsets.all(AppSpacing.xlg),
                      tint: AppColors.surfaceRaised.withValues(alpha: 0.72),
                      child: form,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _VisibilityToggle extends StatelessWidget {
  const _VisibilityToggle({required this.visible, required this.onChanged});

  final bool visible;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      tooltip: visible ? l10n.hidePassword : l10n.showPassword,
      icon: Icon(visible
          ? Icons.visibility_off_outlined
          : Icons.visibility_outlined),
      onPressed: () => onChanged(!visible),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.positive.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.positive.withValues(alpha: 0.5)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.mark_email_read_outlined,
              size: 18, color: AppColors.positive),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: Text(message,
                  style: Theme.of(context).textTheme.bodyMedium)),
        ]),
      ),
    );
  }
}

/// English · සිංහල · தமிழ், each in its own script; the active language
/// (explicit, or resolved from the device) is lit.
class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final current = Localizations.localeOf(context).languageCode;
    return Semantics(
      label: context.l10n.language,
      container: true,
      // Never wider than the screen: three native names at 320 px with
      // large text shrink rather than overflow.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: GlassPanel(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        tint: AppColors.bgDeep.withValues(alpha: 0.5),
        padding: const EdgeInsets.all(3),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final (locale, native, _) in appLanguages)
            Semantics(
              button: true,
              selected: current == locale.languageCode,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: () =>
                    ref.read(localeProvider.notifier).setLocale(locale),
                child: AnimatedContainer(
                  duration: Motion.of(context, AppMotion.micro),
                  constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: current == locale.languageCode
                        ? tokens.accent.withValues(alpha: 0.32)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    native,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: current == locale.languageCode
                            ? AppColors.textPrimary
                            : tokens.textSecondary),
                  ),
                ),
              ),
            ),
        ]),
      ),
      ),
    );
  }
}

/// Three of the island's best-rated landscapes (nature, beaches, temples),
/// fanned like prints. Real places and real ratings; while they load, or if
/// they can't, the glow carries the screen on its own.
class _SceneryStack extends ConsumerWidget {
  const _SceneryStack();

  static const _scenery = {
    PlaceCategory.nature,
    PlaceCategory.beach,
    PlaceCategory.temples,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = (ref.watch(allPlacesProvider).value ?? const <Place>[])
        .where((p) => _scenery.contains(p.category) && p.imageUrl.isNotEmpty)
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final picks = places.take(3).toList();
    if (picks.isEmpty) return const SizedBox.shrink();

    final reduced = Motion.reduced(context);
    return LayoutBuilder(builder: (context, c) {
      final h = c.maxHeight;
      final w = math.min(c.maxWidth * 0.62, h * 0.82);
      // Back to front: left, right, centre.
      const angles = [-0.12, 0.10, -0.02];
      const offsets = [-0.36, 0.36, 0.0];
      final order = [
        if (picks.length > 1) 1,
        if (picks.length > 2) 2,
        0,
      ];
      return Stack(alignment: Alignment.center, children: [
        for (final (slot, i) in order.indexed)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: reduced ? 1 : 0, end: 1),
            duration: reduced
                ? Duration.zero
                : AppMotion.camera + AppMotion.stagger * 3 * slot,
            curve: AppMotion.emphasized,
            builder: (context, t, child) => Transform.translate(
              offset: Offset(offsets[slot] * w * 0.55 * t, (1 - t) * 30),
              child: Transform.rotate(angle: angles[slot] * t, child: child),
            ),
            child: _Print(
              place: picks[i],
              width: w,
              height: h * 0.94,
              front: i == 0,
            ),
          ),
      ]);
    });
  }
}

class _Print extends StatelessWidget {
  const _Print({
    required this.place,
    required this.width,
    required this.height,
    required this.front,
  });

  final Place place;
  final double width;
  final double height;
  final bool front;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = AppColors.categoryColor(place.category);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
          if (front)
            BoxShadow(
                color: color.withValues(alpha: 0.25),
                blurRadius: 40,
                spreadRadius: -8),
        ],
      ),
      child: PlacePhoto(
        place: place,
        glowColor: color,
        scrim: front ? Scrim.card : Scrim.none,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        describe: front,
        overlay: front
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Kicker(place.category.localizedLabel(l10n), color: color),
                    const SizedBox(height: 2),
                    Text(place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium),
                    Row(children: [
                      RatingInline(
                          place: place,
                          starSize: 14,
                          style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(place.district,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: AppColors.textSecondary)),
                      ),
                    ]),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}

/// Collects an email and sends a password-reset link. Errors show inside
/// the dialog (a snackbar would sit behind its barrier).
class _ForgotPasswordDialog extends ConsumerStatefulWidget {
  const _ForgotPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  ConsumerState<_ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .sendPasswordResetEmail(_email.text.trim());
      if (mounted) setState(() => _sent = true);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.genericConnectionError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    if (_sent) {
      return AlertDialog(
        icon: Icon(Icons.mark_email_read_outlined, color: tokens.accentBright),
        title: Text(l10n.checkYourEmail),
        content: Text(l10n.resetLinkSent(_email.text.trim())),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.done),
          ),
        ],
      );
    }
    return AlertDialog(
      icon: Icon(Icons.lock_reset_rounded, color: tokens.accentBright),
      title: Text(l10n.resetYourPassword),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.resetPasswordBody,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: tokens.textSecondary)),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: l10n.email,
                  prefixIcon: const Icon(Icons.alternate_email_rounded),
                ),
                autofocus: true,
                enabled: !_busy,
                validator: (v) => (v == null || !v.contains('@'))
                    ? l10n.enterValidEmail
                    : null,
                onFieldSubmitted: (_) => _send(),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                InlineError(_error!),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _busy ? null : _send,
          child: _busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.sendResetLink),
        ),
      ],
    );
  }
}

/// Password field with a show/hide toggle, shared with Reset Password.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.enabled = true,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final bool enabled;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: !_visible,
      textInputAction: widget.textInputAction,
      autofillHints: const [AutofillHints.newPassword],
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: _VisibilityToggle(
          visible: _visible,
          onChanged: (v) => setState(() => _visible = v),
        ),
      ),
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
    );
  }
}
