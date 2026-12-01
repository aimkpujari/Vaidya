import '../calculation_result.dart';
import '../input_validation.dart';

/// Category I – Critical Care & Pulmonology Calculators (45–47).
abstract final class CriticalCareCalculators {
  static double? _parseFio2Fraction(
    Map<String, dynamic> inputs,
    Map<String, String> errors,
  ) {
    final unit = inputs['fio2_unit']?.toString() ?? '%';
    final raw = InputValidation.requirePositive(inputs, 'fio2', 'FiO₂', errors);
    if (raw == null) return null;

    if (unit == '%') {
      if (raw < 21 || raw > 100) {
        errors['fio2'] = 'FiO₂ (%) must be between 21% and 100%.';
        return null;
      }
      return raw / 100.0;
    } else {
      if (raw < 0.21 || raw > 1.0) {
        errors['fio2'] = 'FiO₂ fraction must be between 0.21 and 1.00.';
        return null;
      }
      return raw;
    }
  }

  /// 45. PaO2 / FiO2 (P/F) Ratio
  static CalculationResult calculatePfRatio(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final pao2 = InputValidation.requirePositive(
      inputs,
      'pao2',
      'Arterial PaO₂',
      errors,
    );
    final fio2 = _parseFio2Fraction(inputs, errors);

    if (errors.isNotEmpty || pao2 == null || fio2 == null) {
      return CalculationResult.invalid(errors);
    }

    final pf = pao2 / fio2;
    final formatted = InputValidation.fmt(pf, 0);

    String classification;
    ResultSeverity severity;
    if (pf > 400) {
      classification = '> 400 mmHg (Normal oxygenation reference)';
      severity = ResultSeverity.normal;
    } else if (pf > 300) {
      classification = '301–400 mmHg (Mildly reduced oxygenation)';
      severity = ResultSeverity.info;
    } else if (pf > 200) {
      classification = '201–300 mmHg (Berlin Mild ARDS range, if PEEP ≥ 5 cmH₂O + criteria)';
      severity = ResultSeverity.caution;
    } else if (pf > 100) {
      classification = '101–200 mmHg (Berlin Moderate ARDS range, if PEEP ≥ 5 cmH₂O + criteria)';
      severity = ResultSeverity.elevatedRisk;
    } else {
      classification = '≤ 100 mmHg (Berlin Severe ARDS range, if PEEP ≥ 5 cmH₂O + criteria)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: pf,
      formattedPrimary: formatted,
      primaryUnit: 'mmHg',
      primaryLabel: 'PaO₂ / FiO₂ (P/F) Ratio',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'P/F Ratio = PaO₂ (mmHg) / FiO₂ (fraction)',
      breakdownSteps: [
        'FiO₂ fraction = ${InputValidation.fmt(fio2, 2)} (${InputValidation.fmt(fio2 * 100, 0)}%)',
        'P/F Ratio = ${InputValidation.fmt(pao2, 1)} ÷ ${InputValidation.fmt(fio2, 2)} = $formatted mmHg',
      ],
      interpretation:
          'Quantifies hypoxemic severity. Per Berlin ARDS definition, ARDS requires acute onset (≤7 days), bilateral opacities not fully explained by effusion/collapse/nodules, non-cardiogenic origin, and PEEP/CPAP ≥5 cmH₂O.',
      limitations: const [
        'Affected by PEEP level, cardiac output, hemoglobin, and actual delivered FiO₂ on non-invasive masks/nasal prongs.',
      ],
      summaryText: 'PaO₂/FiO₂ Ratio: $formatted mmHg',
    );
  }

  /// 46. Alveolar-Arterial (A-a) Oxygen Gradient
  static CalculationResult calculateAaGradient(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final age = InputValidation.requirePositive(inputs, 'age', 'Patient Age', errors);
    final pao2 = InputValidation.requirePositive(inputs, 'pao2', 'Arterial PaO₂', errors);
    final paco2 = InputValidation.requirePositive(inputs, 'paco2', 'Arterial PaCO₂', errors);
    final fio2 = _parseFio2Fraction(inputs, errors);
    final patm = InputValidation.optionalPositive(
          inputs,
          'patm',
          'Atmospheric Pressure (Optional, default 760)',
          errors,
        ) ??
        760.0;

    if (errors.isNotEmpty ||
        age == null ||
        pao2 == null ||
        paco2 == null ||
        fio2 == null) {
      return CalculationResult.invalid(errors);
    }

    const ph2o = 47.0;
    const rq = 0.8;
    final pAlveolarO2 = fio2 * (patm - ph2o) - (paco2 / rq);
    final aaGradient = pAlveolarO2 - pao2;
    final expectedUpper = (age / 4.0) + 4.0;

    final unusual = <String>[];
    if (aaGradient < 0) {
      unusual.add(
        'Calculated A-a gradient is negative (${InputValidation.fmt(aaGradient, 1)} mmHg), which is physiologically impossible and usually reflects inaccurate FiO₂ documentation, venous sampling, or ABG transcription error.',
      );
    }

    final isElevated = aaGradient > expectedUpper;
    return CalculationResult(
      isValid: true,
      primaryValue: aaGradient,
      formattedPrimary: InputValidation.fmt(aaGradient, 1),
      primaryUnit: 'mmHg',
      primaryLabel: 'A-a Oxygen Gradient',
      classification: aaGradient < 0
          ? 'Negative gradient — Physiologically impossible; verify FiO₂ & ABG inputs'
          : (isElevated
              ? 'Elevated (> ${InputValidation.fmt(expectedUpper, 1)} mmHg age-adjusted room-air upper limit)'
              : 'Within age-adjusted room-air reference (≤ ${InputValidation.fmt(expectedUpper, 1)} mmHg)'),
      classificationSeverity: aaGradient < 0
          ? ResultSeverity.elevatedRisk
          : (isElevated ? ResultSeverity.caution : ResultSeverity.normal),
      formulaUsed: 'PAO₂ = FiO₂ × (Patm − 47) − (PaCO₂ / 0.8) | A-a = PAO₂ − PaO₂',
      breakdownSteps: [
        'Alveolar PAO₂ = ${InputValidation.fmt(fio2, 2)} × (${InputValidation.fmt(patm, 0)} − 47) − (${InputValidation.fmt(paco2, 1)} / 0.8) = ${InputValidation.fmt(pAlveolarO2, 1)} mmHg',
        'A-a Gradient = ${InputValidation.fmt(pAlveolarO2, 1)} − ${InputValidation.fmt(pao2, 1)} = ${InputValidation.fmt(aaGradient, 1)} mmHg',
        'Age-adjusted normal room-air upper limit ≈ (Age/4) + 4 = ${InputValidation.fmt(expectedUpper, 1)} mmHg',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Alveolar PAO₂',
          value: InputValidation.fmt(pAlveolarO2, 1),
          unit: 'mmHg',
        ),
        SecondaryResultValue(
          label: 'Expected Room-Air Upper Limit',
          value: InputValidation.fmt(expectedUpper, 1),
          unit: 'mmHg',
        ),
      ],
      interpretation:
          'Differentiates hypoxemia due to V/Q mismatch, shunt, or diffusion defect (elevated A-a gradient) from pure alveolar hypoventilation or low inspired O₂ (normal A-a gradient).',
      limitations: const [
        'Expected normal upper limit formula (Age/4 + 4) applies on room air (FiO₂ 0.21); baseline A-a gradient increases with higher FiO₂.',
      ],
      unusualFlags: unusual,
      summaryText:
          'A-a Gradient: ${InputValidation.fmt(aaGradient, 1)} mmHg (Expected ≤ ${InputValidation.fmt(expectedUpper, 1)} mmHg on room air)',
    );
  }

  /// 47. HEART Score for Chest Pain ER Risk Stratification
  static CalculationResult calculateHeartScore(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const keys = [
      ('history', 'History'),
      ('ecg', 'ECG'),
      ('age', 'Age'),
      ('risk', 'Risk Factors'),
      ('troponin', 'Initial Troponin'),
    ];

    var total = 0;
    final steps = <String>[];
    for (final (k, label) in keys) {
      final val = InputValidation.parseNumber(inputs[k])?.round();
      if (val == null || val < 0 || val > 2) {
        errors[k] = 'Select $label (0–2).';
      } else {
        total += val;
        steps.add('$label: +$val pts');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    String classification;
    ResultSeverity severity;
    if (total <= 3) {
      classification = '0–3: Low 6-week MACE risk category (~0.9–1.7% in validation studies)';
      severity = ResultSeverity.normal;
    } else if (total <= 6) {
      classification = '4–6: Moderate risk (Admission / serial troponins & observation)';
      severity = ResultSeverity.caution;
    } else {
      classification = '7–10: High MACE risk (Urgent ACS evaluation / early invasive strategy consideration)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: total.toDouble(),
      formattedPrimary: total.toString(),
      primaryUnit: '/ 10',
      primaryLabel: 'HEART Score',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'HEART = History + ECG + Age + Risk Factors + Troponin (0–10)',
      breakdownSteps: [
        ...steps,
        'Total HEART Score = $total / 10',
      ],
      interpretation:
          'Risk stratification for undifferentiated chest pain in the Emergency Department (Six AJ et al., Neth Heart J 2008; Backus et al., Int J Cardiol 2013).',
      warnings: const [
        'Clinical Safety Warning: Do NOT use HEART score if STEMI is present on ECG or in unstable/shock patients. Low HEART scores often require serial troponin verification per institutional HEART Pathway.',
      ],
      summaryText: 'HEART Score: $total / 10 — $classification',
    );
  }
}
