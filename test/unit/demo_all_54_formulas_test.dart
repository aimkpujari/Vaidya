import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaidya/features/calculators/domain/calculator_registry.dart';

void main() {
  group('Demo Verification of All 54 Clinical Formulas', () {
    final testedIds = <String>{};

    void record(String id) {
      testedIds.add(id);
    }

    test('1. bmi - Body Mass Index', () {
      record('bmi');
      final res = CalculatorRegistry.evaluate('bmi', {
        'weight': '70',
        'height': '175',
      });
      expect(res.isValid, isTrue);
      // 70 / (1.75^2) = 22.857142857
      expect(res.primaryValue, closeTo(22.8571, 1e-3));
      expect(res.primaryUnit, 'kg/m²');
      expect(res.classification, contains('Normal weight'));
    });

    test('2. bsa - Body Surface Area (Mosteller)', () {
      record('bsa');
      final res = CalculatorRegistry.evaluate('bsa', {
        'weight': '70',
        'height': '175',
      });
      expect(res.isValid, isTrue);
      // sqrt(175 * 70 / 3600) = 1.84466
      expect(res.primaryValue, closeTo(math.sqrt(175 * 70 / 3600.0), 1e-4));
      expect(res.primaryUnit, 'm²');
    });

    test('3. ibw - Ideal Body Weight (Devine)', () {
      record('ibw');
      final male = CalculatorRegistry.evaluate('ibw', {
        'sex': 'male',
        'height': '177.8', // 70 in
      });
      expect(male.isValid, isTrue);
      // 50 + 2.3 * (70 - 60) = 73.0 kg
      expect(male.primaryValue, closeTo(73.0, 0.05));

      final female = CalculatorRegistry.evaluate('ibw', {
        'sex': 'female',
        'height': '165.1', // 65 in
      });
      expect(female.isValid, isTrue);
      // 45.5 + 2.3 * 5 = 57.0 kg
      expect(female.primaryValue, closeTo(57.0, 0.05));
    });

    test('4. adjusted_bw - Adjusted Body Weight', () {
      record('adjusted_bw');
      final res = CalculatorRegistry.evaluate('adjusted_bw', {
        'actual_bw': '100',
        'ibw': '70',
      });
      expect(res.isValid, isTrue);
      // 70 + 0.4 * (100 - 70) = 82.0 kg
      expect(res.primaryValue, closeTo(82.0, 1e-4));
      expect(res.primaryUnit, 'kg');
    });

    test('5. bmr - Basal Metabolic Rate (Mifflin-St Jeor)', () {
      record('bmr');
      final male = CalculatorRegistry.evaluate('bmr', {
        'sex': 'male',
        'age': '30',
        'weight': '70',
        'height': '175',
      });
      expect(male.isValid, isTrue);
      // 10*70 + 6.25*175 - 5*30 + 5 = 700 + 1093.75 - 150 + 5 = 1648.75
      expect(male.primaryValue, closeTo(1648.75, 1e-4));

      final female = CalculatorRegistry.evaluate('bmr', {
        'sex': 'female',
        'age': '30',
        'weight': '60',
        'height': '165',
      });
      expect(female.isValid, isTrue);
      // 10*60 + 6.25*165 - 5*30 - 161 = 600 + 1031.25 - 150 - 161 = 1320.25
      expect(female.primaryValue, closeTo(1320.25, 1e-4));
    });

    test('6. daily_calories - Daily Calorie Requirement (TDEE)', () {
      record('daily_calories');
      final res = CalculatorRegistry.evaluate('daily_calories', {
        'input_mode': 'direct_bmr',
        'bmr': '1600',
        'activity_level': 'moderately_active', // 1.55
      });
      expect(res.isValid, isTrue);
      // 1600 * 1.55 = 2480
      expect(res.primaryValue, closeTo(2480.0, 1e-4));
      expect(res.primaryUnit, 'kcal/day');
    });

    test('7. daily_fluid - Daily Fluid Requirement (Adult & Pediatric)', () {
      record('daily_fluid');
      final adult = CalculatorRegistry.evaluate('daily_fluid', {
        'age_group': 'adult',
        'weight': '70',
        'adult_method': '30',
      });
      expect(adult.isValid, isTrue);
      expect(adult.primaryValue, closeTo(2100.0, 1e-4));

      final peds = CalculatorRegistry.evaluate('daily_fluid', {
        'age_group': 'pediatric',
        'weight': '25',
      });
      expect(peds.isValid, isTrue);
      // 10*100 + 10*50 + 5*20 = 1600 mL/day; 4-2-1 = 40 + 20 + 5 = 65 mL/hr
      expect(peds.primaryValue, closeTo(1600.0, 1e-4));
      expect(peds.secondaryValues.first.value, '65.0');
    });

    test('8. map - Mean Arterial Pressure', () {
      record('map');
      final res = CalculatorRegistry.evaluate('map', {
        'sbp': '120',
        'dbp': '80',
      });
      expect(res.isValid, isTrue);
      // 80 + (120 - 80)/3 = 93.3333
      expect(res.primaryValue, closeTo(93.3333, 1e-3));
      expect(res.primaryUnit, 'mmHg');
    });

    test('9. pulse_pressure - Pulse Pressure', () {
      record('pulse_pressure');
      final res = CalculatorRegistry.evaluate('pulse_pressure', {
        'sbp': '120',
        'dbp': '80',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(40.0, 1e-4));
    });

    test('10. qtc - Corrected QT Interval (Bazett & Fridericia)', () {
      record('qtc');
      final res = CalculatorRegistry.evaluate('qtc', {
        'qt': '400',
        'hr': '60', // RR = 1.0 s -> both = 400 ms
        'formula': 'fridericia',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(400.0, 1e-4));

      final fast = CalculatorRegistry.evaluate('qtc', {
        'qt': '360',
        'hr': '120', // RR = 0.5 s
        'formula': 'bazett',
      });
      expect(fast.isValid, isTrue);
      expect(fast.primaryValue, closeTo(360.0 / math.sqrt(0.5), 1e-3));
    });

    test('11. crcl - Creatinine Clearance (Cockcroft-Gault)', () {
      record('crcl');
      final res = CalculatorRegistry.evaluate('crcl', {
        'sex': 'male',
        'age': '60',
        'weight_type': 'actual',
        'weight': '72',
        'scr': '1.0',
        'scr_unit': 'mg/dL',
      });
      expect(res.isValid, isTrue);
      // ((140 - 60) * 72) / (72 * 1.0) = 80.0 mL/min
      expect(res.primaryValue, closeTo(80.0, 1e-4));
    });

    test('12. egfr - CKD-EPI 2021', () {
      record('egfr');
      final res = CalculatorRegistry.evaluate('egfr', {
        'sex': 'female',
        'age': '50',
        'scr': '0.7',
        'scr_unit': 'mg/dL',
      });
      expect(res.isValid, isTrue);
      // 142 * 1 * 1 * 0.9938^50 * 1.012
      final expected = 142.0 * math.pow(0.9938, 50) * 1.012;
      expect(res.primaryValue, closeTo(expected, 1e-3));
    });

    test('13. corrected_calcium - Payne Formula', () {
      record('corrected_calcium');
      final res = CalculatorRegistry.evaluate('corrected_calcium', {
        'calcium': '8.0',
        'albumin': '2.5',
        'albumin_unit': 'g/dL',
      });
      expect(res.isValid, isTrue);
      // 8.0 + 0.8 * (4.0 - 2.5) = 9.2
      expect(res.primaryValue, closeTo(9.2, 1e-4));
    });

    test('14. corrected_sodium - Katz & Hillier', () {
      record('corrected_sodium');
      final res = CalculatorRegistry.evaluate('corrected_sodium', {
        'sodium': '130',
        'glucose': '500',
        'glucose_unit': 'mg/dL',
        'factor': '1.6',
      });
      expect(res.isValid, isTrue);
      // 130 + 1.6 * 4 = 136.4
      expect(res.primaryValue, closeTo(136.4, 1e-4));
    });

    test('15. anion_gap - Serum Anion Gap', () {
      record('anion_gap');
      final res = CalculatorRegistry.evaluate('anion_gap', {
        'sodium': '140',
        'chloride': '104',
        'bicarbonate': '24',
        'albumin': '2.0',
        'albumin_unit': 'g/dL',
      });
      expect(res.isValid, isTrue);
      // Uncorrected = 12, Corrected = 12 + 2.5*(4 - 2) = 17
      expect(res.primaryValue, closeTo(17.0, 1e-4));
    });

    test('16. serum_osmolality - Serum Osmolality & Osmolar Gap', () {
      record('serum_osmolality');
      final res = CalculatorRegistry.evaluate('serum_osmolality', {
        'sodium': '140',
        'glucose': '90',
        'glucose_unit': 'mg/dL',
        'bun_urea': '14',
        'bun_unit': 'BUN (mg/dL)',
        'measured_osm': '300',
      });
      expect(res.isValid, isTrue);
      // 2*140 + 90/18 + 14/2.8 = 280 + 5 + 5 = 290
      expect(res.primaryValue, closeTo(290.0, 1e-4));
      expect(res.secondaryValues.first.value, '10.0');
    });

    test('17. fena - Fractional Excretion of Sodium', () {
      record('fena');
      final res = CalculatorRegistry.evaluate('fena', {
        'urine_na': '20',
        'serum_na': '140',
        'urine_cr': '100',
        'serum_cr': '2.0',
      });
      expect(res.isValid, isTrue);
      // (20 * 2) / (140 * 100) * 100 = 40 / 140 = 0.2857%
      expect(res.primaryValue, closeTo(40.0 / 140.0, 1e-4));
    });

    test('18. anc - Absolute Neutrophil Count', () {
      record('anc');
      final res = CalculatorRegistry.evaluate('anc', {
        'wbc': '4.5',
        'wbc_unit': '×10³/µL',
        'neutrophils': '40',
        'bands': '5',
      });
      expect(res.isValid, isTrue);
      // 4500 * 0.45 = 2025
      expect(res.primaryValue, closeTo(2025.0, 1e-4));
    });

    test('19. reticulocyte - Corrected Retic & RPI', () {
      record('reticulocyte');
      final res = CalculatorRegistry.evaluate('reticulocyte', {
        'retic_pct': '6.0',
        'patient_hct': '22.5',
        'ref_hct': '45.0',
        'maturation_mode': 'auto', // 22.5 -> 2.0
      });
      expect(res.isValid, isTrue);
      // Corrected = 6 * (22.5/45) = 3.0%; RPI = 3.0 / 2.0 = 1.5
      expect(res.primaryValue, closeTo(3.0, 1e-4));
      expect(res.secondaryValues.first.value, '1.50');
    });

    test('20. iv_drip_rate - IV Drip Rate', () {
      record('iv_drip_rate');
      final res = CalculatorRegistry.evaluate('iv_drip_rate', {
        'volume_ml': '1000',
        'hours': '8',
        'minutes': '0',
        'drop_factor_mode': '20',
      });
      expect(res.isValid, isTrue);
      // (1000 * 20) / 480 = 41.6667 drops/min; mL/hr = 125.0
      expect(res.primaryValue, closeTo(20000.0 / 480.0, 1e-3));
      expect(res.secondaryValues.first.value, '125.0');
    });

    test('21. edd_lmp - EDD by LMP (Naegele)', () {
      record('edd_lmp');
      final res = CalculatorRegistry.evaluate('edd_lmp', {
        'lmp_date': '2026-01-01',
        'reference_date': '2026-03-12', // 70 days = 10w 0d
        'cycle_length': '28',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 70.0);
      expect(res.formattedPrimary, '08 Oct 2026');
    });

    test('22. edd_usg - EDD by Ultrasound', () {
      record('edd_usg');
      final res = CalculatorRegistry.evaluate('edd_usg', {
        'scan_date': '2026-03-12',
        'scan_weeks': '10',
        'scan_days': '0',
        'reference_date': '2026-03-19', // 11w 0d = 77 days
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 77.0);
      expect(res.formattedPrimary, '08 Oct 2026');
    });

    test('23. bishop_score - Bishop Score', () {
      record('bishop_score');
      final res = CalculatorRegistry.evaluate('bishop_score', {
        'dilation': '2',
        'effacement': '2',
        'station': '2',
        'consistency': '1',
        'position': '2',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 9.0);
    });

    test('24. efw_hadlock - Hadlock IV EFW', () {
      record('efw_hadlock');
      final res = CalculatorRegistry.evaluate('efw_hadlock', {
        'bio_unit': 'cm',
        'bpd': '9.0',
        'hc': '32.0',
        'ac': '33.0',
        'fl': '7.2',
      });
      expect(res.isValid, isTrue);
      final log10Efw = 1.3596 +
          0.0064 * 32.0 +
          0.0424 * 33.0 +
          0.174 * 7.2 +
          0.00061 * 9.0 * 33.0 -
          0.00386 * 33.0 * 7.2;
      expect(res.primaryValue, closeTo(math.pow(10, log10Efw), 1e-2));
    });

    test('25. apgar_score - Apgar Score', () {
      record('apgar_score');
      final res = CalculatorRegistry.evaluate('apgar_score', {
        'appearance': '2',
        'pulse': '2',
        'grimace': '2',
        'activity': '1',
        'respiration': '2',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 9.0);
    });

    test('26. hcg_doubling_time - Beta-hCG Doubling Time', () {
      record('hcg_doubling_time');
      final res = CalculatorRegistry.evaluate('hcg_doubling_time', {
        'hcg1': '500',
        'hcg2': '1000',
        'hours': '48',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(48.0, 1e-4));
    });

    test('27. obstetric_shock_index - Obstetric Shock Index', () {
      record('obstetric_shock_index');
      final res = CalculatorRegistry.evaluate('obstetric_shock_index', {
        'hr': '110',
        'sbp': '100',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(1.1, 1e-4));
    });

    test('28. rmi_ovarian - Risk of Malignancy Index (RMI 1)', () {
      record('rmi_ovarian');
      final res = CalculatorRegistry.evaluate('rmi_ovarian', {
        'usg_features': '3',
        'menopause': 'post', // 3
        'ca125': '40',
      });
      expect(res.isValid, isTrue);
      // 3 * 3 * 40 = 360
      expect(res.primaryValue, closeTo(360.0, 1e-4));
    });

    test('29. pregnancy_weight_gain - IOM Weight Gain', () {
      record('pregnancy_weight_gain');
      final res = CalculatorRegistry.evaluate('pregnancy_weight_gain', {
        'gestation_type': 'singleton',
        'pre_weight': '55',
        'height': '160',
        'current_weight': '62',
        'ga_weeks': '24',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(7.0, 1e-4));
    });

    test('30. whr - Waist-to-Hip & Waist-to-Height Ratio', () {
      record('whr');
      final res = CalculatorRegistry.evaluate('whr', {
        'sex': 'male',
        'circ_unit': 'cm',
        'waist': '95',
        'hip': '100',
        'height': '175',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(0.95, 1e-4));
    });

    test('31. mid_parental_height - Mid-Parental Target Height', () {
      record('mid_parental_height');
      final res = CalculatorRegistry.evaluate('mid_parental_height', {
        'child_sex': 'male',
        'father_height': '175',
        'mother_height': '162',
      });
      expect(res.isValid, isTrue);
      // (175 + 162 + 13) / 2 = 175.0
      expect(res.primaryValue, closeTo(175.0, 1e-4));
    });

    test('32. cha2ds2_vasc - CHA2DS2-VASc Score', () {
      record('cha2ds2_vasc');
      final res = CalculatorRegistry.evaluate('cha2ds2_vasc', {
        'age_band': '65-74', // +1
        'sex': 'female', // +1
        'chf': 'no',
        'htn': 'yes', // +1
        'diabetes': 'no',
        'stroke': 'yes', // +2
        'vascular': 'no',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 5.0);
    });

    test('33. has_bled - HAS-BLED Score', () {
      record('has_bled');
      final res = CalculatorRegistry.evaluate('has_bled', {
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
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 4.0);
    });

    test('34. ldl_friedewald - LDL Cholesterol (Friedewald)', () {
      record('ldl_friedewald');
      final res = CalculatorRegistry.evaluate('ldl_friedewald', {
        'lipid_unit': 'mg/dL',
        'tc': '200',
        'hdl': '50',
        'tg': '150',
      });
      expect(res.isValid, isTrue);
      // 200 - 50 - 150/5 = 120
      expect(res.primaryValue, closeTo(120.0, 1e-4));
    });

    test('35. free_water_deficit - Free Water Deficit', () {
      record('free_water_deficit');
      final res = CalculatorRegistry.evaluate('free_water_deficit', {
        'weight': '70',
        'sodium': '154',
        'tbw_factor': '0.6',
        'target_na': '140',
      });
      expect(res.isValid, isTrue);
      // 42 * (154/140 - 1) = 42 * 0.1 = 4.2 L
      expect(res.primaryValue, closeTo(4.2, 1e-4));
    });

    test('36. winters_formula - Winter\'s Formula', () {
      record('winters_formula');
      final res = CalculatorRegistry.evaluate('winters_formula', {
        'bicarbonate': '12',
        'actual_pco2': '26',
      });
      expect(res.isValid, isTrue);
      // 1.5*12 + 8 = 26
      expect(res.primaryValue, closeTo(26.0, 1e-4));
    });

    test('37. infusion_rate_mcg - Weight-Based Infusion Rate', () {
      record('infusion_rate_mcg');
      final res = CalculatorRegistry.evaluate('infusion_rate_mcg', {
        'drug_mg': '4',
        'diluent_ml': '50',
        'weight': '80',
        'dose_mcg_kg_min': '0.1',
      });
      expect(res.isValid, isTrue);
      // Conc = 4000/50 = 80 mcg/mL; Dose = 8 mcg/min = 480 mcg/hr; Rate = 480/80 = 6.0 mL/hr
      expect(res.primaryValue, closeTo(6.0, 1e-4));
    });

    test('38. corrected_phenytoin - Winter-Tozer', () {
      record('corrected_phenytoin');
      final res = CalculatorRegistry.evaluate('corrected_phenytoin', {
        'phenytoin': '6.0',
        'albumin': '2.0',
        'albumin_unit': 'g/dL',
        'renal_status': 'normal',
      });
      expect(res.isValid, isTrue);
      // 6.0 / (0.2*2.0 + 0.1) = 6.0 / 0.5 = 12.0
      expect(res.primaryValue, closeTo(12.0, 1e-4));
    });

    test('39. urine_pcr - Urine Protein-to-Creatinine Ratio', () {
      record('urine_pcr');
      final res = CalculatorRegistry.evaluate('urine_pcr', {
        'urine_protein': '45',
        'urine_creatinine': '100',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, closeTo(0.45, 1e-4));
    });

    test('40. gcs - Glasgow Coma Scale', () {
      record('gcs');
      final res = CalculatorRegistry.evaluate('gcs', {
        'eye': '4',
        'verbal': '5',
        'motor': '6',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 15.0);
    });

    test('41. parkland_burn - Parkland Burn Formula', () {
      record('parkland_burn');
      final res = CalculatorRegistry.evaluate('parkland_burn', {
        'weight': '70',
        'tbsa': '40',
      });
      expect(res.isValid, isTrue);
      // 4 * 70 * 40 = 11200 mL
      expect(res.primaryValue, closeTo(11200.0, 1e-4));
    });

    test('42. qsofa - qSOFA Score', () {
      record('qsofa');
      final res = CalculatorRegistry.evaluate('qsofa', {
        'rr': 'yes',
        'mentation': 'yes',
        'sbp': 'no',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 2.0);
    });

    test('43. curb65 - CURB-65 Score', () {
      record('curb65');
      final res = CalculatorRegistry.evaluate('curb65', {
        'confusion': 'yes',
        'urea': 'yes',
        'rr': 'yes',
        'bp': 'no',
        'age': 'no',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 3.0);
    });

    test('44. wells_dvt - Wells DVT Score', () {
      record('wells_dvt');
      final res = CalculatorRegistry.evaluate('wells_dvt', {
        'cancer': 'yes',
        'paralysis': 'no',
        'bedridden': 'yes',
        'tenderness': 'yes',
        'swelling': 'no',
        'calf': 'no',
        'pitting': 'no',
        'collateral': 'no',
        'previous_dvt': 'no',
        'alternative_dx': 'yes', // -2
      });
      expect(res.isValid, isTrue);
      // 3 - 2 = 1
      expect(res.primaryValue, 1.0);
    });

    test('45. pf_ratio - PaO2/FiO2 Ratio', () {
      record('pf_ratio');
      final res = CalculatorRegistry.evaluate('pf_ratio', {
        'pao2': '90',
        'fio2': '50',
        'fio2_unit': '%',
      });
      expect(res.isValid, isTrue);
      // 90 / 0.5 = 180
      expect(res.primaryValue, closeTo(180.0, 1e-4));
    });

    test('46. aa_gradient - Alveolar-Arterial O2 Gradient', () {
      record('aa_gradient');
      final res = CalculatorRegistry.evaluate('aa_gradient', {
        'age': '40',
        'pao2': '90',
        'paco2': '40',
        'fio2': '21',
        'fio2_unit': '%',
      });
      expect(res.isValid, isTrue);
      // PAO2 = 0.21 * (760 - 47) - (40 / 0.8) = 149.73 - 50 = 99.73
      // A-a = 99.73 - 90 = 9.73
      expect(res.primaryValue, closeTo(9.73, 1e-2));
    });

    test('47. heart_score - HEART Score', () {
      record('heart_score');
      final res = CalculatorRegistry.evaluate('heart_score', {
        'history': '1',
        'ecg': '1',
        'age': '2',
        'risk': '1',
        'troponin': '0',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 5.0);
    });

    test('48. child_pugh - Child-Pugh Score', () {
      record('child_pugh');
      final res = CalculatorRegistry.evaluate('child_pugh', {
        'bilirubin': '2',
        'albumin': '2',
        'inr': '2',
        'ascites': '1',
        'encephalopathy': '1',
      });
      expect(res.isValid, isTrue);
      expect(res.primaryValue, 8.0);
    });

    test('49. meld_na - MELD-Na Score', () {
      record('meld_na');
      final res = CalculatorRegistry.evaluate('meld_na', {
        'bilirubin': '3.0',
        'inr': '1.8',
        'creatinine': '2.0',
        'sodium': '130',
      });
      expect(res.isValid, isTrue);
      final meld = (3.78 * math.log(3.0) +
              11.2 * math.log(1.8) +
              9.57 * math.log(2.0) +
              6.43)
          .round()
          .clamp(6, 40);
      final expectedMeldNa = (meld +
              1.32 * (137.0 - 130.0) -
              0.033 * meld * (137.0 - 130.0))
          .round()
          .clamp(6, 40);
      expect(res.primaryValue, expectedMeldNa.toDouble());
    });

    test('50. maddrey_df - Maddrey\'s Discriminant Function', () {
      record('maddrey_df');
      final res = CalculatorRegistry.evaluate('maddrey_df', {
        'pt_patient': '22',
        'pt_control': '12',
        'bilirubin': '6',
      });
      expect(res.isValid, isTrue);
      // 4.6 * 10 + 6 = 52
      expect(res.primaryValue, closeTo(52.0, 1e-4));
    });

    test('51. fib4 - FIB-4 Index', () {
      record('fib4');
      final res = CalculatorRegistry.evaluate('fib4', {
        'age': '50',
        'ast': '80',
        'alt': '64',
        'platelets': '100',
      });
      expect(res.isValid, isTrue);
      // (50 * 80) / (100 * 8) = 5.0
      expect(res.primaryValue, closeTo(5.0, 1e-4));
    });

    test('52. schwartz_egfr - Bedside Schwartz Pediatric eGFR', () {
      record('schwartz_egfr');
      final res = CalculatorRegistry.evaluate('schwartz_egfr', {
        'height': '120',
        'scr': '0.6',
        'scr_unit': 'mg/dL',
      });
      expect(res.isValid, isTrue);
      // 0.413 * 120 / 0.6 = 82.6
      expect(res.primaryValue, closeTo(82.6, 1e-4));
    });

    test('53. pediatric_dose - Pediatric Weight-Based Dose', () {
      record('pediatric_dose');
      final res = CalculatorRegistry.evaluate('pediatric_dose', {
        'weight': '20',
        'dose_mg_per_kg': '45',
        'dose_basis': 'per_day',
        'frequency': '3',
        'susp_mg': '250',
        'susp_ml': '5',
      });
      expect(res.isValid, isTrue);
      // 20 * 45 = 900 mg/day -> 300 mg/dose -> 300 * 5 / 250 = 6.0 mL
      expect(res.primaryValue, closeTo(300.0, 1e-4));
      expect(res.secondaryValues[1].value, '6.00');
    });

    test('54. pediatric_bolus - Pediatric Isotonic Bolus & Maintenance', () {
      record('pediatric_bolus');
      final res = CalculatorRegistry.evaluate('pediatric_bolus', {
        'weight': '15',
        'bolus_rate': '20',
      });
      expect(res.isValid, isTrue);
      // Bolus = 300 mL; 4-2-1 = 40 + 10 = 50.0 mL/hr
      expect(res.primaryValue, closeTo(300.0, 1e-4));
      expect(res.secondaryValues.first.value, '50.0');
    });

    test('All 54 registry calculators were demo-tested with zero gaps', () {
      final allIds = CalculatorRegistry.all.map((c) => c.id).toSet();
      expect(allIds.length, 54);
      expect(testedIds, equals(allIds));
    });
  });
}
