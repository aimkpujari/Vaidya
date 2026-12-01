/// Semantic tone for validated clinical classifications.
/// Uses neutral/info whenever clinical interpretation depends on context.
enum ResultSeverity {
  neutral,
  info,
  normal,
  caution,
  elevatedRisk,
}

/// Secondary output value shown alongside the primary calculation result.
class SecondaryResultValue {
  const SecondaryResultValue({
    required this.label,
    required this.value,
    required this.unit,
    this.note,
  });

  final String label;
  final String value;
  final String unit;
  final String? note;
}

/// Immutable output produced by the pure calculation engine.
class CalculationResult {
  const CalculationResult({
    required this.isValid,
    this.primaryValue,
    this.formattedPrimary,
    this.primaryUnit,
    this.primaryLabel = 'Result',
    this.secondaryValues = const [],
    this.classification,
    this.classificationSeverity = ResultSeverity.neutral,
    this.formulaUsed,
    this.breakdownSteps = const [],
    this.interpretation,
    this.limitations = const [],
    this.warnings = const [],
    this.unusualFlags = const [],
    this.validationErrors = const {},
    this.summaryText,
  });

  const CalculationResult.invalid(this.validationErrors)
      : isValid = false,
        primaryValue = null,
        formattedPrimary = null,
        primaryUnit = null,
        primaryLabel = 'Result',
        secondaryValues = const [],
        classification = null,
        classificationSeverity = ResultSeverity.neutral,
        formulaUsed = null,
        breakdownSteps = const [],
        interpretation = null,
        limitations = const [],
        warnings = const [],
        unusualFlags = const [],
        summaryText = null;

  final bool isValid;
  final double? primaryValue;
  final String? formattedPrimary;
  final String? primaryUnit;
  final String primaryLabel;
  final List<SecondaryResultValue> secondaryValues;
  final String? classification;
  final ResultSeverity classificationSeverity;
  final String? formulaUsed;
  final List<String> breakdownSteps;
  final String? interpretation;
  final List<String> limitations;
  final List<String> warnings;
  final List<String> unusualFlags;
  final Map<String, String> validationErrors;
  final String? summaryText;
}
