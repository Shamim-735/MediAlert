import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/main_shell_screen.dart';
import 'features/splash/splash_screen.dart';
import 'state/app_controller.dart';

class MediFolderApp extends StatefulWidget {
  const MediFolderApp({super.key});

  @override
  State<MediFolderApp> createState() => _MediFolderAppState();
}

class _MediFolderAppState extends State<MediFolderApp> {
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'MediAlert',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: _controller.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: _buildRootScreen(),
          );
        },
      ),
    );
  }

  Widget _buildRootScreen() {
    if (!_controller.isInitialized) {
      return const SplashScreen();
    }
    if (!_controller.seenOnboarding) {
      return const OnboardingScreen();
    }
    if (_controller.currentUser == null) {
      return const AuthScreen();
    }
    return const MainShellScreen();
  }
}
