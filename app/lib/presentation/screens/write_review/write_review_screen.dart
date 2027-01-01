import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../application/auth_provider.dart';
import '../../../application/leaderboard_provider.dart';
import '../../../application/places_provider.dart';
import '../../../application/reviews_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/place.dart';
import '../../../domain/repositories/reviews_repository.dart';
import '../../l10n/category_labels.dart';
import '../../widgets/section_header.dart';
import '../../widgets/star_picker.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/choice_row.dart';
import '../../widgets/ui/skeleton.dart';
import '../place_detail/place_detail_screen.dart';
import '../../widgets/place_photo.dart';

/// Write Review, in three short steps — rate, photos, words — then a
/// thank-you that shows the reviewer's real points and rank.
///
/// Opened from a place it's preselected; from the nav bar ([inTab]) the
/// reviewer picks a place from a searchable list, and the form resets
/// after posting.
class WriteReviewScreen extends ConsumerStatefulWidget {
  const WriteReviewScreen({super.key, this.initialPlaceId, this.inTab = false});

  final String? initialPlaceId;

  /// True when this is the shell's Post tab: no back button, room for the
  /// floating nav bar, and "Done" resets instead of closing.
  final bool inTab;

  static const maxPhotos = 3;
  static const minChars = 10;

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

enum _Step { rate, photos, words, done }

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  String? _placeId;
  int _rating = 0;
  final _text = TextEditingController();
  final List<Uint8List> _photoBytes = [];
  _Step _step = _Step.rate;
  bool _posting = false;
  bool _failed = false;
  bool _alreadyReviewed = false;
  String? _postedPlaceId;

  @override
  void initState() {
    super.initState();
    _placeId = widget.initialPlaceId;
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_photoBytes.length >= WriteReviewScreen.maxPhotos) return;
    final picked = await ImagePicker()
        .pickImage(source: source, maxWidth: 1600, imageQuality: 80);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (mounted) setState(() => _photoBytes.add(bytes));
  }

  void _go(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  Future<void> _post() async {
    if (_placeId == null ||
        _rating == 0 ||
        _text.text.trim().length < WriteReviewScreen.minChars) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _posting = true;
      _failed = false;
      _alreadyReviewed = false;
    });
    try {
      await ref.read(reviewSubmitterProvider).submit(
            placeId: _placeId!,
            rating: _rating,
            text: _text.text.trim(),
            photoBytes: _photoBytes,
          );
      if (!mounted) return;
      setState(() {
        _postedPlaceId = _placeId;
        _step = _Step.done;
      });
    } on DuplicateReview {
      if (mounted) setState(() => _alreadyReviewed = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  void _reset() {
    setState(() {
      _rating = 0;
      _text.clear();
      _photoBytes.clear();
      _failed = false;
      _alreadyReviewed = false;
      _postedPlaceId = null;
      _placeId = widget.initialPlaceId;
      _step = _Step.rate;
    });
  }

  void _finish() {
    if (!widget.inTab && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canPop = !widget.inTab && Navigator.of(context).canPop();
    final keyboardOpen = View.of(context).viewInsets.bottom > 0;
    final bottomPad = widget.inTab && !keyboardOpen
        ? AppSpacing.navClearance - AppSpacing.lg
        : AppSpacing.lg;

    final places = ref.watch(allPlacesProvider);
    final place = places.value
        ?.where((p) => p.id == (_postedPlaceId ?? _placeId))
        .firstOrNull;

    if (_step == _Step.done) {
      return Scaffold(
        body: SafeArea(
          child: _SuccessView(
            place: place,
            bottomPad: bottomPad,
            doneLabel: canPop ? l10n.done : l10n.writeAnother,
            onDone: _finish,
            // Opened from a place, Done already returns to it.
            onViewPlace: place == null || canPop
                ? null
                : () {
                    final id = place.id;
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PlaceDetailScreen(placeId: id)));
                    _reset();
                  },
          ),
        ),
      );
    }

    final stepIndex = _step.index; // 0..2
    final textOk = _text.text.trim().length >= WriteReviewScreen.minChars;
    final canNext = switch (_step) {
      _Step.rate => _placeId != null && _rating > 0,
      _Step.photos => true,
      _Step.words => textOk && !_posting,
      _Step.done => false,
    };

    final Widget body = switch (_step) {
      _Step.rate => _RateStep(
          place: place,
          placesLoading: places.isLoading && places.value == null,
          placesError: places.hasError && places.value == null,
          canChangePlace: widget.initialPlaceId == null,
          onPickPlace: () async {
            final picked = await _showPlacePicker(context, ref);
            if (picked == null) return;
            setState(() {
              _placeId = picked.id;
              _alreadyReviewed = false;
            });
          },
          onRetryPlaces: () => ref.invalidate(allPlacesProvider),
          rating: _rating,
          onRating: (v) => setState(() => _rating = v),
        ),
      _Step.photos => _PhotosStep(
          photos: _photoBytes,
          signedIn: ref.watch(authProvider) != null,
          onPick: _pickPhoto,
          onRemove: (i) => setState(() => _photoBytes.removeAt(i)),
        ),
      _Step.words => _WordsStep(
          controller: _text,
          enabled: !_posting,
          failed: _failed,
          alreadyReviewed: _alreadyReviewed,
        ),
      _Step.done => const SizedBox.shrink(),
    };

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: l10n.close,
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
        title: Text(l10n.writeAReview),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: _StepProgress(index: stepIndex, count: 3),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.of(context, AppMotion.slow),
              switchInCurve: AppMotion.emphasized,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0.06, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(key: ValueKey(_step), child: body),
            ),
          ),
          _StepButtons(
            bottomPad: bottomPad,
            showBack: _step != _Step.rate,
            onBack: () => _go(_Step.values[stepIndex - 1]),
            nextLabel: switch (_step) {
              _Step.photos when _photoBytes.isEmpty => l10n.skip,
              _Step.words => l10n.postReview,
              _ => l10n.next,
            },
            busy: _posting,
            onNext: !canNext
                ? null
                : switch (_step) {
                    _Step.words => _post,
                    _ => () => _go(_Step.values[stepIndex + 1]),
                  },
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final duration = Motion.of(context, AppMotion.slow);
    return Semantics(
      label: l10n.stepNofM(index + 1, count),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.md),
        child: Row(children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AnimatedContainer(
                duration: duration,
                curve: AppMotion.emphasized,
                height: 4,
                decoration: BoxDecoration(
                  color: i <= index ? tokens.accentBright : tokens.hairline,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: i == index
                      ? [
                          BoxShadow(
                              color: tokens.accent.withValues(alpha: 0.6),
                              blurRadius: 8)
                        ]
                      : null,
                ),
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.md),
          ExcludeSemantics(
            child: Text('${index + 1}/$count',
                style: AppTypography.numeral(14, tokens.textSecondary)),
          ),
        ]),
      ),
    );
  }
}

class _StepButtons extends StatelessWidget {
  const _StepButtons({
    required this.bottomPad,
    required this.showBack,
    required this.onBack,
    required this.nextLabel,
    required this.onNext,
    required this.busy,
  });

  final double bottomPad;
  final bool showBack;
  final VoidCallback onBack;
  final String nextLabel;
  final VoidCallback? onNext;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: tokens.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter, AppSpacing.md, AppSpacing.gutter, bottomPad),
        child: Row(children: [
          if (showBack) ...[
            OutlinedButton(
              onPressed: busy ? null : onBack,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
              child: Text(l10n.back),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              child: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(nextLabel,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Step 1: which place, and how many stars.
class _RateStep extends StatelessWidget {
  const _RateStep({
    required this.place,
    required this.placesLoading,
    required this.placesError,
    required this.canChangePlace,
    required this.onPickPlace,
    required this.onRetryPlaces,
    required this.rating,
    required this.onRating,
  });

  final Place? place;
  final bool placesLoading;
  final bool placesError;
  final bool canChangePlace;
  final VoidCallback onPickPlace;
  final VoidCallback onRetryPlaces;
  final int rating;
  final ValueChanged<int> onRating;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final words = [
      l10n.ratingWord1,
      l10n.ratingWord2,
      l10n.ratingWord3,
      l10n.ratingWord4,
      l10n.ratingWord5,
    ];

    final Widget placeBlock;
    if (placesLoading) {
      placeBlock = const Skeleton(height: 96, radius: AppRadius.lg);
    } else if (placesError) {
      placeBlock = Row(children: [
        Expanded(child: Text(l10n.couldNotLoadPlaces)),
        TextButton(onPressed: onRetryPlaces, child: Text(l10n.tryAgain)),
      ]);
    } else if (place == null) {
      placeBlock = _ChoosePlaceButton(onTap: onPickPlace);
    } else {
      placeBlock = _PlaceSummary(
        place: place!,
        onChange: canChangePlace ? onPickPlace : null,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, AppSpacing.xl),
      children: [
        Kicker(l10n.place),
        const SizedBox(height: AppSpacing.md),
        placeBlock,
        const SizedBox(height: AppSpacing.section),
        CategoryGlow(
          alignment: Alignment.center,
          intensity: rating == 0 ? 0.3 : 0.6,
          color: tokens.star,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Column(children: [
              Text(l10n.howWasIt,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xl),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: StarPicker(value: rating, onChanged: onRating, size: 48),
              ),
              const SizedBox(height: AppSpacing.md),
              AnimatedSwitcher(
                duration: Motion.of(context, AppMotion.medium),
                child: Text(
                  rating == 0 ? l10n.tapStarsToRate : words[rating - 1],
                  key: ValueKey(rating),
                  textAlign: TextAlign.center,
                  style: rating == 0
                      ? theme.textTheme.bodyMedium
                          ?.copyWith(color: tokens.textSecondary)
                      : AppTypography.italic(22, tokens.star),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _ChoosePlaceButton extends StatelessWidget {
  const _ChoosePlaceButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return Material(
      color: tokens.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: tokens.accent.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tokens.accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(Icons.add_location_alt_outlined,
                  color: tokens.accentBright),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(l10n.chooseAPlace,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
          ]),
        ),
      ),
    );
  }
}

/// The chosen place: photo, name, category and district.
class _PlaceSummary extends StatelessWidget {
  const _PlaceSummary({required this.place, this.onChange});

  final Place place;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = AppColors.categoryColor(place.category);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: tokens.hairline.withValues(alpha: 0.7)),
      ),
      child: Row(children: [
        SizedBox.square(
          dimension: 64,
          child: PlacePhoto(
            place: place,
            glowColor: color,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(place.category.localizedLabel(l10n), color: color),
              const SizedBox(height: 2),
              Text(place.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium),
              Text(place.district,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: tokens.textSecondary)),
            ],
          ),
        ),
        if (onChange != null)
          TextButton(
            onPressed: onChange,
            style: TextButton.styleFrom(foregroundColor: tokens.accentBright),
            child: Text(l10n.change),
          ),
      ]),
    );
  }
}

/// Step 2: up to three photos from the camera or gallery.
class _PhotosStep extends StatelessWidget {
  const _PhotosStep({
    required this.photos,
    required this.signedIn,
    required this.onPick,
    required this.onRemove,
  });

  final List<Uint8List> photos;
  final bool signedIn;
  final ValueChanged<ImageSource> onPick;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final full = photos.length >= WriteReviewScreen.maxPhotos;
    final enabled = signedIn && !full;

    Widget source(IconData icon, String label, ImageSource src) => Expanded(
          child: Material(
            color: tokens.surfaceRaised,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              side: BorderSide(color: tokens.hairline),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: enabled ? () => onPick(src) : null,
              child: Opacity(
                opacity: enabled ? 1 : 0.45,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(children: [
                    Icon(icon, size: 28, color: tokens.accentBright),
                    const SizedBox(height: AppSpacing.sm),
                    Text(label, style: theme.textTheme.titleSmall),
                  ]),
                ),
              ),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, AppSpacing.xl),
      children: [
        Text(l10n.addPhotos, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.addPhotosOptional,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: tokens.textSecondary)),
        const SizedBox(height: AppSpacing.xl),
        Row(children: [
          source(Icons.photo_camera_rounded, l10n.camera, ImageSource.camera),
          const SizedBox(width: AppSpacing.md),
          source(
              Icons.photo_library_rounded, l10n.gallery, ImageSource.gallery),
        ]),
        if (!signedIn) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.signInToAddPhotos,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: tokens.textSecondary)),
        ],
        const SizedBox(height: AppSpacing.xl),
        Row(children: [
          for (var i = 0; i < WriteReviewScreen.maxPhotos; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: i < photos.length
                    ? Stack(fit: StackFit.expand, children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Image.memory(photos[i], fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: IconButton(
                            tooltip: l10n.removePhoto,
                            onPressed: () => onRemove(i),
                            icon: const CircleAvatar(
                              radius: 13,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close_rounded,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ])
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                              color: tokens.hairline.withValues(alpha: 0.6)),
                          color: tokens.bgDeep,
                        ),
                        child: Icon(Icons.image_outlined,
                            color: tokens.textMuted.withValues(alpha: 0.5)),
                      ),
              ),
            ),
          ],
        ]),
      ],
    );
  }
}

/// Step 3: the words, with a live count towards the minimum.
class _WordsStep extends StatelessWidget {
  const _WordsStep({
    required this.controller,
    required this.enabled,
    required this.failed,
    required this.alreadyReviewed,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool failed;
  final bool alreadyReviewed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final remaining =
        WriteReviewScreen.minChars - controller.text.trim().length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, AppSpacing.xl),
      children: [
        Text(l10n.yourReview, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: controller,
          enabled: enabled,
          minLines: 5,
          maxLines: 10,
          maxLength: 2000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.shareWhatYouLoved,
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(children: [
          Icon(
            remaining > 0
                ? Icons.edit_note_rounded
                : Icons.check_circle_rounded,
            size: 18,
            color: remaining > 0 ? tokens.textMuted : AppColors.positive,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              remaining > 0 ? l10n.nMoreCharacters(remaining) : l10n.readyToPost,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: tokens.textSecondary),
            ),
          ),
        ]),
        if (failed || alreadyReviewed) ...[
          const SizedBox(height: AppSpacing.lg),
          InlineError(alreadyReviewed
              ? l10n.alreadyReviewedPlace
              : l10n.couldNotPostReview),
        ],
      ],
    );
  }
}

/// Thank-you: the place, and — read back from the leaderboard after the
/// backend recounted — the reviewer's points and rank.
class _SuccessView extends ConsumerWidget {
  const _SuccessView({
    required this.place,
    required this.bottomPad,
    required this.doneLabel,
    required this.onDone,
    required this.onViewPlace,
  });

  final Place? place;
  final double bottomPad;
  final String doneLabel;
  final VoidCallback onDone;
  final VoidCallback? onViewPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final signedIn = ref.watch(authProvider) != null;
    final rank = signedIn ? ref.watch(myRankProvider) : null;
    final reduced = Motion.reduced(context);

    return LayoutBuilder(builder: (context, c) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter, AppSpacing.xl, AppSpacing.gutter, bottomPad),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minHeight: c.maxHeight - AppSpacing.xl - bottomPad),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CategoryGlow(
                alignment: Alignment.center,
                color: tokens.star,
                intensity: 0.8,
                child: SizedBox(
                  height: 140,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: reduced ? 1 : 0.4, end: 1),
                      duration: reduced ? Duration.zero : AppMotion.camera,
                      curve: Curves.elasticOut,
                      builder: (_, s, child) =>
                          Transform.scale(scale: s, child: child),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tokens.star.withValues(alpha: 0.16),
                          border: Border.all(color: tokens.star, width: 2),
                        ),
                        child: Icon(Icons.star_rounded,
                            size: 52, color: tokens.star),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                liveRegion: true,
                child: Text(l10n.reviewPostedThankYou,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium),
              ),
              if (place != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(place!.name,
                    textAlign: TextAlign.center,
                    style: AppTypography.italic(20, tokens.textSecondary)),
              ],
              if (rank != null) ...[
                const SizedBox(height: AppSpacing.xl),
                rank.when(
                  loading: () => const Center(
                      child: Skeleton(width: 220, height: 56, radius: 16)),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (entry) => entry == null
                      ? const SizedBox.shrink()
                      : _PointsCard(points: entry.points, rank: entry.rank),
                ),
              ],
              const SizedBox(height: AppSpacing.section),
              if (onViewPlace != null) ...[
                OutlinedButton(
                  onPressed: onViewPlace,
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52)),
                  child: Text(l10n.viewPlace),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              FilledButton(
                onPressed: onDone,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(doneLabel),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.points, required this.rank});

  final int points;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget stat(String value, String label) => Expanded(
          child: Column(children: [
            Text(value, style: AppTypography.numeral(30, tokens.accentBright)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: tokens.textSecondary)),
          ]),
        );
    return Semantics(
      label: l10n.yourPointsAndRank(points, rank),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tokens.hairline),
        ),
        child: IntrinsicHeight(
          child: Row(children: [
            stat('$points', l10n.points),
            VerticalDivider(color: tokens.hairline, width: 1),
            stat('#$rank', l10n.yourRank),
          ]),
        ),
      ),
    );
  }
}

/// Searchable list of every place, newest data from [allPlacesProvider].
Future<Place?> _showPlacePicker(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<Place>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const _PlacePickerSheet(),
  );
}

class _PlacePickerSheet extends ConsumerStatefulWidget {
  const _PlacePickerSheet();

  @override
  ConsumerState<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<_PlacePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final places = ref.watch(allPlacesProvider);
    final q = _query.trim().toLowerCase();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 1,
      builder: (context, scroll) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.md),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchPlaces,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: places.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(child: Text(l10n.couldNotLoadPlaces)),
              data: (all) {
                final list = q.isEmpty
                    ? all
                    : all
                        .where((p) =>
                            p.name.toLowerCase().contains(q) ||
                            p.district.toLowerCase().contains(q))
                        .toList();
                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(l10n.noPlacesFound(_query.trim()),
                          textAlign: TextAlign.center),
                    ),
                  );
                }
                return ListView.builder(
                  controller: scroll,
                  itemCount: list.length,
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  itemBuilder: (context, i) {
                    final p = list[i];
                    final color = AppColors.categoryColor(p.category);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutter, vertical: 2),
                      leading: SizedBox.square(
                        dimension: 48,
                        child: PlacePhoto(
                          place: p,
                          glowColor: color,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                      title: Text(p.name,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        '${p.category.localizedDisplayName(l10n)} · ${p.district}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: tokens.textSecondary),
                      ),
                      onTap: () => Navigator.of(context).pop(p),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
