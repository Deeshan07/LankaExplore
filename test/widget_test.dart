
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lanka_explore/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('LankaExplore app launches successfully',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: LankaExploreApp(),
          ),
        );

        // Allow the initial database operations to complete.
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));

        expect(find.byType(LankaExploreApp), findsOneWidget);
      });
}
