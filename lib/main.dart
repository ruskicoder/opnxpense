import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'controllers/project_controller.dart';
import 'views/screens/splash_screen.dart';

import 'services/notification_service.dart';
import 'services/app_config.dart';


import 'theme/app_theme.dart';

// Global instances for services and controllers
final projectController = ProjectController();
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await appConfig.init();
  
  // Initialize local notifications
  await NotificationService().init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return ListenableBuilder(
          listenable: appConfig,
          builder: (context, child) {
            return MaterialApp(
              title: 'Opnxpense',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: appConfig.theme == 'amoled'
                  ? AppTheme.amoledTheme
                  : AppTheme.darkTheme,
              themeMode: appConfig.theme == 'light'
                  ? ThemeMode.light
                  : (appConfig.theme == 'dark' || appConfig.theme == 'amoled'
                      ? ThemeMode.dark
                      : ThemeMode.system),
              locale: parseLocale(appConfig.language),
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('vi', 'VN'),
                Locale('en', 'US'),
                Locale('ru', 'RU'),
                Locale('zh', 'CN'),
                Locale('zh', 'TW'),
                Locale('ko', 'KP'),
              ],
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}

Locale parseLocale(String lang) {
  if (lang == 'kp') {
    return const Locale('ko', 'KP');
  }
  final parts = lang.split('_');
  if (parts.length > 1) {
    return Locale(parts[0], parts[1]);
  }
  return Locale(lang);
}
