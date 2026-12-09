import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/create_ticket_screen.dart';
import 'screens/home_shell.dart';
import 'screens/splash_screen.dart';
import 'screens/summary_settings_screen.dart';
import 'screens/ticket_detail_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController()..initialize();
  runApp(CampusItApp(controller: controller));
}

class CampusItApp extends StatelessWidget {
  const CampusItApp({
    super.key,
    required this.controller,
    this.initialRoute = '/',
  });

  final AppController controller;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Campus IT Desk',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          locale: controller.locale,
          supportedLocales: const [
            Locale('en'),
            Locale('id'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: initialRoute,
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/':
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => SplashScreen(controller: controller),
                );
              case '/home':
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => HomeShell(controller: controller),
                );
              case '/create':
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => CreateTicketScreen(
                    controller: controller,
                    isStandaloneRoute: true,
                  ),
                );
              case '/detail':
                final ticketId = settings.arguments as String? ?? '';
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => TicketDetailScreen(
                    controller: controller,
                    ticketId: ticketId,
                  ),
                );
              case '/settings':
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => SummarySettingsScreen(
                    controller: controller,
                    isStandaloneRoute: true,
                  ),
                );
              default:
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => SplashScreen(controller: controller),
                );
            }
          },
        );
      },
    );
  }
}
