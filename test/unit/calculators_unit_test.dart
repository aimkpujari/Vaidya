import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaidya/features/calculators/domain/calculator_category.dart';
import 'package:vaidya/features/calculators/domain/calculator_registry.dart';

void main() {
  group('Clinical Formula Registry Integrity', () {
    test('contains all 54 calculators with unique IDs and citations', () {
      expect(CalculatorRegistry.all.length, 54);
      final ids = CalculatorRegistry.all.map((c) => c.id).toSet();
      expect(ids.length, 54);

      for (final calc in CalculatorRegistry.all) {
        expect(calc.formulaReference.formulaId, isNotEmpty);
        expect(calc.formulaReference.version, isNotEmpty);
        expect(calc.formulaReference.citation, isNotEmpty);
        expect(calc.formulaReference.limitations, isNotEmpty);
      }
    });

    test('contains all 11 categories and 6 Quick Access calculators', () {
      expect(CalculatorCategory.values.length, 11);
      for (final cat in CalculatorCategory.values) {
        expect(CalculatorRegistry.byCategory(cat), isNotEmpty);
      }
      expect(
        CalculatorRegistry.quickAccess.map((c) => c.id).toSet(),
        {
          'bmi',
          'bsa',
          'crcl',
          'egfr',
          'corrected_calcium',
          'anion_gap',
        },
      );
    });

    test('search supports abbreviations, names, and clinical terminology', () {
      expect(
        CalculatorRegistry.search('quetelet').map((c) => c.id),
        contains('bmi'),
      );
      expect(
        CalculatorRegistry.search('holliday').map((c) => c.id),
        contains('daily_fluid'),
      );
      expect(
        CalculatorRegistry.search('ckd-epi').map((c) => c.id),
        contains('egfr'),
      );
      expect(
        CalculatorRegistry.search('bazett').map((c) => c.id),
        contains('qtc'),
      );
      expect(
        CalculatorRegistry.search('katz').map((c) => c.id),
        contains('corrected_sodium'),
      );
    });
  });

  group('1. BMI Calculator', () {
    test('normal and classification boundaries', () {
      // 70 kg, 175 cm -> 70 / 3.0625 = 22.857...
      final normal = CalculatorRegistry.evaluate('bmi', {
        'weight': '70',
        'height': '175',
      });
      expect(normal.isValid, isTrue);
      expect(normal.primaryValue, closeTo(22.8571, 0.001));
      expect(normal.formattedPrimary, '22.9');
      expect(normal.classification, contains('Normal weight'));
      expect(
        normal.warnings.join(' '),
        contains('Asian Indian'),
      );

      // Boundary 18.5
      final bound185 = CalculatorRegistry.evaluate('bmi', {
        'weight': '53.465',
        'height': '170',
      });
      expect(bound185.primaryValue, closeTo(18.5, 0.001));
      expect(bound185.classification, contains('Normal weight'));

      // Underweight < 18.5
      final under = CalculatorRegistry.evaluate('bmi', {
        'weight': '50',
        'height': '175',
      });
      expect(under.classification, contains('Underweight'));

      // Obesity Class III >= 40
      final obese3 = CalculatorRegistry.evaluate('bmi', {
        'weight': '130',
        'height': '170',
      });
      expect(obese3.classification, contains('Obesity Class III'));
    });

    test('missing, negative, zero, and extreme values', () {
      expect(CalculatorRegistry.evaluate('bmi', {'weight': '', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmi', {'weight': '-5', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmi', {'weight': '70', 'height': '0'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmi', {'weight': 'abc', 'height': '170'}).isValid, isFalse);

      final extreme = CalculatorRegistry.evaluate('bmi', {
        'weight': '450',
        'height': '170',
      });
      expect(extreme.isValid, isTrue);
      expect(extreme.unusualFlags, isNotEmpty);
    });
  });

  group('2. Body Surface Area (BSA)', () {
    test('Mosteller equation accuracy', () {
      // sqrt((170 * 70) / 3600) = sqrt(3.30555...) = 1.8181...
      final res = CalculatorRegistry.evaluate('bsa', {
        'weight': '70',
        'height': '170',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(math.sqrt(170 * 70 / 3600.0), 1e-6));
      expect(res.formattedPrimary, '1.82');
    });

    test('invalid inputs rejected', () {
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '0', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '70'}).isValid, isFalse);
    });
  });

  group('3. Ideal Body Weight (IBW)', () {
    test('Devine male & female calculations', () {
      // 177.8 cm = 70 inches -> 10 inches above 60 -> Male = 50 + 23 = 73.0 kg
      final male = CalculatorRegistry.evaluate('ibw', {
        'sex': 'male',
        'height': '177.8',
      });
      expect(male.isValid, isTrue);
      expect(male.primaryValue, closeTo(73.0, 0.01));
      expect(male.warnings, isEmpty);

      // Female = 45.5 + 23 = 68.5 kg
      final female = CalculatorRegistry.evaluate('ibw', {
        'sex': 'female',
        'height': '177.8',
      });
      expect(female.isValid, isTrue);
      expect(female.primaryValue, closeTo(68.5, 0.01));
    });

    test('below 5 feet extrapolated estimate and domain boundary', () {
      // 140 cm = 55.118 in -> Male: 50 + 2.3 * (-4.882) = 38.77 kg
      final shortAdult = CalculatorRegistry.evaluate('ibw', {
        'sex': 'male',
        'height': '140',
      });
      expect(shortAdult.isValid, isTrue);
      expect(shortAdult.primaryValue, closeTo(50 + 2.3 * (140 / 2.54 - 60), 0.01));
      expect(shortAdult.warnings.join(' '), contains('Extrapolated Estimate'));

      // Height yielding <= 0 IBW (e.g. 90 cm) is rejected
      final tooShort = CalculatorRegistry.evaluate('ibw', {
        'sex': 'female',
        'height': '90',
      });
      expect(tooShort.isValid, isFalse);
    });
  });

  group('4. Adjusted Body Weight', () {
    test('computes Adjusted BW and warns on convention', () {
      // 70 + 0.4 * (110 - 70) = 86.0
      final res = CalculatorRegistry.evaluate('adjusted_bw', {
        'actual_bw': '110',
        'ibw': '70',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(86.0, 0.001));
      expect(res.warnings.join(' '), contains('0.4 correction factor is a clinical convention'));

      // Actual < IBW flags unusual
      final under = CalculatorRegistry.evaluate('adjusted_bw', {
        'actual_bw': '55',
        'ibw': '70',
      });
      expect(under.isValid, isTrue);
      expect(under.unusualFlags, isNotEmpty);
    });
  });

  group('5. BMR Calculator (Mifflin-St Jeor)', () {
    test('male and female formulas', () {
      // Male: 10*70 + 6.25*175 - 5*30 + 5 = 700 + 1093.75 - 150 + 5 = 1648.75
      final male = CalculatorRegistry.evaluate('bmr', {
        'sex': 'male',
        'age': '30',
        'weight': '70',
        'height': '175',
      });
      expect(male.isValid, isTrue);
      expect(male.primaryValue, closeTo(1648.75, 0.001));
      expect(male.interpretation, contains('not a direct measurement'));

      // Female: 10*60 + 6.25*165 - 5*40 - 161 = 600 + 1031.25 - 200 - 161 = 1270.25
      final female = CalculatorRegistry.evaluate('bmr', {
        'sex': 'female',
        'age': '40',
        'weight': '60',
        'height': '165',
      });
      expect(female.isValid, isTrue);
      expect(female.primaryValue, closeTo(1270.25, 0.001));
    });
  });

  group('6. Daily Calorie Requirement (TDEE)', () {
    test('supports direct BMR and anthropometric inputs across activity factors', () {
      final res = CalculatorRegistry.evaluate('daily_calories', {
        'input_mode': 'direct_bmr',
        'bmr': '1600',
        'activity_level': 'moderately_active',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(1600 * 1.55, 0.001));
      expect(res.interpretation, contains('estimate'));

      final anthro = CalculatorRegistry.evaluate('daily_calories', {
        'input_mode': 'anthropometric',
        'sex': 'male',
        'age': '30',
        'weight': '70',
        'height': '175',
        'activity_level': 'sedentary',
      });
      expect(anthro.isValid, isTrue);
      expect(anthro.primaryValue, closeTo(1648.75 * 1.2, 0.01));
    });
  });

  group('7. Daily Fluid Requirement', () {
    test('adult configurable rate and pediatric Holliday-Segar + 4-2-1', () {
      final adult = CalculatorRegistry.evaluate('daily_fluid', {
        'age_group': 'adult',
        'weight': '70',
        'adult_method': '30',
      });
      expect(adult.isValid, isTrue);
      expect(adult.primaryValue, closeTo(2100.0, 0.01));
      expect(adult.warnings.join(' '), contains('NOT resuscitation'));

      // Pediatric 25 kg:
      // Daily: 10*100 + 10*50 + 5*20 = 1000 + 500 + 100 = 1600 mL/day
      // Hourly (4-2-1): 10*4 + 10*2 + 5*1 = 40 + 20 + 5 = 65 mL/hr
      final ped25 = CalculatorRegistry.evaluate('daily_fluid', {
        'age_group': 'pediatric',
        'weight': '25',
      });
      expect(ped25.isValid, isTrue);
      expect(ped25.primaryValue, closeTo(1600.0, 0.001));
      expect(ped25.secondaryValues.first.value, '65.0');

      // Pediatric boundary 8 kg -> 800 mL/day, 32 mL/hr
      final ped8 = CalculatorRegistry.evaluate('daily_fluid', {
        'age_group': 'pediatric',
        'weight': '8',
      });
      expect(ped8.primaryValue, closeTo(800.0, 0.001));
      expect(ped8.secondaryValues.first.value, '32.0');
    });
  });

  group('8. Mean Arterial Pressure (MAP)', () {
    test('computes MAP and rejects SBP <= DBP', () {
      // 80 + (120 - 80)/3 = 93.333...
      final res = CalculatorRegistry.evaluate('map', {'sbp': '120', 'dbp': '80'});
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(93.3333, 0.001));

      expect(CalculatorRegistry.evaluate('map', {'sbp': '80', 'dbp': '90'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('map', {'sbp': '80', 'dbp': '80'}).isValid, isFalse);
    });
  });

  group('9. Pulse Pressure', () {
    test('computes SBP - DBP and rejects SBP <= DBP', () {
      final res = CalculatorRegistry.evaluate('pulse_pressure', {
        'sbp': '130',
        'dbp': '80',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(50.0, 0.001));
      expect(
        CalculatorRegistry.evaluate('pulse_pressure', {'sbp': '70', 'dbp': '80'}).isValid,
        isFalse,
      );
    });
  });

  group('10. Corrected QT Interval (QTc)', () {
    test('Bazett and Fridericia at normal and high HR', () {
      // QT = 400 ms, HR = 60 bpm -> RR = 1.0 s -> both = 400 ms
      final at60 = CalculatorRegistry.evaluate('qtc', {
        'qt': '400',
        'hr': '60',
        'formula': 'bazett',
      });
      expect(at60.isValid, isTrue);
      expect(at60.primaryValue, closeTo(400.0, 0.001));
      expect(at60.secondaryValues[1].value, '400');

      // QT = 360 ms, HR = 120 bpm -> RR = 0.5 s
      // Bazett = 360 / sqrt(0.5) = 509.11688
      // Fridericia = 360 / 0.5^(1/3) = 453.571
      final at120 = CalculatorRegistry.evaluate('qtc', {
        'qt': '360',
        'hr': '120',
        'formula': 'fridericia',
      });
      expect(at120.isValid, isTrue);
      expect(at120.primaryValue, closeTo(360 / math.pow(0.5, 1 / 3), 0.01));
      expect(at120.secondaryValues[0].value, '509');
      expect(at120.warnings.join(' '), contains('overcorrects'));
      expect(at120.warnings.join(' '), contains('Do NOT diagnose'));

      // HR = 0 rejected
      expect(CalculatorRegistry.evaluate('qtc', {'qt': '400', 'hr': '0'}).isValid, isFalse);
    });
  });

  group('11. Creatinine Clearance (Cockcroft-Gault)', () {
    test('mg/dL and umol/L conversion, male & female', () {
      // Male, Age 60, Wt 72 kg, SCr 1.0 mg/dL -> ((140-60)*72)/(72*1) = 80.0
      final male = CalculatorRegistry.evaluate('crcl', {
        'sex': 'male',
        'age': '60',
        'weight': '72',
        'weight_type': 'actual',
        'scr': '1.0',
        'scr_unit': 'mg/dL',
      });
      expect(male.isValid, isTrue);
      expect(male.primaryValue, closeTo(80.0, 0.001));
      expect(male.warnings.join(' '), contains('Do NOT confuse Cockcroft-Gault'));

      // Female, 88.4 umol/L (= 1.0 mg/dL) -> 80 * 0.85 = 68.0
      final femaleSi = CalculatorRegistry.evaluate('crcl', {
        'sex': 'female',
        'age': '60',
        'weight': '72',
        'weight_type': 'ideal',
        'scr': '88.4',
        'scr_unit': 'µmol/L',
      });
      expect(femaleSi.isValid, isTrue);
      expect(femaleSi.primaryValue, closeTo(68.0, 0.01));

      // Age >= 140 or SCr = 0 rejected
      expect(
        CalculatorRegistry.evaluate('crcl', {
          'sex': 'male',
          'age': '140',
          'weight': '70',
          'scr': '1.0',
        }).isValid,
        isFalse,
      );
      expect(
        CalculatorRegistry.evaluate('crcl', {
          'sex': 'male',
          'age': '60',
          'weight': '70',
          'scr': '0',
        }).isValid,
        isFalse,
      );
    });
  });

  group('12. eGFR (CKD-EPI 2021)', () {
    test('race-free 2021 equation for female and male + unit conversion', () {
      // Reference test case: Female, Age 50, SCr 0.9 mg/dL
      // ratio = 0.9 / 0.7 = 1.285714 > 1 -> min=1, max=1.285714^-1.200
      // 142 * 1 * (0.9/0.7)^(-1.2) * 0.9938^50 * 1.012 = 78.10...
      final female = CalculatorRegistry.evaluate('egfr', {
        'sex': 'female',
        'age': '50',
        'scr': '0.9',
        'scr_unit': 'mg/dL',
      });
      expect(female.isValid, isTrue);
      final expectedF = 142.0 *
          math.pow(0.9 / 0.7, -1.200) *
          math.pow(0.9938, 50) *
          1.012;
      expect(female.primaryValue, closeTo(expectedF, 0.001));

      // Male, Age 60, SCr 0.8 mg/dL (ratio < 1: 0.8/0.9)
      final male = CalculatorRegistry.evaluate('egfr', {
        'sex': 'male',
        'age': '60',
        'scr': '0.8',
        'scr_unit': 'mg/dL',
      });
      final expectedM = 142.0 *
          math.pow(0.8 / 0.9, -0.302) *
          math.pow(0.9938, 60);
      expect(male.primaryValue, closeTo(expectedM, 0.001));

      // Age < 18 rejected
      expect(
        CalculatorRegistry.evaluate('egfr', {
          'sex': 'male',
          'age': '12',
          'scr': '0.7',
        }).isValid,
        isFalse,
      );
    });
  });

  group('13. Corrected Calcium', () {
    test('Payne formula and critical illness limitation', () {
      // 8.0 + 0.8 * (4.0 - 2.5) = 9.20
      final res = CalculatorRegistry.evaluate('corrected_calcium', {
        'calcium': '8.0',
        'albumin': '2.5',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(9.2, 0.001));
      expect(res.warnings.join(' ').toLowerCase(), contains('ionized calcium'));
    });
  });

  group('14. Corrected Sodium in Hyperglycemia', () {
    test('both 1.6 and 2.4 computed; no positive correction if glucose <= 100', () {
      // Na 130, Glucose 500 -> +4.0 * 1.6 = 136.4, +4.0 * 2.4 = 139.6
      final hyper = CalculatorRegistry.evaluate('corrected_sodium', {
        'sodium': '130',
        'glucose': '500',
        'factor': '1.6',
      });
      expect(hyper.isValid, isTrue);
      expect(hyper.primaryValue, closeTo(136.4, 0.001));
      expect(hyper.secondaryValues[0].value, '136.4');
      expect(hyper.secondaryValues[1].value, '139.6');

      // Glucose = 85 -> unchanged 130.0
      final normo = CalculatorRegistry.evaluate('corrected_sodium', {
        'sodium': '130',
        'glucose': '85',
        'factor': '2.4',
      });
      expect(normo.isValid, isTrue);
      expect(normo.primaryValue, closeTo(130.0, 0.001));
      expect(normo.warnings.join(' '), contains('NOT applied'));
    });
  });

  group('15. Anion Gap', () {
    test('uncorrected and optional albumin-corrected AG', () {
      final basic = CalculatorRegistry.evaluate('anion_gap', {
        'sodium': '140',
        'chloride': '104',
        'bicarbonate': '24',
      });
      expect(basic.isValid, isTrue);
      expect(basic.primaryValue, closeTo(12.0, 0.001));
      expect(basic.warnings.join(' '), contains('Do NOT automatically classify'));

      // With Albumin 2.0: AG = 12, Corrected AG = 12 + 2.5 * (4.0 - 2.0) = 17.0
      final corrected = CalculatorRegistry.evaluate('anion_gap', {
        'sodium': '140',
        'chloride': '104',
        'bicarbonate': '24',
        'albumin': '2.0',
      });
      expect(corrected.isValid, isTrue);
      expect(corrected.primaryValue, closeTo(17.0, 0.001));
      expect(corrected.secondaryValues.first.value, '12.0');
    });
  });

  group('16. Serum Osmolality', () {
    test('conventional mg/dL, SI mmol/L, and optional osmolar gap', () {
      // 2*140 + 90/18 + 14/2.8 = 280 + 5 + 5 = 290
      final conv = CalculatorRegistry.evaluate('serum_osmolality', {
        'sodium': '140',
        'glucose': '90',
        'glucose_unit': 'mg/dL',
        'bun_urea': '14',
        'bun_unit': 'BUN (mg/dL)',
      });
      expect(conv.isValid, isTrue);
      expect(conv.primaryValue, closeTo(290.0, 0.001));
      expect(conv.secondaryValues, isEmpty);

      // SI: 2*140 + 5.0 + 5.0 = 290 + Measured 312 -> Osmolar gap 22.0
      final siWithMeasured = CalculatorRegistry.evaluate('serum_osmolality', {
        'sodium': '140',
        'glucose': '5.0',
        'glucose_unit': 'mmol/L',
        'bun_urea': '5.0',
        'bun_unit': 'Urea (mmol/L)',
        'measured_osm': '312',
      });
      expect(siWithMeasured.isValid, isTrue);
      expect(siWithMeasured.primaryValue, closeTo(290.0, 0.001));
      expect(siWithMeasured.secondaryValues.first.label, 'Osmolar Gap');
      expect(siWithMeasured.secondaryValues.first.value, '22.0');
    });
  });

  group('17. FENa', () {
    test('computes FENa and guards division by zero', () {
      // (15 * 2.0) / (140 * 100) * 100 = 30 / 14000 * 100 = 0.21428...%
      final res = CalculatorRegistry.evaluate('fena', {
        'cr_unit': 'mg/dL',
        'urine_na': '15',
        'serum_na': '140',
        'urine_cr': '100',
        'serum_cr': '2.0',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(0.214285, 0.001));
      expect(res.formattedPrimary, '0.21');
      expect(res.warnings.join(' ').toLowerCase(), contains('diuretics'));

      expect(
        CalculatorRegistry.evaluate('fena', {
          'urine_na': '15',
          'serum_na': '140',
          'urine_cr': '0',
          'serum_cr': '2.0',
        }).isValid,
        isFalse,
      );
    });
  });

  group('18. Absolute Neutrophil Count (ANC)', () {
    test('unit conversions, optional bands, and >100% validation', () {
      // WBC 4.0 x10^3/uL, Segs 30%, Bands 5% -> 4000 * 0.35 = 1400 cells/uL
      final res = CalculatorRegistry.evaluate('anc', {
        'wbc': '4.0',
        'wbc_unit': '×10³/µL',
        'neutrophils': '30',
        'bands': '5',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(1400.0, 0.001));
      expect(res.classification, contains('Mild neutropenia'));

      // WBC in x10^9/L without bands: 1.5 * 1000 * 0.20 = 300 (Severe)
      final severe = CalculatorRegistry.evaluate('anc', {
        'wbc': '1.5',
        'wbc_unit': '×10⁹/L',
        'neutrophils': '20',
      });
      expect(severe.isValid, isTrue);
      expect(severe.primaryValue, closeTo(300.0, 0.001));
      expect(severe.classification, contains('Severe neutropenia'));

      // Segs + Bands > 100% rejected
      expect(
        CalculatorRegistry.evaluate('anc', {
          'wbc': '5.0',
          'neutrophils': '85',
          'bands': '20',
        }).isValid,
        isFalse,
      );
    });
  });

  group('19. Corrected Reticulocyte Count & RPI', () {
    test('corrected retic and auto/custom maturation factor RPI', () {
      // Retic 4.0%, Hct 22.5%, Ref 45% -> Corrected = 4.0 * 0.5 = 2.0%
      // Auto maturation factor for Hct 22.5% (20-29%) = 2.0 -> RPI = 1.0
      final res = CalculatorRegistry.evaluate('reticulocyte', {
        'retic_pct': '4.0',
        'patient_hct': '22.5',
        'ref_hct': '45',
        'maturation_mode': 'auto',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(2.0, 0.001));
      expect(res.secondaryValues.first.value, '1.00');

      // Custom maturation factor 1.5 -> RPI = 2.0 / 1.5 = 1.33
      final custom = CalculatorRegistry.evaluate('reticulocyte', {
        'retic_pct': '4.0',
        'patient_hct': '22.5',
        'ref_hct': '45',
        'maturation_mode': 'custom',
        'maturation_factor': '1.5',
      });
      expect(custom.isValid, isTrue);
      expect(custom.secondaryValues.first.value, '1.33');
    });
  });

  group('20. IV Drip Rate Calculator', () {
    test('calculates mL/hr and drops/min across presets and custom drop factors', () {
      // 1000 mL over 8 hr 0 min, 20 drops/mL -> 125.0 mL/hr, (1000*20)/480 = 41.666... drops/min
      final res = CalculatorRegistry.evaluate('iv_drip_rate', {
        'volume_ml': '1000',
        'hours': '8',
        'minutes': '0',
        'drop_factor_mode': '20',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(41.6667, 0.001));
      expect(res.formattedPrimary, '41.7');
      expect(res.secondaryValues.first.value, '125.0');
      expect(res.warnings.join(' '), contains('Actual fluid delivery'));

      // 500 mL over 0 hr 30 min, 60 microdrip -> 1000.0 mL/hr, (500*60)/30 = 1000.0 drops/min
      final micro = CalculatorRegistry.evaluate('iv_drip_rate', {
        'volume_ml': '500',
        'hours': '0',
        'minutes': '30',
        'drop_factor_mode': '60',
      });
      expect(micro.isValid, isTrue);
      expect(micro.primaryValue, closeTo(1000.0, 0.001));
      expect(micro.unusualFlags, isNotEmpty);

      // Total duration 0 rejected
      expect(
        CalculatorRegistry.evaluate('iv_drip_rate', {
          'volume_ml': '500',
          'hours': '0',
          'minutes': '0',
          'drop_factor_mode': '20',
        }).isValid,
        isFalse,
      );
    });
  });

  group('OB-GYN Department Calculators (21–29)', () {
    test('21. EDD & GA by LMP (Naegele) and cycle adjustment', () {
      // LMP 2026-01-01 + 280 days = 2026-10-08
      // Reference 2026-03-12 = 70 days = 10w 0d
      final res = CalculatorRegistry.evaluate('edd_lmp', {
        'lmp_date': '2026-01-01',
        'reference_date': '2026-03-12',
      });
      expect(res.isValid, isTrue);
      expect(res.formattedPrimary, '08 Oct 2026');
      expect(res.secondaryValues[0].value, '10w 0d');

      // 35-day cycle (+7 days offset) -> EDD 15 Oct 2026, GA 9w 0d
      final adj = CalculatorRegistry.evaluate('edd_lmp', {
        'lmp_date': '2026-01-01',
        'reference_date': '2026-03-12',
        'cycle_length': '35',
      });
      expect(adj.isValid, isTrue);
      expect(adj.formattedPrimary, '15 Oct 2026');
      expect(adj.secondaryValues[0].value, '9w 0d');

      expect(CalculatorRegistry.evaluate('edd_lmp', {}).isValid, isFalse);
    });

    test('22. EDD & GA by Ultrasound', () {
      // Scan 2026-03-01 at 12w 0d (84 days) -> 196 days left -> EDD = 2026-09-13
      // Ref 2026-03-15 (+14 days) -> Current GA = 14w 0d
      final res = CalculatorRegistry.evaluate('edd_usg', {
        'scan_date': '2026-03-01',
        'scan_weeks': '12',
        'scan_days': '0',
        'reference_date': '2026-03-15',
      });
      expect(res.isValid, isTrue);
      expect(res.formattedPrimary, '13 Sep 2026');
      expect(res.secondaryValues[0].value, '14w 0d');
    });

    test('23. Bishop Score sum and threshold stratification', () {
      final fav = CalculatorRegistry.evaluate('bishop_score', {
        'dilation': '2',
        'effacement': '2',
        'station': '2',
        'consistency': '2',
        'position': '1',
      });
      expect(fav.isValid, isTrue);
      expect(fav.primaryValue, 9.0);
      expect(fav.classification, contains('Favorable'));

      expect(
        CalculatorRegistry.evaluate('bishop_score', {'dilation': '2'}).isValid,
        isFalse,
      );
    });

    test('24. EFW Hadlock IV in cm and mm', () {
      // BPD 9.2, HC 32.5, AC 33.5, FL 7.2 cm -> ~3146 g
      final cmRes = CalculatorRegistry.evaluate('efw_hadlock', {
        'bio_unit': 'cm',
        'bpd': '9.2',
        'hc': '32.5',
        'ac': '33.5',
        'fl': '7.2',
      });
      expect(cmRes.isValid, isTrue);
      expect(cmRes.primaryValue, closeTo(3146.08, 0.5));

      final mmRes = CalculatorRegistry.evaluate('efw_hadlock', {
        'bio_unit': 'mm',
        'bpd': '92',
        'hc': '325',
        'ac': '335',
        'fl': '72',
      });
      expect(mmRes.isValid, isTrue);
      expect(mmRes.primaryValue, closeTo(cmRes.primaryValue!, 1e-6));
    });

    test('25. Apgar Score sums and resuscitation warning', () {
      final res = CalculatorRegistry.evaluate('apgar_score', {
        'appearance': '1',
        'pulse': '2',
        'grimace': '2',
        'activity': '2',
        'respiration': '2',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 9.0);
      expect(res.classification, contains('Reassuring'));
      expect(res.warnings.join(' '), contains('Never wait'));
    });

    test('26. Beta-hCG Doubling Time, plateau, and declining half-life', () {
      // 500 -> 1000 over 48 hr -> exactly 48.0 hr doubling, +100.0%
      final doubling = CalculatorRegistry.evaluate('hcg_doubling_time', {
        'hcg1': '500',
        'hcg2': '1000',
        'hours': '48',
      });
      expect(doubling.isValid, isTrue);
      expect(doubling.primaryValue, closeTo(48.0, 0.001));
      expect(doubling.secondaryValues[0].value, '+100.0');

      // Plateau
      final plateau = CalculatorRegistry.evaluate('hcg_doubling_time', {
        'hcg1': '800',
        'hcg2': '800',
        'hours': '48',
      });
      expect(plateau.isValid, isTrue);
      expect(plateau.classification, contains('Plateau'));

      // Declining 1000 -> 500 over 48 hr -> -50.0%, half-life 48.0 hr
      final falling = CalculatorRegistry.evaluate('hcg_doubling_time', {
        'hcg1': '1000',
        'hcg2': '500',
        'hours': '48',
      });
      expect(falling.isValid, isTrue);
      expect(falling.primaryValue, closeTo(-50.0, 0.01));
      expect(falling.secondaryValues[0].value, '48.0');
    });

    test('27. Obstetric Shock Index', () {
      final high = CalculatorRegistry.evaluate('obstetric_shock_index', {
        'hr': '115',
        'sbp': '92',
      });
      expect(high.isValid, isTrue);
      expect(high.primaryValue, closeTo(1.25, 0.001));
      expect(high.classification, contains('≥ 1.0'));
    });

    test('28. Risk of Malignancy Index (RMI 1)', () {
      // U=3, M=3 (post), CA-125=40 -> 360
      final res = CalculatorRegistry.evaluate('rmi_ovarian', {
        'usg_features': '3',
        'menopause': 'post',
        'ca125': '40',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(360.0, 0.001));
      expect(res.classification, contains('High risk'));
    });

    test('29. Pregnancy Weight Gain (IOM)', () {
      // Pre-BMI = 58 / 1.62^2 = 22.1 (Normal: 11.5-16.0 kg)
      // At 23w (10w past 13w): expected = [0.5+3.5, 2.0+5.0] = [4.0, 7.0] kg
      // Current 64 - 58 = +6.0 kg -> Within expected IOM range
      final res = CalculatorRegistry.evaluate('pregnancy_weight_gain', {
        'gestation_type': 'singleton',
        'pre_weight': '58',
        'height': '162',
        'current_weight': '64',
        'ga_weeks': '23',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(6.0, 0.001));
      expect(res.classification, contains('Within expected IOM range'));
    });
  });

  group('Indian Hospital & Specialty Calculators (30–54)', () {
    test('30. Waist-to-Hip & Waist-to-Height Ratio', () {
      final res = CalculatorRegistry.evaluate('whr', {
        'sex': 'male',
        'waist': '96',
        'hip': '100',
        'height': '172',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(0.96, 0.001));
      expect(res.classification, contains('Substantially increased'));
      expect(res.secondaryValues.first.value, '0.56');
    });

    test('31. Mid-Parental Target Height (Boy & Girl)', () {
      final boy = CalculatorRegistry.evaluate('mid_parental_height', {
        'child_sex': 'male',
        'father_height': '174',
        'mother_height': '160',
      });
      expect(boy.isValid, isTrue);
      expect(boy.primaryValue, closeTo((174 + 160 + 13) / 2.0, 0.01));

      final girl = CalculatorRegistry.evaluate('mid_parental_height', {
        'child_sex': 'female',
        'father_height': '174',
        'mother_height': '160',
      });
      expect(girl.isValid, isTrue);
      expect(girl.primaryValue, closeTo((174 + 160 - 13) / 2.0, 0.01));
    });

    test('32. CHA2DS2-VASc & 33. HAS-BLED', () {
      final chads = CalculatorRegistry.evaluate('cha2ds2_vasc', {
        'age_band': '>=75',
        'sex': 'female',
        'chf': 'no',
        'htn': 'yes',
        'diabetes': 'yes',
        'stroke': 'no',
        'vascular': 'no',
      });
      expect(chads.isValid, isTrue);
      expect(chads.primaryValue, 5.0);

      final hasBled = CalculatorRegistry.evaluate('has_bled', {
        'htn': 'yes',
        'renal': 'no',
        'liver': 'no',
        'stroke': 'yes',
        'bleeding': 'no',
        'labile_inr': 'no',
        'elderly': 'yes',
        'drugs': 'yes',
        'alcohol': 'no',
      });
      expect(hasBled.isValid, isTrue);
      expect(hasBled.primaryValue, 4.0);
      expect(hasBled.warnings.join(' '), contains('NOT by itself'));
    });

    test('34. Friedewald LDL-C and TG >= 400 guard', () {
      final res = CalculatorRegistry.evaluate('ldl_friedewald', {
        'tc': '200',
        'hdl': '45',
        'tg': '150',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(125.0, 0.01));

      expect(
        CalculatorRegistry.evaluate('ldl_friedewald', {
          'tc': '240',
          'hdl': '40',
          'tg': '420',
        }).isValid,
        isFalse,
      );
    });

    test('35. Free Water Deficit & 36. Winter Formula', () {
      // 70 kg * 0.6 * (154/140 - 1) = 42 * 0.1 = 4.20 L
      final fwd = CalculatorRegistry.evaluate('free_water_deficit', {
        'tbw_factor': '0.6',
        'weight': '70',
        'sodium': '154',
      });
      expect(fwd.isValid, isTrue);
      expect(fwd.primaryValue, closeTo(4.2, 0.01));

      // HCO3 = 12 -> 1.5*12 + 8 = 26 ± 2 -> actual 27 within range
      final win = CalculatorRegistry.evaluate('winters_formula', {
        'bicarbonate': '12',
        'actual_pco2': '27',
      });
      expect(win.isValid, isTrue);
      expect(win.primaryValue, closeTo(26.0, 0.01));
      expect(win.classification, contains('within expected range'));
    });

    test('37. Vasopressor Infusion Rate & 38. Corrected Phenytoin', () {
      // 4 mg in 50 mL = 80 mcg/mL; 60 kg at 0.1 mcg/kg/min = 6 mcg/min = 360 mcg/hr -> 4.50 mL/hr
      final pump = CalculatorRegistry.evaluate('infusion_rate_mcg', {
        'drug_mg': '4',
        'diluent_ml': '50',
        'weight': '60',
        'dose_mcg_kg_min': '0.1',
      });
      expect(pump.isValid, isTrue);
      expect(pump.primaryValue, closeTo(4.5, 0.001));

      // Phenytoin 8.0, Albumin 2.0, normal renal -> 8 / (0.2*2 + 0.1) = 16.0
      final pht = CalculatorRegistry.evaluate('corrected_phenytoin', {
        'phenytoin': '8.0',
        'albumin': '2.0',
        'renal_status': 'normal',
      });
      expect(pht.isValid, isTrue);
      expect(pht.primaryValue, closeTo(16.0, 0.01));
    });

    test('39. Urine PCR (UPCR)', () {
      final res = CalculatorRegistry.evaluate('urine_pcr', {
        'urine_protein': '45',
        'urine_creatinine': '90',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(0.5, 0.001));
      expect(res.classification, contains('≥ 0.3 mg/mg'));
    });

    test('40-44. Emergency: GCS, Parkland, qSOFA, CURB-65, Wells DVT', () {
      final gcs = CalculatorRegistry.evaluate('gcs', {
        'eye': '3',
        'verbal': '4',
        'motor': '5',
      });
      expect(gcs.primaryValue, 12.0);

      // Parkland: 4 * 60 * 30 = 7200 mL (3600 in 1st 8h -> 450/hr, 3600 in next 16h -> 225/hr)
      final burn = CalculatorRegistry.evaluate('parkland_burn', {
        'weight': '60',
        'tbsa': '30',
      });
      expect(burn.primaryValue, closeTo(7200.0, 0.01));
      expect(burn.secondaryValues[0].value, '450');
      expect(burn.secondaryValues[1].value, '225');

      final qsofa = CalculatorRegistry.evaluate('qsofa', {
        'rr': 'yes',
        'mentation': 'no',
        'sbp': 'yes',
      });
      expect(qsofa.primaryValue, 2.0);

      final curb = CalculatorRegistry.evaluate('curb65', {
        'confusion': 'yes',
        'urea': 'yes',
        'rr': 'yes',
        'bp': 'no',
        'age': 'yes',
      });
      expect(curb.primaryValue, 4.0);

      final wells = CalculatorRegistry.evaluate('wells_dvt', {
        'cancer': 'yes',
        'paralysis': 'no',
        'bedridden': 'no',
        'tenderness': 'yes',
        'swelling': 'yes',
        'calf': 'no',
        'pitting': 'no',
        'collateral': 'no',
        'previous_dvt': 'no',
        'alternative_dx': 'yes',
      });
      expect(wells.primaryValue, 1.0); // 3 - 2 = 1
    });

    test('45-47. ICU: P/F Ratio, A-a Gradient, HEART Score', () {
      final pf = CalculatorRegistry.evaluate('pf_ratio', {
        'pao2': '80',
        'fio2': '50',
        'fio2_unit': '%',
      });
      expect(pf.primaryValue, closeTo(160.0, 0.01));
      expect(pf.classification, contains('Moderate ARDS'));

      // Age 40, FiO2 21% (0.21), PaO2 90, PaCO2 40, Patm 760:
      // PAO2 = 0.21*(713) - 50 = 149.73 - 50 = 99.73 -> A-a = 9.73
      final aa = CalculatorRegistry.evaluate('aa_gradient', {
        'age': '40',
        'pao2': '90',
        'paco2': '40',
        'fio2': '21',
        'fio2_unit': '%',
      });
      expect(aa.isValid, isTrue);
      expect(aa.primaryValue, closeTo(9.73, 0.05));

      final heart = CalculatorRegistry.evaluate('heart_score', {
        'history': '2',
        'ecg': '1',
        'age': '2',
        'risk': '1',
        'troponin': '1',
      });
      expect(heart.primaryValue, 7.0);
    });

    test('48-51. Hepatology: Child-Pugh, MELD-Na, Maddrey DF, FIB-4', () {
      final cp = CalculatorRegistry.evaluate('child_pugh', {
        'bilirubin': '2',
        'albumin': '2',
        'inr': '2',
        'ascites': '2',
        'encephalopathy': '1',
      });
      expect(cp.primaryValue, 9.0);
      expect(cp.classification, contains('Class B'));

      // MELD-Na with Bili 1, INR 1, Cr 1, Na 135 -> raw MELD = 6.43 -> 6 (<=11 so MELD-Na = 6)
      final meldLow = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '1',
        'inr': '1',
        'creatinine': '1',
        'sodium': '135',
        'dialysis': 'no',
      });
      expect(meldLow.primaryValue, 6.0);

      // MELD-Na high: Bili 6, INR 2.0, Cr 2.0, Na 128
      final meldHigh = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '6',
        'inr': '2.0',
        'creatinine': '2.0',
        'sodium': '128',
        'dialysis': 'no',
      });
      expect(meldHigh.isValid, isTrue);
      expect(meldHigh.primaryValue!, greaterThan(25));

      // Maddrey: 4.6*(22-13) + 6 = 41.4 + 6 = 47.4 (>=32 severe)
      final mdf = CalculatorRegistry.evaluate('maddrey_df', {
        'pt_patient': '22',
        'pt_control': '13',
        'bilirubin': '6',
      });
      expect(mdf.primaryValue, closeTo(47.4, 0.01));
      expect(mdf.classification, contains('DF ≥ 32'));

      // FIB-4: (50 * 40) / (200 * sqrt(25)) = 2000 / 1000 = 2.00
      final fib4 = CalculatorRegistry.evaluate('fib4', {
        'age': '50',
        'ast': '40',
        'alt': '25',
        'platelets': '200',
      });
      expect(fib4.primaryValue, closeTo(2.0, 0.001));
    });

    test('52-54. Pediatrics: Bedside Schwartz, Dose Arithmetic, Fluid Bolus', () {
      // 0.413 * 100 / 0.5 = 82.6
      final schwartz = CalculatorRegistry.evaluate('schwartz_egfr', {
        'height': '100',
        'scr': '0.5',
        'scr_unit': 'mg/dL',
      });
      expect(schwartz.primaryValue, closeTo(82.6, 0.01));

      // 15 kg, 40 mg/kg/day BD -> 600 mg/day, 300 mg/dose; susp 250 mg / 5 mL -> 6.00 mL/dose
      final dose = CalculatorRegistry.evaluate('pediatric_dose', {
        'weight': '15',
        'dose_basis': 'per_day',
        'dose_mg_per_kg': '40',
        'frequency': '2',
        'susp_mg': '250',
        'susp_ml': '5',
      });
      expect(dose.primaryValue, closeTo(300.0, 0.01));
      expect(dose.secondaryValues[1].value, '6.00');

      // 12 kg * 20 mL/kg = 240 mL bolus; 4-2-1 = 44 mL/hr
      final bolus = CalculatorRegistry.evaluate('pediatric_bolus', {
        'weight': '12',
        'bolus_rate': '20',
      });
      expect(bolus.primaryValue, closeTo(240.0, 0.01));
      expect(bolus.secondaryValues.first.value, '44.0');
    });
  });
}
