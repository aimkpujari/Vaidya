import 'dart:math' as math;

import '../calculation_result.dart';
import '../input_validation.dart';

/// Category C – Renal Calculators (11–12).
abstract final class RenalCalculators {
  /// 11. Creatinine Clearance – Cockcroft-Gault (1976)
  static CalculationResult calculateCrCl(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final age = InputValidation.requirePositive(inputs, 'age', 'Age', errors);
    final sex = inputs['sex']?.toString();
    if (sex != 'male' && sex != 'female') {
      errors['sex'] = 'Select sex used by the Cockcroft-Gault equation.';
    }
    final scrRaw = InputValidation.requirePositive(
      inputs,
      'scr',
      'Serum Creatinine',
      errors,
    );
    final scrUnit = inputs['scr_unit']?.toString() ?? 'mg/dL';
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Weight',
      errors,
    );
    final weightType = inputs['weight_type']?.toString() ?? 'actual';

    if (age != null && age >= 140) {
      errors['age'] = 'Age must be less than 140 years for Cockcroft-Gault.';
    }

    if (errors.isNotEmpty ||
        age == null ||
        scrRaw == null ||
        weightKg == null ||
        (sex != 'male' && sex != 'female')) {
      return CalculationResult.invalid(errors);
    }

    final scrMgDl = scrUnit == 'µmol/L' ? scrRaw / 88.4 : scrRaw;
    final sexMultiplier = sex == 'female' ? 0.85 : 1.0;
    final crCl = ((140.0 - age) * weightKg) / (72.0 * scrMgDl) * sexMultiplier;

    final unusual = <String>[];
    if (age < 18) {
      unusual.add(
        'Age < 18 years: Cockcroft-Gault was derived in adults; use pediatric equations (e.g., Bedside Schwartz) in children.',
      );
    }
    if (scrMgDl < 0.2 || scrMgDl > 25.0) {
      unusual.add(
        'Serum creatinine (${InputValidation.fmt(scrMgDl, 2)} mg/dL) is outside typical clinical ranges. Verify unit ($scrUnit).',
      );
    }
    if (weightKg < 25 || weightKg > 300) {
      unusual.add('Entered weight (${InputValidation.fmt(weightKg, 1)} kg) is unusual. Verify units.');
    }

    const weightLabels = {
      'actual': 'Actual Body Weight',
      'ideal': 'Ideal Body Weight (IBW)',
      'adjusted': 'Adjusted Body Weight',
    };
    final weightLabel = weightLabels[weightType] ?? 'Selected Weight';
    final formatted = InputValidation.fmt(crCl, 1);

    return CalculationResult(
      isValid: true,
      primaryValue: crCl,
      formattedPrimary: formatted,
      primaryUnit: 'mL/min',
      primaryLabel: 'Estimated Creatinine Clearance (CrCl)',
      classification: 'Cockcroft-Gault ($weightLabel)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: sex == 'female'
          ? 'CrCl = [((140 − Age) × Weight) / (72 × SCr mg/dL)] × 0.85'
          : 'CrCl = ((140 − Age) × Weight) / (72 × SCr mg/dL)',
      breakdownSteps: [
        if (scrUnit == 'µmol/L')
          'Convert SCr: ${InputValidation.fmt(scrRaw, 1)} µmol/L ÷ 88.4 = ${InputValidation.fmt(scrMgDl, 3)} mg/dL'
        else
          'SCr = ${InputValidation.fmt(scrMgDl, 2)} mg/dL',
        'Weight used ($weightLabel) = ${InputValidation.fmt(weightKg, 1)} kg',
        'Numerator: (140 − ${InputValidation.fmt(age, 0)}) × ${InputValidation.fmt(weightKg, 1)} = ${InputValidation.fmt((140.0 - age) * weightKg, 1)}',
        'Denominator: 72 × ${InputValidation.fmt(scrMgDl, 3)} = ${InputValidation.fmt(72.0 * scrMgDl, 2)}',
        if (sex == 'female')
          'Female factor × 0.85 → CrCl = $formatted mL/min'
        else
          'CrCl = $formatted mL/min',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Weight Applied',
          value: InputValidation.fmt(weightKg, 1),
          unit: 'kg',
          note: weightLabel,
        ),
        SecondaryResultValue(
          label: 'SCr (standardized)',
          value: InputValidation.fmt(scrMgDl, 2),
          unit: 'mg/dL',
        ),
      ],
      interpretation:
          'Unindexed estimated creatinine clearance in mL/min, historically used in pharmacokinetic renal dosing tables.',
      warnings: const [
        'Do NOT confuse Cockcroft-Gault CrCl (mL/min, not adjusted for BSA) with BSA-indexed eGFR (mL/min/1.73 m²).',
      ],
      limitations: const [
        'Invalid in rapidly changing kidney function / acute kidney injury (AKI) where serum creatinine is not at steady state.',
        'Weight choice matters: using Actual BW in obesity can overestimate clearance; many antimicrobial/anticoagulant monographs specify IBW or Adjusted BW—verify against the drug\'s prescribing information.',
        'Unreliable in extremes of muscle mass, sarcopenia, severe edema/ascites, amputation, or pregnancy.',
      ],
      unusualFlags: unusual,
      summaryText: 'CrCl (Cockcroft-Gault, $weightLabel): $formatted mL/min',
    );
  }

  /// 12. eGFR – CKD-EPI 2021 Creatinine Equation (Race-Free)
  static CalculationResult calculateEgfr(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final age = InputValidation.requirePositive(inputs, 'age', 'Age', errors);
    final sex = inputs['sex']?.toString();
    if (sex != 'male' && sex != 'female') {
      errors['sex'] = 'Select sex variable required by CKD-EPI 2021.';
    }
    final scrRaw = InputValidation.requirePositive(
      inputs,
      'scr',
      'Serum Creatinine',
      errors,
    );
    final scrUnit = inputs['scr_unit']?.toString() ?? 'mg/dL';

    if (age != null && age < 18) {
      errors['age'] =
          'CKD-EPI 2021 is validated for adults (≥18 years). Use a pediatric equation (e.g., CKiD/Schwartz) for children.';
    }

    if (errors.isNotEmpty ||
        age == null ||
        scrRaw == null ||
        (sex != 'male' && sex != 'female')) {
      return CalculationResult.invalid(errors);
    }

    final scrMgDl = scrUnit == 'µmol/L' ? scrRaw / 88.4 : scrRaw;
    final k = sex == 'female' ? 0.7 : 0.9;
    final alpha = sex == 'female' ? -0.241 : -0.302;
    final sexFactor = sex == 'female' ? 1.012 : 1.0;

    final ratio = scrMgDl / k;
    final minTerm = math.pow(math.min(ratio, 1.0), alpha).toDouble();
    final maxTerm = math.pow(math.max(ratio, 1.0), -1.200).toDouble();
    final ageTerm = math.pow(0.9938, age).toDouble();
    final egfr = 142.0 * minTerm * maxTerm * ageTerm * sexFactor;

    final unusual = <String>[];
    if (age > 110) {
      unusual.add('Age (${InputValidation.fmt(age, 0)} years) exceeds typical cohort age.');
    }
    if (scrMgDl < 0.2 || scrMgDl > 25.0) {
      unusual.add(
        'Serum creatinine (${InputValidation.fmt(scrMgDl, 2)} mg/dL) is outside typical clinical ranges. Verify unit ($scrUnit).',
      );
    }

    // KDIGO 2024 GFR category reference (requires chronicity for CKD staging)
    String gfrCategory;
    ResultSeverity severity;
    if (egfr >= 90) {
      gfrCategory = 'G1 reference range (≥ 90 mL/min/1.73m²)';
      severity = ResultSeverity.normal;
    } else if (egfr >= 60) {
      gfrCategory = 'G2 reference range (60–89 mL/min/1.73m²)';
      severity = ResultSeverity.info;
    } else if (egfr >= 45) {
      gfrCategory = 'G3a reference range (45–59 mL/min/1.73m²)';
      severity = ResultSeverity.caution;
    } else if (egfr >= 30) {
      gfrCategory = 'G3b reference range (30–44 mL/min/1.73m²)';
      severity = ResultSeverity.caution;
    } else if (egfr >= 15) {
      gfrCategory = 'G4 reference range (15–29 mL/min/1.73m²)';
      severity = ResultSeverity.elevatedRisk;
    } else {
      gfrCategory = 'G5 reference range (< 15 mL/min/1.73m²)';
      severity = ResultSeverity.elevatedRisk;
    }

    final formatted = InputValidation.fmt(egfr, 0);

    return CalculationResult(
      isValid: true,
      primaryValue: egfr,
      formattedPrimary: formatted,
      primaryUnit: 'mL/min/1.73m²',
      primaryLabel: 'Estimated GFR (CKD-EPI 2021)',
      classification: gfrCategory,
      classificationSeverity: severity,
      formulaUsed:
          'eGFR = 142 × min(SCr/κ, 1)^α × max(SCr/κ, 1)^−1.200 × 0.9938^Age${sex == 'female' ? ' × 1.012' : ''}',
      breakdownSteps: [
        if (scrUnit == 'µmol/L')
          'Convert SCr: ${InputValidation.fmt(scrRaw, 1)} µmol/L ÷ 88.4 = ${InputValidation.fmt(scrMgDl, 3)} mg/dL'
        else
          'SCr = ${InputValidation.fmt(scrMgDl, 2)} mg/dL',
        'Parameters (${sex == 'female' ? 'Female' : 'Male'}): κ = $k, α = $alpha, sex factor = $sexFactor',
        'SCr / κ = ${InputValidation.fmt(ratio, 4)}',
        'min(SCr/κ, 1)^$alpha = ${InputValidation.fmt(minTerm, 4)}',
        'max(SCr/κ, 1)^−1.200 = ${InputValidation.fmt(maxTerm, 4)}',
        '0.9938^${InputValidation.fmt(age, 0)} = ${InputValidation.fmt(ageTerm, 4)}',
        'eGFR = ${InputValidation.fmt(egfr, 1)} → $formatted mL/min/1.73m²',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Exact (1 decimal)',
          value: InputValidation.fmt(egfr, 1),
          unit: 'mL/min/1.73m²',
        ),
        SecondaryResultValue(
          label: 'SCr (standardized)',
          value: InputValidation.fmt(scrMgDl, 2),
          unit: 'mg/dL',
        ),
      ],
      interpretation:
          'Estimated glomerular filtration rate indexed to 1.73 m² BSA using the race-free 2021 CKD-EPI creatinine equation.',
      warnings: const [
        'CKD Staging Caveat: eGFR is an estimate, NOT a standalone diagnosis of CKD. Per KDIGO guidelines, CKD diagnosis and staging require persistence of reduced GFR (<60) or kidney damage markers (e.g., albuminuria ≥30 mg/g) for ≥3 months.',
      ],
      limitations: const [
        'Inaccurate in acute kidney injury (unstable creatinine), pregnancy, amputations, extremes of muscle mass/malnutrition, or high-protein/creatine supplementation.',
        'When BSA differs substantially from 1.73 m², de-index eGFR (eGFR × patient BSA / 1.73) or consider cystatin C-based equations when clinically indicated.',
      ],
      unusualFlags: unusual,
      summaryText: 'eGFR (CKD-EPI 2021): $formatted mL/min/1.73m² — $gfrCategory',
    );
  }
}
