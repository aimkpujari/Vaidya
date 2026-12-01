import 'dart:math' as math;

import '../calculation_result.dart';
import '../input_validation.dart';

/// Category J – Hepatology & GI Calculators (48–51).
abstract final class HepatologyCalculators {
  /// 48. Child-Pugh Score for Cirrhosis Severity
  static CalculationResult calculateChildPugh(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const keys = [
      ('bilirubin', 'Total Bilirubin'),
      ('albumin', 'Serum Albumin'),
      ('inr', 'INR'),
      ('ascites', 'Ascites'),
      ('encephalopathy', 'Hepatic Encephalopathy'),
    ];

    var total = 0;
    final steps = <String>[];
    for (final (k, label) in keys) {
      final val = InputValidation.parseNumber(inputs[k])?.round();
      if (val == null || val < 1 || val > 3) {
        errors[k] = 'Select $label (1–3 pts).';
      } else {
        total += val;
        steps.add('$label: +$val pts');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    String childClass;
    ResultSeverity severity;
    if (total <= 6) {
      childClass = 'Class A (5–6 pts) — Well-compensated cirrhosis';
      severity = ResultSeverity.normal;
    } else if (total <= 9) {
      childClass = 'Class B (7–9 pts) — Significant functional compromise';
      severity = ResultSeverity.caution;
    } else {
      childClass = 'Class C (10–15 pts) — Decompensated cirrhosis';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: total.toDouble(),
      formattedPrimary: total.toString(),
      primaryUnit: '/ 15 pts',
      primaryLabel: 'Child-Pugh Score',
      classification: childClass,
      classificationSeverity: severity,
      formulaUsed: 'Child-Pugh = Bilirubin + Albumin + INR + Ascites + Encephalopathy (5–15)',
      breakdownSteps: [
        ...steps,
        'Total Child-Pugh Score = $total / 15 ($childClass)',
      ],
      interpretation:
          'Classifies chronic liver disease / cirrhosis severity (Pugh et al., Br J Surg 1973), guiding surgical risk and hepatic drug-dosing adjustments.',
      limitations: const [
        'Ascites and encephalopathy grading carry subjective assessment; cholestatic diseases (PBC/PSC) use modified bilirubin cutoffs.',
      ],
      summaryText: 'Child-Pugh: $total / 15 — $childClass',
    );
  }

  /// 49. MELD & MELD-Na Score (UNOS 2016)
  static CalculationResult calculateMeldNa(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final biliRaw = InputValidation.requirePositive(
      inputs,
      'bilirubin',
      'Total Bilirubin',
      errors,
    );
    final biliUnit = inputs['bili_unit']?.toString() ?? 'mg/dL';
    final inr = InputValidation.requirePositive(inputs, 'inr', 'INR', errors);
    final crRaw = InputValidation.requirePositive(
      inputs,
      'creatinine',
      'Serum Creatinine',
      errors,
    );
    final crUnit = inputs['cr_unit']?.toString() ?? 'mg/dL';
    final na = InputValidation.requirePositive(
      inputs,
      'sodium',
      'Serum Sodium',
      errors,
    );
    final dialysis = inputs['dialysis']?.toString() == 'yes';

    if (errors.isNotEmpty ||
        biliRaw == null ||
        inr == null ||
        crRaw == null ||
        na == null) {
      return CalculationResult.invalid(errors);
    }

    final bili = biliUnit == 'µmol/L' ? biliRaw / 17.1 : biliRaw;
    final cr = crUnit == 'µmol/L' ? crRaw / 88.4 : crRaw;

    // UNOS MELD rules: minimum 1.0 for bili, INR, Cr; Cr capped at 4.0 (or 4.0 if dialysis ≥2x/week)
    final biliAdj = math.max(1.0, bili);
    final inrAdj = math.max(1.0, inr);
    final crAdj = dialysis ? 4.0 : math.min(4.0, math.max(1.0, cr));
    final naClamped = na.clamp(125.0, 140.0);

    final meldRaw = 3.78 * math.log(biliAdj) +
        11.2 * math.log(inrAdj) +
        9.57 * math.log(crAdj) +
        6.43;
    final meldRounded = meldRaw.round().clamp(6, 40);

    double meldNaRaw = meldRounded.toDouble();
    if (meldRounded > 11) {
      meldNaRaw = meldRounded +
          1.32 * (137.0 - naClamped) -
          (0.033 * meldRounded * (137.0 - naClamped));
    }
    final meldNaRounded = meldNaRaw.round().clamp(6, 40);

    ResultSeverity severity;
    if (meldNaRounded < 10) {
      severity = ResultSeverity.normal;
    } else if (meldNaRounded < 20) {
      severity = ResultSeverity.caution;
    } else {
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: meldNaRounded.toDouble(),
      formattedPrimary: meldNaRounded.toString(),
      primaryUnit: 'pts (6–40)',
      primaryLabel: 'MELD-Na Score',
      classification:
          'MELD-Na: $meldNaRounded | Original MELD: $meldRounded',
      classificationSeverity: severity,
      formulaUsed:
          'MELD = 3.78×ln(Bili) + 11.2×ln(INR) + 9.57×ln(Cr) + 6.43 | MELD-Na = MELD + 1.32×(137−Na) − 0.033×MELD×(137−Na)',
      breakdownSteps: [
        if (biliUnit == 'µmol/L')
          'Convert Bilirubin: ${InputValidation.fmt(biliRaw, 1)} µmol/L ÷ 17.1 = ${InputValidation.fmt(bili, 2)} mg/dL',
        if (crUnit == 'µmol/L')
          'Convert SCr: ${InputValidation.fmt(crRaw, 1)} µmol/L ÷ 88.4 = ${InputValidation.fmt(cr, 2)} mg/dL',
        'Bounded inputs (UNOS 2016): Bili = ${InputValidation.fmt(biliAdj, 2)} mg/dL, INR = ${InputValidation.fmt(inrAdj, 2)}, Cr = ${InputValidation.fmt(crAdj, 2)} mg/dL${dialysis ? ' (dialysis cap 4.0)' : ''}, Na = ${InputValidation.fmt(naClamped, 0)} mmol/L',
        'Original MELD = ${InputValidation.fmt(meldRaw, 2)} → $meldRounded',
        meldRounded > 11
            ? 'MELD-Na (since MELD > 11) = ${InputValidation.fmt(meldNaRaw, 2)} → $meldNaRounded'
            : 'MELD ≤ 11 → MELD-Na equals MELD ($meldNaRounded)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Original MELD',
          value: meldRounded.toString(),
          unit: 'pts',
        ),
      ],
      interpretation:
          'Clinical severity estimate predicting 90-day mortality in chronic end-stage liver disease using the UNOS/OPTN 2016 MELD-Na equation (note: official OPTN organ allocation updated to MELD 3.0 in 2023).',
      limitations: const [
        'Clinical risk estimate—verify official organ-allocation policy (e.g. MELD 3.0 / NOTTO) separately; does not capture HCC exception points or acute liver failure.',
      ],
      summaryText: 'MELD-Na: $meldNaRounded (Original MELD: $meldRounded)',
    );
  }

  /// 50. Maddrey's Discriminant Function (Alcoholic Hepatitis)
  static CalculationResult calculateMaddreyDf(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final ptPatient = InputValidation.requirePositive(
      inputs,
      'pt_patient',
      'Patient Prothrombin Time (PT)',
      errors,
    );
    final ptControl = InputValidation.requirePositive(
      inputs,
      'pt_control',
      'Lab Control PT',
      errors,
    );
    final bili = InputValidation.requirePositive(
      inputs,
      'bilirubin',
      'Total Bilirubin',
      errors,
    );

    if (errors.isNotEmpty ||
        ptPatient == null ||
        ptControl == null ||
        bili == null) {
      return CalculationResult.invalid(errors);
    }

    final ptDiff = ptPatient - ptControl;
    final df = 4.6 * ptDiff + bili;
    final formatted = InputValidation.fmt(df, 1);

    final unusual = <String>[];
    if (ptDiff < 0) {
      unusual.add('Patient PT is shorter than control PT; verify laboratory control value.');
    }

    final isSevere = df >= 32.0;
    return CalculationResult(
      isValid: true,
      primaryValue: df,
      formattedPrimary: formatted,
      primaryUnit: 'DF',
      primaryLabel: 'Maddrey\'s Discriminant Function',
      classification: isSevere
          ? 'DF ≥ 32 — Severe alcoholic hepatitis threshold (ACG/EASL evaluation)'
          : 'DF < 32 — Non-severe alcoholic hepatitis by Maddrey DF',
      classificationSeverity:
          isSevere ? ResultSeverity.elevatedRisk : ResultSeverity.info,
      formulaUsed: 'DF = 4.6 × (Patient PT − Control PT) + Total Bilirubin (mg/dL)',
      breakdownSteps: [
        'PT prolongation = ${InputValidation.fmt(ptPatient, 1)} − ${InputValidation.fmt(ptControl, 1)} = ${InputValidation.fmt(ptDiff, 1)} sec',
        'DF = 4.6 × (${InputValidation.fmt(ptDiff, 1)}) + ${InputValidation.fmt(bili, 1)} = $formatted',
      ],
      interpretation:
          'Assesses short-term severity in alcoholic hepatitis (Maddrey WC et al., Gastroenterology 1978). DF ≥32 identifies severe disease where corticosteroid eligibility (and infection screening) is evaluated.',
      limitations: const [
        'Sensitive to inter-laboratory differences in control PT; MELD and Lille Day-7 scores provide complementary prognostic assessment.',
      ],
      unusualFlags: unusual,
      summaryText: 'Maddrey DF: $formatted',
    );
  }

  /// 51. FIB-4 Index for Liver Fibrosis
  static CalculationResult calculateFib4(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final age = InputValidation.requirePositive(inputs, 'age', 'Age', errors);
    final ast = InputValidation.requirePositive(inputs, 'ast', 'AST (SGOT)', errors);
    final alt = InputValidation.requirePositive(inputs, 'alt', 'ALT (SGPT)', errors);
    final plt = InputValidation.requirePositive(
      inputs,
      'platelets',
      'Platelets (×10⁹/L)',
      errors,
    );

    if (errors.isNotEmpty ||
        age == null ||
        ast == null ||
        alt == null ||
        plt == null) {
      return CalculationResult.invalid(errors);
    }

    final fib4 = (age * ast) / (plt * math.sqrt(alt));
    final formatted = InputValidation.fmt(fib4, 2);

    final unusual = <String>[];
    if (age >= 65) {
      unusual.add(
        'Age ≥ 65 years: Standard low cutoff (<1.30) has lower specificity in older adults (some guidelines consider <2.00 for age ≥65).',
      );
    }
    if (plt > 1500) {
      unusual.add(
        'Platelet count (${InputValidation.fmt(plt, 0)}) is unusually high for ×10⁹/L (or ×10³/µL). Ensure you entered e.g. 180 rather than 180,000.',
      );
    }

    String classification;
    ResultSeverity severity;
    if (fib4 < 1.30) {
      classification = 'FIB-4 < 1.30 — Low probability of advanced fibrosis (MASLD/NAFLD)';
      severity = ResultSeverity.normal;
    } else if (fib4 <= 2.67) {
      classification = 'FIB-4 1.30–2.67 — Indeterminate zone (Consider elastography / FibroScan)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'FIB-4 > 2.67 — High probability of advanced fibrosis (Hepatology evaluation)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: fib4,
      formattedPrimary: formatted,
      primaryUnit: 'index',
      primaryLabel: 'FIB-4 Fibrosis Index',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'FIB-4 = (Age × AST) / (Platelets [×10⁹/L] × √ALT)',
      breakdownSteps: [
        'Numerator = ${InputValidation.fmt(age, 0)} × ${InputValidation.fmt(ast, 0)} = ${InputValidation.fmt(age * ast, 1)}',
        'Denominator = ${InputValidation.fmt(plt, 0)} × √(${InputValidation.fmt(alt, 0)}) = ${InputValidation.fmt(plt * math.sqrt(alt), 2)}',
        'FIB-4 = $formatted',
      ],
      interpretation:
          'Non-invasive screening index for advanced liver fibrosis (Sterling RK et al., Hepatology 2006; EASL/AASLD/INASL).',
      limitations: const [
        'Acute hepatitis/aminotransferase flares, thrombocytopenia from non-hepatic causes, and age <35 or ≥65 alter FIB-4 accuracy.',
      ],
      unusualFlags: unusual,
      summaryText: 'FIB-4: $formatted — $classification',
    );
  }
}
