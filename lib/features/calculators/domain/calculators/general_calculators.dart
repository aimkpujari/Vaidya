import 'dart:math' as math;

import '../calculation_result.dart';
import '../input_validation.dart';

/// Category A – General Medical Calculators (1–7).
abstract final class GeneralCalculators {
  /// 1. BMI Calculator
  static CalculationResult calculateBmi(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Weight',
      errors,
    );
    final heightCm = InputValidation.requirePositive(
      inputs,
      'height',
      'Height',
      errors,
    );
    if (errors.isNotEmpty || weightKg == null || heightCm == null) {
      return CalculationResult.invalid(errors);
    }

    final unusual = <String>[];
    if (weightKg < 2 || weightKg > 400) {
      unusual.add(
        'Weight (${InputValidation.fmt(weightKg, 1)} kg) is outside typical human clinical ranges. Verify input units.',
      );
    }
    if (heightCm < 35 || heightCm > 272) {
      unusual.add(
        'Height (${InputValidation.fmt(heightCm, 1)} cm) is outside typical human clinical ranges. Verify input in cm.',
      );
    }

    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);

    String classification;
    ResultSeverity severity;
    if (bmi < 18.5) {
      classification = 'Underweight (WHO Adult: < 18.5)';
      severity = ResultSeverity.caution;
    } else if (bmi < 25.0) {
      classification = 'Normal weight (WHO Adult: 18.5–24.9)';
      severity = ResultSeverity.normal;
    } else if (bmi < 30.0) {
      classification = 'Overweight (WHO Adult: 25.0–29.9)';
      severity = ResultSeverity.caution;
    } else if (bmi < 35.0) {
      classification = 'Obesity Class I (WHO Adult: 30.0–34.9)';
      severity = ResultSeverity.elevatedRisk;
    } else if (bmi < 40.0) {
      classification = 'Obesity Class II (WHO Adult: 35.0–39.9)';
      severity = ResultSeverity.elevatedRisk;
    } else {
      classification = 'Obesity Class III (WHO Adult: ≥ 40.0)';
      severity = ResultSeverity.elevatedRisk;
    }

    final formatted = InputValidation.fmt(bmi, 1);

    String indianClass;
    if (bmi < 18.0) {
      indianClass = 'Underweight (< 18.0)';
    } else if (bmi < 23.0) {
      indianClass = 'Normal (18.0–22.9)';
    } else if (bmi < 25.0) {
      indianClass = 'Overweight (23.0–24.9)';
    } else {
      indianClass = 'Obesity (≥ 25.0)';
    }

    return CalculationResult(
      isValid: true,
      primaryValue: bmi,
      formattedPrimary: formatted,
      primaryUnit: 'kg/m²',
      primaryLabel: 'Body Mass Index (BMI)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'BMI = Weight (kg) / [Height (m)]²',
      breakdownSteps: [
        'Convert height: ${InputValidation.fmt(heightCm, 1)} cm ÷ 100 = ${InputValidation.fmt(heightM, 4)} m',
        'Square height: (${InputValidation.fmt(heightM, 4)})² = ${InputValidation.fmt(heightM * heightM, 4)} m²',
        'BMI = ${InputValidation.fmt(weightKg, 1)} / ${InputValidation.fmt(heightM * heightM, 4)} = $formatted kg/m²',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Asian Indian Consensus (Misra 2009)',
          value: indianClass,
          unit: '',
          note: 'Separate cardiometabolic risk cutoffs',
        ),
      ],
      interpretation:
          'WHO adult BMI classification applies to adults (≥18 years). BMI is a screening estimate of weight relative to height and does not directly measure body fat distribution or lean muscle mass.',
      warnings: const [
        'Population Threshold Note: Standard WHO international adult BMI cutoffs and Asian Indian metabolic risk thresholds (where lower cutoffs are often used clinically for overweight/obesity screening) are not interchangeable.',
      ],
      limitations: const [
        'Does not distinguish adipose tissue from skeletal muscle mass, fluid retention/edema, or pregnancy.',
        'Not applicable as standalone diagnostic criteria in children/adolescents (use age- and sex-specific growth percentiles).',
      ],
      unusualFlags: unusual,
      summaryText: 'BMI: $formatted kg/m² — $classification',
    );
  }

  /// 2. Body Surface Area (BSA) – Mosteller
  static CalculationResult calculateBsa(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Weight',
      errors,
    );
    final heightCm = InputValidation.requirePositive(
      inputs,
      'height',
      'Height',
      errors,
    );
    if (errors.isNotEmpty || weightKg == null || heightCm == null) {
      return CalculationResult.invalid(errors);
    }

    final unusual = <String>[];
    if (weightKg < 0.4 || weightKg > 400) {
      unusual.add('Weight (${InputValidation.fmt(weightKg, 1)} kg) is unusual. Verify units.');
    }
    if (heightCm < 25 || heightCm > 272) {
      unusual.add('Height (${InputValidation.fmt(heightCm, 1)} cm) is unusual. Verify units.');
    }

    final product = heightCm * weightKg;
    final bsa = math.sqrt(product / 3600.0);
    final formatted = InputValidation.fmt(bsa, 2);

    return CalculationResult(
      isValid: true,
      primaryValue: bsa,
      formattedPrimary: formatted,
      primaryUnit: 'm²',
      primaryLabel: 'Body Surface Area (BSA)',
      classification: 'Mosteller Estimate',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'Mosteller: BSA = √[(Height cm × Weight kg) / 3600]',
      breakdownSteps: [
        'Height × Weight = ${InputValidation.fmt(heightCm, 1)} × ${InputValidation.fmt(weightKg, 1)} = ${InputValidation.fmt(product, 2)}',
        'Divide by 3600 = ${InputValidation.fmt(product / 3600.0, 4)}',
        'Square root = $formatted m² (unrounded: ${InputValidation.fmt(bsa, 4)} m²)',
      ],
      interpretation:
          'Estimated body surface area using the Mosteller equation. Typical adult reference average is approximately 1.7–1.9 m².',
      limitations: const [
        'BSA is an anthropometric estimate; drug or chemotherapy dosing capped or adjusted by institutional oncology/pharmacy protocols must always be verified separately.',
        'Accuracy may vary in severe edema, amputation, or extreme body habitus.',
      ],
      unusualFlags: unusual,
      summaryText: 'BSA (Mosteller): $formatted m²',
    );
  }

  /// 3. Ideal Body Weight (IBW) – Devine Formula
  static CalculationResult calculateIbw(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final sex = inputs['sex']?.toString();
    if (sex != 'male' && sex != 'female') {
      errors['sex'] = 'Select sex used by the Devine formula.';
    }
    final heightCm = InputValidation.requirePositive(
      inputs,
      'height',
      'Height',
      errors,
    );
    if (errors.isNotEmpty || heightCm == null || (sex != 'male' && sex != 'female')) {
      return CalculationResult.invalid(errors);
    }

    final heightInches = heightCm / 2.54;
    final inchesAboveFiveFeet = heightInches - 60.0;
    final baseWeight = sex == 'male' ? 50.0 : 45.5;
    final ibw = baseWeight + 2.3 * inchesAboveFiveFeet;

    if (ibw <= 0) {
      return CalculationResult.invalid({
        'height':
            'Height (${InputValidation.fmt(heightCm, 1)} cm) is below the mathematical domain where the Devine equation yields a positive weight.',
      });
    }

    final isBelowFiveFeet = heightInches < 60.0;
    final unusual = <String>[];
    final warnings = <String>[];

    if (isBelowFiveFeet) {
      warnings.add(
        'Extrapolated Estimate: Height is below 5 feet (152.4 cm / 60 in). The Devine equation was derived for adults ≥5 ft; this extrapolated value is an approximation and requires clinical caution.',
      );
    }
    if (heightCm < 120 || heightCm > 250) {
      unusual.add(
        'Height (${InputValidation.fmt(heightCm, 1)} cm) is at an extreme of adult stature; verify clinical applicability of Devine IBW.',
      );
    }

    final formatted = InputValidation.fmt(ibw, 1);
    final sexLabel = sex == 'male' ? 'Male' : 'Female';
    final formulaName = 'Devine Formula (1974) — $sexLabel';

    return CalculationResult(
      isValid: true,
      primaryValue: ibw,
      formattedPrimary: formatted,
      primaryUnit: 'kg',
      primaryLabel: isBelowFiveFeet
          ? 'Ideal Body Weight (Extrapolated Estimate)'
          : 'Ideal Body Weight (IBW)',
      classification: isBelowFiveFeet ? 'Extrapolated Estimate (< 5 ft)' : 'Devine Estimate',
      classificationSeverity: isBelowFiveFeet ? ResultSeverity.caution : ResultSeverity.info,
      formulaUsed:
          '$formulaName: ${InputValidation.fmt(baseWeight, 1)} + 2.3 × (Height in − 60)',
      breakdownSteps: [
        'Height in inches = ${InputValidation.fmt(heightCm, 1)} cm ÷ 2.54 = ${InputValidation.fmt(heightInches, 2)} in',
        'Inches relative to 5 ft (60 in) = ${InputValidation.fmt(heightInches, 2)} − 60 = ${InputValidation.fmt(inchesAboveFiveFeet, 2)} in',
        'IBW = ${InputValidation.fmt(baseWeight, 1)} + 2.3 × (${InputValidation.fmt(inchesAboveFiveFeet, 2)}) = $formatted kg',
      ],
      interpretation: isBelowFiveFeet
          ? 'Extrapolated estimate using the Devine formula for height below 5 feet (152.4 cm). Confirm dosing weight against institutional guidelines.'
          : 'Estimated ideal body weight derived from the Devine equation for adults based on height and formula sex.',
      warnings: warnings,
      limitations: const [
        'Derived empirically for adult pharmacokinetic dosing; does not account for individual frame size, muscle mass, or pediatric populations.',
        'Should not be confused with actual body weight or target nutritional weight.',
      ],
      unusualFlags: unusual,
      summaryText: 'IBW ($formulaName): $formatted kg',
    );
  }

  /// 4. Adjusted Body Weight
  static CalculationResult calculateAdjustedBw(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final actualBw = InputValidation.requirePositive(
      inputs,
      'actual_bw',
      'Actual Body Weight',
      errors,
    );
    final ibw = InputValidation.requirePositive(
      inputs,
      'ibw',
      'Ideal Body Weight',
      errors,
    );
    if (errors.isNotEmpty || actualBw == null || ibw == null) {
      return CalculationResult.invalid(errors);
    }

    final unusual = <String>[];
    final warnings = <String>[];
    if (actualBw < ibw) {
      unusual.add(
        'Actual Body Weight (${InputValidation.fmt(actualBw, 1)} kg) is less than IBW (${InputValidation.fmt(ibw, 1)} kg). Adjusted BW is ordinarily applied when Actual BW exceeds IBW (typically >120–130% of IBW).',
      );
    }
    if (actualBw > 400 || ibw > 200) {
      unusual.add('One or both weights are unusually high. Verify inputs in kg.');
    }

    final diff = actualBw - ibw;
    final adjustedBw = ibw + 0.4 * diff;
    final formatted = InputValidation.fmt(adjustedBw, 1);

    warnings.add(
      'Convention Notice: The 0.4 correction factor is a clinical convention and is not universally appropriate for every medication or clinical purpose (drug-specific volume of distribution and institutional dosing guidance should govern weight selection).',
    );

    return CalculationResult(
      isValid: true,
      primaryValue: adjustedBw,
      formattedPrimary: formatted,
      primaryUnit: 'kg',
      primaryLabel: 'Adjusted Body Weight',
      classification: '0.4 Factor Convention',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'Adjusted BW = IBW + 0.4 × (Actual BW − IBW)',
      breakdownSteps: [
        'Excess weight above IBW = ${InputValidation.fmt(actualBw, 1)} − ${InputValidation.fmt(ibw, 1)} = ${InputValidation.fmt(diff, 1)} kg',
        '0.4 × (${InputValidation.fmt(diff, 1)}) = ${InputValidation.fmt(0.4 * diff, 2)} kg',
        'Adjusted BW = ${InputValidation.fmt(ibw, 1)} + ${InputValidation.fmt(0.4 * diff, 2)} = $formatted kg',
      ],
      interpretation:
          'Provides an intermediate weight estimate between IBW and actual body weight using the standard 0.4 correction factor.',
      warnings: warnings,
      limitations: const [
        'Different medications (e.g., aminoglycosides, vancomycin, anticoagulants, anesthetic agents) require specific dosing weights (actual, ideal, lean, or drug-specific adjusted factors).',
      ],
      unusualFlags: unusual,
      summaryText: 'Adjusted BW: $formatted kg',
    );
  }

  /// 5. BMR Calculator – Mifflin-St Jeor (1990)
  static CalculationResult calculateBmr(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final age = InputValidation.requirePositive(inputs, 'age', 'Age', errors);
    final sex = inputs['sex']?.toString();
    if (sex != 'male' && sex != 'female') {
      errors['sex'] = 'Select sex required by the Mifflin-St Jeor equation.';
    }
    final heightCm = InputValidation.requirePositive(inputs, 'height', 'Height', errors);
    final weightKg = InputValidation.requirePositive(inputs, 'weight', 'Weight', errors);
    if (errors.isNotEmpty ||
        age == null ||
        heightCm == null ||
        weightKg == null ||
        (sex != 'male' && sex != 'female')) {
      return CalculationResult.invalid(errors);
    }

    final constant = sex == 'male' ? 5.0 : -161.0;
    final bmr = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * age) + constant;

    if (bmr <= 0) {
      return CalculationResult.invalid({
        'age': 'Calculated BMR is ≤ 0 kcal/day for this input combination. Verify age, height, and weight.',
      });
    }

    final unusual = <String>[];
    if (age < 18 || age > 110) {
      unusual.add(
        'Mifflin-St Jeor was validated primarily in adults; verify applicability for age ${InputValidation.fmt(age, 0)} years.',
      );
    }
    if (weightKg < 20 || weightKg > 350 || heightCm < 100 || heightCm > 250) {
      unusual.add('Anthropometric inputs are near or outside adult validation bounds.');
    }

    final formatted = InputValidation.fmt(bmr, 0);
    final sexLabel = sex == 'male' ? 'Male' : 'Female';

    return CalculationResult(
      isValid: true,
      primaryValue: bmr,
      formattedPrimary: formatted,
      primaryUnit: 'kcal/day',
      primaryLabel: 'Estimated BMR (Resting Energy Expenditure)',
      classification: 'Mifflin-St Jeor Estimate ($sexLabel)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: sex == 'male'
          ? 'Male: BMR = 10W + 6.25H − 5A + 5'
          : 'Female: BMR = 10W + 6.25H − 5A − 161',
      breakdownSteps: [
        '10 × Weight (${InputValidation.fmt(weightKg, 1)} kg) = ${InputValidation.fmt(10 * weightKg, 1)}',
        '6.25 × Height (${InputValidation.fmt(heightCm, 1)} cm) = ${InputValidation.fmt(6.25 * heightCm, 2)}',
        '5 × Age (${InputValidation.fmt(age, 0)} yr) = ${InputValidation.fmt(5 * age, 1)}',
        'Constant ($sexLabel) = ${constant >= 0 ? '+5' : '−161'}',
        'Estimated BMR = $formatted kcal/day',
      ],
      interpretation:
          'Estimated resting energy expenditure (REE) calculated from the Mifflin-St Jeor equation. This is a predictive estimate, not a direct measurement of metabolism (indirect calorimetry is required for direct measurement).',
      limitations: const [
        'Predictive equations may deviate in critical illness, burns, sepsis, severe obesity, malnutrition, endocrine disease, or altered body composition.',
      ],
      unusualFlags: unusual,
      summaryText: 'Estimated BMR (Mifflin-St Jeor): $formatted kcal/day',
    );
  }

  /// 6. Daily Calorie Requirement (TDEE)
  static CalculationResult calculateDailyCalories(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final mode = inputs['input_mode']?.toString() ?? 'anthropometric';
    final activityKey = inputs['activity_level']?.toString();

    const activityFactors = <String, ({double factor, String label})>{
      'sedentary': (factor: 1.2, label: 'Sedentary (1.2)'),
      'lightly_active': (factor: 1.375, label: 'Lightly active (1.375)'),
      'moderately_active': (factor: 1.55, label: 'Moderately active (1.55)'),
      'very_active': (factor: 1.725, label: 'Very active (1.725)'),
      'extra_active': (factor: 1.9, label: 'Extra active (1.9)'),
    };

    final activity = activityFactors[activityKey];
    if (activity == null) {
      errors['activity_level'] = 'Select an activity level.';
    }

    double? bmrValue;
    List<String> bmrSteps = const [];
    final unusual = <String>[];

    if (mode == 'direct_bmr') {
      bmrValue = InputValidation.requirePositive(inputs, 'bmr', 'BMR', errors);
      if (bmrValue != null) {
        if (bmrValue < 400 || bmrValue > 5000) {
          unusual.add(
            'Entered BMR (${InputValidation.fmt(bmrValue, 0)} kcal/day) is outside typical adult resting ranges.',
          );
        }
        bmrSteps = [
          'Using entered BMR = ${InputValidation.fmt(bmrValue, 0)} kcal/day',
        ];
      }
    } else {
      final bmrRes = calculateBmr(inputs);
      if (!bmrRes.isValid || bmrRes.primaryValue == null) {
        errors.addAll(bmrRes.validationErrors);
      } else {
        bmrValue = bmrRes.primaryValue;
        bmrSteps = bmrRes.breakdownSteps;
        unusual.addAll(bmrRes.unusualFlags);
      }
    }

    if (errors.isNotEmpty || bmrValue == null || activity == null) {
      return CalculationResult.invalid(errors);
    }

    final tdee = bmrValue * activity.factor;
    final formattedTdee = InputValidation.fmt(tdee, 0);
    final formattedBmr = InputValidation.fmt(bmrValue, 0);

    return CalculationResult(
      isValid: true,
      primaryValue: tdee,
      formattedPrimary: formattedTdee,
      primaryUnit: 'kcal/day',
      primaryLabel: 'Estimated Maintenance Calories (TDEE)',
      classification: 'Estimated Daily Energy Expenditure',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'TDEE = BMR × Activity Factor (${activity.factor})',
      breakdownSteps: [
        ...bmrSteps,
        'Activity Factor (${activity.label}) = ${activity.factor}',
        'Estimated TDEE = $formattedBmr × ${activity.factor} = $formattedTdee kcal/day',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Basal Metabolic Rate (BMR)',
          value: formattedBmr,
          unit: 'kcal/day',
        ),
        SecondaryResultValue(
          label: 'Activity Factor',
          value: activity.factor.toString(),
          unit: '×',
          note: activity.label,
        ),
      ],
      interpretation:
          'Estimated total daily energy expenditure (maintenance calories) for weight stability. This value is an estimate and should be adjusted based on clinical response, weight trajectory, and disease-specific metabolic stress.',
      limitations: const [
        'Both BMR equations and activity multipliers are population estimates, not direct metabolic measurements.',
        'Does not account for acute stress factors (e.g., trauma, burns, critical illness) or malabsorption.',
      ],
      unusualFlags: unusual,
      summaryText: 'Estimated TDEE: $formattedTdee kcal/day (BMR $formattedBmr × ${activity.factor})',
    );
  }

  /// 7. Daily Fluid Requirement
  static CalculationResult calculateDailyFluid(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final ageGroup = inputs['age_group']?.toString();
    if (ageGroup != 'adult' && ageGroup != 'pediatric') {
      errors['age_group'] = 'Select patient age group (Adult or Pediatric).';
    }
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Weight',
      errors,
    );

    if (ageGroup == 'adult') {
      final method = inputs['adult_method']?.toString() ?? '30';
      double? mlPerKg;
      if (method == '25') {
        mlPerKg = 25.0;
      } else if (method == '30') {
        mlPerKg = 30.0;
      } else if (method == 'custom') {
        mlPerKg = InputValidation.requirePositive(
          inputs,
          'custom_ml_per_kg',
          'Maintenance Rate',
          errors,
        );
      } else {
        errors['adult_method'] = 'Select a maintenance fluid factor.';
      }

      if (errors.isNotEmpty || weightKg == null || mlPerKg == null) {
        return CalculationResult.invalid(errors);
      }

      final unusual = <String>[];
      if (weightKg < 25 || weightKg > 300) {
        unusual.add(
          'Weight (${InputValidation.fmt(weightKg, 1)} kg) is unusual for standard adult fluid estimation. Consider obesity/IBW adjustment or pediatric mode as clinically indicated.',
        );
      }
      if (mlPerKg < 10 || mlPerKg > 60) {
        unusual.add(
          'Selected adult factor (${InputValidation.fmt(mlPerKg, 1)} mL/kg/day) is outside the typical 25–30 mL/kg/day adult maintenance reference.',
        );
      }

      final dailyMl = weightKg * mlPerKg;
      final hourlyMl = dailyMl / 24.0;
      final refLow = weightKg * 25.0;
      final refHigh = weightKg * 30.0;

      return CalculationResult(
        isValid: true,
        primaryValue: dailyMl,
        formattedPrimary: InputValidation.fmt(dailyMl, 0),
        primaryUnit: 'mL/day',
        primaryLabel: 'Estimated Daily Maintenance Fluid',
        classification: 'Adult Weight-Based Maintenance (${InputValidation.fmt(mlPerKg, 0)} mL/kg/day)',
        classificationSeverity: ResultSeverity.info,
        formulaUsed: 'Daily Fluid = Weight (kg) × ${InputValidation.fmt(mlPerKg, 1)} mL/kg/day',
        breakdownSteps: [
          'Selected rate: ${InputValidation.fmt(mlPerKg, 1)} mL/kg/day (Reference range: 25–30 mL/kg/day)',
          'Daily maintenance = ${InputValidation.fmt(weightKg, 1)} × ${InputValidation.fmt(mlPerKg, 1)} = ${InputValidation.fmt(dailyMl, 0)} mL/day',
          'Hourly equivalent = ${InputValidation.fmt(dailyMl, 0)} ÷ 24 = ${InputValidation.fmt(hourlyMl, 1)} mL/hr',
          'Reference 25–30 mL/kg/day range for ${InputValidation.fmt(weightKg, 1)} kg: ${InputValidation.fmt(refLow, 0)}–${InputValidation.fmt(refHigh, 0)} mL/day',
        ],
        secondaryValues: [
          SecondaryResultValue(
            label: 'Estimated Hourly Rate',
            value: InputValidation.fmt(hourlyMl, 1),
            unit: 'mL/hr',
          ),
          SecondaryResultValue(
            label: 'Adult Reference Range (25–30 mL/kg/day)',
            value: '${InputValidation.fmt(refLow, 0)}–${InputValidation.fmt(refHigh, 0)}',
            unit: 'mL/day',
          ),
        ],
        interpretation:
            'Estimated routine daily maintenance fluid requirement for clinically stable adults without ongoing abnormal losses.',
        warnings: const [
          'Not a Resuscitation Prescription: Routine maintenance fluid calculations are NOT resuscitation orders. Hypovolemia, shock, or dehydration require separate bolus and hemodynamic protocols.',
          'Reduce or adjust maintenance fluid in heart failure, oliguric/anuric renal failure, hepatic cirrhosis, SIADH, or elderly frailty; account separately for fever, GI losses, or burns.',
        ],
        limitations: const [
          'In obesity, weight-based fluid estimates using total body weight may overestimate maintenance requirements.',
        ],
        unusualFlags: unusual,
        summaryText:
            'Adult Maintenance Fluid: ${InputValidation.fmt(dailyMl, 0)} mL/day (${InputValidation.fmt(hourlyMl, 1)} mL/hr)',
      );
    } else if (ageGroup == 'pediatric') {
      if (errors.isNotEmpty || weightKg == null) {
        return CalculationResult.invalid(errors);
      }

      final unusual = <String>[];
      if (weightKg > 120) {
        unusual.add(
          'Weight (${InputValidation.fmt(weightKg, 1)} kg) exceeds typical pediatric weights; verify age group selection.',
        );
      }

      // Holliday-Segar Daily
      final tier1 = math.min(weightKg, 10.0);
      final tier2 = math.max(0.0, math.min(weightKg - 10.0, 10.0));
      final tier3 = math.max(0.0, weightKg - 20.0);

      final dailyMl = tier1 * 100.0 + tier2 * 50.0 + tier3 * 20.0;
      // 4-2-1 Hourly Rule
      final hourlyMl = tier1 * 4.0 + tier2 * 2.0 + tier3 * 1.0;

      return CalculationResult(
        isValid: true,
        primaryValue: dailyMl,
        formattedPrimary: InputValidation.fmt(dailyMl, 0),
        primaryUnit: 'mL/day',
        primaryLabel: 'Pediatric Daily Maintenance Fluid',
        classification: 'Holliday-Segar (Daily) & 4-2-1 Rule (Hourly)',
        classificationSeverity: ResultSeverity.info,
        formulaUsed: 'Holliday-Segar: 100/50/20 mL/kg/day | Hourly: 4-2-1 mL/kg/hr',
        breakdownSteps: [
          'First 10 kg (${InputValidation.fmt(tier1, 1)} kg): ${InputValidation.fmt(tier1 * 100, 0)} mL/day (${InputValidation.fmt(tier1 * 4, 1)} mL/hr)',
          if (tier2 > 0)
            'Next 10 kg (${InputValidation.fmt(tier2, 1)} kg): ${InputValidation.fmt(tier2 * 50, 0)} mL/day (${InputValidation.fmt(tier2 * 2, 1)} mL/hr)',
          if (tier3 > 0)
            'Remaining (${InputValidation.fmt(tier3, 1)} kg): ${InputValidation.fmt(tier3 * 20, 0)} mL/day (${InputValidation.fmt(tier3 * 1, 1)} mL/hr)',
          'Total Daily (Holliday-Segar) = ${InputValidation.fmt(dailyMl, 0)} mL/day',
          'Total Hourly (4-2-1 Rule) = ${InputValidation.fmt(hourlyMl, 1)} mL/hr',
        ],
        secondaryValues: [
          SecondaryResultValue(
            label: 'Hourly Maintenance (4-2-1 Rule)',
            value: InputValidation.fmt(hourlyMl, 1),
            unit: 'mL/hr',
          ),
        ],
        interpretation:
            'Standard pediatric maintenance fluid estimate via Holliday-Segar (daily) and 4-2-1 rule (hourly).',
        warnings: const [
          'Not a Resuscitation Prescription: Do NOT use maintenance formulas for acute fluid resuscitation or shock management.',
          'Age-Specific Warning: Holliday-Segar is NOT appropriate for neonates in the first days of life, preterm infants, or children with renal failure, heart disease, DKA, meningitis, or high ADH states (where fluid restriction may be required).',
        ],
        limitations: const [
          'Does not specify fluid electrolyte composition (e.g., isotonic maintenance solutions per current pediatric guidelines).',
        ],
        unusualFlags: unusual,
        summaryText:
            'Pediatric Maintenance Fluid: ${InputValidation.fmt(dailyMl, 0)} mL/day (${InputValidation.fmt(hourlyMl, 1)} mL/hr via 4-2-1)',
      );
    }

    return CalculationResult.invalid(errors);
  }

  /// 30. Waist-to-Hip Ratio & Waist-to-Height Ratio (Central Obesity)
  static CalculationResult calculateWhr(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final sex = inputs['sex']?.toString();
    if (sex != 'male' && sex != 'female') {
      errors['sex'] = 'Select sex for WHO waist-hip risk cutoff.';
    }
    final circUnit = inputs['circ_unit']?.toString() ?? 'cm';
    final waistRaw = InputValidation.requirePositive(
      inputs,
      'waist',
      'Waist Circumference',
      errors,
    );
    final hipRaw = InputValidation.requirePositive(
      inputs,
      'hip',
      'Hip Circumference',
      errors,
    );
    final heightRaw = InputValidation.optionalPositive(
      inputs,
      'height',
      'Height (Optional)',
      errors,
    );
    if (errors.isNotEmpty ||
        waistRaw == null ||
        hipRaw == null ||
        (sex != 'male' && sex != 'female')) {
      return CalculationResult.invalid(errors);
    }

    final factor = circUnit == 'in' ? 2.54 : 1.0;
    final waist = waistRaw * factor;
    final hip = hipRaw * factor;
    final height = heightRaw;

    final whr = waist / hip;
    final cutoff = sex == 'male' ? 0.90 : 0.85;
    final elevated = whr > cutoff;
    final whtr = height != null ? waist / height : null;

    final unusual = <String>[];
    if (waist < 35 || waist > 220 || hip < 40 || hip > 250) {
      unusual.add('Circumference values are outside typical adult ranges. Verify unit ($circUnit).');
    }

    return CalculationResult(
      isValid: true,
      primaryValue: whr,
      formattedPrimary: InputValidation.fmt(whr, 2),
      primaryUnit: 'ratio',
      primaryLabel: 'Waist-to-Hip Ratio (WHR)',
      classification: elevated
          ? 'Substantially increased metabolic risk (WHO > ${InputValidation.fmt(cutoff, 2)} for ${sex == 'male' ? 'Male' : 'Female'})'
          : 'Below WHO abdominal risk threshold (≤ ${InputValidation.fmt(cutoff, 2)})',
      classificationSeverity:
          elevated ? ResultSeverity.caution : ResultSeverity.normal,
      formulaUsed: 'WHR = Waist ($circUnit) / Hip ($circUnit)',
      breakdownSteps: [
        if (circUnit == 'in')
          'Converted (×2.54): Waist = ${InputValidation.fmt(waist, 1)} cm, Hip = ${InputValidation.fmt(hip, 1)} cm',
        'WHR = ${InputValidation.fmt(waist, 1)} cm ÷ ${InputValidation.fmt(hip, 1)} cm = ${InputValidation.fmt(whr, 2)}',
        if (whtr != null)
          'Waist-to-Height Ratio = ${InputValidation.fmt(waist, 1)} ÷ ${InputValidation.fmt(height!, 1)} = ${InputValidation.fmt(whtr, 2)} (Ref < 0.50)',
      ],
      secondaryValues: [
        if (whtr != null)
          SecondaryResultValue(
            label: 'Waist-to-Height Ratio',
            value: InputValidation.fmt(whtr, 2),
            unit: 'ratio',
            note: whtr >= 0.5 ? '≥ 0.50 central risk' : '< 0.50 reference',
          ),
      ],
      interpretation:
          'Assesses central/visceral adiposity, which correlates strongly with cardiometabolic risk in South Asian/Indian adults even at lower BMI.',
      limitations: const [
        'Accuracy depends on standardized tape placement (midpoint between lowest rib and iliac crest for waist; widest trochanteric point for hip).',
      ],
      unusualFlags: unusual,
      summaryText: 'WHR: ${InputValidation.fmt(whr, 2)}',
    );
  }

  /// 31. Mid-Parental / Target Height (IAP / Tanner)
  static CalculationResult calculateMidParentalHeight(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final sex = inputs['child_sex']?.toString();
    if (sex != 'male' && sex != 'female') {
      errors['child_sex'] = 'Select child\'s sex.';
    }
    final fatherCm = InputValidation.requirePositive(
      inputs,
      'father_height',
      'Father\'s Height',
      errors,
    );
    final motherCm = InputValidation.requirePositive(
      inputs,
      'mother_height',
      'Mother\'s Height',
      errors,
    );
    if (errors.isNotEmpty ||
        fatherCm == null ||
        motherCm == null ||
        (sex != 'male' && sex != 'female')) {
      return CalculationResult.invalid(errors);
    }

    final adjustment = sex == 'male' ? 13.0 : -13.0;
    final targetCm = (fatherCm + motherCm + adjustment) / 2.0;
    final span = sex == 'male' ? 8.5 : 6.5;
    final lowCm = targetCm - span;
    final highCm = targetCm + span;

    final unusual = <String>[];
    if (fatherCm < 120 || fatherCm > 230 || motherCm < 110 || motherCm > 220) {
      unusual.add('Parent height is outside typical adult stature in cm.');
    }

    return CalculationResult(
      isValid: true,
      primaryValue: targetCm,
      formattedPrimary: InputValidation.fmt(targetCm, 1),
      primaryUnit: 'cm',
      primaryLabel: 'Mid-Parental Target Height',
      classification:
          'Target Span: ${InputValidation.fmt(lowCm, 1)}–${InputValidation.fmt(highCm, 1)} cm (±${InputValidation.fmt(span, 1)} cm)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: sex == 'male'
          ? 'Boy Target = (Father + Mother + 13) / 2'
          : 'Girl Target = (Father + Mother − 13) / 2',
      breakdownSteps: [
        '(${InputValidation.fmt(fatherCm, 1)} + ${InputValidation.fmt(motherCm, 1)} ${adjustment >= 0 ? '+ 13' : '− 13'}) ÷ 2 = ${InputValidation.fmt(targetCm, 1)} cm',
        'Genetic target range (±${InputValidation.fmt(span, 1)} cm) = ${InputValidation.fmt(lowCm, 1)}–${InputValidation.fmt(highCm, 1)} cm',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Target Range (3rd–97th %ile)',
          value: '${InputValidation.fmt(lowCm, 1)}–${InputValidation.fmt(highCm, 1)}',
          unit: 'cm',
        ),
      ],
      interpretation:
          'Estimates genetic adult height potential for pediatric growth assessment (IAP / Tanner method).',
      limitations: const [
        'Assumes normal parental growth potential without chronic illness, malnutrition, or skeletal dysplasia.',
      ],
      unusualFlags: unusual,
      summaryText:
          'Target Height: ${InputValidation.fmt(targetCm, 1)} cm (${InputValidation.fmt(lowCm, 1)}–${InputValidation.fmt(highCm, 1)} cm)',
    );
  }
}
