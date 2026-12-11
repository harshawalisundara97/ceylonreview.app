import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bundled typefaces and their SIL Open Font License files
/// (`assets/fonts/OFL-*.txt`). Registered with [LicenseRegistry] so they
/// appear on the platform licence page, as the OFL requires.
const bundledFontLicenses = <String, String>{
  'Inter': 'assets/fonts/OFL-inter.txt',
  'Fraunces': 'assets/fonts/OFL-fraunces.txt',
  'Noto Sans Sinhala': 'assets/fonts/OFL-notosanssinhala.txt',
  'Noto Serif Sinhala': 'assets/fonts/OFL-notoserifsinhala.txt',
  'Noto Sans Tamil': 'assets/fonts/OFL-notosanstamil.txt',
  'Noto Serif Tamil': 'assets/fonts/OFL-notoseriftamil.txt',
};

void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final entry in bundledFontLicenses.entries) {
      final text = await rootBundle.loadString(entry.value);
      yield LicenseEntryWithLineBreaks([entry.key], text);
    }
  });
}
