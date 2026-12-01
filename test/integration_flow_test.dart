import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaidya/app/app.dart';
import 'package:vaidya/features/calculators/presentation/providers/app_providers.dart';
import 'package:vaidya/features/calculators/presentation/screens/calculator_detail_screen.dart';

void main() {
  testWidgets(
    'End-to-end offline workflow: search, calculate, copy, favourite, restart persistence',
    (tester) async {
      String? copiedClipboard;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments as Map<dynamic, dynamic>;
          copiedClipboard = args['text'] as String?;
        }
        return null;
      });

      SharedPreferences.setMockInitialValues({});
      var prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const VaidyaApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Search for Corrected Calcium
      await tester.enterText(find.byType(TextField).first, 'Payne');
      await tester.pumpAndSettle();
      expect(find.text('Corrected Calcium'), findsOneWidget);

      // 2. Open calculator
      await tester.tap(find.text('Corrected Calcium'));
      await tester.pumpAndSettle();

      // 3. Enter values and calculate
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '8.0');
      await tester.enterText(fields.at(1), '2.5');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Calculate'));
      await tester.pumpAndSettle();

      // 4. Verify result and clinical limitation
      expect(find.text('9.20'), findsOneWidget);
      expect(find.textContaining('ionized calcium'), findsOneWidget);

      // 5. Copy result and bookmark favourite
      final copyBtn = find.byTooltip('Copy result');
      await tester.scrollUntilVisible(
        copyBtn,
        150,
        scrollable: find
            .descendant(
              of: find.byType(CalculatorDetailScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(copyBtn);
      await tester.pumpAndSettle();
      expect(find.text('Result copied to clipboard'), findsOneWidget);
      expect(copiedClipboard, contains('Corrected Calcium'));
      expect(copiedClipboard, contains('9.20 mg/dL'));

      await tester.tap(find.byTooltip('Add to favourites'));
      await tester.pumpAndSettle();

      // 6. Simulate offline app cold restart with persisted SharedPreferences
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const VaidyaApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Recently used & Favourites (top Home slot + Favourites tab) survived restart
      expect(find.text('Pin Your Go-To Calculators'), findsNothing);
      expect(find.text('Manage (1)'), findsOneWidget);
      expect(find.text('Recently Used'), findsOneWidget);
      expect(find.text('Corrected Ca'), findsWidgets);

      await tester.tap(find.text('Favourites').last);
      await tester.pumpAndSettle();
      expect(find.text('Corrected Calcium'), findsOneWidget);

      // History tab contains calculated entry
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('9.20 mg/dL'), findsOneWidget);
    },
  );
}
