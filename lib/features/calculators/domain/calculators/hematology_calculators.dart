import '../calculation_result.dart';
import '../input_validation.dart';

/// Category E – Hematology Calculators (18–19).
abstract final class HematologyCalculators {
  /// 18. Absolute Neutrophil Count (ANC)
  static CalculationResult calculateAnc(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final wbc = InputValidation.requireNonNegative(inputs, 'wbc', 'Total WBC Count', errors);
    final wbcUnit = inputs['wbc_unit']?.toString() ?? '×10³/µL';
    final segs = InputValidation.requireNonNegative(
      inputs,
      'neutrophils',
      'Neutrophils (%)',
      errors,
    );
    final bands = InputValidation.optionalNonNegative(
          inputs,
          'bands',
          'Bands (%)',
          errors,
        ) ??
        0.0;

    if (segs != null && (segs > 100 || bands > 100 || (segs + bands) > 100)) {
      errors['neutrophils'] =
          'Neutrophils % + Bands % cannot exceed 100% (got ${InputValidation.fmt(segs + bands, 1)}%).';
    }

    if (errors.isNotEmpty || wbc == null || segs == null) {
      return CalculationResult.invalid(errors);
    }

    // Both ×10³/µL and ×10⁹/L are numerically identical in cells/µL:
    // 1 ×10³/µL = 1,000 cells/µL; 1 ×10⁹/L = 1,000 cells/µL.
    final wbcCellsPerUl = wbc * 1000.0;
    final totalPct = segs + bands;
    final anc = wbcCellsPerUl * (totalPct / 100.0);

    final unusual = <String>[];
    if (wbc > 500) {
      unusual.add(
        'WBC (${InputValidation.fmt(wbc, 2)} $wbcUnit = ${InputValidation.fmt(wbcCellsPerUl, 0)} cells/µL) is extremely high. Verify that input is in $wbcUnit (e.g., 4.5, not 4500).',
      );
    }

    String classification;
    ResultSeverity severity;
    if (anc >= 1500) {
      classification = 'Within typical adult reference (≥ 1,500 cells/µL)';
      severity = ResultSeverity.normal;
    } else if (anc >= 1000) {
      classification = 'Mild neutropenia range (1,000–1,499 cells/µL)';
      severity = ResultSeverity.caution;
    } else if (anc >= 500) {
      classification = 'Moderate neutropenia range (500–999 cells/µL)';
      severity = ResultSeverity.elevatedRisk;
    } else {
      classification = 'Severe neutropenia range (< 500 cells/µL)';
      severity = ResultSeverity.elevatedRisk;
    }

    final formatted = InputValidation.fmt(anc, 0);

    return CalculationResult(
      isValid: true,
      primaryValue: anc,
      formattedPrimary: formatted,
      primaryUnit: 'cells/µL',
      primaryLabel: 'Absolute Neutrophil Count (ANC)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'ANC (cells/µL) = WBC (cells/µL) × (Neutrophils % + Bands %) / 100',
      breakdownSteps: [
        'Convert WBC: ${InputValidation.fmt(wbc, 2)} $wbcUnit × 1,000 = ${InputValidation.fmt(wbcCellsPerUl, 0)} cells/µL',
        'Combined neutrophil % = ${InputValidation.fmt(segs, 1)}% + ${InputValidation.fmt(bands, 1)}% bands = ${InputValidation.fmt(totalPct, 1)}%',
        'ANC = ${InputValidation.fmt(wbcCellsPerUl, 0)} × ${InputValidation.fmt(totalPct, 1)}% = $formatted cells/µL',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'ANC in ×10⁹/L',
          value: InputValidation.fmt(anc / 1000.0, 2),
          unit: '×10⁹/L',
        ),
      ],
      interpretation:
          'Adult neutropenia severity reference: Mild (1,000–1,499), Moderate (500–999), Severe (<500 cells/µL). Clinical infection risk depends on trajectory, fever, chemotherapy status, and duration of neutropenia.',
      limitations: const [
        'Some automated CBC analyzers report total neutrophils already including bands; check your laboratory differential convention before adding bands separately.',
        'Lower baseline ANC thresholds can occur in benign ethnic neutropenia or infants.',
      ],
      unusualFlags: unusual,
      summaryText: 'ANC: $formatted cells/µL (${InputValidation.fmt(anc / 1000.0, 2)} ×10⁹/L)',
    );
  }

  /// 19. Corrected Reticulocyte Count & Reticulocyte Production Index (RPI)
  static CalculationResult calculateReticulocyte(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final reticPct = InputValidation.requireNonNegative(
      inputs,
      'retic_pct',
      'Reticulocyte Percentage',
      errors,
    );
    final patientHct = InputValidation.requirePositive(
      inputs,
      'patient_hct',
      'Patient Hematocrit',
      errors,
    );
    final refHct = InputValidation.requirePositive(
      inputs,
      'ref_hct',
      'Reference Hematocrit',
      errors,
    );

    final maturationMode = inputs['maturation_mode']?.toString() ?? 'auto';
    double? maturationFactor;

    if (maturationMode == 'auto' && patientHct != null) {
      // Standard Hillman & Finch maturation time table by hematocrit
      if (patientHct >= 40) {
        maturationFactor = 1.0;
      } else if (patientHct >= 30) {
        maturationFactor = 1.5;
      } else if (patientHct >= 20) {
        maturationFactor = 2.0;
      } else {
        maturationFactor = 2.5;
      }
    } else if (maturationMode == 'custom') {
      maturationFactor = InputValidation.requirePositive(
        inputs,
        'maturation_factor',
        'Maturation Correction Factor',
        errors,
      );
    } else {
      maturationFactor = InputValidation.parseNumber(maturationMode);
      if (maturationFactor == null || maturationFactor <= 0) {
        errors['maturation_mode'] = 'Select or enter a valid maturation factor.';
      }
    }

    if (reticPct != null && reticPct > 100) {
      errors['retic_pct'] = 'Reticulocyte percentage cannot exceed 100%.';
    }
    if (patientHct != null && patientHct > 85) {
      errors['patient_hct'] = 'Patient hematocrit exceeds physiological maximum (85%).';
    }
    if (refHct != null && refHct > 85) {
      errors['ref_hct'] = 'Reference hematocrit exceeds physiological maximum (85%).';
    }

    if (errors.isNotEmpty ||
        reticPct == null ||
        patientHct == null ||
        refHct == null ||
        maturationFactor == null) {
      return CalculationResult.invalid(errors);
    }

    final correctedRetic = reticPct * (patientHct / refHct);
    final rpi = correctedRetic / maturationFactor;

    final unusual = <String>[];
    if (patientHct > refHct) {
      unusual.add(
        'Patient Hct (${InputValidation.fmt(patientHct, 1)}%) exceeds reference Hct (${InputValidation.fmt(refHct, 1)}%). Reticulocyte correction and RPI were designed for evaluating anemia.',
      );
    }

    String classification;
    ResultSeverity severity;
    if (rpi >= 2.0) {
      classification = 'RPI ≥ 2.0 (Suggests appropriate marrow erythropoietic response in anemia)';
      severity = ResultSeverity.info;
    } else {
      classification = 'RPI < 2.0 (Suggests hypoproliferative / inadequate marrow response in anemia)';
      severity = ResultSeverity.caution;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: correctedRetic,
      formattedPrimary: InputValidation.fmt(correctedRetic, 2),
      primaryUnit: '%',
      primaryLabel: 'Corrected Reticulocyte Count',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed:
          'Corrected Retic % = Retic % × (Patient Hct / Ref Hct) | RPI = Corrected Retic % / Maturation Factor',
      breakdownSteps: [
        'Corrected Reticulocyte % = ${InputValidation.fmt(reticPct, 2)}% × (${InputValidation.fmt(patientHct, 1)} / ${InputValidation.fmt(refHct, 1)}) = ${InputValidation.fmt(correctedRetic, 2)}%',
        'Maturation Correction Factor = ${InputValidation.fmt(maturationFactor, 2)} days${maturationMode == 'auto' ? ' (per Hct table: ≥40→1.0, 30–39→1.5, 20–29→2.0, <20→2.5)' : ''}',
        'Reticulocyte Production Index (RPI) = ${InputValidation.fmt(correctedRetic, 2)} / ${InputValidation.fmt(maturationFactor, 2)} = ${InputValidation.fmt(rpi, 2)}',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Reticulocyte Production Index (RPI)',
          value: InputValidation.fmt(rpi, 2),
          unit: 'index',
          note: 'Maturation factor ${InputValidation.fmt(maturationFactor, 2)}',
        ),
      ],
      interpretation:
          'Adjusts reticulocyte percentage for anemia severity (Hct dilution) and premature marrow shift (maturation time). In anemic patients, RPI >2–3 generally indicates compensatory marrow response (e.g., hemolysis or acute blood loss), whereas RPI <2 suggests impaired production.',
      limitations: const [
        'RPI is intended for anemia evaluation; absolute reticulocyte count (cells/µL) from modern automated hematology analyzers is often used alongside or in preference to RPI.',
        'Reference hematocrit (commonly 45% male / 40–42% female) and stepped maturation factors are conventions.',
      ],
      unusualFlags: unusual,
      summaryText:
          'Corrected Retic: ${InputValidation.fmt(correctedRetic, 2)}% | RPI: ${InputValidation.fmt(rpi, 2)}',
    );
  }
}
