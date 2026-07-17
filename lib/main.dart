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
              title: 'SmartCart',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: appConfig.theme == 'amoled'
                  ? AppTheme.darkTheme.copyWith(
                      scaffoldBackgroundColor: Colors.black,
                      colorScheme: AppTheme.darkTheme.colorScheme.copyWith(
                        surface: const Color(0xFF0F0F0F),
                      ),
                      cardTheme: AppTheme.darkTheme.cardTheme.copyWith(
                        color: const Color(0xFF0F0F0F),
                      ),
                      bottomSheetTheme: AppTheme.darkTheme.bottomSheetTheme.copyWith(
                        backgroundColor: const Color(0xFF0F0F0F),
                      ),
                      dialogTheme: AppTheme.darkTheme.dialogTheme.copyWith(
                        backgroundColor: const Color(0xFF0F0F0F),
                      ),
                    )
                  : AppTheme.darkTheme,
              themeMode: appConfig.theme == 'light'
                  ? ThemeMode.light
                  : (appConfig.theme == 'dark' || appConfig.theme == 'amoled'
                      ? ThemeMode.dark
                      : ThemeMode.system),
              locale: Locale(appConfig.language),
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('vi', 'VN'),
                Locale('en', 'US'),
              ],
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}
