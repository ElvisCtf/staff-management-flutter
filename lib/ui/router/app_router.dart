import 'package:flutter/material.dart';

import '../../core/di/injector.dart';
import '../login/login_screen.dart';
import '../staff_directory/staff_directory_screen.dart';

/// Centralised route names + generation.
class AppRouter {
  const AppRouter._();

  static const String login = '/';
  static const String staffDirectory = '/staff';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute<void>(
          builder: (_) => LoginScreen(authRepository: sl()),
          settings: settings,
        );
      case staffDirectory:
        return MaterialPageRoute<void>(
          builder: (_) => StaffDirectoryScreen(
            staffRepository: sl(),
            sessionStore: sl(),
          ),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route for ${settings.name}')),
          ),
          settings: settings,
        );
    }
  }
}
