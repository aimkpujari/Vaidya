import '../calculation_result.dart';
import '../input_validation.dart';

/// Category F – Medication & Infusion Calculators (20).
abstract final class InfusionCalculators {
  /// 20. IV Drip Rate Calculator
  static CalculationResult calculateIvDripRate(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final volumeMl = InputValidation.requirePositive(
      inputs,
      'volume_ml',
      'Total Fluid Volume',
      errors,
    );
    final hours = InputValidation.optionalNonNegative(inputs, 'hours', 'Hours', errors) ?? 0.0;
    final minutes =
        InputValidation.optionalNonNegative(inputs, 'minutes', 'Minutes', errors) ?? 0.0;

    final totalMinutes = hours * 60.0 + minutes;
    if (errors['hours'] == null && errors['minutes'] == null && totalMinutes <= 0) {
      errors['hours'] = 'Infusion duration (hours and/or minutes) must be greater than 0.';
    }

    final dropFactorMode = inputs['drop_factor_mode']?.toString() ?? '20';
    double? dropFactor;
    if (dropFactorMode == 'custom') {
      dropFactor = InputValidation.requirePositive(
        inputs,
        'custom_drop_factor',
        'Custom Drop Factor',
        errors,
      );
    } else {
      dropFactor = InputValidation.parseNumber(dropFactorMode);
      if (dropFactor == null || dropFactor <= 0) {
        errors['drop_factor_mode'] = 'Select a valid tubing drop factor.';
      }
    }

    if (errors.isNotEmpty || volumeMl == null || totalMinutes <= 0 || dropFactor == null) {
      return CalculationResult.invalid(errors);
    }

    final totalHours = totalMinutes / 60.0;
    final mlPerHour = volumeMl / totalHours;
    final dropsPerMin = (volumeMl * dropFactor) / totalMinutes;

    final unusual = <String>[];
    if (mlPerHour > 2000) {
      unusual.add(
        'Calculated infusion rate (${InputValidation.fmt(mlPerHour, 1)} mL/hr) is very rapid. Confirm volume and duration.',
      );
    }
    if (dropsPerMin > 300) {
      unusual.add(
        'Drip rate (${InputValidation.fmt(dropsPerMin, 1)} drops/min) cannot be reliably counted manually; use an infusion pump or review tubing drop factor.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: dropsPerMin,
      formattedPrimary: InputValidation.fmt(dropsPerMin, 1),
      primaryUnit: 'drops/min',
      primaryLabel: 'IV Drip Rate',
      classification:
          'Drop factor: ${InputValidation.fmt(dropFactor, 0)} drops/mL (~${dropsPerMin.round()} whole drops/min)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed:
          'mL/hr = Volume / Time (hr) | Drops/min = (Volume × Drop Factor) / Time (min)',
      breakdownSteps: [
        'Total time = ${InputValidation.fmt(hours, 0)} hr ${InputValidation.fmt(minutes, 0)} min = ${InputValidation.fmt(totalMinutes, 1)} minutes (${InputValidation.fmt(totalHours, 3)} hours)',
        'Infusion pump rate = ${InputValidation.fmt(volumeMl, 0)} mL ÷ ${InputValidation.fmt(totalHours, 3)} hr = ${InputValidation.fmt(mlPerHour, 1)} mL/hr',
        'Drip rate = (${InputValidation.fmt(volumeMl, 0)} × ${InputValidation.fmt(dropFactor, 0)}) ÷ ${InputValidation.fmt(totalMinutes, 1)} = ${InputValidation.fmt(dropsPerMin, 1)} drops/min (≈ ${dropsPerMin.round()} drops/min)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Infusion Rate',
          value: InputValidation.fmt(mlPerHour, 1),
          unit: 'mL/hr',
        ),
        SecondaryResultValue(
          label: 'Rounded Whole Drops',
          value: dropsPerMin.round().toString(),
          unit: 'drops/min',
          note: 'For manual gravity titration',
        ),
        SecondaryResultValue(
          label: 'Drop Factor',
          value: InputValidation.fmt(dropFactor, 0),
          unit: 'drops/mL',
        ),
      ],
      interpretation:
          'Provides both volumetric pump rate (mL/hr) and gravity tubing drip rate (drops/min) for the selected tubing drop factor.',
      warnings: const [
        'Delivery Safety Warning: Actual fluid delivery depends on infusion pump calibration, tubing manufacturer drop factor, fluid viscosity, venous catheter gauge/patency, bag height, patient position/condition, and the verified prescription.',
      ],
      limitations: const [
        'Gravity infusions require periodic bedside drip-rate checks; high-alert medications should be administered via calibrated volumetric infusion pumps.',
      ],
      unusualFlags: unusual,
      summaryText:
          'IV Infusion: ${InputValidation.fmt(mlPerHour, 1)} mL/hr | ${InputValidation.fmt(dropsPerMin, 1)} drops/min (${InputValidation.fmt(dropFactor, 0)} gtt/mL)',
    );
  }

  /// 37. Weight-Based Infusion Rate (mcg/kg/min <-> mL/hr) for ICU Vasopressors
  static CalculationResult calculateInfusionRateMcg(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final drugMg = InputValidation.requirePositive(
      inputs,
      'drug_mg',
      'Drug Mass in Syringe/Bag',
      errors,
    );
    final diluentMl = InputValidation.requirePositive(
      inputs,
      'diluent_ml',
      'Total Diluent Volume',
      errors,
    );
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Patient Weight',
      errors,
    );
    final doseMcgKgMin = InputValidation.requirePositive(
      inputs,
      'dose_mcg_kg_min',
      'Target Dose Rate',
      errors,
    );

    if (errors.isNotEmpty ||
        drugMg == null ||
        diluentMl == null ||
        weightKg == null ||
        doseMcgKgMin == null) {
      return CalculationResult.invalid(errors);
    }

    final concentrationMcgPerMl = (drugMg * 1000.0) / diluentMl;
    final mcgPerMin = doseMcgKgMin * weightKg;
    final mcgPerHour = mcgPerMin * 60.0;
    final mlPerHour = mcgPerHour / concentrationMcgPerMl;

    final unusual = <String>[];
    if (mlPerHour > 200) {
      unusual.add(
        'Calculated syringe/infusion pump rate (${InputValidation.fmt(mlPerHour, 2)} mL/hr) is high for a concentrated vasoactive infusion. Verify drug mass, volume, and dose units.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: mlPerHour,
      formattedPrimary: InputValidation.fmt(mlPerHour, 2),
      primaryUnit: 'mL/hr',
      primaryLabel: 'Syringe / Infusion Pump Rate',
      classification:
          'Concentration: ${InputValidation.fmt(concentrationMcgPerMl, 1)} mcg/mL',
      classificationSeverity: ResultSeverity.info,
      formulaUsed:
          'Rate (mL/hr) = [Dose (mcg/kg/min) × Weight (kg) × 60] / [(Drug mg × 1000) / Volume mL]',
      breakdownSteps: [
        'Solution concentration = (${InputValidation.fmt(drugMg, 2)} mg × 1,000) ÷ ${InputValidation.fmt(diluentMl, 1)} mL = ${InputValidation.fmt(concentrationMcgPerMl, 2)} mcg/mL',
        'Total dose rate = ${InputValidation.fmt(doseMcgKgMin, 3)} × ${InputValidation.fmt(weightKg, 1)} kg = ${InputValidation.fmt(mcgPerMin, 2)} mcg/min (${InputValidation.fmt(mcgPerHour, 1)} mcg/hr)',
        'Pump rate = ${InputValidation.fmt(mcgPerHour, 1)} ÷ ${InputValidation.fmt(concentrationMcgPerMl, 2)} = ${InputValidation.fmt(mlPerHour, 2)} mL/hr',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Total Dose / min',
          value: InputValidation.fmt(mcgPerMin, 2),
          unit: 'mcg/min',
        ),
        SecondaryResultValue(
          label: 'Concentration',
          value: InputValidation.fmt(concentrationMcgPerMl, 1),
          unit: 'mcg/mL',
        ),
      ],
      interpretation:
          'Converts weight-based infusion dose (mcg/kg/min) to volumetric syringe/infusion pump rate (mL/hr).',
      warnings: const [
        'High-Alert Medication Safety: Double-check institutional dilution protocols, drug concentration, patient weight, and pump units with a second clinician before initiating or titrating vasoactive infusions.',
      ],
      unusualFlags: unusual,
      summaryText:
          'Infusion Pump Rate: ${InputValidation.fmt(mlPerHour, 2)} mL/hr (${InputValidation.fmt(doseMcgKgMin, 3)} mcg/kg/min)',
    );
  }

  /// 38. Corrected Phenytoin (Winter-Tozer Equation)
  static CalculationResult calculateCorrectedPhenytoin(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final measuredPht = InputValidation.requirePositive(
      inputs,
      'phenytoin',
      'Measured Total Phenytoin',
      errors,
    );
    final albuminRaw = InputValidation.requirePositive(
      inputs,
      'albumin',
      'Serum Albumin',
      errors,
    );
    final albUnit = inputs['albumin_unit']?.toString() ?? 'g/dL';
    final renalStatus = inputs['renal_status']?.toString() ?? 'normal';

    if (errors.isNotEmpty || measuredPht == null || albuminRaw == null) {
      return CalculationResult.invalid(errors);
    }

    final albumin = albUnit == 'g/L' ? albuminRaw / 10.0 : albuminRaw;
    final coeff = renalStatus == 'esrd' ? 0.1 : 0.2;
    final denominator = (coeff * albumin) + 0.1;
    final corrected = measuredPht / denominator;
    final formatted = InputValidation.fmt(corrected, 1);

    String classification;
    ResultSeverity severity;
    if (corrected < 10.0) {
      classification = 'Below typical total therapeutic reference (10–20 mcg/mL)';
      severity = ResultSeverity.caution;
    } else if (corrected <= 20.0) {
      classification = 'Within typical total therapeutic reference (10–20 mcg/mL)';
      severity = ResultSeverity.normal;
    } else {
      classification = 'Above 20 mcg/mL (Potential supratherapeutic / toxicity range)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: corrected,
      formattedPrimary: formatted,
      primaryUnit: 'mcg/mL',
      primaryLabel: 'Albumin-Corrected Phenytoin',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed:
          'Corrected Phenytoin = Measured Phenytoin / [(${coeff.toStringAsFixed(1)} × Albumin g/dL) + 0.1]',
      breakdownSteps: [
        if (albUnit == 'g/L')
          'Convert albumin: ${InputValidation.fmt(albuminRaw, 1)} g/L ÷ 10 = ${InputValidation.fmt(albumin, 2)} g/dL',
        'Binding coefficient = $coeff (${renalStatus == 'esrd' ? 'Severe renal impairment / CrCl <10–20' : 'Normal/mild renal function'})',
        'Denominator = ($coeff × ${InputValidation.fmt(albumin, 2)}) + 0.1 = ${InputValidation.fmt(denominator, 3)}',
        'Corrected Phenytoin = ${InputValidation.fmt(measuredPht, 1)} ÷ ${InputValidation.fmt(denominator, 3)} = $formatted mcg/mL',
      ],
      interpretation:
          'Adjusts total serum phenytoin for hypoalbuminemia and uremia where reduced protein binding increases the active free fraction.',
      warnings: const [
        'Clinical Caveat: Winter-Tozer is an approximation; direct free phenytoin level (therapeutic ~1–2 mcg/mL) is preferred in ICU, critical illness, pregnancy, or interacting drugs (e.g., valproate).',
      ],
      summaryText: 'Corrected Phenytoin: $formatted mcg/mL',
    );
  }
}
