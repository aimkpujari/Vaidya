# VAIDYA Clinical Formula & Reference Documentation

**Clinical Formula Registry Version:** `2026.1.0`

| # | Calculator | Formula / Equation | Authoritative Source | Key Limitations |
|---|---|---|---|---|
| 1 | Body Mass Index (BMI) | `Weight (kg) / Height (m)²` | WHO Technical Report Series 894 (2000) | WHO adult cutoffs and Asian Indian metabolic risk thresholds are not interchangeable; does not distinguish fat from muscle/edema. |
| 2 | Body Surface Area (BSA) | `√[(Height cm × Weight kg) / 3600]` | Mosteller RD, *N Engl J Med* 1987;317:1098 | Estimate; verify oncology/institutional dosing caps separately. |
| 3 | Ideal Body Weight (IBW) | Male: `50 + 2.3×(in − 60)`; Female: `45.5 + 2.3×(in − 60)` | Devine BJ, *Drug Intell Clin Pharm* 1974;8:650-655 | Derived for adults ≥5 ft (152.4 cm); heights <5 ft yield extrapolated estimates. |
| 4 | Adjusted Body Weight | `IBW + 0.4 × (Actual BW − IBW)` | Clinical Pharmacokinetics Convention (Schwartz 1978 / Winter) | 0.4 factor is a convention and not universally appropriate for every drug. |
| 5 | Basal Metabolic Rate (BMR) | Male: `10W + 6.25H − 5A + 5`; Female: `10W + 6.25H − 5A − 161` | Mifflin MD et al., *Am J Clin Nutr* 1990;51:241-247 | Predictive resting estimate, not direct indirect calorimetry. |
| 6 | Daily Calorie Requirement (TDEE) | `BMR × Activity Factor` (`1.2`, `1.375`, `1.55`, `1.725`, `1.9`) | Mifflin-St Jeor / Standard Activity Factors | Output is an estimate; does not include acute illness stress factors. |
| 7 | Daily Fluid Requirement | Adult: `25–30 mL/kg/day` ref; Pediatric: Holliday-Segar `100/50/20 mL/kg/day` & `4-2-1 mL/kg/hr` | Holliday & Segar, *Pediatrics* 1957; NICE CG174 | Routine maintenance only—NOT resuscitation; exclude neonates/cardiac/renal failure/SIADH without adjustment. |
| 8 | Mean Arterial Pressure (MAP) | `DBP + (SBP − DBP) / 3` | Standard Cardiovascular Physiology / ACC-AHA | Less accurate in marked tachycardia; cuff vs arterial line differences. |
| 9 | Pulse Pressure | `SBP − DBP` | AHA / ACC | Interpret alongside absolute BP, heart rate, and perfusion status. |
| 10 | Corrected QT Interval (QTc) | `RR = 60/HR`; Bazett `QT / √RR`; Fridericia `QT / ∛RR` | Bazett 1920; Fridericia 1920; AHA/ACCF/HRS 2009 | Bazett overcorrects >100 bpm and undercorrects <60 bpm; cannot auto-diagnose LQTS. |
| 11 | Creatinine Clearance (CrCl) | `[((140−Age)×Weight)/(72×SCr)] × (0.85 if female)` (`SCr µmol/L ÷ 88.4`) | Cockcroft & Gault, *Nephron* 1976;16:31-41 | Unindexed (`mL/min`), not interchangeable with eGFR; invalid in AKI/unstable SCr. |
| 12 | eGFR (CKD-EPI 2021) | `142 × min(SCr/κ,1)^α × max(SCr/κ,1)^−1.200 × 0.9938^Age × (1.012 if female)` | Inker LA et al., *N Engl J Med* 2021;385:1737-1749; KDIGO | Adults ≥18 only; CKD staging requires chronicity (≥3 months) and kidney damage markers. |
| 13 | Corrected Calcium | `Measured Ca + 0.8 × (4.0 − Albumin)` | Payne RB et al., *Br Med J* 1973;4:643-646 | Inaccurate in critical illness and abnormal pH; ionized calcium preferred when indicated. |
| 14 | Corrected Sodium (Hyperglycemia) | `Measured Na + Factor × ((Glucose − 100)/100)` (`1.6` & `2.4`) | Katz, *NEJM* 1973; Hillier et al., *Am J Med* 1999; ADA | Positive correction not applied when glucose ≤100 mg/dL. |
| 15 | Anion Gap | `Na − (Cl + HCO₃)`; Corrected `AG + 2.5×(4.0 − Albumin)` | Emmett & Narins 1977; Figge et al., *Crit Care Med* 1998 | Do not classify acid-base disorders from AG alone; lab reference intervals vary. |
| 16 | Serum Osmolality | Conventional: `2×Na + Glucose/18 + BUN/2.8`; SI: `2×Na + Glucose(mmol/L) + Urea(mmol/L)` | Smithline & Gardner, *JAMA* 1976; Worthley 1987 | Osmolar gap computed only when measured osmolality is supplied. |
| 17 | FENa | `[(Urine Na × Serum Cr) / (Serum Na × Urine Cr)] × 100` | Espinel CH, *JAMA* 1976; KDIGO AKI | Affected by diuretics, CKD, sepsis, contrast, and sodium intake; matched Cr units required. |
| 18 | Absolute Neutrophil Count (ANC) | `WBC (cells/µL) × (Neutrophils % + Bands %) / 100` | IDSA / ASCO Neutropenia Guidelines (2011) | Verify if analyzer total neutrophils already include bands; `Neut + Bands ≤ 100%`. |
| 19 | Corrected Reticulocyte Count & RPI | `Corrected = Retic% × (Hct / Ref Hct)`; `RPI = Corrected / Maturation Factor` | Hillman RS, *J Clin Invest* 1969;48:443-453 | Intended for anemia evaluation; automated absolute retic count provides complementary data. |
| 20 | IV Drip Rate | `mL/hr = Vol / hr`; `Drops/min = (Vol × Drop Factor) / min` | Infusion Nurses Society (INS) Standards | Actual delivery depends on tubing, pump calibration, catheter patency, and patient state. |
| 21 | EDD & GA (LMP) | `EDD = LMP + 280 + (Cycle − 28)` | ACOG Committee Opinion No. 700 (2017) | First-trimester CRL ultrasound is more accurate when dating discrepancy exceeds ACOG thresholds. |
| 22 | EDD & GA (Ultrasound) | `EDD = Scan Date + (280 − GA_at_scan_days)` | ACOG Committee Opinion No. 700 (2017) | Third-trimester biometry has wider ±2–3 week variance; do not re-date established first-trimester EDD. |
| 23 | Bishop Score | `Dilation + Effacement + Station + Consistency + Position` (`0–13`) | Bishop EH, *Obstet Gynecol* 1964; ACOG PB 107 | Subjective digital cervical exam; correlate with parity, presentation, and clinical indication. |
| 24 | Estimated Fetal Weight (Hadlock IV) | `log₁₀(EFW) = 1.3596 + 0.0064(HC) + 0.0424(AC) + 0.174(FL) + 0.00061(BPD×AC) − 0.00386(AC×FL)` | Hadlock FP et al., *Am J Obstet Gynecol* 1985;151:333-337 | Sonographic margin ~±10–15%; interpret against GA growth percentiles. |
| 25 | Apgar Score | `Appearance + Pulse + Grimace + Activity + Respiration` (`0–10`) | Apgar V 1953 / AAP & ACOG CO 644 (2015) | Never delay neonatal resuscitation waiting for the 1-minute Apgar score. |
| 26 | β-hCG Doubling Time | `[Δt × ln(2)] / ln(hCG₂ / hCG₁)` & `48h %` | ACOG Practice Bulletin No. 193 (2018) | Hemodynamically stable patients only; TVS takes precedence above discriminatory zone (~3,500 mIU/mL). |
| 27 | Obstetric Shock Index (OSI) | `HR / SBP` | Nathan HL et al., *BJOG* 2015; RCOG Green-top 52 | Pregnancy compensation may mask hemorrhage until >1,000–1,500 mL blood loss. |
| 28 | Risk of Malignancy Index (RMI 1) | `U × M × CA-125` | Jacobs I et al., *Br J Obstet Gynaecol* 1990; RCOG 62 / NICE CG122 | CA-125 elevated in benign conditions (endometriosis, fibroids, PID, pregnancy); non-diagnostic. |
| 29 | Gestational Weight Gain (IOM) | `Current Weight − Pre-pregnancy Weight` vs BMI targets | IOM (2009) / ACOG Committee Opinion No. 548 | Rapid gain may reflect edema/preeclampsia; twin guidelines lack underweight (<18.5) targets. |
| 30 | Waist-to-Hip & Waist-to-Height Ratio | `Waist / Hip` & `Waist / Height` | WHO Expert Consultation (2008) | Depends on standardized tape placement. |
| 31 | Mid-Parental Target Height | `(Father + Mother ± 13) / 2` | Tanner / IAP Growth Consensus (2015) | Assumes normal parental stature without systemic/skeletal disease. |
| 32 | CHA₂DS₂-VASc Score | `C+H+A₂+D+S₂+V+A+Sc` (`0–9`) | Lip GYH et al., *Chest* 2010 / ESC / AHA | Not validated for moderate-to-severe mitral stenosis or mechanical valves. |
| 33 | HAS-BLED Score | Sum of 9 bleeding risk factors (`0–9`) | Pisters R et al., *Chest* 2010 / ESC | High score flags modifiable risks—NOT a standalone contraindication to anticoagulation. |
| 34 | LDL Cholesterol (Friedewald) | `TC − HDL − (TG / 5)` | Friedewald WT et al., *Clin Chem* 1972 | Fasting only; invalid if TG ≥ 400 mg/dL. |
| 35 | Free Water Deficit | `TBW × [(Na / Target Na) − 1]` | Adrogué & Madias, *N Engl J Med* 2000 | Correct chronic hypernatremia slowly (≤8–10 mmol/L/24h); excludes ongoing losses. |
| 36 | Winter's Formula | `Expected PaCO₂ = 1.5 × HCO₃⁻ + 8 ± 2` | Albert MS et al., *Ann Intern Med* 1967 | Applies only to simple metabolic acidosis. |
| 37 | Vasopressor Infusion Rate | `(Dose × Weight × 60) / (Drug mcg / Vol mL)` | ICU / INS Infusion Standards | Double-check institutional dilutions and pump units. |
| 38 | Corrected Phenytoin | `Measured / [(0.2 or 0.1 × Albumin) + 0.1]` | Winter & Tozer (1986) | Direct free phenytoin preferred in critical illness or interacting drugs. |
| 39 | Urine PCR (UPCR) | `Urine Protein / Urine Creatinine` | ACOG PB 222 (2020) / ISSHP | UTI/contamination can elevate spot UPCR; ≥0.3 mg/mg preeclampsia threshold. |
| 40 | Glasgow Coma Scale (GCS) | `Eye (1–4) + Verbal (1–5) + Motor (1–6)` | Teasdale & Jennett, *Lancet* 1974 / ATLS | Intubated/sedated patients require documenting untestable components. |
| 41 | Parkland Burn Formula | `4 × Weight × %TBSA` (`50%` 8h / `50%` 16h) | Baxter & Shires (1968) / ABA / ATLS | Starting estimate ONLY; titrate to urine output. |
| 42 | qSOFA Score | `(RR ≥ 22) + (GCS < 15) + (SBP ≤ 100)` | Sepsis-3 Task Force, *JAMA* 2016 | Screening prompt only; low sensitivity—never delay sepsis care. |
| 43 | CURB-65 | `Confusion + Urea>7 + RR≥30 + BP + Age≥65` | Lim WS et al., *Thorax* 2003 / BTS | Excludes SpO₂/hypoxemia and multilobar infiltrates. |
| 44 | Wells DVT Score | 9 features (`+1`) − 2 (alternative dx) | Wells PS et al., *N Engl J Med* 2003 | Primarily outpatient-validated; lower specificity in inpatients/pregnancy. |
| 45 | PaO₂ / FiO₂ Ratio | `PaO₂ / FiO₂` | Berlin ARDS Definition, *JAMA* 2012 | ARDS requires PEEP ≥ 5 cmH₂O and timing/imaging criteria. |
| 46 | A-a Oxygen Gradient | `PAO₂ − PaO₂` | Respiratory Physiology / ATS | Room-air upper limit `(Age/4)+4` rises with supplemental FiO₂. |
| 47 | HEART Score | `History + ECG + Age + Risk + Troponin` (`0–10`) | Six AJ et al., *Neth Heart J* 2008 | Not for STEMI or unstable patients; use serial troponin pathways. |
| 48 | Child-Pugh Score | `Bili + Albumin + INR + Ascites + HE` (`5–15`) | Pugh RN et al., *Br J Surg* 1973 | Subjective ascites/HE grading; cholestatic diseases differ. |
| 49 | MELD & MELD-Na | `UNOS 2016 log-linear equation` (`6–40`) | OPTN Policy 9.1 (2016) / AASLD | Chronic liver disease (≥12 yrs); applies UNOS min/cap bounds. |
| 50 | Maddrey's Discriminant Function | `4.6 × (Pt PT − Ctrl PT) + Bili` | Maddrey WC et al., *Gastroenterology* 1978 | Sensitive to lab control PT; DF ≥ 32 severe alcoholic hepatitis. |
| 51 | FIB-4 Index | `(Age × AST) / (Platelets × √ALT)` | Sterling RK et al., *Hepatology* 2006 | Altered by acute hepatitis flares and age ≥65. |
| 52 | Pediatric eGFR (Schwartz) | `0.413 × Height (cm) / SCr (mg/dL)` | Schwartz GJ et al., *JASN* 2009 | Ages 1–16 with IDMS creatinine; invalid in neonates/AKI. |
| 53 | Pediatric Dose Arithmetic | `Weight × mg/kg` & suspension `mL/dose` | Pharmaceutical Dimensional Analysis | Arithmetic only—does not check drug max caps or renal limits. |
| 54 | Pediatric Fluid Bolus | `Weight × (10 or 20 mL/kg)` + `4-2-1` | AHA PALS / WHO / IAP | Reassess after every bolus; caution in neonates/cardiac/SAM/DKA. |

## Verification Note on Serum Osmolality (SI Glucose)

In SI units (`mmol/L`), 1 mmol/L of glucose contributes 1 mOsm/kg directly (`Glucose mg/dL ÷ 18 = Glucose mmol/L`, since glucose molar mass is 180.16 g/mol). Accordingly, VAIDYA adds SI glucose (`mmol/L`) directly to `2 × Na + Urea (mmol/L)` rather than dividing `mmol/L` by `5.55`, ensuring biochemical equivalence between conventional (`2×140 + 90/18 + 14/2.8 = 290 mOsm/kg`) and SI (`2×140 + 5.0 + 5.0 = 290 mOsm/kg`) inputs.
