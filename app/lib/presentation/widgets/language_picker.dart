import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/locale_provider.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import 'ui/choice_row.dart';

/// The app's languages, each named in its own script.
const appLanguages = <(Locale, String, String)>[
  (Locale('en'), 'English', 'English'),
  (Locale('si'), 'සිංහල', 'Sinhala'),
  (Locale('ta'), 'தமிழ்', 'Tamil'),
];

/// Modal sheet listing System default / English / සිංහල / தமிழ், with the
/// active choice marked. Selecting persists via [localeProvider].
Future<void> showLanguagePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final current = ref.watch(localeProvider);
        final theme = Theme.of(context);
        void select(Locale? locale) {
          ref.read(localeProvider.notifier).setLocale(locale);
          Navigator.of(sheetContext).pop();
        }

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(context.l10n.language,
                      style: theme.textTheme.titleLarge),
                ),
                const SizedBox(height: AppSpacing.lg),
                ChoiceRow(
                  icon: Icons.phone_iphone_rounded,
                  label: context.l10n.systemDefault,
                  selected: current == null,
                  onTap: () => select(null),
                ),
                for (final (locale, native, english) in appLanguages) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ChoiceRow(
                    icon: Icons.translate_rounded,
                    label: native,
                    // The English name helps anyone who can't read the
                    // current script find their way back.
                    subtitle: native == english ? null : english,
                    selected: current == locale,
                    onTap: () => select(locale),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}
