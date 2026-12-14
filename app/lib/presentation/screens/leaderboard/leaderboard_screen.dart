import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/auth_provider.dart';
import '../../../application/leaderboard_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/leaderboard_entry.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/reveal.dart';
import '../../widgets/ui/skeleton.dart';
import '../../widgets/user_avatar.dart';
import '../write_review/write_review_screen.dart';

/// Leaderboard: the top three on lit pedestals, the signed-in user's own
/// rank (if outside the top three) with the gap to the next place, then
/// everyone else. Points and ranks come straight from the backend.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final leaderboard = ref.watch(leaderboardProvider);
    final myRank = ref.watch(myRankProvider);

    final Widget body = leaderboard.when(
      loading: () => const _LoadingList(),
      error: (_, __) => _Message(
        icon: Icons.cloud_off_rounded,
        text: l10n.couldNotLoadLeaderboard,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(leaderboardProvider),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return _Message(
            icon: Icons.emoji_events_outlined,
            text: l10n.leaderboardEmptyState,
          );
        }
        final top = entries.take(3).toList();
        final rest = entries.skip(3).toList();
        final myEntry = myRank.value;
        final showMyRankCard = myEntry != null && myEntry.rank > 3;
        // Signed in, rank loaded, and not on the board.
        final showJoinCard = ref.watch(authProvider) != null &&
            myRank.hasValue &&
            myEntry == null;

        return ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.lg,
              AppSpacing.gutter, AppSpacing.xxl + MediaQuery.paddingOf(context).bottom),
          children: [
            _Podium(top: top),
            if (showMyRankCard) ...[
              const SizedBox(height: AppSpacing.xl),
              Reveal(
                index: 1,
                child: _YourRankCard(
                  entry: myEntry,
                  next: _nextAbove(entries, myEntry),
                ),
              ),
            ],
            if (showJoinCard) ...[
              const SizedBox(height: AppSpacing.xl),
              const Reveal(index: 1, child: _JoinCard()),
            ],
            if (rest.isNotEmpty) ...[
              SectionHeader(
                title: l10n.topReviewers,
                padding: const EdgeInsets.only(
                    top: AppSpacing.section, bottom: AppSpacing.md),
              ),
              for (var i = 0; i < rest.length; i++)
                Reveal(
                  index: 2 + i,
                  child: _LeaderboardRow(
                    entry: rest[i],
                    isMe: myEntry?.userId == rest[i].userId,
                  ),
                ),
            ],
          ],
        );
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.leaderboard),
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: false,
      body: CategoryGlow(
        alignment: const Alignment(0, -1.1),
        color: context.tokens.star,
        intensity: 0.5,
        child: body,
      ),
    );
  }

  /// The entry directly above [mine], or null if [mine] is first or absent.
  static LeaderboardEntry? _nextAbove(
      List<LeaderboardEntry> entries, LeaderboardEntry mine) {
    final index = entries.indexWhere((e) => e.userId == mine.userId);
    if (index <= 0) return null;
    return entries[index - 1];
  }
}

/// 2 · 1 · 3 on pedestals of gold, silver and bronze light.
class _Podium extends StatelessWidget {
  const _Podium({required this.top});

  final List<LeaderboardEntry> top;

  LeaderboardEntry? _at(int rank) {
    for (final e in top) {
      if (e.rank == rank) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final first = _at(1);
    final second = _at(2);
    final third = _at(3);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
            child: second == null
                ? const _OpenSlot(rank: 2)
                : _PodiumSlot(entry: second, order: 1)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
            child: first == null
                ? const _OpenSlot(rank: 1)
                : _PodiumSlot(entry: first, order: 0)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
            child: third == null
                ? const _OpenSlot(rank: 3)
                : _PodiumSlot(entry: third, order: 2)),
      ],
    );
  }
}

class _PodiumSlot extends StatefulWidget {
  const _PodiumSlot({required this.entry, required this.order});

  final LeaderboardEntry entry;

  /// Entrance order: 0 rises first.
  final int order;

  @override
  State<_PodiumSlot> createState() => _PodiumSlotState();
}

class _PodiumSlotState extends State<_PodiumSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: AppMotion.shared + AppMotion.medium,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_rise.isAnimating || _rise.isCompleted) return;
    if (Motion.reduced(context)) {
      _rise.value = 1;
    } else {
      Future.delayed(AppMotion.stagger * 3 * widget.order, () {
        if (mounted) _rise.forward();
      });
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  static Color medal(int rank, CeylonTokens tokens) => switch (rank) {
        1 => tokens.star,
        2 => const Color(0xFFC9D0DA),
        _ => const Color(0xFFD9925A),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final entry = widget.entry;
    final isFirst = entry.rank == 1;
    final color = medal(entry.rank, tokens);
    final pedestal = switch (entry.rank) { 1 => 112.0, 2 => 82.0, _ => 62.0 };
    final rise = CurvedAnimation(parent: _rise, curve: AppMotion.emphasized);

    return Semantics(
      label: '${l10n.rankNumber(entry.rank)}, ${entry.name}, '
          '${l10n.nPts('${entry.points}')}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: rise,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (isFirst) const _Crown(),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: color.withValues(alpha: 0.45),
                        blurRadius: 22,
                        spreadRadius: -2),
                  ],
                ),
                child:
                    UserAvatar(name: entry.name, radius: isFirst ? 40 : 30),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                entry.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              _CountUpPoints(target: entry.points, color: color),
              const SizedBox(height: AppSpacing.sm),
            ]),
          ),
          // The pedestal grows up from the floor.
          AnimatedBuilder(
            animation: rise,
            builder: (context, child) => SizedBox(
              height: pedestal * (0.15 + 0.85 * rise.value),
              child: child,
            ),
            child: _Pedestal(color: color, rank: entry.rank),
          ),
        ],
      ),
    );
  }
}

/// A podium step nobody holds yet: a dim, outlined pedestal, so the 2·1·3
/// shape stays balanced on a young leaderboard.
class _OpenSlot extends StatelessWidget {
  const _OpenSlot({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final height = switch (rank) { 1 => 112.0, 2 => 82.0, _ => 62.0 };
    return ExcludeSemantics(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tokens.hairline),
          ),
          child: Icon(Icons.person_outline_rounded,
              color: tokens.textMuted, size: 26),
        ),
        const SizedBox(height: AppSpacing.sm + 40),
        SizedBox(
          height: height,
          child: _Pedestal(color: tokens.hairline, rank: rank),
        ),
      ]),
    );
  }
}

/// A block with a lit top face and a front face that fades into the
/// ground, so the three read as solid steps.
class _Pedestal extends StatelessWidget {
  const _Pedestal({required this.color, required this.rank});

  final Color color;
  final int rank;

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: ClipRRect(
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.sm)),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.42),
                  color.withValues(alpha: 0.10),
                  AppColors.bg.withValues(alpha: 0),
                ],
                stops: const [0, 0.6, 1],
              ),
            ),
            // The lit top edge.
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 2,
                width: double.infinity,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ),
      Positioned.fill(
        child: Align(
          alignment: const Alignment(0, -0.55),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('$rank',
                style: AppTypography.numeral(34, color)),
          ),
        ),
      ),
    ]);
  }
}

/// The #1 crown drops in and settles: a few bobs, then still (no motion at
/// all under reduced motion).
class _Crown extends StatefulWidget {
  const _Crown();

  @override
  State<_Crown> createState() => _CrownState();
}

class _CrownState extends State<_Crown> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  int _bobs = 0;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (!mounted) return;
      if (s == AnimationStatus.completed && _bobs < 2) {
        _c.reverse();
      } else if (s == AnimationStatus.dismissed && _bobs < 2) {
        _bobs++;
        _c.forward();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!Motion.reduced(context) && _bobs == 0 && !_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -5 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: Icon(Icons.workspace_premium_rounded,
          size: 30,
          color: tokens.star,
          shadows: [
            Shadow(color: tokens.star.withValues(alpha: 0.6), blurRadius: 14)
          ]),
    );
  }
}

class _CountUpPoints extends StatelessWidget {
  const _CountUpPoints({required this.target, required this.color});

  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style =
        Theme.of(context).textTheme.labelMedium?.copyWith(color: color);
    if (Motion.reduced(context)) {
      return Text(context.l10n.nPts('$target'), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) =>
          Text(context.l10n.nPts('${value.round()}'), style: style),
    );
  }
}

class _YourRankCard extends StatelessWidget {
  const _YourRankCard({required this.entry, required this.next});

  final LeaderboardEntry entry;
  final LeaderboardEntry? next;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final gap = next == null ? null : next!.points - entry.points + 1;
    final progress = next == null || next!.points == 0
        ? 1.0
        : (entry.points / (next!.points + 1)).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: tokens.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: tokens.accentBright.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
              color: tokens.accent.withValues(alpha: 0.25),
              blurRadius: 24,
              spreadRadius: -6),
        ],
      ),
      child: Column(children: [
        Row(children: [
          Text('#${entry.rank}',
              style: AppTypography.numeral(30, tokens.accentBright)),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.you, style: theme.textTheme.titleMedium),
                if (gap != null)
                  Text(l10n.ptsToReach('$gap', '${entry.rank - 1}'),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: tokens.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.nPts('${entry.points}'),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: tokens.star)),
            ),
          ),
        ]),
        if (gap != null) ...[
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: tokens.accentBright,
              backgroundColor: tokens.hairline,
            ),
          ),
        ],
      ]),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.entry, required this.isMe});

  final LeaderboardEntry entry;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final change = entry.rankChange;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: isMe ? tokens.accent.withValues(alpha: 0.14) : tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
            color: isMe
                ? tokens.accentBright.withValues(alpha: 0.6)
                : tokens.hairline.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text('${entry.rank}',
                textAlign: TextAlign.center,
                style: AppTypography.numeral(20, tokens.textSecondary)),
          ),
          const SizedBox(width: AppSpacing.sm),
          UserAvatar(name: entry.name, radius: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              isMe ? l10n.you : entry.name,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Points never push the row wider; at very large text they
          // shrink a little instead.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.nPts('${entry.points}'),
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: tokens.star)),
            ),
          ),
          SizedBox(
            width: 40,
            child: change == null || change == 0
                ? null
                : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Semantics(
                    label: change > 0
                        ? l10n.movedUp(change)
                        : l10n.movedDown(-change),
                    excludeSemantics: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          change > 0
                              ? Icons.arrow_drop_up_rounded
                              : Icons.arrow_drop_down_rounded,
                          size: 20,
                          color: change > 0
                              ? AppColors.positive
                              : AppColors.negative,
                        ),
                        Text('${change.abs()}',
                            style: theme.textTheme.labelSmall?.copyWith(
                                color: change > 0
                                    ? AppColors.positive
                                    : AppColors.negative)),
                      ],
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        const Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Skeleton(height: 150, radius: AppRadius.sm)),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: Skeleton(height: 200, radius: AppRadius.sm)),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: Skeleton(height: 120, radius: AppRadius.sm)),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        for (var i = 0; i < 5; i++) ...[
          const Skeleton(height: 64, radius: AppRadius.md),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 56, color: tokens.star),
          const SizedBox(height: AppSpacing.lg),
          Text(text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
              child: Text(actionLabel!),
            ),
          ],
        ]),
      ),
    );
  }
}

/// For a signed-in viewer who has no points yet.
class _JoinCard extends StatelessWidget {
  const _JoinCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: tokens.hairline.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.emoji_events_outlined, color: tokens.star, size: 28),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(l10n.notOnLeaderboardYet,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: tokens.textSecondary)),
            ),
          ]),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const WriteReviewScreen())),
              child: Text(l10n.writeAReview),
            ),
          ),
        ],
      ),
    );
  }
}
