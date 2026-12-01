/// Versioned clinical formula citation and limitation record.
class FormulaReference {
  const FormulaReference({
    required this.formulaId,
    required this.version,
    required this.formulaName,
    required this.equationDisplay,
    required this.sourceOrganization,
    required this.citation,
    required this.publicationYear,
    required this.limitations,
    this.isEstimate = true,
    this.clinicalNotes = const [],
  });

  final String formulaId;
  final String version;
  final String formulaName;
  final String equationDisplay;
  final String sourceOrganization;
  final String citation;
  final int publicationYear;
  final List<String> limitations;
  final bool isEstimate;
  final List<String> clinicalNotes;
}
