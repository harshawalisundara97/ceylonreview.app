import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/auth_provider.dart';
import '../../application/reports_provider.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models/report.dart';
import '../../domain/models/review.dart';
import 'photo_viewer.dart';
import 'rating_stars.dart';
import 'ui/choice_row.dart';
import 'ui/cinematic_image.dart';
import 'user_avatar.dart';

/// One review, as a card: author, localized date, stars, the text (folded
/// after a few lines), the reviewer's photos, and a report action for other
/// people's reviews.
class ReviewTile extends ConsumerStatefulWidget {
  const ReviewTile({super.key, required this.review, this.showCard = true});

  final Review review;

  /// False draws the content without the card surface (for lists that
  /// already sit on one).
  final bool showCard;

  /// Reviews longer than this many lines fold behind "Read more".
  static const foldedLines = 5;

  /// Locale-aware short date, e.g. "18 May 2026" / "2026 මැයි 18".
  static String dateLabel(BuildContext context, DateTime date) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toString())
          .format(date.toLocal());

  @override
  ConsumerState<ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends ConsumerState<ReviewTile> {
  bool _expanded = false;

  Review get review => widget.review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final currentUserId = ref.watch(authProvider)?.id;
    final isOwnReview =
        currentUserId != null && currentUserId == review.authorId;
    // Reporting needs an account; guests don't get a button that can only
    // fail.
    final canReport = currentUserId != null && !isOwnReview;

    final header = Row(
      children: [
        UserAvatar(name: review.authorName, radius: 18),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Flexible(
                  child: Text(
                    review.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (isOwnReview) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _Badge(l10n.you),
                ],
              ]),
              const SizedBox(height: 2),
              Row(children: [
                RatingStars(rating: review.rating.toDouble(), size: 13),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    ReviewTile.dateLabel(context, review.createdAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: tokens.textMuted),
                  ),
                ),
              ]),
            ],
          ),
        ),
        if (canReport)
          IconButton(
            icon: const Icon(Icons.flag_outlined, size: 18),
            color: tokens.textMuted,
            tooltip: l10n.reportThisReview,
            onPressed: () => _showReportSheet(context),
          ),
      ],
    );

    final body = LayoutBuilder(builder: (context, constraints) {
      final style = theme.textTheme.bodyMedium?.copyWith(height: 1.5);
      final painter = TextPainter(
        text: TextSpan(text: review.text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: ReviewTile.foldedLines,
      )..layout(maxWidth: constraints.maxWidth);
      final overflows = painter.didExceedMaxLines;
      painter.dispose();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: Motion.of(context, AppMotion.medium),
            curve: AppMotion.emphasized,
            alignment: Alignment.topCenter,
            child: Text(
              review.text,
              style: style,
              maxLines: _expanded ? null : ReviewTile.foldedLines,
              overflow: _expanded ? null : TextOverflow.fade,
            ),
          ),
          if (overflows)
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, AppSpacing.minTap),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: tokens.accentBright,
              ),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? l10n.showLess : l10n.readMore),
            ),
        ],
      );
    });

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: AppSpacing.md),
        body,
        if (review.photoUrls.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _PhotoRow(urls: review.photoUrls),
        ],
      ],
    );

    if (!widget.showCard) return content;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tokens.hairline.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.sm, AppSpacing.lg),
        child: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: content,
        ),
      ),
    );
  }

  void _showReportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReportSheet(reviewId: review.id),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: tokens.accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(text, style: AppTypography.overline(tokens.accentBright)),
    );
  }
}

/// The reviewer's photos as square tiles; each opens the full-screen viewer.
class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) => Semantics(
          button: true,
          label: l10n.photoNofM(i + 1, urls.length),
          child: GestureDetector(
            onTap: () =>
                PhotoViewer.open(context, photoUrls: urls, initialIndex: i),
            child: SizedBox.square(
              dimension: 84,
              child: CinematicImage(
                url: urls[i],
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.reviewId});

  final String reviewId;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  ReportReason? _reason;
  final _note = TextEditingController();
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reason == null) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    // Captured before the sheet closes: the sheet's context is gone after.
    final messenger = ScaffoldMessenger.of(context);
    final thanks = context.l10n.reportSubmittedThankYou;
    try {
      await ref.read(reportSubmitterProvider).submit(
            reviewId: widget.reviewId,
            reason: _reason!,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(thanks)));
    } catch (_) {
      // Shown inside the sheet: a snackbar would sit behind it.
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final reasons = [
      (ReportReason.spam, l10n.reportReasonSpam, Icons.campaign_outlined),
      (
        ReportReason.inappropriate,
        l10n.reportReasonInappropriate,
        Icons.block_rounded
      ),
      (ReportReason.fake, l10n.reportReasonFake, Icons.gpp_maybe_outlined),
      (ReportReason.other, l10n.reportReasonOther, Icons.more_horiz_rounded),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.reportThisReview, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.reportSheetBody,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: tokens.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            for (final (reason, label, icon) in reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ChoiceRow(
                  icon: icon,
                  label: label,
                  selected: _reason == reason,
                  onTap: _busy ? null : () => setState(() => _reason = reason),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _note,
              enabled: !_busy,
              decoration: InputDecoration(labelText: l10n.reportNoteOptional),
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            if (_failed) ...[
              const SizedBox(height: AppSpacing.md),
              InlineError(l10n.couldNotSubmitReport),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: (_reason == null || _busy) ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.submitReport),
            ),
          ],
        ),
      ),
    );
  }
}
