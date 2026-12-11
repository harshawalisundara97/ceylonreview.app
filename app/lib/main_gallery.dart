// Developer entry point for the design-system v2 component gallery.
//
//   flutter run -t lib/main_gallery.dart
//   flutter build web -t lib/main_gallery.dart
//
// Not part of the shipped app (release builds use lib/main.dart). Reads
// real data through the same Supabase repositories as the app; no sign-in.
// Optional URL query (web): ?page=type|colour|featured|cards|rating|controls
//                           &cat=beach|food|…  &locale=en|si|ta  &reduced=1
// Real screens (live data): ?screen=<name>, see ScreenPreview for names.
//   &user=1  sign in a preview user (their own actions stay in memory)
//   &saved=N bookmark N top-rated real places for that user
//   &admin=1 show admin-only UI     &place=<id> for place / review
//   &a11y=1  turn on the semantics tree (for scripted taps by label)
//   &scale=1.3  text scale factor, for large-text review
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'application/category_theme_provider.dart';
import 'core/font_licenses.dart';
import 'core/l10n_ext.dart';
import 'core/supabase_config.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'presentation/dev/component_gallery.dart';
import 'presentation/dev/preview_session.dart';
import 'presentation/dev/screen_preview.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  final q = Uri.base.queryParameters;
  if (q['a11y'] == '1') SemanticsBinding.instance.ensureSemantics();
  runApp(ProviderScope(
    overrides: q['user'] == '1'
        ? previewSessionOverrides(
            saved: int.tryParse(q['saved'] ?? '') ?? 0,
            admin: q['admin'] == '1')
        : const [],
    child: const _GalleryApp(),
  ));
}

class _GalleryApp extends ConsumerStatefulWidget {
  const _GalleryApp();

  @override
  ConsumerState<_GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends ConsumerState<_GalleryApp> {
  final _q = Uri.base.queryParameters;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => applyGalleryCategory(ref, _q['cat']));
  }

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(activeCategoryProvider);
    final locale = _q['locale'];
    return MaterialApp(
      title: 'Ceylon Review · Design system',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale == null ? null : Locale(locale),
      theme: AppTheme.of(category),
      themeMode: ThemeMode.dark,
      themeAnimationDuration: AppMotion.slow,
      builder: (context, child) {
        final scale = double.tryParse(_q['scale'] ?? '');
        final reduced = _q['reduced'] == '1';
        if (scale == null && !reduced) return child!;
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            disableAnimations: reduced || mq.disableAnimations,
            textScaler: scale == null ? null : TextScaler.linear(scale),
          ),
          child: child!,
        );
      },
      home: ScreenPreview.screens.contains(_q['screen'])
          ? ScreenPreview(screen: _q['screen']!, placeId: _q['place'])
          : ComponentGallery(page: _q['page'] ?? 'all'),
    );
  }
}
