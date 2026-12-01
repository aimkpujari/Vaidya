# VAIDYA Known Limitations Report

1. **Clinical Scope & Non-Diagnostic Nature**:
   - All 20 calculators provide mathematical estimates or physiological ratios based on published equations and do not diagnose diseases, stage CKD independently, diagnose Long QT Syndrome, or prescribe medications/resuscitation fluids.
2. **Population & Validation Boundaries**:
   - **CKD-EPI 2021 eGFR**: Restricted to adults ≥18 years; pediatric patients require pediatric equations (e.g., CKiD/Bedside Schwartz).
   - **Devine IBW**: Derived for adults ≥5 feet (152.4 cm); shorter heights produce extrapolated estimates (and extreme short stature below the mathematical zero-crossing of the Devine equation is rejected).
   - **BMI**: Displays WHO international adult cutoffs and explicitly notes they are not interchangeable with Asian Indian risk thresholds or pediatric growth percentiles.
   - **Holliday-Segar Fluid**: Not suitable for neonates in early life, resuscitation, or states of altered ADH / cardiac / renal failure.
3. **Lab Assay & Unit Assumptions**:
   - **Anion Gap**: Assumes standard serum Na⁺, Cl⁻, HCO₃⁻ without K⁺; laboratory reference ranges vary depending on ion-selective electrode calibration.
   - **FENa**: Requires matching creatinine units for urine and serum samples and loses specificity with diuretic therapy, CKD, or sepsis.
   - **Serum Osmolality (SI Glucose)**: Uses the biochemically verified SI identity `1 mmol/L = 1 mOsm/kg` (matching `mg/dL ÷ 18`), documented in `FORMULAS_AND_REFERENCES.md`.
4. **Release Signing**:
   - `android/app/build.gradle.kts` currently references the debug signing configuration for local release APK generation (`flutter build apk --release`) without hardcoded production credentials. Play Store distribution requires provisioning a private release keystore.
5. **Android Hardware/Emulator Verification**:
   - Automated unit, widget, and integration tests execute via `flutter test`; live installation on a physical device or emulator depends on an active ADB-connected target.
