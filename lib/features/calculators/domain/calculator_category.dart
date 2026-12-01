import 'package:flutter/material.dart';

/// Eleven hospital departments/categories matching VAIDYA's Indian hospital clinical taxonomy.
enum CalculatorCategory {
  generalHealth(
    id: 'general_health',
    label: 'General Health & OPD',
    shortLabel: 'General OPD',
    subtitle: 'BMI (WHO & Indian), BSA, IBW, BMR, Calories, Fluids, WHR & Target Height',
    icon: Icons.monitor_weight_outlined,
  ),
  emergency(
    id: 'emergency',
    label: 'Emergency & Trauma',
    shortLabel: 'Emergency',
    subtitle: 'GCS, Parkland Burn, qSOFA, CURB-65 & Wells DVT',
    icon: Icons.emergency_outlined,
  ),
  criticalCare(
    id: 'critical_care',
    label: 'Critical Care & Pulmonology',
    shortLabel: 'ICU & Chest',
    subtitle: 'PaO₂/FiO₂ Ratio, A-a Oxygen Gradient & HEART Chest Pain Score',
    icon: Icons.monitor_outlined,
  ),
  cardiovascular(
    id: 'cardiovascular',
    label: 'Cardiovascular',
    shortLabel: 'Cardiology',
    subtitle: 'MAP, Pulse Pressure, QTc, CHA₂DS₂-VASc, HAS-BLED & Friedewald LDL',
    icon: Icons.monitor_heart_outlined,
  ),
  renal(
    id: 'renal',
    label: 'Renal & Nephrology',
    shortLabel: 'Renal',
    subtitle: 'Cockcroft-Gault CrCl & CKD-EPI 2021 eGFR',
    icon: Icons.water_drop_outlined,
  ),
  electrolytes(
    id: 'electrolytes',
    label: 'Electrolytes & ABG',
    shortLabel: 'Electrolytes',
    subtitle: 'Corrected Ca/Na, Anion Gap, Osmolality, FENa, Free Water Deficit & Winter\'s',
    icon: Icons.science_outlined,
  ),
  hepatology(
    id: 'hepatology',
    label: 'Hepatology & GI',
    shortLabel: 'Hepatology',
    subtitle: 'Child-Pugh, MELD / MELD-Na, Maddrey\'s DF & FIB-4 Index',
    icon: Icons.medical_information_outlined,
  ),
  hematology(
    id: 'hematology',
    label: 'Hematology',
    shortLabel: 'Hematology',
    subtitle: 'Absolute Neutrophil Count (ANC) & Reticulocyte RPI',
    icon: Icons.bloodtype_outlined,
  ),
  pediatrics(
    id: 'pediatrics',
    label: 'Pediatrics & NICU',
    shortLabel: 'Pediatrics',
    subtitle: 'Bedside Schwartz eGFR, Weight-Based Dose Arithmetic & Resuscitation Bolus',
    icon: Icons.child_care_outlined,
  ),
  medicationInfusion(
    id: 'medication_infusion',
    label: 'Medication & Infusion',
    shortLabel: 'Infusion',
    subtitle: 'IV Drip Rate, Vasopressor mcg/kg/min Rate & Corrected Phenytoin',
    icon: Icons.vaccines_outlined,
  ),
  obgyn(
    id: 'obgyn',
    label: 'OB-GYN (Obstetrics & Gynecology)',
    shortLabel: 'OB-GYN',
    subtitle: 'EDD (LMP/USG), Bishop, Hadlock EFW, Apgar, β-hCG, OSI, RMI, GWG & UPCR',
    icon: Icons.pregnant_woman_outlined,
  );

  const CalculatorCategory({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String subtitle;
  final IconData icon;
}
