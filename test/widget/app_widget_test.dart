import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaidya/app/app.dart';
import 'package:vaidya/core/network/smtp_feedback_service.dart';
import 'package:vaidya/features/calculators/domain/calculator_registry.dart';
import 'package:vaidya/features/calculators/presentation/providers/app_providers.dart';
import 'package:vaidya/features/calculators/presentation/screens/calculator_detail_screen.dart';
import 'package:vaidya/features/calculators/presentation/screens/calculators_screen.dart';
import 'package:vaidya/features/calculators/presentation/screens/feedback_screen.dart';
import 'package:vaidya/features/calculators/presentation/screens/legal_info_screen.dart';
import 'package:vaidya/features/calculators/presentation/screens/settings_screen.dart';
import 'package:vaidya/features/calculators/presentation/widgets/liquid_floating_nav_bar.dart';

class _FakeSmtpFeedbackService extends SmtpFeedbackService {
  String? lastSubject;
  String? lastBody;
  int callCount = 0;

  @override
  Future<void> sendFeedback({
    required String subject,
    required String body,
  }) async {
    callCount++;
    lastSubject = subject;
    lastBody = body;
  }
}

Future<Widget> _createTestApp({
  SmtpFeedbackService? smtpService,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      if (smtpService != null)
        smtpFeedbackServiceProvider.overrideWithValue(smtpService),
    ],
    child: const VaidyaApp(),
  );
}

void main() {
  testWidgets('Home screen renders brand, greeting, favourites slot & 5 tabs', (
    tester,
  ) async {
    await tester.pumpWidget(await _createTestApp());
    await tester.pumpAndSettle();

    expect(find.text('VAIDYA'), findsOneWidget);
    expect(find.text('वैद्य'), findsOneWidget);
    expect(find.text('Namaskar, Doctor.'), findsOneWidget);
    expect(find.text('Favourites'), findsWidgets);
    expect(find.text('Pin Your Go-To Calculators'), findsOneWidget);
    expect(find.text('54 clinical tools'), findsOneWidget);

    // Five primary navigation destinations
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculators'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Search filters calculators and opens BMI without pre-filled result', (
    tester,
  ) async {
    await tester.pumpWidget(await _createTestApp());
    await tester.pumpAndSettle();

    // Search by clinical terminology
    await tester.enterText(
      find.byType(TextField).first,
      'Quetelet',
    );
    await tester.pumpAndSettle();
    expect(find.text('Body Mass Index (BMI)'), findsOneWidget);

    // Open BMI calculator
    await tester.tap(find.text('Body Mass Index (BMI)'));
    await tester.pumpAndSettle();

    // Strictly no result displayed before inputs entered
    expect(find.text('Step-by-Step Calculation'), findsNothing);
    expect(find.text('kg/m²'), findsNothing);

    // Enter weight and height
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '70');
    await tester.enterText(fields.at(1), '175');
    await tester.pumpAndSettle();

    // Instant calculation & explicit button calculation
    expect(find.text('22.9'), findsOneWidget);
    expect(find.text('kg/m²'), findsOneWidget);
    expect(find.textContaining('Asian Indian'), findsWidgets);

    // Tap Calculate explicitly to log history
    await tester.tap(find.widgetWithText(ElevatedButton, 'Calculate'));
    await tester.pumpAndSettle();

    // Reset clears values and removes result
    final resetFinder = find.text('Reset');
    await tester.scrollUntilVisible(
      resetFinder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(CalculatorDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(resetFinder);
    await tester.pumpAndSettle();
    expect(find.text('22.9'), findsNothing);
    expect(find.text('Step-by-Step Calculation'), findsNothing);
  });

  testWidgets('Favourites populate Home top slot, Favourites tab, and Dark Mode works', (
    tester,
  ) async {
    await tester.pumpWidget(await _createTestApp());
    await tester.pumpAndSettle();

    // Navigate to Calculators tab and open eGFR (CKD-EPI 2021)
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidFloatingNavBar),
        matching: find.text('Calculators'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('eGFR (CKD-EPI 2021)'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CalculatorsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('eGFR (CKD-EPI 2021)'));
    await tester.pumpAndSettle();

    // Toggle Favourite via AppBar button
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);

    // Go back to Calculators tab and return to Home tab
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidFloatingNavBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();

    // Tagged favourite now appears in place of Quick Access on Home (and Recently Used)
    expect(find.text('Pin Your Go-To Calculators'), findsNothing);
    expect(find.text('eGFR (CKD-EPI)'), findsWidgets);
    expect(find.text('Manage (1)'), findsOneWidget);

    // Check Favourites tab also shows eGFR
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidFloatingNavBar),
        matching: find.text('Favourites'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('eGFR (CKD-EPI 2021)'), findsOneWidget);

    // Switch to Settings and enable Dark mode
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });

  testWidgets('Liquid Floating Nav Bar animates between all 5 destinations', (
    tester,
  ) async {
    await tester.pumpWidget(await _createTestApp());
    await tester.pumpAndSettle();

    for (final label in ['Calculators', 'Favourites', 'History', 'Settings', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(LiquidFloatingNavBar),
          matching: find.text(label),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // Verify Calculators directory renders non-scrolling department filter pills & OB-GYN filtering
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidFloatingNavBar),
        matching: find.text('Calculators'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Departments & Categories'), findsOneWidget);
    expect(find.text('All Departments'), findsOneWidget);
    expect(find.text('OB-GYN'), findsOneWidget);
    await tester.tap(find.text('OB-GYN'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Bishop Score (Cervical Ripeness)'),
      150,
      scrollable: find
          .descendant(
            of: find.byType(CalculatorsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Bishop Score (Cervical Ripeness)'), findsOneWidget);
  });

  testWidgets('All 54 calculator detail screens render cleanly with empty state', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ids = CalculatorRegistry.all.map((c) => c.id).toList();
    expect(ids.length, 54);

    for (final id in ids) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (_) => CalculatorDetailScreen(calculatorId: id),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ElevatedButton, 'Calculate'), findsOneWidget);
      expect(find.text('Step-by-Step Calculation'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Settings Feedback form validates and sends directly via SMTP service', (
    tester,
  ) async {
    final fakeSmtp = _FakeSmtpFeedbackService();
    await tester.pumpWidget(await _createTestApp(smtpService: fakeSmtp));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(LiquidFloatingNavBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final feedbackTile = find.text('Send Feedback / Request Formula');
    await tester.scrollUntilVisible(
      feedbackTile,
      200,
      scrollable: settingsScroll,
    );
    await tester.drag(settingsScroll, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.ensureVisible(feedbackTile);
    await tester.pumpAndSettle();
    await tester.tap(feedbackTile);
    await tester.pumpAndSettle();

    expect(find.byType(FeedbackScreen), findsOneWidget);

    // Empty submit triggers validation without invoking SMTP
    final feedbackScroll = find
        .descendant(
          of: find.byType(FeedbackScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final sendBtn = find.widgetWithIcon(ElevatedButton, Icons.send_rounded);
    await tester.scrollUntilVisible(
      sendBtn,
      200,
      scrollable: feedbackScroll,
    );
    await tester.ensureVisible(sendBtn);
    await tester.pumpAndSettle();
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();
    expect(find.text('Please enter a subject or formula name.'), findsOneWidget);
    expect(fakeSmtp.callCount, 0);

    // Enter valid formula request and submit directly
    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'Dr. Test');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), 'Add SOFA Score');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(
      fields.at(2),
      'Please add full SOFA ICU organ dysfunction calculator.',
    );
    await tester.scrollUntilVisible(
      sendBtn,
      200,
      scrollable: feedbackScroll,
    );
    await tester.ensureVisible(sendBtn);
    await tester.pumpAndSettle();
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();

    expect(fakeSmtp.callCount, 1);
    expect(fakeSmtp.lastSubject, '[VAIDYA Formula Request] Add SOFA Score');
    expect(
      fakeSmtp.lastBody,
      contains('Please add full SOFA ICU organ dysfunction calculator.'),
    );
    expect(fakeSmtp.lastBody, contains('Developer: Amit Pujari'));
    expect(
      find.textContaining('Sent directly to the VAIDYA developer'),
      findsOneWidget,
    );
  });

  testWidgets('Settings About, Disclaimer & Privacy Policy show developer Amit Pujari', (
    tester,
  ) async {
    await tester.pumpWidget(await _createTestApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(LiquidFloatingNavBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    final settingsScroll = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final aboutTile = find.text('About VAIDYA');
    await tester.scrollUntilVisible(aboutTile, 200, scrollable: settingsScroll);
    await tester.drag(settingsScroll, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.ensureVisible(aboutTile);
    await tester.tap(aboutTile);
    await tester.pumpAndSettle();

    expect(find.byType(LegalInfoScreen), findsOneWidget);
    expect(find.text('Developed by Amit Pujari'), findsOneWidget);

    final legalScroll = find
        .descendant(
          of: find.byType(LegalInfoScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Medical Disclaimer'),
      150,
      scrollable: legalScroll,
    );
    expect(find.text('Medical Disclaimer'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Privacy Policy'),
      150,
      scrollable: legalScroll,
    );
    expect(find.text('Privacy Policy'), findsOneWidget);
  });

  testWidgets('Accessibility: 1.8x text scaling and compact 320x568 viewport have zero overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(await _createTestApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Traverse all 5 tabs under large font scaling + small screen
    for (final label in ['Calculators', 'Favourites', 'History', 'Settings', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(LiquidFloatingNavBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
