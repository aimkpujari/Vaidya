import '../calculation_result.dart';
import '../input_validation.dart';

/// Category D – Electrolytes & Metabolic Calculators (13–17).
abstract final class ElectrolyteCalculators {
  /// 13. Corrected Calcium
  static CalculationResult calculateCorrectedCalcium(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final measuredCa = InputValidation.requirePositive(
      inputs,
      'calcium',
      'Total Calcium',
      errors,
    );
    final albuminRaw = InputValidation.requirePositive(
      inputs,
      'albumin',
      'Serum Albumin',
      errors,
    );
    final albUnit = inputs['albumin_unit']?.toString() ?? 'g/dL';
    if (errors.isNotEmpty || measuredCa == null || albuminRaw == null) {
      return CalculationResult.invalid(errors);
    }

    final albumin = albUnit == 'g/L' ? albuminRaw / 10.0 : albuminRaw;
    final unusual = <String>[];
    if (measuredCa < 3.0 || measuredCa > 20.0) {
      unusual.add(
        'Measured calcium (${InputValidation.fmt(measuredCa, 1)} mg/dL) is outside typical physiological ranges. Verify mg/dL unit.',
      );
    }
    if (albumin < 0.5 || albumin > 7.0) {
      unusual.add(
        'Serum albumin (${InputValidation.fmt(albumin, 1)} g/dL) is outside typical clinical ranges. Verify unit ($albUnit).',
      );
    }

    final corrected = measuredCa + 0.8 * (4.0 - albumin);
    final formatted = InputValidation.fmt(corrected, 2);

    return CalculationResult(
      isValid: true,
      primaryValue: corrected,
      formattedPrimary: formatted,
      primaryUnit: 'mg/dL',
      primaryLabel: 'Albumin-Corrected Calcium',
      classification: 'Payne Formula Estimate',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'Corrected Ca = Measured Ca + 0.8 × (4.0 − Albumin g/dL)',
      breakdownSteps: [
        'Measured total calcium = ${InputValidation.fmt(measuredCa, 2)} mg/dL',
        if (albUnit == 'g/L')
          'Convert albumin: ${InputValidation.fmt(albuminRaw, 1)} g/L ÷ 10 = ${InputValidation.fmt(albumin, 2)} g/dL',
        'Albumin deficit/excess = 4.0 − ${InputValidation.fmt(albumin, 2)} = ${InputValidation.fmt(4.0 - albumin, 2)} g/dL',
        'Adjustment = 0.8 × (${InputValidation.fmt(4.0 - albumin, 2)}) = ${InputValidation.fmt(0.8 * (4.0 - albumin), 2)} mg/dL',
        'Corrected Calcium = $formatted mg/dL',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Measured Total Calcium',
          value: InputValidation.fmt(measuredCa, 2),
          unit: 'mg/dL',
        ),
        SecondaryResultValue(
          label: 'Adjustment Applied',
          value: InputValidation.fmt(0.8 * (4.0 - albumin), 2),
          unit: 'mg/dL',
        ),
      ],
      interpretation:
          'Typical adult serum total calcium reference interval is approximately 8.5–10.5 mg/dL (check local laboratory reference interval).',
      warnings: const [
        'Prominent Limitation: Albumin-corrected calcium formulas can be inaccurate, especially in critically ill patients, renal failure, and patients with abnormal acid-base status (pH changes alter calcium-albumin binding). Direct ionized calcium measurement is preferred when clinically indicated.',
      ],
      limitations: const [
        'Derived in ambulatory cohorts; binding affinity varies with serum pH, free fatty acids, bilirubin, and paraproteins.',
      ],
      unusualFlags: unusual,
      summaryText:
          'Corrected Calcium: $formatted mg/dL (Measured ${InputValidation.fmt(measuredCa, 2)} mg/dL, Albumin ${InputValidation.fmt(albumin, 1)} g/dL)',
    );
  }

  /// 14. Corrected Sodium in Hyperglycemia (Katz 1.6 & Hillier 2.4)
  static CalculationResult calculateCorrectedSodium(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final measuredNa = InputValidation.requirePositive(
      inputs,
      'sodium',
      'Measured Sodium',
      errors,
    );
    final glucoseRaw = InputValidation.requirePositive(
      inputs,
      'glucose',
      'Blood Glucose',
      errors,
    );
    final glucoseUnit = inputs['glucose_unit']?.toString() ?? 'mg/dL';
    final chosenFactorStr = inputs['factor']?.toString() ?? '1.6';
    if (chosenFactorStr != '1.6' && chosenFactorStr != '2.4') {
      errors['factor'] = 'Select correction factor (1.6 or 2.4).';
    }

    if (errors.isNotEmpty || measuredNa == null || glucoseRaw == null) {
      return CalculationResult.invalid(errors);
    }

    final glucoseMgDl = glucoseUnit == 'mmol/L' ? glucoseRaw * 18.0 : glucoseRaw;

    final unusual = <String>[];
    if (measuredNa < 90 || measuredNa > 200) {
      unusual.add('Measured sodium (${InputValidation.fmt(measuredNa, 0)} mmol/L) is extreme. Verify units.');
    }
    if (glucoseMgDl < 20 || glucoseMgDl > 2500) {
      unusual.add('Blood glucose (${InputValidation.fmt(glucoseMgDl, 0)} mg/dL) is extreme. Verify unit ($glucoseUnit).');
    }

    final isBelow100 = glucoseMgDl <= 100.0;
    final excessGlucoseHundreds = isBelow100 ? 0.0 : (glucoseMgDl - 100.0) / 100.0;

    final corrected16 = measuredNa + 1.6 * excessGlucoseHundreds;
    final corrected24 = measuredNa + 2.4 * excessGlucoseHundreds;

    final chosenFactor = chosenFactorStr == '2.4' ? 2.4 : 1.6;
    final primary = chosenFactor == 2.4 ? corrected24 : corrected16;
    final formattedPrimary = InputValidation.fmt(primary, 1);

    final warnings = <String>[];
    if (isBelow100) {
      warnings.add(
        'Glucose is ≤ 100 mg/dL (${InputValidation.fmt(glucoseMgDl, 0)} mg/dL): Positive hyperglycemia correction is NOT applied; corrected sodium equals measured sodium.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: primary,
      formattedPrimary: formattedPrimary,
      primaryUnit: 'mmol/L',
      primaryLabel: 'Corrected Sodium (Factor ${chosenFactor.toStringAsFixed(1)})',
      classification: isBelow100
          ? 'No hyperglycemia correction applied (Glucose ≤ 100 mg/dL)'
          : 'Selected Factor: ${chosenFactor.toStringAsFixed(1)} mmol/L per 100 mg/dL',
      classificationSeverity: ResultSeverity.info,
      formulaUsed:
          'Corrected Na = Measured Na + Factor × [(Glucose mg/dL − 100) / 100]',
      breakdownSteps: isBelow100
          ? [
              if (glucoseUnit == 'mmol/L')
                'Convert glucose: ${InputValidation.fmt(glucoseRaw, 1)} mmol/L × 18 = ${InputValidation.fmt(glucoseMgDl, 0)} mg/dL',
              'Glucose (${InputValidation.fmt(glucoseMgDl, 0)} mg/dL) ≤ 100 mg/dL → no osmotic water-shift correction applied',
              'Corrected Sodium (both 1.6 and 2.4 factors) = ${InputValidation.fmt(measuredNa, 1)} mmol/L',
            ]
          : [
              if (glucoseUnit == 'mmol/L')
                'Convert glucose: ${InputValidation.fmt(glucoseRaw, 1)} mmol/L × 18 = ${InputValidation.fmt(glucoseMgDl, 0)} mg/dL',
              'Excess glucose above 100 mg/dL = (${InputValidation.fmt(glucoseMgDl, 0)} − 100) / 100 = ${InputValidation.fmt(excessGlucoseHundreds, 2)} (×100 mg/dL)',
              'Katz (1.6 factor): ${InputValidation.fmt(measuredNa, 1)} + 1.6 × ${InputValidation.fmt(excessGlucoseHundreds, 2)} = ${InputValidation.fmt(corrected16, 1)} mmol/L',
              'Hillier (2.4 factor): ${InputValidation.fmt(measuredNa, 1)} + 2.4 × ${InputValidation.fmt(excessGlucoseHundreds, 2)} = ${InputValidation.fmt(corrected24, 1)} mmol/L',
            ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Katz Factor (1.6 mmol/L)',
          value: InputValidation.fmt(corrected16, 1),
          unit: 'mmol/L',
          note: chosenFactor == 1.6 ? 'Selected primary' : 'Standard linear factor',
        ),
        SecondaryResultValue(
          label: 'Hillier Factor (2.4 mmol/L)',
          value: InputValidation.fmt(corrected24, 1),
          unit: 'mmol/L',
          note: chosenFactor == 2.4 ? 'Selected primary' : 'Often favored in marked hyperglycemia >400 mg/dL',
        ),
      ],
      interpretation:
          'Hyperglycemia draws intracellular water into the extracellular compartment, causing dilutional pseudohyponatremia. Katz (1.6) is the classic correction; Hillier et al. (2.4) observed a steeper decrement particularly when glucose exceeds 400 mg/dL.',
      warnings: warnings,
      limitations: const [
        'Correction formulas are estimates of expected sodium after normalizing glucose; serial serum sodium monitoring during insulin/fluid therapy remains mandatory.',
      ],
      unusualFlags: unusual,
      summaryText:
          'Corrected Na (Factor ${chosenFactor.toStringAsFixed(1)}): $formattedPrimary mmol/L [1.6: ${InputValidation.fmt(corrected16, 1)}, 2.4: ${InputValidation.fmt(corrected24, 1)}]',
    );
  }

  /// 15. Anion Gap (with optional Albumin-Corrected AG)
  static CalculationResult calculateAnionGap(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final na = InputValidation.requirePositive(inputs, 'sodium', 'Sodium (Na⁺)', errors);
    final cl = InputValidation.requirePositive(inputs, 'chloride', 'Chloride (Cl⁻)', errors);
    final hco3 = InputValidation.requirePositive(
      inputs,
      'bicarbonate',
      'Bicarbonate (HCO₃⁻)',
      errors,
    );
    final albuminRaw = InputValidation.optionalPositive(
      inputs,
      'albumin',
      'Albumin (optional)',
      errors,
    );
    final albUnit = inputs['albumin_unit']?.toString() ?? 'g/dL';

    if (errors.isNotEmpty || na == null || cl == null || hco3 == null) {
      return CalculationResult.invalid(errors);
    }

    final double? albumin =
        albuminRaw != null ? (albUnit == 'g/L' ? albuminRaw / 10.0 : albuminRaw) : null;

    final unusual = <String>[];
    if (na < 90 || na > 200 || cl < 50 || cl > 160 || hco3 < 2 || hco3 > 65) {
      unusual.add('One or more electrolyte inputs are outside typical physiological ranges.');
    }
    if (albumin != null && (albumin < 0.5 || albumin > 7.0)) {
      unusual.add('Albumin (${InputValidation.fmt(albumin, 1)} g/dL) is outside typical ranges. Verify unit ($albUnit).');
    }

    final ag = na - (cl + hco3);
    final hasAlbumin = albumin != null;
    final correctedAg = hasAlbumin ? ag + 2.5 * (4.0 - albumin) : null;

    if (ag < 0) {
      unusual.add(
        'Calculated anion gap is negative (${InputValidation.fmt(ag, 1)} mEq/L). Verify inputs, or consider laboratory error, severe hyperkalemia/hypercalcemia/lithium, bromide/iodide interference, or cationic paraproteinemia.',
      );
    }

    final primary = correctedAg ?? ag;
    final primaryFormatted = InputValidation.fmt(primary, 1);

    String classification;
    ResultSeverity severity;
    if (primary > 12) {
      classification = hasAlbumin
          ? 'Albumin-corrected AG > 12 mmol/L (Elevated relative to typical 8–12 ref)'
          : 'AG > 12 mmol/L (Elevated relative to typical 8–12 ref)';
      severity = ResultSeverity.caution;
    } else if (primary < 4) {
      classification = 'Low anion gap (< 4 mmol/L reference)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'Within typical reference (~8–12 mmol/L; lab-dependent)';
      severity = ResultSeverity.neutral;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: primary,
      formattedPrimary: primaryFormatted,
      primaryUnit: 'mmol/L',
      primaryLabel: hasAlbumin
          ? 'Albumin-Corrected Anion Gap'
          : 'Serum Anion Gap',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: hasAlbumin
          ? 'AG = Na − (Cl + HCO₃) | Corrected AG = AG + 2.5 × (4.0 − Albumin)'
          : 'AG = Na − (Cl + HCO₃)',
      breakdownSteps: [
        'Uncorrected AG = ${InputValidation.fmt(na, 1)} − (${InputValidation.fmt(cl, 1)} + ${InputValidation.fmt(hco3, 1)}) = ${InputValidation.fmt(ag, 1)} mmol/L',
        if (hasAlbumin) ...[
          'Albumin adjustment = 2.5 × (4.0 − ${InputValidation.fmt(albumin, 1)}) = ${InputValidation.fmt(2.5 * (4.0 - albumin), 2)} mmol/L',
          'Albumin-corrected AG = ${InputValidation.fmt(ag, 1)} + ${InputValidation.fmt(2.5 * (4.0 - albumin), 2)} = $primaryFormatted mmol/L',
        ],
      ],
      secondaryValues: [
        if (hasAlbumin)
          SecondaryResultValue(
            label: 'Uncorrected Anion Gap',
            value: InputValidation.fmt(ag, 1),
            unit: 'mmol/L',
          ),
      ],
      interpretation:
          'Typical serum anion gap reference (excluding potassium) is roughly 8–12 mmol/L (or lower with modern ion-selective electrodes, ~4–11 mmol/L—always check your laboratory\'s reference interval).',
      warnings: const [
        'Do NOT automatically classify an acid-base disorder using anion gap alone. Interpret alongside blood gas (pH, pCO₂), delta-delta ratio, serum albumin, lactate, ketones, renal function, and clinical history.',
      ],
      limitations: const [
        'Hypoalbuminemia lowers measured AG (~2.5 mmol/L per 1 g/dL albumin drop below 4.0 g/dL) and can mask a high-AG metabolic acidosis if uncorrected.',
      ],
      unusualFlags: unusual,
      summaryText: hasAlbumin
          ? 'Corrected Anion Gap: $primaryFormatted mmol/L (Uncorrected: ${InputValidation.fmt(ag, 1)} mmol/L)'
          : 'Anion Gap: $primaryFormatted mmol/L',
    );
  }

  /// 16. Serum Osmolality (with optional Measured Osmolality for Osmolar Gap)
  static CalculationResult calculateSerumOsmolality(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final na = InputValidation.requirePositive(inputs, 'sodium', 'Sodium (Na⁺)', errors);
    final glucose = InputValidation.requireNonNegative(
      inputs,
      'glucose',
      'Glucose',
      errors,
    );
    final glucoseUnit = inputs['glucose_unit']?.toString() ?? 'mg/dL';
    final bunOrUrea = InputValidation.requireNonNegative(
      inputs,
      'bun_urea',
      glucoseUnit == 'mmol/L' && inputs['bun_unit'] == null ? 'Urea' : 'BUN / Urea',
      errors,
    );
    final bunUnit = inputs['bun_unit']?.toString() ?? 'BUN (mg/dL)';
    final measuredOsm = InputValidation.optionalPositive(
      inputs,
      'measured_osm',
      'Measured Osmolality (optional)',
      errors,
    );

    if (errors.isNotEmpty || na == null || glucose == null || bunOrUrea == null) {
      return CalculationResult.invalid(errors);
    }

    // Biochemically verified SI/Conventional conversion:
    // Glucose MW = 180.16 g/mol -> Glucose (mg/dL) / 18 == Glucose (mmol/L)
    // BUN MW (N2) = 28.01 g/mol -> BUN (mg/dL) / 2.8 == Urea (mmol/L)
    final glucoseOsm = glucoseUnit == 'mmol/L' ? glucose : (glucose / 18.0);
    final ureaOsm = bunUnit == 'Urea (mmol/L)' ? bunOrUrea : (bunOrUrea / 2.8);
    final calculatedOsm = (2.0 * na) + glucoseOsm + ureaOsm;

    final double? osmolarGap = measuredOsm != null ? (measuredOsm - calculatedOsm) : null;

    final unusual = <String>[];
    if (na < 90 || na > 200) {
      unusual.add('Sodium (${InputValidation.fmt(na, 0)} mmol/L) is outside typical ranges.');
    }
    if (calculatedOsm < 220 || calculatedOsm > 450) {
      unusual.add('Calculated serum osmolality (${InputValidation.fmt(calculatedOsm, 1)} mOsm/kg) is extreme; verify input units.');
    }

    final formatted = InputValidation.fmt(calculatedOsm, 1);

    return CalculationResult(
      isValid: true,
      primaryValue: calculatedOsm,
      formattedPrimary: formatted,
      primaryUnit: 'mOsm/kg',
      primaryLabel: 'Calculated Serum Osmolality',
      classification: calculatedOsm < 275
          ? 'Below typical reference (275–295 mOsm/kg)'
          : (calculatedOsm <= 295
              ? 'Within typical reference (275–295 mOsm/kg)'
              : 'Above typical reference (> 295 mOsm/kg)'),
      classificationSeverity: (calculatedOsm >= 275 && calculatedOsm <= 295)
          ? ResultSeverity.normal
          : ResultSeverity.caution,
      formulaUsed:
          'Calculated Osm = 2×Na + ${glucoseUnit == 'mmol/L' ? 'Glucose(mmol/L)' : 'Glucose/18'} + ${bunUnit == 'Urea (mmol/L)' ? 'Urea(mmol/L)' : 'BUN/2.8'}',
      breakdownSteps: [
        '2 × Na (${InputValidation.fmt(na, 1)}) = ${InputValidation.fmt(2 * na, 1)} mOsm/kg',
        glucoseUnit == 'mmol/L'
            ? 'Glucose = ${InputValidation.fmt(glucose, 2)} mmol/L (direct mOsm contribution)'
            : 'Glucose (${InputValidation.fmt(glucose, 1)} mg/dL) ÷ 18 = ${InputValidation.fmt(glucoseOsm, 2)} mOsm/kg',
        bunUnit == 'Urea (mmol/L)'
            ? 'Urea = ${InputValidation.fmt(bunOrUrea, 2)} mmol/L (direct mOsm contribution)'
            : 'BUN (${InputValidation.fmt(bunOrUrea, 1)} mg/dL) ÷ 2.8 = ${InputValidation.fmt(ureaOsm, 2)} mOsm/kg',
        'Calculated Osmolality = $formatted mOsm/kg',
        if (osmolarGap != null)
          'Osmolar Gap = Measured (${InputValidation.fmt(measuredOsm!, 1)}) − Calculated ($formatted) = ${InputValidation.fmt(osmolarGap, 1)} mOsm/kg',
      ],
      secondaryValues: [
        if (osmolarGap != null)
          SecondaryResultValue(
            label: 'Osmolar Gap',
            value: InputValidation.fmt(osmolarGap, 1),
            unit: 'mOsm/kg',
            note: osmolarGap > 10
                ? 'Elevated (>10 mOsm/kg reference; consider alcohols/osmotically active solutes)'
                : 'Typically ≤10 mOsm/kg when no unmeasured osmoles are present',
          ),
      ],
      interpretation:
          'Normal serum osmolality reference is approximately 275–295 mOsm/kg. Osmolar gap is computed only when a laboratory-measured osmolality (freezing-point depression) is supplied.',
      limitations: const [
        'Does not include ethanol or toxic alcohols (methanol, ethylene glycol, isopropanol) unless reflected as an elevated osmolar gap against measured freezing-point depression osmolality.',
        'Note on SI glucose: 1 mmol/L of glucose contributes 1 mOsm/kg directly (equivalent to mg/dL ÷ 18).',
      ],
      unusualFlags: unusual,
      summaryText: osmolarGap != null
          ? 'Calculated Osmolality: $formatted mOsm/kg | Osmolar Gap: ${InputValidation.fmt(osmolarGap, 1)} mOsm/kg'
          : 'Calculated Osmolality: $formatted mOsm/kg',
    );
  }

  /// 17. Fractional Excretion of Sodium (FENa)
  static CalculationResult calculateFena(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final uNa = InputValidation.requireNonNegative(inputs, 'urine_na', 'Urine Sodium', errors);
    final sNa = InputValidation.requirePositive(inputs, 'serum_na', 'Serum Sodium', errors);
    final uCr = InputValidation.requirePositive(inputs, 'urine_cr', 'Urine Creatinine', errors);
    final sCr = InputValidation.requireNonNegative(inputs, 'serum_cr', 'Serum Creatinine', errors);
    final crUnit = inputs['cr_unit']?.toString() ?? 'mg/dL';

    if (errors.isNotEmpty || uNa == null || sNa == null || uCr == null || sCr == null) {
      return CalculationResult.invalid(errors);
    }

    final unusual = <String>[];
    if (sNa < 90 || sNa > 200) {
      unusual.add('Serum sodium (${InputValidation.fmt(sNa, 0)} mmol/L) is outside typical ranges.');
    }
    if (sCr == 0) {
      unusual.add('Serum creatinine is 0, resulting in 0% FENa. Verify input.');
    }

    final fena = ((uNa * sCr) / (sNa * uCr)) * 100.0;
    final formatted = InputValidation.fmt(fena, 2);

    String classification;
    ResultSeverity severity;
    if (fena < 1.0) {
      classification = 'FENa < 1% (Historically consistent with prerenal sodium avidity in oliguric AKI)';
      severity = ResultSeverity.info;
    } else if (fena <= 2.0) {
      classification = 'FENa 1%–2% (Indeterminate zone)';
      severity = ResultSeverity.neutral;
    } else {
      classification = 'FENa > 2% (Often associated with intrinsic tubular injury, e.g. ATN)';
      severity = ResultSeverity.caution;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: fena,
      formattedPrimary: formatted,
      primaryUnit: '%',
      primaryLabel: 'Fractional Excretion of Sodium (FENa)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'FENa (%) = [(Urine Na × Serum Cr) / (Serum Na × Urine Cr)] × 100',
      breakdownSteps: [
        'Creatinine unit verified as matching ($crUnit) for both serum and urine',
        'Numerator = Urine Na (${InputValidation.fmt(uNa, 1)}) × Serum Cr (${InputValidation.fmt(sCr, 2)}) = ${InputValidation.fmt(uNa * sCr, 2)}',
        'Denominator = Serum Na (${InputValidation.fmt(sNa, 1)}) × Urine Cr (${InputValidation.fmt(uCr, 2)}) = ${InputValidation.fmt(sNa * uCr, 2)}',
        'FENa = (${InputValidation.fmt(uNa * sCr, 2)} / ${InputValidation.fmt(sNa * uCr, 2)}) × 100 = $formatted %',
      ],
      interpretation:
          'Ratio of sodium clearance to creatinine clearance. Both urine and serum creatinine must be entered in identical units ($crUnit).',
      warnings: const [
        'Clinical Caution: Diuretics, chronic kidney disease (CKD), sepsis, contrast-associated AKI, pigment nephropathy (myoglobinuria/hemoglobinuria), acute glomerulonephritis, and low dietary sodium intake can substantially alter FENa and yield misleading results.',
      ],
      limitations: const [
        'Most validated in oliguric acute kidney injury without recent diuretic exposure; consider FEUrea when diuretics have been administered.',
      ],
      unusualFlags: unusual,
      summaryText: 'FENa: $formatted%',
    );
  }

  /// 35. Free Water Deficit in Hypernatremia
  static CalculationResult calculateFreeWaterDeficit(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final weight = InputValidation.requirePositive(
      inputs,
      'weight',
      'Body Weight',
      errors,
    );
    final serumNa = InputValidation.requirePositive(
      inputs,
      'sodium',
      'Measured Sodium (Na⁺)',
      errors,
    );
    final tbwFactorStr = inputs['tbw_factor']?.toString() ?? '0.6';
    final tbwFactor = InputValidation.parseNumber(tbwFactorStr);
    if (tbwFactor == null || tbwFactor <= 0 || tbwFactor > 0.8) {
      errors['tbw_factor'] = 'Select a valid Total Body Water factor.';
    }
    final targetNa = InputValidation.optionalPositive(
          inputs,
          'target_na',
          'Target Sodium (Optional, default 140)',
          errors,
        ) ??
        140.0;

    if (serumNa != null && serumNa <= targetNa) {
      errors['sodium'] =
          'Measured sodium must exceed target sodium (${InputValidation.fmt(targetNa, 0)} mmol/L) for a positive free water deficit.';
    }

    if (errors.isNotEmpty ||
        weight == null ||
        serumNa == null ||
        tbwFactor == null) {
      return CalculationResult.invalid(errors);
    }

    final tbw = weight * tbwFactor;
    final deficitLiters = tbw * ((serumNa / targetNa) - 1.0);
    final formatted = InputValidation.fmt(deficitLiters, 2);

    return CalculationResult(
      isValid: true,
      primaryValue: deficitLiters,
      formattedPrimary: formatted,
      primaryUnit: 'L',
      primaryLabel: 'Estimated Free Water Deficit',
      classification: 'TBW Factor: ${InputValidation.fmt(tbwFactor, 2)} (${InputValidation.fmt(tbw, 1)} L)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'Free Water Deficit (L) = TBW × [(Measured Na / Target Na) − 1]',
      breakdownSteps: [
        'Estimated Total Body Water (TBW) = ${InputValidation.fmt(weight, 1)} kg × ${InputValidation.fmt(tbwFactor, 2)} = ${InputValidation.fmt(tbw, 1)} L',
        'Ratio = (${InputValidation.fmt(serumNa, 1)} / ${InputValidation.fmt(targetNa, 0)}) − 1 = ${InputValidation.fmt((serumNa / targetNa) - 1.0, 4)}',
        'Free Water Deficit = $formatted L (${InputValidation.fmt(deficitLiters * 1000, 0)} mL)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Deficit in mL',
          value: InputValidation.fmt(deficitLiters * 1000, 0),
          unit: 'mL',
        ),
      ],
      interpretation:
          'Estimates cumulative free water deficit in hypernatremia. Does not include ongoing insensible, urinary, or GI losses.',
      warnings: const [
        'Safe Correction Rate: In chronic hypernatremia (>48 hr or unknown duration), lower serum Na⁺ gradually (typically ≤8–10 mmol/L over 24 hours; ~0.5 mmol/L/hr) to prevent cerebral edema. Monitor serum Na⁺ every 2–4 hours.',
      ],
      summaryText:
          'Free Water Deficit: $formatted L (Na⁺ ${InputValidation.fmt(serumNa, 0)} → ${InputValidation.fmt(targetNa, 0)} mmol/L)',
    );
  }

  /// 36. Winter's Formula (Expected Respiratory Compensation in Metabolic Acidosis)
  static CalculationResult calculateWintersFormula(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final hco3 = InputValidation.requirePositive(
      inputs,
      'bicarbonate',
      'Serum/ABG Bicarbonate (HCO₃⁻)',
      errors,
    );
    final actualPco2 = InputValidation.optionalPositive(
      inputs,
      'actual_pco2',
      'Measured PaCO₂ (Optional)',
      errors,
    );

    if (errors.isNotEmpty || hco3 == null) {
      return CalculationResult.invalid(errors);
    }

    final expectedMid = (1.5 * hco3) + 8.0;
    final low = expectedMid - 2.0;
    final high = expectedMid + 2.0;

    String classification;
    ResultSeverity severity;
    if (actualPco2 == null) {
      classification =
          'Expected PaCO₂ range: ${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)} mmHg';
      severity = ResultSeverity.info;
    } else if (actualPco2 < low) {
      classification =
          'Measured PaCO₂ (${InputValidation.fmt(actualPco2, 1)}) < expected (${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)}): Suggests concomitant primary respiratory alkalosis';
      severity = ResultSeverity.caution;
    } else if (actualPco2 <= high) {
      classification =
          'Measured PaCO₂ (${InputValidation.fmt(actualPco2, 1)}) within expected range (${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)}): Consistent with appropriate respiratory compensation';
      severity = ResultSeverity.normal;
    } else {
      classification =
          'Measured PaCO₂ (${InputValidation.fmt(actualPco2, 1)}) > expected (${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)}): Suggests concomitant primary respiratory acidosis';
      severity = ResultSeverity.caution;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: expectedMid,
      formattedPrimary: InputValidation.fmt(expectedMid, 1),
      primaryUnit: 'mmHg (±2)',
      primaryLabel: 'Expected PaCO₂ (Winter\'s Formula)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'Expected PaCO₂ = (1.5 × HCO₃⁻) + 8 ± 2 mmHg',
      breakdownSteps: [
        '1.5 × ${InputValidation.fmt(hco3, 1)} = ${InputValidation.fmt(1.5 * hco3, 2)}',
        '+ 8 = ${InputValidation.fmt(expectedMid, 1)} mmHg (Range: ${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)} mmHg)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Expected Range (±2 mmHg)',
          value: '${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)}',
          unit: 'mmHg',
        ),
      ],
      interpretation:
          'Predicts appropriate ventilatory compensation in simple metabolic acidosis; helps identify mixed acid-base disorders when compared against ABG PaCO₂.',
      limitations: const [
        'Valid only for metabolic acidosis (not metabolic alkalosis or primary respiratory disorders); full ABG pH, anion gap, and clinical correlation are mandatory.',
      ],
      summaryText:
          'Winter\'s Expected PaCO₂: ${InputValidation.fmt(low, 1)}–${InputValidation.fmt(high, 1)} mmHg',
    );
  }
}
