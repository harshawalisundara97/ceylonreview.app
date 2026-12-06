// Developer entry point for the design-system v2 component gallery.
//
//   flutter run -t lib/main_gallery.dart
//   flutter build web -t lib/main_gallery.dart
//
// Not part of the shipped app (release builds use lib/main.dart). Reads
// real data through the same Supabase repositories as the app; no sign-in.
// Optional URL query (web): ?page=type|colour|featured|cards|rating|controls
//                           &cat=beach|food|…  &locale=en|si|ta  &reduced=1
// Real screens (signed out, live data): ?screen=home|category|search
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'application/category_theme_provider.dart';
import 'core/font_licenses.dart';
import 'core/l10n_ext.dart';
import 'core/supabase_config.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'presentation/dev/component_gallery.dart';
import 'presentation/dev/screen_preview.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  runApp(const ProviderScope(child: _GalleryApp()));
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
      builder: (context, child) => _q['reduced'] == '1'
          ? MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!)
          : child!,
      home: ScreenPreview.screens.contains(_q['screen'])
          ? ScreenPreview(screen: _q['screen']!)
          : ComponentGallery(page: _q['page'] ?? 'all'),
    );
  }
}
