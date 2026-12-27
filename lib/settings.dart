import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lock/lock_settings.dart';
import 'n5/n5_settings.dart';

/// The language picked in Pengaturan > Bahasa; [system] follows the phone.
enum AppLanguage { system, id, en }

/// The theme and the language, kept across restarts.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs)
    : _themeMode =
          ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)] ??
          ThemeMode.system,
      _language =
          AppLanguage.values.asNameMap()[_prefs.getString(_languageKey)] ??
          AppLanguage.system;

  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';

  static Future<AppSettings> load() async =>
      AppSettings._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  /// The lock-screen kana (Android), kept in the same preferences.
  late final LockSettings lock = LockSettings(_prefs);

  /// The N5 deck page's choices, in the same preferences.
  late final N5Settings n5 = N5Settings(_prefs);

  ThemeMode _themeMode;
  AppLanguage _language;

  ThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;

  /// The locale for [MaterialApp.locale]; null follows the phone.
  Locale? get locale => switch (_language) {
    AppLanguage.system => null,
    AppLanguage.id => const Locale('id'),
    AppLanguage.en => const Locale('en'),
  };

  set themeMode(ThemeMode mode) {
    _themeMode = mode;
    _prefs.setString(_themeKey, mode.name);
    notifyListeners();
  }

  set language(AppLanguage language) {
    _language = language;
    _prefs.setString(_languageKey, language.name);
    notifyListeners();
  }
}

/// Indonesian first: English only when the phone prefers English to
/// Indonesian. Any other phone language gets Indonesian.
Locale resolveLocale(List<Locale>? preferred) {
  for (final locale in preferred ?? const <Locale>[]) {
    if (locale.languageCode == 'en') return const Locale('en');
    if (locale.languageCode == 'id') return const Locale('id');
  }
  return const Locale('id');
}
