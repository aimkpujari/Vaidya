import 'dart:math' as math;

import '../calculation_result.dart';
import '../input_validation.dart';

/// Category H – Emergency & Trauma Calculators (40–44).
abstract final class EmergencyCalculators {
  /// 40. Glasgow Coma Scale (GCS)
  static CalculationResult calculateGcs(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final eyeRaw = inputs['eye']?.toString();
    final verbalRaw = inputs['verbal']?.toString();
    final motorRaw = inputs['motor']?.toString();

    final eyeNt = eyeRaw == 'nt';
    final verbalNt = verbalRaw == 'nt';
    final motorNt = motorRaw == 'nt';

    final eye = eyeNt ? null : InputValidation.parseNumber(eyeRaw)?.round();
    final verbal =
        verbalNt ? null : InputValidation.parseNumber(verbalRaw)?.round();
    final motor =
        motorNt ? null : InputValidation.parseNumber(motorRaw)?.round();

    if (!eyeNt && (eye == null || eye < 1 || eye > 4)) {
      errors['eye'] = 'Select Eye Opening response (1–4 or NT).';
    }
    if (!verbalNt && (verbal == null || verbal < 1 || verbal > 5)) {
      errors['verbal'] = 'Select Verbal response (1–5 or NT).';
    }
    if (!motorNt && (motor == null || motor < 1 || motor > 6)) {
      errors['motor'] = 'Select Motor response (1–6 or NT).';
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    final anyUntestable = eyeNt || verbalNt || motorNt;
    final eLabel = eyeNt ? 'NT' : '$eye';
    final vLabel = verbalNt ? 'NT' : '$verbal';
    final mLabel = motorNt ? 'NT' : '$motor';

    if (anyUntestable) {
      final testableSum = (eye ?? 0) + (verbal ?? 0) + (motor ?? 0);
      final untestableParts = <String>[
        if (eyeNt) 'Eye (E = NT)',
        if (verbalNt) 'Verbal (V = NT / Intubated)',
        if (motorNt) 'Motor (M = NT)',
      ].join(', ');
      final notation = 'E$eLabel V$vLabel M$mLabel';

      return CalculationResult(
        isValid: true,
        primaryValue: testableSum.toDouble(),
        formattedPrimary: notation,
        primaryUnit: 'E-V-M',
        primaryLabel: 'Glasgow Coma Scale (Untestable Component)',
        classification:
            'Total numerical GCS omitted — Untestable: $untestableParts',
        classificationSeverity: ResultSeverity.caution,
        formulaUsed:
            'Report individual E-V-M subscores when any component is untestable (NT)',
        breakdownSteps: [
          'Eye Opening (E) = ${eyeNt ? 'NT (untestable)' : '$eye / 4'}',
          'Verbal Response (V) = ${verbalNt ? 'NT (intubated / untestable)' : '$verbal / 5'}',
          'Motor Response (M) = ${motorNt ? 'NT (untestable)' : '$motor / 6'}',
          'Document as: $notation (Do NOT substitute or fabricate a numerical score for $untestableParts)',
        ],
        secondaryValues: [
          SecondaryResultValue(
            label: 'Testable Components Sum',
            value: '$testableSum',
            unit: 'pts',
            note: 'Excludes untestable subscore(s)',
          ),
        ],
        interpretation:
            'Per GCS & ATLS guidance, when a component cannot be tested (e.g., endotracheal intubation, tracheostomy, severe periorbital edema, or paralysis), document "NT" for that component rather than inventing a score or treating intubation as a numerical verbal response.',
        warnings: const [
          'Untestable Component Protocol: Do NOT report a composite 3–15 score or assign a normal V5 score when intubated or sedated; evaluate motor score, pupillary reactivity, and underlying clinical status.',
        ],
        limitations: const [
          'Composite severity bands (3–8, 9–12, 13–15) require all three testable components.',
        ],
        summaryText: 'GCS: $notation (Testable sum $testableSum; $untestableParts)',
      );
    }

    final total = eye! + verbal! + motor!;
    String classification;
    ResultSeverity severity;
    if (total >= 13) {
      classification = '13–15: Mild impairment / mild TBI range';
      severity = total == 15 ? ResultSeverity.normal : ResultSeverity.caution;
    } else if (total >= 9) {
      classification = '9–12: Moderate impairment';
      severity = ResultSeverity.caution;
    } else {
      classification =
          '3–8: Severe impairment (Consider airway protection per ATLS)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: total.toDouble(),
      formattedPrimary: total.toString(),
      primaryUnit: '/ 15',
      primaryLabel: 'Glasgow Coma Scale (GCS)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'GCS = Eye (1–4) + Verbal (1–5) + Motor (1–6)',
      breakdownSteps: [
        'Eye Opening (E) = $eye / 4',
        'Verbal Response (V) = $verbal / 5',
        'Motor Response (M) = $motor / 6',
        'Total = E$eye V$verbal M$motor = $total / 15',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Subscore Notation',
          value: 'E$eye V$verbal M$motor',
          unit: '',
        ),
      ],
      interpretation:
          'Standardized consciousness assessment (Teasdale & Jennett 1974). Always document individual E-V-M components alongside the sum.',
      limitations: const [
        'Intubated, sedated, paralyzed, or aphasic patients cannot be scored accurately on verbal/motor components—select NT when untestable.',
      ],
      summaryText: 'GCS: $total / 15 (E$eye V$verbal M$motor)',
    );
  }

  /// 41. Parkland Burn Fluid Resuscitation Formula
  static CalculationResult calculateParklandBurn(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final weightKg = InputValidation.requirePositive(
      inputs,
      'weight',
      'Patient Weight',
      errors,
    );
    final tbsa = InputValidation.requirePositive(
      inputs,
      'tbsa',
      'Burn %TBSA (2nd/3rd degree)',
      errors,
    );
    final hoursElapsed = InputValidation.optionalNonNegative(
          inputs,
          'hours_since_burn',
          'Hours Elapsed Since Burn',
          errors,
        ) ??
        0.0;
    final fluidsGiven = InputValidation.optionalNonNegative(
          inputs,
          'fluids_given',
          'Pre-hospital Fluids Already Given',
          errors,
        ) ??
        0.0;

    if (tbsa != null && tbsa > 100) {
      errors['tbsa'] = 'Burn %TBSA cannot exceed 100%.';
    }
    if (hoursElapsed > 24) {
      errors['hours_since_burn'] =
          'Parkland resuscitation covers the first 24 hours from burn injury.';
    }

    if (errors.isNotEmpty || weightKg == null || tbsa == null) {
      return CalculationResult.invalid(errors);
    }

    final total24hMl = 4.0 * weightKg * tbsa;
    final first8hTargetMl = total24hMl / 2.0;
    final next16hTargetMl = total24hMl / 2.0;
    final remainingFirst8hMl = (first8hTargetMl - fluidsGiven).clamp(0.0, first8hTargetMl);
    final rawRemainingHours = 8.0 - hoursElapsed;
    final remainingFirst8hHours = rawRemainingHours > 0 ? math.max(rawRemainingHours, 0.25) : 0.0;
    final first8hRate = hoursElapsed < 8.0
        ? remainingFirst8hMl / remainingFirst8hHours
        : 0.0;
    final next16hRate = next16hTargetMl / 16.0;

    final unusual = <String>[];
    if (tbsa < 15) {
      unusual.add(
        'Burn %TBSA (${InputValidation.fmt(tbsa, 0)}%) is <15–20%; formal Parkland IV resuscitation is typically reserved for ≥20% TBSA in adults (≥10–15% in children/elderly).',
      );
    }
    if (fluidsGiven > total24hMl) {
      unusual.add(
        'Pre-hospital fluids given (${InputValidation.fmt(fluidsGiven, 0)} mL) already exceed the total 24h Parkland estimate (${InputValidation.fmt(total24hMl, 0)} mL); assess closely for fluid creep/overload.',
      );
    }
    if (hoursElapsed < 8.0 && rawRemainingHours < 1.0 && remainingFirst8hMl > 0) {
      unusual.add(
        'Less than 1 hour remains in the initial 8-hour window; avoid abrupt massive bolus infusion without clinical hemodynamic/urine output reassessment.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: total24hMl,
      formattedPrimary: InputValidation.fmt(total24hMl, 0),
      primaryUnit: 'mL / 24 hr',
      primaryLabel: 'Parkland 24-Hour Crystalloid Estimate',
      classification:
          'First 8h: ${InputValidation.fmt(first8hTargetMl, 0)} mL | Next 16h: ${InputValidation.fmt(next16hTargetMl, 0)} mL',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: '24h Lactated Ringer\'s = 4 mL × Weight (kg) × %TBSA',
      breakdownSteps: [
        'Total 24-hour estimate = 4 × ${InputValidation.fmt(weightKg, 1)} kg × ${InputValidation.fmt(tbsa, 1)}% = ${InputValidation.fmt(total24hMl, 0)} mL',
        'First 8 hours from burn time (50%) = ${InputValidation.fmt(first8hTargetMl, 0)} mL (less ${InputValidation.fmt(fluidsGiven, 0)} mL given = ${InputValidation.fmt(remainingFirst8hMl, 0)} mL remaining)',
        if (hoursElapsed < 8.0)
          'Initial hourly rate over remaining ${InputValidation.fmt(remainingFirst8hHours, 1)} hr = ${InputValidation.fmt(first8hRate, 0)} mL/hr',
        'Subsequent 16 hours (50%) = ${InputValidation.fmt(next16hTargetMl, 0)} mL (${InputValidation.fmt(next16hRate, 0)} mL/hr)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: hoursElapsed < 8.0 ? 'First 8h Rate' : 'First 8h Elapsed',
          value: hoursElapsed < 8.0 ? InputValidation.fmt(first8hRate, 0) : 'Completed',
          unit: hoursElapsed < 8.0 ? 'mL/hr' : '',
        ),
        SecondaryResultValue(
          label: 'Next 16h Rate',
          value: InputValidation.fmt(next16hRate, 0),
          unit: 'mL/hr',
        ),
      ],
      interpretation:
          'Starting estimate for balanced crystalloid (Lactated Ringer\'s) resuscitation in major thermal burns using 2nd- and 3rd-degree %TBSA (exclude superficial 1st-degree erythema).',
      warnings: const [
        'Titration Mandatory (ATLS / ABA): Parkland is a starting estimate ONLY—titrate hourly fluid rate to maintain urine output (~0.5 mL/kg/hr in adults; ~1.0 mL/kg/hr in children <30 kg) to prevent both hypovolemic shock and fluid creep/compartment syndrome.',
      ],
      unusualFlags: unusual,
      summaryText:
          'Parkland 24h: ${InputValidation.fmt(total24hMl, 0)} mL (Next 16h: ${InputValidation.fmt(next16hRate, 0)} mL/hr)',
    );
  }

  /// 42. qSOFA (Quick SOFA) Sepsis Screening
  static CalculationResult calculateQsofa(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const items = [
      ('rr', 'Respiratory Rate ≥ 22 breaths/min'),
      ('mentation', 'Altered Mentation (GCS < 15)'),
      ('sbp', 'Systolic Blood Pressure ≤ 100 mmHg'),
    ];

    var score = 0;
    final steps = <String>[];
    for (final (k, label) in items) {
      final v = inputs[k]?.toString();
      if (v != 'yes' && v != 'no') {
        errors[k] = 'Select Yes or No for $label.';
      } else if (v == 'yes') {
        score += 1;
        steps.add('$label: +1');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    final highRisk = score >= 2;
    return CalculationResult(
      isValid: true,
      primaryValue: score.toDouble(),
      formattedPrimary: score.toString(),
      primaryUnit: '/ 3',
      primaryLabel: 'qSOFA Score',
      classification: highRisk
          ? 'qSOFA ≥ 2 — Elevated risk of poor outcome / mortality in suspected infection'
          : 'qSOFA < 2 — Lower bedside qSOFA flag (Does NOT rule out sepsis)',
      classificationSeverity:
          highRisk ? ResultSeverity.elevatedRisk : ResultSeverity.caution,
      formulaUsed: 'qSOFA = (RR ≥ 22) + (GCS < 15) + (SBP ≤ 100)',
      breakdownSteps: [
        if (steps.isEmpty) 'No qSOFA criteria met (0 / 3)',
        ...steps,
        'Total qSOFA = $score / 3',
      ],
      interpretation:
          'Bedside Sepsis-3 risk prompt for adult patients outside the ICU with suspected infection.',
      warnings: const [
        'Screening Prompt Only (Surviving Sepsis Campaign): qSOFA is NOT a standalone diagnostic test for sepsis and has low sensitivity; never delay sepsis workup, lactate, cultures, or antimicrobials when infection/organ dysfunction is suspected clinically.',
      ],
      summaryText: 'qSOFA: $score / 3',
    );
  }

  /// 43. CURB-65 Pneumonia Severity Score
  static CalculationResult calculateCurb65(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const items = [
      ('confusion', 'New-onset Confusion (or AMT ≤ 8)'),
      ('urea', 'Urea > 7 mmol/L (or BUN > 19 mg/dL / ~42 mg/dL urea)'),
      ('rr', 'Respiratory Rate ≥ 30 breaths/min'),
      ('bp', 'Low BP (SBP < 90 mmHg or DBP ≤ 60 mmHg)'),
      ('age', 'Age ≥ 65 years'),
    ];

    var score = 0;
    final steps = <String>[];
    for (final (k, label) in items) {
      final v = inputs[k]?.toString();
      if (v != 'yes' && v != 'no') {
        errors[k] = 'Select Yes or No for $label.';
      } else if (v == 'yes') {
        score += 1;
        steps.add('$label: +1');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    String classification;
    ResultSeverity severity;
    if (score <= 1) {
      classification = 'Score 0–1 — Low severity group (BTS CAP reference)';
      severity = ResultSeverity.normal;
    } else if (score == 2) {
      classification = 'Score 2 — Moderate severity (Inpatient / close supervised care consideration)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'Score 3–5 — Severe CAP (Urgent inpatient / ICU assessment)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: score.toDouble(),
      formattedPrimary: score.toString(),
      primaryUnit: '/ 5',
      primaryLabel: 'CURB-65 Score',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'C + U + R + B + 65 (0–5 pts)',
      breakdownSteps: [
        if (steps.isEmpty) 'No CURB-65 risk criteria selected (0 / 5)',
        ...steps,
        'Total CURB-65 Score = $score / 5',
      ],
      interpretation:
          'Community-acquired pneumonia (CAP) severity stratification (Lim et al. Thorax 2003 / BTS / NICE CG191).',
      limitations: const [
        'Does not incorporate hypoxemia (SpO₂/PaO₂), multilobar infiltrates, comorbidities, or social support; clinical judgment supersedes score alone.',
      ],
      summaryText: 'CURB-65: $score / 5 — $classification',
    );
  }

  /// 44. Wells Criteria for DVT
  static CalculationResult calculateWellsDvt(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const plusItems = [
      ('cancer', 'Active cancer (treatment within 6 months or palliative)', 1),
      ('paralysis', 'Paralysis, paresis, or recent plaster immobilization of leg', 1),
      ('bedridden', 'Recently bedridden >3 days or major surgery within 12 weeks', 1),
      ('tenderness', 'Localized tenderness along deep venous system', 1),
      ('swelling', 'Entire leg swollen', 1),
      ('calf', 'Calf swelling ≥ 3 cm larger than asymptomatic leg', 1),
      ('pitting', 'Pitting edema confined to symptomatic leg', 1),
      ('collateral', 'Collateral superficial veins (non-varicose)', 1),
      ('previous_dvt', 'Previously documented DVT', 1),
    ];

    var score = 0;
    final steps = <String>[];
    for (final (k, label, pts) in plusItems) {
      final v = inputs[k]?.toString();
      if (v != 'yes' && v != 'no') {
        errors[k] = 'Select Yes or No for $label.';
      } else if (v == 'yes') {
        score += pts;
        steps.add('$label: +1');
      }
    }

    final alt = inputs['alternative_dx']?.toString();
    if (alt != 'yes' && alt != 'no') {
      errors['alternative_dx'] = 'Select Yes or No for alternative diagnosis.';
    } else if (alt == 'yes') {
      score -= 2;
      steps.add('Alternative diagnosis at least as likely as DVT: −2');
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    final twoTier = score >= 2 ? 'DVT Likely (Score ≥ 2)' : 'DVT Unlikely (Score < 2)';
    final threeTier = score <= 0
        ? 'Low probability (≤ 0)'
        : (score <= 2 ? 'Moderate probability (1–2)' : 'High probability (≥ 3)');

    return CalculationResult(
      isValid: true,
      primaryValue: score.toDouble(),
      formattedPrimary: score.toString(),
      primaryUnit: 'pts',
      primaryLabel: 'Wells DVT Score',
      classification: '$twoTier · $threeTier',
      classificationSeverity:
          score >= 2 ? ResultSeverity.caution : ResultSeverity.info,
      formulaUsed: 'Sum of 9 clinical features (+1 each) − 2 (if alternative diagnosis likely)',
      breakdownSteps: [
        if (steps.isEmpty) 'No Wells criteria selected (0 pts)',
        ...steps,
        'Total Wells DVT Score = $score pts',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Two-Tier Model',
          value: score >= 2 ? 'Likely (≥2)' : 'Unlikely (<2)',
          unit: '',
        ),
        SecondaryResultValue(
          label: 'Three-Tier Model',
          value: threeTier,
          unit: '',
        ),
      ],
      interpretation:
          'Pre-test clinical probability for lower-extremity deep vein thrombosis (Wells et al., NEJM 2003). Guides D-dimer vs compression ultrasound pathway.',
      limitations: const [
        'Validated primarily in outpatients; lower specificity in hospitalized/postoperative patients and pregnancy.',
      ],
      summaryText: 'Wells DVT Score: $score ($twoTier)',
    );
  }
}
