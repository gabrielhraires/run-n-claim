import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ?? AppLocalizations(const Locale('pt'));
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'gameTitle': 'Run & Claim',
      'waitingGps': 'Waiting for GPS Permission...',
      'player': 'Player',
      'score': 'Score',
      'leaderboard': 'LEADERBOARD',
      'startRun': 'START RUN',
      'stop': 'STOP',
      'locationNotFound': 'Location not found yet!',
      'pickColor': 'Pick Color',
      'you': 'You',
      'changeLanguage': 'EN/PT',
    },
    'pt': {
      'gameTitle': 'Run & Claim',
      'waitingGps': 'Aguardando permissão de GPS...',
      'player': 'Jogador',
      'score': 'Pontos',
      'leaderboard': 'RANKING',
      'startRun': 'CORRER',
      'stop': 'PARAR',
      'locationNotFound': 'Localização não encontrada ainda!',
      'pickColor': 'Escolher Cor',
      'you': 'Você',
      'changeLanguage': 'PT/EN',
    },
  };

  String get currentValue {
    return _localizedValues[locale.languageCode]!['gameTitle']!;
  }

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'pt'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
