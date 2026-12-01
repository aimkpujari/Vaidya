# VAIDYA (वैद्य)

**Your Everyday Clinical Companion**

VAIDYA is an offline-first, clinical calculation support Android application built with Flutter for physicians, specialists, medical residents, and healthcare professionals.

## Features

- **20 Verified Clinical Calculators** across 6 specialties (General Health, Cardiovascular, Renal, Electrolytes & Metabolic, Hematology, Medication & Infusion).
- **100% Offline**: Zero network requests, no login, no ads, no third-party telemetry.
- **Privacy-Preserving History**: Local calculation history contains only numeric parameters and calculated outputs—never patient names, phone numbers, or personally identifiable information.
- **Clinical Safety First**:
  - No results shown before required inputs are entered; no fabricated default patient values.
  - Step-by-step arithmetic breakdown, formula equations, authoritative citations, and explicit clinical limitations on every calculator.
  - Input validation against division by zero, negative numbers, and impossible combinations (e.g., SBP ≤ DBP, Neutrophils + Bands > 100%).
- **Consult-Friendly UX**: Quick Access 6, instant search by calculator name, abbreviation, or clinical terminology (e.g., *Quetelet*, *Katz*, *CKD-EPI*, *Holliday-Segar*), Latest 5 Recently Used, Favourites, Copy/Share, and Light / Dark / System themes.

## Installation (Android APK)

1. Locate the built APK at:
   `build/app/outputs/flutter-apk/app-release.apk`
2. Install onto a connected Android device (API 23 / Android 6.0 or higher) via ADB:
   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```
   Or transfer `app-release.apk` to your Android device and open it to install (enabling *Install unknown apps* if prompted).

## Build & Test Instructions

Prerequisites: Flutter SDK (`>= 3.47.0`), Dart SDK (`>= 3.13.0`), Android SDK with Java 17.

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Static analysis
flutter analyze

# 3. Run unit and widget tests
flutter test

# 4. Run integration tests (on host or connected Android emulator/device)
flutter test integration_test/app_test.dart

# 5. Build release APK
flutter build apk --release
```

### Release Signing Note

For local/development evaluation, `android/app/build.gradle.kts` uses the default debug signing config so `flutter build apk --release` produces an installable APK without hardcoding credentials. Before publishing to Google Play Store, configure a secure release keystore (`key.properties` + `signingConfigs.release`) outside version control.

## Documentation

- [Application Architecture](docs/ARCHITECTURE.md)
- [Formulas & Clinical References](docs/FORMULAS_AND_REFERENCES.md)
- [Known Limitations Report](docs/KNOWN_LIMITATIONS.md)
- [Test Execution Report](docs/TEST_EXECUTION_REPORT.md)

## Disclaimer

> VAIDYA is a clinical calculation support tool intended for use by qualified healthcare professionals. Results are estimates and must be interpreted in the context of the patient's clinical condition. The application does not replace clinical judgment, institutional protocols or professional medical advice.
