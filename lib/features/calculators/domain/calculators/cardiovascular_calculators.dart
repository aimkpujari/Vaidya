import 'dart:math' as math;

import '../calculation_result.dart';
import '../input_validation.dart';

/// Category B – Cardiovascular Calculators (8–10).
abstract final class CardiovascularCalculators {
  /// 8. Mean Arterial Pressure (MAP)
  static CalculationResult calculateMap(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final sbp = InputValidation.requirePositive(
      inputs,
      'sbp',
      'Systolic BP',
      errors,
    );
    final dbp = InputValidation.requirePositive(
      inputs,
      'dbp',
      'Diastolic BP',
      errors,
    );
    if (errors.isNotEmpty || sbp == null || dbp == null) {
      return CalculationResult.invalid(errors);
    }
    if (sbp <= dbp) {
      return CalculationResult.invalid({
        'sbp': 'Systolic BP must be greater than Diastolic BP.',
      });
    }

    final map = dbp + (sbp - dbp) / 3.0;
    final formatted = InputValidation.fmt(map, 1);

    final unusual = <String>[];
    if (sbp > 300 || dbp > 200 || sbp < 40 || dbp < 20) {
      unusual.add('Blood pressure values are outside typical clinical measurement ranges.');
    }

    String classification;
    ResultSeverity severity;
    if (map < 65) {
      classification = 'Below 65 mmHg (Low perfusion threshold reference)';
      severity = ResultSeverity.caution;
    } else if (map <= 100) {
      classification = 'Within typical resting range (70–100 mmHg ref; ≥65 mmHg perfusion)';
      severity = map >= 70 ? ResultSeverity.normal : ResultSeverity.info;
    } else {
      classification = 'Above 100 mmHg (Elevated MAP)';
      severity = ResultSeverity.caution;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: map,
      formattedPrimary: formatted,
      primaryUnit: 'mmHg',
      primaryLabel: 'Mean Arterial Pressure (MAP)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'MAP = DBP + (SBP − DBP) / 3',
      breakdownSteps: [
        'Pulse pressure (SBP − DBP) = ${InputValidation.fmt(sbp, 0)} − ${InputValidation.fmt(dbp, 0)} = ${InputValidation.fmt(sbp - dbp, 0)} mmHg',
        '(SBP − DBP) / 3 = ${InputValidation.fmt((sbp - dbp) / 3.0, 2)} mmHg',
        'MAP = ${InputValidation.fmt(dbp, 0)} + ${InputValidation.fmt((sbp - dbp) / 3.0, 2)} = $formatted mmHg',
      ],
      interpretation:
          'Estimated mean arterial pressure assuming standard resting diastole-to-systole ratio (2:1). Typical resting reference range is ~70–100 mmHg; target MAP (such as ≥65 mmHg in sepsis) depends on individual clinical context.',
      limitations: const [
        'The standard 1/3 pulse-pressure approximation loses accuracy at marked tachycardia (where systole occupies a larger fraction of the cardiac cycle) or significant arterial stiffness.',
        'Invasive arterial line measurement differs from cuff-derived sphygmomanometry.',
      ],
      unusualFlags: unusual,
      summaryText: 'MAP: $formatted mmHg (BP ${InputValidation.fmt(sbp, 0)}/${InputValidation.fmt(dbp, 0)})',
    );
  }

  /// 9. Pulse Pressure
  static CalculationResult calculatePulsePressure(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final sbp = InputValidation.requirePositive(inputs, 'sbp', 'Systolic BP', errors);
    final dbp = InputValidation.requirePositive(inputs, 'dbp', 'Diastolic BP', errors);
    if (errors.isNotEmpty || sbp == null || dbp == null) {
      return CalculationResult.invalid(errors);
    }
    if (sbp <= dbp) {
      return CalculationResult.invalid({
        'sbp': 'Systolic BP must be greater than Diastolic BP.',
      });
    }

    final pp = sbp - dbp;
    final formatted = InputValidation.fmt(pp, 0);

    final unusual = <String>[];
    if (sbp > 300 || dbp > 200) {
      unusual.add('Blood pressure values are unusually elevated; verify readings.');
    }

    String classification;
    ResultSeverity severity;
    if (pp < 25) {
      classification = 'Narrowed (< 25 mmHg reference)';
      severity = ResultSeverity.caution;
    } else if (pp <= 50) {
      classification = 'Typical resting range (~30–50 mmHg)';
      severity = ResultSeverity.normal;
    } else if (pp <= 60) {
      classification = 'Mildly widened (51–60 mmHg)';
      severity = ResultSeverity.info;
    } else {
      classification = 'Widened (> 60 mmHg)';
      severity = ResultSeverity.caution;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: pp,
      formattedPrimary: formatted,
      primaryUnit: 'mmHg',
      primaryLabel: 'Pulse Pressure',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'Pulse Pressure = SBP − DBP',
      breakdownSteps: [
        'SBP − DBP = ${InputValidation.fmt(sbp, 0)} − ${InputValidation.fmt(dbp, 0)} = $formatted mmHg',
      ],
      interpretation:
          'Difference between systolic and diastolic arterial pressure. Typical resting pulse pressure is roughly 30–50 mmHg. Narrowed pulse pressure may reflect reduced stroke volume/tamponade/aortic stenosis; widened pulse pressure may reflect arterial stiffness, aortic regurgitation, or hyperdynamic states.',
      limitations: const [
        'Must be interpreted alongside absolute SBP/DBP, heart rate, cuff sizing, and clinical perfusion status.',
      ],
      unusualFlags: unusual,
      summaryText: 'Pulse Pressure: $formatted mmHg',
    );
  }

  /// 10. Corrected QT Interval (QTc) – Bazett & Fridericia
  static CalculationResult calculateQtc(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final qtMs = InputValidation.requirePositive(
      inputs,
      'qt',
      'QT Interval',
      errors,
    );
    final hr = InputValidation.requirePositive(
      inputs,
      'hr',
      'Heart Rate',
      errors,
    );
    if (errors.isNotEmpty || qtMs == null || hr == null) {
      return CalculationResult.invalid(errors);
    }

    final preferred = inputs['formula']?.toString() ?? 'fridericia';
    final rrSec = 60.0 / hr;
    final bazett = qtMs / math.sqrt(rrSec);
    final fridericia = qtMs / math.pow(rrSec, 1.0 / 3.0);

    final primary = preferred == 'bazett' ? bazett : fridericia;
    final primaryFormulaName = preferred == 'bazett' ? 'Bazett' : 'Fridericia';

    final unusual = <String>[];
    if (qtMs < 200 || qtMs > 800) {
      unusual.add('Measured QT (${InputValidation.fmt(qtMs, 0)} ms) is outside typical ECG ranges. Verify caliper measurement.');
    }
    if (hr < 25 || hr > 250) {
      unusual.add('Heart rate (${InputValidation.fmt(hr, 0)} bpm) is at an extreme physiological limit.');
    }

    final warnings = <String>[
      'Bazett Limitation: Bazett\'s formula overcorrects (falsely elevates) QTc at heart rates >100 bpm and undercorrects at <60 bpm. Fridericia correction is generally preferred outside 60–100 bpm.',
      'Clinical Decision Note: Do NOT diagnose Long QT Syndrome from a QTc calculation alone. Evaluate QRS duration (e.g. bundle branch block), T-wave morphology, medications, electrolytes (K⁺, Mg²⁺, Ca²⁺), and clinical history.',
    ];

    if (hr < 60 || hr > 100) {
      warnings.insert(
        0,
        'Heart rate is ${InputValidation.fmt(hr, 0)} bpm (outside 60–100 bpm): Bazett QTc (${InputValidation.fmt(bazett, 0)} ms) is prone to rate-related distortion; compare carefully with Fridericia QTc (${InputValidation.fmt(fridericia, 0)} ms).',
      );
    }

    // Restrained reference note without automated diagnosis
    String classification;
    ResultSeverity severity;
    if (primary >= 500) {
      classification = '$primaryFormulaName QTc ≥ 500 ms (Markedly prolonged reference)';
      severity = ResultSeverity.elevatedRisk;
    } else if (primary > 460) {
      classification = '$primaryFormulaName QTc > 460 ms (Borderline/Prolonged reference; sex-dependent)';
      severity = ResultSeverity.caution;
    } else if (primary < 340) {
      classification = '$primaryFormulaName QTc < 340 ms (Short reference threshold)';
      severity = ResultSeverity.caution;
    } else {
      classification = '$primaryFormulaName QTc within general reference (< 450 ms men / < 460 ms women)';
      severity = ResultSeverity.neutral;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: primary,
      formattedPrimary: InputValidation.fmt(primary, 0),
      primaryUnit: 'ms',
      primaryLabel: 'QTc ($primaryFormulaName)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: preferred == 'bazett'
          ? 'Bazett: QTc = QT / √RR | Fridericia: QTc = QT / ∛RR'
          : 'Fridericia: QTc = QT / ∛RR | Bazett: QTc = QT / √RR',
      breakdownSteps: [
        'RR interval = 60 / ${InputValidation.fmt(hr, 0)} bpm = ${InputValidation.fmt(rrSec, 3)} seconds',
        'Bazett QTc = ${InputValidation.fmt(qtMs, 0)} / √(${InputValidation.fmt(rrSec, 3)}) = ${InputValidation.fmt(bazett, 1)} ms (${InputValidation.fmt(bazett, 0)} ms)',
        'Fridericia QTc = ${InputValidation.fmt(qtMs, 0)} / (${InputValidation.fmt(rrSec, 3)})^(1/3) = ${InputValidation.fmt(fridericia, 1)} ms (${InputValidation.fmt(fridericia, 0)} ms)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'QTc Bazett',
          value: InputValidation.fmt(bazett, 0),
          unit: 'ms',
        ),
        SecondaryResultValue(
          label: 'QTc Fridericia',
          value: InputValidation.fmt(fridericia, 0),
          unit: 'ms',
        ),
        SecondaryResultValue(
          label: 'RR Interval',
          value: InputValidation.fmt(rrSec, 3),
          unit: 'sec',
        ),
      ],
      interpretation:
          'Upper reference thresholds vary by sex and guideline (commonly ~450 ms in adult males, ~460 ms in adult females per AHA/ACC/HRS; ≥500 ms warrants heightened clinical review for arrhythmia risk).',
      warnings: warnings,
      limitations: const [
        'Manual tangent/threshold QT measurement in sinus rhythm (averaging beats or excluding U waves) is essential; automated ECG readouts can err.',
        'Wide QRS (>120 ms) prolongs total QT; JT interval or QRS-adjusted assessment may be needed.',
      ],
      unusualFlags: unusual,
      summaryText:
          'QTc $primaryFormulaName: ${InputValidation.fmt(primary, 0)} ms (Bazett ${InputValidation.fmt(bazett, 0)} ms, Fridericia ${InputValidation.fmt(fridericia, 0)} ms)',
    );
  }

  /// 32. CHA2DS2-VASc Score for Atrial Fibrillation Stroke Risk
  static CalculationResult calculateCha2ds2Vasc(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const requiredBoolKeys = [
      ('chf', 'CHF / LV Dysfunction (+1)', 1),
      ('htn', 'Hypertension (+1)', 1),
      ('diabetes', 'Diabetes Mellitus (+1)', 1),
      ('stroke', 'Prior Stroke / TIA / Thromboembolism (+2)', 2),
      ('vascular', 'Vascular Disease (MI, PAD, Aortic Plaque) (+1)', 1),
    ];

    final ageGroup = inputs['age_band']?.toString();
    final sex = inputs['sex']?.toString();
    int agePts = 0;
    if (ageGroup == '<65') {
      agePts = 0;
    } else if (ageGroup == '65-74') {
      agePts = 1;
    } else if (ageGroup == '>=75') {
      agePts = 2;
    } else {
      errors['age_band'] = 'Select patient age group.';
    }

    int sexPts = 0;
    if (sex == 'male') {
      sexPts = 0;
    } else if (sex == 'female') {
      sexPts = 1;
    } else {
      errors['sex'] = 'Select biological sex.';
    }

    var score = agePts + sexPts;
    final steps = <String>[
      'Age band ($ageGroup): +$agePts pts',
      'Sex (${sex ?? '-'}): +$sexPts pt',
    ];
    for (final (k, label, pts) in requiredBoolKeys) {
      final raw = inputs[k]?.toString();
      if (raw != 'yes' && raw != 'no') {
        errors[k] = 'Select Yes or No for $label.';
      } else if (raw == 'yes') {
        score += pts;
        steps.add('$label: +$pts');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    final isMale = sex == 'male';
    String classification;
    ResultSeverity severity;
    if ((isMale && score == 0) || (!isMale && score <= 1)) {
      classification = 'Low baseline thromboembolic risk (ESC/AHA reference)';
      severity = ResultSeverity.normal;
    } else if ((isMale && score == 1) || (!isMale && score == 2)) {
      classification = 'Intermediate risk (1 non-sex risk factor — individualized clinical evaluation)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'Elevated stroke risk (≥2 non-sex points — anticoagulation evaluation per ESC/AHA)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: score.toDouble(),
      formattedPrimary: score.toString(),
      primaryUnit: '/ 9 pts',
      primaryLabel: 'CHA₂DS₂-VASc Score',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'C(1) + H(1) + A₂(2) + D(1) + S₂(2) + V(1) + A(1) + Sc(1)',
      breakdownSteps: [
        ...steps,
        'Total CHA₂DS₂-VASc Score = $score / 9',
      ],
      interpretation:
          'Stratifies ischemic stroke risk in non-valvular atrial fibrillation. Note that female sex acts as a risk modifier rather than a standalone risk factor when no other risk factors are present.',
      warnings: const [
        'Not a Prescription: Anticoagulation choice and bleeding balance (e.g., HAS-BLED, renal function, valve status) require clinician judgment. Not validated for moderate-to-severe mitral stenosis or mechanical heart valves.',
      ],
      summaryText: 'CHA₂DS₂-VASc: $score / 9 — $classification',
    );
  }

  /// 33. HAS-BLED Bleeding Risk Score
  static CalculationResult calculateHasBled(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const items = [
      ('htn', 'Uncontrolled Hypertension (SBP >160 mmHg)'),
      ('renal', 'Abnormal Renal Function (Dialysis, Transplant, SCr >2.26 mg/dL)'),
      ('liver', 'Abnormal Liver Function (Cirrhosis or Bilirubin >2× + AST/ALT >3×)'),
      ('stroke', 'Prior Stroke'),
      ('bleeding', 'Prior Major Bleeding or Predisposition'),
      ('labile_inr', 'Labile INR (TTR <60% on VKA)'),
      ('elderly', 'Elderly (Age >65 years)'),
      ('drugs', 'Drugs Predisposing to Bleeding (Antiplatelets / NSAIDs)'),
      ('alcohol', 'Excess Alcohol Use (≥8 drinks/week)'),
    ];

    var score = 0;
    final steps = <String>[];
    for (final (k, label) in items) {
      final raw = inputs[k]?.toString();
      if (raw != 'yes' && raw != 'no') {
        errors[k] = 'Select Yes or No for $label.';
      } else if (raw == 'yes') {
        score += 1;
        steps.add('$label: +1');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    final isHigh = score >= 3;
    return CalculationResult(
      isValid: true,
      primaryValue: score.toDouble(),
      formattedPrimary: score.toString(),
      primaryUnit: '/ 9 pts',
      primaryLabel: 'HAS-BLED Score',
      classification: isHigh
          ? 'Score ≥ 3 — High bleeding risk (Flag modifiable factors & closer monitoring)'
          : 'Score 0–2 — Lower-to-moderate baseline bleeding risk',
      classificationSeverity:
          isHigh ? ResultSeverity.caution : ResultSeverity.info,
      formulaUsed: 'Sum of 9 clinical bleeding risk factors (0–9)',
      breakdownSteps: [
        if (steps.isEmpty) 'No risk factors selected (0 pts)',
        ...steps,
        'Total HAS-BLED Score = $score / 9',
      ],
      interpretation:
          'Identifies modifiable bleeding risk factors (uncontrolled BP, concomitant NSAIDs/antiplatelets, labile INR, alcohol) in patients on or starting anticoagulation.',
      warnings: const [
        'ESC Guideline Caveat: A high HAS-BLED score (≥3) is NOT by itself a reason to withhold oral anticoagulation; rather it prompts addressing reversible bleeding risks and closer follow-up.',
      ],
      summaryText: 'HAS-BLED: $score / 9',
    );
  }

  /// 34. LDL Cholesterol – Friedewald Equation
  static CalculationResult calculateLdlFriedewald(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final unit = inputs['lipid_unit']?.toString() ?? 'mg/dL';
    final isMmol = unit == 'mmol/L';
    final tc = InputValidation.requirePositive(
      inputs,
      'tc',
      'Total Cholesterol',
      errors,
    );
    final hdl = InputValidation.requirePositive(
      inputs,
      'hdl',
      'HDL Cholesterol',
      errors,
    );
    final tg = InputValidation.requireNonNegative(
      inputs,
      'tg',
      'Triglycerides',
      errors,
    );

    final tgLimit = isMmol ? 4.5 : 400.0;
    if (tg != null && tg >= tgLimit) {
      errors['tg'] = isMmol
          ? 'Friedewald equation is invalid when Triglycerides ≥ 4.5 mmol/L (≈400 mg/dL). Direct LDL assay or Martin-Hopkins/Sampson equation is required.'
          : 'Friedewald equation is invalid when Triglycerides ≥ 400 mg/dL. Direct LDL assay or Martin-Hopkins/Sampson equation is required.';
    }

    if (errors.isNotEmpty || tc == null || hdl == null || tg == null) {
      return CalculationResult.invalid(errors);
    }

    final vldlDivisor = isMmol ? 2.2 : 5.0;
    final vldl = tg / vldlDivisor;
    final ldl = tc - hdl - vldl;
    if (ldl < 0) {
      return CalculationResult.invalid({
        'tc':
            'Calculated LDL is negative (${InputValidation.fmt(ldl, isMmol ? 2 : 1)} $unit). Verify lipid panel inputs.',
      });
    }

    final nonHdl = tc - hdl;
    final decimals = isMmol ? 2 : 1;
    final formatted = InputValidation.fmt(ldl, decimals);

    final unusual = <String>[];
    if (tg >= (isMmol ? 2.26 : 200.0)) {
      unusual.add(
        'Elevated Triglycerides (${InputValidation.fmt(tg, decimals)} $unit): Friedewald may underestimate LDL-C at low LDL levels; non-HDL-C (${InputValidation.fmt(nonHdl, decimals)} $unit) or Martin-Hopkins/direct LDL is informative.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: ldl,
      formattedPrimary: formatted,
      primaryUnit: unit,
      primaryLabel: 'Estimated LDL Cholesterol (Friedewald)',
      classification: 'Non-HDL-C: ${InputValidation.fmt(nonHdl, decimals)} $unit',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: isMmol
          ? 'LDL-C = Total Cholesterol − HDL-C − (Triglycerides / 2.2) [mmol/L]'
          : 'LDL-C = Total Cholesterol − HDL-C − (Triglycerides / 5) [mg/dL]',
      breakdownSteps: [
        'Estimated VLDL = ${InputValidation.fmt(tg, decimals)} ÷ $vldlDivisor = ${InputValidation.fmt(vldl, decimals)} $unit',
        'LDL-C = ${InputValidation.fmt(tc, decimals)} − ${InputValidation.fmt(hdl, decimals)} − ${InputValidation.fmt(vldl, decimals)} = $formatted $unit',
        'Non-HDL-C = ${InputValidation.fmt(tc, decimals)} − ${InputValidation.fmt(hdl, decimals)} = ${InputValidation.fmt(nonHdl, decimals)} $unit',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Non-HDL Cholesterol',
          value: InputValidation.fmt(nonHdl, decimals),
          unit: unit,
        ),
        SecondaryResultValue(
          label: 'Estimated VLDL',
          value: InputValidation.fmt(vldl, decimals),
          unit: unit,
        ),
      ],
      interpretation:
          'Fasting lipid profile estimation of LDL-C (calculated, not directly measured). Therapeutic LDL-C targets depend on individual ASCVD risk stratification (CSI / ACC-AHA / ESC guidelines).',
      limitations: const [
        'Requires fasting sample; invalid at Triglycerides ≥400 mg/dL (≥4.5 mmol/L) or Type III hyperlipoproteinemia, and less accurate when LDL <70 mg/dL with elevated triglycerides.',
      ],
      unusualFlags: unusual,
      summaryText:
          'LDL-C (Friedewald): $formatted $unit | Non-HDL-C: ${InputValidation.fmt(nonHdl, decimals)} $unit',
    );
  }
}
