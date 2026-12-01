import 'package:flutter_test/flutter_test.dart';
import 'package:vaidya/features/calculators/domain/calculator_registry.dart';

void main() {
  group('AUDIT Category 2 – Emergency & Trauma (5 tools)', () {
    test('10(40). GCS: 5 normal, 3 boundary, 3 invalid, untestable NT support', () {
      for (final (e, v, m, exp, sev) in [
        (4, 5, 6, 15, '13–15'),
        (4, 4, 6, 14, '13–15'),
        (3, 4, 6, 13, '13–15'),
        (3, 3, 5, 11, '9–12'),
        (1, 2, 4, 7, '3–8'),
      ]) {
        final r = CalculatorRegistry.evaluate('gcs', {'eye': '$e', 'verbal': '$v', 'motor': '$m'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, exp.toDouble());
        expect(r.classification, contains(sev));
      }
      // Boundaries: 3, 8, 9, 12, 13, 15
      expect(CalculatorRegistry.evaluate('gcs', {'eye': '1', 'verbal': '1', 'motor': '1'}).primaryValue, 3);
      expect(CalculatorRegistry.evaluate('gcs', {'eye': '2', 'verbal': '2', 'motor': '4'}).classification, contains('3–8'));
      expect(CalculatorRegistry.evaluate('gcs', {'eye': '2', 'verbal': '3', 'motor': '4'}).classification, contains('9–12'));

      // Untestable component (intubated verbal) does NOT invent V1 or V5
      final intubated = CalculatorRegistry.evaluate('gcs', {'eye': '4', 'verbal': 'nt', 'motor': '6'});
      expect(intubated.isValid, isTrue);
      expect(intubated.formattedPrimary, 'E4 VNT M6');
      expect(intubated.warnings.join(' '), contains('Untestable Component'));

      // Invalid
      expect(CalculatorRegistry.evaluate('gcs', {'eye': '5', 'verbal': '5', 'motor': '6'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('gcs', {'eye': '4', 'verbal': '0', 'motor': '6'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('gcs', {'eye': '4', 'verbal': '5'}).isValid, isFalse);
    });

    test('11(41). Parkland Burn: 4 mL x weight x %TBSA, timing & overload flags', () {
      for (final (w, tbsa) in [(70.0, 30.0), (80.0, 45.0), (60.0, 25.0), (20.0, 20.0), (95.0, 60.0)]) {
        final exp24 = 4.0 * w * tbsa;
        final r = CalculatorRegistry.evaluate('parkland_burn', {'weight': '$w', 'tbsa': '$tbsa'});
        expect(r.isValid, isTrue);
        expect(r.primaryValue, closeTo(exp24, 1e-6));
        expect(r.secondaryValues[1].value, (exp24 / 2.0 / 16.0).round().toString());
      }
      // Pre-hospital elapsed 2h, 1000 mL given on 70 kg 40% (24h = 11200, 1st8h = 5600, rem 4600 over 6h)
      final timed = CalculatorRegistry.evaluate('parkland_burn', {
        'weight': '70',
        'tbsa': '40',
        'hours_since_burn': '2',
        'fluids_given': '1000',
      });
      expect(timed.secondaryValues.first.value, (4600 / 6).round().toString());

      // Excess fluid & <1h warning flags
      final overFluid = CalculatorRegistry.evaluate('parkland_burn', {
        'weight': '50',
        'tbsa': '10',
        'hours_since_burn': '7.5',
        'fluids_given': '2500',
      });
      expect(overFluid.unusualFlags.length, greaterThanOrEqualTo(2));

      // Invalid
      expect(CalculatorRegistry.evaluate('parkland_burn', {'weight': '70', 'tbsa': '105'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('parkland_burn', {'weight': '70', 'tbsa': '30', 'hours_since_burn': '25'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('parkland_burn', {'weight': '0', 'tbsa': '30'}).isValid, isFalse);
    });

    test('12(42). qSOFA, 13(43). CURB-65, 14(44). Wells DVT: scoring & caveats', () {
      final q0 = CalculatorRegistry.evaluate('qsofa', {'rr': 'no', 'mentation': 'no', 'sbp': 'no'});
      final q2 = CalculatorRegistry.evaluate('qsofa', {'rr': 'yes', 'mentation': 'no', 'sbp': 'yes'});
      final q3 = CalculatorRegistry.evaluate('qsofa', {'rr': 'yes', 'mentation': 'yes', 'sbp': 'yes'});
      expect(q0.primaryValue, 0);
      expect(q2.primaryValue, 2);
      expect(q3.primaryValue, 3);
      expect(q2.warnings.join(' '), contains('NOT a standalone diagnostic test'));
      expect(CalculatorRegistry.evaluate('qsofa', {'rr': 'yes'}).isValid, isFalse);

      final c1 = CalculatorRegistry.evaluate('curb65', {
        'confusion': 'yes',
        'urea': 'no',
        'rr': 'no',
        'bp': 'no',
        'age': 'no',
      });
      final c2 = CalculatorRegistry.evaluate('curb65', {
        'confusion': 'yes',
        'urea': 'yes',
        'rr': 'no',
        'bp': 'no',
        'age': 'no',
      });
      final c5 = CalculatorRegistry.evaluate('curb65', {
        'confusion': 'yes',
        'urea': 'yes',
        'rr': 'yes',
        'bp': 'yes',
        'age': 'yes',
      });
      expect(c1.primaryValue, 1);
      expect(c1.classification, contains('Low severity'));
      expect(c2.primaryValue, 2);
      expect(c2.classification, contains('Moderate'));
      expect(c5.primaryValue, 5);
      expect(c5.classification, contains('Severe CAP'));
      expect(CalculatorRegistry.evaluate('curb65', {'confusion': 'yes'}).isValid, isFalse);

      // Wells DVT: min -2, max +9, boundary 2
      final wMin = CalculatorRegistry.evaluate('wells_dvt', {
        'cancer': 'no',
        'paralysis': 'no',
        'bedridden': 'no',
        'tenderness': 'no',
        'swelling': 'no',
        'calf': 'no',
        'pitting': 'no',
        'collateral': 'no',
        'previous_dvt': 'no',
        'alternative_dx': 'yes',
      });
      final w2 = CalculatorRegistry.evaluate('wells_dvt', {
        'cancer': 'yes',
        'paralysis': 'yes',
        'bedridden': 'no',
        'tenderness': 'no',
        'swelling': 'no',
        'calf': 'no',
        'pitting': 'no',
        'collateral': 'no',
        'previous_dvt': 'no',
        'alternative_dx': 'no',
      });
      expect(wMin.primaryValue, -2);
      expect(wMin.classification, contains('DVT Unlikely'));
      expect(w2.primaryValue, 2);
      expect(w2.classification, contains('DVT Likely'));
      expect(CalculatorRegistry.evaluate('wells_dvt', {'cancer': 'yes'}).isValid, isFalse);
    });
  });

  group('AUDIT Category 3 – Critical Care & Pulmonology (3 tools)', () {
    test('15(45). PaO2/FiO2 Ratio: % vs decimal FiO2 & Berlin bands', () {
      for (final (pao2, fio2Pct, exp) in [
        (95.0, 21.0, 95.0 / 0.21),
        (150.0, 50.0, 300.0),
        (120.0, 80.0, 150.0),
        (80.0, 100.0, 80.0),
        (250.0, 60.0, 250.0 / 0.6),
      ]) {
        final pctRes = CalculatorRegistry.evaluate('pf_ratio', {'pao2': '$pao2', 'fio2': '$fio2Pct', 'fio2_unit': '%'});
        final decRes = CalculatorRegistry.evaluate('pf_ratio', {'pao2': '$pao2', 'fio2': '${fio2Pct / 100}', 'fio2_unit': 'decimal'});
        expect(pctRes.primaryValue, closeTo(exp, 1e-4));
        expect(decRes.primaryValue, closeTo(exp, 1e-4));
      }
      expect(CalculatorRegistry.evaluate('pf_ratio', {'pao2': '100', 'fio2': '15', 'fio2_unit': '%'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('pf_ratio', {'pao2': '100', 'fio2': '1.2', 'fio2_unit': 'decimal'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('pf_ratio', {'pao2': '-10', 'fio2': '21'}).isValid, isFalse);
    });

    test('16(46). A-a Gradient: Alveolar gas equation, altitude & negative warning', () {
      // Room air 21%, Patm 760, PaCO2 40, PaO2 95, age 40 -> PAO2 = 0.21*(713)-50 = 99.73 -> A-a = 4.73
      final normal = CalculatorRegistry.evaluate('aa_gradient', {
        'age': '40',
        'pao2': '95',
        'paco2': '40',
        'fio2': '21',
      });
      expect(normal.isValid, isTrue);
      expect(normal.primaryValue, closeTo(0.21 * (760 - 47) - (40 / 0.8) - 95, 1e-4));
      expect(normal.classification, contains('Within age-adjusted'));

      // Negative A-a flags impossible + elevatedRisk (not green normal)
      final negative = CalculatorRegistry.evaluate('aa_gradient', {
        'age': '30',
        'pao2': '140',
        'paco2': '40',
        'fio2': '21',
      });
      expect(negative.isValid, isTrue);
      expect(negative.primaryValue, lessThan(0));
      expect(negative.unusualFlags, isNotEmpty);
      expect(negative.classification, contains('Negative gradient'));
    });

    test('17(47). HEART Score: 0-10 scoring & STEMI caveat', () {
      final low = CalculatorRegistry.evaluate('heart_score', {
        'history': '0',
        'ecg': '0',
        'age': '0',
        'risk': '1',
        'troponin': '0',
      });
      final mod = CalculatorRegistry.evaluate('heart_score', {
        'history': '1',
        'ecg': '1',
        'age': '1',
        'risk': '1',
        'troponin': '1',
      });
      final high = CalculatorRegistry.evaluate('heart_score', {
        'history': '2',
        'ecg': '2',
        'age': '2',
        'risk': '2',
        'troponin': '2',
      });
      expect(low.primaryValue, 1);
      expect(low.classification, contains('Low'));
      expect(mod.primaryValue, 5);
      expect(mod.classification, contains('Moderate'));
      expect(high.primaryValue, 10);
      expect(high.warnings.join(' '), contains('STEMI'));
      expect(CalculatorRegistry.evaluate('heart_score', {'history': '3', 'ecg': '0', 'age': '0', 'risk': '0', 'troponin': '0'}).isValid, isFalse);
    });
  });

  group('AUDIT Category 6 – Electrolytes & ABG (7 tools)', () {
    test('26(13). Corrected Calcium: g/dL & g/L albumin conversions', () {
      for (final (ca, alb) in [(8.0, 2.5), (7.5, 2.0), (9.5, 4.0), (10.8, 3.0), (8.4, 4.5)]) {
        final exp = ca + 0.8 * (4.0 - alb);
        final gdl = CalculatorRegistry.evaluate('corrected_calcium', {'calcium': '$ca', 'albumin': '$alb'});
        final gl = CalculatorRegistry.evaluate('corrected_calcium', {
          'calcium': '$ca',
          'albumin': '${alb * 10}',
          'albumin_unit': 'g/L',
        });
        expect(gdl.primaryValue, closeTo(exp, 1e-6));
        expect(gl.primaryValue, closeTo(exp, 1e-6));
        expect(gdl.warnings.join(' '), contains('ionized calcium'));
      }
      expect(CalculatorRegistry.evaluate('corrected_calcium', {'calcium': '0', 'albumin': '4'}).isValid, isFalse);
      expect(CalculatorRegistry.evaluate('corrected_calcium', {'calcium': '8', 'albumin': '-2'}).isValid, isFalse);
    });

    test('27(14). Corrected Sodium: Katz 1.6, Hillier 2.4, mmol/L conversion & <=100 boundary', () {
      // At 600 mg/dL, 1.6 -> +8.0; 2.4 -> +12.0
      final r = CalculatorRegistry.evaluate('corrected_sodium', {
        'sodium': '125',
        'glucose': '600',
        'factor': '2.4',
      });
      expect(r.primaryValue, closeTo(137.0, 1e-6));
      expect(r.secondaryValues[0].value, '133.0');
      expect(r.secondaryValues[1].value, '137.0');

      // mmol/L equivalent: 30 mmol/L = 540 mg/dL
      final mmol = CalculatorRegistry.evaluate('corrected_sodium', {
        'sodium': '128',
        'glucose': '30',
        'glucose_unit': 'mmol/L',
        'factor': '1.6',
      });
      expect(mmol.primaryValue, closeTo(128 + 1.6 * 4.4, 1e-6));

      // Glucose <= 100 mg/dL: no correction
      final lowG = CalculatorRegistry.evaluate('corrected_sodium', {
        'sodium': '135',
        'glucose': '90',
        'factor': '2.4',
      });
      expect(lowG.primaryValue, closeTo(135.0, 1e-6));
      expect(lowG.warnings.join(' '), contains('NOT applied'));
    });

    test('28(15). Anion Gap: standard, Figge g/dL & g/L, negative check', () {
      final noAlb = CalculatorRegistry.evaluate('anion_gap', {'sodium': '140', 'chloride': '102', 'bicarbonate': '14'});
      expect(noAlb.primaryValue, closeTo(24.0, 1e-6));

      final withAlb = CalculatorRegistry.evaluate('anion_gap', {
        'sodium': '140',
        'chloride': '102',
        'bicarbonate': '20',
        'albumin': '20',
        'albumin_unit': 'g/L',
      });
      // Uncorrected AG = 18; Alb = 2.0 g/dL -> +5.0 -> 23.0
      expect(withAlb.primaryValue, closeTo(23.0, 1e-6));
      expect(withAlb.secondaryValues.first.value, '18.0');

      final neg = CalculatorRegistry.evaluate('anion_gap', {'sodium': '130', 'chloride': '110', 'bicarbonate': '24'});
      expect(neg.unusualFlags, isNotEmpty);
    });

    test('29(16). Serum Osmolality & Osmolar Gap: mg/dL vs mmol/L conversions', () {
      // Na 140, Glu 180 mg/dL (10 mmol/L), BUN 28 mg/dL (10 mmol/L) -> 280 + 10 + 10 = 300
      final conv = CalculatorRegistry.evaluate('serum_osmolality', {
        'sodium': '140',
        'glucose': '180',
        'bun_urea': '28',
        'measured_osm': '315',
      });
      final si = CalculatorRegistry.evaluate('serum_osmolality', {
        'sodium': '140',
        'glucose': '10',
        'glucose_unit': 'mmol/L',
        'bun_urea': '10',
        'bun_unit': 'Urea (mmol/L)',
        'measured_osm': '315',
      });
      expect(conv.primaryValue, closeTo(300.0, 1e-4));
      expect(si.primaryValue, closeTo(300.0, 1e-4));
      expect(conv.secondaryValues.first.value, '15.0');
      // Omit measured_osm -> no osmolar gap
      final noGap = CalculatorRegistry.evaluate('serum_osmolality', {
        'sodium': '140',
        'glucose': '90',
        'bun_urea': '14',
      });
      expect(noGap.secondaryValues, isEmpty);
    });

    test('30(17). FENa: boundaries <1%, 1-2%, >2% & warnings', () {
      // (10 * 2.0) / (140 * 50) * 100 = 0.2857%
      final pre = CalculatorRegistry.evaluate('fena', {
        'urine_na': '10',
        'serum_na': '140',
        'urine_cr': '50',
        'serum_cr': '2.0',
      });
      expect(pre.primaryValue, closeTo(20 / 70, 1e-4));
      expect(pre.classification, contains('< 1%'));
      expect(pre.warnings.join(' '), contains('Diuretics'));

      final atn = CalculatorRegistry.evaluate('fena', {
        'urine_na': '60',
        'serum_na': '135',
        'urine_cr': '30',
        'serum_cr': '3.0',
      });
      expect(atn.classification, contains('> 2%'));
    });

    test('31(35). Free Water Deficit & 32(36). Winter\'s Formula', () {
      // TBW = 70*0.6 = 42 L; Na 154 -> 140 => 42*(154/140 - 1) = 4.2 L
      final fwd = CalculatorRegistry.evaluate('free_water_deficit', {
        'weight': '70',
        'sodium': '154',
        'tbw_factor': '0.6',
        'target_na': '140',
      });
      expect(fwd.primaryValue, closeTo(4.2, 1e-4));
      expect(fwd.warnings.join(' '), contains('8–10 mmol/L'));
      // Na <= target invalid
      expect(CalculatorRegistry.evaluate('free_water_deficit', {'weight': '70', 'sodium': '138'}).isValid, isFalse);

      // Winter's: HCO3 = 12 -> 1.5*12 + 8 = 26 ± 2 (24-28)
      final win = CalculatorRegistry.evaluate('winters_formula', {'bicarbonate': '12', 'actual_pco2': '26'});
      expect(win.primaryValue, closeTo(26.0, 1e-6));
      expect(win.classification, contains('appropriate respiratory compensation'));
      expect(CalculatorRegistry.evaluate('winters_formula', {'bicarbonate': '12', 'actual_pco2': '19'}).classification, contains('alkalosis'));
      expect(CalculatorRegistry.evaluate('winters_formula', {'bicarbonate': '12', 'actual_pco2': '35'}).classification, contains('acidosis'));
    });
  });
}
