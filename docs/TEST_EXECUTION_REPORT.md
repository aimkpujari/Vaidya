# VAIDYA Test Execution Report

## Static Analysis

- Command: `flutter analyze`
- Result: **Passed** — `No issues found! (ran in 3.0s)`

## Automated Test Suite (`flutter test -r expanded`)

- Result: **Passed** — **59 / 59 tests passed** (`00:07 +59: All tests passed!`)

### Coverage Breakdown

1. **Unit Tests (`test/unit/calculators_unit_test.dart` — 46 tests, `test/unit/smtp_feedback_test.dart` — 5 tests)**
   - Clinical Formula Registry integrity (all 54 calculators across 11 hospital departments, unique IDs, Quick Access 6, multi-terminology search).
   - Independent reference verification, boundary values, missing/invalid/negative inputs, division-by-zero guards, unit conversions, and clinical safety warnings across all 54 calculators (20 core + 9 OB-GYN + 25 Indian hospital & specialty calculators).
   - `.env` parsing, App Password whitespace normalization, config-missing guards, full loopback RFC 5321/4954 `AUTH LOGIN` + Base64 MIME SMTP delivery verification (`amit.sam124@gmail.com` -> `amitkpujari@gmail.com`), and `535` authentication error handling.
2. **Widget Tests (`test/widget/app_widget_test.dart` — 7 tests)**
   - Home screen branding (`VAIDYA` / `वैद्य`), greeting, Favourites home section (replacing Quick Access), and 5 bottom tabs.
   - Live search (`Quetelet` -> BMI), empty initial result state, instant + explicit calculation, Asian Indian BMI comparison & threshold notice, and Reset.
   - Favourites bookmarking dynamically populates Home's top Favourites section & Favourites tab; Dark Mode toggle in Settings.
   - Animated Bubble `LiquidFloatingNavBar` transitions across all 5 destinations & non-scrolling department filtering.
   - Empty-state render verification across all 54 `CalculatorDetailScreen` instances.
   - Settings Feedback form validation and direct SMTP dispatch via `smtpFeedbackServiceProvider` without opening an external email app.
   - Settings About VAIDYA, Medical Disclaimer, and Privacy Policy screens displaying developer `Amit Pujari`.
3. **Offline End-to-End Flow Test (`test/integration_flow_test.dart` — 1 test)**
   - Search (`Payne`), calculate Corrected Calcium, verify result & ionized-calcium limitation, copy to clipboard, bookmark favourite, simulate cold app restart with persisted `SharedPreferences`, and verify Recently Used, Favourites (Home top slot & Favourites tab), and History persistence.
4. **Device Integration Test (`integration_test/app_test.dart`)**
   - Authored for on-device Android execution (`flutter test integration_test/app_test.dart`). Not executed on a physical/emulator Android device in this environment because the two pre-configured host AVDs lacked valid `config.ini` files and no physical ADB device was attached.

## Release APK Build

- Commands: `flutter build apk --release` and `flutter build apk --release --split-per-abi`
- Result: **Succeeded**
- Artifacts:
  - `build/app/outputs/flutter-apk/app-release.apk` (`131.2MB`)
  - `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk` (`43.9MB`)
  - `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (`44.5MB`)
  - `build/app/outputs/flutter-apk/app-x86_64-release.apk` (`44.9MB`)
