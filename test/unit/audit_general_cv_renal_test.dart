import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaidya/features/calculators/domain/calculator_registry.dart';

void main() {
  group('AUDIT Category 1 – General Health & OPD (9 tools)', () {
    test('1. BMI: 5 normal, 3 boundary, 3 invalid, 2 extreme, edge classifications', () {
      // 5 independent normal cases: BMI = w / (h/100)^2
      final normals = [
        (55.0, 170.0, 55.0 / (1.70 * 1.70), 'Normal'),
        (68.0, 168.0, 68.0 / (1.68 * 1.68), 'Normal'),
        (80.0, 172.0, 80.0 / (1.72 * 1.72), 'Overweight'),
        (95.0, 170.0, 95.0 / (1.70 * 1.70), 'Obesity Class I'),
        (48.0, 165.0, 48.0 / (1.65 * 1.65), 'Underweight'),
      ];
      for (final (w, h, expected, cls) in normals) {
        final r = CalculatorRegistry.evaluate('bmi', {'weight': '$w', 'height': '$h'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(expected, 1e-6));
        expect(r.classification, contains(cls));
      }

      // 3 boundaries: 18.5, 25.0, 30.0
      expect(
        CalculatorRegistry.evaluate('bmi', {'weight': '${18.5 * 1.7 * 1.7}', 'height': '170'})
            .classification,
        contains('Normal weight'),
      );
      expect(
        CalculatorRegistry.evaluate('bmi', {'weight': '${25.0 * 1.7 * 1.7}', 'height': '170'})
            .classification,
        contains('Overweight'),
      );
      expect(
        CalculatorRegistry.evaluate('bmi', {'weight': '${30.0 * 1.7 * 1.7}', 'height': '170'})
            .classification,
        contains('Obesity Class I'),
      );

      // Asian Indian distinct from WHO at BMI 24.0
      final asianDiff = CalculatorRegistry.evaluate('bmi', {
        'weight': '${24.0 * 1.7 * 1.7}',
        'height': '170',
      });
      expect(asianDiff.classification, contains('Normal weight (WHO'));
      expect(asianDiff.secondaryValues.first.value, contains('Overweight'));

      // 3 invalid
      expect(CalculatorRegistry.evaluate('bmi', {'weight': '', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmi', {'weight': '0', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmi', {'weight': '70', 'height': '-10'}).isValid, isFalse);

      // 2 extreme
      expect(
        CalculatorRegistry.evaluate('bmi', {'weight': '450', 'height': '170'}).unusualFlags,
        isNotEmpty,
      );
      expect(
        CalculatorRegistry.evaluate('bmi', {'weight': '1.5', 'height': '30'}).unusualFlags,
        isNotEmpty,
      );
    });

    test('2. BSA Mosteller: 5 normal, 3 boundary, 3 invalid, 2 extreme', () {
      for (final (w, h) in [(60.0, 165.0), (70.0, 175.0), (85.0, 180.0), (45.0, 155.0), (100.0, 185.0)]) {
        final expected = math.sqrt((h * w) / 3600.0);
        final r = CalculatorRegistry.evaluate('bsa', {'weight': '$w', 'height': '$h'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(expected, 1e-6));
        expect(r.primaryUnit, 'm²');
      }
      // Boundaries (1 m² at 3600 / 60 = 60,60; neonatal; tall)
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '60', 'height': '60'}).primaryValue, closeTo(1.0, 1e-6));
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '3.0', 'height': '50'}).primaryValue, closeTo(math.sqrt(150 / 3600), 1e-6));
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '180', 'height': '200'}).primaryValue, closeTo(math.sqrt(10), 1e-6));
      // Invalid
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '-5', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '70', 'height': '0'}).isValid, isFalse);
      // Extreme
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '420', 'height': '170'}).unusualFlags, isNotEmpty);
      expect(CalculatorRegistry.evaluate('bsa', {'weight': '70', 'height': '280'}).unusualFlags, isNotEmpty);
    });

    test('3. IBW Devine: male/female, <5ft extrapolation, domain & invalid', () {
      final cases = [
        ('male', 152.4, 50.0),
        ('female', 152.4, 45.5),
        ('male', 177.8, 73.0),
        ('female', 165.1, 45.5 + 2.3 * 5.0),
        ('male', 182.88, 50.0 + 2.3 * 12.0),
      ];
      for (final (sex, h, exp) in cases) {
        final r = CalculatorRegistry.evaluate('ibw', {'sex': sex, 'height': '$h'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(exp, 0.05));
      }
      // Below 5ft triggers extrapolated warning
      final shortFemale = CalculatorRegistry.evaluate('ibw', {'sex': 'female', 'height': '145'});
      expect(shortFemale.isValid, isTrue);
      expect(shortFemale.warnings, isNotEmpty);
      // Domain error where Devine yields <= 0
      expect(CalculatorRegistry.evaluate('ibw', {'sex': 'male', 'height': '80'}).isValid, isFalse);
      // Invalid sex / zero / missing
      expect(CalculatorRegistry.evaluate('ibw', {'sex': 'other', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('ibw', {'sex': 'male', 'height': '0'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('ibw', {'sex': 'male', 'height': ''}).isValid, isFalse);
      // Extreme
      expect(CalculatorRegistry.evaluate('ibw', {'sex': 'male', 'height': '255'}).unusualFlags, isNotEmpty);
    });

    test('4. Adjusted Body Weight: 0.4 factor, below/equal/above IBW', () {
      for (final (actual, ibw) in [(90.0, 65.0), (110.0, 70.0), (85.0, 60.0), (130.0, 75.0), (75.0, 62.0)]) {
        final expected = ibw + 0.4 * (actual - ibw);
        final r = CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '$actual', 'ibw': '$ibw'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(expected, 1e-6));
        expect(r.warnings.join(' '), contains('not universally appropriate'));
      }
      // Actual < IBW warning + equality boundary
      final equalBw = CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '65', 'ibw': '65'});
      expect(equalBw.primaryValue, closeTo(65.0, 1e-6));
      final underBw = CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '50', 'ibw': '65'});
      expect(underBw.isValid, isTrue);
      expect(underBw.unusualFlags, isNotEmpty);
      // Invalid & extreme
      expect(CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '0', 'ibw': '65'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '90', 'ibw': '-10'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '90'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('adjusted_bw', {'actual_bw': '450', 'ibw': '70'}).unusualFlags, isNotEmpty);
    });

    test('5. BMR Mifflin-St Jeor & 6. TDEE: all equations & activity multipliers', () {
      for (final (sex, a, w, h, c) in [
        ('male', 30.0, 70.0, 175.0, 5.0),
        ('female', 28.0, 58.0, 162.0, -161.0),
        ('male', 55.0, 82.0, 170.0, 5.0),
        ('female', 45.0, 65.0, 160.0, -161.0),
        ('male', 22.0, 75.0, 180.0, 5.0),
      ]) {
        final expBmr = 10 * w + 6.25 * h - 5 * a + c;
        final bmrRes = CalculatorRegistry.evaluate('bmr', {'sex': sex, 'age': '$a', 'weight': '$w', 'height': '$h'});
        expect(bmrRes.isValid, isTrue);
        expect(bmrRes.primaryValue, closeTo(expBmr, 1e-6));

        final tdeeRes = CalculatorRegistry.evaluate('daily_calories', {
          'input_mode': 'anthropometric',
          'sex': sex,
          'age': '$a',
          'weight': '$w',
          'height': '$h',
          'activity_level': 'moderately_active',
        });
        expect(tdeeRes.isValid, isTrue);
        expect(tdeeRes.primaryValue, closeTo(expBmr * 1.55, 1e-6));
      }

      // Direct BMR mode all 5 activity factors
      for (final (key, factor) in [
        ('sedentary', 1.2),
        ('lightly_active', 1.375),
        ('moderately_active', 1.55),
        ('very_active', 1.725),
        ('extra_active', 1.9),
      ]) {
        final r = CalculatorRegistry.evaluate('daily_calories', {
          'input_mode': 'direct_bmr',
          'bmr': '1500',
          'activity_level': key,
        });
        expect(r.primaryValue, closeTo(1500.0 * factor, 1e-6));
      }

      // Invalid & extreme
      expect(CalculatorRegistry.evaluate('bmr', {'sex': 'female', 'age': '100', 'weight': '10', 'height': '50'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmr', {'sex': 'male', 'age': '0', 'weight': '70', 'height': '170'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('daily_calories', {'input_mode': 'direct_bmr', 'bmr': '1500', 'activity_level': 'bad'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('bmr', {'sex': 'male', 'age': '12', 'weight': '40', 'height': '145'}).unusualFlags, isNotEmpty);
      expect(CalculatorRegistry.evaluate('daily_calories', {'input_mode': 'direct_bmr', 'bmr': '6000', 'activity_level': 'sedentary'}).unusualFlags, isNotEmpty);
    });

    test('7. Daily Fluid Requirement: Adult 25/30/custom & Pediatric Holliday-Segar / 4-2-1', () {
      // Adult 25 & 30 & custom
      expect(
        CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'adult', 'weight': '70', 'adult_method': '25'})
            .primaryValue,
        closeTo(1750, 1e-6),
      );
      expect(
        CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'adult', 'weight': '70', 'adult_method': '30'})
            .primaryValue,
        closeTo(2100, 1e-6),
      );
      expect(
        CalculatorRegistry.evaluate('daily_fluid', {
          'age_group': 'adult',
          'weight': '60',
          'adult_method': 'custom',
          'custom_ml_per_kg': '35',
        }).primaryValue,
        closeTo(2100, 1e-6),
      );
      // Pediatric boundary weights 5, 10, 15, 20, 35 kg
      final pedCases = [
        (5.0, 500.0, '20.0'),
        (10.0, 1000.0, '40.0'),
        (15.0, 1250.0, '50.0'),
        (20.0, 1500.0, '60.0'),
        (35.0, 1800.0, '75.0'),
      ];
      for (final (w, daily, hrStr) in pedCases) {
        final r = CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'pediatric', 'weight': '$w'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(daily, 1e-6));
        expect(r.secondaryValues.first.value, hrStr);
        expect(r.warnings.join(' '), contains('Do NOT use maintenance'));
      }
      // Invalid & extreme
      expect(CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'bad', 'weight': '50'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'adult', 'weight': '-5', 'adult_method': '30'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'adult', 'weight': '70', 'adult_method': 'custom'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'pediatric', 'weight': '135'}).unusualFlags, isNotEmpty);
    });

    test('8(30). Waist-to-Hip & WHtR: cm & inches conversions, sex thresholds', () {
      for (final (sex, w, h, ht, exp) in [
        ('male', 88.0, 100.0, 175.0, 0.88),
        ('male', 96.0, 100.0, 170.0, 0.96),
        ('female', 80.0, 100.0, 160.0, 0.80),
        ('female', 90.0, 100.0, 165.0, 0.90),
        ('male', 90.0, 100.0, 180.0, 0.90), // exact cutoff <= 0.90
      ]) {
        final r = CalculatorRegistry.evaluate('whr', {
          'sex': sex,
          'waist': '$w',
          'hip': '$h',
          'height': '$ht',
        });
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(exp, 1e-4));
      }
      // Unit conversion: inches (36 in waist, 40 in hip -> 0.90, optional height 175 cm)
      final inchRes = CalculatorRegistry.evaluate('whr', {
        'sex': 'female',
        'waist': '36',
        'hip': '40',
        'circ_unit': 'in',
        'height': '175',
      });
      expect(inchRes.isValid, isTrue);
      expect(inchRes.primaryValue, closeTo(0.90, 1e-4));
      expect(
        inchRes.secondaryValues.first.value,
        ((36 * 2.54) / 175.0).toStringAsFixed(2),
      );
      // Invalid & extreme
      expect(CalculatorRegistry.evaluate('whr', {'sex': 'male', 'waist': '0', 'hip': '95'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('whr', {'sex': 'male', 'waist': '90', 'hip': '-5'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('whr', {'waist': '90', 'hip': '95'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('whr', {'sex': 'male', 'waist': '240', 'hip': '260'}).unusualFlags, isNotEmpty);
    });

    test('9(31). Mid-Parental Target Height: boy (+13) & girl (-13) Tanner/IAP', () {
      final cases = [
        ('male', 175.0, 160.0, 174.0, 8.5),
        ('female', 175.0, 160.0, 161.0, 6.5),
        ('male', 180.0, 165.0, 179.0, 8.5),
        ('female', 168.0, 154.0, 154.5, 6.5),
        ('male', 165.0, 155.0, 166.5, 8.5),
      ];
      for (final (sex, f, m, exp, span) in cases) {
        final r = CalculatorRegistry.evaluate('mid_parental_height', {
          'child_sex': sex,
          'father_height': '$f',
          'mother_height': '$m',
        });
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(exp, 0.01));
        expect(r.classification, contains('±${span.toStringAsFixed(1)} cm'));
      }
      expect(CalculatorRegistry.evaluate('mid_parental_height', {'father_height': '170', 'mother_height': '160'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('mid_parental_height', {'child_sex': 'male', 'father_height': '0', 'mother_height': '160'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('mid_parental_height', {'child_sex': 'female', 'father_height': '170', 'mother_height': '-10'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('mid_parental_height', {'child_sex': 'male', 'father_height': '240', 'mother_height': '160'}).unusualFlags, isNotEmpty);
    });
  });

  group('AUDIT Category 4 – Cardiovascular (6 tools)', () {
    test('18(8). MAP & 19(9). Pulse Pressure: independent accuracy & validation', () {
      for (final (sbp, dbp) in [(120.0, 80.0), (140.0, 90.0), (90.0, 50.0), (160.0, 100.0), (105.0, 65.0)]) {
        final mapRes = CalculatorRegistry.evaluate('map', {'sbp': '$sbp', 'dbp': '$dbp'});
        final ppRes = CalculatorRegistry.evaluate('pulse_pressure', {'sbp': '$sbp', 'dbp': '$dbp'});
        expect(mapRes.primaryValue, closeTo(dbp + (sbp - dbp) / 3.0, 1e-6));
        expect(ppRes.primaryValue, closeTo(sbp - dbp, 1e-6));
      }
      // Boundary MAP 65 & 100
      expect(CalculatorRegistry.evaluate('map', {'sbp': '85', 'dbp': '55'}).primaryValue, closeTo(65.0, 1e-6));
      expect(CalculatorRegistry.evaluate('map', {'sbp': '140', 'dbp': '80'}).primaryValue, closeTo(100.0, 1e-6));
      // Invalid sbp <= dbp, zero, missing
      expect(CalculatorRegistry.evaluate('map', {'sbp': '80', 'dbp': '80'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('map', {'sbp': '70', 'dbp': '80'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('pulse_pressure', {'sbp': '70', 'dbp': '80'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('pulse_pressure', {'sbp': '0', 'dbp': '60'}).isValid, isFalse);
      // Extreme
      expect(CalculatorRegistry.evaluate('map', {'sbp': '310', 'dbp': '160'}).unusualFlags, isNotEmpty);
    });

    test('20(10). QTc Bazett & Fridericia: tachycardia, bradycardia, thresholds', () {
      for (final (qt, hr) in [(400.0, 60.0), (360.0, 100.0), (380.0, 75.0), (440.0, 50.0), (340.0, 130.0)]) {
        final rr = 60.0 / hr;
        final expB = qt / math.sqrt(rr);
        final expF = qt / math.pow(rr, 1 / 3);
        final rB = CalculatorRegistry.evaluate('qtc', {'qt': '$qt', 'hr': '$hr', 'formula': 'bazett'});
        final rF = CalculatorRegistry.evaluate('qtc', {'qt': '$qt', 'hr': '$hr', 'formula': 'fridericia'});
        expect(rB.primaryValue, closeTo(expB, 1e-4));
        expect(rF.primaryValue, closeTo(expF, 1e-4));
      }
      // Rate warning outside 60-100 bpm
      expect(
        CalculatorRegistry.evaluate('qtc', {'qt': '350', 'hr': '120', 'formula': 'bazett'}).warnings.join(' '),
        contains('prone to rate-related distortion'),
      );
      expect(CalculatorRegistry.evaluate('qtc', {'qt': '0', 'hr': '70'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('qtc', {'qt': '400', 'hr': '-60'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('qtc', {'qt': '850', 'hr': '70'}).unusualFlags, isNotEmpty);
    });

    test('21(32). CHA2DS2-VASc & 22(33). HAS-BLED: scoring & sex logic', () {
      // Male 0 vs Female 1 both low baseline
      final m0 = CalculatorRegistry.evaluate('cha2ds2_vasc', {
        'age_band': '<65',
        'sex': 'male',
        'chf': 'no',
        'htn': 'no',
        'diabetes': 'no',
        'stroke': 'no',
        'vascular': 'no',
      });
      final f1 = CalculatorRegistry.evaluate('cha2ds2_vasc', {
        'age_band': '<65',
        'sex': 'female',
        'chf': 'no',
        'htn': 'no',
        'diabetes': 'no',
        'stroke': 'no',
        'vascular': 'no',
      });
      expect(m0.primaryValue, 0);
      expect(m0.classification, contains('Low'));
      expect(f1.primaryValue, 1);
      expect(f1.classification, contains('Low'));

      // Max 9 pts
      final maxCha = CalculatorRegistry.evaluate('cha2ds2_vasc', {
        'age_band': '>=75',
        'sex': 'female',
        'chf': 'yes',
        'htn': 'yes',
        'diabetes': 'yes',
        'stroke': 'yes',
        'vascular': 'yes',
      });
      expect(maxCha.primaryValue, 9);

      // HAS-BLED 0, 2, 3, 9
      final hb0 = CalculatorRegistry.evaluate('has_bled', {
        'htn': 'no',
        'renal': 'no',
        'liver': 'no',
        'stroke': 'no',
        'bleeding': 'no',
        'labile_inr': 'no',
        'elderly': 'no',
        'drugs': 'no',
        'alcohol': 'no',
      });
      final hb3 = CalculatorRegistry.evaluate('has_bled', {
        'htn': 'yes',
        'renal': 'yes',
        'liver': 'no',
        'stroke': 'no',
        'bleeding': 'yes',
        'labile_inr': 'no',
        'elderly': 'no',
        'drugs': 'no',
        'alcohol': 'no',
      });
      expect(hb0.primaryValue, 0);
      expect(hb3.primaryValue, 3);
      expect(hb3.classification, contains('High bleeding risk'));
      expect(hb3.warnings.join(' '), contains('NOT by itself a reason to withhold'));
      expect(CalculatorRegistry.evaluate('cha2ds2_vasc', {'age_band': '<65'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('has_bled', {'htn': 'yes'}).isValid, isFalse);
    });

    test('23(34). LDL Friedewald: mg/dL & mmol/L conversions & high TG block', () {
      for (final (tc, hdl, tg) in [(200.0, 50.0, 150.0), (240.0, 45.0, 175.0), (180.0, 60.0, 100.0), (260.0, 40.0, 250.0), (150.0, 55.0, 75.0)]) {
        final exp = tc - hdl - tg / 5.0;
        final r = CalculatorRegistry.evaluate('ldl_friedewald', {'tc': '$tc', 'hdl': '$hdl', 'tg': '$tg'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(exp, 1e-6));
      }
      // mmol/L formula: TC - HDL - TG / 2.2
      final mmolRes = CalculatorRegistry.evaluate('ldl_friedewald', {
        'tc': '5.2',
        'hdl': '1.3',
        'tg': '2.2',
        'lipid_unit': 'mmol/L',
      });
      expect(mmolRes.isValid, isTrue);
      expect(mmolRes.primaryValue, closeTo(5.2 - 1.3 - 1.0, 1e-6));
      expect(mmolRes.primaryUnit, 'mmol/L');

      // High TG cutoff invalidation in both units
      expect(CalculatorRegistry.evaluate('ldl_friedewald', {'tc': '250', 'hdl': '40', 'tg': '400'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('ldl_friedewald', {'tc': '6.0', 'hdl': '1.0', 'tg': '4.5', 'lipid_unit': 'mmol/L'}).isValid, isFalse);
      // Negative LDL invalid
      expect(CalculatorRegistry.evaluate('ldl_friedewald', {'tc': '100', 'hdl': '60', 'tg': '250'}).isValid, isFalse);
    });
  });

  group('AUDIT Category 5 – Renal & Nephrology (2 tools)', () {
    test('24(11). Cockcroft-Gault: mg/dL & umol/L, male/female, age/weight bounds', () {
      for (final (age, sex, scr, w) in [
        (45.0, 'male', 1.0, 75.0),
        (65.0, 'female', 1.2, 60.0),
        (30.0, 'male', 0.9, 80.0),
        (78.0, 'female', 1.8, 55.0),
        (52.0, 'male', 1.5, 90.0),
      ]) {
        final mult = sex == 'female' ? 0.85 : 1.0;
        final exp = ((140.0 - age) * w) / (72.0 * scr) * mult;
        final r = CalculatorRegistry.evaluate('crcl', {
          'age': '$age',
          'sex': sex,
          'scr': '$scr',
          'weight': '$w',
        });
        expect(r.primaryValue, closeTo(exp, 1e-4));
        expect(r.primaryUnit, 'mL/min');
      }
      // umol/L conversion
      final umol = CalculatorRegistry.evaluate('crcl', {
        'age': '50',
        'sex': 'male',
        'scr': '88.4',
        'scr_unit': 'µmol/L',
        'weight': '72',
      });
      expect(umol.primaryValue, closeTo(90.0, 0.05));
      expect(CalculatorRegistry.evaluate('crcl', {'age': '145', 'sex': 'male', 'scr': '1', 'weight': '70'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('crcl', {'age': '50', 'sex': 'male', 'scr': '0', 'weight': '70'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('crcl', {'age': '12', 'sex': 'male', 'scr': '0.6', 'weight': '40'}).unusualFlags, isNotEmpty);
    });

    test('25(12). CKD-EPI 2021 (Race-Free): exact exponents & KDIGO boundaries', () {
      double ref2021(double age, String sex, double scr) {
        final k = sex == 'female' ? 0.7 : 0.9;
        final alpha = sex == 'female' ? -0.241 : -0.302;
        final f = sex == 'female' ? 1.012 : 1.0;
        final r = scr / k;
        return 142.0 *
            math.pow(math.min(r, 1.0), alpha) *
            math.pow(math.max(r, 1.0), -1.200) *
            math.pow(0.9938, age) *
            f;
      }

      for (final (age, sex, scr) in [
        (35.0, 'male', 0.8),
        (55.0, 'female', 0.65),
        (68.0, 'male', 1.4),
        (72.0, 'female', 2.1),
        (40.0, 'female', 0.7),
      ]) {
        final r = CalculatorRegistry.evaluate('egfr', {'age': '$age', 'sex': sex, 'scr': '$scr'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(ref2021(age, sex, scr), 1e-4));
        expect(r.primaryUnit, 'mL/min/1.73m²');
      }
      // Adult-only age gate (<18 invalid)
      expect(CalculatorRegistry.evaluate('egfr', {'age': '17', 'sex': 'male', 'scr': '0.8'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('egfr', {'age': '50', 'sex': 'male', 'scr': '0'}).isValid, isFalse);
      // umol/L equivalence
      final mg = CalculatorRegistry.evaluate('egfr', {'age': '50', 'sex': 'male', 'scr': '1.0'});
      final um = CalculatorRegistry.evaluate('egfr', {'age': '50', 'sex': 'male', 'scr': '88.4', 'scr_unit': 'µmol/L'});
      expect(um.primaryValue, closeTo(mg.primaryValue!, 1e-4));
    });
  });
}
