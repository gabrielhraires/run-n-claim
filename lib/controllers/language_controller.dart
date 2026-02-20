import 'package:flutter/material.dart';

class LanguageController extends ChangeNotifier {
  Locale _currentLocale = const Locale('pt', 'BR');

  Locale get currentLocale => _currentLocale;

  void setLocale(Locale locale) {
    if (['pt', 'en'].contains(locale.languageCode)) {
      _currentLocale = locale;
      notifyListeners();
    }
  }

  void toggleLanguage() {
    if (_currentLocale.languageCode == 'pt') {
      _currentLocale = const Locale('en', 'US');
    } else {
      _currentLocale = const Locale('pt', 'BR');
    }
    notifyListeners();
  }
}
