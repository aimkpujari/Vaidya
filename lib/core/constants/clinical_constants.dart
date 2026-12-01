/// Application-wide clinical metadata, disclaimer, and policy text.
abstract final class ClinicalConstants {
  static const String appName = 'VAIDYA';
  static const String appNameDevanagari = 'वैद्य';
  static const String tagline = 'Your Everyday Clinical Companion';
  static const String developerName = 'Amit Pujari';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';
  static const String registryVersion = '2026.1.0';
  static const String smtpHost = 'smtp.gmail.com';
  static const int smtpPort = 465;
  static const String smtpSenderEmail = 'amit.sam124@gmail.com';
  static const String feedbackEmail = 'amitkpujari@gmail.com';

  static const String globalDisclaimer =
      'VAIDYA is a clinical calculation support tool intended for qualified '
      'healthcare professionals. Results are mathematical estimates that must be '
      'interpreted alongside clinical judgment, institutional protocols, and '
      'laboratory context. Developed by Amit Pujari.';

  static const String detailedDisclaimer =
      'Medical & Clinical Support Disclaimer\n\n'
      'VAIDYA (वैद्य) is a clinical calculation and reference support tool '
      'intended strictly for qualified physicians, medical residents, nurses, '
      'and trained healthcare professionals.\n\n'
      '• All outputs are mathematical estimates derived from published '
      'formulas and must be interpreted alongside clinical examination, '
      'laboratory context, institutional protocols, and specialist judgment.\n'
      '• VAIDYA does not diagnose, treat, prescribe, or replace independent '
      'medical decision-making or hospital/national guidelines.\n'
      '• Clinicians must verify input units (Conventional vs. SI), equation '
      'limitations, and patient-specific contraindications before any clinical '
      'action. Developer Amit Pujari assumes no liability for clinical '
      'decisions made using this software.';

  static const String privacyPolicy =
      'VAIDYA Privacy Policy\n\n'
      '1. Offline Clinical Operation:\n'
      'All 54 clinical calculators, search, favourites, and calculation workflows '
      'run locally on your Android device without requiring an account, login, '
      'or continuous internet connection.\n\n'
      '2. No Patient Identifiers (Zero PHI/PII):\n'
      'VAIDYA does not collect, request, or store patient names, phone numbers, '
      'dates of birth, ABHA/Aadhaar IDs, MRNs, or identifiable medical records. '
      'Optional calculation history and favourites are stored strictly on-device '
      'using Android local storage.\n\n'
      '3. Voluntary Feedback Transmission:\n'
      'Internet access is used solely when you voluntarily submit the Feedback & '
      'Formula Request form in Settings. Your submitted message (category, '
      'department, optional sender name/role, subject, and details) is sent '
      'directly via encrypted TLS SMTP to developer Amit Pujari. '
      'Please never enter patient-identifiable '
      'information in feedback messages.\n\n'
      '4. Zero Ads, Analytics, or Trackers:\n'
      'VAIDYA contains no advertisements, no behavioral analytics, no crash '
      'telemetry SDKs, and no third-party data sharing.\n\n'
      '5. Your Control & Contact:\n'
      'You may clear calculation history or favourites at any time in Settings '
      'or the History tab. For privacy questions, contact developer Amit Pujari '
      'via the in-app Feedback form in Settings.';

  static const String aboutText =
      'VAIDYA (वैद्य) — Your Everyday Clinical Companion — is developed by '
      'Amit Pujari for physicians, specialists, residents, interns, and allied '
      'healthcare teams across Indian hospitals and clinical practice.\n\n'
      '• 54 clinical calculators organized cleanly across 11 hospital departments '
      '(General Health, Cardiovascular, OB-GYN, Renal & Urology, Electrolytes & '
      'ABG, Critical Care / ICU, Hepatology & GI, Hematology, Endocrinology, '
      'Pediatrics, and Medication & Infusion).\n'
      '• Grounded in published clinical literature with visible equations, '
      'step-by-step arithmetic, unit conversion, input range checks, and '
      'equation limitations.\n\n'
      'Developer: Amit Pujari\n'
      'Contact & Formula Suggestions: Use the Feedback form in Settings';
}
