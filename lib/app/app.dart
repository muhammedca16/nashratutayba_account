import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;

import 'app_router.dart';
import 'app_theme.dart';

class InstitutionApp extends StatelessWidget {
  const InstitutionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Institution Account',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        quill.FlutterQuillLocalizations.delegate, // Gives Quill its translations
      ],
      supportedLocales: const [
        Locale('en', 'US'), // Add Malayalam Locale('ml') here if you need it!
      ],

      theme: AppTheme.light,

      routerConfig: appRouter,
    );
  }
}
