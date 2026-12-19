
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/theme/app_theme.dart';
import 'screens/main_navigation.dart';
import 'services/firestore_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  try {
    await FirestoreService.instance.seedDestinations();
    debugPrint('SUCCESS: Destinations uploaded to Firestore.');
  } catch (error, stackTrace) {
    debugPrint('FIRESTORE ERROR: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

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
