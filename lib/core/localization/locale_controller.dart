import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  uk('uk', 'UA'),
  en('en', 'ENG');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;
}

class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  static const _storageKey = 'app_language';

  AppLanguage _language = AppLanguage.uk;

  AppLanguage get language => _language;
  bool get isEnglish => _language == AppLanguage.en;
  bool get isUkrainian => _language == AppLanguage.uk;
  Locale get locale => Locale(_language.code);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    if (saved == AppLanguage.en.code) {
      _language = AppLanguage.en;
    } else {
      _language = AppLanguage.uk;
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, language.code);
  }

  Future<void> toggle() async {
    await setLanguage(
      _language == AppLanguage.uk ? AppLanguage.en : AppLanguage.uk,
    );
  }
}
