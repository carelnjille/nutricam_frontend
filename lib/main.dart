// ============================================================
//  CALSANTA - Point d'entree de l'application Flutter
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'router/app_router.dart';
import 'providers/auth_provider.dart';
import 'providers/plat_provider.dart';
import 'providers/analyse_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(const CalSantaApp());
}

class CalSantaApp extends StatelessWidget {
  const CalSantaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // On charge l'utilisateur et le theme des le demarrage.
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadFromStorage()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..load()),
        ChangeNotifierProvider(create: (_) => PlatProvider()),
        ChangeNotifierProvider(create: (_) => AnalyseProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'CalSanta',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.mode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
