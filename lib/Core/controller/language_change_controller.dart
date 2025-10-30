import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deenily/l10n/app_localizations.dart';

class LanguageChangeController with ChangeNotifier{

  Locale? _appLocale ;
  Locale? get appLocale => _appLocale;

  LanguageChangeController({Locale? initialLocale})
      : _appLocale = initialLocale ?? const Locale('en');

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('language_code') ?? 'en';
    _appLocale = Locale(code);
    notifyListeners();
  }

  Future<void> changeLanguage(Locale type) async {
    final prefs = await SharedPreferences.getInstance();
    _appLocale = type;
    await prefs.setString('language_code', type.languageCode);
    notifyListeners();
  }


  // Helper to get language name for radio button
  String get languageName {
    switch (_appLocale?.languageCode) {
      case 'ur':
        return 'Urdu';
      case 'ar':
        return 'Arabic';
      default:
        return 'English';
    }
  }

  // void  changeLanguage (Locale type)async{
  //   SharedPreferences lsp = await SharedPreferences.getInstance();
  //     _appLocale =type;
  //   if (type ==  Locale('en')) {
  //     await lsp.setString('language_code','en');
  //   } else if (type ==  Locale('ur')) {
  //     await lsp.setString('language_code','ur');
  //   } else if (type ==  Locale('ar')) {
  //     await lsp.setString('language_code','ar');
  //   } else {
  //     // default fallback (English)
  //     await lsp.setString('language_code','en');
  //   }
  //   notifyListeners();
  // }
}