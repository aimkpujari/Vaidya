import 'calculator_category.dart';
import 'calculator_definition.dart';
import 'formula_reference.dart';

/// Additional clinical definitions (#30–#54) covering Indian hospital OPD,
/// Emergency/Trauma, Critical Care/ICU, Hepatology/GI, Cardiology, Infusion,
/// OB-GYN, and Pediatrics & NICU workflows.
const List<CalculatorDefinition> indianHospitalCalculatorDefinitions = [
  // 30. Waist-to-Hip & Waist-to-Height Ratio
  CalculatorDefinition(
    id: 'whr',
    number: 30,
    name: 'Waist-to-Hip & Waist-to-Height Ratio',
    shortName: 'Waist-Hip Ratio',
    abbreviation: 'WHR',
    category: CalculatorCategory.generalHealth,
    description:
        'Evaluates central obesity using WHO Waist-to-Hip Ratio and Waist-to-Height Ratio.',
    searchTerms: [
      'waist hip ratio',
      'whr',
      'central obesity',
      'metabolic syndrome',
      'indian opd',
      'waist height ratio',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.general.whr',
      version: '1.0',
      formulaName: 'WHO Waist-to-Hip & Central Adiposity Thresholds',
      equationDisplay: 'WHR = Waist (cm) / Hip (cm) | WHtR = Waist (cm) / Height (cm)',
      sourceOrganization: 'WHO Expert Consultation (2008)',
      citation:
          'WHO. Waist Circumference and Waist-Hip Ratio: Report of a WHO Expert Consultation. Geneva, 2008.',
      publicationYear: 2008,
      limitations: [
        'Depends on standardized anatomical tape measurement at midpoint between lowest rib and iliac crest.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'sex',
        label: 'Sex Cutoff Reference',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'male', label: 'Male (>0.90)'),
          InputOption(value: 'female', label: 'Female (>0.85)'),
        ],
        defaultOptionValue: 'male',
      ),
      CalculatorInputSpec(
        key: 'waist',
        label: 'Waist Circumference',
        type: CalculatorInputType.number,
        unitOptions: ['cm', 'in'],
        unitKey: 'circ_unit',
        exampleHint: 'e.g. 92 cm',
      ),
      CalculatorInputSpec(
        key: 'hip',
        label: 'Hip Circumference',
        type: CalculatorInputType.number,
        unitOptions: ['cm', 'in'],
        unitKey: 'circ_unit',
        exampleHint: 'e.g. 98 cm',
      ),
      CalculatorInputSpec(
        key: 'height',
        label: 'Height (Optional, for WHtR)',
        type: CalculatorInputType.number,
        unit: 'cm',
        required: false,
        exampleHint: 'e.g. 170',
      ),
    ],
  ),

  // 31. Mid-Parental Target Height
  CalculatorDefinition(
    id: 'mid_parental_height',
    number: 31,
    name: 'Mid-Parental Target Height',
    shortName: 'Target Height',
    abbreviation: 'MPH',
    category: CalculatorCategory.generalHealth,
    description:
        'Estimates child\'s genetic adult target height and 3rd–97th percentile span from parental heights.',
    searchTerms: [
      'mid parental height',
      'target height',
      'tanner height',
      'iap growth',
      'pediatric endocrinology',
      'short stature',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.general.mph',
      version: '1.0',
      formulaName: 'Tanner / IAP Mid-Parental Height Method',
      equationDisplay:
          'Boy = (Father + Mother + 13) / 2 | Girl = (Father + Mother − 13) / 2',
      sourceOrganization: 'Tanner JM / Indian Academy of Pediatrics (IAP)',
      citation:
          'Tanner JM et al., J Pediatr 1970; Khadilkar V et al. Indian Academy of Pediatrics Growth Charts Consensus. Indian Pediatr. 2015;52:47-55.',
      publicationYear: 2015,
      limitations: [
        'Assumes normal parental stature free of chronic systemic or skeletal conditions.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'child_sex',
        label: 'Child\'s Sex',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'male', label: 'Boy (+13 cm)'),
          InputOption(value: 'female', label: 'Girl (−13 cm)'),
        ],
        defaultOptionValue: 'male',
      ),
      CalculatorInputSpec(
        key: 'father_height',
        label: 'Father\'s Height',
        type: CalculatorInputType.number,
        unit: 'cm',
        exampleHint: 'e.g. 174',
      ),
      CalculatorInputSpec(
        key: 'mother_height',
        label: 'Mother\'s Height',
        type: CalculatorInputType.number,
        unit: 'cm',
        exampleHint: 'e.g. 158',
      ),
    ],
  ),

  // 32. CHA2DS2-VASc
  CalculatorDefinition(
    id: 'cha2ds2_vasc',
    number: 32,
    name: 'CHA₂DS₂-VASc Score (AF Stroke Risk)',
    shortName: 'CHA₂DS₂-VASc',
    abbreviation: 'CHA₂DS₂',
    category: CalculatorCategory.cardiovascular,
    description:
        'Stratifies ischemic stroke risk in non-valvular atrial fibrillation.',
    searchTerms: [
      'cha2ds2 vasc',
      'atrial fibrillation',
      'af stroke risk',
      'anticoagulation',
      'cardiology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.cv.cha2ds2_vasc',
      version: '1.0',
      formulaName: 'CHA₂DS₂-VASc Score (Lip GYH et al., Chest 2010)',
      equationDisplay: 'C(1) + H(1) + A₂(2) + D(1) + S₂(2) + V(1) + A(1) + Sc(1)',
      sourceOrganization: 'ESC / AHA / ACC / HRS AF Guidelines',
      citation:
          'Lip GYH et al. Refining clinical risk stratification for predicting stroke and thromboembolism in atrial fibrillation. Chest. 2010;137(2):263-272.',
      publicationYear: 2010,
      limitations: [
        'Does not replace individualized bleeding assessment (HAS-BLED) or apply to moderate-to-severe mitral stenosis / mechanical valves.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'age_band',
        label: 'Age Band',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '<65', label: '<65 (0)'),
          InputOption(value: '65-74', label: '65–74 (+1)'),
          InputOption(value: '>=75', label: '≥75 (+2)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'sex',
        label: 'Sex Category',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'male', label: 'Male (0)'),
          InputOption(value: 'female', label: 'Female (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'chf',
        label: 'CHF / LV Dysfunction (+1)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'htn',
        label: 'Hypertension (+1)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'diabetes',
        label: 'Diabetes Mellitus (+1)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'stroke',
        label: 'Prior Stroke / TIA / Thromboembolism (+2)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+2)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'vascular',
        label: 'Vascular Disease (MI, PAD, Aortic Plaque) (+1)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
    ],
  ),

  // 33. HAS-BLED
  CalculatorDefinition(
    id: 'has_bled',
    number: 33,
    name: 'HAS-BLED Bleeding Risk Score',
    shortName: 'HAS-BLED',
    abbreviation: 'HAS-BLED',
    category: CalculatorCategory.cardiovascular,
    description:
        'Identifies bleeding risk factors and modifiable risks during anticoagulation.',
    searchTerms: [
      'has bled',
      'bleeding risk',
      'atrial fibrillation',
      'anticoagulation bleeding',
      'cardiology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.cv.has_bled',
      version: '1.0',
      formulaName: 'HAS-BLED Score (Pisters R et al., Chest 2010)',
      equationDisplay: 'Sum of 9 clinical risk factors (0–9)',
      sourceOrganization: 'Pisters R et al. / ESC Guidelines',
      citation:
          'Pisters R, Lane DA, Nieuwlaat R, et al. A novel user-friendly score (HAS-BLED) to assess 1-year risk of major bleeding. Chest. 2010;138(5):1093-1100.',
      publicationYear: 2010,
      limitations: [
        'A score ≥3 identifies modifiable bleeding risk factors and closer follow-up—it is NOT an automatic contraindication to anticoagulation.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'htn',
        label: 'Hypertension (Uncontrolled SBP >160)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'renal',
        label: 'Abnormal Renal Function (Dialysis/Transplant/SCr >2.26)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'liver',
        label: 'Abnormal Liver Function (Cirrhosis / Bili >2× + AST/ALT >3×)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'stroke',
        label: 'Prior Stroke',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'bleeding',
        label: 'Prior Major Bleeding or Predisposition',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'labile_inr',
        label: 'Labile INR (TTR <60% on Warfarin/Acitrom)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'elderly',
        label: 'Elderly (Age >65 years)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'drugs',
        label: 'Drugs (Antiplatelets / NSAIDs)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'alcohol',
        label: 'Alcohol Excess (≥8 drinks/week)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
    ],
  ),

  // 34. Friedewald LDL Cholesterol
  CalculatorDefinition(
    id: 'ldl_friedewald',
    number: 34,
    name: 'LDL Cholesterol (Friedewald)',
    shortName: 'LDL Cholesterol',
    abbreviation: 'LDL-C',
    category: CalculatorCategory.cardiovascular,
    description:
        'Calculates LDL-C and Non-HDL-C from a fasting lipid profile (valid when TG <400 mg/dL).',
    searchTerms: [
      'ldl cholesterol',
      'friedewald',
      'lipid profile',
      'non hdl',
      'vldl',
      'cardiology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.cv.ldl_friedewald',
      version: '1.0',
      formulaName: 'Friedewald Formula (Clin Chem 1972)',
      equationDisplay: 'LDL-C = TC − HDL-C − (Triglycerides / 5)',
      sourceOrganization: 'Friedewald WT et al. / CSI / ACC-AHA',
      citation:
          'Friedewald WT, Levy RI, Fredrickson DS. Estimation of the concentration of low-density lipoprotein cholesterol in plasma. Clin Chem. 1972;18(6):499-502.',
      publicationYear: 1972,
      limitations: [
        'Invalid at Triglycerides ≥400 mg/dL; requires fasting sample and may underestimate LDL-C when LDL <70 mg/dL.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'tc',
        label: 'Total Cholesterol',
        type: CalculatorInputType.number,
        unitOptions: ['mg/dL', 'mmol/L'],
        unitKey: 'lipid_unit',
        exampleHint: 'e.g. 210',
      ),
      CalculatorInputSpec(
        key: 'hdl',
        label: 'HDL Cholesterol',
        type: CalculatorInputType.number,
        unitOptions: ['mg/dL', 'mmol/L'],
        unitKey: 'lipid_unit',
        exampleHint: 'e.g. 42',
      ),
      CalculatorInputSpec(
        key: 'tg',
        label: 'Triglycerides (< 400 mg/dL or < 4.5 mmol/L)',
        type: CalculatorInputType.number,
        unitOptions: ['mg/dL', 'mmol/L'],
        unitKey: 'lipid_unit',
        exampleHint: 'e.g. 165',
      ),
    ],
  ),

  // 35. Free Water Deficit
  CalculatorDefinition(
    id: 'free_water_deficit',
    number: 35,
    name: 'Free Water Deficit (Hypernatremia)',
    shortName: 'Water Deficit',
    abbreviation: 'FWD',
    category: CalculatorCategory.electrolytes,
    description:
        'Estimates cumulative free water deficit in hypernatremia with safe 24h correction rate warnings.',
    searchTerms: [
      'free water deficit',
      'hypernatremia',
      'tbw',
      'sodium correction',
      'icu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.elec.free_water_deficit',
      version: '1.0',
      formulaName: 'Adrogué-Madias Free Water Deficit Equation',
      equationDisplay: 'Deficit (L) = TBW × [(Measured Na / Target Na) − 1]',
      sourceOrganization: 'Adrogué HJ & Madias NE (NEJM 2000)',
      citation:
          'Adrogué HJ, Madias NE. Hypernatremia. N Engl J Med. 2000;342(20):1493-1499.',
      publicationYear: 2000,
      limitations: [
        'Does not account for ongoing insensible, urinary, or GI losses; chronic hypernatremia must be corrected slowly (≤8–10 mmol/L/24h).',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'tbw_factor',
        label: 'Patient Total Body Water (TBW) Factor',
        type: CalculatorInputType.dropdown,
        options: [
          InputOption(value: '0.6', label: '0.60 — Adult Male / Child'),
          InputOption(
            value: '0.5',
            label: '0.50 — Adult Female / Elderly Male',
          ),
          InputOption(value: '0.45', label: '0.45 — Elderly Female'),
        ],
        defaultOptionValue: '0.6',
      ),
      CalculatorInputSpec(
        key: 'weight',
        label: 'Body Weight',
        type: CalculatorInputType.number,
        unit: 'kg',
        exampleHint: 'e.g. 68',
      ),
      CalculatorInputSpec(
        key: 'sodium',
        label: 'Measured Serum Sodium',
        type: CalculatorInputType.number,
        unit: 'mmol/L',
        exampleHint: 'e.g. 158',
      ),
      CalculatorInputSpec(
        key: 'target_na',
        label: 'Target Sodium (Optional, default 140)',
        type: CalculatorInputType.number,
        unit: 'mmol/L',
        required: false,
        exampleHint: '140',
      ),
    ],
  ),

  // 36. Winter's Formula
  CalculatorDefinition(
    id: 'winters_formula',
    number: 36,
    name: 'Winter\'s Formula (ABG Compensation)',
    shortName: 'Winter\'s Formula',
    abbreviation: 'Winter\'s',
    category: CalculatorCategory.electrolytes,
    description:
        'Calculates expected PaCO₂ compensation in metabolic acidosis to detect mixed acid-base disorders.',
    searchTerms: [
      'winters formula',
      'expected pco2',
      'abg',
      'metabolic acidosis',
      'respiratory compensation',
      'icu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.elec.winters',
      version: '1.0',
      formulaName: 'Winter\'s Formula (Albert et al., Ann Intern Med 1967)',
      equationDisplay: 'Expected PaCO₂ = (1.5 × HCO₃⁻) + 8 ± 2 mmHg',
      sourceOrganization: 'Albert MS, Dell RB, Winters RW (1967)',
      citation:
          'Albert MS, Dell RB, Winters RW. Quantitative displacement of acid-base equilibrium in metabolic acidosis. Ann Intern Med. 1967;66(2):312-322.',
      publicationYear: 1967,
      limitations: [
        'Applies only to simple metabolic acidosis; interpret alongside full ABG pH, anion gap, and clinical history.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'bicarbonate',
        label: 'Serum / ABG Bicarbonate (HCO₃⁻)',
        type: CalculatorInputType.number,
        unit: 'mmol/L',
        exampleHint: 'e.g. 14',
      ),
      CalculatorInputSpec(
        key: 'actual_pco2',
        label: 'Measured ABG PaCO₂ (Optional)',
        type: CalculatorInputType.number,
        unit: 'mmHg',
        required: false,
        exampleHint: 'e.g. 29',
        helperText: 'Optional: checks if measured PaCO₂ matches expected compensation.',
      ),
    ],
  ),

  // 37. Weight-Based Infusion Rate (mcg/kg/min -> mL/hr)
  CalculatorDefinition(
    id: 'infusion_rate_mcg',
    number: 37,
    name: 'Vasopressor Infusion Rate (mcg/kg/min)',
    shortName: 'Infusion Rate',
    abbreviation: 'mcg/kg/m',
    category: CalculatorCategory.medicationInfusion,
    description:
        'Converts weight-based ICU infusion dose (mcg/kg/min) to syringe/infusion pump rate (mL/hr).',
    searchTerms: [
      'vasopressor infusion',
      'noradrenaline rate',
      'dopamine rate',
      'dobutamine',
      'mcg/kg/min',
      'ml/hr',
      'syringe pump',
      'icu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.infusion.mcg_kg_min',
      version: '1.0',
      formulaName: 'Standard Weight-Based Infusion Pump Conversion',
      equationDisplay:
          'Rate (mL/hr) = (Dose mcg/kg/min × Weight × 60) / [(Drug mg × 1000) / Volume mL]',
      sourceOrganization: 'Infusion Therapy & ICU Medication Safety Standards',
      citation:
          'Standard dimensional-analysis pump conversion; verify institutional dilution & high-alert double-check policies.',
      publicationYear: 2024,
      limitations: [
        'Verify drug concentration, syringe dilution, and weight units independently before pump programming.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'drug_mg',
        label: 'Total Drug Mass in Syringe / Bag',
        type: CalculatorInputType.number,
        unit: 'mg',
        exampleHint: 'e.g. 4 (noradrenaline) or 200 (dopamine)',
      ),
      CalculatorInputSpec(
        key: 'diluent_ml',
        label: 'Total Solution Volume',
        type: CalculatorInputType.number,
        unit: 'mL',
        exampleHint: 'e.g. 50',
      ),
      CalculatorInputSpec(
        key: 'weight',
        label: 'Patient Weight',
        type: CalculatorInputType.number,
        unit: 'kg',
        exampleHint: 'e.g. 65',
      ),
      CalculatorInputSpec(
        key: 'dose_mcg_kg_min',
        label: 'Target Dose Rate',
        type: CalculatorInputType.number,
        unit: 'mcg/kg/min',
        exampleHint: 'e.g. 0.1',
      ),
    ],
  ),

  // 38. Corrected Phenytoin (Winter-Tozer)
  CalculatorDefinition(
    id: 'corrected_phenytoin',
    number: 38,
    name: 'Corrected Phenytoin (Winter-Tozer)',
    shortName: 'Corrected Phenytoin',
    abbreviation: 'Corr PHT',
    category: CalculatorCategory.medicationInfusion,
    description:
        'Adjusts total serum phenytoin for hypoalbuminemia and severe renal impairment.',
    searchTerms: [
      'corrected phenytoin',
      'winter tozer',
      'phenytoin level',
      'albumin',
      'seizure',
      'neurology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.infusion.winter_tozer',
      version: '1.0',
      formulaName: 'Winter-Tozer Equation (1976)',
      equationDisplay: 'Corrected Phenytoin = Measured / [(0.2 or 0.1 × Albumin) + 0.1]',
      sourceOrganization: 'Winter ME & Tozer TN (Clinical Pharmacokinetics)',
      citation:
          'Winter ME, Tozer TN. Phenytoin. In: Applied Pharmacokinetics. 1986; Sheiner LB & Tozer TN.',
      publicationYear: 1986,
      limitations: [
        'Direct free phenytoin level (~1–2 mcg/mL) is preferred in ICU, critical illness, pregnancy, or drug interactions.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'phenytoin',
        label: 'Measured Total Phenytoin',
        type: CalculatorInputType.number,
        unit: 'mcg/mL',
        exampleHint: 'e.g. 8.5',
      ),
      CalculatorInputSpec(
        key: 'albumin',
        label: 'Serum Albumin',
        type: CalculatorInputType.number,
        unitOptions: ['g/dL', 'g/L'],
        unitKey: 'albumin_unit',
        exampleHint: 'e.g. 2.2 g/dL (or 22 g/L)',
      ),
      CalculatorInputSpec(
        key: 'renal_status',
        label: 'Renal Function',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'normal', label: 'CrCl ≥ 20 (0.2)'),
          InputOption(value: 'esrd', label: 'ESRD / CrCl < 20 (0.1)'),
        ],
        defaultOptionValue: 'normal',
      ),
    ],
  ),

  // 39. Urine Protein-to-Creatinine Ratio (UPCR)
  CalculatorDefinition(
    id: 'urine_pcr',
    number: 39,
    name: 'Urine Protein-to-Creatinine Ratio (UPCR)',
    shortName: 'Urine PCR',
    abbreviation: 'UPCR',
    category: CalculatorCategory.obgyn,
    description:
        'Quantifies spot proteinuria (mg/mg & mg/mmol) for preeclampsia and renal evaluation.',
    searchTerms: [
      'urine pcr',
      'protein creatinine ratio',
      'upcr',
      'preeclampsia',
      'proteinuria',
      'obgyn',
      'renal',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.obgyn.upcr',
      version: '1.0',
      formulaName: 'Spot Urine Protein-to-Creatinine Ratio (ACOG PB 222)',
      equationDisplay: 'UPCR (mg/mg) = Urine Protein (mg/dL) / Urine Creatinine (mg/dL)',
      sourceOrganization: 'ACOG Practice Bulletin 222 / ISSHP / KDIGO',
      citation:
          'ACOG Practice Bulletin No. 222: Gestational Hypertension and Preeclampsia. Obstet Gynecol. 2020;135(6):e237-e260.',
      publicationYear: 2020,
      limitations: [
        'False positives occur in UTI, fever, or sample contamination; preeclampsia can occur without proteinuria if severe features are present.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'urine_protein',
        label: 'Spot Urine Protein',
        type: CalculatorInputType.number,
        unit: 'mg/dL',
        exampleHint: 'e.g. 45',
      ),
      CalculatorInputSpec(
        key: 'urine_creatinine',
        label: 'Spot Urine Creatinine',
        type: CalculatorInputType.number,
        unit: 'mg/dL',
        exampleHint: 'e.g. 90',
      ),
    ],
  ),

  // 40. Glasgow Coma Scale (GCS)
  CalculatorDefinition(
    id: 'gcs',
    number: 40,
    name: 'Glasgow Coma Scale (GCS)',
    shortName: 'GCS Score',
    abbreviation: 'GCS',
    category: CalculatorCategory.emergency,
    description:
        'Standardized 3–15 consciousness assessment across Eye, Verbal, and Motor responses.',
    searchTerms: [
      'glasgow coma scale',
      'gcs',
      'trauma',
      'tbi',
      'coma',
      'casualty',
      'emergency',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.em.gcs',
      version: '1.0',
      formulaName: 'Glasgow Coma Scale (Teasdale & Jennett, Lancet 1974)',
      equationDisplay: 'GCS = Eye (1–4) + Verbal (1–5) + Motor (1–6)',
      sourceOrganization: 'Teasdale G & Jennett B / ATLS',
      citation:
          'Teasdale G, Jennett B. Assessment of coma and impaired consciousness. Lancet. 1974;2(7872):81-84.',
      publicationYear: 1974,
      limitations: [
        'Intubated, sedated, or aphasic patients require documenting untestable components separately.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'eye',
        label: 'Eye Opening (E)',
        type: CalculatorInputType.dropdown,
        options: [
          InputOption(value: '4', label: '4 — Spontaneous'),
          InputOption(value: '3', label: '3 — To verbal command / speech'),
          InputOption(value: '2', label: '2 — To pressure / pain'),
          InputOption(value: '1', label: '1 — None'),
          InputOption(value: 'nt', label: 'NT — Not Testable (edema / unable to open)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'verbal',
        label: 'Verbal Response (V)',
        type: CalculatorInputType.dropdown,
        options: [
          InputOption(value: '5', label: '5 — Oriented'),
          InputOption(value: '4', label: '4 — Confused'),
          InputOption(value: '3', label: '3 — Inappropriate words'),
          InputOption(value: '2', label: '2 — Incomprehensible sounds'),
          InputOption(value: '1', label: '1 — None'),
          InputOption(value: 'nt', label: 'NT — Not Testable (Intubated / Tracheostomy)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'motor',
        label: 'Motor Response (M)',
        type: CalculatorInputType.dropdown,
        options: [
          InputOption(value: '6', label: '6 — Obeys commands'),
          InputOption(value: '5', label: '5 — Localizes pain'),
          InputOption(value: '4', label: '4 — Normal flexion (withdrawal)'),
          InputOption(value: '3', label: '3 — Abnormal flexion (decorticate)'),
          InputOption(value: '2', label: '2 — Extension (decerebrate)'),
          InputOption(value: '1', label: '1 — None'),
          InputOption(value: 'nt', label: 'NT — Not Testable (Paralysis / Sedation)'),
        ],
      ),
    ],
  ),

  // 41. Parkland Burn Formula
  CalculatorDefinition(
    id: 'parkland_burn',
    number: 41,
    name: 'Parkland Burn Resuscitation',
    shortName: 'Parkland Burn',
    abbreviation: 'Burn',
    category: CalculatorCategory.emergency,
    description:
        'Estimates 24-hour crystalloid resuscitation volume (first 8h & next 16h rates) in major thermal burns.',
    searchTerms: [
      'parkland formula',
      'burn resuscitation',
      'tbsa',
      'burns',
      'ringer lactate',
      'casualty',
      'trauma',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.em.parkland',
      version: '1.0',
      formulaName: 'Parkland Burn Formula (Baxter & Shires 1968 / ATLS)',
      equationDisplay: '24h LR (mL) = 4 × Weight (kg) × %TBSA (2nd/3rd degree)',
      sourceOrganization: 'American Burn Association / ATLS',
      citation:
          'Baxter CR, Shires T. Physiological response to crystalloid resuscitation of severe burns. Ann N Y Acad Sci. 1968;150(3):874-894; ATLS 10th ed.',
      publicationYear: 1968,
      limitations: [
        'Starting estimate ONLY—titrate hourly rate to target urine output (0.5 mL/kg/hr adults; 1.0 mL/kg/hr children <30 kg).',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'weight',
        label: 'Patient Weight',
        type: CalculatorInputType.number,
        unit: 'kg',
        exampleHint: 'e.g. 60',
      ),
      CalculatorInputSpec(
        key: 'tbsa',
        label: 'Burn Area (%TBSA, 2nd & 3rd degree)',
        type: CalculatorInputType.number,
        unit: '%',
        exampleHint: 'e.g. 35',
      ),
      CalculatorInputSpec(
        key: 'hours_since_burn',
        label: 'Hours Elapsed Since Burn (Optional)',
        type: CalculatorInputType.number,
        unit: 'hr',
        required: false,
        exampleHint: 'e.g. 2 (default 0)',
      ),
      CalculatorInputSpec(
        key: 'fluids_given',
        label: 'Pre-hospital Fluids Already Given (Optional)',
        type: CalculatorInputType.number,
        unit: 'mL',
        required: false,
        exampleHint: 'e.g. 500 (default 0)',
      ),
    ],
  ),

  // 42. qSOFA
  CalculatorDefinition(
    id: 'qsofa',
    number: 42,
    name: 'qSOFA (Quick SOFA Sepsis Prompt)',
    shortName: 'qSOFA',
    abbreviation: 'qSOFA',
    category: CalculatorCategory.emergency,
    description:
        'Bedside 3-point screening prompt for higher mortality risk in suspected infection.',
    searchTerms: [
      'qsofa',
      'sepsis',
      'sepsis 3',
      'quick sofa',
      'casualty',
      'emergency',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.em.qsofa',
      version: '2016',
      formulaName: 'Sepsis-3 Quick SOFA (Singer M et al., JAMA 2016)',
      equationDisplay: 'qSOFA = (RR ≥ 22) + (GCS < 15) + (SBP ≤ 100)',
      sourceOrganization: 'Sepsis-3 Task Force / Surviving Sepsis Campaign',
      citation:
          'Singer M et al. The Third International Consensus Definitions for Sepsis and Septic Shock (Sepsis-3). JAMA. 2016;315(8):801-810.',
      publicationYear: 2016,
      limitations: [
        'Screening prompt only with modest sensitivity—do not use qSOFA alone to rule out sepsis or delay antimicrobials.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'rr',
        label: 'Respiratory Rate ≥ 22 breaths/min',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'mentation',
        label: 'Altered Mentation (GCS < 15)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'sbp',
        label: 'Systolic BP ≤ 100 mmHg',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
    ],
  ),

  // 43. CURB-65
  CalculatorDefinition(
    id: 'curb65',
    number: 43,
    name: 'CURB-65 Pneumonia Severity Score',
    shortName: 'CURB-65',
    abbreviation: 'CURB-65',
    category: CalculatorCategory.emergency,
    description:
        'Stratifies community-acquired pneumonia (CAP) severity to support disposition decisions.',
    searchTerms: [
      'curb 65',
      'pneumonia',
      'cap',
      'respiratory',
      'casualty',
      'ward vs icu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.em.curb65',
      version: '1.0',
      formulaName: 'CURB-65 Score (Lim WS et al., Thorax 2003)',
      equationDisplay: 'Confusion + Urea>7 + RR≥30 + BP(<90/≤60) + Age≥65',
      sourceOrganization: 'British Thoracic Society (BTS) / NICE CG191',
      citation:
          'Lim WS et al. Defining community acquired pneumonia severity on presentation to hospital. Thorax. 2003;58(5):377-382.',
      publicationYear: 2003,
      limitations: [
        'Does not capture hypoxemia (SpO₂), multilobar involvement, or social/frailty barriers.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'confusion',
        label: 'New-onset Confusion',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'urea',
        label: 'Urea > 7 mmol/L (BUN > 19 mg/dL / Urea > 42 mg/dL)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'rr',
        label: 'Respiratory Rate ≥ 30 /min',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'bp',
        label: 'SBP < 90 or DBP ≤ 60 mmHg',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'age',
        label: 'Age ≥ 65 years',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
    ],
  ),

  // 44. Wells Criteria for DVT
  CalculatorDefinition(
    id: 'wells_dvt',
    number: 44,
    name: 'Wells Criteria for DVT',
    shortName: 'Wells DVT',
    abbreviation: 'Wells',
    category: CalculatorCategory.emergency,
    description:
        'Pre-test clinical probability score for deep vein thrombosis.',
    searchTerms: [
      'wells score',
      'dvt',
      'deep vein thrombosis',
      'vte',
      'd dimer',
      'emergency',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.em.wells_dvt',
      version: '1.0',
      formulaName: 'Wells Clinical Model for DVT (NEJM 2003)',
      equationDisplay: 'Sum of 9 positive features (+1 each) − 2 (if alternative dx likely)',
      sourceOrganization: 'Wells PS et al. / NICE NG158',
      citation:
          'Wells PS et al. Evaluation of D-dimer in the diagnosis of suspected deep-vein thrombosis. N Engl J Med. 2003;349(13):1227-1235.',
      publicationYear: 2003,
      limitations: [
        'Primarily validated in outpatient settings; reduced accuracy in hospitalized patients and pregnancy.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'cancer',
        label: 'Active cancer (treatment ≤6 mo or palliative)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'paralysis',
        label: 'Paralysis, paresis, or recent leg plaster immobilization',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'bedridden',
        label: 'Bedridden >3 days or major surgery within 12 weeks',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'tenderness',
        label: 'Localized tenderness along deep venous system',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'swelling',
        label: 'Entire leg swollen',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'calf',
        label: 'Calf swelling ≥ 3 cm larger than asymptomatic side',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'pitting',
        label: 'Pitting edema confined to symptomatic leg',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'collateral',
        label: 'Collateral superficial veins (non-varicose)',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'previous_dvt',
        label: 'Previously documented DVT',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (+1)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'alternative_dx',
        label: 'Alternative diagnosis at least as likely as DVT',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (−2)'),
        ],
      ),
    ],
  ),

  // 45. PaO2 / FiO2 Ratio
  CalculatorDefinition(
    id: 'pf_ratio',
    number: 45,
    name: 'PaO₂ / FiO₂ Ratio (P/F Ratio)',
    shortName: 'P/F Ratio',
    abbreviation: 'P/F',
    category: CalculatorCategory.criticalCare,
    description:
        'Calculates arterial oxygenation index (PaO₂ / FiO₂) for ICU respiratory & Berlin ARDS assessment.',
    searchTerms: [
      'pf ratio',
      'pao2 fio2',
      'ards',
      'berlin definition',
      'abg',
      'ventilator',
      'icu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.icu.pf_ratio',
      version: '1.0',
      formulaName: 'PaO₂/FiO₂ Oxygenation Index (Berlin ARDS 2012)',
      equationDisplay: 'P/F Ratio = PaO₂ (mmHg) / FiO₂ (0.21–1.00)',
      sourceOrganization: 'ARDS Definition Task Force (JAMA 2012)',
      citation:
          'Ranieri VM et al. Acute respiratory distress syndrome: the Berlin Definition. JAMA. 2012;307(23):2526-2533.',
      publicationYear: 2012,
      limitations: [
        'Berlin ARDS classification requires PEEP/CPAP ≥5 cmH₂O and radiographic/timing criteria.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'pao2',
        label: 'Arterial PaO₂',
        type: CalculatorInputType.number,
        unit: 'mmHg',
        exampleHint: 'e.g. 75',
      ),
      CalculatorInputSpec(
        key: 'fio2',
        label: 'Inspired Oxygen (FiO₂)',
        type: CalculatorInputType.number,
        unitKey: 'fio2_unit',
        unitOptions: ['%', 'fraction'],
        exampleHint: 'e.g. 50 (%) or 0.50',
      ),
    ],
  ),

  // 46. A-a Oxygen Gradient
  CalculatorDefinition(
    id: 'aa_gradient',
    number: 46,
    name: 'Alveolar-Arterial (A-a) O₂ Gradient',
    shortName: 'A-a Gradient',
    abbreviation: 'A-a',
    category: CalculatorCategory.criticalCare,
    description:
        'Computes PAO₂ − PaO₂ on ABG and compares against age-adjusted room-air upper limit.',
    searchTerms: [
      'a-a gradient',
      'alveolar arterial oxygen gradient',
      'abg',
      'hypoxemia',
      'vq mismatch',
      'icu',
      'pulmonology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.icu.aa_gradient',
      version: '1.0',
      formulaName: 'Alveolar Gas & A-a Gradient Equation',
      equationDisplay: 'PAO₂ = FiO₂×(Patm−47) − PaCO₂/0.8 | A-a = PAO₂ − PaO₂',
      sourceOrganization: 'Standard Respiratory Physiology / ATS',
      citation:
          'Standard alveolar gas equation (RQ = 0.8, PH₂O = 47 mmHg at 37°C); expected room-air upper limit ≈ Age/4 + 4.',
      publicationYear: 1990,
      limitations: [
        'Age-adjusted normal formula (Age/4 + 4) is validated at room air (FiO₂ 0.21) and increases on supplemental oxygen.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'age',
        label: 'Patient Age',
        type: CalculatorInputType.integer,
        unit: 'years',
        exampleHint: 'e.g. 52',
      ),
      CalculatorInputSpec(
        key: 'pao2',
        label: 'Arterial PaO₂',
        type: CalculatorInputType.number,
        unit: 'mmHg',
        exampleHint: 'e.g. 68',
      ),
      CalculatorInputSpec(
        key: 'paco2',
        label: 'Arterial PaCO₂',
        type: CalculatorInputType.number,
        unit: 'mmHg',
        exampleHint: 'e.g. 38',
      ),
      CalculatorInputSpec(
        key: 'fio2',
        label: 'Inspired Oxygen (FiO₂)',
        type: CalculatorInputType.number,
        unitKey: 'fio2_unit',
        unitOptions: ['%', 'fraction'],
        exampleHint: 'e.g. 21 (%) or 0.21',
      ),
      CalculatorInputSpec(
        key: 'patm',
        label: 'Barometric Pressure (Optional, default 760)',
        type: CalculatorInputType.number,
        unit: 'mmHg',
        required: false,
        exampleHint: '760 (sea level)',
      ),
    ],
  ),

  // 47. HEART Score
  CalculatorDefinition(
    id: 'heart_score',
    number: 47,
    name: 'HEART Score (Chest Pain ER Triage)',
    shortName: 'HEART Score',
    abbreviation: 'HEART',
    category: CalculatorCategory.criticalCare,
    description:
        'Stratifies 6-week MACE risk in Emergency Department chest pain across 5 components.',
    searchTerms: [
      'heart score',
      'chest pain',
      'acs',
      'mace',
      'troponin',
      'emergency',
      'cardiology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.icu.heart_score',
      version: '1.0',
      formulaName: 'HEART Score (Six AJ et al., Neth Heart J 2008)',
      equationDisplay: 'HEART = History + ECG + Age + Risk Factors + Troponin (0–10)',
      sourceOrganization: 'Six AJ et al. / AHA-ACC Chest Pain Guideline',
      citation:
          'Six AJ, Backus BE, Kelder JC. Chest pain in the emergency room: value of the HEART score. Neth Heart J. 2008;16(6):191-196.',
      publicationYear: 2008,
      limitations: [
        'Not for STEMI or hemodynamically unstable patients; combine with serial troponin protocols.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'history',
        label: 'History Suspicion',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '0', label: 'Slightly (0)'),
          InputOption(value: '1', label: 'Moderately (1)'),
          InputOption(value: '2', label: 'Highly (2)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'ecg',
        label: 'ECG Findings',
        type: CalculatorInputType.dropdown,
        options: [
          InputOption(value: '0', label: '0 — Normal'),
          InputOption(value: '1', label: '1 — Non-specific repolarization disturbance'),
          InputOption(value: '2', label: '2 — Significant ST depression'),
        ],
      ),
      CalculatorInputSpec(
        key: 'age',
        label: 'Age Band',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '0', label: '<45 (0)'),
          InputOption(value: '1', label: '45–64 (1)'),
          InputOption(value: '2', label: '≥65 (2)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'risk',
        label: 'Atherosclerotic Risk Factors',
        type: CalculatorInputType.dropdown,
        options: [
          InputOption(value: '0', label: '0 — No known risk factors'),
          InputOption(value: '1', label: '1 — 1–2 risk factors'),
          InputOption(value: '2', label: '2 — ≥3 risk factors or known atherosclerotic disease'),
        ],
      ),
      CalculatorInputSpec(
        key: 'troponin',
        label: 'Initial Troponin',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '0', label: '≤Normal (0)'),
          InputOption(value: '1', label: '1–3× ULN (1)'),
          InputOption(value: '2', label: '>3× ULN (2)'),
        ],
      ),
    ],
  ),

  // 48. Child-Pugh Score
  CalculatorDefinition(
    id: 'child_pugh',
    number: 48,
    name: 'Child-Pugh Score (Cirrhosis)',
    shortName: 'Child-Pugh',
    abbreviation: 'CTP',
    category: CalculatorCategory.hepatology,
    description:
        'Classifies cirrhosis severity (Class A, B, or C) across 5 clinical/lab parameters.',
    searchTerms: [
      'child pugh',
      'cirrhosis',
      'chronic liver disease',
      'cld',
      'hepatology',
      'ascites',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.hep.child_pugh',
      version: '1.0',
      formulaName: 'Child-Turcotte-Pugh Classification (Pugh 1973)',
      equationDisplay: 'Sum of Bilirubin + Albumin + INR + Ascites + Encephalopathy (5–15)',
      sourceOrganization: 'Pugh RN et al. (Br J Surg 1973) / AASLD / EASL',
      citation:
          'Pugh RN, Murray-Lyon IM, Dawson JL, Pietroni MC, Williams R. Transection of the oesophagus for bleeding oesophageal varices. Br J Surg. 1973;60(8):646-649.',
      publicationYear: 1973,
      limitations: [
        'Ascites and encephalopathy carry subjective grading; cholestatic diseases use modified bilirubin cutoffs.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'bilirubin',
        label: 'Total Bilirubin',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '1', label: '<2 mg/dL (1)'),
          InputOption(value: '2', label: '2–3 (2)'),
          InputOption(value: '3', label: '>3 (3)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'albumin',
        label: 'Serum Albumin',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '1', label: '>3.5 g/dL (1)'),
          InputOption(value: '2', label: '2.8–3.5 (2)'),
          InputOption(value: '3', label: '<2.8 (3)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'inr',
        label: 'INR',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '1', label: '<1.7 (1)'),
          InputOption(value: '2', label: '1.7–2.2 (2)'),
          InputOption(value: '3', label: '>2.2 (3)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'ascites',
        label: 'Ascites',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '1', label: 'None (1)'),
          InputOption(value: '2', label: 'Mild/Diuretic (2)'),
          InputOption(value: '3', label: 'Mod-Sev (3)'),
        ],
      ),
      CalculatorInputSpec(
        key: 'encephalopathy',
        label: 'Hepatic Encephalopathy',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '1', label: 'None (1)'),
          InputOption(value: '2', label: 'Grade 1–2 (2)'),
          InputOption(value: '3', label: 'Grade 3–4 (3)'),
        ],
      ),
    ],
  ),

  // 49. MELD & MELD-Na
  CalculatorDefinition(
    id: 'meld_na',
    number: 49,
    name: 'MELD & MELD-Na Score',
    shortName: 'MELD-Na',
    abbreviation: 'MELD-Na',
    category: CalculatorCategory.hepatology,
    description:
        'Calculates UNOS MELD and sodium-adjusted MELD-Na score for end-stage liver disease.',
    searchTerms: [
      'meld',
      'meld na',
      'liver transplant',
      'cirrhosis',
      'hepatology',
      'unos',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.hep.meld_na',
      version: '2016',
      formulaName: 'UNOS / OPTN MELD & MELD-Na Equation (2016)',
      equationDisplay:
          'MELD = 3.78ln(Bili)+11.2ln(INR)+9.57ln(Cr)+6.43 | MELD-Na = MELD+1.32(137−Na)−0.033×MELD×(137−Na)',
      sourceOrganization: 'UNOS / OPTN / AASLD',
      citation:
          'Kamath PS et al., Hepatology 2001; Kim WR et al., N Engl J Med 2008; OPTN Policy 9.1 (2016 MELD-Na).',
      publicationYear: 2016,
      limitations: [
        'Applies UNOS bounds (min 1.0, Cr max 4.0, Na 125–140); intended for chronic liver disease (age ≥12).',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'bilirubin',
        label: 'Total Bilirubin',
        type: CalculatorInputType.number,
        unitOptions: ['mg/dL', 'µmol/L'],
        unitKey: 'bili_unit',
        exampleHint: 'e.g. 3.2',
      ),
      CalculatorInputSpec(
        key: 'inr',
        label: 'INR',
        type: CalculatorInputType.number,
        exampleHint: 'e.g. 1.8',
      ),
      CalculatorInputSpec(
        key: 'creatinine',
        label: 'Serum Creatinine',
        type: CalculatorInputType.number,
        unitOptions: ['mg/dL', 'µmol/L'],
        unitKey: 'cr_unit',
        exampleHint: 'e.g. 1.4',
      ),
      CalculatorInputSpec(
        key: 'sodium',
        label: 'Serum Sodium',
        type: CalculatorInputType.number,
        unit: 'mmol/L',
        exampleHint: 'e.g. 131',
      ),
      CalculatorInputSpec(
        key: 'dialysis',
        label: 'Dialysis ≥ 2× in Past Week',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'no', label: 'No'),
          InputOption(value: 'yes', label: 'Yes (Cr = 4.0)'),
        ],
        defaultOptionValue: 'no',
      ),
    ],
  ),

  // 50. Maddrey's Discriminant Function
  CalculatorDefinition(
    id: 'maddrey_df',
    number: 50,
    name: 'Maddrey\'s Discriminant Function',
    shortName: 'Maddrey DF',
    abbreviation: 'MDF',
    category: CalculatorCategory.hepatology,
    description:
        'Evaluates alcoholic hepatitis severity (DF ≥ 32 threshold) using PT prolongation and bilirubin.',
    searchTerms: [
      'maddrey',
      'discriminant function',
      'alcoholic hepatitis',
      'hepatology',
      'steroids',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.hep.maddrey_df',
      version: '1.0',
      formulaName: 'Maddrey Discriminant Function (1978)',
      equationDisplay: 'DF = 4.6 × (Patient PT − Control PT) + Total Bilirubin (mg/dL)',
      sourceOrganization: 'Maddrey WC et al. / ACG / EASL',
      citation:
          'Maddrey WC et al. Corticosteroid therapy of alcoholic hepatitis. Gastroenterology. 1978;75(2):193-199.',
      publicationYear: 1978,
      limitations: [
        'Sensitive to control PT differences across laboratories; combine with MELD and Lille Day-7 response.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'pt_patient',
        label: 'Patient Prothrombin Time (PT)',
        type: CalculatorInputType.number,
        unit: 'sec',
        exampleHint: 'e.g. 21.5',
      ),
      CalculatorInputSpec(
        key: 'pt_control',
        label: 'Laboratory Control PT',
        type: CalculatorInputType.number,
        unit: 'sec',
        exampleHint: 'e.g. 13.0',
      ),
      CalculatorInputSpec(
        key: 'bilirubin',
        label: 'Total Serum Bilirubin',
        type: CalculatorInputType.number,
        unit: 'mg/dL',
        exampleHint: 'e.g. 8.5',
      ),
    ],
  ),

  // 51. FIB-4 Index
  CalculatorDefinition(
    id: 'fib4',
    number: 51,
    name: 'FIB-4 Index (Hepatic Fibrosis)',
    shortName: 'FIB-4 Index',
    abbreviation: 'FIB-4',
    category: CalculatorCategory.hepatology,
    description:
        'Non-invasive screening index for advanced liver fibrosis in MASLD/NAFLD and viral hepatitis.',
    searchTerms: [
      'fib 4',
      'liver fibrosis',
      'nafld',
      'masld',
      'fatty liver',
      'hepatology',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.hep.fib4',
      version: '1.0',
      formulaName: 'FIB-4 Index (Sterling RK et al., Hepatology 2006)',
      equationDisplay: 'FIB-4 = (Age × AST) / (Platelets [×10⁹/L] × √ALT)',
      sourceOrganization: 'Sterling RK et al. / EASL / AASLD / INASL',
      citation:
          'Sterling RK et al. Development of a simple noninvasive index to predict significant fibrosis. Hepatology. 2006;43(6):1317-1325.',
      publicationYear: 2006,
      limitations: [
        'Altered by acute hepatitis flares, non-hepatic thrombocytopenia, and age ≥65.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'age',
        label: 'Age',
        type: CalculatorInputType.integer,
        unit: 'years',
        exampleHint: 'e.g. 46',
      ),
      CalculatorInputSpec(
        key: 'ast',
        label: 'AST (SGOT)',
        type: CalculatorInputType.number,
        unit: 'U/L',
        exampleHint: 'e.g. 52',
      ),
      CalculatorInputSpec(
        key: 'alt',
        label: 'ALT (SGPT)',
        type: CalculatorInputType.number,
        unit: 'U/L',
        exampleHint: 'e.g. 64',
      ),
      CalculatorInputSpec(
        key: 'platelets',
        label: 'Platelet Count',
        type: CalculatorInputType.number,
        unit: '×10⁹/L',
        exampleHint: 'e.g. 165 (thousand/µL)',
      ),
    ],
  ),

  // 52. Bedside Schwartz Pediatric eGFR
  CalculatorDefinition(
    id: 'schwartz_egfr',
    number: 52,
    name: 'Pediatric eGFR (Bedside Schwartz)',
    shortName: 'Pediatric eGFR',
    abbreviation: 'Peds GFR',
    category: CalculatorCategory.pediatrics,
    description:
        'Estimates GFR in children (1–16 years) from height and IDMS-traceable serum creatinine.',
    searchTerms: [
      'pediatric egfr',
      'schwartz',
      'bedside schwartz',
      'ckid',
      'child kidney',
      'pediatrics',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.peds.schwartz_2009',
      version: '2009',
      formulaName: 'Updated Bedside Schwartz Equation (CKiD 2009)',
      equationDisplay: 'eGFR = 0.413 × Height (cm) / SCr (mg/dL)',
      sourceOrganization: 'Schwartz GJ et al. / KDIGO Pediatric CKD',
      citation:
          'Schwartz GJ et al. New equations to estimate GFR in children with CKD. J Am Soc Nephrol. 2009;20(3):629-637.',
      publicationYear: 2009,
      limitations: [
        'Validated for ages 1–16 years with IDMS-traceable enzymatic creatinine; not valid in neonates or AKI.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'height',
        label: 'Child\'s Height / Length',
        type: CalculatorInputType.number,
        unit: 'cm',
        exampleHint: 'e.g. 115',
      ),
      CalculatorInputSpec(
        key: 'scr',
        label: 'Serum Creatinine',
        type: CalculatorInputType.number,
        unitKey: 'scr_unit',
        unitOptions: ['mg/dL', 'µmol/L'],
        exampleHint: 'e.g. 0.55 or 49',
      ),
    ],
  ),

  // 53. Pediatric Weight-Based Dose Arithmetic
  CalculatorDefinition(
    id: 'pediatric_dose',
    number: 53,
    name: 'Pediatric Dose & Syrup Volume Helper',
    shortName: 'Pediatric Dose',
    abbreviation: 'Peds Dose',
    category: CalculatorCategory.pediatrics,
    description:
        'Performs weight-based mg/kg arithmetic and liquid suspension volume conversion (mL/dose).',
    searchTerms: [
      'pediatric dose',
      'mg per kg',
      'syrup dose',
      'suspension ml',
      'pediatrics',
      'nicu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.peds.dose_arithmetic',
      version: '1.0',
      formulaName: 'Weight-Based Dosing & Liquid Concentration Arithmetic',
      equationDisplay:
          'Dose (mg) = Weight × mg/kg | Volume (mL) = Dose × (Susp mL / Susp mg)',
      sourceOrganization: 'Standard Pharmaceutical Dimensional Analysis',
      citation:
          'Arithmetic calculation helper only; verify specific drug dosing and max adult caps against IAP / BNFc / institutional formularies.',
      publicationYear: 2024,
      limitations: [
        'Does NOT validate drug-specific maximum single/daily dose caps, age restrictions, or renal adjustments.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'weight',
        label: 'Child\'s Weight',
        type: CalculatorInputType.number,
        unit: 'kg',
        exampleHint: 'e.g. 14',
      ),
      CalculatorInputSpec(
        key: 'dose_basis',
        label: 'Prescription Basis',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: 'per_day', label: 'mg/kg/day'),
          InputOption(value: 'per_dose', label: 'mg/kg/dose'),
        ],
        defaultOptionValue: 'per_day',
      ),
      CalculatorInputSpec(
        key: 'dose_mg_per_kg',
        label: 'Prescribed Dose Rate',
        type: CalculatorInputType.number,
        unit: 'mg/kg',
        exampleHint: 'e.g. 40 (mg/kg/day) or 15 (mg/kg/dose)',
      ),
      CalculatorInputSpec(
        key: 'frequency',
        label: 'Dosing Frequency',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '1', label: 'OD (1×)'),
          InputOption(value: '2', label: 'BD (2×)'),
          InputOption(value: '3', label: 'TDS (3×)'),
          InputOption(value: '4', label: 'QID (4×)'),
        ],
        defaultOptionValue: '2',
      ),
      CalculatorInputSpec(
        key: 'susp_mg',
        label: 'Syrup Strength (Optional, mg)',
        type: CalculatorInputType.number,
        unit: 'mg',
        required: false,
        exampleHint: 'e.g. 250 (per 5 mL)',
      ),
      CalculatorInputSpec(
        key: 'susp_ml',
        label: 'Syrup Strength Volume (Optional, mL)',
        type: CalculatorInputType.number,
        unit: 'mL',
        required: false,
        exampleHint: 'e.g. 5',
      ),
    ],
  ),

  // 54. Pediatric Isotonic Fluid Bolus & Maintenance
  CalculatorDefinition(
    id: 'pediatric_bolus',
    number: 54,
    name: 'Pediatric Fluid Bolus & 4-2-1 Reference',
    shortName: 'Pediatric Bolus',
    abbreviation: 'Peds Bolus',
    category: CalculatorCategory.pediatrics,
    description:
        'Calculates weight-based 10 or 20 mL/kg isotonic resuscitation bolus alongside 4-2-1 hourly maintenance.',
    searchTerms: [
      'pediatric bolus',
      'pals fluid',
      '20 ml/kg',
      'shock bolus',
      'pediatrics',
      'nicu',
    ],
    formulaReference: FormulaReference(
      formulaId: 'vaidya.peds.isotonic_bolus',
      version: '1.0',
      formulaName: 'PALS / IAP Isotonic Crystalloid Bolus Reference',
      equationDisplay: 'Bolus (mL) = Weight (kg) × (10 or 20 mL/kg)',
      sourceOrganization: 'AHA PALS / Indian Academy of Pediatrics / WHO',
      citation:
          'AHA Pediatric Advanced Life Support (PALS) Guidelines; WHO Pocket Book of Hospital Care for Children.',
      publicationYear: 2020,
      limitations: [
        'Reassess perfusion, liver span, and lung rales after every bolus; use 10 mL/kg cautiously in neonates, cardiac disease, SAM, or DKA.',
      ],
    ),
    inputs: [
      CalculatorInputSpec(
        key: 'weight',
        label: 'Child\'s Weight',
        type: CalculatorInputType.number,
        unit: 'kg',
        exampleHint: 'e.g. 12',
      ),
      CalculatorInputSpec(
        key: 'bolus_rate',
        label: 'Bolus Aliquot',
        type: CalculatorInputType.segmented,
        options: [
          InputOption(value: '10', label: '10 mL/kg (Caution)'),
          InputOption(value: '20', label: '20 mL/kg (Standard)'),
        ],
        defaultOptionValue: '20',
      ),
    ],
  ),
];
