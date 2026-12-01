import '../calculation_result.dart';
import '../input_validation.dart';

/// Category K – Pediatrics & NICU Calculators (52–54).
abstract final class PediatricCalculators {
  /// 52. Bedside Schwartz Pediatric eGFR (CKiD 2009)
  static CalculationResult calculateSchwartzEgfr(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final heightCm = InputValidation.requirePositive(
      inputs,
      'height',
      'Child\'s Height / Length',
      errors,
    );
    final scrRaw = InputValidation.requirePositive(
      inputs,
      'scr',
      'Serum Creatinine',
      errors,
    );
    final scrUnit = inputs['scr_unit']?.toString() ?? 'mg/dL';

    if (errors.isNotEmpty || heightCm == null || scrRaw == null) {
      return CalculationResult.invalid(errors);
    }

    final scrMgDl = scrUnit == 'µmol/L' ? scrRaw / 88.4 : scrRaw;
    final egfr = (0.413 * heightCm) / scrMgDl;
    final formatted = InputValidation.fmt(egfr, 1);

    final unusual = <String>[];
    if (heightCm < 30 || heightCm > 200) {
      unusual.add('Height (${InputValidation.fmt(heightCm, 1)} cm) is unusual; verify cm.');
    }

    return CalculationResult(
      isValid: true,
      primaryValue: egfr,
      formattedPrimary: formatted,
      primaryUnit: 'mL/min/1.73m²',
      primaryLabel: 'Pediatric eGFR (Bedside Schwartz)',
      classification: 'CKiD 2009 Creatinine Estimate (1–16 years)',
      classificationSeverity:
          egfr >= 90 ? ResultSeverity.normal : ResultSeverity.caution,
      formulaUsed: 'eGFR = 0.413 × Height (cm) / Serum Creatinine (mg/dL)',
      breakdownSteps: [
        if (scrUnit == 'µmol/L')
          'Convert SCr: ${InputValidation.fmt(scrRaw, 1)} µmol/L ÷ 88.4 = ${InputValidation.fmt(scrMgDl, 3)} mg/dL'
        else
          'SCr = ${InputValidation.fmt(scrMgDl, 2)} mg/dL',
        'eGFR = (0.413 × ${InputValidation.fmt(heightCm, 1)}) ÷ ${InputValidation.fmt(scrMgDl, 3)} = $formatted mL/min/1.73m²',
      ],
      interpretation:
          'Updated Bedside Schwartz equation (Schwartz GJ et al., JASN 2009) using IDMS-traceable enzymatic creatinine for children and adolescents aged 1–16 years.',
      limitations: const [
        'Not validated in neonates/infants <1 year, acute kidney injury (unstable SCr), or extremes of muscle mass.',
      ],
      unusualFlags: unusual,
      summaryText: 'Pediatric eGFR (Schwartz): $formatted mL/min/1.73m²',
    );
  }

  /// 53. Pediatric Weight-Based Dose Arithmetic Helper
  static CalculationResult calculatePediatricDose(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Child\'s Weight',
      errors,
    );
    final doseMgPerKg = InputValidation.requirePositive(
      inputs,
      'dose_mg_per_kg',
      'Prescribed Dose Rate',
      errors,
    );
    final basis = inputs['dose_basis']?.toString() ?? 'per_day';
    final freqStr = inputs['frequency']?.toString() ?? '2';
    final freqPerDay = InputValidation.parseNumber(freqStr)?.round();
    if (freqPerDay == null || freqPerDay < 1 || freqPerDay > 24) {
      errors['frequency'] = 'Select a valid dosing frequency (1–24 doses/day).';
    }

    final suspMg = InputValidation.optionalPositive(
      inputs,
      'susp_mg',
      'Suspension Strength (mg)',
      errors,
    );
    final suspMl = InputValidation.optionalPositive(
      inputs,
      'susp_ml',
      'Suspension Volume (mL)',
      errors,
    );

    if ((suspMg != null && suspMl == null) || (suspMg == null && suspMl != null)) {
      errors['susp_mg'] = 'Enter both suspension mg and mL to calculate volume.';
    }

    if (errors.isNotEmpty ||
        weightKg == null ||
        doseMgPerKg == null ||
        freqPerDay == null) {
      return CalculationResult.invalid(errors);
    }

    final double totalDailyMg;
    final double singleDoseMg;
    if (basis == 'per_dose') {
      singleDoseMg = weightKg * doseMgPerKg;
      totalDailyMg = singleDoseMg * freqPerDay;
    } else {
      totalDailyMg = weightKg * doseMgPerKg;
      singleDoseMg = totalDailyMg / freqPerDay;
    }

    double? singleDoseMl;
    if (suspMg != null && suspMl != null) {
      singleDoseMl = singleDoseMg * (suspMl / suspMg);
    }

    final unusual = <String>[];
    if (weightKg > 80) {
      unusual.add(
        'Weight >80 kg: Verify that weight-based pediatric calculation does not exceed standard adult maximum single or daily dose!',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: singleDoseMg,
      formattedPrimary: InputValidation.fmt(singleDoseMg, 1),
      primaryUnit: 'mg / dose',
      primaryLabel: 'Calculated Single Dose',
      classification:
          'Total Daily: ${InputValidation.fmt(totalDailyMg, 1)} mg/day ($freqPerDay× daily)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: basis == 'per_dose'
          ? 'Single Dose = Weight × mg/kg/dose'
          : 'Single Dose = (Weight × mg/kg/day) / Frequency',
      breakdownSteps: [
        basis == 'per_dose'
            ? 'Single dose = ${InputValidation.fmt(weightKg, 1)} kg × ${InputValidation.fmt(doseMgPerKg, 2)} mg/kg = ${InputValidation.fmt(singleDoseMg, 1)} mg'
            : 'Total daily = ${InputValidation.fmt(weightKg, 1)} kg × ${InputValidation.fmt(doseMgPerKg, 2)} mg/kg/day = ${InputValidation.fmt(totalDailyMg, 1)} mg/day',
        if (basis == 'per_day')
          'Single dose (÷ $freqPerDay doses/day) = ${InputValidation.fmt(singleDoseMg, 1)} mg/dose'
        else
          'Total daily (× $freqPerDay doses/day) = ${InputValidation.fmt(totalDailyMg, 1)} mg/day',
        if (singleDoseMl != null)
          'Liquid volume = ${InputValidation.fmt(singleDoseMg, 1)} mg × (${InputValidation.fmt(suspMl!, 1)} mL / ${InputValidation.fmt(suspMg!, 1)} mg) = ${InputValidation.fmt(singleDoseMl, 2)} mL / dose',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Total Daily Dose',
          value: InputValidation.fmt(totalDailyMg, 1),
          unit: 'mg/day',
        ),
        if (singleDoseMl != null)
          SecondaryResultValue(
            label: 'Suspension Volume / Dose',
            value: InputValidation.fmt(singleDoseMl, 2),
            unit: 'mL/dose',
          ),
      ],
      interpretation:
          'Pure arithmetic calculator for clinician-verified mg/kg prescriptions.',
      warnings: const [
        'Arithmetic Support Only: Does NOT check drug-specific maximum adult dose caps, age restrictions, renal/hepatic adjustments, or drug monographs. Always verify against standard pediatric formularies (IAP / BNFc / Lexicomp).',
      ],
      unusualFlags: unusual,
      summaryText: singleDoseMl != null
          ? 'Dose: ${InputValidation.fmt(singleDoseMg, 1)} mg (${InputValidation.fmt(singleDoseMl, 2)} mL) × $freqPerDay/day'
          : 'Dose: ${InputValidation.fmt(singleDoseMg, 1)} mg × $freqPerDay/day (${InputValidation.fmt(totalDailyMg, 1)} mg/day)',
    );
  }

  /// 54. Pediatric Isotonic Bolus & Maintenance Reference
  static CalculationResult calculatePediatricBolus(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Child\'s Weight',
      errors,
    );
    final bolusMlKg = InputValidation.parseNumber(
      inputs['bolus_rate']?.toString() ?? '20',
    );
    if (bolusMlKg == null || bolusMlKg <= 0) {
      errors['bolus_rate'] = 'Select a valid bolus volume per kg.';
    }

    if (errors.isNotEmpty || weightKg == null || bolusMlKg == null) {
      return CalculationResult.invalid(errors);
    }

    final bolusMl = weightKg * bolusMlKg;
    final tier1 = weightKg < 10 ? weightKg : 10.0;
    final tier2 = weightKg > 10 ? ((weightKg - 10) < 10 ? weightKg - 10 : 10.0) : 0.0;
    final tier3 = weightKg > 20 ? weightKg - 20 : 0.0;
    final maintHourly = tier1 * 4.0 + tier2 * 2.0 + tier3 * 1.0;

    return CalculationResult(
      isValid: true,
      primaryValue: bolusMl,
      formattedPrimary: InputValidation.fmt(bolusMl, 0),
      primaryUnit: 'mL',
      primaryLabel: 'Single Isotonic Fluid Bolus Reference',
      classification: '${InputValidation.fmt(bolusMlKg, 0)} mL/kg reference bolus',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'Bolus = Weight (kg) × ${InputValidation.fmt(bolusMlKg, 0)} mL/kg',
      breakdownSteps: [
        'Bolus (${InputValidation.fmt(bolusMlKg, 0)} mL/kg) = ${InputValidation.fmt(weightKg, 1)} kg × ${InputValidation.fmt(bolusMlKg, 0)} = ${InputValidation.fmt(bolusMl, 0)} mL',
        'Concurrent 4-2-1 hourly maintenance reference = ${InputValidation.fmt(maintHourly, 1)} mL/hr',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: '4-2-1 Hourly Maintenance',
          value: InputValidation.fmt(maintHourly, 1),
          unit: 'mL/hr',
        ),
      ],
      interpretation:
          'Calculates isotonic crystalloid bolus volume (e.g., 10 or 20 mL/kg per PALS/WHO/IAP shock resuscitation protocols) alongside baseline 4-2-1 hourly maintenance.',
      warnings: const [
        'Reassess After Every Bolus (PALS / IAP): Re-evaluate perfusion, respiratory effort, hepatomegaly, and rales after each bolus. Use smaller 10 mL/kg aliquots with caution in neonates, cardiac disease, severe acute malnutrition (SAM), or DKA.',
      ],
      summaryText:
          'Pediatric Bolus (${InputValidation.fmt(bolusMlKg, 0)} mL/kg): ${InputValidation.fmt(bolusMl, 0)} mL',
    );
  }
}
