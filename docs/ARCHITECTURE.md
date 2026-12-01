# VAIDYA Application Architecture

## Overview

VAIDYA follows a **feature-first architecture** with strict separation between **Domain** (pure Dart clinical formulas, validation, and registry metadata), **Data** (offline `SharedPreferences` persistence), and **Presentation** (Riverpod state, GoRouter navigation, and Material 3 clinical UI).

```
lib/
├── main.dart                                  # App bootstrap & SharedPreferences injection
├── app/
│   └── app.dart                               # MaterialApp.router, ThemeMode binding
├── core/
│   ├── constants/
│   │   └── clinical_constants.dart            # Global disclaimer, version, privacy policy
│   ├── router/
│   │   └── app_router.dart                    # GoRouter 5-tab StatefulShellRoute + detail routes
│   └── theme/
│       ├── app_colors.dart                    # Navy/Teal clinical palette (Light & Dark)
│       └── app_theme.dart                     # 8-point spacing, typography, tabular figures
└── features/
    └── calculators/
        ├── domain/                            # Zero Flutter UI dependencies in engines
        │   ├── calculation_result.dart
        │   ├── calculator_category.dart
        │   ├── calculator_definition.dart
        │   ├── calculator_registry.dart       # Versioned registry (2026.1.0) & dispatcher
        │   ├── formula_reference.dart
        │   ├── input_validation.dart
        │   └── calculators/
        │       ├── general_calculators.dart
        │       ├── cardiovascular_calculators.dart
        │       ├── renal_calculators.dart
        │       ├── electrolyte_calculators.dart
        │       ├── hematology_calculators.dart
        │       └── infusion_calculators.dart
        ├── data/
        │   └── local_storage_repository.dart  # Offline storage (settings, favourites, recent, history)
        └── presentation/
            ├── providers/
            │   └── app_providers.dart         # Riverpod providers & filtered search state
            ├── screens/
            │   ├── main_shell_screen.dart     # 5-destination bottom navigation & Android back handling
            │   ├── home_screen.dart
            │   ├── calculators_screen.dart
            │   ├── favourites_screen.dart
            │   ├── history_screen.dart
            │   ├── calculator_detail_screen.dart
            │   ├── settings_screen.dart
            │   ├── formula_references_screen.dart
            │   └── legal_info_screen.dart
            └── widgets/
                ├── calculator_card.dart
                ├── clinical_input_field.dart
                ├── formula_info_sheet.dart
                ├── result_panel.dart
                └── vaidya_logo.dart
```

## Key Architectural Guarantees

1. **Pure Domain Calculation Engine**: All 20 calculators execute in pure Dart functions taking raw `Map<String, dynamic>` inputs and returning an immutable `CalculationResult` without intermediate rounding.
2. **Unpopulated Live Forms**: Numeric fields always initialize empty. `CalculatorDetailScreen` suppresses `ResultPanel` whenever required fields are missing or invalid.
3. **Offline & Minimal Permissions**: `AndroidManifest.xml` declares zero dangerous permissions (no contacts, location, microphone, storage, or production internet permission).
4. **Navigation State**: `GoRouter` `StatefulShellRoute.indexedStack` preserves scroll and filter state across the 5 primary destinations (`Home`, `Calculators`, `Favourites`, `History`, `Settings`), while `PopScope` returns non-Home tabs to `Home` before exiting on Android Back.
