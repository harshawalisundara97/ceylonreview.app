import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../application/add_place_controller.dart';
import '../../../application/location_provider.dart';
import '../../../application/repository_providers.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/sri_lanka_districts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/category.dart';
import '../../l10n/category_labels.dart';
import '../../widgets/category_pill_row.dart';
import '../../widgets/filters_bottom_sheet.dart' show categoryHasPricing;
import '../../widgets/section_header.dart';
import '../../widgets/ui/choice_row.dart';
import '../../widgets/osm_attribution.dart';
import '../../widgets/ui/dark_map.dart';
import '../../widgets/ui/glass.dart';
import '../place_detail/place_detail_screen.dart';

/// Form for adding a community place: details, optional photo
/// (camera/gallery), and a map-pinned location.
class AddPlaceScreen extends ConsumerStatefulWidget {
  const AddPlaceScreen({super.key, this.initialName});

  /// Prefill for the name field (from the search empty state).
  final String? initialName;

  @override
  ConsumerState<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends ConsumerState<AddPlaceScreen> {
  static const _islandCenter = LatLng(7.5, 80.7);

  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.initialName);
  String? _district;
  final _descriptionController = TextEditingController();

  PlaceCategory? _category;
  int? _priceLevel;
  TimeOfDay? _opensAt;
  TimeOfDay? _closesAt;
  final _basicsKey = GlobalKey();
  final _locationKey = GlobalKey();
  Uint8List? _photoBytes;
  bool _categoryMissing = false;
  bool _pinMissing = false;
  String? _submitError;
  LatLng? _pin;
  bool _submitting = false;
  final _mapController = MapController();
  final _searchController = TextEditingController();
  bool _searching = false;
  String? _searchError;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String? _hhmm(TimeOfDay? t) => t == null
      ? null
      : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker()
        .pickImage(source: source, maxWidth: 1600, imageQuality: 80);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (mounted) setState(() => _photoBytes = bytes);
  }

  Future<void> _useCurrentLocation() async {
    await ref.read(locationProvider.notifier).refresh();
    if (!mounted) return;
    final position = ref.read(locationProvider).value;
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.enableLocationToUse)));
      return;
    }
    final here = LatLng(position.latitude, position.longitude);
    setState(() {
      _pin = here;
      _pinMissing = false;
    });
    _mapController.move(here, 14);
  }

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final result =
          await ref.read(geocodingRepositoryProvider).search(query);
      if (!mounted) return;
      if (result == null) {
        setState(() => _searchError = context.l10n.noResultsFoundForQuery(query));
        return;
      }
      setState(() {
        _pin = result;
        _pinMissing = false;
      });
      _mapController.move(result, 13);
    } catch (_) {
      if (mounted) {
        setState(
            () => _searchError = context.l10n.searchFailedCheckConnection);
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _submit() async {
    final fieldsOk = _formKey.currentState!.validate();
    setState(() {
      _submitError = null;
      _categoryMissing = _category == null;
      _pinMissing = _pin == null;
    });
    if (!fieldsOk || _categoryMissing || _pinMissing) {
      // Bring the first problem into view; the submit button sits at the
      // bottom of a long form.
      final first = (!fieldsOk || _categoryMissing) ? _basicsKey : _locationKey;
      final target = first.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            duration: Motion.of(context, AppMotion.medium),
            curve: AppMotion.emphasized);
      }
      return;
    }
    setState(() => _submitting = true);
    try {
      final place = await ref.read(addPlaceControllerProvider.notifier).submit(
            name: _nameController.text.trim(),
            category: _category!,
            district: _district!,
            description: _descriptionController.text.trim(),
            latitude: _pin!.latitude,
            longitude: _pin!.longitude,
            priceLevel: categoryHasPricing(_category!) ? _priceLevel : null,
            opensAt: _hhmm(_opensAt),
            closesAt: _hhmm(_closesAt),
            photoBytes: _photoBytes,
          );
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (_) => PlaceDetailScreen(placeId: place.id)));
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _submitError = context.l10n.couldNotAddPlace;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final tokens = context.tokens;
    final errorStyle =
        theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error);

    String timeLabel(TimeOfDay? t, String empty, String Function(String) fmt) =>
        t == null
            ? empty
            : fmt(MaterialLocalizations.of(context).formatTimeOfDay(t,
                alwaysUse24HourFormat:
                    MediaQuery.alwaysUse24HourFormatOf(context)));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addAPlace)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.sm,
              AppSpacing.gutter, AppSpacing.xl + MediaQuery.paddingOf(context).bottom),
          children: [
            _FormSection(
              key: _basicsKey,
              title: l10n.placeBasics,
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.name,
                    prefixIcon: const Icon(Icons.storefront_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.nameRequired : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.category, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                LayoutBuilder(builder: (context, c) {
                  final cols = c.maxWidth >= 360 ? 3 : 2;
                  final w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
                  return Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final cat in PlaceCategory.selectable)
                        SizedBox(
                          width: w,
                          child: _CategoryTile(
                            category: cat,
                            selected: _category == cat,
                            onTap: () => setState(() {
                              _category = cat;
                              _categoryMissing = false;
                            }),
                          ),
                        ),
                    ],
                  );
                }),
                if (_categoryMissing)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(l10n.pickACategory, style: errorStyle),
                  ),
                const SizedBox(height: AppSpacing.lg),
                DropdownButtonFormField<String>(
                  initialValue: _district,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.district,
                    prefixIcon: const Icon(Icons.place_outlined),
                  ),
                  hint: Text(l10n.chooseADistrict,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  items: [
                    for (final d in sriLankaDistricts)
                      DropdownMenuItem(value: d, child: Text(d)),
                  ],
                  onChanged: (v) => setState(() => _district = v),
                  validator: (v) => v == null ? l10n.districtRequired : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      InputDecoration(labelText: l10n.descriptionOptional),
                  minLines: 2,
                  maxLines: 5,
                ),
              ],
            ),
            _FormSection(
              title: l10n.details,
              children: [
                if (_category != null && categoryHasPricing(_category!)) ...[
                  Text(l10n.priceLevel, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (var level = 1; level <= 3; level++)
                        ChoiceChip(
                          label: Text('₨' * level),
                          selected: _priceLevel == level,
                          onSelected: (_) => setState(() => _priceLevel =
                              _priceLevel == level ? null : level),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(l10n.openingHoursOptional,
                    style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Row(children: [
                  Expanded(
                    child: _TimeButton(
                      label: timeLabel(_opensAt, l10n.opensAt, l10n.opensTime),
                      set: _opensAt != null,
                      onTap: () async {
                        final t = await showTimePicker(
                            context: context,
                            initialTime: _opensAt ??
                                const TimeOfDay(hour: 9, minute: 0));
                        if (t != null) setState(() => _opensAt = t);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _TimeButton(
                      label:
                          timeLabel(_closesAt, l10n.closesAt, l10n.closesTime),
                      set: _closesAt != null,
                      onTap: () async {
                        final t = await showTimePicker(
                            context: context,
                            initialTime: _closesAt ??
                                const TimeOfDay(hour: 18, minute: 0));
                        if (t != null) setState(() => _closesAt = t);
                      },
                    ),
                  ),
                ]),
              ],
            ),
            _FormSection(
              title: l10n.photoOptional,
              children: [
                if (_photoBytes != null) ...[
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(fit: StackFit.expand, children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Image.memory(_photoBytes!, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: AppSpacing.xs,
                        right: AppSpacing.xs,
                        child: GlassIconButton(
                          icon: Icons.close_rounded,
                          tooltip: l10n.removePhoto,
                          onPressed: () => setState(() => _photoBytes = null),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.photo_camera_rounded),
                      label: Text(l10n.camera),
                      onPressed: () => _pickPhoto(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.photo_library_rounded),
                      label: Text(l10n.gallery),
                      onPressed: () => _pickPhoto(ImageSource.gallery),
                    ),
                  ),
                ]),
              ],
            ),
            _FormSection(
              key: _locationKey,
              title: l10n.location,
              subtitle: l10n.locationTapMap,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('locationSearchField'),
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: l10n.searchTownOrLandmark,
                          hintText: l10n.searchExampleHint,
                          prefixIcon: const Icon(Icons.travel_explore_rounded),
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _searchLocation(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filledTonal(
                      key: const Key('locationSearchButton'),
                      tooltip: l10n.search,
                      icon: _searching
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.search_rounded),
                      onPressed: _searching ? null : _searchLocation,
                    ),
                  ],
                ),
                if (_searchError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(_searchError!, style: errorStyle),
                  ),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                          color: _pinMissing
                              ? theme.colorScheme.error
                              : tokens.hairline),
                    ),
                    child: SizedBox(
                      height: 240,
                      child: Stack(children: [
                        Positioned.fill(
                          child: FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _pin ?? _islandCenter,
                              initialZoom: _pin == null ? 7.3 : 13,
                              backgroundColor: AppColors.bg,
                              // The map sits inside a scrolling form: a
                              // mouse wheel scrolls the form, not the map.
                              // Pinch and drag still zoom and pan.
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.all &
                                    ~InteractiveFlag.scrollWheelZoom,
                              ),
                              onTap: (_, point) => setState(() {
                                _pin = point;
                                _pinMissing = false;
                              }),
                            ),
                            children: [
                              const DarkTileLayer(),
                              if (_pin != null)
                                MarkerLayer(markers: [
                                  Marker(
                                    point: _pin!,
                                    width: 40,
                                    height: PlacePin.heightFor(40),
                                    alignment: Alignment.topCenter,
                                    child: PlacePin(
                                      category: _category ?? PlaceCategory.home,
                                      selected: true,
                                    ),
                                  ),
                                ]),
                            ],
                          ),
                        ),
                        const Positioned(
                            left: AppSpacing.xs,
                            right: AppSpacing.xs,
                            bottom: AppSpacing.xs,
                            child: OsmAttribution.badge()),
                      ]),
                    ),
                  ),
                ),
                if (_pinMissing)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(l10n.dropAPin, style: errorStyle),
                  ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  icon: const Icon(Icons.my_location_rounded),
                  label: Text(l10n.useMyCurrentLocation),
                  onPressed: _useCurrentLocation,
                ),
              ],
            ),
            if (_submitError != null) ...[
              InlineError(_submitError!),
              const SizedBox(height: AppSpacing.lg),
            ],
            FilledButton(
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              child: _submitting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.addPlace),
            ),
          ],
        ),
      ),
    );
  }
}

/// A titled card grouping related fields.
class _FormSection extends StatelessWidget {
  const _FormSection({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tokens.hairline.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Kicker(title),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(subtitle!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: tokens.textSecondary)),
            ],
            const SizedBox(height: AppSpacing.lg),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final PlaceCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = AppColors.categoryColor(category);
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: Motion.of(context, AppMotion.micro),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : AppColors.bg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
              color: selected ? color : tokens.hairline.withValues(alpha: 0.7)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(children: [
                  Icon(CategoryPillRow.iconOf(category),
                      size: 18, color: selected ? color : tokens.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(category.localizedDisplayName(context.l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: selected
                                ? AppColors.textPrimary
                                : tokens.textSecondary)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.label,
    required this.set,
    required this.onTap,
  });

  final String label;
  final bool set;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(Icons.schedule_rounded,
          size: 18, color: set ? tokens.accentBright : null),
      label: Text(label,
          maxLines: 2, textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
    );
  }
}
