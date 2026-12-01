import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaidya/features/calculators/domain/calculator_registry.dart';
import 'package:vaidya/features/calculators/domain/input_validation.dart';

void main() {
  group('AUDIT Category 7 – Hepatology & GI (4 tools)', () {
    test('33(48). Child-Pugh, 34(49). MELD-Na, 35(50). Maddrey, 36(51). FIB-4', () {
      // Child-Pugh A=6, B=8, C=15
      expect(
        CalculatorRegistry.evaluate('child_pugh', {
          'bilirubin': '1',
          'albumin': '2',
          'inr': '1',
          'ascites': '1',
          'encephalopathy': '1',
        }).classification,
        contains('Class A'),
      );
      expect(
        CalculatorRegistry.evaluate('child_pugh', {
          'bilirubin': '2',
          'albumin': '2',
          'inr': '2',
          'ascites': '1',
          'encephalopathy': '1',
        }).classification,
        contains('Class B'),
      );
      expect(
        CalculatorRegistry.evaluate('child_pugh', {
          'bilirubin': '3',
          'albumin': '3',
          'inr': '3',
          'ascites': '3',
          'encephalopathy': '3',
        }).classification,
        contains('Class C'),
      );

      // MELD-Na: sub-1.0 floors + dialysis Cr=4 cap + SI conversions
      final meldLow = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '0.5',
        'inr': '0.8',
        'creatinine': '0.6',
        'sodium': '138',
      });
      expect(meldLow.primaryValue, 6); // MELD<=11 -> equals MELD (6)

      final meldDialysis = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '6.0',
        'inr': '2.0',
        'creatinine': '1.2',
        'sodium': '120', // clamped to 125
        'dialysis': 'yes',
      });
      final expMeld = (3.78 * math.log(6.0) + 11.2 * math.log(2.0) + 9.57 * math.log(4.0) + 6.43).round();
      final expMeldNa = (expMeld + 1.32 * (137 - 125) - 0.033 * expMeld * (137 - 125)).round().clamp(6, 40);
      expect(meldDialysis.primaryValue, expMeldNa);

      // SI MELD equivalence (51.3 umol/L bili == 3.0 mg/dL, 176.8 umol/L Cr == 2.0 mg/dL)
      final meldConv = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '3.0',
        'inr': '1.8',
        'creatinine': '2.0',
        'sodium': '130',
      });
      final meldSi = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '${3.0 * 17.1}',
        'bili_unit': 'µmol/L',
        'inr': '1.8',
        'creatinine': '${2.0 * 88.4}',
        'cr_unit': 'µmol/L',
        'sodium': '130',
      });
      expect(meldSi.primaryValue, meldConv.primaryValue);

      // Maddrey DF: 4.6 * (22 - 12) + 6 = 52.0 (>=32 severe)
      final df = CalculatorRegistry.evaluate('maddrey_df', {
        'pt_patient': '22',
        'pt_control': '12',
        'bilirubin': '6',
      });
      expect(df.primaryValue, closeTo(52.0, 1e-6));
      expect(df.classification, contains('≥ 32'));

      // FIB-4: (50 * 80) / (100 * sqrt(64)) = 4000 / 800 = 5.0
      final fib4 = CalculatorRegistry.evaluate('fib4', {
        'age': '50',
        'ast': '80',
        'alt': '64',
        'platelets': '100',
      });
      expect(fib4.primaryValue, closeTo(5.0, 1e-6));
      expect(fib4.classification, contains('> 2.67'));
    });
  });

  group('AUDIT Category 8 – Hematology (2 tools)', () {
    test('37(18). ANC & 38(19). Corrected Reticulocyte / RPI', () {
      // 4.2 x10^3/uL * (40% + 5%) = 1890 cells/uL
      final anc = CalculatorRegistry.evaluate('anc', {
        'wbc': '4.2',
        'neutrophils': '40',
        'bands': '5',
      });
      expect(anc.primaryValue, closeTo(1890, 1e-4));
      // Boundary 500 -> Moderate, 499 -> Severe
      expect(CalculatorRegistry.evaluate('anc', {'wbc': '1.0', 'neutrophils': '50'}).classification, contains('Moderate'));
      expect(CalculatorRegistry.evaluate('anc', {'wbc': '1.0', 'neutrophils': '49'}).classification, contains('Severe'));
      expect(CalculatorRegistry.evaluate('anc', {'wbc': '5.0', 'neutrophils': '80', 'bands': '25'}).isValid, isFalse);

      // Retic 4.0%, Hct 22.5%, ref 45%, auto factor Hct 20-29 -> 2.0 => Corr=2.0%, RPI=1.0
      final rpi = CalculatorRegistry.evaluate('reticulocyte', {
        'retic_pct': '4.0',
        'patient_hct': '22.5',
        'ref_hct': '45',
        'maturation_mode': 'auto',
      });
      expect(rpi.primaryValue, closeTo(2.0, 1e-4));
      expect(rpi.secondaryValues.first.value, '1.00');
      expect(CalculatorRegistry.evaluate('reticulocyte', {'retic_pct': '4', 'patient_hct': '90', 'ref_hct': '45'}).isValid, isFalse);
    });
  });

  group('AUDIT Category 9 – Pediatrics & NICU (3 tools)', () {
    test('39(52). Schwartz eGFR, 40(53). Pediatric Dose, 41(54). Bolus & 4-2-1', () {
      // Schwartz: 0.413 * 100 / 0.5 = 82.6
      final schwartz = CalculatorRegistry.evaluate('schwartz_egfr', {'height': '100', 'scr': '0.5'});
      expect(schwartz.primaryValue, closeTo(82.6, 1e-4));
      final schwartzUmol = CalculatorRegistry.evaluate('schwartz_egfr', {
        'height': '100',
        'scr': '${0.5 * 88.4}',
        'scr_unit': 'µmol/L',
      });
      expect(schwartzUmol.primaryValue, closeTo(82.6, 0.05));

      // Pediatric Dose: 15 kg, 40 mg/kg/day / 2 = 300 mg/dose; 250mg/5mL -> 6.0 mL
      final dose = CalculatorRegistry.evaluate('pediatric_dose', {
        'weight': '15',
        'dose_basis': 'per_day',
        'dose_mg_per_kg': '40',
        'frequency': '2',
        'susp_mg': '250',
        'susp_ml': '5',
      });
      expect(dose.primaryValue, closeTo(300, 1e-6));
      expect(dose.secondaryValues[1].value, '6.00');
      expect(dose.warnings.join(' '), contains('Arithmetic Support Only'));
      // Invalid frequency rejected rather than silent fallback
      expect(
        CalculatorRegistry.evaluate('pediatric_dose', {
          'weight': '15',
          'dose_basis': 'per_day',
          'dose_mg_per_kg': '40',
          'frequency': '0',
        }).isValid,
        isFalse,
      );
      // Partial syrup strength rejected
      expect(
        CalculatorRegistry.evaluate('pediatric_dose', {
          'weight': '15',
          'dose_basis': 'per_day',
          'dose_mg_per_kg': '40',
          'frequency': '2',
          'susp_mg': '250',
        }).isValid,
        isFalse,
      );

      // Pediatric Bolus: 15 kg × 20 = 300 mL, 4-2-1 = 50.0 mL/hr
      final bolus = CalculatorRegistry.evaluate('pediatric_bolus', {'weight': '15', 'bolus_rate': '20'});
      expect(bolus.primaryValue, closeTo(300, 1e-6));
      expect(bolus.secondaryValues.first.value, '50.0');
    });
  });

  group('AUDIT Category 10 – Medication & Infusion (3 tools)', () {
    test('42(20). IV Drip, 43(37). Vasopressor Infusion, 44(38). Corrected Phenytoin', () {
      // 1000 mL over 8h, 15 drops/mL -> 125 mL/hr, 31.25 drops/min
      final drip = CalculatorRegistry.evaluate('iv_drip_rate', {
        'volume_ml': '1000',
        'hours': '8',
        'minutes': '0',
        'drop_factor_mode': '15',
      });
      expect(drip.primaryValue, closeTo(31.25, 1e-4));
      expect(drip.secondaryValues[0].value, '125.0');

      // Vasopressor: 4 mg in 50 mL = 80 mcg/mL; 70 kg @ 0.1 mcg/kg/min = 420 mcg/hr -> 5.25 mL/hr
      final vaso = CalculatorRegistry.evaluate('infusion_rate_mcg', {
        'drug_mg': '4',
        'diluent_ml': '50',
        'weight': '70',
        'dose_mcg_kg_min': '0.1',
      });
      expect(vaso.primaryValue, closeTo(5.25, 1e-4));
      expect(CalculatorRegistry.evaluate('infusion_rate_mcg', {'drug_mg': '0', 'diluent_ml': '50', 'weight': '70', 'dose_mcg_kg_min': '0.1'}).isValid, isFalse);

      // Corrected Phenytoin: PHT 8, Alb 2.0 g/dL (20 g/L), normal (0.2) -> 8 / (0.4 + 0.1) = 16.0
      final pht = CalculatorRegistry.evaluate('corrected_phenytoin', {
        'phenytoin': '8',
        'albumin': '20',
        'albumin_unit': 'g/L',
        'renal_status': 'normal',
      });
      final phtEsrd = CalculatorRegistry.evaluate('corrected_phenytoin', {
        'phenytoin': '6',
        'albumin': '2.0',
        'renal_status': 'esrd',
      });
      expect(pht.primaryValue, closeTo(16.0, 1e-4));
      expect(phtEsrd.primaryValue, closeTo(20.0, 1e-4));
    });
  });

  group('AUDIT Category 11 – OB-GYN (10 tools)', () {
    test('45(21)-54(39): LMP, USG, Bishop, Hadlock IV, Apgar, hCG, OSI, RMI, GWG, UPCR', () {
      // LMP + 280d (+ cycle offset); verify leap year boundary (2024-01-01 + 280d = 2024-10-07)
      final lmp = CalculatorRegistry.evaluate('edd_lmp', {
        'lmp_date': '2024-01-01',
        'reference_date': '2024-03-11',
        'cycle_length': '28',
      });
      expect(lmp.formattedPrimary, '07 Oct 2024');
      expect(lmp.primaryValue, 70);

      // USG EDD: scan 2026-01-01 at 12w 0d (84d) -> +196d = 16 Jul 2026
      final usg = CalculatorRegistry.evaluate('edd_usg', {
        'scan_date': '2026-01-01',
        'scan_weeks': '12',
        'scan_days': '0',
        'reference_date': '2026-03-01',
      });
      expect(usg.formattedPrimary, '16 Jul 2026');

      // Bishop: 2+2+2+1+1 = 8 (Favorable)
      final bishop = CalculatorRegistry.evaluate('bishop_score', {
        'dilation': '2',
        'effacement': '2',
        'station': '2',
        'consistency': '1',
        'position': '1',
      });
      expect(bishop.primaryValue, 8);
      expect(bishop.classification, contains('Favorable'));

      // Hadlock IV: cm vs mm identical EFW
      final efwCm = CalculatorRegistry.evaluate('efw_hadlock', {
        'bio_unit': 'cm',
        'bpd': '8.5',
        'hc': '31.0',
        'ac': '30.5',
        'fl': '6.7',
      });
      final efwMm = CalculatorRegistry.evaluate('efw_hadlock', {
        'bio_unit': 'mm',
        'bpd': '85',
        'hc': '310',
        'ac': '305',
        'fl': '67',
      });
      expect(efwMm.primaryValue, closeTo(efwCm.primaryValue!, 1e-4));

      // Apgar 9 -> Reassuring; 3 -> Low
      expect(
        CalculatorRegistry.evaluate('apgar_score', {
          'appearance': '1',
          'pulse': '2',
          'grimace': '2',
          'activity': '2',
          'respiration': '2',
        }).primaryValue,
        9,
      );

      // hCG doubling: 1000 -> 2000 in 48h => Doubling 48.0 hr, +100%
      final hcg = CalculatorRegistry.evaluate('hcg_doubling_time', {'hcg1': '1000', 'hcg2': '2000', 'hours': '48'});
      expect(hcg.primaryValue, closeTo(48.0, 1e-4));
      final hcgFall = CalculatorRegistry.evaluate('hcg_doubling_time', {'hcg1': '2000', 'hcg2': '1000', 'hours': '48'});
      expect(hcgFall.primaryValue, closeTo(-50.0, 1e-4));
      final hcgPlat = CalculatorRegistry.evaluate('hcg_doubling_time', {'hcg1': '1500', 'hcg2': '1500', 'hours': '48'});
      expect(hcgPlat.primaryValue, 0);

      // OSI: 110 / 100 = 1.10 >= 1.0 elevated
      expect(CalculatorRegistry.evaluate('obstetric_shock_index', {'hr': '110', 'sbp': '100'}).primaryValue, closeTo(1.10, 1e-6));

      // RMI 1: 3 * 3 * 40 = 360 (>=200 high)
      expect(CalculatorRegistry.evaluate('rmi_ovarian', {'usg_features': '3', 'menopause': 'post', 'ca125': '40'}).primaryValue, 360);

      // GWG IOM
      final gwg = CalculatorRegistry.evaluate('pregnancy_weight_gain', {
        'gestation_type': 'singleton',
        'pre_weight': '60',
        'height': '160',
        'current_weight': '67',
        'ga_weeks': '26',
      });
      expect(gwg.primaryValue, closeTo(7.0, 1e-6));
      expect(gwg.secondaryValues.first.value, '23.4');

      // UPCR: 45 / 90 = 0.50 mg/mg = 500 mg/g ≈ 56.6 mg/mmol
      final upcr = CalculatorRegistry.evaluate('urine_pcr', {'urine_protein': '45', 'urine_creatinine': '90'});
      expect(upcr.primaryValue, closeTo(0.50, 1e-6));
      expect(upcr.secondaryValues[0].value, '500');
      expect(upcr.secondaryValues[1].unit, 'mg/mmol');
    });
  });

  group('AUDIT Phase 4 – Cross-Calculator Consistency & Utilities', () {
    test('BMI matches Pregnancy Weight Gain pre-pregnancy BMI for identical height/weight', () {
      final bmi = CalculatorRegistry.evaluate('bmi', {'weight': '60', 'height': '160'});
      final gwg = CalculatorRegistry.evaluate('pregnancy_weight_gain', {
        'gestation_type': 'singleton',
        'pre_weight': '60',
        'height': '160',
        'current_weight': '66',
        'ga_weeks': '24',
      });
      expect(gwg.secondaryValues.first.value, bmi.formattedPrimary);
    });

    test('MAP and Pulse Pressure use consistent arterial pressure relationship', () {
      final map = CalculatorRegistry.evaluate('map', {'sbp': '135', 'dbp': '75'});
      final pp = CalculatorRegistry.evaluate('pulse_pressure', {'sbp': '135', 'dbp': '75'});
      expect(map.primaryValue, closeTo(75.0 + pp.primaryValue! / 3.0, 1e-6));
    });

    test('Pediatric Daily Fluid 4-2-1 hourly equals Pediatric Bolus concurrent 4-2-1', () {
      final df = CalculatorRegistry.evaluate('daily_fluid', {'age_group': 'pediatric', 'weight': '24'});
      final bolus = CalculatorRegistry.evaluate('pediatric_bolus', {'weight': '24', 'bolus_rate': '20'});
      expect(bolus.secondaryValues.first.value, df.secondaryValues.first.value);
    });

    test('IV Drip Rate microdrip (60 gtt/mL) numerically equals mL/hr', () {
      final drip = CalculatorRegistry.evaluate('iv_drip_rate', {
        'volume_ml': '500',
        'hours': '4',
        'minutes': '0',
        'drop_factor_mode': '60',
      });
      expect(drip.secondaryValues[0].value, '125.0');
      expect(drip.formattedPrimary, '125.0');
    });

    test('InputValidation handles edge inputs cleanly', () {
      expect(InputValidation.parseNumber('1,250.5'), 1250.5);
      expect(InputValidation.parseNumber(double.infinity), isNull);
      expect(InputValidation.parseNumber(double.nan), isNull);
      expect(InputValidation.fmt(double.nan, 1), '—');
      expect(InputValidation.fmt(-0.0, 1), '0.0');
    });
  });
}
