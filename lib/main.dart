import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/device_connect_screen.dart';
import 'screens/home_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/sugar_screen.dart';
import 'screens/iodine_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/day_report_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/news_screen.dart';

void main() {
  runApp(const IonaApp());
}

class IonaApp extends StatelessWidget {
  const IonaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IONA UI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.screenBg,
        fontFamily: AppFonts.ui,
        colorScheme: const ColorScheme.dark(primary: Colors.white),
        textTheme: AppFonts.textTheme,
        splashFactory: InkSparkle.splashFactory,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: SmoothPageTransitionsBuilder(),
            TargetPlatform.iOS: SmoothPageTransitionsBuilder(),
            TargetPlatform.linux: SmoothPageTransitionsBuilder(),
            TargetPlatform.macOS: SmoothPageTransitionsBuilder(),
            TargetPlatform.windows: SmoothPageTransitionsBuilder(),
          },
        ),
      ),
      initialRoute: '/welcome',
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/connect': (context) => const DeviceConnectScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/home': (context) => const HomeScreen(),
        '/weather': (context) => const WeatherScreen(),
        '/sugar': (context) => const SugarScreen(),
        '/iodine': (context) => const IodineScreen(),
        '/setup': (context) => const SetupScreen(),
        '/calendar': (context) => const CalendarScreen(),
        '/report': (context) => const DayReportScreen(),
        '/news': (context) => const NewsScreen(),
      },
    );
  }
}

class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}