import 'calculation_result.dart';
import 'calculator_category.dart';
import 'calculator_definition.dart';
import 'calculators/cardiovascular_calculators.dart';
import 'calculators/critical_care_calculators.dart';
import 'calculators/electrolyte_calculators.dart';
import 'calculators/emergency_calculators.dart';
import 'calculators/general_calculators.dart';
import 'calculators/hematology_calculators.dart';
import 'calculators/hepatology_calculators.dart';
import 'calculators/infusion_calculators.dart';
import 'calculators/obgyn_calculators.dart';
import 'calculators/pediatric_calculators.dart';
import 'calculators/renal_calculators.dart';
import 'formula_reference.dart';
import 'indian_hospital_definitions.dart';

/// Versioned clinical formula registry and unified evaluation entry point for
/// all 20 VAIDYA first-release calculators.
abstract final class CalculatorRegistry {
  static const String registryVersion = '2026.1.0';

  static final List<CalculatorDefinition> all = List.unmodifiable([
    // 1. BMI
    CalculatorDefinition(
      id: 'bmi',
      number: 1,
      name: 'Body Mass Index (BMI)',
      shortName: 'BMI',
      abbreviation: 'BMI',
      category: CalculatorCategory.generalHealth,
      isQuickAccess: true,
      description:
          'Estimates body weight relative to height in kg/m² with WHO adult classification.',
      searchTerms: const [
        'body mass index',
        'quetelet index',
        'obesity',
        'overweight',
        'underweight',
        'anthropometry',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.bmi.who',
        version: '1.0',
        formulaName: 'Quetelet / WHO Adult BMI',
        equationDisplay: 'BMI = Weight (kg) / [Height (m)]²',
        sourceOrganization: 'World Health Organization (WHO)',
        citation:
            'WHO Technical Report Series 894: Obesity: preventing and managing the global epidemic (2000); WHO Consultation (2004).',
        publicationYear: 2000,
        limitations: [
          'WHO international adult BMI cutoffs and Asian Indian risk thresholds are not interchangeable.',
          'Does not distinguish muscle mass from adiposity or account for edema/pregnancy.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'weight',
          label: 'Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 70',
        ),
        CalculatorInputSpec(
          key: 'height',
          label: 'Height',
          type: CalculatorInputType.number,
          unit: 'cm',
          exampleHint: 'e.g. 172',
        ),
      ],
    ),

    // 2. BSA
    CalculatorDefinition(
      id: 'bsa',
      number: 2,
      name: 'Body Surface Area (BSA)',
      shortName: 'BSA',
      abbreviation: 'BSA',
      category: CalculatorCategory.generalHealth,
      isQuickAccess: true,
      description:
          'Calculates body surface area in m² using the Mosteller equation.',
      searchTerms: const [
        'body surface area',
        'mosteller',
        'chemotherapy dosing',
        'cardiac index',
        'm2',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.bsa.mosteller',
        version: '1.0',
        formulaName: 'Mosteller BSA Formula',
        equationDisplay: 'BSA = √[(Height cm × Weight kg) / 3600]',
        sourceOrganization: 'Mosteller RD (N Engl J Med)',
        citation:
            'Mosteller RD. Simplified calculation of body-surface area. N Engl J Med. 1987;317(17):1098.',
        publicationYear: 1987,
        limitations: [
          'Anthropometric estimate; verify oncology/institutional dosing caps separately.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'weight',
          label: 'Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 70',
        ),
        CalculatorInputSpec(
          key: 'height',
          label: 'Height',
          type: CalculatorInputType.number,
          unit: 'cm',
          exampleHint: 'e.g. 172',
        ),
      ],
    ),

    // 3. IBW
    CalculatorDefinition(
      id: 'ibw',
      number: 3,
      name: 'Ideal Body Weight (IBW)',
      shortName: 'Ideal Body Weight',
      abbreviation: 'IBW',
      category: CalculatorCategory.generalHealth,
      description:
          'Estimates ideal body weight using the Devine equation for height and formula sex.',
      searchTerms: const [
        'ideal body weight',
        'devine',
        'predicted body weight',
        'ventilator tidal volume',
        'dosing weight',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.ibw.devine',
        version: '1.0',
        formulaName: 'Devine Formula (1974)',
        equationDisplay:
            'Male: 50 + 2.3 × (in − 60) | Female: 45.5 + 2.3 × (in − 60)',
        sourceOrganization: 'Devine BJ (Drug Intell Clin Pharm)',
        citation:
            'Devine BJ. Gentamicin therapy. Drug Intell Clin Pharm. 1974;8:650-655.',
        publicationYear: 1974,
        limitations: [
          'Derived for adults ≥5 ft (152.4 cm); values below 5 ft are extrapolated estimates.',
          'Does not reflect individual skeletal frame or muscle mass.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sex',
          label: 'Formula Sex',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'male', label: 'Male'),
            InputOption(value: 'female', label: 'Female'),
          ],
          defaultOptionValue: 'male',
        ),
        CalculatorInputSpec(
          key: 'height',
          label: 'Height',
          type: CalculatorInputType.number,
          unit: 'cm',
          exampleHint: 'e.g. 170',
          helperText: '5 ft = 152.4 cm',
        ),
      ],
    ),

    // 4. Adjusted Body Weight
    CalculatorDefinition(
      id: 'adjusted_bw',
      number: 4,
      name: 'Adjusted Body Weight',
      shortName: 'Adjusted BW',
      abbreviation: 'AdjBW',
      category: CalculatorCategory.generalHealth,
      description:
          'Computes adjusted dosing weight from actual and ideal body weights using a 0.4 factor.',
      searchTerms: const [
        'adjusted body weight',
        'obesity dosing weight',
        'aminoglycoside weight',
        'abw',
        'adjbw',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.adjbw.standard',
        version: '1.0',
        formulaName: 'Adjusted Body Weight (0.4 Factor Convention)',
        equationDisplay: 'Adjusted BW = IBW + 0.4 × (Actual BW − IBW)',
        sourceOrganization: 'Clinical Pharmacokinetics Convention',
        citation:
            'Winter ME. Basic Clinical Pharmacokinetics; Schwartz SN et al., J Infect Dis 1978 (aminoglycoside dosing weight convention).',
        publicationYear: 1978,
        limitations: [
          'The 0.4 correction factor is a convention and is not universally appropriate for every drug or clinical purpose.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'actual_bw',
          label: 'Actual Body Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 98',
        ),
        CalculatorInputSpec(
          key: 'ibw',
          label: 'Ideal Body Weight (IBW)',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 68',
        ),
      ],
    ),

    // 5. BMR
    CalculatorDefinition(
      id: 'bmr',
      number: 5,
      name: 'Basal Metabolic Rate (BMR)',
      shortName: 'BMR',
      abbreviation: 'BMR',
      category: CalculatorCategory.generalHealth,
      description:
          'Estimates resting energy expenditure in kcal/day via the Mifflin-St Jeor equation.',
      searchTerms: const [
        'basal metabolic rate',
        'resting energy expenditure',
        'ree',
        'mifflin st jeor',
        'calories',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.bmr.mifflin_st_jeor',
        version: '1.0',
        formulaName: 'Mifflin-St Jeor Equation',
        equationDisplay:
            'Male: 10W + 6.25H − 5A + 5 | Female: 10W + 6.25H − 5A − 161',
        sourceOrganization: 'Mifflin MD et al. / Academy of Nutrition & Dietetics',
        citation:
            'Mifflin MD, St Jeor ST, Hill LA, et al. A new predictive equation for resting energy expenditure in healthy individuals. Am J Clin Nutr. 1990;51(2):241-247.',
        publicationYear: 1990,
        limitations: [
          'Predictive estimate of resting energy expenditure, not a direct metabolic measurement (indirect calorimetry).',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sex',
          label: 'Equation Sex',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'male', label: 'Male'),
            InputOption(value: 'female', label: 'Female'),
          ],
          defaultOptionValue: 'male',
        ),
        CalculatorInputSpec(
          key: 'age',
          label: 'Age',
          type: CalculatorInputType.integer,
          unit: 'years',
          exampleHint: 'e.g. 38',
        ),
        CalculatorInputSpec(
          key: 'weight',
          label: 'Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 72',
        ),
        CalculatorInputSpec(
          key: 'height',
          label: 'Height',
          type: CalculatorInputType.number,
          unit: 'cm',
          exampleHint: 'e.g. 175',
        ),
      ],
    ),

    // 6. Daily Calorie Requirement (TDEE)
    CalculatorDefinition(
      id: 'daily_calories',
      number: 6,
      name: 'Daily Calorie Requirement (TDEE)',
      shortName: 'Daily Calories',
      abbreviation: 'TDEE',
      category: CalculatorCategory.generalHealth,
      description:
          'Estimates total daily energy expenditure from BMR and physical activity factor.',
      searchTerms: const [
        'daily calorie requirement',
        'total daily energy expenditure',
        'tdee',
        'maintenance calories',
        'nutrition',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.tdee.mifflin_activity',
        version: '1.0',
        formulaName: 'TDEE (BMR × Activity Factor)',
        equationDisplay: 'TDEE = BMR × Activity Factor (1.2 – 1.9)',
        sourceOrganization: 'Mifflin-St Jeor / Standard Activity Multipliers',
        citation:
            'Mifflin MD et al., Am J Clin Nutr 1990; Institute of Medicine / Dietary Guidelines activity factor conventions.',
        publicationYear: 1990,
        limitations: [
          'Provides a maintenance estimate; clinical stress factors and disease states require individualized nutrition assessment.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'input_mode',
          label: 'Calculation Method',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'anthropometric', label: 'From Weight/Height'),
            InputOption(value: 'direct_bmr', label: 'From Known BMR'),
          ],
          defaultOptionValue: 'anthropometric',
        ),
        CalculatorInputSpec(
          key: 'bmr',
          label: 'Basal Metabolic Rate (BMR)',
          type: CalculatorInputType.number,
          unit: 'kcal/day',
          exampleHint: 'e.g. 1650',
          visibleWhenKey: 'input_mode',
          visibleWhenValues: ['direct_bmr'],
        ),
        CalculatorInputSpec(
          key: 'sex',
          label: 'Equation Sex',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'male', label: 'Male'),
            InputOption(value: 'female', label: 'Female'),
          ],
          defaultOptionValue: 'male',
          visibleWhenKey: 'input_mode',
          visibleWhenValues: ['anthropometric'],
        ),
        CalculatorInputSpec(
          key: 'age',
          label: 'Age',
          type: CalculatorInputType.integer,
          unit: 'years',
          exampleHint: 'e.g. 38',
          visibleWhenKey: 'input_mode',
          visibleWhenValues: ['anthropometric'],
        ),
        CalculatorInputSpec(
          key: 'weight',
          label: 'Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 72',
          visibleWhenKey: 'input_mode',
          visibleWhenValues: ['anthropometric'],
        ),
        CalculatorInputSpec(
          key: 'height',
          label: 'Height',
          type: CalculatorInputType.number,
          unit: 'cm',
          exampleHint: 'e.g. 175',
          visibleWhenKey: 'input_mode',
          visibleWhenValues: ['anthropometric'],
        ),
        CalculatorInputSpec(
          key: 'activity_level',
          label: 'Activity Level',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(
              value: 'sedentary',
              label: 'Sedentary (1.2)',
              subtitle: 'Little or no exercise',
            ),
            InputOption(
              value: 'lightly_active',
              label: 'Lightly active (1.375)',
              subtitle: 'Light exercise 1–3 days/week',
            ),
            InputOption(
              value: 'moderately_active',
              label: 'Moderately active (1.55)',
              subtitle: 'Moderate exercise 3–5 days/week',
            ),
            InputOption(
              value: 'very_active',
              label: 'Very active (1.725)',
              subtitle: 'Hard exercise 6–7 days/week',
            ),
            InputOption(
              value: 'extra_active',
              label: 'Extra active (1.9)',
              subtitle: 'Very intense daily training / physical labor',
            ),
          ],
          defaultOptionValue: 'sedentary',
        ),
      ],
    ),

    // 7. Daily Fluid Requirement
    CalculatorDefinition(
      id: 'daily_fluid',
      number: 7,
      name: 'Daily Fluid Requirement',
      shortName: 'Daily Fluids',
      abbreviation: 'Fluid',
      category: CalculatorCategory.generalHealth,
      description:
          'Estimates routine maintenance fluids for adults (25–30 mL/kg/day) and children (Holliday-Segar & 4-2-1 rule).',
      searchTerms: const [
        'daily fluid requirement',
        'maintenance fluid',
        'holliday segar',
        '4-2-1 rule',
        'pediatric iv fluid',
        'nice iv fluids',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.fluid.maintenance',
        version: '1.0',
        formulaName: 'Adult 25–30 mL/kg/day & Pediatric Holliday-Segar / 4-2-1',
        equationDisplay:
            'Adult: 25–30 mL/kg/day | Pediatric: 100/50/20 mL/kg/day (4-2-1 mL/kg/hr)',
        sourceOrganization: 'NICE CG174 / Holliday & Segar (Pediatrics 1957)',
        citation:
            'Holliday MA, Segar WE. The maintenance need for water in parenteral fluid therapy. Pediatrics. 1957;19(5):823-832; NICE Clinical Guideline CG174 (Intravenous fluid therapy in adults).',
        publicationYear: 1957,
        limitations: [
          'Routine maintenance only—never a substitute for fluid resuscitation in hypovolemia or shock.',
          'Requires adjustment in neonates, renal/cardiac failure, cirrhosis, SIADH, and ongoing losses.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'age_group',
          label: 'Patient Group',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'adult', label: 'Adult'),
            InputOption(value: 'pediatric', label: 'Pediatric'),
          ],
          defaultOptionValue: 'adult',
        ),
        CalculatorInputSpec(
          key: 'weight',
          label: 'Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 65 (adult) or 18 (child)',
        ),
        CalculatorInputSpec(
          key: 'adult_method',
          label: 'Adult Maintenance Rate',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '25', label: '25 mL/kg/d'),
            InputOption(value: '30', label: '30 mL/kg/d'),
            InputOption(value: 'custom', label: 'Custom'),
          ],
          defaultOptionValue: '30',
          visibleWhenKey: 'age_group',
          visibleWhenValues: ['adult'],
        ),
        CalculatorInputSpec(
          key: 'custom_ml_per_kg',
          label: 'Custom Adult Factor',
          type: CalculatorInputType.number,
          unit: 'mL/kg/day',
          exampleHint: 'e.g. 28',
          helperText: 'Typical reference range: 25–30 mL/kg/day',
          visibleWhenKey: 'adult_method',
          visibleWhenValues: ['custom'],
        ),
      ],
    ),

    // 8. Mean Arterial Pressure (MAP)
    CalculatorDefinition(
      id: 'map',
      number: 8,
      name: 'Mean Arterial Pressure (MAP)',
      shortName: 'MAP',
      abbreviation: 'MAP',
      category: CalculatorCategory.cardiovascular,
      description:
          'Calculates mean arterial perfusion pressure from systolic and diastolic blood pressure.',
      searchTerms: const [
        'mean arterial pressure',
        'map',
        'blood pressure',
        'perfusion pressure',
        'sepsis map',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.cv.map',
        version: '1.0',
        formulaName: 'Standard Arterial MAP Equation',
        equationDisplay: 'MAP = DBP + (SBP − DBP) / 3',
        sourceOrganization: 'Standard Cardiovascular Physiology / ACC-AHA',
        citation:
            'Standard clinical sphygmomanometry approximation assuming 1/3 systole and 2/3 diastole at resting heart rates.',
        publicationYear: 1990,
        limitations: [
          'Assumes resting heart rate (~60–80 bpm); becomes less accurate during severe tachycardia.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sbp',
          label: 'Systolic Blood Pressure (SBP)',
          type: CalculatorInputType.number,
          unit: 'mmHg',
          exampleHint: 'e.g. 120',
        ),
        CalculatorInputSpec(
          key: 'dbp',
          label: 'Diastolic Blood Pressure (DBP)',
          type: CalculatorInputType.number,
          unit: 'mmHg',
          exampleHint: 'e.g. 80',
        ),
      ],
    ),

    // 9. Pulse Pressure
    CalculatorDefinition(
      id: 'pulse_pressure',
      number: 9,
      name: 'Pulse Pressure',
      shortName: 'Pulse Pressure',
      abbreviation: 'PP',
      category: CalculatorCategory.cardiovascular,
      description:
          'Computes the difference between systolic and diastolic blood pressure.',
      searchTerms: const [
        'pulse pressure',
        'pp',
        'sbp dbp',
        'widened pulse pressure',
        'narrow pulse pressure',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.cv.pulse_pressure',
        version: '1.0',
        formulaName: 'Arterial Pulse Pressure',
        equationDisplay: 'Pulse Pressure = SBP − DBP',
        sourceOrganization: 'American Heart Association / ACC',
        citation:
            'Standard hemodynamic measurement (difference between peak systolic and end-diastolic arterial pressure).',
        publicationYear: 2017,
        limitations: [
          'Must be interpreted with absolute blood pressures, age, vascular stiffness, and hemodynamic context.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sbp',
          label: 'Systolic Blood Pressure (SBP)',
          type: CalculatorInputType.number,
          unit: 'mmHg',
          exampleHint: 'e.g. 124',
        ),
        CalculatorInputSpec(
          key: 'dbp',
          label: 'Diastolic Blood Pressure (DBP)',
          type: CalculatorInputType.number,
          unit: 'mmHg',
          exampleHint: 'e.g. 78',
        ),
      ],
    ),

    // 10. Corrected QT Interval (QTc)
    CalculatorDefinition(
      id: 'qtc',
      number: 10,
      name: 'Corrected QT Interval (QTc)',
      shortName: 'QTc Interval',
      abbreviation: 'QTc',
      category: CalculatorCategory.cardiovascular,
      description:
          'Computes heart-rate-corrected QT interval using both Bazett and Fridericia formulas.',
      searchTerms: const [
        'qtc',
        'corrected qt',
        'bazett',
        'fridericia',
        'ecg',
        'ekg',
        'torsades',
        'arrhythmia',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.cv.qtc',
        version: '1.0',
        formulaName: 'Bazett (1920) & Fridericia (1920) QTc Formulas',
        equationDisplay: 'Bazett: QT / √RR | Fridericia: QT / ∛RR (RR = 60/HR)',
        sourceOrganization: 'AHA / ACC / HRS & ESC Guidelines',
        citation:
            'Bazett HC. Heart. 1920;7:353-370; Fridericia LS. Acta Med Scand. 1920;53:469-486; Rautaharju PM et al. AHA/ACCF/HRS Recommendations. Circulation. 2009;119:e241-e250.',
        publicationYear: 2009,
        limitations: [
          'Bazett overcorrects at HR >100 bpm and undercorrects at HR <60 bpm.',
          'Cannot independently diagnose Long QT Syndrome; evaluate QRS width, T-wave morphology, drugs, and electrolytes.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'qt',
          label: 'Measured QT Interval',
          type: CalculatorInputType.number,
          unit: 'ms',
          exampleHint: 'e.g. 400',
        ),
        CalculatorInputSpec(
          key: 'hr',
          label: 'Heart Rate',
          type: CalculatorInputType.number,
          unit: 'bpm',
          exampleHint: 'e.g. 75',
        ),
        CalculatorInputSpec(
          key: 'formula',
          label: 'Primary Highlighted Formula',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'fridericia', label: 'Fridericia'),
            InputOption(value: 'bazett', label: 'Bazett'),
          ],
          defaultOptionValue: 'fridericia',
          helperText: 'Both Bazett and Fridericia outputs are shown.',
        ),
      ],
    ),

    // 11. Creatinine Clearance – Cockcroft-Gault
    CalculatorDefinition(
      id: 'crcl',
      number: 11,
      name: 'Creatinine Clearance (Cockcroft-Gault)',
      shortName: 'Creatinine Clearance',
      abbreviation: 'CrCl',
      category: CalculatorCategory.renal,
      isQuickAccess: true,
      description:
          'Estimates unindexed creatinine clearance in mL/min for adult pharmacokinetic renal dosing.',
      searchTerms: const [
        'creatinine clearance',
        'cockcroft gault',
        'crcl',
        'renal dosing',
        'kidney function',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.renal.cockcroft_gault',
        version: '1.0',
        formulaName: 'Cockcroft-Gault Equation (1976)',
        equationDisplay:
            'CrCl = [(140 − Age) × Weight / (72 × SCr mg/dL)] × (0.85 if female)',
        sourceOrganization: 'Cockcroft DW & Gault MH (Nephron)',
        citation:
            'Cockcroft DW, Gault MH. Prediction of creatinine clearance from serum creatinine. Nephron. 1976;16(1):31-41.',
        publicationYear: 1976,
        limitations: [
          'Not interchangeable with BSA-indexed eGFR (mL/min/1.73m²).',
          'Inaccurate in acute kidney injury, unstable creatinine, extremes of muscle mass, edema, or pregnancy.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sex',
          label: 'Equation Sex',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'male', label: 'Male'),
            InputOption(value: 'female', label: 'Female (×0.85)'),
          ],
          defaultOptionValue: 'male',
        ),
        CalculatorInputSpec(
          key: 'age',
          label: 'Age',
          type: CalculatorInputType.integer,
          unit: 'years',
          exampleHint: 'e.g. 58',
        ),
        CalculatorInputSpec(
          key: 'weight_type',
          label: 'Weight Selection',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'actual', label: 'Actual'),
            InputOption(value: 'ideal', label: 'Ideal (IBW)'),
            InputOption(value: 'adjusted', label: 'Adjusted'),
          ],
          defaultOptionValue: 'actual',
        ),
        CalculatorInputSpec(
          key: 'weight',
          label: 'Selected Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 72',
        ),
        CalculatorInputSpec(
          key: 'scr',
          label: 'Serum Creatinine',
          type: CalculatorInputType.number,
          unitKey: 'scr_unit',
          unitOptions: ['mg/dL', 'µmol/L'],
          exampleHint: 'e.g. 1.1 or 97',
        ),
      ],
    ),

    // 12. eGFR – CKD-EPI 2021
    CalculatorDefinition(
      id: 'egfr',
      number: 12,
      name: 'eGFR (CKD-EPI 2021)',
      shortName: 'eGFR (CKD-EPI)',
      abbreviation: 'eGFR',
      category: CalculatorCategory.renal,
      isQuickAccess: true,
      description:
          'Estimates glomerular filtration rate using the race-free 2021 CKD-EPI creatinine equation.',
      searchTerms: const [
        'egfr',
        'ckd-epi',
        'ckd epi 2021',
        'glomerular filtration rate',
        'kidney',
        'renal',
        'kdigo',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.renal.ckd_epi_2021',
        version: '2021',
        formulaName: 'CKD-EPI 2021 Creatinine Equation (No Race)',
        equationDisplay:
            '142 × min(SCr/κ,1)^α × max(SCr/κ,1)^−1.200 × 0.9938^Age × (1.012 if female)',
        sourceOrganization: 'NKF / ASN Task Force & KDIGO',
        citation:
            'Inker LA, Eneanya ND, Coresh J, et al. New Creatinine- and Cystatin C-Based Equations to Estimate GFR without Race. N Engl J Med. 2021;385(19):1737-1749.',
        publicationYear: 2021,
        limitations: [
          'eGFR is an estimate; CKD diagnosis/staging requires chronicity (≥3 months) and kidney damage markers (e.g., albuminuria).',
          'Validated for adults ≥18 years; inaccurate in AKI, pregnancy, or extremes of muscle mass.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sex',
          label: 'Equation Sex',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'female', label: 'Female'),
            InputOption(value: 'male', label: 'Male'),
          ],
          defaultOptionValue: 'female',
        ),
        CalculatorInputSpec(
          key: 'age',
          label: 'Age (Adults ≥18)',
          type: CalculatorInputType.integer,
          unit: 'years',
          exampleHint: 'e.g. 54',
        ),
        CalculatorInputSpec(
          key: 'scr',
          label: 'Serum Creatinine',
          type: CalculatorInputType.number,
          unitKey: 'scr_unit',
          unitOptions: ['mg/dL', 'µmol/L'],
          exampleHint: 'e.g. 1.2 or 106',
        ),
      ],
    ),

    // 13. Corrected Calcium
    CalculatorDefinition(
      id: 'corrected_calcium',
      number: 13,
      name: 'Corrected Calcium',
      shortName: 'Corrected Ca',
      abbreviation: 'Corr Ca',
      category: CalculatorCategory.electrolytes,
      isQuickAccess: true,
      description:
          'Adjusts total serum calcium for serum albumin concentration using Payne\'s equation.',
      searchTerms: const [
        'corrected calcium',
        'payne formula',
        'albumin calcium',
        'hypocalcemia',
        'hypercalcemia',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.elec.corrected_calcium',
        version: '1.0',
        formulaName: 'Payne Albumin-Corrected Calcium',
        equationDisplay: 'Corrected Ca = Measured Ca + 0.8 × (4.0 − Albumin)',
        sourceOrganization: 'Payne RB et al. (Br Med J)',
        citation:
            'Payne RB, Little AJ, Williams RB, Milner JR. Interpretation of serum calcium in patients with abnormal serum proteins. Br Med J. 1973;4(5893):643-646.',
        publicationYear: 1973,
        limitations: [
          'Albumin-corrected calcium formulas can be inaccurate in critically ill patients and abnormal pH; ionized calcium may be preferred.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'calcium',
          label: 'Measured Total Calcium',
          type: CalculatorInputType.number,
          unit: 'mg/dL',
          exampleHint: 'e.g. 7.8',
        ),
        CalculatorInputSpec(
          key: 'albumin',
          label: 'Serum Albumin',
          type: CalculatorInputType.number,
          unitOptions: ['g/dL', 'g/L'],
          unitKey: 'albumin_unit',
          exampleHint: 'e.g. 2.5 g/dL (or 25 g/L)',
        ),
      ],
    ),

    // 14. Corrected Sodium in Hyperglycemia
    CalculatorDefinition(
      id: 'corrected_sodium',
      number: 14,
      name: 'Corrected Sodium (Hyperglycemia)',
      shortName: 'Corrected Na',
      abbreviation: 'Corr Na',
      category: CalculatorCategory.electrolytes,
      description:
          'Corrects serum sodium for osmotic water shift in hyperglycemia using 1.6 and 2.4 factors.',
      searchTerms: const [
        'corrected sodium',
        'katz formula',
        'hillier formula',
        'hyperglycemia',
        'dka',
        'hhs',
        'pseudohyponatremia',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.elec.corrected_sodium',
        version: '1.0',
        formulaName: 'Katz (1.6) & Hillier (2.4) Hyperglycemia Na Correction',
        equationDisplay:
            'Corrected Na = Measured Na + Factor × [(Glucose − 100) / 100]',
        sourceOrganization: 'Katz MA (NEJM 1973) & Hillier TA et al. (Am J Med 1999)',
        citation:
            'Katz MA. Hyperglycemia-induced hyponatremia. N Engl J Med. 1973;289:843-844; Hillier TA, Abbott RD, Barrett EJ. Am J Med. 1999;106(4):399-403; ADA Hyperglycemic Crises Consensus.',
        publicationYear: 1999,
        limitations: [
          'Positive correction is not applied when glucose ≤100 mg/dL.',
          'Serial sodium monitoring during insulin/fluid therapy is mandatory.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sodium',
          label: 'Measured Sodium',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 128',
        ),
        CalculatorInputSpec(
          key: 'glucose',
          label: 'Blood Glucose',
          type: CalculatorInputType.number,
          unitOptions: ['mg/dL', 'mmol/L'],
          unitKey: 'glucose_unit',
          exampleHint: 'e.g. 540 mg/dL (or 30 mmol/L)',
        ),
        CalculatorInputSpec(
          key: 'factor',
          label: 'Primary Correction Factor',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '1.6', label: '1.6 (Katz)'),
            InputOption(value: '2.4', label: '2.4 (Hillier)'),
          ],
          defaultOptionValue: '1.6',
          helperText: 'Both 1.6 and 2.4 outputs are displayed.',
        ),
      ],
    ),

    // 15. Anion Gap
    CalculatorDefinition(
      id: 'anion_gap',
      number: 15,
      name: 'Serum Anion Gap',
      shortName: 'Anion Gap',
      abbreviation: 'AG',
      category: CalculatorCategory.electrolytes,
      isQuickAccess: true,
      description:
          'Computes serum anion gap with optional Figge albumin correction.',
      searchTerms: const [
        'anion gap',
        'metabolic acidosis',
        'high anion gap',
        'figge',
        'albumin corrected anion gap',
        'dka',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.elec.anion_gap',
        version: '1.0',
        formulaName: 'Serum Anion Gap & Figge Albumin Correction',
        equationDisplay:
            'AG = Na − (Cl + HCO₃) | Corrected AG = AG + 2.5 × (4.0 − Albumin)',
        sourceOrganization: 'Emmett & Narins (1977) / Figge et al. (Crit Care Med 1998)',
        citation:
            'Emmett M, Narins RG. Medicine (Baltimore). 1977;56:38-54; Figge J et al. Anion gap and hypoalbuminemia. Crit Care Med. 1998;26(11):1807-1810.',
        publicationYear: 1998,
        limitations: [
          'Do not automatically classify acid-base disorders using anion gap alone.',
          'Reference intervals vary by laboratory analyzer methodology.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sodium',
          label: 'Sodium (Na⁺)',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 140',
        ),
        CalculatorInputSpec(
          key: 'chloride',
          label: 'Chloride (Cl⁻)',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 102',
        ),
        CalculatorInputSpec(
          key: 'bicarbonate',
          label: 'Bicarbonate (HCO₃⁻)',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 16',
        ),
        CalculatorInputSpec(
          key: 'albumin',
          label: 'Serum Albumin (Optional)',
          type: CalculatorInputType.number,
          unitOptions: ['g/dL', 'g/L'],
          unitKey: 'albumin_unit',
          required: false,
          exampleHint: 'e.g. 2.4 g/dL (or 24 g/L)',
          helperText: 'Leave blank if albumin is unavailable.',
        ),
      ],
    ),

    // 16. Serum Osmolality
    CalculatorDefinition(
      id: 'serum_osmolality',
      number: 16,
      name: 'Serum Osmolality & Osmolar Gap',
      shortName: 'Serum Osmolality',
      abbreviation: 'Osm',
      category: CalculatorCategory.electrolytes,
      description:
          'Calculates serum osmolality in mOsm/kg and osmolar gap when measured osmolality is supplied.',
      searchTerms: const [
        'serum osmolality',
        'osmolarity',
        'osmolar gap',
        'toxic alcohol',
        'bun',
        'urea',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.elec.serum_osmolality',
        version: '1.0',
        formulaName: 'Calculated Serum Osmolality (Smithline-Gardner / Worthley)',
        equationDisplay:
            'Conventional: 2×Na + Glucose/18 + BUN/2.8 | SI: 2×Na + Glucose(mmol/L) + Urea(mmol/L)',
        sourceOrganization: 'Smithline N & Gardner KD (JAMA 1976)',
        citation:
            'Smithline N, Gardner KD Jr. Gaps—anionic and osmolal. JAMA. 1976;236(14):1594-1597; Worthley LI et al. Anaesth Intensive Care. 1987.',
        publicationYear: 1976,
        limitations: [
          'Osmolar gap requires measured freezing-point depression osmolality.',
          'SI glucose in mmol/L contributes 1 mOsm/kg per mmol/L directly (biochemically equivalent to mg/dL ÷ 18).',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'sodium',
          label: 'Sodium (Na⁺)',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 140',
        ),
        CalculatorInputSpec(
          key: 'glucose',
          label: 'Glucose',
          type: CalculatorInputType.number,
          unitKey: 'glucose_unit',
          unitOptions: ['mg/dL', 'mmol/L'],
          exampleHint: 'e.g. 108 or 6.0',
        ),
        CalculatorInputSpec(
          key: 'bun_urea',
          label: 'BUN / Urea',
          type: CalculatorInputType.number,
          unitKey: 'bun_unit',
          unitOptions: ['BUN (mg/dL)', 'Urea (mmol/L)'],
          exampleHint: 'e.g. 14 or 5.0',
        ),
        CalculatorInputSpec(
          key: 'measured_osm',
          label: 'Measured Osmolality (Optional)',
          type: CalculatorInputType.number,
          unit: 'mOsm/kg',
          required: false,
          exampleHint: 'e.g. 305',
          helperText: 'Enter only to compute Osmolar Gap.',
        ),
      ],
    ),

    // 17. FENa
    CalculatorDefinition(
      id: 'fena',
      number: 17,
      name: 'Fractional Excretion of Sodium (FENa)',
      shortName: 'FENa',
      abbreviation: 'FENa',
      category: CalculatorCategory.electrolytes,
      description:
          'Computes fractional excretion of sodium (%) using matched creatinine units.',
      searchTerms: const [
        'fena',
        'fractional excretion of sodium',
        'prerenal',
        'atn',
        'acute kidney injury',
        'aki',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.elec.fena',
        version: '1.0',
        formulaName: 'Fractional Excretion of Sodium (Espinel, 1976)',
        equationDisplay: 'FENa (%) = [(Urine Na × Serum Cr) / (Serum Na × Urine Cr)] × 100',
        sourceOrganization: 'Espinel CH (JAMA 1976) / KDIGO AKI Guidance',
        citation:
            'Espinel CH. The FENa test. Use in the differential diagnosis of acute renal failure. JAMA. 1976;236(6):579-581.',
        publicationYear: 1976,
        limitations: [
          'Affected by diuretics, CKD, sepsis, contrast nephropathy, myoglobinuria, and sodium intake.',
          'Urine and serum creatinine must share identical units.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'cr_unit',
          label: 'Creatinine Unit (Matching Serum & Urine)',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'mg/dL', label: 'mg/dL'),
            InputOption(value: 'µmol/L', label: 'µmol/L'),
          ],
          defaultOptionValue: 'mg/dL',
        ),
        CalculatorInputSpec(
          key: 'urine_na',
          label: 'Urine Sodium',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 15',
        ),
        CalculatorInputSpec(
          key: 'serum_na',
          label: 'Serum Sodium',
          type: CalculatorInputType.number,
          unit: 'mmol/L',
          exampleHint: 'e.g. 138',
        ),
        CalculatorInputSpec(
          key: 'urine_cr',
          label: 'Urine Creatinine',
          type: CalculatorInputType.number,
          unitKey: 'cr_unit',
          exampleHint: 'e.g. 90',
        ),
        CalculatorInputSpec(
          key: 'serum_cr',
          label: 'Serum Creatinine',
          type: CalculatorInputType.number,
          unitKey: 'cr_unit',
          exampleHint: 'e.g. 2.1',
        ),
      ],
    ),

    // 18. ANC
    CalculatorDefinition(
      id: 'anc',
      number: 18,
      name: 'Absolute Neutrophil Count (ANC)',
      shortName: 'ANC',
      abbreviation: 'ANC',
      category: CalculatorCategory.hematology,
      description:
          'Calculates absolute neutrophil count in cells/µL from WBC, neutrophils, and optional bands.',
      searchTerms: const [
        'anc',
        'absolute neutrophil count',
        'neutropenia',
        'febrile neutropenia',
        'wbc',
        'bands',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.heme.anc',
        version: '1.0',
        formulaName: 'Absolute Neutrophil Count',
        equationDisplay: 'ANC = WBC (cells/µL) × (Neutrophils % + Bands %) / 100',
        sourceOrganization: 'IDSA / ASCO Neutropenia Guidelines',
        citation:
            'Freifeld AG et al. Clinical Practice Guideline for the Use of Antimicrobial Agents in Neutropenic Patients with Cancer. Clin Infect Dis. 2011;52(4):e56-e93.',
        publicationYear: 2011,
        limitations: [
          'Verify whether your automated differential already combines bands into total neutrophils.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'wbc',
          label: 'Total WBC Count',
          type: CalculatorInputType.number,
          unitKey: 'wbc_unit',
          unitOptions: ['×10³/µL', '×10⁹/L'],
          exampleHint: 'e.g. 4.2',
        ),
        CalculatorInputSpec(
          key: 'neutrophils',
          label: 'Neutrophils (Segmented)',
          type: CalculatorInputType.number,
          unit: '%',
          exampleHint: 'e.g. 32',
        ),
        CalculatorInputSpec(
          key: 'bands',
          label: 'Bands (Optional)',
          type: CalculatorInputType.number,
          unit: '%',
          required: false,
          exampleHint: 'e.g. 3',
        ),
      ],
    ),

    // 19. Corrected Reticulocyte Count & RPI
    CalculatorDefinition(
      id: 'reticulocyte',
      number: 19,
      name: 'Corrected Reticulocyte Count & RPI',
      shortName: 'Corrected Retic / RPI',
      abbreviation: 'RPI',
      category: CalculatorCategory.hematology,
      description:
          'Corrects reticulocyte percentage for hematocrit and computes the Reticulocyte Production Index (RPI).',
      searchTerms: const [
        'corrected reticulocyte count',
        'reticulocyte production index',
        'rpi',
        'anemia',
        'hemolysis',
        'marrow response',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.heme.retic_rpi',
        version: '1.0',
        formulaName: 'Corrected Reticulocyte % & Hillman-Finch RPI',
        equationDisplay:
            'Corrected Retic = Retic% × (Hct / Ref Hct) | RPI = Corrected Retic / Maturation Factor',
        sourceOrganization: 'Hillman RS & Finch CA (Hematology Clinical Reference)',
        citation:
            'Hillman RS. Characteristics of marrow production and reticulocyte maturation in normal man in response to anemia. J Clin Invest. 1969;48(3):443-453.',
        publicationYear: 1969,
        limitations: [
          'Intended for anemia assessment; absolute reticulocyte count from automated analyzers should be evaluated alongside RPI.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'retic_pct',
          label: 'Reticulocyte Percentage',
          type: CalculatorInputType.number,
          unit: '%',
          exampleHint: 'e.g. 3.5',
        ),
        CalculatorInputSpec(
          key: 'patient_hct',
          label: 'Patient Hematocrit (Hct)',
          type: CalculatorInputType.number,
          unit: '%',
          exampleHint: 'e.g. 25',
        ),
        CalculatorInputSpec(
          key: 'ref_hct',
          label: 'Reference Normal Hematocrit',
          type: CalculatorInputType.number,
          unit: '%',
          exampleHint: 'e.g. 45 (male) or 40 (female)',
        ),
        CalculatorInputSpec(
          key: 'maturation_mode',
          label: 'Maturation Correction Factor',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(
              value: 'auto',
              label: 'Auto from Hct Table',
              subtitle: '≥40%: 1.0 | 30–39%: 1.5 | 20–29%: 2.0 | <20%: 2.5',
            ),
            InputOption(value: '1.0', label: '1.0 days (Hct ≥40%)'),
            InputOption(value: '1.5', label: '1.5 days (Hct 30–39%)'),
            InputOption(value: '2.0', label: '2.0 days (Hct 20–29%)'),
            InputOption(value: '2.5', label: '2.5 days (Hct <20%)'),
            InputOption(value: 'custom', label: 'Custom factor'),
          ],
          defaultOptionValue: 'auto',
        ),
        CalculatorInputSpec(
          key: 'maturation_factor',
          label: 'Custom Maturation Factor',
          type: CalculatorInputType.number,
          unit: 'days',
          exampleHint: 'e.g. 1.8',
          visibleWhenKey: 'maturation_mode',
          visibleWhenValues: ['custom'],
        ),
      ],
    ),

    // 20. IV Drip Rate
    CalculatorDefinition(
      id: 'iv_drip_rate',
      number: 20,
      name: 'IV Drip Rate Calculator',
      shortName: 'IV Drip Rate',
      abbreviation: 'IV Drip',
      category: CalculatorCategory.medicationInfusion,
      description:
          'Calculates volumetric infusion rate (mL/hr) and tubing drip rate (drops/min).',
      searchTerms: const [
        'iv drip rate',
        'infusion rate',
        'drops per minute',
        'gtt/min',
        'drop factor',
        'ml/hr',
        'tubing',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.infusion.drip_rate',
        version: '1.0',
        formulaName: 'Standard Volumetric & Gravity Drip Rate Equations',
        equationDisplay:
            'mL/hr = Volume / Hours | Drops/min = (Volume × Drop Factor) / Minutes',
        sourceOrganization: 'Infusion Nurses Society (INS) Clinical Standards',
        citation:
            'Infusion Therapy Standards of Practice; standard gravity tubing calibration calculations (10, 15, 20 macrodrip; 60 microdrip gtt/mL).',
        publicationYear: 2024,
        limitations: [
          'Actual delivery depends on equipment, tubing calibration, catheter patency, fluid viscosity, and patient condition.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'volume_ml',
          label: 'Total Fluid Volume',
          type: CalculatorInputType.number,
          unit: 'mL',
          exampleHint: 'e.g. 1000',
        ),
        CalculatorInputSpec(
          key: 'hours',
          label: 'Infusion Hours',
          type: CalculatorInputType.integer,
          unit: 'hr',
          required: false,
          exampleHint: 'e.g. 8',
          helperText: 'Enter hours and/or minutes (total > 0).',
        ),
        CalculatorInputSpec(
          key: 'minutes',
          label: 'Infusion Minutes',
          type: CalculatorInputType.integer,
          unit: 'min',
          required: false,
          exampleHint: 'e.g. 0',
        ),
        CalculatorInputSpec(
          key: 'drop_factor_mode',
          label: 'Tubing Drop Factor',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '10', label: '10'),
            InputOption(value: '15', label: '15'),
            InputOption(value: '20', label: '20'),
            InputOption(value: '60', label: '60'),
            InputOption(value: 'custom', label: 'Custom'),
          ],
          defaultOptionValue: '20',
          helperText: 'Standard values in drops/mL (60 = microdrip).',
        ),
        CalculatorInputSpec(
          key: 'custom_drop_factor',
          label: 'Custom Drop Factor',
          type: CalculatorInputType.number,
          unit: 'drops/mL',
          exampleHint: 'e.g. 12',
          visibleWhenKey: 'drop_factor_mode',
          visibleWhenValues: ['custom'],
        ),
      ],
    ),

    // 21. EDD & Gestational Age (LMP / Naegele's Rule)
    CalculatorDefinition(
      id: 'edd_lmp',
      number: 21,
      name: 'EDD & Gestational Age (LMP)',
      shortName: 'EDD (LMP)',
      abbreviation: 'EDD',
      category: CalculatorCategory.obgyn,
      description:
          'Calculates Estimated Due Date (Naegele\'s rule) and gestational age from Last Menstrual Period.',
      searchTerms: const [
        'edd',
        'estimated due date',
        'naegele',
        'lmp',
        'gestational age',
        'pregnancy dating',
        'obstetrics',
        'gynac',
        'obgyn',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.edd_lmp',
        version: '1.0',
        formulaName: 'Naegele\'s Rule (ACOG Committee Opinion 700)',
        equationDisplay: 'EDD = LMP + 280 days + (Cycle Length − 28 days)',
        sourceOrganization: 'ACOG / AIUM / SMFM',
        citation:
            'Committee Opinion No 700: Methods for Estimating the Due Date. Obstet Gynecol. 2017;129(5):e150-e154.',
        publicationYear: 2017,
        limitations: [
          'First-trimester ultrasound (CRL) is more accurate when discrepancy exceeds ACOG dating thresholds.',
          'Assumes regular ovulatory menstrual cycles and accurate LMP recall.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'lmp_date',
          label: 'Last Menstrual Period (LMP)',
          type: CalculatorInputType.date,
          helperText: 'First day of last normal menstrual period',
        ),
        CalculatorInputSpec(
          key: 'reference_date',
          label: 'Assessment Date (Default: Today)',
          type: CalculatorInputType.date,
          required: false,
          helperText: 'Leave empty to calculate gestational age as of today',
        ),
        CalculatorInputSpec(
          key: 'cycle_length',
          label: 'Menstrual Cycle Length (Optional)',
          type: CalculatorInputType.integer,
          unit: 'days',
          required: false,
          exampleHint: '28 (range 21–45)',
        ),
      ],
    ),

    // 22. EDD & Gestational Age (Ultrasound)
    CalculatorDefinition(
      id: 'edd_usg',
      number: 22,
      name: 'EDD & Gestational Age (Ultrasound)',
      shortName: 'EDD (USG)',
      abbreviation: 'USG EDD',
      category: CalculatorCategory.obgyn,
      description:
          'Computes ultrasound-anchored Estimated Due Date and current gestational age.',
      searchTerms: const [
        'ultrasound edd',
        'crl dating',
        'usg edd',
        'sonography dating',
        'gestational age',
        'obstetrics',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.edd_usg',
        version: '1.0',
        formulaName: 'Ultrasound Biometry Dating (ACOG CO 700)',
        equationDisplay: 'EDD = Scan Date + (280 − GA_at_scan_days)',
        sourceOrganization: 'ACOG / AIUM / SMFM',
        citation:
            'Committee Opinion No 700: Methods for Estimating the Due Date. Obstet Gynecol. 2017;129(5):e150-e154.',
        publicationYear: 2017,
        limitations: [
          'First-trimester CRL (<14w) provides highest accuracy; third-trimester biometry has ±2–3 week variance.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'scan_date',
          label: 'Ultrasound Scan Date',
          type: CalculatorInputType.date,
        ),
        CalculatorInputSpec(
          key: 'scan_weeks',
          label: 'Gestational Age at Scan (Weeks)',
          type: CalculatorInputType.integer,
          unit: 'weeks',
          exampleHint: 'e.g. 12 (4–42)',
        ),
        CalculatorInputSpec(
          key: 'scan_days',
          label: 'Additional Days at Scan (Optional)',
          type: CalculatorInputType.integer,
          unit: 'days',
          required: false,
          exampleHint: 'e.g. 3 (0–6)',
        ),
        CalculatorInputSpec(
          key: 'reference_date',
          label: 'Assessment Date (Default: Today)',
          type: CalculatorInputType.date,
          required: false,
        ),
      ],
    ),

    // 23. Bishop Score
    CalculatorDefinition(
      id: 'bishop_score',
      number: 23,
      name: 'Bishop Score (Cervical Ripeness)',
      shortName: 'Bishop Score',
      abbreviation: 'Bishop',
      category: CalculatorCategory.obgyn,
      description:
          'Evaluates cervical readiness prior to induction of labor using the 5-component Bishop score (0–13).',
      searchTerms: const [
        'bishop score',
        'cervical ripeness',
        'induction of labor',
        'iol',
        'cervix',
        'obstetrics',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.bishop_score',
        version: '1.0',
        formulaName: 'Bishop Pelvic Score (1964)',
        equationDisplay:
            'Total (0–13) = Dilation + Effacement + Station + Consistency + Position',
        sourceOrganization: 'Bishop EH / ACOG Practice Bulletin 107',
        citation:
            'Bishop EH. Pelvic scoring for elective induction. Obstet Gynecol. 1964;24:266-268; ACOG Practice Bulletin No. 107: Induction of Labor.',
        publicationYear: 1964,
        limitations: [
          'Subjective digital cervical assessment; interpret with parity, presentation, and clinical indication.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'dilation',
          label: 'Cervical Dilation',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(value: '0', label: 'Closed (0 pts)'),
            InputOption(value: '1', label: '1–2 cm (1 pt)'),
            InputOption(value: '2', label: '3–4 cm (2 pts)'),
            InputOption(value: '3', label: '≥ 5 cm (3 pts)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'effacement',
          label: 'Cervical Effacement',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(value: '0', label: '0–30% (0 pts)'),
            InputOption(value: '1', label: '40–50% (1 pt)'),
            InputOption(value: '2', label: '60–70% (2 pts)'),
            InputOption(value: '3', label: '≥ 80% (3 pts)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'station',
          label: 'Fetal Station',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(value: '0', label: '-3 (0 pts)'),
            InputOption(value: '1', label: '-2 (1 pt)'),
            InputOption(value: '2', label: '-1 or 0 (2 pts)'),
            InputOption(value: '3', label: '+1 or +2 (3 pts)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'consistency',
          label: 'Cervical Consistency',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '0', label: 'Firm (0)'),
            InputOption(value: '1', label: 'Medium (1)'),
            InputOption(value: '2', label: 'Soft (2)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'position',
          label: 'Cervical Position',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '0', label: 'Posterior (0)'),
            InputOption(value: '1', label: 'Mid (1)'),
            InputOption(value: '2', label: 'Anterior (2)'),
          ],
        ),
      ],
    ),

    // 24. Estimated Fetal Weight (Hadlock IV)
    CalculatorDefinition(
      id: 'efw_hadlock',
      number: 24,
      name: 'Estimated Fetal Weight (Hadlock IV)',
      shortName: 'Fetal Weight (EFW)',
      abbreviation: 'EFW',
      category: CalculatorCategory.obgyn,
      description:
          'Estimates fetal weight in grams and kg from ultrasound biometry (BPD, HC, AC, FL).',
      searchTerms: const [
        'estimated fetal weight',
        'efw',
        'hadlock',
        'fetal biometry',
        'bpd hc ac fl',
        'fgr',
        'macrosomia',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.hadlock_iv',
        version: '1.0',
        formulaName: 'Hadlock 4-Parameter Formula (1985)',
        equationDisplay:
            'log₁₀(EFW) = 1.3596 + 0.0064(HC) + 0.0424(AC) + 0.174(FL) + 0.00061(BPD×AC) − 0.00386(AC×FL)',
        sourceOrganization: 'Hadlock FP et al. (Am J Obstet Gynecol)',
        citation:
            'Hadlock FP, Harrist RB, Sharman RS, Deter RL, Park SK. Estimation of fetal weight with the use of head, body, and femur measurements. Am J Obstet Gynecol. 1985;151(3):333-337.',
        publicationYear: 1985,
        limitations: [
          'Sonographic EFW carries ~±10–15% estimation variance.',
          'Interpret alongside gestational-age-specific growth percentiles.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'bio_unit',
          label: 'Biometry Measurement Unit',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'cm', label: 'cm'),
            InputOption(value: 'mm', label: 'mm'),
          ],
          defaultOptionValue: 'cm',
        ),
        CalculatorInputSpec(
          key: 'bpd',
          label: 'Biparietal Diameter (BPD)',
          type: CalculatorInputType.number,
          unitKey: 'bio_unit',
          exampleHint: 'e.g. 9.2 cm or 92 mm',
        ),
        CalculatorInputSpec(
          key: 'hc',
          label: 'Head Circumference (HC)',
          type: CalculatorInputType.number,
          unitKey: 'bio_unit',
          exampleHint: 'e.g. 32.5 cm or 325 mm',
        ),
        CalculatorInputSpec(
          key: 'ac',
          label: 'Abdominal Circumference (AC)',
          type: CalculatorInputType.number,
          unitKey: 'bio_unit',
          exampleHint: 'e.g. 33.5 cm or 335 mm',
        ),
        CalculatorInputSpec(
          key: 'fl',
          label: 'Femur Length (FL)',
          type: CalculatorInputType.number,
          unitKey: 'bio_unit',
          exampleHint: 'e.g. 7.2 cm or 72 mm',
        ),
      ],
    ),

    // 25. Apgar Score
    CalculatorDefinition(
      id: 'apgar_score',
      number: 25,
      name: 'Apgar Score (Neonatal)',
      shortName: 'Apgar Score',
      abbreviation: 'Apgar',
      category: CalculatorCategory.obgyn,
      description:
          'Standardized 1-minute and 5-minute newborn delivery assessment across 5 physiological signs.',
      searchTerms: const [
        'apgar',
        'newborn assessment',
        'neonatal resuscitation',
        'delivery room',
        'obstetrics',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.apgar',
        version: '1.0',
        formulaName: 'Apgar Neonatal Score (1953) / AAP-ACOG',
        equationDisplay:
            'Total (0–10) = Appearance + Pulse + Grimace + Activity + Respiration',
        sourceOrganization: 'Apgar V (1953) / AAP & ACOG Committee Opinion 644',
        citation:
            'Apgar V. A proposal for a new method of evaluation of the newborn infant. Curr Res Anesth Analg. 1953;32(4):260-267; AAP/ACOG Committee Opinion No. 644 (2015).',
        publicationYear: 2015,
        limitations: [
          'Never delay neonatal resuscitation waiting for the 1-minute Apgar score.',
          'Influenced by prematurity, maternal medications, and inter-observer variability.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'appearance',
          label: 'Appearance (Skin Color)',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(value: '0', label: '0 — Blue / pale all over'),
            InputOption(value: '1', label: '1 — Pink body, blue extremities'),
            InputOption(value: '2', label: '2 — Completely pink'),
          ],
        ),
        CalculatorInputSpec(
          key: 'pulse',
          label: 'Pulse (Heart Rate)',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '0', label: 'Absent (0)'),
            InputOption(value: '1', label: '<100 (1)'),
            InputOption(value: '2', label: '≥100 (2)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'grimace',
          label: 'Grimace (Reflex Irritability)',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(value: '0', label: '0 — No response'),
            InputOption(value: '1', label: '1 — Grimace / weak cry'),
            InputOption(value: '2', label: '2 — Vigorous cry / cough / sneeze'),
          ],
        ),
        CalculatorInputSpec(
          key: 'activity',
          label: 'Activity (Muscle Tone)',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '0', label: 'Limp (0)'),
            InputOption(value: '1', label: 'Flexion (1)'),
            InputOption(value: '2', label: 'Active (2)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'respiration',
          label: 'Respiration',
          type: CalculatorInputType.dropdown,
          options: [
            InputOption(value: '0', label: '0 — Absent'),
            InputOption(value: '1', label: '1 — Slow, irregular, weak cry'),
            InputOption(value: '2', label: '2 — Good, strong cry'),
          ],
        ),
      ],
    ),

    // 26. Beta-hCG Doubling Time
    CalculatorDefinition(
      id: 'hcg_doubling_time',
      number: 26,
      name: 'β-hCG Doubling Time & 48h Change',
      shortName: 'β-hCG Doubling',
      abbreviation: 'β-hCG',
      category: CalculatorCategory.obgyn,
      description:
          'Calculates serial serum β-hCG doubling time (or half-life if declining) and normalized 48-hour percent change.',
      searchTerms: const [
        'beta hcg',
        'hcg doubling time',
        'ectopic pregnancy',
        'pregnancy of unknown location',
        'early pregnancy',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.hcg_doubling',
        version: '1.0',
        formulaName: 'Serial β-hCG Log-Linear Kinetics (ACOG PB 193)',
        equationDisplay:
            'Doubling Time = [Δt × ln(2)] / ln(hCG₂ / hCG₁) | 48h % = [(hCG₂/hCG₁)^(48/Δt) − 1] × 100',
        sourceOrganization: 'ACOG Practice Bulletin 193 / Barnhart KT et al.',
        citation:
            'ACOG Practice Bulletin No. 193: Tubal Ectopic Pregnancy. Obstet Gynecol. 2018;131(3):e91-e103; Barnhart KT et al., Obstet Gynecol 2004 & 2016.',
        publicationYear: 2018,
        limitations: [
          'For hemodynamically stable patients; transvaginal ultrasound takes precedence above discriminatory zone (~3,500 mIU/mL).',
          'Cannot independently exclude ectopic pregnancy without clinical and ultrasound correlation.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'hcg1',
          label: 'Initial Serum β-hCG',
          type: CalculatorInputType.number,
          unit: 'mIU/mL',
          exampleHint: 'e.g. 620',
        ),
        CalculatorInputSpec(
          key: 'hcg2',
          label: 'Repeat Serum β-hCG',
          type: CalculatorInputType.number,
          unit: 'mIU/mL',
          exampleHint: 'e.g. 1240',
        ),
        CalculatorInputSpec(
          key: 'hours',
          label: 'Interval Between Samples',
          type: CalculatorInputType.number,
          unit: 'hours',
          exampleHint: 'e.g. 48',
        ),
      ],
    ),

    // 27. Obstetric Shock Index
    CalculatorDefinition(
      id: 'obstetric_shock_index',
      number: 27,
      name: 'Obstetric Shock Index (OSI)',
      shortName: 'Obstetric Shock Index',
      abbreviation: 'OSI',
      category: CalculatorCategory.obgyn,
      description:
          'Early hemodynamic hemorrhage triage ratio (HR / SBP) validated for obstetric and postpartum assessment.',
      searchTerms: const [
        'obstetric shock index',
        'osi',
        'postpartum hemorrhage',
        'pph',
        'maternal hemorrhage',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.shock_index',
        version: '1.0',
        formulaName: 'Obstetric Shock Index (RCOG / Nathan et al.)',
        equationDisplay: 'OSI = Heart Rate (bpm) / Systolic BP (mmHg)',
        sourceOrganization: 'RCOG Green-top Guideline No. 52 / Nathan HL et al.',
        citation:
            'Nathan HL, El Ayadi A, Hezelgrave NL, et al. Shock index: an effective predictor of outcome in postpartum haemorrhage? BJOG. 2015;122(2):268-275; RCOG Green-top Guideline No. 52.',
        publicationYear: 2015,
        limitations: [
          'Pregnant/postpartum patients compensate until significant blood loss occurs; OSI is an adjunct to clinical assessment.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'hr',
          label: 'Maternal Heart Rate',
          type: CalculatorInputType.number,
          unit: 'bpm',
          exampleHint: 'e.g. 108',
        ),
        CalculatorInputSpec(
          key: 'sbp',
          label: 'Systolic Blood Pressure',
          type: CalculatorInputType.number,
          unit: 'mmHg',
          exampleHint: 'e.g. 95',
        ),
      ],
    ),

    // 28. Risk of Malignancy Index (RMI 1)
    CalculatorDefinition(
      id: 'rmi_ovarian',
      number: 28,
      name: 'Risk of Malignancy Index (RMI 1)',
      shortName: 'Ovarian RMI 1',
      abbreviation: 'RMI',
      category: CalculatorCategory.obgyn,
      description:
          'Triages adnexal/ovarian masses using ultrasound features (U), menopausal status (M), and CA-125.',
      searchTerms: const [
        'rmi',
        'risk of malignancy index',
        'ovarian mass',
        'adnexal mass',
        'ca 125',
        'gynecologic oncology',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.rmi1',
        version: '1.0',
        formulaName: 'Jacobs Risk of Malignancy Index 1 (1990)',
        equationDisplay: 'RMI 1 = U × M × CA-125 (U/mL)',
        sourceOrganization: 'Jacobs I et al. / RCOG Green-top 62 / NICE CG122',
        citation:
            'Jacobs I, Oram D, Fairbanks J, Turner J, Frost C, Grudzinskas JG. A risk of malignancy index incorporating CA 125, ultrasound and menopausal status. Br J Obstet Gynaecol. 1990;97(10):922-929.',
        publicationYear: 1990,
        limitations: [
          'CA-125 may be elevated in benign conditions (endometriosis, fibroids, PID, pregnancy); non-diagnostic without histology.',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'usg_features',
          label: 'Ultrasound Features (Multilocular, Solid, Bilateral, Ascites, Metastases)',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: '0', label: '0 (U=0)'),
            InputOption(value: '1', label: '1 (U=1)'),
            InputOption(value: '3', label: '≥2 (U=3)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'menopause',
          label: 'Menopausal Status',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'pre', label: 'Premenopausal (M=1)'),
            InputOption(value: 'post', label: 'Postmenopausal (M=3)'),
          ],
        ),
        CalculatorInputSpec(
          key: 'ca125',
          label: 'Serum CA-125',
          type: CalculatorInputType.number,
          unit: 'U/mL',
          exampleHint: 'e.g. 85',
        ),
      ],
    ),

    // 29. Pregnancy Weight Gain (IOM / ACOG)
    CalculatorDefinition(
      id: 'pregnancy_weight_gain',
      number: 29,
      name: 'Gestational Weight Gain (IOM)',
      shortName: 'Pregnancy Weight Gain',
      abbreviation: 'GWG',
      category: CalculatorCategory.obgyn,
      description:
          'Evaluates cumulative pregnancy weight gain against IOM/ACOG targets by pre-pregnancy BMI.',
      searchTerms: const [
        'gestational weight gain',
        'pregnancy weight gain',
        'iom guidelines',
        'antenatal nutrition',
        'gwg',
        'gynac',
      ],
      formulaReference: const FormulaReference(
        formulaId: 'vaidya.obgyn.iom_weight_gain',
        version: '2009',
        formulaName: 'IOM / ACOG Gestational Weight Gain Guidelines (2009)',
        equationDisplay:
            'Gain = Current Weight − Pre-pregnancy Weight (Targets by Pre-pregnancy BMI)',
        sourceOrganization: 'Institute of Medicine (IOM) / ACOG CO 548',
        citation:
            'IOM & NRC. Weight Gain During Pregnancy: Reexamining the Guidelines. 2009; ACOG Committee Opinion No. 548 (2013).',
        publicationYear: 2009,
        limitations: [
          'Rapid weight gain may indicate fluid retention/preeclampsia rather than nutritional excess.',
          'IOM twin guidelines lack sufficient data for pre-pregnancy BMI <18.5 kg/m².',
        ],
      ),
      inputs: const [
        CalculatorInputSpec(
          key: 'gestation_type',
          label: 'Gestation Type',
          type: CalculatorInputType.segmented,
          options: [
            InputOption(value: 'singleton', label: 'Singleton'),
            InputOption(value: 'twin', label: 'Twin'),
          ],
          defaultOptionValue: 'singleton',
        ),
        CalculatorInputSpec(
          key: 'pre_weight',
          label: 'Pre-pregnancy Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 58',
        ),
        CalculatorInputSpec(
          key: 'height',
          label: 'Height',
          type: CalculatorInputType.number,
          unit: 'cm',
          exampleHint: 'e.g. 162',
        ),
        CalculatorInputSpec(
          key: 'current_weight',
          label: 'Current Weight',
          type: CalculatorInputType.number,
          unit: 'kg',
          exampleHint: 'e.g. 65',
        ),
        CalculatorInputSpec(
          key: 'ga_weeks',
          label: 'Current Gestational Age',
          type: CalculatorInputType.integer,
          unit: 'weeks',
          exampleHint: 'e.g. 24 (0–42)',
        ),
      ],
    ),
    ...indianHospitalCalculatorDefinitions,
  ]);

  static final Map<String, CalculatorDefinition> _byId = {
    for (final calc in all) calc.id: calc,
  };

  static CalculatorDefinition? findById(String id) => _byId[id];

  static List<CalculatorDefinition> get quickAccess =>
      all.where((c) => c.isQuickAccess).toList(growable: false);

  static List<CalculatorDefinition> byCategory(CalculatorCategory category) =>
      all.where((c) => c.category == category).toList(growable: false);

  static List<CalculatorDefinition> search(String query) {
    if (query.trim().isEmpty) return all;
    return all.where((c) => c.matchesQuery(query)).toList(growable: false);
  }

  /// Pure calculation dispatcher across all 20 calculators.
  static CalculationResult evaluate(
    String calculatorId,
    Map<String, dynamic> inputs,
  ) {
    switch (calculatorId) {
      case 'bmi':
        return GeneralCalculators.calculateBmi(inputs);
      case 'bsa':
        return GeneralCalculators.calculateBsa(inputs);
      case 'ibw':
        return GeneralCalculators.calculateIbw(inputs);
      case 'adjusted_bw':
        return GeneralCalculators.calculateAdjustedBw(inputs);
      case 'bmr':
        return GeneralCalculators.calculateBmr(inputs);
      case 'daily_calories':
        return GeneralCalculators.calculateDailyCalories(inputs);
      case 'daily_fluid':
        return GeneralCalculators.calculateDailyFluid(inputs);
      case 'map':
        return CardiovascularCalculators.calculateMap(inputs);
      case 'pulse_pressure':
        return CardiovascularCalculators.calculatePulsePressure(inputs);
      case 'qtc':
        return CardiovascularCalculators.calculateQtc(inputs);
      case 'crcl':
        return RenalCalculators.calculateCrCl(inputs);
      case 'egfr':
        return RenalCalculators.calculateEgfr(inputs);
      case 'corrected_calcium':
        return ElectrolyteCalculators.calculateCorrectedCalcium(inputs);
      case 'corrected_sodium':
        return ElectrolyteCalculators.calculateCorrectedSodium(inputs);
      case 'anion_gap':
        return ElectrolyteCalculators.calculateAnionGap(inputs);
      case 'serum_osmolality':
        return ElectrolyteCalculators.calculateSerumOsmolality(inputs);
      case 'fena':
        return ElectrolyteCalculators.calculateFena(inputs);
      case 'anc':
        return HematologyCalculators.calculateAnc(inputs);
      case 'reticulocyte':
        return HematologyCalculators.calculateReticulocyte(inputs);
      case 'iv_drip_rate':
        return InfusionCalculators.calculateIvDripRate(inputs);
      case 'edd_lmp':
        return ObgynCalculators.calculateEddLmp(inputs);
      case 'edd_usg':
        return ObgynCalculators.calculateEddUsg(inputs);
      case 'bishop_score':
        return ObgynCalculators.calculateBishopScore(inputs);
      case 'efw_hadlock':
        return ObgynCalculators.calculateEfwHadlock(inputs);
      case 'apgar_score':
        return ObgynCalculators.calculateApgarScore(inputs);
      case 'hcg_doubling_time':
        return ObgynCalculators.calculateHcgDoubling(inputs);
      case 'obstetric_shock_index':
        return ObgynCalculators.calculateObstetricShockIndex(inputs);
      case 'rmi_ovarian':
        return ObgynCalculators.calculateRmiOvarian(inputs);
      case 'pregnancy_weight_gain':
        return ObgynCalculators.calculatePregnancyWeightGain(inputs);
      case 'whr':
        return GeneralCalculators.calculateWhr(inputs);
      case 'mid_parental_height':
        return GeneralCalculators.calculateMidParentalHeight(inputs);
      case 'cha2ds2_vasc':
        return CardiovascularCalculators.calculateCha2ds2Vasc(inputs);
      case 'has_bled':
        return CardiovascularCalculators.calculateHasBled(inputs);
      case 'ldl_friedewald':
        return CardiovascularCalculators.calculateLdlFriedewald(inputs);
      case 'free_water_deficit':
        return ElectrolyteCalculators.calculateFreeWaterDeficit(inputs);
      case 'winters_formula':
        return ElectrolyteCalculators.calculateWintersFormula(inputs);
      case 'infusion_rate_mcg':
        return InfusionCalculators.calculateInfusionRateMcg(inputs);
      case 'corrected_phenytoin':
        return InfusionCalculators.calculateCorrectedPhenytoin(inputs);
      case 'urine_pcr':
        return ObgynCalculators.calculateUrinePcr(inputs);
      case 'gcs':
        return EmergencyCalculators.calculateGcs(inputs);
      case 'parkland_burn':
        return EmergencyCalculators.calculateParklandBurn(inputs);
      case 'qsofa':
        return EmergencyCalculators.calculateQsofa(inputs);
      case 'curb65':
        return EmergencyCalculators.calculateCurb65(inputs);
      case 'wells_dvt':
        return EmergencyCalculators.calculateWellsDvt(inputs);
      case 'pf_ratio':
        return CriticalCareCalculators.calculatePfRatio(inputs);
      case 'aa_gradient':
        return CriticalCareCalculators.calculateAaGradient(inputs);
      case 'heart_score':
        return CriticalCareCalculators.calculateHeartScore(inputs);
      case 'child_pugh':
        return HepatologyCalculators.calculateChildPugh(inputs);
      case 'meld_na':
        return HepatologyCalculators.calculateMeldNa(inputs);
      case 'maddrey_df':
        return HepatologyCalculators.calculateMaddreyDf(inputs);
      case 'fib4':
        return HepatologyCalculators.calculateFib4(inputs);
      case 'schwartz_egfr':
        return PediatricCalculators.calculateSchwartzEgfr(inputs);
      case 'pediatric_dose':
        return PediatricCalculators.calculatePediatricDose(inputs);
      case 'pediatric_bolus':
        return PediatricCalculators.calculatePediatricBolus(inputs);
      default:
        return const CalculationResult.invalid({
          '_calculator': 'Unknown calculator identifier.',
        });
    }
  }
}
