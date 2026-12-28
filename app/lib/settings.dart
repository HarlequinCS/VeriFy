import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choices kept on this phone.
class AppSettings extends ChangeNotifier {
  SharedPreferences? _store;

  ThemeMode theme = ThemeMode.system;

  /// 'en', 'ms', or null to follow the phone.
  String? language;
  bool largeText = false;
  bool welcomed = false;

  Future<void> load() async {
    final store = _store = await SharedPreferences.getInstance();
    theme =
        ThemeMode.values.asNameMap()[store.getString('theme')] ??
        ThemeMode.system;
    language = store.getString('language');
    largeText = store.getBool('large_text') ?? false;
    welcomed = store.getBool('welcomed') ?? false;
  }

  bool get isMalay =>
      (language ??
          WidgetsBinding.instance.platformDispatcher.locale.languageCode) ==
      'ms';

  void setTheme(ThemeMode value) {
    theme = value;
    _store?.setString('theme', value.name);
    notifyListeners();
  }

  void setLanguage(String? value) {
    language = value;
    value == null
        ? _store?.remove('language')
        : _store?.setString('language', value);
    notifyListeners();
  }

  void setLargeText(bool value) {
    largeText = value;
    _store?.setBool('large_text', value);
    notifyListeners();
  }

  void finishWelcome() {
    welcomed = true;
    _store?.setBool('welcomed', true);
    notifyListeners();
  }
}

final settings = AppSettings();

/// For services, which have no screen to rebuild.
String say(String english, String malay) => settings.isMalay ? malay : english;

extension Translate on BuildContext {
  /// Also redraws the widget when the language changes.
  String tr(String english, String malay) =>
      Localizations.localeOf(this).languageCode == 'ms' ? malay : english;
}
