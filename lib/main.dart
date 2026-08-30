import 'package:flutter/material.dart';

import 'core/di/injector.dart';
import 'ui/core/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureCoreDependencies();
  runApp(const StaffManagementApp());
}

class StaffManagementApp extends StatelessWidget {
  const StaffManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Staff Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(body: Center(child: Text('Staff Management'))),
    );
  }
}
