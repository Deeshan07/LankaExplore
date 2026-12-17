
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(
    const ProviderScope(
      child: LankaExploreApp(),
    ),
  );
}

class LankaExploreApp extends StatelessWidget {
  const LankaExploreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LankaExplore',
      theme: AppTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}
