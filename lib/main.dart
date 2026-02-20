import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:turf_war/controllers/game_controller.dart';
import 'package:turf_war/views/game_screen.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:turf_war/controllers/language_controller.dart';
import 'package:turf_war/l10n/app_localizations.dart';
import 'package:turf_war/services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeBackgroundService();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameController()),
        ChangeNotifierProvider(create: (_) => LanguageController()),
      ],
      child: const TurfWarApp(),
    ),
  );
}

class TurfWarApp extends StatelessWidget {
  const TurfWarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageController = Provider.of<LanguageController>(context);

    return MaterialApp(
      title: 'Run & Claim',
      locale: languageController.currentLocale,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
         Locale('pt', 'BR'),
         Locale('en', 'US'),
      ],
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurpleAccent,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
          secondary: Colors.tealAccent,
        ),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}
