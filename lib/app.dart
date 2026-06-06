import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';

class DolKiugiApp extends StatelessWidget {
  const DolKiugiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '돌 키우기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
