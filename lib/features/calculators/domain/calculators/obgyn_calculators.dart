import 'dart:math' as math;

import '../calculation_result.dart';
import '../input_validation.dart';

/// Category G – Obstetrics & Gynecology (OB-GYN) Calculators (21–29).
abstract final class ObgynCalculators {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static DateTime? _parseIsoDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) {
      return DateTime.utc(raw.year, raw.month, raw.day);
    }
    final s = raw.toString().trim();
    if (s.isEmpty) return null;
    final parsed = DateTime.tryParse(s);
    if (parsed == null) return null;
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  static String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${_months[d.month - 1]} ${d.year}';
  }

  static String _formatWeeksDays(int totalDays) {
    final weeks = totalDays ~/ 7;
    final days = totalDays % 7;
    return '${weeks}w ${days}d';
  }

  static String _trimesterForDays(int totalDays) {
    if (totalDays < 14 * 7) return 'First Trimester (< 14w 0d)';
    if (totalDays < 28 * 7) return 'Second Trimester (14w 0d – 27w 6d)';
    return 'Third Trimester (≥ 28w 0d)';
  }

  /// 21. Estimated Due Date (EDD) & Gestational Age by LMP (Naegele's Rule)
  static CalculationResult calculateEddLmp(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final lmp = _parseIsoDate(inputs['lmp_date']);
    if (lmp == null) {
      errors['lmp_date'] = 'Last Menstrual Period (LMP) date is required.';
    }

    final now = DateTime.now();
    final defaultRef = DateTime.utc(now.year, now.month, now.day);
    final refRaw = inputs['reference_date'];
    DateTime? refDate;
    if (InputValidation.isMissing(refRaw)) {
      refDate = defaultRef;
    } else {
      refDate = _parseIsoDate(refRaw);
      if (refDate == null) {
        errors['reference_date'] = 'Enter a valid assessment date.';
      }
    }

    final cycleLen = InputValidation.optionalPositive(
          inputs,
          'cycle_length',
          'Menstrual Cycle Length',
          errors,
        ) ??
        28.0;

    if (cycleLen < 21 || cycleLen > 45) {
      errors['cycle_length'] =
          'Menstrual cycle length must be between 21 and 45 days for Naegele adjustment.';
    }

    if (errors.isNotEmpty || lmp == null || refDate == null) {
      return CalculationResult.invalid(errors);
    }

    final cycleOffset = (cycleLen - 28.0).round();
    final edd = lmp.add(Duration(days: 280 + cycleOffset));
    final rawDaysSinceLmp = refDate.difference(lmp).inDays;
    final adjustedGaDays = rawDaysSinceLmp - cycleOffset;

    if (adjustedGaDays < 0) {
      return CalculationResult.invalid({
        'reference_date':
            'Assessment date cannot precede the adjusted LMP/ovulation baseline.',
      });
    }
    if (adjustedGaDays > 315) {
      return CalculationResult.invalid({
        'lmp_date':
            'Calculated gestational age exceeds 45 weeks (${_formatWeeksDays(adjustedGaDays)}). Verify LMP year.',
      });
    }

    final daysRemaining = edd.difference(refDate).inDays;
    final eddStr = _formatDate(edd);
    final gaStr = _formatWeeksDays(adjustedGaDays);
    final trimester = _trimesterForDays(adjustedGaDays);

    final unusual = <String>[];
    if (adjustedGaDays >= 294) {
      unusual.add(
        'Gestational age is ≥ 42w 0d (post-term threshold); confirm dating with first-trimester ultrasound.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: adjustedGaDays.toDouble(),
      formattedPrimary: eddStr,
      primaryUnit: 'EDD',
      primaryLabel: 'Estimated Due Date (Naegele\'s Rule)',
      classification: '$trimester · GA $gaStr',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: cycleOffset == 0
          ? 'EDD = LMP + 280 days (40 weeks)'
          : 'EDD = LMP + 280 + ($cycleOffset day cycle offset)',
      breakdownSteps: [
        'LMP = ${_formatDate(lmp)} | Assessment date = ${_formatDate(refDate)}',
        'Cycle length = ${cycleLen.round()} days (offset from 28-day cycle: ${cycleOffset >= 0 ? '+$cycleOffset' : '$cycleOffset'} days)',
        'Estimated Due Date (EDD) = $eddStr',
        'Gestational Age on ${_formatDate(refDate)} = $gaStr ($adjustedGaDays days)',
        daysRemaining >= 0
            ? 'Days remaining to EDD = $daysRemaining days'
            : 'Days past EDD = ${-daysRemaining} days',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Gestational Age (GA)',
          value: gaStr,
          unit: 'weeks/days',
        ),
        SecondaryResultValue(
          label: daysRemaining >= 0 ? 'Days to EDD' : 'Days Past EDD',
          value: daysRemaining.abs().toString(),
          unit: 'days',
        ),
      ],
      interpretation:
          'Estimated delivery date (40w 0d) and current gestational age from LMP.',
      warnings: const [
        'Dating Confirmation (ACOG): First-trimester crown-rump length (CRL) ultrasound is the most accurate method for establishing/confirming EDD. Re-date by ultrasound if LMP vs ultrasound discrepancy exceeds ACOG thresholds (e.g., >5 days at ≤8w6d or >7 days at 9w0d–13w6d).',
      ],
      limitations: const [
        'Assumes reliable recall of LMP, regular ovulatory cycles, and no recent hormonal contraception.',
      ],
      unusualFlags: unusual,
      summaryText: 'EDD (LMP): $eddStr | GA: $gaStr',
    );
  }

  /// 22. Estimated Due Date & GA by Ultrasound
  static CalculationResult calculateEddUsg(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final scanDate = _parseIsoDate(inputs['scan_date']);
    if (scanDate == null) {
      errors['scan_date'] = 'Ultrasound scan date is required.';
    }

    final scanWeeks = InputValidation.requirePositive(
      inputs,
      'scan_weeks',
      'Gestational Weeks at Scan',
      errors,
    );
    final scanDays = InputValidation.optionalNonNegative(
          inputs,
          'scan_days',
          'Additional Days at Scan',
          errors,
        ) ??
        0.0;

    if (scanWeeks != null && (scanWeeks < 4 || scanWeeks > 42)) {
      errors['scan_weeks'] = 'Scan gestational weeks must be between 4 and 42.';
    }
    if (scanDays < 0 || scanDays > 6) {
      errors['scan_days'] = 'Additional days must be between 0 and 6.';
    }

    final now = DateTime.now();
    final defaultRef = DateTime.utc(now.year, now.month, now.day);
    final refRaw = inputs['reference_date'];
    DateTime? refDate;
    if (InputValidation.isMissing(refRaw)) {
      refDate = defaultRef;
    } else {
      refDate = _parseIsoDate(refRaw);
      if (refDate == null) {
        errors['reference_date'] = 'Enter a valid assessment date.';
      }
    }

    if (errors.isNotEmpty || scanDate == null || scanWeeks == null || refDate == null) {
      return CalculationResult.invalid(errors);
    }

    final scanGaDays = scanWeeks.round() * 7 + scanDays.round();
    final edd = scanDate.add(Duration(days: 280 - scanGaDays));
    final currentGaDays = refDate.difference(scanDate).inDays + scanGaDays;

    if (currentGaDays < 0 || currentGaDays > 315) {
      return CalculationResult.invalid({
        'reference_date':
            'Assessment date yields an invalid gestational age (${_formatWeeksDays(currentGaDays)}). Verify dates.',
      });
    }

    final eddStr = _formatDate(edd);
    final currentGaStr = _formatWeeksDays(currentGaDays);
    final daysRemaining = edd.difference(refDate).inDays;

    final unusual = <String>[];
    if (scanWeeks >= 28) {
      unusual.add(
        'Third-trimester biometry (≥28 weeks) has a wider margin of error (±21–30 days); do not re-date an established first-trimester EDD.',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: currentGaDays.toDouble(),
      formattedPrimary: eddStr,
      primaryUnit: 'EDD',
      primaryLabel: 'Ultrasound-Derived EDD',
      classification: '${_trimesterForDays(currentGaDays)} · Current GA $currentGaStr',
      classificationSeverity: ResultSeverity.info,
      formulaUsed: 'EDD = Scan Date + (280 − GA_at_scan_days)',
      breakdownSteps: [
        'Scan Date = ${_formatDate(scanDate)} | Scan GA = ${_formatWeeksDays(scanGaDays)} ($scanGaDays days)',
        'Remaining days from scan to 40w 0d = 280 − $scanGaDays = ${280 - scanGaDays} days',
        'Ultrasound EDD = $eddStr',
        'Current GA on ${_formatDate(refDate)} = $currentGaStr ($currentGaDays days)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Current Gestational Age',
          value: currentGaStr,
          unit: 'weeks/days',
        ),
        SecondaryResultValue(
          label: daysRemaining >= 0 ? 'Days to EDD' : 'Days Past EDD',
          value: daysRemaining.abs().toString(),
          unit: 'days',
        ),
      ],
      interpretation:
          'Estimated due date anchored to obstetric ultrasound biometry.',
      limitations: const [
        'First-trimester CRL (<14 weeks) offers the highest dating precision (±5–7 days). Second- and third-trimester biometry carries progressively wider uncertainty.',
      ],
      unusualFlags: unusual,
      summaryText: 'EDD (USG): $eddStr | Current GA: $currentGaStr',
    );
  }

  /// 23. Bishop Score (Cervical Ripeness for Induction)
  static CalculationResult calculateBishopScore(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const keys = [
      ('dilation', 'Cervical Dilation', 3),
      ('effacement', 'Cervical Effacement', 3),
      ('station', 'Fetal Station', 3),
      ('consistency', 'Cervical Consistency', 2),
      ('position', 'Cervical Position', 2),
    ];

    var total = 0;
    final stepDetails = <String>[];
    for (final (key, label, maxPts) in keys) {
      final raw = inputs[key];
      final val = InputValidation.parseNumber(raw)?.round();
      if (val == null || val < 0 || val > maxPts) {
        errors[key] = 'Select $label.';
      } else {
        total += val;
        stepDetails.add('$label: +$val pts');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    String classification;
    ResultSeverity severity;
    if (total >= 8) {
      classification = 'Score ≥ 8 — Favorable cervix (Higher likelihood of vaginal delivery with induction)';
      severity = ResultSeverity.normal;
    } else if (total <= 6) {
      classification = 'Score ≤ 6 — Unfavorable cervix (Cervical ripening often considered per ACOG)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'Score 7 — Intermediate cervical readiness';
      severity = ResultSeverity.info;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: total.toDouble(),
      formattedPrimary: total.toString(),
      primaryUnit: '/ 13 pts',
      primaryLabel: 'Bishop Score',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed:
          'Bishop Score = Dilation + Effacement + Station + Consistency + Position',
      breakdownSteps: [
        ...stepDetails,
        'Total Bishop Score = $total / 13',
      ],
      interpretation:
          'Assesses pre-induction cervical favorability. Historically, scores ≥8 are associated with vaginal delivery success comparable to spontaneous labor, while scores ≤6 generally suggest an unfavorable cervix.',
      limitations: const [
        'Subjective digital cervical assessment with inter-observer variability.',
        'Induction decisions must integrate parity, fetal presentation, gestational age, membrane status, and maternal-fetal indications.',
      ],
      summaryText: 'Bishop Score: $total / 13 — $classification',
    );
  }

  /// 24. Estimated Fetal Weight (EFW) – Hadlock IV (BPD, HC, AC, FL)
  static CalculationResult calculateEfwHadlock(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final unit = inputs['bio_unit']?.toString() ?? 'cm';
    final bpdRaw = InputValidation.requirePositive(inputs, 'bpd', 'BPD', errors);
    final hcRaw = InputValidation.requirePositive(inputs, 'hc', 'HC', errors);
    final acRaw = InputValidation.requirePositive(inputs, 'ac', 'AC', errors);
    final flRaw = InputValidation.requirePositive(inputs, 'fl', 'FL', errors);

    if (errors.isNotEmpty ||
        bpdRaw == null ||
        hcRaw == null ||
        acRaw == null ||
        flRaw == null) {
      return CalculationResult.invalid(errors);
    }

    final div = unit == 'mm' ? 10.0 : 1.0;
    final bpd = bpdRaw / div;
    final hc = hcRaw / div;
    final ac = acRaw / div;
    final fl = flRaw / div;

    final unusual = <String>[];
    if (bpd < 1.5 || bpd > 12.0) {
      unusual.add('BPD (${InputValidation.fmt(bpd, 2)} cm) is outside typical 2nd/3rd-trimester range. Verify unit ($unit).');
    }
    if (hc < 5.0 || hc > 42.0) {
      unusual.add('HC (${InputValidation.fmt(hc, 2)} cm) is outside typical range. Verify unit ($unit).');
    }
    if (ac < 4.0 || ac > 46.0) {
      unusual.add('AC (${InputValidation.fmt(ac, 2)} cm) is outside typical range. Verify unit ($unit).');
    }
    if (fl < 1.0 || fl > 10.0) {
      unusual.add('FL (${InputValidation.fmt(fl, 2)} cm) is outside typical range. Verify unit ($unit).');
    }

    // Hadlock FP et al., Am J Obstet Gynecol 1985;151(3):333-337
    final log10Efw = 1.3596 +
        0.0064 * hc +
        0.0424 * ac +
        0.174 * fl +
        0.00061 * bpd * ac -
        0.00386 * ac * fl;

    final efwGrams = math.pow(10.0, log10Efw).toDouble();
    if (efwGrams.isNaN || efwGrams.isInfinite || efwGrams <= 0 || efwGrams > 15000) {
      return CalculationResult.invalid({
        'ac': 'Biometry values yield an out-of-range weight estimate. Verify inputs and units ($unit).',
      });
    }

    final efwKg = efwGrams / 1000.0;
    final formattedG = InputValidation.fmt(efwGrams, 0);
    final formattedKg = InputValidation.fmt(efwKg, 2);

    return CalculationResult(
      isValid: true,
      primaryValue: efwGrams,
      formattedPrimary: formattedG,
      primaryUnit: 'g',
      primaryLabel: 'Estimated Fetal Weight (Hadlock IV)',
      classification: '$formattedKg kg (Sonographic Estimate)',
      classificationSeverity: ResultSeverity.info,
      formulaUsed:
          'log₁₀(EFW) = 1.3596 + 0.0064(HC) + 0.0424(AC) + 0.174(FL) + 0.00061(BPD×AC) − 0.00386(AC×FL)',
      breakdownSteps: [
        if (unit == 'mm')
          'Converted to cm: BPD=${InputValidation.fmt(bpd, 2)}, HC=${InputValidation.fmt(hc, 2)}, AC=${InputValidation.fmt(ac, 2)}, FL=${InputValidation.fmt(fl, 2)} cm'
        else
          'Biometry (cm): BPD=${InputValidation.fmt(bpd, 2)}, HC=${InputValidation.fmt(hc, 2)}, AC=${InputValidation.fmt(ac, 2)}, FL=${InputValidation.fmt(fl, 2)}',
        'log₁₀(EFW) = ${InputValidation.fmt(log10Efw, 5)}',
        'EFW = 10^(${InputValidation.fmt(log10Efw, 5)}) = $formattedG g ($formattedKg kg)',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Weight in Kilograms',
          value: formattedKg,
          unit: 'kg',
        ),
      ],
      interpretation:
          'Sonographic fetal weight estimate using Hadlock\'s 4-parameter model. Interpret against gestational age-specific growth percentiles.',
      limitations: const [
        'Ultrasound EFW has an inherent estimation margin of roughly ±10–15% (wider at macrosomia, oligohydramnios, or maternal obesity).',
        'Do not diagnose fetal growth restriction (FGR) or macrosomia without gestational age percentile charts and Doppler/clinical context.',
      ],
      unusualFlags: unusual,
      summaryText: 'EFW (Hadlock IV): $formattedG g ($formattedKg kg)',
    );
  }

  /// 25. Apgar Score (Neonatal Delivery Assessment)
  static CalculationResult calculateApgarScore(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    const keys = [
      ('appearance', 'Appearance (Color)'),
      ('pulse', 'Pulse (Heart Rate)'),
      ('grimace', 'Grimace (Reflex Irritability)'),
      ('activity', 'Activity (Muscle Tone)'),
      ('respiration', 'Respiration'),
    ];

    var total = 0;
    final steps = <String>[];
    for (final (key, label) in keys) {
      final val = InputValidation.parseNumber(inputs[key])?.round();
      if (val == null || val < 0 || val > 2) {
        errors[key] = 'Select $label (0–2).';
      } else {
        total += val;
        steps.add('$label: $val / 2');
      }
    }

    if (errors.isNotEmpty) {
      return CalculationResult.invalid(errors);
    }

    String classification;
    ResultSeverity severity;
    if (total >= 7) {
      classification = '7–10: Reassuring neonatal adaptation';
      severity = ResultSeverity.normal;
    } else if (total >= 4) {
      classification = '4–6: Moderately abnormal (Close evaluation / supportive care)';
      severity = ResultSeverity.caution;
    } else {
      classification = '0–3: Low Apgar score (Urgent clinical evaluation / resuscitation)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: total.toDouble(),
      formattedPrimary: total.toString(),
      primaryUnit: '/ 10',
      primaryLabel: 'Apgar Score',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'Apgar = Appearance + Pulse + Grimace + Activity + Respiration',
      breakdownSteps: [
        ...steps,
        'Total Apgar Score = $total / 10',
      ],
      interpretation:
          'Standardized 1-minute and 5-minute (and every 5 min up to 20 min if <7) clinical assessment of newborn transition.',
      warnings: const [
        'Resuscitation Priority (AAP / ACOG): Never wait for the 1-minute Apgar score to initiate neonatal resuscitation. Begin NRP stabilization immediately based on breathing, tone, and heart rate.',
      ],
      limitations: const [
        'Affected by prematurity, maternal analgesia/anesthesia, congenital anomalies, and inter-observer variability; does not independently predict long-term neurologic outcome.',
      ],
      summaryText: 'Apgar Score: $total / 10 — $classification',
    );
  }

  /// 26. Beta-hCG Doubling Time & 48-Hour Change
  static CalculationResult calculateHcgDoubling(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final hcg1 = InputValidation.requirePositive(
      inputs,
      'hcg1',
      'Initial β-hCG',
      errors,
    );
    final hcg2 = InputValidation.requirePositive(
      inputs,
      'hcg2',
      'Repeat β-hCG',
      errors,
    );
    final hours = InputValidation.requirePositive(
      inputs,
      'hours',
      'Time Interval',
      errors,
    );

    if (errors.isNotEmpty || hcg1 == null || hcg2 == null || hours == null) {
      return CalculationResult.invalid(errors);
    }

    final unusual = <String>[];
    if (hours < 12 || hours > 240) {
      unusual.add(
        'Time interval (${InputValidation.fmt(hours, 1)} hours) is outside the typical 48-hour (24–96 hr) serial β-hCG testing window.',
      );
    }
    if (hcg1 > 3500 || hcg2 > 3500) {
      unusual.add(
        'Serum β-hCG exceeds ~3,500 mIU/mL: serial doubling times become nonlinear/slower and transvaginal ultrasound takes precedence over hCG kinetics.',
      );
    }

    final ratio = hcg2 / hcg1;
    final pctActual = (ratio - 1.0) * 100.0;
    final pct48h = (math.pow(ratio, 48.0 / hours).toDouble() - 1.0) * 100.0;

    if ((hcg2 - hcg1).abs() < 1e-9) {
      return CalculationResult(
        isValid: true,
        primaryValue: 0.0,
        formattedPrimary: '0.0',
        primaryUnit: '% / 48 hr (Plateau)',
        primaryLabel: '48-Hour β-hCG Change',
        classification: 'Plateaued β-hCG (No rise or fall)',
        classificationSeverity: ResultSeverity.caution,
        formulaUsed: '48h % Change = [(hCG₂ / hCG₁)^(48 / Δt) − 1] × 100',
        breakdownSteps: [
          'Initial β-hCG = ${InputValidation.fmt(hcg1, 1)} mIU/mL, Repeat β-hCG = ${InputValidation.fmt(hcg2, 1)} mIU/mL',
          'Ratio = 1.000 → Plateau (doubling time undefined)',
        ],
        warnings: const [
          'Clinical Context (ACOG): Plateaued or abnormally rising β-hCG requires clinical and ultrasound correlation to exclude ectopic pregnancy or nonviable gestation.',
        ],
        unusualFlags: unusual,
        summaryText: 'β-hCG Plateau: 0.0% change over ${InputValidation.fmt(hours, 1)} hr',
      );
    }

    if (hcg2 < hcg1) {
      final halfLifeHours = (hours * math.ln2) / math.log(hcg1 / hcg2);
      return CalculationResult(
        isValid: true,
        primaryValue: pct48h,
        formattedPrimary: InputValidation.fmt(pct48h, 1),
        primaryUnit: '% / 48 hr',
        primaryLabel: '48-Hour β-hCG Change (Declining)',
        classification:
            'Falling β-hCG (Half-life ≈ ${InputValidation.fmt(halfLifeHours, 1)} hr)',
        classificationSeverity: ResultSeverity.caution,
        formulaUsed:
            'Half-life = [Δt × ln(2)] / ln(hCG₁ / hCG₂) | 48h % = [(hCG₂/hCG₁)^(48/Δt) − 1] × 100',
        breakdownSteps: [
          'Interval change = ${InputValidation.fmt(pctActual, 1)}% over ${InputValidation.fmt(hours, 1)} hours',
          'Projected 48-hour change = ${InputValidation.fmt(pct48h, 1)}%',
          'Clearance half-life = ${InputValidation.fmt(halfLifeHours, 1)} hours',
        ],
        secondaryValues: [
          SecondaryResultValue(
            label: 'Half-life',
            value: InputValidation.fmt(halfLifeHours, 1),
            unit: 'hours',
          ),
          SecondaryResultValue(
            label: 'Interval Change',
            value: InputValidation.fmt(pctActual, 1),
            unit: '%',
          ),
        ],
        interpretation:
            'Declining β-hCG trajectory. Interpret alongside clinical stability, symptoms, and ultrasound findings (miscarriage, resolving pregnancy, or ectopic pregnancy monitoring).',
        warnings: const [
          'Do not diagnose pregnancy location or resolution from β-hCG kinetics alone; maintain clinical surveillance until resolved or localized.',
        ],
        unusualFlags: unusual,
        summaryText:
            'Declining β-hCG: ${InputValidation.fmt(pct48h, 1)}% / 48 hr (Half-life ${InputValidation.fmt(halfLifeHours, 1)} hr)',
      );
    }

    // Rising β-hCG
    final doublingHours = (hours * math.ln2) / math.log(ratio);
    final doublingDays = doublingHours / 24.0;

    String classification;
    ResultSeverity severity;
    if (pct48h >= 53.0) {
      classification = '48h rise ≥ 53% (${InputValidation.fmt(pct48h, 1)}%) — Within typical early viable IUP threshold';
      severity = ResultSeverity.normal;
    } else if (pct48h >= 35.0) {
      classification = '48h rise 35%–52% (${InputValidation.fmt(pct48h, 1)}%) — Borderline; correlate clinically & by USG';
      severity = ResultSeverity.caution;
    } else {
      classification = '48h rise < 35% (${InputValidation.fmt(pct48h, 1)}%) — Suboptimal rise; evaluate for ectopic/nonviable pregnancy';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: doublingHours,
      formattedPrimary: InputValidation.fmt(doublingHours, 1),
      primaryUnit: 'hours',
      primaryLabel: 'β-hCG Doubling Time',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'Doubling Time = [Δt × ln(2)] / ln(hCG₂ / hCG₁)',
      breakdownSteps: [
        'Ratio = ${InputValidation.fmt(hcg2, 1)} / ${InputValidation.fmt(hcg1, 1)} = ${InputValidation.fmt(ratio, 4)} (+${InputValidation.fmt(pctActual, 1)}% over ${InputValidation.fmt(hours, 1)} hr)',
        'Doubling Time = (${InputValidation.fmt(hours, 1)} × 0.6931) / ln(${InputValidation.fmt(ratio, 4)}) = ${InputValidation.fmt(doublingHours, 1)} hours (${InputValidation.fmt(doublingDays, 2)} days)',
        'Normalized 48-hour rise = +${InputValidation.fmt(pct48h, 1)}%',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: '48-Hour Rise',
          value: '+${InputValidation.fmt(pct48h, 1)}',
          unit: '%',
        ),
        SecondaryResultValue(
          label: 'Doubling Time (Days)',
          value: InputValidation.fmt(doublingDays, 2),
          unit: 'days',
        ),
      ],
      interpretation:
          'In hemodynamically stable early pregnancies with low initial β-hCG, ACOG notes minimal expected 48-hour rises of ~35–53% depending on initial concentration.',
      warnings: const [
        'Clinical Caution: Normal β-hCG doubling does not completely exclude ectopic pregnancy, and slower rises can occasionally occur in viable pregnancies or multiples. Always integrate symptoms and pelvic ultrasound.',
      ],
      unusualFlags: unusual,
      summaryText:
          'β-hCG Doubling Time: ${InputValidation.fmt(doublingHours, 1)} hr (+${InputValidation.fmt(pct48h, 1)}% / 48 hr)',
    );
  }

  /// 27. Obstetric Shock Index (OSI)
  static CalculationResult calculateObstetricShockIndex(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final hr = InputValidation.requirePositive(inputs, 'hr', 'Heart Rate', errors);
    final sbp = InputValidation.requirePositive(
      inputs,
      'sbp',
      'Systolic Blood Pressure',
      errors,
    );
    if (errors.isNotEmpty || hr == null || sbp == null) {
      return CalculationResult.invalid(errors);
    }

    final osi = hr / sbp;
    final formatted = InputValidation.fmt(osi, 2);

    final unusual = <String>[];
    if (hr < 30 || hr > 240 || sbp < 40 || sbp > 260) {
      unusual.add('Vital signs are at an extreme physiological limit; verify measurement.');
    }

    String classification;
    ResultSeverity severity;
    if (osi < 0.7) {
      classification = 'OSI < 0.7 (Below typical 0.7–0.9 pregnancy/postpartum range)';
      severity = ResultSeverity.neutral;
    } else if (osi <= 0.9) {
      classification = 'OSI 0.7–0.9 (Typical pregnancy / early postpartum reference)';
      severity = ResultSeverity.normal;
    } else if (osi < 1.0) {
      classification = 'OSI 0.91–0.99 (Borderline elevation; monitor closely)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'OSI ≥ 1.0 (Elevated — associated with significant hemorrhage / hemodynamic compromise)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: osi,
      formattedPrimary: formatted,
      primaryUnit: 'ratio',
      primaryLabel: 'Obstetric Shock Index (OSI)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'OSI = Heart Rate (bpm) / Systolic BP (mmHg)',
      breakdownSteps: [
        'OSI = ${InputValidation.fmt(hr, 0)} bpm ÷ ${InputValidation.fmt(sbp, 0)} mmHg = $formatted',
      ],
      interpretation:
          'Early hemodynamic triage marker in obstetric hemorrhage (PPH) and sepsis. Normal obstetric range is ~0.7–0.9; values ≥1.0 warrant urgent obstetric evaluation and volume/hemorrhage assessment.',
      warnings: const [
        'Pregnancy Physiology Caveat: Healthy pregnant/postpartum patients can compensate until >1,000–1,500 mL blood loss; never rely on Shock Index alone to rule out concealed hemorrhage, and note beta-blockers/preeclampsia alter HR and BP.',
      ],
      unusualFlags: unusual,
      summaryText: 'Obstetric Shock Index: $formatted',
    );
  }

  /// 28. Risk of Malignancy Index (RMI 1 – Jacobs) for Ovarian Masses
  static CalculationResult calculateRmiOvarian(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final usgChoice = inputs['usg_features']?.toString();
    final menopause = inputs['menopause']?.toString();
    final ca125 = InputValidation.requireNonNegative(
      inputs,
      'ca125',
      'Serum CA-125',
      errors,
    );

    int? uScore;
    if (usgChoice == '0') {
      uScore = 0;
    } else if (usgChoice == '1') {
      uScore = 1;
    } else if (usgChoice == '3') {
      uScore = 3;
    } else {
      errors['usg_features'] = 'Select ultrasound score (U).';
    }

    int? mScore;
    if (menopause == 'pre') {
      mScore = 1;
    } else if (menopause == 'post') {
      mScore = 3;
    } else {
      errors['menopause'] = 'Select menopausal status (M).';
    }

    if (errors.isNotEmpty || uScore == null || mScore == null || ca125 == null) {
      return CalculationResult.invalid(errors);
    }

    final rmi = uScore * mScore * ca125;
    final formatted = InputValidation.fmt(rmi, 1);

    String classification;
    ResultSeverity severity;
    if (rmi < 25) {
      classification = 'RMI < 25 — Low risk stratification reference';
      severity = ResultSeverity.normal;
    } else if (rmi < 200) {
      classification = 'RMI 25–199 — Moderate/Intermediate risk stratification reference';
      severity = ResultSeverity.caution;
    } else {
      classification = 'RMI ≥ 200 — High risk threshold (RCOG/NICE MDT gynecologic oncology referral)';
      severity = ResultSeverity.elevatedRisk;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: rmi,
      formattedPrimary: formatted,
      primaryUnit: 'RMI score',
      primaryLabel: 'Risk of Malignancy Index (RMI 1)',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'RMI 1 = U × M × CA-125 (U/mL)',
      breakdownSteps: [
        'Ultrasound score (U) = $uScore (from 5 features: multilocular, solid areas, bilateral, ascites, metastases)',
        'Menopausal score (M) = $mScore (${menopause == 'post' ? 'Postmenopausal' : 'Premenopausal'})',
        'Serum CA-125 = ${InputValidation.fmt(ca125, 1)} U/mL',
        'RMI 1 = $uScore × $mScore × ${InputValidation.fmt(ca125, 1)} = $formatted',
      ],
      interpretation:
          'Triages adnexal masses using Jacobs RMI 1 (adopted by RCOG Green-top Guideline 62 and NICE CG122, where ≥200 or ≥250 prompts specialist oncology review).',
      warnings: const [
        'Non-Diagnostic Screening Index: CA-125 can be markedly elevated in benign conditions (endometriosis, fibroids, PID, adenomyosis, pregnancy, liver disease). RMI cannot confirm or exclude malignancy without imaging/histopathology.',
      ],
      summaryText: 'RMI 1: $formatted (U=$uScore, M=$mScore, CA-125=${InputValidation.fmt(ca125, 1)})',
    );
  }

  /// 29. Pregnancy Weight Gain (IOM / ACOG Guidelines)
  static CalculationResult calculatePregnancyWeightGain(
    Map<String, dynamic> inputs,
  ) {
    final errors = <String, String>{};
    final gestation = inputs['gestation_type']?.toString() ?? 'singleton';
    final preWeight = InputValidation.requirePositive(
      inputs,
      'pre_weight',
      'Pre-pregnancy Weight',
      errors,
    );
    final heightCm = InputValidation.requirePositive(
      inputs,
      'height',
      'Height',
      errors,
    );
    final currWeight = InputValidation.requirePositive(
      inputs,
      'current_weight',
      'Current Weight',
      errors,
    );
    final gaWeeks = InputValidation.requireNonNegative(
      inputs,
      'ga_weeks',
      'Gestational Age',
      errors,
    );

    if (gaWeeks != null && gaWeeks > 42) {
      errors['ga_weeks'] = 'Gestational age cannot exceed 42 weeks.';
    }

    if (errors.isNotEmpty ||
        preWeight == null ||
        heightCm == null ||
        currWeight == null ||
        gaWeeks == null) {
      return CalculationResult.invalid(errors);
    }

    final heightM = heightCm / 100.0;
    final preBmi = preWeight / (heightM * heightM);
    final actualGain = currWeight - preWeight;

    String bmiCategory;
    String totalTargetRange;
    String statusClassification;
    ResultSeverity severity = ResultSeverity.info;
    final secondary = <SecondaryResultValue>[
      SecondaryResultValue(
        label: 'Pre-pregnancy BMI',
        value: InputValidation.fmt(preBmi, 1),
        unit: 'kg/m²',
      ),
    ];
    final steps = <String>[
      'Pre-pregnancy BMI = ${InputValidation.fmt(preWeight, 1)} / (${InputValidation.fmt(heightM, 3)})² = ${InputValidation.fmt(preBmi, 1)} kg/m²',
      'Current weight change = ${InputValidation.fmt(currWeight, 1)} − ${InputValidation.fmt(preWeight, 1)} = ${actualGain >= 0 ? '+' : ''}${InputValidation.fmt(actualGain, 1)} kg',
    ];

    if (gestation == 'twin') {
      if (preBmi < 18.5) {
        bmiCategory = 'Underweight (<18.5 kg/m²)';
        totalTargetRange = 'Insufficient IOM twin data (Individualize)';
        statusClassification =
            'Underweight Twin Gestation — No standardized IOM target range';
      } else if (preBmi < 25.0) {
        bmiCategory = 'Normal weight (18.5–24.9 kg/m²)';
        totalTargetRange = '17.0–25.0 kg';
        statusClassification = 'Twin IOM Term Target: 17.0–25.0 kg';
      } else if (preBmi < 30.0) {
        bmiCategory = 'Overweight (25.0–29.9 kg/m²)';
        totalTargetRange = '14.0–23.0 kg';
        statusClassification = 'Twin IOM Term Target: 14.0–23.0 kg';
      } else {
        bmiCategory = 'Obesity (≥30.0 kg/m²)';
        totalTargetRange = '11.0–19.0 kg';
        statusClassification = 'Twin IOM Term Target: 11.0–19.0 kg';
      }
      secondary.add(
        SecondaryResultValue(
          label: 'IOM Twin Term Target',
          value: totalTargetRange,
          unit: '',
          note: bmiCategory,
        ),
      );
      steps.add('Pre-pregnancy BMI category: $bmiCategory → Twin total target: $totalTargetRange');
    } else {
      double minTotal, maxTotal, rateMin, rateMax;
      if (preBmi < 18.5) {
        bmiCategory = 'Underweight (<18.5 kg/m²)';
        minTotal = 12.5;
        maxTotal = 18.0;
        rateMin = 0.44;
        rateMax = 0.58;
      } else if (preBmi < 25.0) {
        bmiCategory = 'Normal weight (18.5–24.9 kg/m²)';
        minTotal = 11.5;
        maxTotal = 16.0;
        rateMin = 0.35;
        rateMax = 0.50;
      } else if (preBmi < 30.0) {
        bmiCategory = 'Overweight (25.0–29.9 kg/m²)';
        minTotal = 7.0;
        maxTotal = 11.5;
        rateMin = 0.23;
        rateMax = 0.33;
      } else {
        bmiCategory = 'Obesity (≥30.0 kg/m²)';
        minTotal = 5.0;
        maxTotal = 9.0;
        rateMin = 0.17;
        rateMax = 0.27;
      }
      totalTargetRange = '${InputValidation.fmt(minTotal, 1)}–${InputValidation.fmt(maxTotal, 1)} kg';

      // Expected gain at current GA (IOM assumes 0.5–2.0 kg in 1st trimester up to 13 weeks)
      double expLow, expHigh;
      if (gaWeeks <= 13) {
        final frac = gaWeeks / 13.0;
        expLow = 0.5 * frac;
        expHigh = 2.0 * frac;
      } else {
        final extraWeeks = gaWeeks - 13.0;
        expLow = 0.5 + extraWeeks * rateMin;
        expHigh = 2.0 + extraWeeks * rateMax;
      }

      if (actualGain < expLow) {
        statusClassification =
            'Below expected IOM range at ${InputValidation.fmt(gaWeeks, 0)}w (${InputValidation.fmt(expLow, 1)}–${InputValidation.fmt(expHigh, 1)} kg)';
        severity = ResultSeverity.caution;
      } else if (actualGain <= expHigh) {
        statusClassification =
            'Within expected IOM range at ${InputValidation.fmt(gaWeeks, 0)}w (${InputValidation.fmt(expLow, 1)}–${InputValidation.fmt(expHigh, 1)} kg)';
        severity = ResultSeverity.normal;
      } else {
        statusClassification =
            'Above expected IOM range at ${InputValidation.fmt(gaWeeks, 0)}w (${InputValidation.fmt(expLow, 1)}–${InputValidation.fmt(expHigh, 1)} kg)';
        severity = ResultSeverity.caution;
      }

      secondary.addAll([
        SecondaryResultValue(
          label: 'Expected at ${InputValidation.fmt(gaWeeks, 0)}w',
          value: '${InputValidation.fmt(expLow, 1)}–${InputValidation.fmt(expHigh, 1)}',
          unit: 'kg',
        ),
        SecondaryResultValue(
          label: 'Total Term Target',
          value: totalTargetRange,
          unit: '',
          note: bmiCategory,
        ),
      ]);
      steps.add('Pre-pregnancy BMI category: $bmiCategory → Term target: $totalTargetRange');
      steps.add(
        'Expected gain by ${InputValidation.fmt(gaWeeks, 0)}w (0.5–2 kg 1st trim + ${InputValidation.fmt(rateMin, 2)}–${InputValidation.fmt(rateMax, 2)} kg/wk 2nd/3rd trim) = ${InputValidation.fmt(expLow, 1)}–${InputValidation.fmt(expHigh, 1)} kg',
      );
    }

    return CalculationResult(
      isValid: true,
      primaryValue: actualGain,
      formattedPrimary:
          '${actualGain >= 0 ? '+' : ''}${InputValidation.fmt(actualGain, 1)}',
      primaryUnit: 'kg',
      primaryLabel: 'Cumulative Gestational Weight Gain',
      classification: statusClassification,
      classificationSeverity: severity,
      formulaUsed: 'Weight Gain = Current Weight − Pre-pregnancy Weight (IOM 2009)',
      breakdownSteps: steps,
      secondaryValues: secondary,
      interpretation:
          'Evaluates maternal weight gain relative to IOM / ACOG 2009 pre-pregnancy BMI targets.',
      limitations: const [
        'Rapid weight gain may reflect fluid retention/edema (evaluate blood pressure/preeclampsia) rather than nutrition alone.',
        'Does not replace individualized obstetrical nutrition counseling in hyperemesis, GDM, or multifetal gestation ≥ triplets.',
      ],
      summaryText:
          'Pregnancy Weight Gain: ${actualGain >= 0 ? '+' : ''}${InputValidation.fmt(actualGain, 1)} kg at ${InputValidation.fmt(gaWeeks, 0)}w (Target $totalTargetRange)',
    );
  }

  /// 39. Urine Protein-to-Creatinine Ratio (UPCR) for Preeclampsia / Nephrology
  static CalculationResult calculateUrinePcr(Map<String, dynamic> inputs) {
    final errors = <String, String>{};
    final uProtein = InputValidation.requireNonNegative(
      inputs,
      'urine_protein',
      'Urine Protein',
      errors,
    );
    final uCreatinine = InputValidation.requirePositive(
      inputs,
      'urine_creatinine',
      'Urine Creatinine',
      errors,
    );
    if (errors.isNotEmpty || uProtein == null || uCreatinine == null) {
      return CalculationResult.invalid(errors);
    }

    final ratioMgMg = uProtein / uCreatinine;
    final ratioMgG = ratioMgMg * 1000.0;
    final ratioMgMmol = ratioMgMg * 113.12; // 1 mg/mg ≈ 113.12 mg/mmol
    final formatted = InputValidation.fmt(ratioMgMg, 2);

    final isSignificant = ratioMgMg >= 0.30;
    final isNephrotic = ratioMgMg >= 3.5;

    String classification;
    ResultSeverity severity;
    if (isNephrotic) {
      classification = 'UPCR ≥ 3.5 mg/mg (Nephrotic-range proteinuria threshold)';
      severity = ResultSeverity.elevatedRisk;
    } else if (isSignificant) {
      classification = 'UPCR ≥ 0.3 mg/mg (Meets ACOG/ISSHP preeclampsia proteinuria threshold)';
      severity = ResultSeverity.caution;
    } else {
      classification = 'UPCR < 0.3 mg/mg (Below standard preeclampsia proteinuria threshold)';
      severity = ResultSeverity.normal;
    }

    return CalculationResult(
      isValid: true,
      primaryValue: ratioMgMg,
      formattedPrimary: formatted,
      primaryUnit: 'mg/mg',
      primaryLabel: 'Urine Protein-to-Creatinine Ratio',
      classification: classification,
      classificationSeverity: severity,
      formulaUsed: 'UPCR (mg/mg) = Urine Protein (mg/dL) / Urine Creatinine (mg/dL)',
      breakdownSteps: [
        'UPCR = ${InputValidation.fmt(uProtein, 1)} mg/dL ÷ ${InputValidation.fmt(uCreatinine, 1)} mg/dL = $formatted mg/mg',
        'Equivalent = ${InputValidation.fmt(ratioMgG, 0)} mg/g ≈ ${InputValidation.fmt(ratioMgMmol, 1)} mg/mmol',
      ],
      secondaryValues: [
        SecondaryResultValue(
          label: 'Equivalent (mg/g)',
          value: InputValidation.fmt(ratioMgG, 0),
          unit: 'mg/g',
          note: '≥300 mg/g threshold',
        ),
        SecondaryResultValue(
          label: 'SI Equivalent (mg/mmol)',
          value: InputValidation.fmt(ratioMgMmol, 1),
          unit: 'mg/mmol',
          note: '≥30 mg/mmol threshold',
        ),
      ],
      interpretation:
          'Spot urine protein-to-creatinine ratio correlates with 24-hour urine protein excretion; ≥0.3 mg/mg (or ≥30 mg/mmol) supports significant proteinuria in preeclampsia evaluation (ACOG PB 222 / ISSHP).',
      limitations: const [
        'Transient proteinuria can occur with UTI, fever, contamination, or vigorous exercise; preeclampsia can also occur without proteinuria when severe features are present.',
      ],
      summaryText: 'UPCR: $formatted mg/mg (${InputValidation.fmt(ratioMgMmol, 1)} mg/mmol)',
    );
  }
}
