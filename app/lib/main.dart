import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'application/auth_provider.dart';
import 'application/category_theme_provider.dart';
import 'application/locale_provider.dart';
import 'core/supabase_config.dart';
import 'core/l10n_ext.dart';
import 'core/font_licenses.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/login/login_screen.dart';
import 'presentation/screens/login/reset_password_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  // Restores any persisted auth session before the first frame.
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  runApp(const ProviderScope(child: CeylonReviewApp()));
}

class CeylonReviewApp extends ConsumerStatefulWidget {
  const CeylonReviewApp({super.key});

  @override
  ConsumerState<CeylonReviewApp> createState() => _CeylonReviewAppState();
}

class _CeylonReviewAppState extends ConsumerState<CeylonReviewApp> {
  bool _splashDone = false;
  bool _passwordRecovery = false;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    // Following a password-reset email link lands here with a temporary
    // recovery session — intercept it to force the reset-password screen
    // instead of dropping the user straight into the app.
    _authSubscription =
        Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery) {
        setState(() => _passwordRecovery = true);
      } else if (state.event == AuthChangeEvent.signedOut) {
        // Also covers sessions the backend ends (revoked or expired refresh
        // token, deleted account), which never go through AuthNotifier.
        ref.read(authProvider.notifier).refresh();
      }
    }, onError: (Object error) {
      // Failed background token refreshes arrive here (e.g. offline); the SDK
      // retries them, so they must not surface as uncaught errors.
      debugPrint('Auth state error: ${error.runtimeType}');
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(activeCategoryProvider);
    final locale = ref.watch(localeProvider);
    final signedIn = ref.watch(authProvider) != null;

    final Widget home = !_splashDone
        ? SplashScreen(onFinished: () => setState(() => _splashDone = true))
        : _passwordRecovery
            ? ResetPasswordScreen(
                onDone: () => setState(() => _passwordRecovery = false))
            : signedIn
                ? const AppShell()
                : const LoginScreen();

    return MaterialApp(
      title: 'Ceylon Review',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      debugShowCheckedModeBanner: false,
      // Dark-only: the active category is the single theme input.
      theme: AppTheme.of(category),
      themeMode: ThemeMode.dark,
      // 360ms category cross-fade — the signature interaction.
      themeAnimationDuration: AppMotion.slow,
      themeAnimationCurve: Curves.easeInOut,
      home: AnimatedSwitcher(
        duration: AppMotion.slow,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: home,
      ),
    );
  }
}
