import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../application/reports_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/report.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/skeleton.dart';

/// Admin-only: open reports, each with Delete review (after confirmation)
/// and Dismiss.
class ModerationScreen extends ConsumerWidget {
  const ModerationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reports = ref.watch(openReportsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moderation)),
      body: reports.when(
        skipLoadingOnRefresh: true,
        loading: () => ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.gutter),
          children: [
            for (var i = 0; i < 3; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: Skeleton(height: 150, radius: AppRadius.lg),
              ),
          ],
        ),
        error: (_, __) => _Message(
          icon: Icons.cloud_off_rounded,
          title: l10n.couldNotLoadReports,
          actionLabel: l10n.tryAgain,
          onAction: () => ref.invalidate(openReportsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return _Message(
              icon: Icons.verified_user_outlined,
              title: l10n.noOpenReports,
              body: l10n.moderationEmptyBody,
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(openReportsProvider.future),
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.xl + MediaQuery.paddingOf(context).bottom),
              itemCount: list.length + 1,
              itemBuilder: (_, i) => i == 0
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Kicker(l10n.nOpenReports(list.length), dot: true),
                    )
                  : Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _ReportCard(report: list[i - 1]),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _ReportCard extends ConsumerStatefulWidget {
  const _ReportCard({required this.report});

  final Report report;

  @override
  ConsumerState<_ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends ConsumerState<_ReportCard> {
  bool _busy = false;

  Future<void> _resolve({required bool actioned}) async {
    final l10n = context.l10n;
    if (actioned) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.deleteReviewConfirmTitle),
          content: Text(l10n.deleteReviewConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.deleteReview),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(reportResolverProvider)
          .resolve(widget.report.id, actioned: actioned);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotResolveReport)));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final report = widget.report;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return AnimatedOpacity(
      duration: Motion.of(context, AppMotion.micro),
      opacity: _busy ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tokens.hairline.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _ReasonBadge(reason: report.reason),
              const SizedBox(width: AppSpacing.sm),
              Text(DateFormat.yMMMd(locale).format(report.createdAt),
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: tokens.textMuted)),
            ]),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.reviewIdLabel(report.reviewId),
                style: theme.textTheme.titleSmall),
            if (report.note != null && report.note!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text('“${report.note!.trim()}”',
                    style: AppTypography.italic(15, tokens.textSecondary)),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _resolve(actioned: false),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  child: Text(l10n.dismiss),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _resolve(actioned: true),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: AppColors.errorContainer,
                    foregroundColor: AppColors.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(l10n.deleteReview,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _ReasonBadge extends StatelessWidget {
  const _ReasonBadge({required this.reason});

  final ReportReason reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, label) = switch (reason) {
      ReportReason.spam => (Icons.campaign_outlined, l10n.reportReasonSpam),
      ReportReason.inappropriate =>
        (Icons.do_not_disturb_on_outlined, l10n.reportReasonInappropriate),
      ReportReason.fake => (Icons.gpp_maybe_outlined, l10n.reportReasonFake),
      ReportReason.other => (Icons.flag_outlined, l10n.reportReasonOther),
    };
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: AppColors.error),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: AppColors.error)),
          ),
        ]),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CategoryGlow(
            alignment: Alignment.center,
            intensity: 0.8,
            child: SizedBox.square(
              dimension: 110,
              child: Icon(icon, size: 44, color: tokens.accentBright),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title,
              textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          if (body != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(body!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: tokens.textSecondary)),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}
