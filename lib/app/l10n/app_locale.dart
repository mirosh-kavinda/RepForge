import 'dart:ui';

// NFR-11: si and ta are unchecked drafts, so only preview builds offer them.
const appLocales = [
  Locale('en'),
  if (bool.fromEnvironment('PREVIEW_LANGUAGES')) ...[
    Locale('si'),
    Locale('ta'),
  ],
];

// NFR-11, SCH-03: strings stay English unless the build sets
// PREVIEW_LANGUAGES, but the phone's region (en_GB, en_US …) is kept so dates and the first day of the week follow it.
Locale resolveAppLocale(List<Locale>? device, Iterable<Locale> supported) {
  final languages = {for (final s in supported) s.languageCode};
  for (final l in device ?? const <Locale>[]) {
    if (languages.contains(l.languageCode)) return l;
  }
  return supported.first;
}
