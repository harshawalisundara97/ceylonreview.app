import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/auth_provider.dart';
import '../../../application/favorites_provider.dart';
import '../../../application/leaderboard_provider.dart';
import '../../../application/locale_provider.dart';
import '../../../application/places_provider.dart';
import '../../../application/reviews_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/place.dart';
import '../../../domain/models/review.dart';
import '../../l10n/category_labels.dart';
import '../../widgets/category_pill_row.dart';
import '../../widgets/language_picker.dart';
import '../../widgets/review_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/reveal.dart';
import '../../widgets/ui/skeleton.dart';
import '../../widgets/user_avatar.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../photo_credits/photo_credits_screen.dart';
import '../moderation/moderation_screen.dart';
import '../place_detail/place_detail_screen.dart';

/// Profile ("You"): identity, a strip of real stats (reviews, saved,
/// points, rank), the categories the user has reviewed in, settings
/// (language, leaderboard, moderation for admins, sign out) and the
/// user's own reviews.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    final myReviews = ref.watch(myReviewsProvider);
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final placesById = {
      for (final p in ref.watch(allPlacesProvider).value ?? const <Place>[])
        p.id: p,
    };

    if (user == null) {
      // The router returns to Login when signed out; this is a fallback.
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    var section = 0;
    Widget reveal(Widget child) => Reveal(index: section++, child: child);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: _Header(name: user.name, email: user.email)),
        SliverToBoxAdapter(child: reveal(const _StatsStrip())),
        SliverToBoxAdapter(
          child: reveal(_Explored(
            reviews: myReviews.value,
            placesById: placesById,
          )),
        ),
        SliverToBoxAdapter(child: reveal(_Settings(isAdmin: isAdmin))),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: l10n.yourReviews,
            action: myReviews.value?.isNotEmpty == true
                ? Text('${myReviews.value!.length}',
                    style: AppTypography.numeral(
                        18, context.tokens.textSecondary))
                : null,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          sliver: myReviews.when(
            loading: () => const SliverToBoxAdapter(
                child: Skeleton(height: 120, radius: AppRadius.tile)),
            error: (_, __) => SliverToBoxAdapter(
              child: _InlineMessage(
                text: l10n.couldNotLoadYourReviews,
                actionLabel: l10n.tryAgain,
                onAction: () => ref.invalidate(myReviewsProvider),
              ),
            ),
            data: (reviews) => reviews.isEmpty
                ? SliverToBoxAdapter(
                    child: _InlineMessage(text: l10n.noReviewsYetVisit))
                : SliverList.list(children: [
                    for (final review in reviews)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _MyReview(
                            review: review,
                            place: placesById[review.placeId]),
                      ),
                  ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutter,
                AppSpacing.lg, AppSpacing.gutter, AppSpacing.navClearance),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.signOut),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.negative,
                side: BorderSide(
                    color: AppColors.negative.withValues(alpha: 0.5)),
                minimumSize: const Size(0, 52),
              ),
              onPressed: () => _confirmSignOut(context, ref),
            ),
          ),
        ),
      ]),
    );
  }
}

Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.logout_rounded),
      title: Text(l10n.signOutConfirmTitle),
      content: Text(l10n.signOutConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.signOut),
        ),
      ],
    ),
  );
  if (confirmed == true) await ref.read(authProvider.notifier).signOut();
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return CategoryGlow(
      alignment: const Alignment(0, -1.3),
      radius: 1.3,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.xxl,
              AppSpacing.gutter, AppSpacing.xl),
          child: Column(children: [
            UserAvatar(name: name, radius: 48),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(email,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: tokens.textMuted)),
          ]),
        ),
      ),
    );
  }
}

/// Reviews · Saved · Points · Rank, all read from the backend.
class _StatsStrip extends ConsumerWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final reviews = ref.watch(myReviewsProvider).value?.length;
    final saved = ref.watch(myFavoriteIdsProvider).value?.length;
    final rank = ref.watch(myRankProvider);
    final entry = rank.value;
    final rankLoading = rank.isLoading && !rank.hasValue && !rank.hasError;
    // No leaderboard row yet means no points yet.
    final pointsText = rankLoading
        ? null
        : rank.hasError
            ? '–'
            : '${entry?.points ?? 0}';
    final rankText = rankLoading ? null : (entry == null ? '–' : '#${entry.rank}');

    final labelStyle = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: tokens.textSecondary);

    Widget stat(String? value, String label, {VoidCallback? onTap}) =>
        Expanded(
          child: Semantics(
            button: onTap != null,
            label: '$label ${value ?? ''}',
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Column(children: [
                  value == null
                      ? const Skeleton(width: 32, height: 26)
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(value,
                              style: AppTypography.numeral(
                                  26, AppColors.textPrimary)),
                        ),
                  const SizedBox(height: 2),
                  // A one-word label shrinks a little rather than break
                  // mid-word; several words wrap onto two lines.
                  if (label.contains(' '))
                    Text(label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle)
                  else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label, maxLines: 1, style: labelStyle),
                    ),
                ]),
              ),
            ),
          ),
        );

    final divider = SizedBox(
        height: 36, child: VerticalDivider(color: tokens.hairline, width: 1));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tokens.hairline.withValues(alpha: 0.7)),
        ),
        child: LayoutBuilder(builder: (context, constraints) {
          final cells = [
            stat(reviews?.toString(), l10n.reviews),
            stat(saved?.toString(), l10n.navSaved),
            stat(pointsText, l10n.points),
            stat(
              rankText,
              l10n.rank,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const LeaderboardScreen())),
            ),
          ];
          // Four across unless a label's longest word can't fit a quarter
          // (large text, Tamil): then two by two, never breaking a word.
          final style = Theme.of(context).textTheme.bodySmall;
          final longestWord = [l10n.reviews, l10n.navSaved, l10n.points, l10n.rank]
              .expand((l) => l.split(' '))
              .map((w) => (TextPainter(
                    text: TextSpan(text: w, style: style),
                    textScaler: MediaQuery.textScalerOf(context),
                    textDirection: Directionality.of(context),
                    maxLines: 1,
                  )..layout())
                      .width)
              .reduce((a, b) => a > b ? a : b);
          final quarter = (constraints.maxWidth - 3) / 4;
          if (longestWord <= quarter - AppSpacing.sm) {
            return Row(children: [
              cells[0], divider, cells[1], divider, cells[2], divider, cells[3],
            ]);
          }
          return Column(children: [
            Row(children: [cells[0], divider, cells[1]]),
            Divider(height: 1, color: tokens.hairline),
            Row(children: [cells[2], divider, cells[3]]),
          ]);
        }),
      ),
    );
  }
}

/// The six categories, lit for each one the user has reviewed a place in.
class _Explored extends StatelessWidget {
  const _Explored({required this.reviews, required this.placesById});

  final List<Review>? reviews;
  final Map<String, Place> placesById;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final counts = <PlaceCategory, int>{};
    for (final r in reviews ?? const <Review>[]) {
      final c = placesById[r.placeId]?.category;
      if (c != null) counts[c] = (counts[c] ?? 0) + 1;
    }
    final all = PlaceCategory.selectable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.explored,
          kicker: l10n.categoriesExplored(counts.length, all.length),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: LayoutBuilder(builder: (context, c) {
            final columns = c.maxWidth >= 360 ? 3 : 2;
            final w = (c.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final cat in all)
                  SizedBox(
                    width: w,
                    child: _ExploredTile(
                      category: cat,
                      count: counts[cat] ?? 0,
                      tokens: tokens,
                    ),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _ExploredTile extends StatelessWidget {
  const _ExploredTile({
    required this.category,
    required this.count,
    required this.tokens,
  });

  final PlaceCategory category;
  final int count;
  final CeylonTokens tokens;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = AppColors.categoryColor(category);
    final lit = count > 0;
    return Semantics(
      label: '${category.localizedDisplayName(l10n)}: '
          '${lit ? l10n.nReviewsCount(count) : l10n.notYetExplored}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: lit ? color.withValues(alpha: 0.12) : tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
              color: lit
                  ? color.withValues(alpha: 0.6)
                  : tokens.hairline.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(CategoryPillRow.iconOf(category),
                  size: 20, color: lit ? color : tokens.textMuted),
              const Spacer(),
              if (lit)
                Text('$count', style: AppTypography.numeral(18, color)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text(
              category.localizedDisplayName(l10n),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: lit ? AppColors.textPrimary : tokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Settings extends ConsumerWidget {
  const _Settings({required this.isAdmin});

  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = ref.watch(localeProvider);
    final languageName = locale == null
        ? l10n.systemDefault
        : appLanguages
                .where((l) => l.$1.languageCode == locale.languageCode)
                .firstOrNull
                ?.$2 ??
            l10n.systemDefault;

    final rows = <Widget>[
      _SettingsRow(
        icon: Icons.translate_rounded,
        title: l10n.language,
        value: languageName,
        onTap: () => showLanguagePicker(context),
      ),
      _SettingsRow(
        icon: Icons.leaderboard_rounded,
        title: l10n.leaderboard,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
        ),
      ),
      _SettingsRow(
        icon: Icons.photo_library_outlined,
        title: l10n.photoCredits,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PhotoCreditsScreen()),
        ),
      ),
      if (isAdmin)
        _SettingsRow(
          icon: Icons.shield_outlined,
          title: l10n.moderation,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ModerationScreen()),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settings),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Material(
            color: tokens.surfaceRaised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              side: BorderSide(color: tokens.hairline.withValues(alpha: 0.7)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0)
                  Divider(
                      height: 1,
                      indent: 56,
                      color: tokens.hairline.withValues(alpha: 0.5)),
                row,
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(children: [
            Icon(icon, size: 22, color: tokens.accentBright),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: Text(title, style: theme.textTheme.bodyLarge)),
            if (value != null)
              Flexible(
                child: Text(value!,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: tokens.textSecondary)),
              ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
          ]),
        ),
      ),
    );
  }
}

/// One of the user's reviews, under the name of its place (tap to open).
class _MyReview extends StatelessWidget {
  const _MyReview({required this.review, required this.place});

  final Review review;
  final Place? place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final color =
        place == null ? tokens.accentBright : AppColors.categoryColor(place!.category);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tokens.hairline.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(AppRadius.tile)),
            onTap: place == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PlaceDetailScreen(placeId: place!.id))),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
              child: Row(children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    place?.name ?? l10n.aPlace,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(color: color),
                  ),
                ),
                if (place != null)
                  Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
              ]),
            ),
          ),
          Divider(height: 1, color: tokens.hairline.withValues(alpha: 0.5)),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ReviewTile(review: review, showCard: false),
          ),
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tokens.hairline.withValues(alpha: 0.6)),
      ),
      child: Column(children: [
        Text(text,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: tokens.textSecondary)),
        if (actionLabel != null) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ]),
    );
  }
}
