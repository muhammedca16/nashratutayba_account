import 'package:flutter/material.dart';

import 'app_router.dart';
import 'app_theme.dart';

class InstitutionApp extends StatelessWidget {
  const InstitutionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Institution Account',

      theme: AppTheme.light,

      routerConfig: appRouter,
    );
  }
}
