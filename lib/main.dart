
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/di/injector.dart';
import 'ui/core/app_theme.dart';
import 'ui/router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _installCrashGuards();
  configureCoreDependencies();
  configureAuthDependencies();
  configureStaffDependencies();
  runApp(const StaffManagementApp());
}

/// Last line of defence so a stray error never tears down the running UI.
///
/// Sync framework errors are surfaced via the normal debug banner in dev and
/// swallowed in release; uncaught async errors are logged and considered
/// handled. No sensitive payloads (headers/tokens) are ever printed.
void _installCrashGuards() {
  FlutterError.onError = (details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else {
      debugPrint('UI error: ${details.exception.runtimeType}');
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught async error: ${error.runtimeType}');
    return true;
  };
}

class StaffManagementApp extends StatelessWidget {
  const StaffManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Staff Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRouter.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
